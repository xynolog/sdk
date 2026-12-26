-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ToolCallOutcome (ToolCallOutcome (..), toolCallOutcomeText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ToolCallOutcome = ToolCallOutcomeReturned | ToolCallOutcomeFailed | ToolCallOutcomeDeclined deriving (Eq, Show)

instance FromJSON ToolCallOutcome where parseJSON = checked "ToolCallOutcome" $ \value -> if value == String "returned" then pure ToolCallOutcomeReturned else if value == String "failed" then pure ToolCallOutcomeFailed else if value == String "declined" then pure ToolCallOutcomeDeclined else fail "unknown enumeration member"

instance ToJSON ToolCallOutcome where
  toJSON ToolCallOutcomeReturned = String "returned"
  toJSON ToolCallOutcomeFailed = String "failed"
  toJSON ToolCallOutcomeDeclined = String "declined"

toolCallOutcomeText :: ToolCallOutcome -> Text
toolCallOutcomeText ToolCallOutcomeReturned = "returned"
toolCallOutcomeText ToolCallOutcomeFailed = "failed"
toolCallOutcomeText ToolCallOutcomeDeclined = "declined"

instance Held ToolCallOutcome where heldAs _ = Component "ToolCallOutcome"
