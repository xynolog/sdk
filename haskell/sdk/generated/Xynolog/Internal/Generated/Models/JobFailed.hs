-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobFailed (JobFailed (..), JobFailedStatus (..), jobFailedStatusText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.FailureClass
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobError
import Xynolog.Internal.Generated.Models.JobMade
import Xynolog.Internal.Generated.Models.JobMetadata
import Xynolog.Internal.Generated.Models.JobParams
import Xynolog.Internal.Generated.Models.JobStopRequested
import Xynolog.Internal.Generated.Models.JobStoredProgress
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobFailed = JobFailed
  { jobFailedStatus :: JobFailedStatus,
    jobFailedMetadata :: JobMetadata,
    jobFailedParams :: JobParams,
    jobFailedAttempt :: Maybe JobAttempt,
    jobFailedHolder :: Maybe UserId,
    jobFailedStartedAt :: Maybe Text,
    jobFailedProgress :: Maybe JobStoredProgress,
    jobFailedCompletedAt :: Text,
    jobFailedCancelRequested :: Maybe JobStopRequested,
    jobFailedMade :: Maybe JobMade,
    jobFailedError :: JobError,
    jobFailedFailureClass :: Maybe FailureClass
  }
  deriving (Eq, Show)

instance FromJSON JobFailed where parseJSON = checked "JobFailed" $ withObject "JobFailed" (\fields -> JobFailed <$> (fields .: "status") <*> (fields .: "metadata") <*> (fields .: "params") <*> optional fields "attempt" <*> optional fields "holder" <*> optional fields "startedAt" <*> optional fields "progress" <*> (fields .: "completedAt") <*> optional fields "cancelRequested" <*> optional fields "made" <*> (fields .: "error") <*> optional fields "failureClass")

instance ToJSON JobFailed where toJSON value = Object (KM.fromList (concat [[("status", toJSON (jobFailedStatus value))], [("metadata", toJSON (jobFailedMetadata value))], [("params", toJSON (jobFailedParams value))], optionalPair "attempt" (jobFailedAttempt value), optionalPair "holder" (jobFailedHolder value), optionalPair "startedAt" (jobFailedStartedAt value), optionalPair "progress" (jobFailedProgress value), [("completedAt", toJSON (jobFailedCompletedAt value))], optionalPair "cancelRequested" (jobFailedCancelRequested value), optionalPair "made" (jobFailedMade value), [("error", toJSON (jobFailedError value))], optionalPair "failureClass" (jobFailedFailureClass value)]))

instance Held JobFailed where heldAs _ = Component "JobFailed"

data JobFailedStatus = JobFailedStatusFailed deriving (Eq, Show)

instance FromJSON JobFailedStatus where parseJSON = \value -> if value == String "failed" then pure JobFailedStatusFailed else fail "unknown enumeration member"

instance ToJSON JobFailedStatus where toJSON JobFailedStatusFailed = String "failed"

jobFailedStatusText :: JobFailedStatus -> Text
jobFailedStatusText JobFailedStatusFailed = "failed"
