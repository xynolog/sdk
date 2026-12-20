-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LibrarianModelAsked (LibrarianModelAsked (..), librarianModelAskedText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..))
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data LibrarianModelAsked = LibrarianModelAskedUnasked | LibrarianModelAskedAnswered | LibrarianModelAskedFailed deriving (Eq, Show)

instance FromJSON LibrarianModelAsked where parseJSON = checked "LibrarianModelAsked" $ \value -> if value == String "unasked" then pure LibrarianModelAskedUnasked else if value == String "answered" then pure LibrarianModelAskedAnswered else if value == String "failed" then pure LibrarianModelAskedFailed else fail "unknown enumeration member"

instance ToJSON LibrarianModelAsked where
  toJSON LibrarianModelAskedUnasked = String "unasked"
  toJSON LibrarianModelAskedAnswered = String "answered"
  toJSON LibrarianModelAskedFailed = String "failed"

librarianModelAskedText :: LibrarianModelAsked -> Text
librarianModelAskedText LibrarianModelAskedUnasked = "unasked"
librarianModelAskedText LibrarianModelAskedAnswered = "answered"
librarianModelAskedText LibrarianModelAskedFailed = "failed"

instance Held LibrarianModelAsked where heldAs _ = Component "LibrarianModelAsked"
