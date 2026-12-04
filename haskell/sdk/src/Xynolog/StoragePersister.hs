{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

-- | A kept query's cache document, session/stored.json's @cacheDocument@, over
-- the host's atomic storage. A document larger than @maxStoredBytesCount@ bytes
-- of UTF-8 loses the entries received longest ago, until it fits.
module Xynolog.StoragePersister (StoragePersister (..), Held, newStoragePersister) where

import Control.Concurrent.MVar (modifyMVar, newMVar)
import Data.Aeson (FromJSON, Result (..), ToJSON, Value, fromJSON, toJSON)
import Data.Aeson.Types (Parser, parseEither)
import Data.ByteString.Lazy qualified as Lazy
import Data.List (sortOn)
import Data.Map.Strict qualified as Map
import Data.Proxy (Proxy (..))
import Data.Scientific (Scientific)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import Xynolog.Internal.Cache qualified as Cache
import Xynolog.Internal.CacheDocument (CacheDocument (..))
import Xynolog.Internal.Held (Held (..))
import Xynolog.Internal.ReadJson (readJson)
import Xynolog.Internal.Required qualified as Required
import Xynolog.SessionStorage qualified as Storage
import Xynolog.Timing qualified as Timing
import Xynolog.WireJson (wireJson)

data StoragePersister = StoragePersister
  { persisterStorage :: Storage.SessionStorage,
    persisterStorageKey :: Text,
    -- | Epoch milliseconds from the host's clock, rounded to a whole number for
    -- each stamp. An entry whose value is unchanged keeps its stamp.
    persisterWallNow :: IO Scientific,
    -- | Run after each save its cache has recorded.
    persisterSaved :: IO ()
  }

-- | A restored key may need a routing hint from its value. For ordinary keys
-- pass @\key _ -> parseJSON key@. A document whose structure is not a cache
-- document's keeps nothing. Each stored value is held to the Required table
-- as its type's shape states it, and its read decoded; an entry whose value
-- has a fault, or whose key or value does not decode, is skipped. A value
-- type is 'Held', a shape of the protocol, and a persister of any other does
-- not compile.
newStoragePersister ::
  forall key value.
  (ToJSON key, ToJSON value, FromJSON value, Held value) =>
  StoragePersister -> (Value -> value -> Parser key) -> IO (Cache.CachePersister key value)
newStoragePersister options decodeKey = do
  let shape = Required.heldShape (heldAs (Proxy :: Proxy value))
  stamps <- newMVar Map.empty
  let keyId = decodeUtf8 . Lazy.toStrict . Cache.canonical
      entriesOf raw = case readJson (encodeUtf8 raw) of
        Left _ -> []
        Right (CacheDocument entries) ->
          [ (identity, parsed, key, value, at)
          | (key, value, at) <- entries,
            Right held <- [Required.readAs shape value],
            Success parsed <- [fromJSON held],
            Right identity <- [parseEither (decodeKey key) parsed]
          ]
      load = modifyMVar stamps $ \_ -> do
        raw <- Storage.get (persisterStorage options) (persisterStorageKey options)
        let kept = maybe [] entriesOf raw
        pure (Map.fromList [(keyId key, (written, at)) | (_, _, key, value, at) <- kept, Right written <- [wireJson value]], [(identity, parsed) | (identity, parsed, _, _, _) <- kept])
      -- A value or key with no JSON text refuses the save: nothing is written.
      save values = modifyMVar stamps $ \previous -> do
        now <- round <$> persisterWallNow options
        let record (key, value) = do
              written <- wireJson value
              let identity = toJSON key
                  at = case Map.lookup (keyId identity) previous of Just (prior, stamp) | prior == written -> stamp; _ -> now
              pure ((identity, toJSON value, at), written)
            fits document = toInteger (Lazy.length document) <= Timing.maxStoredBytesCount
            fit entries = do
              document <- wireJson (CacheDocument (map fst entries))
              case entries of
                _ : rest | not (fits document) -> fit rest
                _ -> pure (entries, document)
            retained = do
              records <- traverse record values
              whole <- wireJson (CacheDocument (map fst records))
              if fits whole then pure (records, whole) else fit (sortOn (\((_, _, at), _) -> at) records)
        (kept, document) <- either (ioError . userError . Text.unpack) pure retained
        Storage.set (persisterStorage options) (persisterStorageKey options) (decodeUtf8 (Lazy.toStrict document))
        pure (Map.fromList [(keyId identity, (written, at)) | ((identity, _, at), written) <- kept], ())
  pure (Cache.CachePersister load save (persisterSaved options))
