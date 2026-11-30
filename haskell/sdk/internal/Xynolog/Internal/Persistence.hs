{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Persistence (CachePersistence (..), persister) where

import Data.Aeson (FromJSON, ToJSON, Value)
import Data.Aeson.Types (Parser)
import Data.Scientific (Scientific)
import Data.Text (Text)
import Data.Typeable (Typeable)
import Xynolog.Cache qualified as Cache
import Xynolog.Internal.Coupled qualified as Coupled
import Xynolog.Internal.Generated.CachePersistence (KeptQuery)
import Xynolog.Internal.Kept (cacheKey)
import Xynolog.SessionStorage qualified as Storage
import Xynolog.StoragePersister qualified as Stored

-- | What a client keeps for one person on one knowledge base, under the
-- keys session/stored.json gives the knowledge base's id and the person's key.
data CachePersistence = CachePersistence
  { cacheStorage :: Storage.SessionStorage,
    cacheKbId :: Text,
    cachePersonKey :: Text,
    -- | Epoch milliseconds supplied by the host. Protocol waits use BusOptions.
    cacheWallNow :: IO Scientific
  }

-- | A kept query's persister, whose every recorded save writes the places noted.
persister ::
  (ToJSON key, ToJSON value, FromJSON value, Typeable value) =>
  CachePersistence ->
  Coupled.Coupled ->
  KeptQuery ->
  (Value -> value -> Parser key) ->
  IO (Cache.CachePersister key value)
persister options coupled query =
  Stored.newStoragePersister
    ( Stored.StoragePersister
        (cacheStorage options)
        (cacheKey (cacheKbId options) (cachePersonKey options) query)
        (cacheWallNow options)
        (Coupled.written coupled)
    )
