-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ToolCall (ToolCall (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.CallId
import Xynolog.Internal.Generated.Models.ToolArguments
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ToolCall = ToolCall
  { toolCallCallId :: CallId,
    toolCallTool :: Text,
    toolCallArguments :: ToolArguments
  }
  deriving (Eq, Show)

instance FromJSON ToolCall where parseJSON = checked "ToolCall" $ withObject "ToolCall" (\fields -> ToolCall <$> (fields .: "callId") <*> (fields .: "tool") <*> (fields .: "arguments"))

instance ToJSON ToolCall where toJSON value = Object (KM.fromList (concat [[("callId", toJSON (toolCallCallId value))], [("tool", toJSON (toolCallTool value))], [("arguments", toJSON (toolCallArguments value))]]))

instance Held ToolCall where heldAs _ = Component "ToolCall"
