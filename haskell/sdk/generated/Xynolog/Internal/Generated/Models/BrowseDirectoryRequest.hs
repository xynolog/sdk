-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.BrowseDirectoryRequest (BrowseDirectoryRequest (..), BrowseDirectoryRequestSort (..), browseDirectoryRequestSortText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data BrowseDirectoryRequest = BrowseDirectoryRequest
  { browseDirectoryRequestPath :: Text,
    browseDirectoryRequestSort :: Maybe BrowseDirectoryRequestSort
  }
  deriving (Eq, Show)

instance FromJSON BrowseDirectoryRequest where parseJSON = checked "BrowseDirectoryRequest" $ withObject "BrowseDirectoryRequest" (\fields -> BrowseDirectoryRequest <$> (fields .: "path") <*> optional fields "sort")

instance ToJSON BrowseDirectoryRequest where toJSON value = Object (KM.fromList (concat [[("path", toJSON (browseDirectoryRequestPath value))], optionalPair "sort" (browseDirectoryRequestSort value)]))

instance Held BrowseDirectoryRequest where heldAs _ = Component "BrowseDirectoryRequest"

data BrowseDirectoryRequestSort = BrowseDirectoryRequestSortName | BrowseDirectoryRequestSortMtime | BrowseDirectoryRequestSortAnnotationCount deriving (Eq, Show)

instance FromJSON BrowseDirectoryRequestSort where parseJSON = checked "BrowseDirectoryRequestSort" $ \value -> if value == String "name" then pure BrowseDirectoryRequestSortName else if value == String "mtime" then pure BrowseDirectoryRequestSortMtime else if value == String "annotationCount" then pure BrowseDirectoryRequestSortAnnotationCount else fail "unknown enumeration member"

instance ToJSON BrowseDirectoryRequestSort where
  toJSON BrowseDirectoryRequestSortName = String "name"
  toJSON BrowseDirectoryRequestSortMtime = String "mtime"
  toJSON BrowseDirectoryRequestSortAnnotationCount = String "annotationCount"

browseDirectoryRequestSortText :: BrowseDirectoryRequestSort -> Text
browseDirectoryRequestSortText BrowseDirectoryRequestSortName = "name"
browseDirectoryRequestSortText BrowseDirectoryRequestSortMtime = "mtime"
browseDirectoryRequestSortText BrowseDirectoryRequestSortAnnotationCount = "annotationCount"
