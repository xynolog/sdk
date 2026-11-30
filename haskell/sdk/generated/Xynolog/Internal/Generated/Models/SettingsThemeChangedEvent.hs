-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.SettingsThemeChangedEvent (SettingsThemeChangedEvent (..), SettingsThemeChangedEventTheme (..), settingsThemeChangedEventThemeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data SettingsThemeChangedEvent = SettingsThemeChangedEvent
  { settingsThemeChangedEventTheme :: SettingsThemeChangedEventTheme
  }
  deriving (Eq, Show)

instance FromJSON SettingsThemeChangedEvent where parseJSON = checked "SettingsThemeChangedEvent" $ withObject "SettingsThemeChangedEvent" (\fields -> SettingsThemeChangedEvent <$> (fields .: "theme"))

instance ToJSON SettingsThemeChangedEvent where toJSON value = Object (KM.fromList (concat [[("theme", toJSON (settingsThemeChangedEventTheme value))]]))

instance Held SettingsThemeChangedEvent where heldAs _ = Component "SettingsThemeChangedEvent"

data SettingsThemeChangedEventTheme = SettingsThemeChangedEventThemeLight | SettingsThemeChangedEventThemeDark | SettingsThemeChangedEventThemeSystem deriving (Eq, Show)

instance FromJSON SettingsThemeChangedEventTheme where parseJSON = checked "SettingsThemeChangedEventTheme" $ \value -> if value == String "light" then pure SettingsThemeChangedEventThemeLight else if value == String "dark" then pure SettingsThemeChangedEventThemeDark else if value == String "system" then pure SettingsThemeChangedEventThemeSystem else fail "unknown enumeration member"

instance ToJSON SettingsThemeChangedEventTheme where
  toJSON SettingsThemeChangedEventThemeLight = String "light"
  toJSON SettingsThemeChangedEventThemeDark = String "dark"
  toJSON SettingsThemeChangedEventThemeSystem = String "system"

settingsThemeChangedEventThemeText :: SettingsThemeChangedEventTheme -> Text
settingsThemeChangedEventThemeText SettingsThemeChangedEventThemeLight = "light"
settingsThemeChangedEventThemeText SettingsThemeChangedEventThemeDark = "dark"
settingsThemeChangedEventThemeText SettingsThemeChangedEventThemeSystem = "system"
