-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConversationCallToolsCommand (ConversationCallToolsCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.RunId
import Xynolog.Internal.Generated.Models.ToolCall
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ConversationCallToolsCommand = ConversationCallToolsCommand
  { conversationCallToolsCommandConversationId :: ConversationId,
    conversationCallToolsCommandRunId :: RunId,
    conversationCallToolsCommandSaid :: Maybe Text,
    conversationCallToolsCommandCalls :: [ToolCall],
    conversationCallToolsCommandUserId :: Maybe UserId,
    conversationCallToolsCommandInstrument :: Maybe [Instrument]
  }
  deriving (Eq, Show)

instance FromJSON ConversationCallToolsCommand where parseJSON = checked "ConversationCallToolsCommand" $ withObject "ConversationCallToolsCommand" (\fields -> ConversationCallToolsCommand <$> (fields .: "conversationId") <*> (fields .: "runId") <*> optional fields "said" <*> (fields .: "calls") <*> optional fields "_userId" <*> optional fields "instrument")

instance ToJSON ConversationCallToolsCommand where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (conversationCallToolsCommandConversationId value))], [("runId", toJSON (conversationCallToolsCommandRunId value))], optionalPair "said" (conversationCallToolsCommandSaid value), [("calls", toJSON (conversationCallToolsCommandCalls value))], optionalPair "_userId" (conversationCallToolsCommandUserId value), optionalPair "instrument" (conversationCallToolsCommandInstrument value)]))

instance Held ConversationCallToolsCommand where heldAs _ = Component "ConversationCallToolsCommand"
