-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MadeAs (MadeAs (..), madeAsText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MadeAs = MadeAsMessage | MadeAsInstructions | MadeAsToolDefinitions deriving (Eq, Show)

instance FromJSON MadeAs where parseJSON = checked "MadeAs" $ \value -> if value == String "message" then pure MadeAsMessage else if value == String "instructions" then pure MadeAsInstructions else if value == String "tool-definitions" then pure MadeAsToolDefinitions else fail "unknown enumeration member"

instance ToJSON MadeAs where
  toJSON MadeAsMessage = String "message"
  toJSON MadeAsInstructions = String "instructions"
  toJSON MadeAsToolDefinitions = String "tool-definitions"

madeAsText :: MadeAs -> Text
madeAsText MadeAsMessage = "message"
madeAsText MadeAsInstructions = "instructions"
madeAsText MadeAsToolDefinitions = "tool-definitions"

instance Held MadeAs where heldAs _ = Component "MadeAs"
