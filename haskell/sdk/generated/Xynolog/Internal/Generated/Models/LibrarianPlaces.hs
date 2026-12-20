-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LibrarianPlaces (LibrarianPlaces (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)

data LibrarianPlaces = LibrarianPlaces
  { librarianPlacesComment :: Text,
    librarianPlacesRequests :: [Text],
    librarianPlacesAtOnce :: Integer,
    librarianPlacesWaiting :: Integer
  }
  deriving (Eq, Show)

instance FromJSON LibrarianPlaces where parseJSON = withObject "LibrarianPlaces" (\fields -> LibrarianPlaces <$> (fields .: "$comment") <*> (fields .: "requests") <*> (fields .: "atOnce") <*> (fields .: "waiting"))

instance ToJSON LibrarianPlaces where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (librarianPlacesComment value))], [("requests", toJSON (librarianPlacesRequests value))], [("atOnce", toJSON (librarianPlacesAtOnce value))], [("waiting", toJSON (librarianPlacesWaiting value))]]))
