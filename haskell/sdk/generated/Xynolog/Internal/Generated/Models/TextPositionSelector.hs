-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.TextPositionSelector (TextPositionSelector (..), TextPositionSelectorType (..), textPositionSelectorTypeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data TextPositionSelector = TextPositionSelector
  { textPositionSelectorType :: TextPositionSelectorType,
    textPositionSelectorStart :: Integer,
    textPositionSelectorEnd :: Integer
  }
  deriving (Eq, Show)

instance FromJSON TextPositionSelector where parseJSON = checked "TextPositionSelector" $ withObject "TextPositionSelector" (\fields -> TextPositionSelector <$> (fields .: "type") <*> (fields .: "start") <*> (fields .: "end"))

instance ToJSON TextPositionSelector where toJSON value = Object (KM.fromList (concat [[("type", toJSON (textPositionSelectorType value))], [("start", toJSON (textPositionSelectorStart value))], [("end", toJSON (textPositionSelectorEnd value))]]))

instance Held TextPositionSelector where heldAs _ = Component "TextPositionSelector"

data TextPositionSelectorType = TextPositionSelectorTypeTextPositionSelector deriving (Eq, Show)

instance FromJSON TextPositionSelectorType where parseJSON = checked "TextPositionSelectorType" $ \value -> if value == String "TextPositionSelector" then pure TextPositionSelectorTypeTextPositionSelector else fail "unknown enumeration member"

instance ToJSON TextPositionSelectorType where toJSON TextPositionSelectorTypeTextPositionSelector = String "TextPositionSelector"

textPositionSelectorTypeText :: TextPositionSelectorType -> Text
textPositionSelectorTypeText TextPositionSelectorTypeTextPositionSelector = "TextPositionSelector"
