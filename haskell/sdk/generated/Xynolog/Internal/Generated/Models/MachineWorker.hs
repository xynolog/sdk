-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MachineWorker (MachineWorker (..), MachineWorkerDefinedBy (..), machineWorkerDefinedByText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.WorkerKnowledgeBase
import Xynolog.Internal.Generated.Models.WorkerName
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MachineWorker = MachineWorker
  { machineWorkerName :: WorkerName,
    machineWorkerDefinedBy :: MachineWorkerDefinedBy,
    machineWorkerKnowledgeBases :: [WorkerKnowledgeBase]
  }
  deriving (Eq, Show)

instance FromJSON MachineWorker where parseJSON = checked "MachineWorker" $ withObject "MachineWorker" (\fields -> MachineWorker <$> (fields .: "name") <*> (fields .: "definedBy") <*> (fields .: "knowledgeBases"))

instance ToJSON MachineWorker where toJSON value = Object (KM.fromList (concat [[("name", toJSON (machineWorkerName value))], [("definedBy", toJSON (machineWorkerDefinedBy value))], [("knowledgeBases", toJSON (machineWorkerKnowledgeBases value))]]))

instance Held MachineWorker where heldAs _ = Component "MachineWorker"

data MachineWorkerDefinedBy = MachineWorkerDefinedByMachine | MachineWorkerDefinedByKnowledgeBase deriving (Eq, Show)

instance FromJSON MachineWorkerDefinedBy where parseJSON = \value -> if value == String "machine" then pure MachineWorkerDefinedByMachine else if value == String "knowledge-base" then pure MachineWorkerDefinedByKnowledgeBase else fail "unknown enumeration member"

instance ToJSON MachineWorkerDefinedBy where
  toJSON MachineWorkerDefinedByMachine = String "machine"
  toJSON MachineWorkerDefinedByKnowledgeBase = String "knowledge-base"

machineWorkerDefinedByText :: MachineWorkerDefinedBy -> Text
machineWorkerDefinedByText MachineWorkerDefinedByMachine = "machine"
machineWorkerDefinedByText MachineWorkerDefinedByKnowledgeBase = "knowledge-base"
