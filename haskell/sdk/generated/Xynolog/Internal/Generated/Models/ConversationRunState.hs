-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConversationRunState (ConversationRunState (..), conversationRunStateText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ConversationRunState = ConversationRunStateOpen | ConversationRunStateAnswered | ConversationRunStateFailed | ConversationRunStateStopped deriving (Eq, Show)

instance FromJSON ConversationRunState where parseJSON = checked "ConversationRunState" $ \value -> if value == String "open" then pure ConversationRunStateOpen else if value == String "answered" then pure ConversationRunStateAnswered else if value == String "failed" then pure ConversationRunStateFailed else if value == String "stopped" then pure ConversationRunStateStopped else fail "unknown enumeration member"

instance ToJSON ConversationRunState where
  toJSON ConversationRunStateOpen = String "open"
  toJSON ConversationRunStateAnswered = String "answered"
  toJSON ConversationRunStateFailed = String "failed"
  toJSON ConversationRunStateStopped = String "stopped"

conversationRunStateText :: ConversationRunState -> Text
conversationRunStateText ConversationRunStateOpen = "open"
conversationRunStateText ConversationRunStateAnswered = "answered"
conversationRunStateText ConversationRunStateFailed = "failed"
conversationRunStateText ConversationRunStateStopped = "stopped"

instance Held ConversationRunState where heldAs _ = Component "ConversationRunState"
