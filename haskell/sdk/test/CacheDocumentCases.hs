{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RankNTypes #-}
{-# LANGUAGE ScopedTypeVariables #-}

-- | The session cache table, run through each kept query's own persister over
-- an in-memory storage, under the keys session/stored.json gives.
module CacheDocumentCases (cacheDocumentCases) where

import Control.Concurrent.STM (STM, atomically, check, newTVarIO, readTVar, retry, writeTVar)
import Control.Monad (forM, forM_, unless, when)
import Data.Aeson (FromJSON, Result (..), ToJSON, Value (..), eitherDecodeStrict', encode, fromJSON, parseJSON, toJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString.Lazy qualified as Lazy
import Data.Foldable (toList)
import Data.Map.Strict qualified as Map
import Data.Proxy (Proxy (..))
import Data.Scientific (floatingOrInteger)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import System.Timeout (timeout)
import Xynolog.Cache qualified as Cache
import Xynolog.Internal.CacheDocument (Whole)
import Xynolog.Internal.Coupled qualified as Coupled
import Xynolog.Internal.Generated.CachePersistence (KeptQuery (..), keptQueryName)
import Xynolog.Internal.Generated.CacheRefresh qualified as Fact
import Xynolog.Internal.Held (Held)
import Xynolog.Internal.Kept qualified as Kept
import Xynolog.Internal.Persistence qualified as Persistence
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.SessionStorage qualified as Storage
import Xynolog.Types (AnnotationId, ResourceId, resourceIdValue)

type Using result =
  forall key value.
  (ToJSON key, FromJSON key, ToJSON value, FromJSON value, Eq value, Held value) =>
  Proxy key -> Proxy value -> IO result

-- | What each kept query's cache is keyed by and holds.
kept :: KeptQuery -> Using result -> IO result
kept Resource use = use (Proxy :: Proxy ResourceId) (Proxy :: Proxy Fact.ResourceValue)
kept Annotations use = use (Proxy :: Proxy ResourceId) (Proxy :: Proxy Fact.AnnotationsValue)
kept Annotation use = use (Proxy :: Proxy AnnotationId) (Proxy :: Proxy Fact.AnnotationValue)
kept EntityTypes use = use (Proxy :: Proxy Whole) (Proxy :: Proxy Fact.EntityTypesValue)
kept TagSchemas use = use (Proxy :: Proxy Whole) (Proxy :: Proxy Fact.TagSchemasValue)

kb, person :: Text
kb = "kb-cases"
person = "person-cases"

failure :: Text -> String -> IO result
failure name reason = ioError (userError (Text.unpack name ++ ": " ++ reason))

member :: Text -> Text -> Value -> IO Value
member name key (Object fields) = maybe (failure name ("states no " ++ Text.unpack key)) pure (KM.lookup (Key.fromText key) fields)
member name _ _ = failure name "is no object"

listOf :: Text -> Value -> IO [Value]
listOf _ (Array values) = pure (toList values)
listOf name _ = failure name "states no list"

decoded :: (FromJSON value) => Text -> Value -> IO value
decoded name value = case fromJSON value of
  Success parsed -> pure parsed
  Error reason -> failure name ("holds a value that is not the query's: " ++ reason)

-- | The text a case keeps under its key: `stored` as JSON, or `storedText` as it is.
storedText :: Text -> Maybe Value -> Maybe Text -> IO Text
storedText _ (Just value) Nothing = pure (decodeUtf8 (Lazy.toStrict (encode value)))
storedText _ Nothing (Just text) = pure text
storedText name _ _ = failure name "states not exactly one of stored and storedText"

-- | Key and value pairs compared as a map, the key by its JSON text.
asMap :: [(Value, Value)] -> Map.Map Text Value
asMap pairs = Map.fromList [(decodeUtf8 (Lazy.toStrict (encode key)), value) | (key, value) <- pairs]

-- | A table's entries, each its key and its value, as JSON.
entriesOf :: (ToJSON value) => (entry -> Text) -> (entry -> value) -> [entry] -> [(Value, Value)]
entriesOf key value entries = [(toJSON (key entry), toJSON (value entry)) | entry <- entries]

-- | The case's query, and the key its document is kept under, by the case's own name for it.
queryOf :: Text -> Text -> IO (KeptQuery, Text)
queryOf name queryName =
  case [query | query <- [minBound .. maxBound], keptQueryName query == queryName] of
    [query] -> pure (query, Kept.cacheKey kb person query)
    _ -> failure name ("names " ++ Text.unpack queryName ++ ", no kept query")

-- | The persister the client gives a kept query; its host's clock is not in whole milliseconds.
persisterOf ::
  (ToJSON key, FromJSON key, ToJSON value, FromJSON value, Held value) =>
  Storage.SessionStorage -> KeptQuery -> IO (Cache.CachePersister key value)
persisterOf storage query = do
  coupled <- Coupled.newCoupled storage (Kept.lastEventIdKey kb person)
  Persistence.persister
    (Persistence.CachePersistence storage kb person (pure 1800000000000.6))
    coupled
    query
    (\key _ -> parseJSON key)

-- | A load case of each kept query: its name, its query's, the text it keeps under the query's key, and the entries
-- the query's cache loads from it.
loadCase :: ProtocolData.SessionCacheCasesCasesItem -> IO ()
loadCase (ProtocolData.SessionCacheCasesCasesItemResource row) =
  loads
    (ProtocolData.sessionCacheCasesResourceName row)
    (ProtocolData.sessionCacheCasesResourceQuery row)
    (ProtocolData.sessionCacheCasesResourceStored row)
    (ProtocolData.sessionCacheCasesResourceStoredText row)
    (entriesOf ProtocolData.sessionCacheCasesKeptItemKey ProtocolData.sessionCacheCasesKeptItemValue (ProtocolData.sessionCacheCasesResourceKept row))
loadCase (ProtocolData.SessionCacheCasesCasesItemAnnotations row) =
  loads
    (ProtocolData.sessionCacheCasesAnnotationsName row)
    (ProtocolData.sessionCacheCasesAnnotationsQuery row)
    (ProtocolData.sessionCacheCasesAnnotationsStored row)
    (ProtocolData.sessionCacheCasesAnnotationsStoredText row)
    (entriesOf ProtocolData.sessionCacheCasesAnnotationsKeptItemKey ProtocolData.sessionCacheCasesAnnotationsKeptItemValue (ProtocolData.sessionCacheCasesAnnotationsKept row))
loadCase (ProtocolData.SessionCacheCasesCasesItemAnnotation row) =
  loads
    (ProtocolData.sessionCacheCasesAnnotationName row)
    (ProtocolData.sessionCacheCasesAnnotationQuery row)
    (ProtocolData.sessionCacheCasesAnnotationStored row)
    (ProtocolData.sessionCacheCasesAnnotationStoredText row)
    (entriesOf ProtocolData.sessionCacheCasesAnnotationKeptItemKey ProtocolData.sessionCacheCasesAnnotationKeptItemValue (ProtocolData.sessionCacheCasesAnnotationKept row))
loadCase (ProtocolData.SessionCacheCasesCasesItemEntityTypes row) =
  loads
    (ProtocolData.sessionCacheCasesEntityTypesName row)
    (ProtocolData.sessionCacheCasesEntityTypesQuery row)
    (ProtocolData.sessionCacheCasesEntityTypesStored row)
    (ProtocolData.sessionCacheCasesEntityTypesStoredText row)
    (entriesOf ProtocolData.sessionCacheCasesEntityTypesKeptItemKey ProtocolData.sessionCacheCasesEntityTypesKeptItemValue (ProtocolData.sessionCacheCasesEntityTypesKept row))
loadCase (ProtocolData.SessionCacheCasesCasesItemTagSchemas row) =
  loads
    (ProtocolData.sessionCacheCasesTagSchemasName row)
    (ProtocolData.sessionCacheCasesTagSchemasQuery row)
    (ProtocolData.sessionCacheCasesTagSchemasStored row)
    (ProtocolData.sessionCacheCasesTagSchemasStoredText row)
    (entriesOf ProtocolData.sessionCacheCasesTagSchemasKeptItemKey ProtocolData.sessionCacheCasesTagSchemasKeptItemValue (ProtocolData.sessionCacheCasesTagSchemasKept row))

loads :: Text -> Text -> Maybe Value -> Maybe Text -> [(Value, Value)] -> IO ()
loads name queryName stored stated expected = do
  (query, key) <- queryOf name queryName
  storage <- Storage.newMemoryStorage
  storedText name stored stated >>= Storage.set storage key
  loaded <-
    kept
      query
      ( \(_ :: Proxy key) (_ :: Proxy value) -> do
          persister <- persisterOf storage query :: IO (Cache.CachePersister key value)
          entries <- Cache.load persister
          pure [(toJSON identity, toJSON value) | (identity, value) <- entries]
      )
  unless (asMap loaded == asMap expected) (failure name ("kept " ++ show loaded))

-- | What a write case of each kept query hands [run]: its name, its query's, the entries its cache holds, and the
-- document written of them: its version and its entries.
type Writing = Text -> Text -> [(Value, Value)] -> Integer -> [(Value, Value)] -> IO ()

writeOf :: Writing -> ProtocolData.SessionCacheCasesWritesItem -> IO ()
writeOf run (ProtocolData.SessionCacheCasesWritesItemResource row) =
  let written = ProtocolData.sessionCacheCasesWritesItemResourceWritten row
   in run
        (ProtocolData.sessionCacheCasesWritesItemResourceName row)
        (ProtocolData.sessionCacheCasesWritesItemResourceQuery row)
        (entriesOf ProtocolData.sessionCacheCasesHeldItemKey ProtocolData.sessionCacheCasesHeldItemValue (ProtocolData.sessionCacheCasesWritesItemResourceHeld row))
        (ProtocolData.sessionCacheCasesWrittenVersion written)
        (entriesOf ProtocolData.sessionCacheCasesEntriesItemKey ProtocolData.sessionCacheCasesEntriesItemValue (ProtocolData.sessionCacheCasesWrittenEntries written))
writeOf run (ProtocolData.SessionCacheCasesWritesItemAnnotations row) =
  let written = ProtocolData.sessionCacheCasesWritesItemAnnotationsWritten row
   in run
        (ProtocolData.sessionCacheCasesWritesItemAnnotationsName row)
        (ProtocolData.sessionCacheCasesWritesItemAnnotationsQuery row)
        (entriesOf ProtocolData.sessionCacheCasesWritesItemAnnotationsHeldItemKey ProtocolData.sessionCacheCasesWritesItemAnnotationsHeldItemValue (ProtocolData.sessionCacheCasesWritesItemAnnotationsHeld row))
        (ProtocolData.sessionCacheCasesWritesItemAnnotationsWrittenVersion written)
        (entriesOf ProtocolData.sessionCacheCasesWrittenEntriesItemKey ProtocolData.sessionCacheCasesWrittenEntriesItemValue (ProtocolData.sessionCacheCasesWritesItemAnnotationsWrittenEntries written))
writeOf run (ProtocolData.SessionCacheCasesWritesItemAnnotation row) =
  let written = ProtocolData.sessionCacheCasesWritesItemAnnotationWritten row
   in run
        (ProtocolData.sessionCacheCasesWritesItemAnnotationName row)
        (ProtocolData.sessionCacheCasesWritesItemAnnotationQuery row)
        (entriesOf ProtocolData.sessionCacheCasesWritesItemAnnotationHeldItemKey ProtocolData.sessionCacheCasesWritesItemAnnotationHeldItemValue (ProtocolData.sessionCacheCasesWritesItemAnnotationHeld row))
        (ProtocolData.sessionCacheCasesWritesItemAnnotationWrittenVersion written)
        (entriesOf ProtocolData.sessionCacheCasesWritesItemAnnotationWrittenEntriesItemKey ProtocolData.sessionCacheCasesWritesItemAnnotationWrittenEntriesItemValue (ProtocolData.sessionCacheCasesWritesItemAnnotationWrittenEntries written))
writeOf run (ProtocolData.SessionCacheCasesWritesItemEntityTypes row) =
  let written = ProtocolData.sessionCacheCasesWritesItemEntityTypesWritten row
   in run
        (ProtocolData.sessionCacheCasesWritesItemEntityTypesName row)
        (ProtocolData.sessionCacheCasesWritesItemEntityTypesQuery row)
        (entriesOf ProtocolData.sessionCacheCasesWritesItemEntityTypesHeldItemKey ProtocolData.sessionCacheCasesWritesItemEntityTypesHeldItemValue (ProtocolData.sessionCacheCasesWritesItemEntityTypesHeld row))
        (ProtocolData.sessionCacheCasesWritesItemEntityTypesWrittenVersion written)
        (entriesOf ProtocolData.sessionCacheCasesWritesItemEntityTypesWrittenEntriesItemKey ProtocolData.sessionCacheCasesWritesItemEntityTypesWrittenEntriesItemValue (ProtocolData.sessionCacheCasesWritesItemEntityTypesWrittenEntries written))
writeOf run (ProtocolData.SessionCacheCasesWritesItemTagSchemas row) =
  let written = ProtocolData.sessionCacheCasesWritesItemTagSchemasWritten row
   in run
        (ProtocolData.sessionCacheCasesWritesItemTagSchemasName row)
        (ProtocolData.sessionCacheCasesWritesItemTagSchemasQuery row)
        (entriesOf ProtocolData.sessionCacheCasesWritesItemTagSchemasHeldItemKey ProtocolData.sessionCacheCasesWritesItemTagSchemasHeldItemValue (ProtocolData.sessionCacheCasesWritesItemTagSchemasHeld row))
        (ProtocolData.sessionCacheCasesWritesItemTagSchemasWrittenVersion written)
        (entriesOf ProtocolData.sessionCacheCasesWritesItemTagSchemasWrittenEntriesItemKey ProtocolData.sessionCacheCasesWritesItemTagSchemasWrittenEntriesItemValue (ProtocolData.sessionCacheCasesWritesItemTagSchemasWrittenEntries written))

refusedWriteOf :: Writing -> ProtocolData.SessionCacheCasesRefusedWritesItem -> IO ()
refusedWriteOf run (ProtocolData.SessionCacheCasesRefusedWritesItemResource row) =
  let written = ProtocolData.sessionCacheCasesRefusedWritesItemResourceWritten row
   in run
        (ProtocolData.sessionCacheCasesRefusedWritesItemResourceName row)
        (ProtocolData.sessionCacheCasesRefusedWritesItemResourceQuery row)
        (entriesOf ProtocolData.sessionCacheCasesRefusedWritesItemResourceHeldItemKey ProtocolData.sessionCacheCasesRefusedWritesItemResourceHeldItemValue (ProtocolData.sessionCacheCasesRefusedWritesItemResourceHeld row))
        (ProtocolData.sessionCacheCasesRefusedWritesItemResourceWrittenVersion written)
        (entriesOf ProtocolData.sessionCacheCasesRefusedWritesItemResourceWrittenEntriesItemKey ProtocolData.sessionCacheCasesRefusedWritesItemResourceWrittenEntriesItemValue (ProtocolData.sessionCacheCasesRefusedWritesItemResourceWrittenEntries written))
refusedWriteOf run (ProtocolData.SessionCacheCasesRefusedWritesItemAnnotations row) =
  let written = ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationsWritten row
   in run
        (ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationsName row)
        (ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationsQuery row)
        (entriesOf ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationsHeldItemKey ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationsHeldItemValue (ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationsHeld row))
        (ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationsWrittenVersion written)
        (entriesOf ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItemKey ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationsWrittenEntriesItemValue (ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationsWrittenEntries written))
refusedWriteOf run (ProtocolData.SessionCacheCasesRefusedWritesItemAnnotation row) =
  let written = ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationWritten row
   in run
        (ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationName row)
        (ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationQuery row)
        (entriesOf ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationHeldItemKey ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationHeldItemValue (ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationHeld row))
        (ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationWrittenVersion written)
        (entriesOf ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItemKey ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationWrittenEntriesItemValue (ProtocolData.sessionCacheCasesRefusedWritesItemAnnotationWrittenEntries written))
refusedWriteOf run (ProtocolData.SessionCacheCasesRefusedWritesItemEntityTypes row) =
  let written = ProtocolData.sessionCacheCasesRefusedWritesItemEntityTypesWritten row
   in run
        (ProtocolData.sessionCacheCasesRefusedWritesItemEntityTypesName row)
        (ProtocolData.sessionCacheCasesRefusedWritesItemEntityTypesQuery row)
        (entriesOf ProtocolData.sessionCacheCasesRefusedWritesItemEntityTypesHeldItemKey ProtocolData.sessionCacheCasesRefusedWritesItemEntityTypesHeldItemValue (ProtocolData.sessionCacheCasesRefusedWritesItemEntityTypesHeld row))
        (ProtocolData.sessionCacheCasesRefusedWritesItemEntityTypesWrittenVersion written)
        (entriesOf ProtocolData.sessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItemKey ProtocolData.sessionCacheCasesRefusedWritesItemEntityTypesWrittenEntriesItemValue (ProtocolData.sessionCacheCasesRefusedWritesItemEntityTypesWrittenEntries written))
refusedWriteOf run (ProtocolData.SessionCacheCasesRefusedWritesItemTagSchemas row) =
  let written = ProtocolData.sessionCacheCasesRefusedWritesItemTagSchemasWritten row
   in run
        (ProtocolData.sessionCacheCasesRefusedWritesItemTagSchemasName row)
        (ProtocolData.sessionCacheCasesRefusedWritesItemTagSchemasQuery row)
        (entriesOf ProtocolData.sessionCacheCasesRefusedWritesItemTagSchemasHeldItemKey ProtocolData.sessionCacheCasesRefusedWritesItemTagSchemasHeldItemValue (ProtocolData.sessionCacheCasesRefusedWritesItemTagSchemasHeld row))
        (ProtocolData.sessionCacheCasesRefusedWritesItemTagSchemasWrittenVersion written)
        (entriesOf ProtocolData.sessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItemKey ProtocolData.sessionCacheCasesRefusedWritesItemTagSchemasWrittenEntriesItemValue (ProtocolData.sessionCacheCasesRefusedWritesItemTagSchemasWrittenEntries written))

-- | A cache of the case's query, saving to @storage@ and waiting out its debounce with @wait@, given the case's
-- @held@; @between@ is handed whether it owes a save, and then the cache is disposed.
holding :: Text -> [(Value, Value)] -> KeptQuery -> Storage.SessionStorage -> (Integer -> IO ()) -> (STM Bool -> IO ()) -> IO ()
holding name held query storage wait between =
  kept
    query
    ( \(_ :: Proxy key) (_ :: Proxy value) -> do
        persister <- persisterOf storage query :: IO (Cache.CachePersister key value)
        values <- forM held (\(identity, value) -> (,) <$> decoded name identity <*> decoded name value) :: IO [(key, value)]
        cache <-
          Cache.newCache
            (\_ -> failure name "asked the wire")
            (Cache.CacheOptions (pure 0) wait (Just persister) (const (pure (pure ()))))
        forM_ values (uncurry (Cache.set cache))
        between (Cache.persistencePending cache)
        Cache.dispose cache
    )

-- | Disposal's flush is the only save: the debounce never ends.
writeCase :: Writing
writeCase name queryName held version entries = do
  (query, key) <- queryOf name queryName
  storage <- Storage.newMemoryStorage
  holding name held query storage (const (atomically retry)) (const (pure ()))
  writtenAsStated name storage key version entries

-- | The debounce ends at once, so the save the cache owes is made, and the storage refuses it; the cache still owes
-- it, and disposal's flush, which the storage takes, writes the case's document.
refusedWriteCase :: Writing
refusedWriteCase name queryName held version entries = do
  (query, key) <- queryOf name queryName
  memory <- Storage.newMemoryStorage
  refused <- newTVarIO False
  let refuses written = when (written == key) $ do
        first <- atomically (readTVar refused >>= \done -> if done then pure False else True <$ writeTVar refused True)
        when first (ioError (userError "the storage refuses the first write of the query's document"))
      storage =
        Storage.SessionStorage
          (Storage.get memory)
          (\written value -> refuses written >> Storage.set memory written value)
          (Storage.delete memory)
          (\written change -> refuses written >> Storage.update memory written change)
          (Storage.subscribe memory)
  outcome <- timeout 10000000 $ holding name held query storage (const (pure ())) $ \owes -> do
    atomically (readTVar refused >>= check)
    pending <- atomically owes
    unless pending (failure name "owes no save after the storage refused it")
  maybe (failure name "the storage was not asked for the document in ten seconds") pure outcome
  writtenAsStated name storage key version entries

-- | The document kept under @key@ is the case's @written@: its version, and its entries as a map, each stamped with
-- a whole number of at least 0.
writtenAsStated :: Text -> Storage.SessionStorage -> Text -> Integer -> [(Value, Value)] -> IO ()
writtenAsStated name storage key expectedVersion expected = do
  raw <- Storage.get storage key >>= maybe (failure name "wrote no document") pure
  document <- either (failure name) pure (eitherDecodeStrict' (encodeUtf8 raw) :: Either String Value)
  version <- member name "version" document
  unless (version == toJSON expectedVersion) (failure name ("wrote version " ++ show version))
  entries <- member name "entries" document >>= listOf name
  writtenPairs <- forM entries $ \entry -> do
    parts <- listOf name entry
    case parts of
      [identity, value, Number stamp] | Right at <- (floatingOrInteger stamp :: Either Double Integer), at >= 0 -> pure (identity, value)
      _ -> failure name ("wrote an entry that is not a key, a value and a whole-number stamp of at least 0: " ++ show entry)
  unless (asMap writtenPairs == asMap expected) (failure name ("wrote " ++ show writtenPairs))

placesCase :: ProtocolData.SessionCacheCasesPlacesItem -> IO ()
placesCase row = do
  let name = ProtocolData.sessionCacheCasesPlacesItemName row
  storage <- Storage.newMemoryStorage
  storedText name (ProtocolData.sessionCacheCasesPlacesItemStored row) (ProtocolData.sessionCacheCasesPlacesItemStoredText row)
    >>= Storage.set storage (Kept.lastEventIdKey kb person)
  coupled <- Coupled.newCoupled storage (Kept.lastEventIdKey kb person)
  loaded <- Coupled.loadPositions coupled
  let expected = Map.fromList [(Key.toText scope, place) | (scope, place) <- KM.toList (ProtocolData.sessionCacheCasesPlacesItemKept row)]
      held = Map.fromList [(resourceIdValue scope, place) | (scope, place) <- Map.toList loaded]
  unless (held == expected) (failure name ("kept " ++ show held))

cacheDocumentCases :: FilePath -> IO ()
cacheDocumentCases protocol = do
  table <- ProtocolData.sessionCacheCases protocol
  let cases = ProtocolData.sessionCacheCasesTableCases table
      writes = ProtocolData.sessionCacheCasesTableWrites table
      refusals = ProtocolData.sessionCacheCasesTableRefusedWrites table
      places = ProtocolData.sessionCacheCasesTablePlaces table
  mapM_ loadCase cases
  mapM_ (writeOf writeCase) writes
  mapM_ (refusedWriteOf refusedWriteCase) refusals
  mapM_ placesCase places
  putStrLn
    ( "PASS "
        ++ show (length cases + length writes + length refusals + length places)
        ++ " shared cache document, write, refused write and places cases"
    )
