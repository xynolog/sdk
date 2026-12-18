-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.WorkerMessages (WorkerMessages (..), WorkerMessagesDetailsItem (..), WorkerMessagesErrorsItem (..), WorkerMessagesFactoryItem (..), WorkerMessagesJob (..), WorkerMessagesReasonsItem (..), WorkerMessagesSaidItem (..), WorkerMessagesStopDetailsItem (..), WorkerMessagesWaitsItem (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Generated.Models.LibrarianMessages
import Xynolog.Internal.Generated.Models.ServiceTelemetryMessages

data WorkerMessages = WorkerMessages
  { workerMessagesComment :: Text,
    workerMessagesBoot :: [WorkerMessagesBootItem],
    workerMessagesReasons :: [WorkerMessagesReasonsItem],
    workerMessagesJob :: WorkerMessagesJob,
    workerMessagesErrors :: [WorkerMessagesErrorsItem],
    workerMessagesFactory :: [WorkerMessagesFactoryItem],
    workerMessagesDetails :: [WorkerMessagesDetailsItem],
    workerMessagesWaits :: [WorkerMessagesWaitsItem],
    workerMessagesSaid :: [WorkerMessagesSaidItem],
    workerMessagesStopDetails :: [WorkerMessagesStopDetailsItem],
    workerMessagesLogged :: [SmelterMessagesLoggedItem]
  }
  deriving (Eq, Show)

instance FromJSON WorkerMessages where parseJSON = withObject "WorkerMessages" (\fields -> WorkerMessages <$> (fields .: "$comment") <*> (fields .: "boot") <*> (fields .: "reasons") <*> (fields .: "job") <*> (fields .: "errors") <*> (fields .: "factory") <*> (fields .: "details") <*> (fields .: "waits") <*> (fields .: "said") <*> (fields .: "stopDetails") <*> (fields .: "logged"))

instance ToJSON WorkerMessages where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (workerMessagesComment value))], [("boot", toJSON (workerMessagesBoot value))], [("reasons", toJSON (workerMessagesReasons value))], [("job", toJSON (workerMessagesJob value))], [("errors", toJSON (workerMessagesErrors value))], [("factory", toJSON (workerMessagesFactory value))], [("details", toJSON (workerMessagesDetails value))], [("waits", toJSON (workerMessagesWaits value))], [("said", toJSON (workerMessagesSaid value))], [("stopDetails", toJSON (workerMessagesStopDetails value))], [("logged", toJSON (workerMessagesLogged value))]]))

data WorkerMessagesDetailsItem = WorkerMessagesDetailsItem
  { workerMessagesDetailsItemName :: Text,
    workerMessagesDetailsItemSituation :: Text,
    workerMessagesDetailsItemDetail :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerMessagesDetailsItem where parseJSON = withObject "WorkerMessagesDetailsItem" (\fields -> WorkerMessagesDetailsItem <$> (fields .: "name") <*> (fields .: "situation") <*> (fields .: "detail"))

instance ToJSON WorkerMessagesDetailsItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (workerMessagesDetailsItemName value))], [("situation", toJSON (workerMessagesDetailsItemSituation value))], [("detail", toJSON (workerMessagesDetailsItemDetail value))]]))

data WorkerMessagesErrorsItem = WorkerMessagesErrorsItem
  { workerMessagesErrorsItemName :: Text,
    workerMessagesErrorsItemSituation :: Text,
    workerMessagesErrorsItemError :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerMessagesErrorsItem where parseJSON = withObject "WorkerMessagesErrorsItem" (\fields -> WorkerMessagesErrorsItem <$> (fields .: "name") <*> (fields .: "situation") <*> (fields .: "error"))

instance ToJSON WorkerMessagesErrorsItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (workerMessagesErrorsItemName value))], [("situation", toJSON (workerMessagesErrorsItemSituation value))], [("error", toJSON (workerMessagesErrorsItemError value))]]))

data WorkerMessagesFactoryItem = WorkerMessagesFactoryItem
  { workerMessagesFactoryItemName :: Text,
    workerMessagesFactoryItemSituation :: Text,
    workerMessagesFactoryItemRefused :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerMessagesFactoryItem where parseJSON = withObject "WorkerMessagesFactoryItem" (\fields -> WorkerMessagesFactoryItem <$> (fields .: "name") <*> (fields .: "situation") <*> (fields .: "refused"))

instance ToJSON WorkerMessagesFactoryItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (workerMessagesFactoryItemName value))], [("situation", toJSON (workerMessagesFactoryItemSituation value))], [("refused", toJSON (workerMessagesFactoryItemRefused value))]]))

data WorkerMessagesJob = WorkerMessagesJob
  { workerMessagesJobMark :: Text,
    workerMessagesJobYield :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerMessagesJob where parseJSON = withObject "WorkerMessagesJob" (\fields -> WorkerMessagesJob <$> (fields .: "mark") <*> (fields .: "yield"))

instance ToJSON WorkerMessagesJob where toJSON value = Object (KM.fromList (concat [[("mark", toJSON (workerMessagesJobMark value))], [("yield", toJSON (workerMessagesJobYield value))]]))

data WorkerMessagesReasonsItem = WorkerMessagesReasonsItem
  { workerMessagesReasonsItemName :: Text,
    workerMessagesReasonsItemSituation :: Text,
    workerMessagesReasonsItemLine :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerMessagesReasonsItem where parseJSON = withObject "WorkerMessagesReasonsItem" (\fields -> WorkerMessagesReasonsItem <$> (fields .: "name") <*> (fields .: "situation") <*> (fields .: "line"))

instance ToJSON WorkerMessagesReasonsItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (workerMessagesReasonsItemName value))], [("situation", toJSON (workerMessagesReasonsItemSituation value))], [("line", toJSON (workerMessagesReasonsItemLine value))]]))

data WorkerMessagesSaidItem = WorkerMessagesSaidItem
  { workerMessagesSaidItemName :: Text,
    workerMessagesSaidItemSituation :: Text,
    workerMessagesSaidItemSaid :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerMessagesSaidItem where parseJSON = withObject "WorkerMessagesSaidItem" (\fields -> WorkerMessagesSaidItem <$> (fields .: "name") <*> (fields .: "situation") <*> (fields .: "said"))

instance ToJSON WorkerMessagesSaidItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (workerMessagesSaidItemName value))], [("situation", toJSON (workerMessagesSaidItemSituation value))], [("said", toJSON (workerMessagesSaidItemSaid value))]]))

data WorkerMessagesStopDetailsItem = WorkerMessagesStopDetailsItem
  { workerMessagesStopDetailsItemName :: Text,
    workerMessagesStopDetailsItemSituation :: Text,
    workerMessagesStopDetailsItemSaid :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerMessagesStopDetailsItem where parseJSON = withObject "WorkerMessagesStopDetailsItem" (\fields -> WorkerMessagesStopDetailsItem <$> (fields .: "name") <*> (fields .: "situation") <*> (fields .: "said"))

instance ToJSON WorkerMessagesStopDetailsItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (workerMessagesStopDetailsItemName value))], [("situation", toJSON (workerMessagesStopDetailsItemSituation value))], [("said", toJSON (workerMessagesStopDetailsItemSaid value))]]))

data WorkerMessagesWaitsItem = WorkerMessagesWaitsItem
  { workerMessagesWaitsItemName :: Text,
    workerMessagesWaitsItemSituation :: Text,
    workerMessagesWaitsItemSaid :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerMessagesWaitsItem where parseJSON = withObject "WorkerMessagesWaitsItem" (\fields -> WorkerMessagesWaitsItem <$> (fields .: "name") <*> (fields .: "situation") <*> (fields .: "said"))

instance ToJSON WorkerMessagesWaitsItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (workerMessagesWaitsItemName value))], [("situation", toJSON (workerMessagesWaitsItemSituation value))], [("said", toJSON (workerMessagesWaitsItemSaid value))]]))
