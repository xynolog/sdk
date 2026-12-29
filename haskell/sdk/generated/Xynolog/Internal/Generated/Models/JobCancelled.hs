-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobCancelled (JobCancelled (..), JobCancelledStatus (..), jobCancelledStatusText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobMade
import Xynolog.Internal.Generated.Models.JobMetadata
import Xynolog.Internal.Generated.Models.JobParams
import Xynolog.Internal.Generated.Models.JobStopRequested
import Xynolog.Internal.Generated.Models.JobStoredProgress
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobCancelled = JobCancelled
  { jobCancelledStatus :: JobCancelledStatus,
    jobCancelledMetadata :: JobMetadata,
    jobCancelledParams :: JobParams,
    jobCancelledAttempt :: Maybe JobAttempt,
    jobCancelledHolder :: Maybe UserId,
    jobCancelledStartedAt :: Maybe Text,
    jobCancelledProgress :: Maybe JobStoredProgress,
    jobCancelledCompletedAt :: Text,
    jobCancelledCancelRequested :: JobStopRequested,
    jobCancelledMade :: Maybe JobMade
  }
  deriving (Eq, Show)

instance FromJSON JobCancelled where parseJSON = checked "JobCancelled" $ withObject "JobCancelled" (\fields -> JobCancelled <$> (fields .: "status") <*> (fields .: "metadata") <*> (fields .: "params") <*> optional fields "attempt" <*> optional fields "holder" <*> optional fields "startedAt" <*> optional fields "progress" <*> (fields .: "completedAt") <*> (fields .: "cancelRequested") <*> optional fields "made")

instance ToJSON JobCancelled where toJSON value = Object (KM.fromList (concat [[("status", toJSON (jobCancelledStatus value))], [("metadata", toJSON (jobCancelledMetadata value))], [("params", toJSON (jobCancelledParams value))], optionalPair "attempt" (jobCancelledAttempt value), optionalPair "holder" (jobCancelledHolder value), optionalPair "startedAt" (jobCancelledStartedAt value), optionalPair "progress" (jobCancelledProgress value), [("completedAt", toJSON (jobCancelledCompletedAt value))], [("cancelRequested", toJSON (jobCancelledCancelRequested value))], optionalPair "made" (jobCancelledMade value)]))

instance Held JobCancelled where heldAs _ = Component "JobCancelled"

data JobCancelledStatus = JobCancelledStatusCancelled deriving (Eq, Show)

instance FromJSON JobCancelledStatus where parseJSON = \value -> if value == String "cancelled" then pure JobCancelledStatusCancelled else fail "unknown enumeration member"

instance ToJSON JobCancelledStatus where toJSON JobCancelledStatusCancelled = String "cancelled"

jobCancelledStatusText :: JobCancelledStatus -> Text
jobCancelledStatusText JobCancelledStatusCancelled = "cancelled"
