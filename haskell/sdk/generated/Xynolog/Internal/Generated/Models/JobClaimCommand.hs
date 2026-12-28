-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.JobClaimCommand (JobClaimCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.JobWorkerId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data JobClaimCommand = JobClaimCommand
  { jobClaimCommandUserId :: Maybe UserId,
    jobClaimCommandInstrument :: Maybe [Instrument],
    jobClaimCommandWorker :: JobWorkerId
  }
  deriving (Eq, Show)

instance FromJSON JobClaimCommand where parseJSON = checked "JobClaimCommand" $ withObject "JobClaimCommand" (\fields -> JobClaimCommand <$> optional fields "_userId" <*> optional fields "instrument" <*> (fields .: "worker"))

instance ToJSON JobClaimCommand where toJSON value = Object (KM.fromList (concat [optionalPair "_userId" (jobClaimCommandUserId value), optionalPair "instrument" (jobClaimCommandInstrument value), [("worker", toJSON (jobClaimCommandWorker value))]]))

instance Held JobClaimCommand where heldAs _ = Component "JobClaimCommand"
