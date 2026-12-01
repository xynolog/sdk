-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LibrarianPromptSuggestion (LibrarianPromptSuggestion (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data LibrarianPromptSuggestion = LibrarianPromptSuggestion
  { librarianPromptSuggestionSuggestion :: Text
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPromptSuggestion where parseJSON = checked "LibrarianPromptSuggestion" $ withObject "LibrarianPromptSuggestion" (\fields -> LibrarianPromptSuggestion <$> (fields .: "suggestion"))

instance ToJSON LibrarianPromptSuggestion where toJSON value = Object (KM.fromList (concat [[("suggestion", toJSON (librarianPromptSuggestionSuggestion value))]]))

instance Held LibrarianPromptSuggestion where heldAs _ = Component "LibrarianPromptSuggestion"
