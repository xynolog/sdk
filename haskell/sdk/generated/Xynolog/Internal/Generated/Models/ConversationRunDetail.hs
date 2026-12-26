-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ConversationRunDetail (ConversationRunDetail (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConversationId
import Xynolog.Internal.Generated.Models.ConversationRun
import Xynolog.Internal.Generated.Models.ToolCallsMade
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ConversationRunDetail = ConversationRunDetail
  { conversationRunDetailConversationId :: ConversationId,
    conversationRunDetailRun :: ConversationRun,
    conversationRunDetailSteps :: [ToolCallsMade]
  }
  deriving (Eq, Show)

instance FromJSON ConversationRunDetail where parseJSON = checked "ConversationRunDetail" $ withObject "ConversationRunDetail" (\fields -> ConversationRunDetail <$> (fields .: "conversationId") <*> (fields .: "run") <*> (fields .: "steps"))

instance ToJSON ConversationRunDetail where toJSON value = Object (KM.fromList (concat [[("conversationId", toJSON (conversationRunDetailConversationId value))], [("run", toJSON (conversationRunDetailRun value))], [("steps", toJSON (conversationRunDetailSteps value))]]))

instance Held ConversationRunDetail where heldAs _ = Component "ConversationRunDetail"
