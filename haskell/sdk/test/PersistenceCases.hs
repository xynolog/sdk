{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module PersistenceCases (persistenceCases) where

import Control.Concurrent.Async (async, cancel)
import Control.Concurrent.STM
import Control.Exception (bracket)
import Control.Monad (forM_, unless)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Result (..), Value (..), eitherDecodeStrict', encode, fromJSON, parseJSON, toJSON)
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString.Lazy qualified as Lazy
import Data.List (find)
import Data.Map.Strict qualified as Map
import Data.Scientific (Scientific)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import Streaming.Prelude qualified as Stream
import Xynolog.Browse qualified as Browse
import Xynolog.Bus qualified as Bus
import Xynolog.Cache qualified as Cache
import Xynolog.Channels qualified as Channel
import Xynolog.Client qualified as Client
import Xynolog.Content qualified as Content
import Xynolog.Internal.CacheDocument (CacheDocument (..))
import Xynolog.Internal.Coupled qualified as Coupled
import Xynolog.Internal.Kept qualified as Kept
import Xynolog.SessionStorage qualified as Storage
import Xynolog.StoragePersister qualified as Stored
import Xynolog.Timing qualified as Timing
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types
import Xynolog.WireJson (wireJson)

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

readDocument :: Storage.SessionStorage -> Text -> IO CacheDocument
readDocument storage key = do
  raw <- Storage.get storage key >>= maybe (ioError (userError "No persisted cache document")) pure
  either (ioError . userError) pure (eitherDecodeStrict' (encodeUtf8 raw))

persistenceCases :: Map.Map Text Value -> IO ()
persistenceCases fixtures = do
  storage <- Storage.newMemoryStorage
  -- The host's clock need not tick in whole milliseconds; each stamp is it rounded.
  wall <- newTVarIO (10.4 :: Scientific)
  -- @unicode@ fills the document of b and c to the most bytes one may be, in
  -- letters of two bytes each: counted as characters, a would fit beside them.
  let holding value = CacheDocument [(String "b", String "new", 20), (String "c", String value, 30)]
  bare <- either (ioError . userError . Text.unpack) pure (wireJson (holding ""))
  let spare = Timing.maxStoredBytesCount - toInteger (Lazy.length bare)
      unicode = Text.replicate (fromInteger (spare `div` 2)) "λ" <> Text.replicate (fromInteger (spare `mod` 2)) "x"
      desired = holding unicode
      config = Stored.StoragePersister storage "case" (readTVarIO wall) (pure ())
      make options = Stored.newStoragePersister options (\key (_ :: Text) -> parseJSON key) :: IO (Cache.CachePersister Text Text)
  persister <- make config
  Cache.save persister [("a", "old"), ("b", "old")]
  atomically (writeTVar wall 19.6)
  Cache.save persister [("a", "old"), ("b", "new")]
  before <- readDocument storage "case"
  require "an unchanged persisted entry lost its original stamp, or a stamp was not the clock rounded" (before == CacheDocument [(String "a", String "old", 10), (String "b", String "new", 20)])
  atomically (writeTVar wall 30)
  Cache.save persister [("a", "old"), ("b", "new"), ("c", unicode)]
  document <- readDocument storage "case"
  require "byte eviction lost write recency or measured characters instead of UTF-8 bytes" (document == desired)
  restored <- make config
  require "durable entries did not rehydrate" . (== [("b", "new"), ("c", unicode)]) =<< Cache.load restored
  Cache.save restored [("b", "new"), ("c", unicode)]
  require "rehydrated unchanged entries lost their stamps" . (== desired) =<< readDocument storage "case"
  forM_ ["{", "null", "[]", "{}", "{\"version\":1,\"entries\":[[\"a\",7,1]]}", "{\"version\":2,\"entries\":[[\"b\",\"new\",20]]}"] $ \bad -> do
    Storage.set storage "case" bad
    reader <- make config
    require "a corrupt or wrong-version document, or an ill-typed entry, reached a cache" . null =<< Cache.load reader
  walkedCases fixtures storage
  writtenNumberCases
  savedCases
  coupledCases
  clientCases fixtures
  putStrLn "PASS versioned cache documents, UTF-8 byte eviction, stable write stamps and quiescent bookmark coupling"

-- | Each stored value is held to the Required table as its type's shape
-- states it before it is decoded.
walkedCases :: Map.Map Text Value -> Storage.SessionStorage -> IO ()
walkedCases fixtures storage = do
  fields <- case Map.lookup "ResourceDescriptor" fixtures of
    Just (Object fields) -> pure fields
    _ -> ioError (userError "Missing persistence fixture")
  let config = Stored.StoragePersister storage "held" (pure 0) (pure ())
      store entries = Storage.set storage "held" (decodeUtf8 (Lazy.toStrict (encode (CacheDocument entries))))
      descriptor identity = KM.insert "@id" (String identity) fields
  -- A descriptor's description is a text when it is there; null is none.
  store [(String "res-1", Object (descriptor "res-1"), 1), (String "res-2", Object (KM.insert "description" Null (descriptor "res-2")), 2)]
  described <- Stored.newStoragePersister config (\key _ -> parseJSON key) :: IO (Cache.CachePersister ResourceId ResourceDescriptor)
  require "a stored descriptor with a null description reached a cache, or the one beside it did not" . (== ["res-1"]) . map (resourceIdValue . fst) =<< Cache.load described
  store [(String "a", toJSON ["x", "y" :: Text], 1), (String "b", toJSON [String "x", Number 7], 2)]
  listed <- Stored.newStoragePersister config (\key _ -> parseJSON key) :: IO (Cache.CachePersister Text [Text])
  require "a stored list with an item of the wrong kind reached a cache, or the one beside it did not" . (== [("a", ["x", "y"])]) =<< Cache.load listed
  -- A map of stream places is held to its own schema: each key a resource's id.
  store [(String "a", Object (KM.fromList [("res-1", String "p-res-1-1")]), 1), (String "b", Object (KM.fromList [("a/b", String "p-a-1")]), 2)]
  placed <- Stored.newStoragePersister config (\key _ -> parseJSON key) :: IO (Cache.CachePersister Text LastEventIds)
  require "a stored map of stream places keyed by no resource's id reached a cache, or the one beside it did not" . (== ["a"]) . map fst =<< Cache.load placed

-- | A stored number is written as the wire writes it.
writtenNumberCases :: IO ()
writtenNumberCases = do
  storage <- Storage.newMemoryStorage
  persister <- Stored.newStoragePersister (Stored.StoragePersister storage "numbers" (pure 0) (pure ())) (\key (_ :: Scientific) -> parseJSON key) :: IO (Cache.CachePersister Text Scientific)
  Cache.save persister [("small", 1e-7), ("large", 1e21)]
  raw <- Storage.get storage "numbers"
  require "a stored number was not written as ECMA-262 writes it" (all (\entry -> maybe False (entry `Text.isInfixOf`) raw) ["[\"small\",1e-7,0]", "[\"large\",1e+21,0]"])

-- | A save's follow-up runs once the cache has recorded the save, so a place
-- written in it is gated by the cache it follows as by every other.
savedCases :: IO ()
savedCases = do
  owner <- newEmptyTMVarIO
  seen <- newEmptyTMVarIO
  let follow = atomically (readTMVar owner >>= Cache.persistencePending >>= putTMVar seen)
      options =
        Cache.CacheOptions
          (pure 0)
          (const (pure ()))
          (Just (Cache.CachePersister (pure []) (\_ -> pure ()) follow))
          (const (pure (pure ())))
  bracket (Cache.newCache (pure :: Int -> IO Int) options) Cache.dispose $ \cache -> do
    atomically (putTMVar owner cache)
    Cache.set cache 1 10
    require "a save's follow-up ran while its cache still owed that save" . not =<< atomically (takeTMVar seen)

coupledCases :: IO ()
coupledCases = do
  underlying <- Storage.newMemoryStorage
  quiet <- newTVarIO False
  resource <- either (ioError . userError) pure (mkResourceId "res-1")
  other <- either (ioError . userError) pure (mkResourceId "res-2")
  let key = Kept.lastEventIdKey "kb" "person"
      expect label expected = do
        actual <- Storage.get underlying key
        require label (actual == expected)
  bracket (Coupled.newCoupled underlying key) Coupled.dispose $ \coupled -> do
    let held label expected = require label . (== expected) =<< Coupled.loadPositions coupled
    Coupled.savePosition coupled resource "p-res-1-1"
    atomically (writeTVar quiet True)
    Coupled.written coupled
    expect "a place was written before its client's gate was given" Nothing
    Coupled.start coupled (not <$> readTVar quiet) (pure False)
    atomically (writeTVar quiet False)
    Coupled.written coupled
    expect "a place was written while a kept cache or the refresher was not settled" Nothing
    atomically (writeTVar quiet True)
    Time.settle
    expect "a place was written with no write of a kept cache" Nothing
    Coupled.written coupled
    held "a settled write of a kept cache did not carry its place" (Map.singleton resource "p-res-1-1")
    Coupled.savePosition coupled other "p-res-2-3"
    Time.settle
    held "a place moved with no write of a kept cache" (Map.singleton resource "p-res-1-1")
    -- A newer event can arrive while the first scope is quiet: every kept
    -- cache must settle before either scope's place can move.
    atomically (writeTVar quiet False)
    Coupled.savePosition coupled resource "p-res-1-2"
    Coupled.written coupled
    held "a write while unsettled moved a place" (Map.singleton resource "p-res-1-1")
    atomically (writeTVar quiet True)
    Coupled.written coupled
    held "the settled places did not keep both scopes" (Map.fromList [(resource, "p-res-1-2"), (other, "p-res-2-3")])
    Coupled.savePosition coupled resource "e-resource-event"
    Coupled.written coupled
    held "an ephemeral id became a place" (Map.fromList [(resource, "p-res-1-2"), (other, "p-res-2-3")])
    -- A save owed when disposal begins does not hold the places back: the
    -- disposal's flush is that save.
    Coupled.savePosition coupled resource "p-res-1-4"
    atomically (writeTVar quiet False)
    Coupled.dispose coupled
    Coupled.savePosition coupled other "p-res-2-5"
    Coupled.written coupled
    held
      "the disposal's flush did not write the places noted before it began, or wrote one noted after"
      (Map.fromList [(resource, "p-res-1-4"), (other, "p-res-2-3")])

fixture :: (FromJSON value) => Map.Map Text Value -> Text -> IO value
fixture fixtures name = case Map.lookup name fixtures of
  Just value -> case fromJSON value of Success parsed -> pure parsed; Error diagnostic -> ioError (userError diagnostic)
  Nothing -> ioError (userError "Missing persistence fixture")

clientCases :: Map.Map Text Value -> IO ()
clientCases fixtures = do
  time <- Time.newTime
  kept <- Storage.newMemoryStorage
  resource <- either (ioError . userError) pure (mkResourceId "res-1")
  originalAnnotation <- fixture fixtures "Annotation"
  originalDescriptor <- fixture fixtures "ResourceDescriptor"
  let annotationValue = originalAnnotation {annotationTarget = AnnotationTargetValueResourceId resource}
      descriptor name = originalDescriptor {resourceDescriptorId = resource, resourceDescriptorName = name}
      persistence = Just (Client.CachePersistence kept "client-case" "person" (pure 1800000000000))
      configuration = Bus.BusOptions (Time.now time) (Time.waitUntil time)
  counter <- newTVarIO (0 :: Integer)
  let identifier = atomically $ do modifyTVar' counter (+ 1); Text.pack . show <$> readTVar counter
      options = configuration identifier
      contents =
        Content.ContentTransport
          (\_ _ -> ioError (userError "Unexpected upload"))
          (\_ _ _ -> ioError (userError "Unexpected upload"))
          (\_ _ _ -> ioError (userError "Unexpected upload"))
          (\_ _ _ _ -> ioError (userError "Unexpected upload"))
          (\_ _ -> ioError (userError "Unexpected upload"))
          (\_ _ -> ioError (userError "Unexpected binary read"))
          (\_ _ _ -> ioError (userError "Unexpected streamed read"))
          (\_ -> fixture fixtures "GetResourceResponse")
          (\_ -> fixture fixtures "GetAnnotationsResponse")
          (\_ -> ioError (userError "Unexpected anchored text read"))
          (\_ -> fixture fixtures "Conversation")
          (\_ _ -> fixture fixtures "ConversationRunDetail")
          (pure ())
      connection name blocked requests = do
        inputCell <- newEmptyTMVarIO
        let send frame = do
              atomically (modifyTVar' requests (<> [busFrameChannel frame]))
              input <- atomically (readTMVar inputCell)
              (reply, payload) <- case busFrameChannel frame of
                request | request == Channel.channelName Channel.BrowseResourceRequested -> do
                  atomically (readTMVar blocked)
                  pure (Channel.channelName Channel.BrowseResourceResult, toJSON (BrowseResourceResult (BrowseResourceResultResponse {browseResourceResultResponseLastSequence = 1, browseResourceResultResponseResource = (descriptor name)})))
                request | request == Channel.channelName Channel.BrowseAnnotationRequested -> pure (Channel.channelName Channel.BrowseAnnotationResult, toJSON (BrowseAnnotationResult (GetAnnotationResponse {getAnnotationResponseAnnotation = annotationValue, getAnnotationResponseResolvedResource = Nothing, getAnnotationResponseResource = Nothing})))
                request -> case find (\(Channel.SomeOperation operation) -> let (channel, _, _) = Channel.operationChannels operation in Channel.channelName channel == request) Channel.allOperations of
                  Nothing -> ioError (userError "Unexpected persistence request")
                  Just (Channel.SomeOperation operation) -> do
                    let (_, result, _) = Channel.operationChannels operation
                    value <- maybe (ioError (userError "Missing operation result fixture")) pure (Map.lookup (Channel.channelName result) fixtures)
                    pure (Channel.channelName result, value)
              case payload of
                Object fields -> Transport.receive input (BusFrame reply (busFrameCorrelationId frame) (BusFramePayload fields) Nothing)
                _ -> ioError (userError "Result fixture is not an object")
              pure (Just 1)
        (carrier, input) <- Transport.newTransport (Transport.TransportOptions "local://persisted" (Set.fromList Channel.channelNames) send (pure ()))
        atomically (putTMVar inputCell input)
        Transport.setState input Transport.ConnectionStateConnecting
        Transport.setState input Transport.ConnectionStateOpen
        Client.newClient carrier contents Nothing options Settings.protocolClientTiming Settings.protocolTransportTiming persistence
      load namespace = do
        _ <- Cache.fresh (Browse.resource namespace resource)
        _ <- Cache.fresh (Browse.annotations namespace resource)
        _ <- Cache.fresh (Browse.annotation namespace resource (annotationId annotationValue))
        _ <- Cache.fresh (Browse.entityTypes namespace)
        _ <- Cache.fresh (Browse.tagSchemas namespace)
        pure ()
  ready <- newTMVarIO ()
  requests <- newTVarIO []
  bracket (connection "first" ready requests) Client.dispose (load . Client.browse)
  -- Closing synchronously flushed all five opt-in views; no test sleep or
  -- elapsed clock is needed to make their last values durable.
  forM_ [minBound .. maxBound] $ \query -> do
    value <- Storage.get kept (Kept.cacheKey "client-case" "person" query)
    require "a declared persisted view was not saved on client disposal" (value /= Nothing)
  blocked <- newEmptyTMVarIO
  calls <- newTVarIO []
  bracket (connection "second" blocked calls) Client.dispose $ \client -> do
    let query = Browse.resource (Client.browse client) resource
    initial <- atomically (Cache.current query)
    require "rehydrated query did not synchronously paint its durable value" (case initial of CacheStateReady value -> resourceDescriptorName value == "first"; _ -> False)
    watcher <- async (Cache.watch query (Stream.mapM_ (const (pure ()))))
    Time.settle
    require "first restored observation did not issue exactly one resource revalidation" . (== [Channel.channelName Channel.BrowseResourceRequested]) =<< readTVarIO calls
    inFlight <- atomically (Cache.current query)
    require "restored query flashed pending during revalidation" (case inFlight of CacheStateReady value -> resourceDescriptorName value == "first"; _ -> False)
    atomically (putTMVar blocked ())
    Time.settle
    updated <- atomically (Cache.current query)
    require "restored query did not accept revalidated data" (case updated of CacheStateReady value -> resourceDescriptorName value == "second"; _ -> False)
    cancel watcher
