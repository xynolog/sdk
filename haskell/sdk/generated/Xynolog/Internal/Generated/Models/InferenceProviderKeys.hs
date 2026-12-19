-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.InferenceProviderKeys (InferenceProviderKeys (..), InferenceProviderKeysProvidersValue (..), InferenceProviderKeysProvidersValueKey (..), inferenceProviderKeysProvidersValueKeyText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Xynolog.Internal.Generated.Models.InferenceProvider

data InferenceProviderKeys = InferenceProviderKeys
  { inferenceProviderKeysComment :: Text,
    inferenceProviderKeysProviders :: Map.Map InferenceProvider InferenceProviderKeysProvidersValue
  }
  deriving (Eq, Show)

instance FromJSON InferenceProviderKeys where parseJSON = withObject "InferenceProviderKeys" (\fields -> InferenceProviderKeys <$> (fields .: "$comment") <*> (fields .: "providers"))

instance ToJSON InferenceProviderKeys where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (inferenceProviderKeysComment value))], [("providers", toJSON (inferenceProviderKeysProviders value))]]))

data InferenceProviderKeysProvidersValue = InferenceProviderKeysProvidersValue
  { inferenceProviderKeysProvidersValueKey :: InferenceProviderKeysProvidersValueKey,
    inferenceProviderKeysProvidersValueCalled :: Text
  }
  deriving (Eq, Show)

instance FromJSON InferenceProviderKeysProvidersValue where parseJSON = withObject "InferenceProviderKeysProvidersValue" (\fields -> InferenceProviderKeysProvidersValue <$> (fields .: "key") <*> (fields .: "called"))

instance ToJSON InferenceProviderKeysProvidersValue where toJSON value = Object (KM.fromList (concat [[("key", toJSON (inferenceProviderKeysProvidersValueKey value))], [("called", toJSON (inferenceProviderKeysProvidersValueCalled value))]]))

data InferenceProviderKeysProvidersValueKey = InferenceProviderKeysProvidersValueKeyAlways | InferenceProviderKeysProvidersValueKeyWhereSet | InferenceProviderKeysProvidersValueKeyNever deriving (Eq, Show)

instance FromJSON InferenceProviderKeysProvidersValueKey where parseJSON = \value -> if value == String "always" then pure InferenceProviderKeysProvidersValueKeyAlways else if value == String "where-set" then pure InferenceProviderKeysProvidersValueKeyWhereSet else if value == String "never" then pure InferenceProviderKeysProvidersValueKeyNever else fail "unknown enumeration member"

instance ToJSON InferenceProviderKeysProvidersValueKey where
  toJSON InferenceProviderKeysProvidersValueKeyAlways = String "always"
  toJSON InferenceProviderKeysProvidersValueKeyWhereSet = String "where-set"
  toJSON InferenceProviderKeysProvidersValueKeyNever = String "never"

inferenceProviderKeysProvidersValueKeyText :: InferenceProviderKeysProvidersValueKey -> Text
inferenceProviderKeysProvidersValueKeyText InferenceProviderKeysProvidersValueKeyAlways = "always"
inferenceProviderKeysProvidersValueKeyText InferenceProviderKeysProvidersValueKeyWhereSet = "where-set"
inferenceProviderKeysProvidersValueKeyText InferenceProviderKeysProvidersValueKeyNever = "never"
