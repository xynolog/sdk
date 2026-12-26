-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ToolCallsMade (ToolCallsMade (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Agent
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.ToolCallMade
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ToolCallsMade = ToolCallsMade
  { toolCallsMadeSaid :: Maybe Text,
    toolCallsMadeCalls :: [ToolCallMade],
    toolCallsMadeBy :: Agent,
    toolCallsMadeInstrument :: Maybe [Instrument],
    toolCallsMadeCalled :: Text
  }
  deriving (Eq, Show)

instance FromJSON ToolCallsMade where parseJSON = checked "ToolCallsMade" $ withObject "ToolCallsMade" (\fields -> ToolCallsMade <$> optional fields "said" <*> (fields .: "calls") <*> (fields .: "by") <*> optional fields "instrument" <*> (fields .: "called"))

instance ToJSON ToolCallsMade where toJSON value = Object (KM.fromList (concat [optionalPair "said" (toolCallsMadeSaid value), [("calls", toJSON (toolCallsMadeCalls value))], [("by", toJSON (toolCallsMadeBy value))], optionalPair "instrument" (toolCallsMadeInstrument value), [("called", toJSON (toolCallsMadeCalled value))]]))

instance Held ToolCallsMade where heldAs _ = Component "ToolCallsMade"
