-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobRunning (JobRunning (..), JobRunningStatus (..), jobRunningStatusText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobLastAttempt
import Xynolog.Internal.Generated.Models.JobMetadata
import Xynolog.Internal.Generated.Models.JobParams
import Xynolog.Internal.Generated.Models.JobStopRequested
import Xynolog.Internal.Generated.Models.JobStoredProgress
import Xynolog.Internal.Generated.Models.JobWorkerId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobRunning = JobRunning
  { jobRunningStatus :: JobRunningStatus,
    jobRunningMetadata :: JobMetadata,
    jobRunningParams :: JobParams,
    jobRunningAttempt :: JobAttempt,
    jobRunningHolder :: UserId,
    jobRunningStartedAt :: Text,
    jobRunningProgress :: JobStoredProgress,
    jobRunningHeardAt :: Text,
    jobRunningWorker :: Maybe JobWorkerId,
    jobRunningCancelRequested :: Maybe JobStopRequested,
    jobRunningLastAttempt :: Maybe JobLastAttempt
  }
  deriving (Eq, Show)

instance FromJSON JobRunning where parseJSON = checked "JobRunning" $ withObject "JobRunning" (\fields -> JobRunning <$> (fields .: "status") <*> (fields .: "metadata") <*> (fields .: "params") <*> (fields .: "attempt") <*> (fields .: "holder") <*> (fields .: "startedAt") <*> (fields .: "progress") <*> (fields .: "heardAt") <*> optional fields "worker" <*> optional fields "cancelRequested" <*> optional fields "lastAttempt")

instance ToJSON JobRunning where toJSON value = Object (KM.fromList (concat [[("status", toJSON (jobRunningStatus value))], [("metadata", toJSON (jobRunningMetadata value))], [("params", toJSON (jobRunningParams value))], [("attempt", toJSON (jobRunningAttempt value))], [("holder", toJSON (jobRunningHolder value))], [("startedAt", toJSON (jobRunningStartedAt value))], [("progress", toJSON (jobRunningProgress value))], [("heardAt", toJSON (jobRunningHeardAt value))], optionalPair "worker" (jobRunningWorker value), optionalPair "cancelRequested" (jobRunningCancelRequested value), optionalPair "lastAttempt" (jobRunningLastAttempt value)]))

instance Held JobRunning where heldAs _ = Component "JobRunning"

data JobRunningStatus = JobRunningStatusRunning deriving (Eq, Show)

instance FromJSON JobRunningStatus where parseJSON = \value -> if value == String "running" then pure JobRunningStatusRunning else fail "unknown enumeration member"

instance ToJSON JobRunningStatus where toJSON JobRunningStatusRunning = String "running"

jobRunningStatusText :: JobRunningStatus -> Text
jobRunningStatusText JobRunningStatusRunning = "running"
