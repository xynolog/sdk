-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkerReaderEngineConfig (WorkerReaderEngineConfig (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.DerivedTextMediaType
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data WorkerReaderEngineConfig = WorkerReaderEngineConfig
  { workerReaderEngineConfigReads :: [DerivedTextMediaType]
  }
  deriving (Eq, Show)

instance FromJSON WorkerReaderEngineConfig where parseJSON = checked "WorkerReaderEngineConfig" $ withObject "WorkerReaderEngineConfig" (\fields -> WorkerReaderEngineConfig <$> (fields .: "reads"))

instance ToJSON WorkerReaderEngineConfig where toJSON value = Object (KM.fromList (concat [[("reads", toJSON (workerReaderEngineConfigReads value))]]))

instance Held WorkerReaderEngineConfig where heldAs _ = Component "WorkerReaderEngineConfig"
