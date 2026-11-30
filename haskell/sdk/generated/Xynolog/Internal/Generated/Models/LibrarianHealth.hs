-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LibrarianHealth (LibrarianHealth (..), LibrarianHealthActorsItem (..), librarianHealthActorsItemText, LibrarianHealthStatus (..), librarianHealthStatusText) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.KbDid
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data LibrarianHealth = LibrarianHealth
  { librarianHealthStatus :: LibrarianHealthStatus,
    librarianHealthKb :: KbDid,
    librarianHealthActors :: [LibrarianHealthActorsItem]
  }
  deriving (Eq, Show)

instance FromJSON LibrarianHealth where parseJSON = checked "LibrarianHealth" $ withObject "LibrarianHealth" (\fields -> LibrarianHealth <$> (fields .: "status") <*> (fields .: "kb") <*> (fields .: "actors"))

instance ToJSON LibrarianHealth where toJSON value = Object (KM.fromList (concat [[("status", toJSON (librarianHealthStatus value))], [("kb", toJSON (librarianHealthKb value))], [("actors", toJSON (librarianHealthActors value))]]))

instance Held LibrarianHealth where heldAs _ = Component "LibrarianHealth"

data LibrarianHealthActorsItem = LibrarianHealthActorsItemMatcher | LibrarianHealthActorsItemGatherer deriving (Eq, Show)

instance FromJSON LibrarianHealthActorsItem where parseJSON = checked "LibrarianHealthActorsItem" $ \value -> if value == String "matcher" then pure LibrarianHealthActorsItemMatcher else if value == String "gatherer" then pure LibrarianHealthActorsItemGatherer else fail "unknown enumeration member"

instance ToJSON LibrarianHealthActorsItem where
  toJSON LibrarianHealthActorsItemMatcher = String "matcher"
  toJSON LibrarianHealthActorsItemGatherer = String "gatherer"

librarianHealthActorsItemText :: LibrarianHealthActorsItem -> Text
librarianHealthActorsItemText LibrarianHealthActorsItemMatcher = "matcher"
librarianHealthActorsItemText LibrarianHealthActorsItemGatherer = "gatherer"

data LibrarianHealthStatus = LibrarianHealthStatusOk deriving (Eq, Show)

instance FromJSON LibrarianHealthStatus where parseJSON = checked "LibrarianHealthStatus" $ \value -> if value == String "ok" then pure LibrarianHealthStatusOk else fail "unknown enumeration member"

instance ToJSON LibrarianHealthStatus where toJSON LibrarianHealthStatusOk = String "ok"

librarianHealthStatusText :: LibrarianHealthStatus -> Text
librarianHealthStatusText LibrarianHealthStatusOk = "ok"
