-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobComplete (JobComplete (..), JobCompleteStatus (..), jobCompleteStatusText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobMade
import Xynolog.Internal.Generated.Models.JobMetadata
import Xynolog.Internal.Generated.Models.JobParams
import Xynolog.Internal.Generated.Models.JobResult
import Xynolog.Internal.Generated.Models.JobStopRequested
import Xynolog.Internal.Generated.Models.JobStoredProgress
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobComplete = JobComplete
  { jobCompleteStatus :: JobCompleteStatus,
    jobCompleteMetadata :: JobMetadata,
    jobCompleteParams :: JobParams,
    jobCompleteAttempt :: JobAttempt,
    jobCompleteHolder :: UserId,
    jobCompleteStartedAt :: Text,
    jobCompleteProgress :: JobStoredProgress,
    jobCompleteCompletedAt :: Text,
    jobCompleteCancelRequested :: Maybe JobStopRequested,
    jobCompleteMade :: Maybe JobMade,
    jobCompleteResult :: Maybe JobResult
  }
  deriving (Eq, Show)

instance FromJSON JobComplete where parseJSON = checked "JobComplete" $ withObject "JobComplete" (\fields -> JobComplete <$> (fields .: "status") <*> (fields .: "metadata") <*> (fields .: "params") <*> (fields .: "attempt") <*> (fields .: "holder") <*> (fields .: "startedAt") <*> (fields .: "progress") <*> (fields .: "completedAt") <*> optional fields "cancelRequested" <*> optional fields "made" <*> optional fields "result")

instance ToJSON JobComplete where toJSON value = Object (KM.fromList (concat [[("status", toJSON (jobCompleteStatus value))], [("metadata", toJSON (jobCompleteMetadata value))], [("params", toJSON (jobCompleteParams value))], [("attempt", toJSON (jobCompleteAttempt value))], [("holder", toJSON (jobCompleteHolder value))], [("startedAt", toJSON (jobCompleteStartedAt value))], [("progress", toJSON (jobCompleteProgress value))], [("completedAt", toJSON (jobCompleteCompletedAt value))], optionalPair "cancelRequested" (jobCompleteCancelRequested value), optionalPair "made" (jobCompleteMade value), optionalPair "result" (jobCompleteResult value)]))

instance Held JobComplete where heldAs _ = Component "JobComplete"

data JobCompleteStatus = JobCompleteStatusComplete deriving (Eq, Show)

instance FromJSON JobCompleteStatus where parseJSON = \value -> if value == String "complete" then pure JobCompleteStatusComplete else fail "unknown enumeration member"

instance ToJSON JobCompleteStatus where toJSON JobCompleteStatusComplete = String "complete"

jobCompleteStatusText :: JobCompleteStatus -> Text
jobCompleteStatusText JobCompleteStatusComplete = "complete"
