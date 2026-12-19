-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.ReferencedByFilters (ReferencedByFilters (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject)
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.Motivation
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data ReferencedByFilters = ReferencedByFilters
  { referencedByFiltersMotivation :: Maybe Motivation,
    referencedByFiltersOffset :: Maybe Integer,
    referencedByFiltersLimit :: Maybe Integer
  }
  deriving (Eq, Show)

instance FromJSON ReferencedByFilters where parseJSON = checked "ReferencedByFilters" $ withObject "ReferencedByFilters" (\fields -> ReferencedByFilters <$> optional fields "motivation" <*> optional fields "offset" <*> optional fields "limit")

instance ToJSON ReferencedByFilters where toJSON value = Object (KM.fromList (concat [optionalPair "motivation" (referencedByFiltersMotivation value), optionalPair "offset" (referencedByFiltersOffset value), optionalPair "limit" (referencedByFiltersLimit value)]))

instance Held ReferencedByFilters where heldAs _ = Component "ReferencedByFilters"
