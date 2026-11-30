-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ServiceIdentity (ServiceIdentity (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ServiceIdentity = ServiceIdentity
  { serviceIdentityIssuer :: Text
  }
  deriving (Eq, Show)

instance FromJSON ServiceIdentity where parseJSON = checked "ServiceIdentity" $ withObject "ServiceIdentity" (\fields -> ServiceIdentity <$> (fields .: "issuer"))

instance ToJSON ServiceIdentity where toJSON value = Object (KM.fromList (concat [[("issuer", toJSON (serviceIdentityIssuer value))]]))

instance Held ServiceIdentity where heldAs _ = Component "ServiceIdentity"
