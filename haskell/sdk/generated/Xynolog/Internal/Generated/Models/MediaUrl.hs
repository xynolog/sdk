-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MediaUrl (MediaUrl (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MediaUrl = MediaUrl
  { mediaUrlUrl :: Text,
    mediaUrlExpiresInSeconds :: Integer
  }
  deriving (Eq, Show)

instance FromJSON MediaUrl where parseJSON = checked "MediaUrl" $ withObject "MediaUrl" (\fields -> MediaUrl <$> (fields .: "url") <*> (fields .: "expiresInSeconds"))

instance ToJSON MediaUrl where toJSON value = Object (KM.fromList (concat [[("url", toJSON (mediaUrlUrl value))], [("expiresInSeconds", toJSON (mediaUrlExpiresInSeconds value))]]))

instance Held MediaUrl where heldAs _ = Component "MediaUrl"
