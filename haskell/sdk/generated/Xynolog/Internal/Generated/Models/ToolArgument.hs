-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ToolArgument (ToolArgument (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype ToolArgument = ToolArgument {toolArgumentValue :: Value} deriving (Eq, Show)

instance FromJSON ToolArgument where parseJSON = checked "ToolArgument" $ \value -> ToolArgument <$> parseJSON value

instance ToJSON ToolArgument where toJSON (ToolArgument value) = toJSON value

instance Held ToolArgument where heldAs _ = Component "ToolArgument"
