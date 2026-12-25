{-# LANGUAGE OverloadedStrings #-}

module VocabularyCases (vocabularyCases) where

import Control.Concurrent.STM (atomically, retry)
import Control.Exception (bracket, try)
import Control.Monad (replicateM, unless)
import Data.Aeson (Value (String), toJSON)
import Data.Aeson.KeyMap qualified as KM
import Data.IORef (atomicModifyIORef', newIORef)
import Data.Set qualified as Set
import Data.Text qualified as Text
import Xynolog.Bus qualified as Bus
import Xynolog.Channels qualified as Channel
import Xynolog.Errors (BusRequestError)
import Xynolog.Frame qualified as Frame
import Xynolog.Retry (RetryOptions (..))
import Xynolog.Testing.Transport qualified as Faulty
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types

require :: (Eq value, Show value) => String -> value -> value -> IO ()
require label expected actual = unless (actual == expected) (ioError (userError (label ++ ": " ++ show actual ++ ", not " ++ show expected)))

-- | Adding to the vocabulary, against a gateway that says what each request
-- changed. What each method sends is held by SurfaceCases.
vocabularyCases :: IO ()
vocabularyCases = do
  let schema = TagSchema {tagSchemaId = "toulmin", tagSchemaName = "Toulmin", tagSchemaDescription = "The parts of an argument", tagSchemaDomain = "general", tagSchemaTags = []}
  saying Channel.FrameAddEntityType [True, False] $ \_ frame ->
    replicateM 2 (Frame.addEntityType frame "Person" Nothing) >>= require "whether each entity type was new" [True, False]
  saying Channel.FrameAddTagSchema [True, False] $ \_ frame ->
    replicateM 2 (Frame.addTagSchema frame schema Nothing) >>= require "whether each tag schema changed the vocabulary" [True, False]
  saying Channel.FrameAddEntityType [True, False, True, False] $ \over frame -> do
    Frame.addEntityTypes frame ["Place", "Person", "Event", "Place"] Nothing >>= require "the entity types that were new" ["Place", "Event"]
    asked over >>= require "the entity types asked for" ["Place", "Person", "Event", "Place"]
  saying Channel.FrameAddEntityType [True, True] $ \over frame -> do
    Faulty.refuseWhen over $ \_ payload ->
      pure (if KM.lookup "tag" payload == Just (String "Person") then Just (KM.singleton "message" (String "the vocabulary is closed")) else Nothing)
    added <- try (Frame.addEntityTypes frame ["Place", "Person", "Event"] Nothing)
    case added of
      Left refused -> const (pure ()) (refused :: BusRequestError)
      Right types -> ioError (userError ("a refused entity type was passed over: " ++ show types))
    asked over >>= require "the entity types asked for until one was refused" ["Place", "Person"]
  putStrLn "PASS what adding to the vocabulary gives"
  where
    asked over = map (KM.lookup "tag" . Faulty.requestLogEntryPayload) <$> Faulty.requestLog over >>= traverse named
    named (Just (String tag)) = pure tag
    named other = ioError (userError ("an entity type was asked for as " ++ show other))

-- | A frame namespace whose gateway says, of as many requests on @channel@,
-- whether each changed the vocabulary.
saying :: Channel.Channel scope payload -> [Bool] -> (Faulty.FaultyTransport -> Frame.FrameNamespace -> IO result) -> IO result
saying channel changed act = do
  ids <- newIORef (0 :: Integer)
  let waits _ = atomically retry
      options = Bus.BusOptions (pure 0) waits (atomicModifyIORef' ids (\held -> (held + 1, Text.pack (show held))))
  bracket
    (Faulty.newFaultyTransport (RetryOptions (pure 0) waits (pure 0)) [] Faulty.refuseUnscriptedOperation (Set.fromList Channel.globalChannels))
    (Transport.dispose . Faulty.carrier)
    $ \over -> do
      Faulty.queueReply over (Channel.channelName channel) [Just (toJSON (FrameAddOkResponse {frameAddOkResponseChanged = each})) | each <- changed]
      act over (Frame.newFrame (Bus.newBus options Settings.protocolClientTiming (Faulty.carrier over)))
