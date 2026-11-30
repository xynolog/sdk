-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.SearchState (SearchState (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data SearchState r = SearchState
  { searchStateResults :: [r],
    searchStateIsSearching :: Bool
  }
  deriving (Eq, Show)

instance (FromJSON r) => FromJSON (SearchState r) where parseJSON = checked "SearchState" $ withObject "SearchState" (\fields -> SearchState <$> (fields .: "results") <*> (fields .: "isSearching"))

instance (ToJSON r) => ToJSON (SearchState r) where toJSON value = Object (KM.fromList (concat [[("results", toJSON (searchStateResults value))], [("isSearching", toJSON (searchStateIsSearching value))]]))

instance Held (SearchState r) where heldAs _ = Component "SearchState"
