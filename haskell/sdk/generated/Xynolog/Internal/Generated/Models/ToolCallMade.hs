-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ToolCallMade (ToolCallMade (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.CallId
import Xynolog.Internal.Generated.Models.ToolArguments
import Xynolog.Internal.Generated.Models.ToolCallResult
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ToolCallMade = ToolCallMade
  { toolCallMadeCallId :: CallId,
    toolCallMadeTool :: Text,
    toolCallMadeArguments :: ToolArguments,
    toolCallMadeResult :: Maybe ToolCallResult
  }
  deriving (Eq, Show)

instance FromJSON ToolCallMade where parseJSON = checked "ToolCallMade" $ withObject "ToolCallMade" (\fields -> ToolCallMade <$> (fields .: "callId") <*> (fields .: "tool") <*> (fields .: "arguments") <*> optional fields "result")

instance ToJSON ToolCallMade where toJSON value = Object (KM.fromList (concat [[("callId", toJSON (toolCallMadeCallId value))], [("tool", toJSON (toolCallMadeTool value))], [("arguments", toJSON (toolCallMadeArguments value))], optionalPair "result" (toolCallMadeResult value)]))

instance Held ToolCallMade where heldAs _ = Component "ToolCallMade"
