-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ListConversationsResponse (ListConversationsResponse (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationSummary
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ListConversationsResponse = ListConversationsResponse
  { listConversationsResponseConversations :: [ConversationSummary],
    listConversationsResponseTotal :: Integer,
    listConversationsResponseOffset :: Integer,
    listConversationsResponseLimit :: Integer
  }
  deriving (Eq, Show)

instance FromJSON ListConversationsResponse where parseJSON = checked "ListConversationsResponse" $ withObject "ListConversationsResponse" (\fields -> ListConversationsResponse <$> (fields .: "conversations") <*> (fields .: "total") <*> (fields .: "offset") <*> (fields .: "limit"))

instance ToJSON ListConversationsResponse where toJSON value = Object (KM.fromList (concat [[("conversations", toJSON (listConversationsResponseConversations value))], [("total", toJSON (listConversationsResponseTotal value))], [("offset", toJSON (listConversationsResponseOffset value))], [("limit", toJSON (listConversationsResponseLimit value))]]))

instance Held ListConversationsResponse where heldAs _ = Component "ListConversationsResponse"
