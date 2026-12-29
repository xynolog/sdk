-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ReleasedJobSettleCommand (ReleasedJobSettleCommand (..), ReleasedJobSettleCommandOutcome (..), releasedJobSettleCommandOutcomeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.UnitCursor
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ReleasedJobSettleCommand = ReleasedJobSettleCommand
  { releasedJobSettleCommandUserId :: Maybe UserId,
    releasedJobSettleCommandInstrument :: Maybe [Instrument],
    releasedJobSettleCommandJobId :: JobId,
    releasedJobSettleCommandAttempt :: JobAttempt,
    releasedJobSettleCommandOutcome :: ReleasedJobSettleCommandOutcome,
    releasedJobSettleCommandCompletedUnits :: Maybe [Text],
    releasedJobSettleCommandUnitCursors :: Maybe (KM.KeyMap UnitCursor)
  }
  deriving (Eq, Show)

instance FromJSON ReleasedJobSettleCommand where parseJSON = checked "ReleasedJobSettleCommand" $ withObject "ReleasedJobSettleCommand" (\fields -> ReleasedJobSettleCommand <$> optional fields "_userId" <*> optional fields "instrument" <*> (fields .: "jobId") <*> (fields .: "attempt") <*> (fields .: "outcome") <*> optional fields "completedUnits" <*> optional fields "unitCursors")

instance ToJSON ReleasedJobSettleCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (releasedJobSettleCommandUserId value), optionalPair "instrument" (releasedJobSettleCommandInstrument value), [("jobId", toJSON (releasedJobSettleCommandJobId value))], [("attempt", toJSON (releasedJobSettleCommandAttempt value))], [("outcome", toJSON (releasedJobSettleCommandOutcome value))], optionalPair "completedUnits" (releasedJobSettleCommandCompletedUnits value), optionalPair "unitCursors" (releasedJobSettleCommandUnitCursors value)]))

instance Held ReleasedJobSettleCommand where heldAs _ = Component "ReleasedJobSettleCommand"

data ReleasedJobSettleCommandOutcome = ReleasedJobSettleCommandOutcomeReleased deriving (Eq, Show)

instance FromJSON ReleasedJobSettleCommandOutcome where parseJSON = \value -> if value == String "released" then pure ReleasedJobSettleCommandOutcomeReleased else fail "unknown enumeration member"

instance ToJSON ReleasedJobSettleCommandOutcome where toJSON ReleasedJobSettleCommandOutcomeReleased = String "released"

releasedJobSettleCommandOutcomeText :: ReleasedJobSettleCommandOutcome -> Text
releasedJobSettleCommandOutcomeText ReleasedJobSettleCommandOutcomeReleased = "released"
