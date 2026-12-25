-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.Instrument (Instrument (..), InstrumentSettingsValue (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Scientific (Scientific)
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data Instrument = Instrument
  { instrumentName :: Text,
    instrumentProvider :: Maybe Text,
    instrumentVersion :: Maybe Text,
    instrumentSettings :: Maybe (KM.KeyMap InstrumentSettingsValue)
  }
  deriving (Eq, Show)

instance FromJSON Instrument where parseJSON = checked "Instrument" $ withObject "Instrument" (\fields -> Instrument <$> (fields .: "name") <*> optional fields "provider" <*> optional fields "version" <*> optional fields "settings")

instance ToJSON Instrument where toJSON value = Object (KM.fromList (concat [[("name", toJSON (instrumentName value))], optionalPair "provider" (instrumentProvider value), optionalPair "version" (instrumentVersion value), optionalPair "settings" (instrumentSettings value)]))

instance Held Instrument where heldAs _ = Component "Instrument"

data InstrumentSettingsValue = InstrumentSettingsValueNumber Scientific | InstrumentSettingsValueBoolean Bool | InstrumentSettingsValueText Text deriving (Eq, Show)

instance FromJSON InstrumentSettingsValue where parseJSON = \value -> readMember "InstrumentSettingsValue" [([Signature {signatureKind = NumberKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], InstrumentSettingsValueNumber <$> parseJSON value), ([Signature {signatureKind = BooleanKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], InstrumentSettingsValueBoolean <$> parseJSON value), ([Signature {signatureKind = TextKind, signatureRequired = [], signatureAllowed = Nothing, signatureFixed = [], signatureShape = Nothing, signatureValues = Nothing}], InstrumentSettingsValueText <$> parseJSON value)] value

instance ToJSON InstrumentSettingsValue where
  toJSON (InstrumentSettingsValueNumber value) = toJSON value
  toJSON (InstrumentSettingsValueBoolean value) = toJSON value
  toJSON (InstrumentSettingsValueText value) = toJSON value
