-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LibrarianFollowed (LibrarianFollowed (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)

data LibrarianFollowed = LibrarianFollowed
  { librarianFollowedComment :: Text,
    librarianFollowedSignals :: [Text]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianFollowed where parseJSON = withObject "LibrarianFollowed" (\fields -> LibrarianFollowed <$> (fields .: "$comment") <*> (fields .: "signals"))

instance ToJSON LibrarianFollowed where toJSON value = Object (KM.fromList (concat [[("$comment", toJSON (librarianFollowedComment value))], [("signals", toJSON (librarianFollowedSignals value))]]))
