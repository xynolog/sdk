-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConversationReference (ConversationReference (..), ConversationReferenceKind (..), conversationReferenceKindText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ConversationReference = ConversationReference
  { conversationReferenceKind :: ConversationReferenceKind,
    conversationReferenceConversationId :: ConversationId,
    conversationReferenceTitle :: Maybe Text
  }
  deriving (Eq, Show)

instance FromJSON ConversationReference where parseJSON = checked "ConversationReference" $ withObject "ConversationReference" (\fields -> ConversationReference <$> (fields .: "kind") <*> (fields .: "conversationId") <*> optional fields "title")

instance ToJSON ConversationReference where toJSON value = Object (KM.fromList (concat [[("kind", toJSON (conversationReferenceKind value))], [("conversationId", toJSON (conversationReferenceConversationId value))], optionalPair "title" (conversationReferenceTitle value)]))

instance Held ConversationReference where heldAs _ = Component "ConversationReference"

data ConversationReferenceKind = ConversationReferenceKindConversation deriving (Eq, Show)

instance FromJSON ConversationReferenceKind where parseJSON = \value -> if value == String "conversation" then pure ConversationReferenceKindConversation else fail "unknown enumeration member"

instance ToJSON ConversationReferenceKind where toJSON ConversationReferenceKindConversation = String "conversation"

conversationReferenceKindText :: ConversationReferenceKind -> Text
conversationReferenceKindText ConversationReferenceKindConversation = "conversation"
