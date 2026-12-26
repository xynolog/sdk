-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ToolReturnedPayload (ToolReturnedPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.CallId
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Generated.Models.RunId
import Xynolog.Internal.Generated.Models.ToolCallOutcome
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ToolReturnedPayload = ToolReturnedPayload
  { toolReturnedPayloadConversationId :: ConversationId,
    toolReturnedPayloadRunId :: RunId,
    toolReturnedPayloadCallId :: CallId,
    toolReturnedPayloadOutcome :: ToolCallOutcome,
    toolReturnedPayloadTold :: Text
  }
  deriving (Eq, Show)

instance FromJSON ToolReturnedPayload where parseJSON = checked "ToolReturnedPayload" $ withObject "ToolReturnedPayload" (\fields -> ToolReturnedPayload <$> (fields .: "conversationId") <*> (fields .: "runId") <*> (fields .: "callId") <*> (fields .: "outcome") <*> (fields .: "told"))

instance ToJSON ToolReturnedPayload where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (toolReturnedPayloadConversationId value))], [("runId", toJSON (toolReturnedPayloadRunId value))], [("callId", toJSON (toolReturnedPayloadCallId value))], [("outcome", toJSON (toolReturnedPayloadOutcome value))], [("told", toJSON (toolReturnedPayloadTold value))]]))

instance Held ToolReturnedPayload where heldAs _ = Component "ToolReturnedPayload"
