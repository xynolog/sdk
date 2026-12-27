-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkerModelEngineConfig (WorkerModelEngineConfig (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Engine
import Xynolog.Internal.Generated.Models.JobFilter
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data WorkerModelEngineConfig = WorkerModelEngineConfig
  { workerModelEngineConfigEngine :: Engine,
    workerModelEngineConfigJobs :: [JobFilter],
    workerModelEngineConfigBaseUrl :: Text,
    workerModelEngineConfigApiKeyEnv :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerModelEngineConfig where parseJSON = checked "WorkerModelEngineConfig" $ withObject "WorkerModelEngineConfig" (\fields -> WorkerModelEngineConfig <$> (fields .: "engine") <*> (fields .: "jobs") <*> (fields .: "baseUrl") <*> optional fields "apiKeyEnv")

instance ToJSON WorkerModelEngineConfig where toJSON value = Object (KM.fromList (concat [[("engine", toJSON (workerModelEngineConfigEngine value))], [("jobs", toJSON (workerModelEngineConfigJobs value))], [("baseUrl", toJSON (workerModelEngineConfigBaseUrl value))], optionalPair "apiKeyEnv" (workerModelEngineConfigApiKeyEnv value)]))

instance Held WorkerModelEngineConfig where heldAs _ = Component "WorkerModelEngineConfig"
