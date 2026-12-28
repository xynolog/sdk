-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobTakeCommand (JobTakeCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobTakeCommand = JobTakeCommand
  { jobTakeCommandUserId :: Maybe UserId,
    jobTakeCommandInstrument :: Maybe [Instrument],
    jobTakeCommandJobId :: JobId,
    jobTakeCommandLastAttempt :: Integer
  }
  deriving (Eq, Show)

instance FromJSON JobTakeCommand where parseJSON = checked "JobTakeCommand" $ withObject "JobTakeCommand" (\fields -> JobTakeCommand <$> optional fields "_userId" <*> optional fields "instrument" <*> (fields .: "jobId") <*> (fields .: "lastAttempt"))

instance ToJSON JobTakeCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (jobTakeCommandUserId value), optionalPair "instrument" (jobTakeCommandInstrument value), [("jobId", toJSON (jobTakeCommandJobId value))], [("lastAttempt", toJSON (jobTakeCommandLastAttempt value))]]))

instance Held JobTakeCommand where heldAs _ = Component "JobTakeCommand"
