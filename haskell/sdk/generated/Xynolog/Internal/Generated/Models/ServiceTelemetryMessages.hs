-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ServiceTelemetryMessages (ServiceTelemetryMessages (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Generated.Models.LibrarianMessages
import Xynolog.Internal.Generated.Models.ServiceEnvironmentBootRefusals

data ServiceTelemetryMessages = ServiceTelemetryMessages
  { serviceTelemetryMessagesComment :: Text,
    serviceTelemetryMessagesServices :: [ServiceTelemetryTelemetrySpansItemServicesItem],
    serviceTelemetryMessagesLogged :: [SmelterMessagesLoggedItem]
  }
  deriving (Eq, Show)

instance FromJSON ServiceTelemetryMessages where parseJSON = withObject "ServiceTelemetryMessages" (\fields -> ServiceTelemetryMessages <$> (fields .: "$comment") <*> (fields .: "services") <*> (fields .: "logged"))

instance ToJSON ServiceTelemetryMessages where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (serviceTelemetryMessagesComment value))], [("services", toJSON (serviceTelemetryMessagesServices value))], [("logged", toJSON (serviceTelemetryMessagesLogged value))]]))
