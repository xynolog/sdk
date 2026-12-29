-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkerEngineConfig (WorkerEngineConfig (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.WorkerModelEngineConfig
import Xynolog.Internal.Generated.Models.WorkerReaderEngineConfig
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data WorkerEngineConfig = WorkerEngineConfigWorkerModelEngineConfig WorkerModelEngineConfig | WorkerEngineConfigWorkerReaderEngineConfig WorkerReaderEngineConfig deriving (Eq, Show)

instance FromJSON WorkerEngineConfig where parseJSON = checked "WorkerEngineConfig" $ \value -> readMember "WorkerEngineConfig" [([Signature {signatureKind = ObjectKind, signatureRequired = ["engine", "jobs", "baseUrl"], signatureAllowed = Just ["engine", "jobs", "baseUrl", "apiKeyEnv"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerEngineConfigWorkerModelEngineConfig <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["reads"], signatureAllowed = Just ["reads"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerEngineConfigWorkerReaderEngineConfig <$> parseJSON value)] value

instance ToJSON WorkerEngineConfig where
  toJSON (WorkerEngineConfigWorkerModelEngineConfig value) = toJSON value
  toJSON (WorkerEngineConfigWorkerReaderEngineConfig value) = toJSON value

instance Held WorkerEngineConfig where heldAs _ = Component "WorkerEngineConfig"
