-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.Conversation (Conversation (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Generated.Models.ConversationRun
import Xynolog.Internal.Generated.Models.ConversationTurn
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data Conversation = Conversation
  { conversationConversationId :: ConversationId,
    conversationTitle :: Text,
    conversationName :: Maybe Text,
    conversationTurns :: [ConversationTurn],
    conversationRuns :: [ConversationRun]
  }
  deriving (Eq, Show)

instance FromJSON Conversation where parseJSON = checked "Conversation" $ withObject "Conversation" (\fields -> Conversation <$> (fields .: "conversationId") <*> (fields .: "title") <*> optional fields "name" <*> (fields .: "turns") <*> (fields .: "runs"))

instance ToJSON Conversation where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (conversationConversationId value))], [("title", toJSON (conversationTitle value))], optionalPair "name" (conversationName value), [("turns", toJSON (conversationTurns value))], [("runs", toJSON (conversationRuns value))]]))

instance Held Conversation where heldAs _ = Component "Conversation"
