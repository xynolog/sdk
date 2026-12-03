-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LibrarianAnswerFormats (LibrarianAnswerFormats (..), LibrarianAnswerFormatsFormatsItem (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)

data LibrarianAnswerFormats = LibrarianAnswerFormats
  { librarianAnswerFormatsComment :: Text,
    librarianAnswerFormatsFormats :: [LibrarianAnswerFormatsFormatsItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianAnswerFormats where parseJSON = withObject "LibrarianAnswerFormats" (\fields -> LibrarianAnswerFormats <$> (fields .: "$comment") <*> (fields .: "formats"))

instance ToJSON LibrarianAnswerFormats where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (librarianAnswerFormatsComment value))], [("formats", toJSON (librarianAnswerFormatsFormats value))]]))

data LibrarianAnswerFormatsFormatsItem = LibrarianAnswerFormatsFormatsItem
  { librarianAnswerFormatsFormatsItemName :: Text,
    librarianAnswerFormatsFormatsItemAbout :: Text,
    librarianAnswerFormatsFormatsItemElement :: Value
  }
  deriving (Eq, Show)

instance FromJSON LibrarianAnswerFormatsFormatsItem where parseJSON = withObject "LibrarianAnswerFormatsFormatsItem" (\fields -> LibrarianAnswerFormatsFormatsItem <$> (fields .: "name") <*> (fields .: "about") <*> (fields .: "element"))

instance ToJSON LibrarianAnswerFormatsFormatsItem where toJSON value = Object (KM.fromList (concat [[("name", toJSON (librarianAnswerFormatsFormatsItemName value))], [("about", toJSON (librarianAnswerFormatsFormatsItemAbout value))], [("element", toJSON (librarianAnswerFormatsFormatsItemElement value))]]))
