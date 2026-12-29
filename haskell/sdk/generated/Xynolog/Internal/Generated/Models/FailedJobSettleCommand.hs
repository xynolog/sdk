-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.FailedJobSettleCommand (FailedJobSettleCommand (..), FailedJobSettleCommandOutcome (..), failedJobSettleCommandOutcomeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.FailureClass
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobError
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.UnitCursor
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data FailedJobSettleCommand = FailedJobSettleCommand
  { failedJobSettleCommandUserId :: Maybe UserId,
    failedJobSettleCommandInstrument :: Maybe [Instrument],
    failedJobSettleCommandJobId :: JobId,
    failedJobSettleCommandAttempt :: JobAttempt,
    failedJobSettleCommandOutcome :: FailedJobSettleCommandOutcome,
    failedJobSettleCommandError :: JobError,
    failedJobSettleCommandFailureClass :: Maybe FailureClass,
    failedJobSettleCommandCompletedUnits :: Maybe [Text],
    failedJobSettleCommandUnitCursors :: Maybe (KM.KeyMap UnitCursor)
  }
  deriving (Eq, Show)

instance FromJSON FailedJobSettleCommand where parseJSON = checked "FailedJobSettleCommand" $ withObject "FailedJobSettleCommand" (\fields -> FailedJobSettleCommand <$> optional fields "_userId" <*> optional fields "instrument" <*> (fields .: "jobId") <*> (fields .: "attempt") <*> (fields .: "outcome") <*> (fields .: "error") <*> optional fields "failureClass" <*> optional fields "completedUnits" <*> optional fields "unitCursors")

instance ToJSON FailedJobSettleCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (failedJobSettleCommandUserId value), optionalPair "instrument" (failedJobSettleCommandInstrument value), [("jobId", toJSON (failedJobSettleCommandJobId value))], [("attempt", toJSON (failedJobSettleCommandAttempt value))], [("outcome", toJSON (failedJobSettleCommandOutcome value))], [("error", toJSON (failedJobSettleCommandError value))], optionalPair "failureClass" (failedJobSettleCommandFailureClass value), optionalPair "completedUnits" (failedJobSettleCommandCompletedUnits value), optionalPair "unitCursors" (failedJobSettleCommandUnitCursors value)]))

instance Held FailedJobSettleCommand where heldAs _ = Component "FailedJobSettleCommand"

data FailedJobSettleCommandOutcome = FailedJobSettleCommandOutcomeFailed deriving (Eq, Show)

instance FromJSON FailedJobSettleCommandOutcome where parseJSON = \value -> if value == String "failed" then pure FailedJobSettleCommandOutcomeFailed else fail "unknown enumeration member"

instance ToJSON FailedJobSettleCommandOutcome where toJSON FailedJobSettleCommandOutcomeFailed = String "failed"

failedJobSettleCommandOutcomeText :: FailedJobSettleCommandOutcome -> Text
failedJobSettleCommandOutcomeText FailedJobSettleCommandOutcomeFailed = "failed"
