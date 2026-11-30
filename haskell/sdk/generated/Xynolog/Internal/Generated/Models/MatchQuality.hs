-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MatchQuality (MatchQuality (..), matchQualityText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MatchQuality = MatchQualityNormalized | MatchQualityCaseInsensitive | MatchQualityFuzzy deriving (Eq, Show)

instance FromJSON MatchQuality where parseJSON = checked "MatchQuality" $ \value -> if value == String "normalized" then pure MatchQualityNormalized else if value == String "case-insensitive" then pure MatchQualityCaseInsensitive else if value == String "fuzzy" then pure MatchQualityFuzzy else fail "unknown enumeration member"

instance ToJSON MatchQuality where
  toJSON MatchQualityNormalized = String "normalized"
  toJSON MatchQualityCaseInsensitive = String "case-insensitive"
  toJSON MatchQualityFuzzy = String "fuzzy"

matchQualityText :: MatchQuality -> Text
matchQualityText MatchQualityNormalized = "normalized"
matchQualityText MatchQualityCaseInsensitive = "case-insensitive"
matchQualityText MatchQualityFuzzy = "fuzzy"

instance Held MatchQuality where heldAs _ = Component "MatchQuality"
