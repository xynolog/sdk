-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.BrowseConversationsRequest (BrowseConversationsRequest (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject)
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data BrowseConversationsRequest = BrowseConversationsRequest
  { browseConversationsRequestConversationIds :: Maybe [ConversationId],
    browseConversationsRequestOffset :: Maybe Integer,
    browseConversationsRequestLimit :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON BrowseConversationsRequest where parseJSON = checked "BrowseConversationsRequest" $ withObject "BrowseConversationsRequest" (\fields -> BrowseConversationsRequest <$> optional fields "conversationIds" <*> optional fields "offset" <*> optional fields "limit")

instance ToJSON BrowseConversationsRequest where toJSON value = Object (KM.fromList (concat [optionalPair "conversationIds" (browseConversationsRequestConversationIds value), optionalPair "offset" (browseConversationsRequestOffset value), optionalPair "limit" (browseConversationsRequestLimit value)]))

instance Held BrowseConversationsRequest where heldAs _ = Component "BrowseConversationsRequest"
