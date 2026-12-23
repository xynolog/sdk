-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.OriginLearned (OriginLearned (..), originLearnedText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data OriginLearned = OriginLearnedGiven | OriginLearnedRead | OriginLearnedStated deriving (Eq, Show)

instance FromJSON OriginLearned where parseJSON = checked "OriginLearned" $ \value -> if value == String "given" then pure OriginLearnedGiven else if value == String "read" then pure OriginLearnedRead else if value == String "stated" then pure OriginLearnedStated else fail "unknown enumeration member"

instance ToJSON OriginLearned where
  toJSON OriginLearnedGiven = String "given"
  toJSON OriginLearnedRead = String "read"
  toJSON OriginLearnedStated = String "stated"

originLearnedText :: OriginLearned -> Text
originLearnedText OriginLearnedGiven = "given"
originLearnedText OriginLearnedRead = "read"
originLearnedText OriginLearnedStated = "stated"

instance Held OriginLearned where heldAs _ = Component "OriginLearned"
