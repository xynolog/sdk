-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConversationEndRunCommand (ConversationEndRunCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.RunEnd
import Xynolog.Internal.Generated.Models.RunId
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ConversationEndRunCommand = ConversationEndRunCommand
  { conversationEndRunCommandConversationId :: ConversationId,
    conversationEndRunCommandRunId :: RunId,
    conversationEndRunCommandOutcome :: RunEnd,
    conversationEndRunCommandReason :: Maybe Text,
    conversationEndRunCommandUserId :: Maybe UserId,
    conversationEndRunCommandInstrument :: Maybe [Instrument]
  }
  deriving (Eq, Show)

instance FromJSON ConversationEndRunCommand where parseJSON = checked "ConversationEndRunCommand" $ withObject "ConversationEndRunCommand" (\fields -> ConversationEndRunCommand <$> (fields .: "conversationId") <*> (fields .: "runId") <*> (fields .: "outcome") <*> optional fields "reason" <*> optional fields "_userId" <*> optional fields "instrument")

instance ToJSON ConversationEndRunCommand where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (conversationEndRunCommandConversationId value))], [("runId", toJSON (conversationEndRunCommandRunId value))], [("outcome", toJSON (conversationEndRunCommandOutcome value))], optionalPair "reason" (conversationEndRunCommandReason value), optionalPair "_userId" (conversationEndRunCommandUserId value), optionalPair "instrument" (conversationEndRunCommandInstrument value)]))

instance Held ConversationEndRunCommand where heldAs _ = Component "ConversationEndRunCommand"
