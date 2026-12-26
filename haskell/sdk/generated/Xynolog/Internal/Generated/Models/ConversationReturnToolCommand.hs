-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConversationReturnToolCommand (ConversationReturnToolCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.CallId
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.RunId
import Xynolog.Internal.Generated.Models.ToolCallOutcome
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ConversationReturnToolCommand = ConversationReturnToolCommand
  { conversationReturnToolCommandConversationId :: ConversationId,
    conversationReturnToolCommandRunId :: RunId,
    conversationReturnToolCommandCallId :: CallId,
    conversationReturnToolCommandOutcome :: ToolCallOutcome,
    conversationReturnToolCommandTold :: Text,
    conversationReturnToolCommandUserId :: Maybe UserId,
    conversationReturnToolCommandInstrument :: Maybe [Instrument]
  }
  deriving (Eq, Show)

instance FromJSON ConversationReturnToolCommand where parseJSON = checked "ConversationReturnToolCommand" $ withObject "ConversationReturnToolCommand" (\fields -> ConversationReturnToolCommand <$> (fields .: "conversationId") <*> (fields .: "runId") <*> (fields .: "callId") <*> (fields .: "outcome") <*> (fields .: "told") <*> optional fields "_userId" <*> optional fields "instrument")

instance ToJSON ConversationReturnToolCommand where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (conversationReturnToolCommandConversationId value))], [("runId", toJSON (conversationReturnToolCommandRunId value))], [("callId", toJSON (conversationReturnToolCommandCallId value))], [("outcome", toJSON (conversationReturnToolCommandOutcome value))], [("told", toJSON (conversationReturnToolCommandTold value))], optionalPair "_userId" (conversationReturnToolCommandUserId value), optionalPair "instrument" (conversationReturnToolCommandInstrument value)]))

instance Held ConversationReturnToolCommand where heldAs _ = Component "ConversationReturnToolCommand"
