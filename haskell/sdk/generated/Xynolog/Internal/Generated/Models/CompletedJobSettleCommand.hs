-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.CompletedJobSettleCommand (CompletedJobSettleCommand (..), CompletedJobSettleCommandOutcome (..), completedJobSettleCommandOutcomeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobAttempt
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.JobResult
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data CompletedJobSettleCommand = CompletedJobSettleCommand
  { completedJobSettleCommandUserId :: Maybe UserId,
    completedJobSettleCommandInstrument :: Maybe [Instrument],
    completedJobSettleCommandJobId :: JobId,
    completedJobSettleCommandAttempt :: JobAttempt,
    completedJobSettleCommandOutcome :: CompletedJobSettleCommandOutcome,
    completedJobSettleCommandResult :: Maybe JobResult
  }
  deriving (Eq, Show)

instance FromJSON CompletedJobSettleCommand where parseJSON = checked "CompletedJobSettleCommand" $ withObject "CompletedJobSettleCommand" (\fields -> CompletedJobSettleCommand <$> optional fields "_userId" <*> optional fields "instrument" <*> (fields .: "jobId") <*> (fields .: "attempt") <*> (fields .: "outcome") <*> optional fields "result")

instance ToJSON CompletedJobSettleCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (completedJobSettleCommandUserId value), optionalPair "instrument" (completedJobSettleCommandInstrument value), [("jobId", toJSON (completedJobSettleCommandJobId value))], [("attempt", toJSON (completedJobSettleCommandAttempt value))], [("outcome", toJSON (completedJobSettleCommandOutcome value))], optionalPair "result" (completedJobSettleCommandResult value)]))

instance Held CompletedJobSettleCommand where heldAs _ = Component "CompletedJobSettleCommand"

data CompletedJobSettleCommandOutcome = CompletedJobSettleCommandOutcomeCompleted deriving (Eq, Show)

instance FromJSON CompletedJobSettleCommandOutcome where parseJSON = \value -> if value == String "completed" then pure CompletedJobSettleCommandOutcomeCompleted else fail "unknown enumeration member"

instance ToJSON CompletedJobSettleCommandOutcome where toJSON CompletedJobSettleCommandOutcomeCompleted = String "completed"

completedJobSettleCommandOutcomeText :: CompletedJobSettleCommandOutcome -> Text
completedJobSettleCommandOutcomeText CompletedJobSettleCommandOutcomeCompleted = "completed"
