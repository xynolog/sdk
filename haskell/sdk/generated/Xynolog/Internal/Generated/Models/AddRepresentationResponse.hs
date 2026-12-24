-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.AddRepresentationResponse (AddRepresentationResponse (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Representation
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data AddRepresentationResponse = AddRepresentationResponse
  { addRepresentationResponseRepresentation :: Representation
  }
  deriving (Eq, Show)

instance FromJSON AddRepresentationResponse where parseJSON = checked "AddRepresentationResponse" $ withObject "AddRepresentationResponse" (\fields -> AddRepresentationResponse <$> (fields .: "representation"))

instance ToJSON AddRepresentationResponse where toJSON value = Object (KM.fromList (concat [[("representation", toJSON (addRepresentationResponseRepresentation value))]]))

instance Held AddRepresentationResponse where heldAs _ = Component "AddRepresentationResponse"
