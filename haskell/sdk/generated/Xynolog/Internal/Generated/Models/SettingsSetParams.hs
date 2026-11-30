-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.SettingsSetParams (SettingsSetParams (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ApiVersion
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data SettingsSetParams = SettingsSetParams
  { settingsSetParamsApiVersion :: ApiVersion,
    settingsSetParamsName :: Text,
    settingsSetParamsDefault :: Maybe Bool,
    settingsSetParamsRoot :: Maybe Text,
    settingsSetParamsValue :: Text
  }
  deriving (Eq, Show)

instance FromJSON SettingsSetParams where parseJSON = checked "SettingsSetParams" $ withObject "SettingsSetParams" (\fields -> SettingsSetParams <$> (fields .: "apiVersion") <*> (fields .: "name") <*> optional fields "default" <*> optional fields "root" <*> (fields .: "value"))

instance ToJSON SettingsSetParams where toJSON value = Object (KM.fromList (concat [[("apiVersion", toJSON (settingsSetParamsApiVersion value))], [("name", toJSON (settingsSetParamsName value))], optionalPair "default" (settingsSetParamsDefault value), optionalPair "root" (settingsSetParamsRoot value), [("value", toJSON (settingsSetParamsValue value))]]))

instance Held SettingsSetParams where heldAs _ = Component "SettingsSetParams"
