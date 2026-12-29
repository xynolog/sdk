-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkersListResult (WorkersListResult (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.MachineWorker
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data WorkersListResult = WorkersListResult
  { workersListResultWorkers :: [MachineWorker]
  }
  deriving (Eq, Show)

instance FromJSON WorkersListResult where parseJSON = checked "WorkersListResult" $ withObject "WorkersListResult" (\fields -> WorkersListResult <$> (fields .: "workers"))

instance ToJSON WorkersListResult where toJSON value = Object (KM.fromList (concat [[("workers", toJSON (workersListResultWorkers value))]]))

instance Held WorkersListResult where heldAs _ = Component "WorkersListResult"
