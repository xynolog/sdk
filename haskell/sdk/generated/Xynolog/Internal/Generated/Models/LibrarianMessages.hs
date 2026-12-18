-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LibrarianMessages (LibrarianMessages (..), WorkerMessagesBootItem (..), WorkerMessagesBootItemOwnBootRefusal (..), WorkerMessagesBootItemSharedBootRefusal (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec

data LibrarianMessages = LibrarianMessages
  { librarianMessagesComment :: Text,
    librarianMessagesBoot :: [WorkerMessagesBootItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianMessages where parseJSON = withObject "LibrarianMessages" (\fields -> LibrarianMessages <$> (fields .: "$comment") <*> (fields .: "boot"))

instance ToJSON LibrarianMessages where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (librarianMessagesComment value))], [("boot", toJSON (librarianMessagesBoot value))]]))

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
