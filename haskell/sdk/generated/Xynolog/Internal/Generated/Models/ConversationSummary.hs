-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConversationSummary (ConversationSummary (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Agent
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ConversationSummary = ConversationSummary
  { conversationSummaryConversationId :: ConversationId,
    conversationSummaryTitle :: Text,
    conversationSummaryBegan :: Text,
    conversationSummaryLastAddedTo :: Text,
    conversationSummaryWriters :: [Agent]
  }
  deriving (Eq, Show)

instance FromJSON ConversationSummary where parseJSON = checked "ConversationSummary" $ withObject "ConversationSummary" (\fields -> ConversationSummary <$> (fields .: "conversationId") <*> (fields .: "title") <*> (fields .: "began") <*> (fields .: "lastAddedTo") <*> (fields .: "writers"))

instance ToJSON ConversationSummary where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (conversationSummaryConversationId value))], [("title", toJSON (conversationSummaryTitle value))], [("began", toJSON (conversationSummaryBegan value))], [("lastAddedTo", toJSON (conversationSummaryLastAddedTo value))], [("writers", toJSON (conversationSummaryWriters value))]]))

instance Held ConversationSummary where heldAs _ = Component "ConversationSummary"
