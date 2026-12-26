-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConversationId (ConversationId, conversationIdValue, mkConversationId) where

import Data.Aeson (FromJSON (..), ToJSON (..))
import Data.Aeson.Types (parseEither)
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

newtype ConversationId = ConversationId Text deriving (Eq, Ord, Show)

instance FromJSON ConversationId where parseJSON = checked "ConversationId" $ \value -> ConversationId <$> parseJSON value

instance ToJSON ConversationId where toJSON (ConversationId value) = toJSON value

conversationIdValue :: ConversationId -> Text
conversationIdValue (ConversationId value) = value

mkConversationId :: Text -> Either String ConversationId
mkConversationId value = parseEither parseJSON (toJSON value)

instance Held ConversationId where heldAs _ = Component "ConversationId"
