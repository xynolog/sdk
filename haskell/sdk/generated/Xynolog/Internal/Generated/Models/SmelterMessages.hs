-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.SmelterMessages (SmelterMessages (..), SmelterMessagesRefusalsItem (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Generated.Models.ServiceTelemetryMessages

data SmelterMessages = SmelterMessages
  { smelterMessagesComment :: Text,
    smelterMessagesRefusals :: [SmelterMessagesRefusalsItem],
    smelterMessagesLogged :: [SmelterMessagesLoggedItem]
  }
  deriving (Eq, Show)

instance FromJSON SmelterMessages where parseJSON = withObject "SmelterMessages" (\fields -> SmelterMessages <$> (fields .: "$comment") <*> (fields .: "refusals") <*> (fields .: "logged"))

instance ToJSON SmelterMessages where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (smelterMessagesComment value))], [("refusals", toJSON (smelterMessagesRefusals value))], [("logged", toJSON (smelterMessagesLogged value))]]))

data SmelterMessagesRefusalsItem = SmelterMessagesRefusalsItem
  { smelterMessagesRefusalsItemName :: Text,
    smelterMessagesRefusalsItemOperation :: Text,
    smelterMessagesRefusalsItemSituation :: Text,
    smelterMessagesRefusalsItemMessage :: Text
  }
  deriving (Eq, Show)

instance FromJSON SmelterMessagesRefusalsItem where parseJSON = withObject "SmelterMessagesRefusalsItem" (\fields -> SmelterMessagesRefusalsItem <$> (fields .: "name") <*> (fields .: "operation") <*> (fields .: "situation") <*> (fields .: "message"))

instance ToJSON SmelterMessagesRefusalsItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (smelterMessagesRefusalsItemName value))], [("operation", toJSON (smelterMessagesRefusalsItemOperation value))], [("situation", toJSON (smelterMessagesRefusalsItemSituation value))], [("message", toJSON (smelterMessagesRefusalsItemMessage value))]]))
