-- Generated from protocol/specs/src; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Generated.Models.LibrarianHealth (LibrarianHealth (..), LibrarianHealthActorsItem (..), librarianHealthActorsItemText, LibrarianHealthModels (..), LibrarianHealthStatus (..), librarianHealthStatusText, LibrarianHealthStores (..)) where

import Data.Aeson (FromJSON (..), ToJSON (..), Value (..), withObject, (.:))
import Data.Aeson.KeyMap qualified as KM
import Data.Text (Text)
import Xynolog.Internal.Codec
import Xynolog.Internal.Generated.Models.ConnectionState
import Xynolog.Internal.Generated.Models.KbDid
import Xynolog.Internal.Generated.Models.LibrarianModelAsked
import Xynolog.Internal.Generated.Models.LibrarianStoreAsked
import Xynolog.Internal.Held (Held (..), HeldAs (..))

data LibrarianHealth = LibrarianHealth
  { librarianHealthStatus :: LibrarianHealthStatus,
    librarianHealthKb :: KbDid,
    librarianHealthActors :: [LibrarianHealthActorsItem],
    librarianHealthStream :: ConnectionState,
    librarianHealthStores :: LibrarianHealthStores,
    librarianHealthModels :: LibrarianHealthModels
  }
  deriving (Eq, Show)

instance FromJSON LibrarianHealth where parseJSON = checked "LibrarianHealth" $ withObject "LibrarianHealth" (\fields -> LibrarianHealth <$> (fields .: "status") <*> (fields .: "kb") <*> (fields .: "actors") <*> (fields .: "stream") <*> (fields .: "stores") <*> (fields .: "models"))

instance ToJSON LibrarianHealth where toJSON value = Object (KM.fromList (concat [[("status", toJSON (librarianHealthStatus value))], [("kb", toJSON (librarianHealthKb value))], [("actors", toJSON (librarianHealthActors value))], [("stream", toJSON (librarianHealthStream value))], [("stores", toJSON (librarianHealthStores value))], [("models", toJSON (librarianHealthModels value))]]))

instance Held LibrarianHealth where heldAs _ = Component "LibrarianHealth"

data LibrarianHealthActorsItem = LibrarianHealthActorsItemMatcher | LibrarianHealthActorsItemGatherer deriving (Eq, Show)

instance FromJSON LibrarianHealthActorsItem where parseJSON = \value -> if value == String "matcher" then pure LibrarianHealthActorsItemMatcher else if value == String "gatherer" then pure LibrarianHealthActorsItemGatherer else fail "unknown enumeration member"

instance ToJSON LibrarianHealthActorsItem where
  toJSON LibrarianHealthActorsItemMatcher = String "matcher"
  toJSON LibrarianHealthActorsItemGatherer = String "gatherer"

librarianHealthActorsItemText :: LibrarianHealthActorsItem -> Text
librarianHealthActorsItemText LibrarianHealthActorsItemMatcher = "matcher"
librarianHealthActorsItemText LibrarianHealthActorsItemGatherer = "gatherer"

data LibrarianHealthModels = LibrarianHealthModels
  { librarianHealthModelsEmbedding :: LibrarianModelAsked,
    librarianHealthModelsMatcher :: LibrarianModelAsked,
    librarianHealthModelsGatherer :: LibrarianModelAsked
  }
  deriving (Eq, Show)

instance FromJSON LibrarianHealthModels where parseJSON = withObject "LibrarianHealthModels" (\fields -> LibrarianHealthModels <$> (fields .: "embedding") <*> (fields .: "matcher") <*> (fields .: "gatherer"))

instance ToJSON LibrarianHealthModels where toJSON value = Object (KM.fromList (concat [[("embedding", toJSON (librarianHealthModelsEmbedding value))], [("matcher", toJSON (librarianHealthModelsMatcher value))], [("gatherer", toJSON (librarianHealthModelsGatherer value))]]))

data LibrarianHealthStatus = LibrarianHealthStatusOk deriving (Eq, Show)

instance FromJSON LibrarianHealthStatus where parseJSON = \value -> if value == String "ok" then pure LibrarianHealthStatusOk else fail "unknown enumeration member"

instance ToJSON LibrarianHealthStatus where toJSON LibrarianHealthStatusOk = String "ok"

librarianHealthStatusText :: LibrarianHealthStatus -> Text
librarianHealthStatusText LibrarianHealthStatusOk = "ok"

data LibrarianHealthStores = LibrarianHealthStores
  { librarianHealthStoresGraph :: LibrarianStoreAsked,
    librarianHealthStoresVectors :: LibrarianStoreAsked
  }
  deriving (Eq, Show)

instance FromJSON LibrarianHealthStores where parseJSON = withObject "LibrarianHealthStores" (\fields -> LibrarianHealthStores <$> (fields .: "graph") <*> (fields .: "vectors"))

instance ToJSON LibrarianHealthStores where toJSON value = Object (KM.fromList (concat [[("graph", toJSON (librarianHealthStoresGraph value))], [("vectors", toJSON (librarianHealthStoresVectors value))]]))
