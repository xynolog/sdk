-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.InferenceProviderKeys (InferenceProviderKeys (..), InferenceProviderKeysProvidersValue (..), inferenceProviderKeysProvidersValueText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)

data InferenceProviderKeys = InferenceProviderKeys
  { inferenceProviderKeysComment :: Text,
    inferenceProviderKeysProviders :: KM.KeyMap InferenceProviderKeysProvidersValue
  }
  deriving (Eq, Show)

instance FromJSON InferenceProviderKeys where parseJSON = withObject "InferenceProviderKeys" (\fields -> InferenceProviderKeys <$> (fields .: "$comment") <*> (fields .: "providers"))

instance ToJSON InferenceProviderKeys where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (inferenceProviderKeysComment value))], [("providers", toJSON (inferenceProviderKeysProviders value))]]))

data InferenceProviderKeysProvidersValue = InferenceProviderKeysProvidersValueAlways | InferenceProviderKeysProvidersValueWhereSet | InferenceProviderKeysProvidersValueNever deriving (Eq, Show)

instance FromJSON InferenceProviderKeysProvidersValue where parseJSON = \value -> if value == String "always" then pure InferenceProviderKeysProvidersValueAlways else if value == String "where-set" then pure InferenceProviderKeysProvidersValueWhereSet else if value == String "never" then pure InferenceProviderKeysProvidersValueNever else fail "unknown enumeration member"

instance ToJSON InferenceProviderKeysProvidersValue where
  toJSON InferenceProviderKeysProvidersValueAlways = String "always"
  toJSON InferenceProviderKeysProvidersValueWhereSet = String "where-set"
  toJSON InferenceProviderKeysProvidersValueNever = String "never"

inferenceProviderKeysProvidersValueText :: InferenceProviderKeysProvidersValue -> Text
inferenceProviderKeysProvidersValueText InferenceProviderKeysProvidersValueAlways = "always"
inferenceProviderKeysProvidersValueText InferenceProviderKeysProvidersValueWhereSet = "where-set"
inferenceProviderKeysProvidersValueText InferenceProviderKeysProvidersValueNever = "never"
