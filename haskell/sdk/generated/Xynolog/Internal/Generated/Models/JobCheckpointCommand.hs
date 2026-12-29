-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobCheckpointCommand (JobCheckpointCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.UnitCursor
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobCheckpointCommand = JobCheckpointCommand
  { jobCheckpointCommandUserId :: Maybe UserId,
    jobCheckpointCommandJobId :: JobId,
    jobCheckpointCommandAttempt :: JobAttempt,
    jobCheckpointCommandCompletedUnits :: [Text],
    jobCheckpointCommandUnitCursors :: Maybe (KM.KeyMap UnitCursor)
  }
  deriving (Eq, Show)

instance FromJSON JobCheckpointCommand where parseJSON = checked "JobCheckpointCommand" $ withObject "JobCheckpointCommand" (\fields -> JobCheckpointCommand <$> optional fields "_userId" <*> (fields .: "jobId") <*> (fields .: "attempt") <*> (fields .: "completedUnits") <*> optional fields "unitCursors")

instance ToJSON JobCheckpointCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (jobCheckpointCommandUserId value), [("jobId", toJSON (jobCheckpointCommandJobId value))], [("attempt", toJSON (jobCheckpointCommandAttempt value))], [("completedUnits", toJSON (jobCheckpointCommandCompletedUnits value))], optionalPair "unitCursors" (jobCheckpointCommandUnitCursors value)]))

instance Held JobCheckpointCommand where heldAs _ = Component "JobCheckpointCommand"
