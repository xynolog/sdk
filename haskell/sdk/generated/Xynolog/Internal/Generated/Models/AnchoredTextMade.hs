-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.AnchoredTextMade (AnchoredTextMade (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data AnchoredTextMade = AnchoredTextMade
  { anchoredTextMadeAnchoredText :: Text
  }
  deriving (Eq, Show)

instance FromJSON AnchoredTextMade where parseJSON = checked "AnchoredTextMade" $ withObject "AnchoredTextMade" (\fields -> AnchoredTextMade <$> (fields .: "anchoredText"))

instance ToJSON AnchoredTextMade where toJSON value = Object (KM.fromList (concat [[("anchoredText", toJSON (anchoredTextMadeAnchoredText value))]]))

instance Held AnchoredTextMade where heldAs _ = Component "AnchoredTextMade"
