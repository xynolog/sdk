-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ServiceTelemetryMessages (ServiceTelemetryMessages (..), SmelterMessagesLoggedItem (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Generated.Models.LogLevel
import Xynolog.Internal.Generated.Models.ServiceEnvironmentBootRefusals

data ServiceTelemetryMessages = ServiceTelemetryMessages
  { serviceTelemetryMessagesComment :: Text,
    serviceTelemetryMessagesServices :: [ServiceTelemetryTelemetrySpansItemServicesItem],
    serviceTelemetryMessagesLogged :: [SmelterMessagesLoggedItem]
  }
  deriving (Eq, Show)

instance FromJSON ServiceTelemetryMessages where parseJSON = withObject "ServiceTelemetryMessages" (\fields -> ServiceTelemetryMessages <$> (fields .: "$comment") <*> (fields .: "services") <*> (fields .: "logged"))

instance ToJSON ServiceTelemetryMessages where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (serviceTelemetryMessagesComment value))], [("services", toJSON (serviceTelemetryMessagesServices value))], [("logged", toJSON (serviceTelemetryMessagesLogged value))]]))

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
