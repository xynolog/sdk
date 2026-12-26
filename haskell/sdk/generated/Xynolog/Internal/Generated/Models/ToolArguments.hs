-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ToolArguments (ToolArguments (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ToolArgument
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype ToolArguments = ToolArguments {toolArgumentsValue :: KM.KeyMap ToolArgument} deriving (Eq, Show)

instance FromJSON ToolArguments where parseJSON = checked "ToolArguments" $ \value -> ToolArguments <$> parseJSON value

instance ToJSON ToolArguments where toJSON (ToolArguments value) = toJSON value

instance Held ToolArguments where heldAs _ = Component "ToolArguments"
