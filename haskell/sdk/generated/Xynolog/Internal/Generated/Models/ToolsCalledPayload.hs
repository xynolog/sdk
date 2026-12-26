-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ToolsCalledPayload (ToolsCalledPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Generated.Models.RunId
import Xynolog.Internal.Generated.Models.ToolCall
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ToolsCalledPayload = ToolsCalledPayload
  { toolsCalledPayloadConversationId :: ConversationId,
    toolsCalledPayloadRunId :: RunId,
    toolsCalledPayloadSaid :: Maybe Text,
    toolsCalledPayloadCalls :: [ToolCall]
  }
  deriving (Eq, Show)

instance FromJSON ToolsCalledPayload where parseJSON = checked "ToolsCalledPayload" $ withObject "ToolsCalledPayload" (\fields -> ToolsCalledPayload <$> (fields .: "conversationId") <*> (fields .: "runId") <*> optional fields "said" <*> (fields .: "calls"))

instance ToJSON ToolsCalledPayload where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (toolsCalledPayloadConversationId value))], [("runId", toJSON (toolsCalledPayloadRunId value))], optionalPair "said" (toolsCalledPayloadSaid value), [("calls", toJSON (toolsCalledPayloadCalls value))]]))

instance Held ToolsCalledPayload where heldAs _ = Component "ToolsCalledPayload"
