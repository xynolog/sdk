-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MarkNameConversationCommand (MarkNameConversationCommand (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Generated.Models.Instrument
import Xynolog.Internal.Generated.Models.UserId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MarkNameConversationCommand = MarkNameConversationCommand
  { markNameConversationCommandConversationId :: ConversationId,
    markNameConversationCommandName :: Text,
    markNameConversationCommandUserId :: Maybe UserId,
    markNameConversationCommandInstrument :: Maybe [Instrument]
  }
  deriving (Eq, Show)

instance FromJSON MarkNameConversationCommand where parseJSON = checked "MarkNameConversationCommand" $ withObject "MarkNameConversationCommand" (\fields -> MarkNameConversationCommand <$> (fields .: "conversationId") <*> (fields .: "name") <*> optional fields "_userId" <*> optional fields "instrument")

instance ToJSON MarkNameConversationCommand where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (markNameConversationCommandConversationId value))], [("name", toJSON (markNameConversationCommandName value))], optionalPair "_userId" (markNameConversationCommandUserId value), optionalPair "instrument" (markNameConversationCommandInstrument value)]))

instance Held MarkNameConversationCommand where heldAs _ = Component "MarkNameConversationCommand"
