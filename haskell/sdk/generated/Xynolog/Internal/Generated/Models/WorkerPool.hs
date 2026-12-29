-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkerPool (WorkerPool (..), WorkerPoolKind (..), workerPoolKindText, WorkerPoolSpec (..), WorkerPoolSpecWorker (..), WorkerPoolSpecWorkersItem (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Image
import Xynolog.Internal.Generated.Models.InferenceProvider
import Xynolog.Internal.Generated.Models.JobEngines
import Xynolog.Internal.Generated.Models.LogLevel
import Xynolog.Internal.Generated.Models.Metadata
import Xynolog.Internal.Generated.Models.Provider
import Xynolog.Internal.Generated.Models.Resources
import Xynolog.Internal.Generated.Models.StackApiVersion
import Xynolog.Internal.Generated.Models.WorkerName
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data WorkerPool = WorkerPool
  { workerPoolApiVersion :: StackApiVersion,
    workerPoolKind :: WorkerPoolKind,
    workerPoolMetadata :: Metadata,
    workerPoolSpec :: WorkerPoolSpec
  }
  deriving (Eq, Show)

instance FromJSON WorkerPool where parseJSON = checked "WorkerPool" $ withObject "WorkerPool" (\fields -> WorkerPool <$> (fields .: "apiVersion") <*> (fields .: "kind") <*> (fields .: "metadata") <*> (fields .: "spec"))

instance ToJSON WorkerPool where toJSON value = Object (KM.fromList (concat [[("apiVersion", toJSON (workerPoolApiVersion value))], [("kind", toJSON (workerPoolKind value))], [("metadata", toJSON (workerPoolMetadata value))], [("spec", toJSON (workerPoolSpec value))]]))

instance Held WorkerPool where heldAs _ = Component "WorkerPool"

data WorkerPoolKind = WorkerPoolKindWorkerPool deriving (Eq, Show)

instance FromJSON WorkerPoolKind where parseJSON = \value -> if value == String "WorkerPool" then pure WorkerPoolKindWorkerPool else fail "unknown enumeration member"

instance ToJSON WorkerPoolKind where toJSON WorkerPoolKindWorkerPool = String "WorkerPool"

workerPoolKindText :: WorkerPoolKind -> Text
workerPoolKindText WorkerPoolKindWorkerPool = "WorkerPool"

data WorkerPoolSpec = WorkerPoolSpec
  { workerPoolSpecLogLevel :: LogLevel,
    workerPoolSpecWorker :: WorkerPoolSpecWorker,
    workerPoolSpecWorkers :: Maybe [WorkerPoolSpecWorkersItem]
  }
  deriving (Eq, Show)

instance FromJSON WorkerPoolSpec where parseJSON = withObject "WorkerPoolSpec" (\fields -> WorkerPoolSpec <$> (fields .: "logLevel") <*> (fields .: "worker") <*> optional fields "workers")

instance ToJSON WorkerPoolSpec where toJSON value = Object (KM.fromList (concat [[("logLevel", toJSON (workerPoolSpecLogLevel value))], [("worker", toJSON (workerPoolSpecWorker value))], optionalPair "workers" (workerPoolSpecWorkers value)]))

data WorkerPoolSpecWorker = WorkerPoolSpecWorker
  { workerPoolSpecWorkerImage :: Image,
    workerPoolSpecWorkerResources :: Resources
  }
  deriving (Eq, Show)

instance FromJSON WorkerPoolSpecWorker where parseJSON = withObject "WorkerPoolSpecWorker" (\fields -> WorkerPoolSpecWorker <$> (fields .: "image") <*> (fields .: "resources"))

instance ToJSON WorkerPoolSpecWorker where toJSON value = Object (KM.fromList (concat [[("image", toJSON (workerPoolSpecWorkerImage value))], [("resources", toJSON (workerPoolSpecWorkerResources value))]]))

data WorkerPoolSpecWorkersItem = WorkerPoolSpecWorkersItem
  { workerPoolSpecWorkersItemName :: WorkerName,
    workerPoolSpecWorkersItemProviders :: Map.Map InferenceProvider Provider,
    workerPoolSpecWorkersItemJobs :: JobEngines
  }
  deriving (Eq, Show)

instance FromJSON WorkerPoolSpecWorkersItem where parseJSON = withObject "WorkerPoolSpecWorkersItem" (\fields -> WorkerPoolSpecWorkersItem <$> (fields .: "name") <*> (fields .: "providers") <*> (fields .: "jobs"))

instance ToJSON WorkerPoolSpecWorkersItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (workerPoolSpecWorkersItemName value))], [("providers", toJSON (workerPoolSpecWorkersItemProviders value))], [("jobs", toJSON (workerPoolSpecWorkersItemJobs value))]]))
