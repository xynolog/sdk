-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LibrarianStoreAsked (LibrarianStoreAsked (..), librarianStoreAskedText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data LibrarianStoreAsked = LibrarianStoreAskedAnswered | LibrarianStoreAskedFailed deriving (Eq, Show)

instance FromJSON LibrarianStoreAsked where parseJSON = checked "LibrarianStoreAsked" $ \value -> if value == String "answered" then pure LibrarianStoreAskedAnswered else if value == String "failed" then pure LibrarianStoreAskedFailed else fail "unknown enumeration member"

instance ToJSON LibrarianStoreAsked where
  toJSON LibrarianStoreAskedAnswered = String "answered"
  toJSON LibrarianStoreAskedFailed = String "failed"

librarianStoreAskedText :: LibrarianStoreAsked -> Text
librarianStoreAskedText LibrarianStoreAskedAnswered = "answered"
librarianStoreAskedText LibrarianStoreAskedFailed = "failed"

instance Held LibrarianStoreAsked where heldAs _ = Component "LibrarianStoreAsked"
