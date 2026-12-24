-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.FailedJobConclusion (FailedJobConclusion (..), FailedJobConclusionOutcome (..), failedJobConclusionOutcomeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.FailureClass
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobType
import Xynolog.Internal.Generated.Models.ResourceId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data FailedJobConclusion = FailedJobConclusion
  { failedJobConclusionUserId :: Maybe UserId,
    failedJobConclusionJobId :: JobId,
    failedJobConclusionJobType :: JobType,
    failedJobConclusionResourceId :: ResourceId,
    failedJobConclusionOutcome :: FailedJobConclusionOutcome,
    failedJobConclusionRequester :: UserId,
    failedJobConclusionAttempt :: Integer,
    failedJobConclusionError :: Text,
    failedJobConclusionFailureClass :: FailureClass,
    failedJobConclusionWillRetry :: Bool
  }
  deriving (Eq, Show)

instance FromJSON FailedJobConclusion where parseJSON = checked "FailedJobConclusion" $ withObject "FailedJobConclusion" (\fields -> FailedJobConclusion <$> optional fields "_userId" <*> (fields .: "jobId") <*> (fields .: "jobType") <*> (fields .: "resourceId") <*> (fields .: "outcome") <*> (fields .: "requester") <*> (fields .: "attempt") <*> (fields .: "error") <*> (fields .: "failureClass") <*> (fields .: "willRetry"))

instance ToJSON FailedJobConclusion where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (failedJobConclusionUserId value), [("jobId", toJSON (failedJobConclusionJobId value))], [("jobType", toJSON (failedJobConclusionJobType value))], [("resourceId", toJSON (failedJobConclusionResourceId value))], [("outcome", toJSON (failedJobConclusionOutcome value))], [("requester", toJSON (failedJobConclusionRequester value))], [("attempt", toJSON (failedJobConclusionAttempt value))], [("error", toJSON (failedJobConclusionError value))], [("failureClass", toJSON (failedJobConclusionFailureClass value))], [("willRetry", toJSON (failedJobConclusionWillRetry value))]]))

instance Held FailedJobConclusion where heldAs _ = Component "FailedJobConclusion"

data FailedJobConclusionOutcome = FailedJobConclusionOutcomeFailed deriving (Eq, Show)

instance FromJSON FailedJobConclusionOutcome where parseJSON = \value -> if value == String "failed" then pure FailedJobConclusionOutcomeFailed else fail "unknown enumeration member"

instance ToJSON FailedJobConclusionOutcome where toJSON FailedJobConclusionOutcomeFailed = String "failed"

failedJobConclusionOutcomeText :: FailedJobConclusionOutcome -> Text
failedJobConclusionOutcomeText FailedJobConclusionOutcomeFailed = "failed"
