-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LibrarianMessages (LibrarianMessages (..), SmelterMessagesLoggedItem (..), WorkerMessagesBootItem (..), WorkerMessagesBootItemOwnBootRefusal (..), WorkerMessagesBootItemSharedBootRefusal (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ArchivistMessages
import Xynolog.Internal.Generated.Models.LogLevel

data LibrarianMessages = LibrarianMessages
  { librarianMessagesComment :: Text,
    librarianMessagesBoot :: [WorkerMessagesBootItem],
    librarianMessagesFailures :: [ArchivistMessagesUnsentItem],
    librarianMessagesLogged :: [SmelterMessagesLoggedItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianMessages where parseJSON = withObject "LibrarianMessages" (\fields -> LibrarianMessages <$> (fields .: "$comment") <*> (fields .: "boot") <*> (fields .: "failures") <*> (fields .: "logged"))

instance ToJSON LibrarianMessages where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (librarianMessagesComment value))], [("boot", toJSON (librarianMessagesBoot value))], [("failures", toJSON (librarianMessagesFailures value))], [("logged", toJSON (librarianMessagesLogged value))]]))

data SmelterMessagesLoggedItem = SmelterMessagesLoggedItem
  { smelterMessagesLoggedItemName :: Text,
    smelterMessagesLoggedItemLevel :: LogLevel,
    smelterMessagesLoggedItemSituation :: Text,
    smelterMessagesLoggedItemMessage :: Text,
    smelterMessagesLoggedItemFields :: KM.KeyMap Text,
    smelterMessagesLoggedItemCarries :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON SmelterMessagesLoggedItem where parseJSON = withObject "SmelterMessagesLoggedItem" (\fields -> SmelterMessagesLoggedItem <$> (fields .: "name") <*> (fields .: "level") <*> (fields .: "situation") <*> (fields .: "message") <*> (fields .: "fields") <*> (fields .: "carries"))

instance ToJSON SmelterMessagesLoggedItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (smelterMessagesLoggedItemName value))], [("level", toJSON (smelterMessagesLoggedItemLevel value))], [("situation", toJSON (smelterMessagesLoggedItemSituation value))], [("message", toJSON (smelterMessagesLoggedItemMessage value))], [("fields", toJSON (smelterMessagesLoggedItemFields value))], [("carries", toJSON (smelterMessagesLoggedItemCarries value))]]))

data WorkerMessagesBootItem = WorkerMessagesBootItemOwnBootRefusal WorkerMessagesBootItemOwnBootRefusal | WorkerMessagesBootItemSharedBootRefusal WorkerMessagesBootItemSharedBootRefusal deriving (Eq, Show)

instance FromJSON WorkerMessagesBootItem where parseJSON = \value -> readMember "WorkerMessagesBootItem" [([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "situation", "refusal"], signatureAllowed = Just ["name", "situation", "refusal"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerMessagesBootItemOwnBootRefusal <$> parseJSON value), ([Signature {signatureKind = ObjectKind, signatureRequired = ["name", "situation", "bootRefusal"], signatureAllowed = Just ["name", "situation", "bootRefusal"], signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], WorkerMessagesBootItemSharedBootRefusal <$> parseJSON value)] value

instance ToJSON WorkerMessagesBootItem where
  toJSON (WorkerMessagesBootItemOwnBootRefusal value) = toJSON value
  toJSON (WorkerMessagesBootItemSharedBootRefusal value) = toJSON value

data WorkerMessagesBootItemOwnBootRefusal = MkWorkerMessagesBootItemOwnBootRefusal
  { workerMessagesBootItemOwnBootRefusalName :: Text,
    workerMessagesBootItemOwnBootRefusalSituation :: Text,
    workerMessagesBootItemOwnBootRefusalRefusal :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerMessagesBootItemOwnBootRefusal where parseJSON = withObject "WorkerMessagesBootItemOwnBootRefusal" (\fields -> MkWorkerMessagesBootItemOwnBootRefusal <$> (fields .: "name") <*> (fields .: "situation") <*> (fields .: "refusal"))

instance ToJSON WorkerMessagesBootItemOwnBootRefusal where toJSON value = Object (KM.fromList (concat [[("name", toJSON (workerMessagesBootItemOwnBootRefusalName value))], [("situation", toJSON (workerMessagesBootItemOwnBootRefusalSituation value))], [("refusal", toJSON (workerMessagesBootItemOwnBootRefusalRefusal value))]]))

data WorkerMessagesBootItemSharedBootRefusal = MkWorkerMessagesBootItemSharedBootRefusal
  { workerMessagesBootItemSharedBootRefusalName :: Text,
    workerMessagesBootItemSharedBootRefusalSituation :: Text,
    workerMessagesBootItemSharedBootRefusalBootRefusal :: Text
  }
  deriving (Eq, Show)

instance FromJSON WorkerMessagesBootItemSharedBootRefusal where parseJSON = withObject "WorkerMessagesBootItemSharedBootRefusal" (\fields -> MkWorkerMessagesBootItemSharedBootRefusal <$> (fields .: "name") <*> (fields .: "situation") <*> (fields .: "bootRefusal"))

instance ToJSON WorkerMessagesBootItemSharedBootRefusal where toJSON value = Object (KM.fromList (concat [[("name", toJSON (workerMessagesBootItemSharedBootRefusalName value))], [("situation", toJSON (workerMessagesBootItemSharedBootRefusalSituation value))], [("bootRefusal", toJSON (workerMessagesBootItemSharedBootRefusalBootRefusal value))]]))
