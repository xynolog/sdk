-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.Provider (Provider (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject)
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.SecretRef
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data Provider = Provider
  { providerBaseURL :: Maybe Text,
    providerApiKey :: Maybe SecretRef
  }
  deriving (Eq, Show)

instance FromJSON Provider where parseJSON = checked "Provider" $ withObject "Provider" (\fields -> Provider <$> optional fields "baseURL" <*> optional fields "apiKey")

instance ToJSON Provider where toJSON value = Object (KM.fromList (concat [optionalPair "baseURL" (providerBaseURL value), optionalPair "apiKey" (providerApiKey value)]))

instance Held Provider where heldAs _ = Component "Provider"
