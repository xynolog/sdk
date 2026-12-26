-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.GivenTextKind (GivenTextKind (..), givenTextKindText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data GivenTextKind = GivenTextKindInstructions | GivenTextKindToolDefinitions deriving (Eq, Show)

instance FromJSON GivenTextKind where parseJSON = checked "GivenTextKind" $ \value -> if value == String "instructions" then pure GivenTextKindInstructions else if value == String "tool-definitions" then pure GivenTextKindToolDefinitions else fail "unknown enumeration member"

instance ToJSON GivenTextKind where
  toJSON GivenTextKindInstructions = String "instructions"
  toJSON GivenTextKindToolDefinitions = String "tool-definitions"

givenTextKindText :: GivenTextKind -> Text
givenTextKindText GivenTextKindInstructions = "instructions"
givenTextKindText GivenTextKindToolDefinitions = "tool-definitions"

instance Held GivenTextKind where heldAs _ = Component "GivenTextKind"
