-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.MatchSearchOptions (MatchSearchOptions (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject)
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data MatchSearchOptions = MatchSearchOptions
  { matchSearchOptionsLimit :: Maybe Integer,
    matchSearchOptionsUseSemanticScoring :: Maybe Bool
  }
  deriving (Eq, Show)

instance FromJSON MatchSearchOptions where parseJSON = checked "MatchSearchOptions" $ withObject "MatchSearchOptions" (\fields -> MatchSearchOptions <$> optional fields "limit" <*> optional fields "useSemanticScoring")

instance ToJSON MatchSearchOptions where toJSON value = Object (KM.fromList (concat [optionalPair "limit" (matchSearchOptionsLimit value), optionalPair "useSemanticScoring" (matchSearchOptionsUseSemanticScoring value)]))

instance Held MatchSearchOptions where heldAs _ = Component "MatchSearchOptions"
