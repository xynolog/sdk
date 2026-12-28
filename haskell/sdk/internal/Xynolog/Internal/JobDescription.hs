{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.JobDescription (JobRequest (..), jobDescription, claimedParams, metadataOf, paramsOf, filtered) where

import Data.Aeson (FromJSON, Result (..), Value (..), fromJSON, toJSON)
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Generated.FaultSaid (said)
import Xynolog.Internal.Generated.JobParamsSchema (jobTypeParamsSchema)
import Xynolog.Internal.Required (faultOf, undecoded)
import Xynolog.Types

-- | What a job was asked to do, by its type.
data JobRequest = JobRequestMark MarkJobParams | JobRequestYield YieldJobRequest deriving (Eq, Show)

-- | What the job was asked to do, whoever asked for it and however it stands.
-- It is read from the job alone, so of a job that makes a resource it has no
-- @context@: that is given to the job's holder. 'Left' is the first fault of
-- the parameters as the job's type's, for a job whose parameters are
-- another's. The queue takes no such job.
jobDescription :: Job -> Either Text JobRequest
jobDescription job = case jobMetadataType (metadataOf job) of
  JobTypeMark -> JobRequestMark <$> readParams "MarkJobParams" asked
  JobTypeYield -> JobRequestYield <$> readParams "YieldJobRequest" asked
  where
    asked = paramsOf job

-- | A claimed job's params read as its job type's schema, with what the
-- dispatcher adds left out (WORKER-CONTRACT R3), or what the end of its
-- attempt says of the first fault.
claimedParams :: (FromJSON params) => JobType -> JobParams -> Either Text params
claimedParams kind = either (Left . notIts) Right . readParams schema
  where
    schema = jobTypeParamsSchema kind
    notIts fault = "the params of a `" <> jobTypeText kind <> "` job are not `" <> schema <> "`'s: " <> fault

readParams :: (FromJSON params) => Text -> JobParams -> Either Text params
readParams schema sent = case faultOf schema asked of
  Just fault -> Left (said fault)
  Nothing -> case fromJSON asked of Success value -> Right value; Error _ -> Left (said undecoded)
  where
    asked = Object (jobParamsAdditionalProperties sent)

metadataOf :: Job -> JobMetadata
metadataOf job = case job of
  JobJobPending held -> jobPendingMetadata held
  JobJobRunning held -> jobRunningMetadata held
  JobJobComplete held -> jobCompleteMetadata held
  JobJobFailed held -> jobFailedMetadata held
  JobJobCancelled held -> jobCancelledMetadata held

paramsOf :: Job -> JobParams
paramsOf job = case job of
  JobJobPending held -> jobPendingParams held
  JobJobRunning held -> jobRunningParams held
  JobJobComplete held -> jobCompleteParams held
  JobJobFailed held -> jobFailedParams held
  JobJobCancelled held -> jobCancelledParams held

-- | A job as a filter is compared with it: its type and its parameters.
filtered :: JobType -> JobParams -> Value
filtered kind sent = Object (KM.fromList [("jobType", toJSON kind), ("params", toJSON sent)])
