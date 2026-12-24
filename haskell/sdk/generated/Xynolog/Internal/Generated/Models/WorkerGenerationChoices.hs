-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkerGenerationChoices (WorkerGenerationChoices (..), WorkerGenerationChoicesStructuresItem (..), WorkerGenerationChoicesTasksItem (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)

data WorkerGenerationChoices = WorkerGenerationChoices
  { workerGenerationChoicesComment :: Text,
    workerGenerationChoicesTasks :: [WorkerGenerationChoicesTasksItem],
    workerGenerationChoicesUnsetTask :: Text,
    workerGenerationChoicesStructures :: [WorkerGenerationChoicesStructuresItem]
  }
  deriving (Eq, Show)

instance FromJSON WorkerGenerationChoices where parseJSON = withObject "WorkerGenerationChoices" (\fields -> WorkerGenerationChoices <$> (fields .: "$comment") <*> (fields .: "tasks") <*> (fields .: "unsetTask") <*> (fields .: "structures"))

instance ToJSON WorkerGenerationChoices where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (workerGenerationChoicesComment value))], [("tasks", toJSON (workerGenerationChoicesTasks value))], [("unsetTask", toJSON (workerGenerationChoicesUnsetTask value))], [("structures", toJSON (workerGenerationChoicesStructures value))]]))

data WorkerGenerationChoicesStructuresItem = WorkerGenerationChoicesStructuresItem
  { workerGenerationChoicesStructuresItemValue :: Text,
    workerGenerationChoicesStructuresItemLabel :: Text,
    workerGenerationChoicesStructuresItemAsks :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerGenerationChoicesStructuresItem where parseJSON = withObject "WorkerGenerationChoicesStructuresItem" (\fields -> WorkerGenerationChoicesStructuresItem <$> (fields .: "value") <*> (fields .: "label") <*> (fields .: "asks"))

instance ToJSON WorkerGenerationChoicesStructuresItem where toJSON value = Object (KM.fromList (concat [[("value", toJSON (workerGenerationChoicesStructuresItemValue value))], [("label", toJSON (workerGenerationChoicesStructuresItemLabel value))], [("asks", toJSON (workerGenerationChoicesStructuresItemAsks value))]]))

data WorkerGenerationChoicesTasksItem = WorkerGenerationChoicesTasksItem
  { workerGenerationChoicesTasksItemValue :: Text,
    workerGenerationChoicesTasksItemLabel :: Text,
    workerGenerationChoicesTasksItemAsks :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerGenerationChoicesTasksItem where parseJSON = withObject "WorkerGenerationChoicesTasksItem" (\fields -> WorkerGenerationChoicesTasksItem <$> (fields .: "value") <*> (fields .: "label") <*> (fields .: "asks"))

instance ToJSON WorkerGenerationChoicesTasksItem where toJSON value = Object (KM.fromList (concat [[("value", toJSON (workerGenerationChoicesTasksItemValue value))], [("label", toJSON (workerGenerationChoicesTasksItemLabel value))], [("asks", toJSON (workerGenerationChoicesTasksItemAsks value))]]))
