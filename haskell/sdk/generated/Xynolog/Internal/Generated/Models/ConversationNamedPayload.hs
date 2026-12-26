-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConversationNamedPayload (ConversationNamedPayload (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ConversationNamedPayload = ConversationNamedPayload
  { conversationNamedPayloadConversationId :: ConversationId,
    conversationNamedPayloadName :: Text
  }
  deriving (Eq, Show)

instance FromJSON ConversationNamedPayload where parseJSON = checked "ConversationNamedPayload" $ withObject "ConversationNamedPayload" (\fields -> ConversationNamedPayload <$> (fields .: "conversationId") <*> (fields .: "name"))

instance ToJSON ConversationNamedPayload where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (conversationNamedPayloadConversationId value))], [("name", toJSON (conversationNamedPayloadName value))]]))

instance Held ConversationNamedPayload where heldAs _ = Component "ConversationNamedPayload"
