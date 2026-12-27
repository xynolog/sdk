-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobCancelledPayload (JobCancelledPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobRule
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobCancelledPayload = JobCancelledPayload
  { jobCancelledPayloadJobId :: JobId,
    jobCancelledPayloadJobType :: JobType,
    jobCancelledPayloadRequester :: UserId,
    jobCancelledPayloadRule :: Maybe JobRule,
    jobCancelledPayloadCancelledBy :: Maybe UserId
  }
  deriving (Eq, Show)

instance FromJSON JobCancelledPayload where parseJSON = checked "JobCancelledPayload" $ withObject "JobCancelledPayload" (\fields -> JobCancelledPayload <$> (fields .: "jobId") <*> (fields .: "jobType") <*> (fields .: "requester") <*> optional fields "rule" <*> optional fields "cancelledBy")

instance ToJSON JobCancelledPayload where toJSON value = Object (KM.fromList (concat [[("jobId", toJSON (jobCancelledPayloadJobId value))], [("jobType", toJSON (jobCancelledPayloadJobType value))], [("requester", toJSON (jobCancelledPayloadRequester value))], optionalPair "rule" (jobCancelledPayloadRule value), optionalPair "cancelledBy" (jobCancelledPayloadCancelledBy value)]))

instance Held JobCancelledPayload where heldAs _ = Component "JobCancelledPayload"
