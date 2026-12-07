{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module RefreshCases (refreshCases) where

import Control.Concurrent.STM
import Control.Exception (IOException, bracket, fromException, try)
import Control.Monad (unless, when)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Result (..), ToJSON, Value (..), fromJSON, parseJSON, toJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Foldable (toList)
import Data.List (find)
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (attachContext, detachContext, getContext)
import System.Timeout (timeout)
import Xynolog.Bus qualified as Bus
import Xynolog.Cache qualified as Cache
import Xynolog.Channels qualified as Channel
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (BusRequestError (..))
import Xynolog.Internal.Browse qualified as Browse
import Xynolog.Internal.Cache qualified as Cache (fetching)
import Xynolog.Internal.Coupled qualified as Coupled
import Xynolog.Internal.Generated.CachePersistence qualified as Persisted
import Xynolog.Internal.Generated.CacheRefresh qualified as Fact
import Xynolog.Internal.Generated.TimingSettings (Settings, settingsOf)
import Xynolog.Internal.Kept qualified as Kept
import Xynolog.Internal.Persistence qualified as Persistence
import Xynolog.Internal.Refresh qualified as Refresh
import Xynolog.Internal.Transport qualified as Internal
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.SessionStorage qualified as Storage
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

fixture :: (FromJSON value) => Map.Map Text Value -> Text -> IO value
fixture fixtures name = case Map.lookup name fixtures of
  Nothing -> ioError (userError "missing refresh test fixture")
  Just value -> case fromJSON value of Error message -> ioError (userError message); Success parsed -> pure parsed

payload :: (ToJSON value) => value -> BusFramePayload
payload value = case toJSON value of Object fields -> BusFramePayload fields; _ -> error "refresh fixture is not an object"

withCarrier :: (Transport.Transport -> Transport.TransportInput -> Internal.EventBus -> IO result) -> IO result
withCarrier action = bracket
  (Transport.newTransport (Transport.TransportOptions "local://refresh" (Set.fromList Channel.channelNames) (const (pure Nothing)) (pure ())))
  (Transport.dispose . fst)
  $ \(carrier, input) -> bracket Internal.newEventBus Internal.closeEventBus $ \local ->
    bracket (Transport.bridgeInto carrier local) id $ \_ -> do
      Transport.setState input Transport.ConnectionStateConnecting
      Transport.setState input Transport.ConnectionStateOpen
      action carrier input local

tableSettings :: Settings
tableSettings = settingsOf Settings.protocolClientTiming Settings.protocolTransportTiming

options :: Time.ControlledTime -> Cache.CacheOptions key value
options time = Cache.CacheOptions (Time.now time) (Time.waitUntil time) Nothing (const (pure (pure ())))

clock :: Time.ControlledTime -> Bus.BusOptions
clock time = Bus.BusOptions (Time.now time) (Time.waitUntil time) (ioError (userError "refresh clock unexpectedly used request IDs"))

windowCases :: Map.Map Text Value -> IO ()
windowCases fixtures = withCarrier $ \carrier input local -> do
  time <- Time.newTime
  count <- newTVarIO (0 :: Int)
  parents <- newTVarIO []
  key <- Context.newKey "refresh source context"
  resource <- either (ioError . userError) pure (mkResourceId "held")
  other <- either (ioError . userError) pure (mkResourceId "unheld")
  stored <- fixture fixtures "StoredEventResponse"
  gap <- fixture fixtures "BusResumeGap"
  let fetch (_ :: ResourceId) = do
        context <- getContext
        atomically $ do
          modifyTVar' count (+ 1)
          modifyTVar' parents (++ [Context.lookup key context])
          readTVar count
      matches info identity = Refresh.subjectResource info == Just identity
      event identity =
        BusFrame
          (Channel.channelName Channel.MarkAdded)
          Nothing
          (payload stored {storedEventResponseResourceId = Just identity})
          (Just identity)
      waitWindow = Time.advance time ((Settings.invalidationWindowMs Settings.protocolClientTiming) * 1000000)
  bracket (Cache.newCache fetch (options time)) Cache.dispose $ \cache -> do
    Cache.fetch cache resource >>= require "first cache read did not fetch" . (== 1)
    let control = Refresh.Acts (Refresh.cacheTargets cache matches) Nothing Nothing
    bracket (Refresh.newRefresher local carrier (clock time) tableSettings [(Fact.Events, control)]) Refresh.dispose $ \refresher -> do
      Time.settle
      Transport.receive input (event other)
      Time.settle
      readTVarIO count >>= require "an event fetched an unheld key" . (== 1)
      Transport.receive input (BusFrame (Channel.channelName Channel.MarkAdded) Nothing (BusFramePayload KM.empty) Nothing)
      Time.settle
      readTVarIO count >>= require "an unreadable event did not ask again for what is held" . (== 2)
      waitWindow
      caller <- getContext
      applied <- bracket (attachContext (Context.insert key ("frame-owner" :: Text) caller)) detachContext $ \_ -> do
        parent <- getContext
        atomically $ do
          Internal.receiveContextSTM (Just parent) Nothing input (event resource)
          Cache.persistencePending cache
      require "cache effects did not land in the frame's transaction" applied
      Time.settle
      readTVarIO count >>= require "first source invalidation was delayed" . (== 3)
      readTVarIO parents >>= require "refresh work lost the delivered frame's context" . ((== Just "frame-owner") . last)
      require "a window owed an invalidation before a second event" . not =<< atomically (Refresh.owes refresher)
      Transport.receive input (event resource)
      Transport.receive input (event resource)
      Time.settle
      readTVarIO count >>= require "source invalidations did not coalesce" . (== 3)
      require "coalescing let a bookmark outrun an owed invalidation" =<< atomically (Refresh.owes refresher)
      Time.advance time ((Settings.invalidationWindowMs Settings.protocolClientTiming) * 1000000 - 1000000)
      readTVarIO count >>= require "owed invalidation ran before its deadline" . (== 3)
      Time.advance time 1000000
      readTVarIO count >>= require "owed invalidation did not run at its deadline" . (== 4)
      readTVarIO parents >>= require "a later frame inherited an earlier frame's context" . ((== Nothing) . last)
      waitWindow
      require "an invalidation stayed owed once it ran" . not =<< atomically (Refresh.owes refresher)
      Transport.receive input (BusFrame (Channel.channelName Channel.BusResumeGap) Nothing (payload gap {busResumeGapScope = resource}) Nothing)
      Time.settle
      readTVarIO count >>= require "a resumption gap did not refresh its held scope" . (== 5)
      Refresh.dispose refresher
      Transport.receive input (event resource)
      waitWindow
      readTVarIO count >>= require "disposed refresh work issued a fetch" . (== 5)

writeCases :: Map.Map Text Value -> IO ()
writeCases fixtures = withCarrier $ \carrier input local -> do
  time <- Time.newTime
  requests <- newTVarIO (0 :: Int)
  annotation <- fixture fixtures "Annotation"
  enriched <- fixture fixtures "EnrichedResourceEvent"
  let identity = annotationId annotation
      updated = annotation {annotationModified = Just "2026-11-05T04:00:00Z"}
      fetch (_ :: AnnotationId) = atomically (modifyTVar' requests (+ 1)) >> pure annotation
      matches info item = Refresh.subjectAnnotation info == Just item
      changed value = BusFrame (Channel.channelName Channel.MarkBodyUpdated) Nothing (payload value) Nothing
      plain =
        enriched
          { enrichedResourceEventAnnotation = Nothing,
            enrichedResourceEventPayload = StoredEventResponsePayload (KM.singleton "annotationId" (toJSON identity))
          }
  bracket (Cache.newCache fetch (options time)) Cache.dispose $ \cache -> do
    Cache.set cache identity annotation
    let control =
          Refresh.Acts
            (Refresh.cacheTargets cache matches)
            (Just (Refresh.writeTargets cache matches (\info _ -> Refresh.subjectWritten info)))
            (Just (Refresh.endTargets cache matches))
    invalid <-
      try
        ( Refresh.newRefresher
            local
            carrier
            (clock time)
            tableSettings
            [(Fact.Annotation, Refresh.Acts (Refresh.cacheTargets cache matches) Nothing Nothing)]
        ) ::
        IO (Either IOException Refresh.Refresher)
    require "a query owner claimed writes/removals it could not implement" (either (const True) (const False) invalid)
    bracket (Refresh.newRefresher local carrier (clock time) tableSettings [(Fact.Annotation, control)]) Refresh.dispose $ \refresher -> do
      Transport.receive input (changed plain)
      Time.settle
      readTVarIO requests >>= require "unenriched change did not ask again" . (== 1)
      Transport.receive input (changed plain)
      Time.settle
      Transport.receive input (changed enriched {enrichedResourceEventAnnotation = Just updated})
      Time.settle
      require "enriched event did not write its value" . (== Just updated) =<< atomically (Cache.get cache identity)
      Time.advance time (2 * (Settings.invalidationWindowMs Settings.protocolClientTiming) * 1000000)
      readTVarIO requests >>= require "a known-value write left an older invalidation owed" . (== 1)
      let gone = MarkDeleteOk (MarkDeleteOkResponse identity)
      Transport.receive input (BusFrame (Channel.channelName Channel.MarkDeleteOk) Nothing (payload gone) Nothing)
      Time.settle
      state <- atomically (Cache.current (Cache.query cache identity))
      require
        "removal was not a not-found state"
        ( case state of
            CacheStateFailed problem -> case fromException problem of Just failure -> busRequestErrorCode failure == Code.BusRequestNotFound; Nothing -> False
            _ -> False
        )
      readTVarIO requests >>= require "a removal refetched its ended key" . (== 1)
      require "written/ended keys left an invalidation owed" . not =<< atomically (Refresh.owes refresher)

-- | A patch writes one member of a list whose window owes a refetch; the
-- refetch still runs at the window's deadline.
patchCases :: Map.Map Text Value -> IO ()
patchCases fixtures = withCarrier $ \carrier input local -> do
  time <- Time.newTime
  requests <- newTVarIO (0 :: Int)
  resource <- either (ioError . userError) pure (mkResourceId "listed")
  stored <- fixture fixtures "StoredEventResponse"
  enriched <- fixture fixtures "EnrichedResourceEvent"
  annotation <- fixture fixtures "Annotation"
  let fetch (_ :: ResourceId) = atomically (modifyTVar' requests (+ 1) >> readTVar requests)
      matches info identity = Refresh.subjectResource info == Just identity
      added =
        BusFrame
          (Channel.channelName Channel.MarkAdded)
          Nothing
          (payload stored {storedEventResponseResourceId = Just resource})
          (Just resource)
      changed =
        BusFrame
          (Channel.channelName Channel.MarkBodyUpdated)
          Nothing
          (payload enriched {enrichedResourceEventResourceId = Just resource, enrichedResourceEventAnnotation = Just annotation})
          Nothing
      window = (Settings.invalidationWindowMs Settings.protocolClientTiming) * 1000000
  bracket (Cache.newCache fetch (options time)) Cache.dispose $ \cache -> do
    Cache.set cache resource 0
    let control =
          Refresh.Acts
            (Refresh.cacheTargets cache matches)
            (Just (Refresh.patchTargets cache matches (\_ prior -> prior + 100)))
            Nothing
    bracket (Refresh.newRefresher local carrier (clock time) tableSettings [(Fact.Annotations, control)]) Refresh.dispose $ \refresher -> do
      Transport.receive input added
      Time.settle
      readTVarIO requests >>= require "an added mark did not ask again for its list" . (== 1)
      Transport.receive input added
      Time.settle
      require "a second added mark in the window was not owed" =<< atomically (Refresh.owes refresher)
      Transport.receive input changed
      Time.settle
      require "an enriched change did not patch the list" . (== Just 101) =<< atomically (Cache.get cache resource)
      require "a patch dropped the refetch its window owed" =<< atomically (Refresh.owes refresher)
      Time.advance time (window - 1000000)
      readTVarIO requests >>= require "an owed refetch ran before its deadline" . (== 1)
      require "a refetch stopped being owed before it ran" =<< atomically (Refresh.owes refresher)
      Time.advance time 1000000
      readTVarIO requests >>= require "a patch left the refetch its window owed unrun" . (== 2)
      require "a refetch stayed owed once it ran" . not =<< atomically (Refresh.owes refresher)

reopenCases :: Map.Map Text Value -> IO ()
reopenCases _ = withCarrier $ \carrier input local -> do
  time <- Time.newTime
  requests <- newTVarIO (0 :: Int)
  let fetch (_ :: Int) = atomically (modifyTVar' requests (+ 1) >> readTVar requests)
  bracket (Cache.newCache fetch (options time)) Cache.dispose $ \cache -> do
    Cache.set cache 1 1
    let control = Refresh.Acts (Refresh.cacheTargets cache (\_ _ -> False)) Nothing Nothing
    bracket (Refresh.newRefresher local carrier (clock time) tableSettings [(Fact.Resources, control)]) Refresh.dispose $ \_ -> do
      Time.settle
      readTVarIO requests >>= require "initial open refreshed cached values" . (== 0)
      Transport.setState input Transport.ConnectionStateReconnecting
      Transport.setState input Transport.ConnectionStateConnecting
      Transport.setState input Transport.ConnectionStateOpen
      Time.settle
      readTVarIO requests >>= require "reopening did not refresh held passing-event queries" . (== 1)

-- | Disposal reads the places' gate once, before the refresher or a kept cache
-- is disposed: a window owing an invalidation then holds the places back from
-- the flush, which still writes the document; an owed save does not.
disposalCases :: Map.Map Text Value -> IO ()
disposalCases fixtures = do
  (owedDocument, owedPlaces) <- disposeWith True
  require "disposal did not flush a kept cache's document while a window owed an invalidation" (owedDocument /= Nothing)
  require "disposal wrote the places while a window owed an invalidation" (owedPlaces == Nothing)
  (quietDocument, quietPlaces) <- disposeWith False
  require "disposal did not flush a kept cache's document" (quietDocument /= Nothing)
  require "disposal with nothing in flight or owed did not write the places" (quietPlaces /= Nothing)
  where
    disposeWith owing = withCarrier $ \carrier input local -> do
      time <- Time.newTime
      storage <- Storage.newMemoryStorage
      coupled <- Coupled.newCoupled storage (Kept.lastEventIdKey "kb" "person")
      resource <- either (ioError . userError) pure (mkResourceId "held")
      stored <- fixture fixtures "StoredEventResponse"
      persister <-
        Persistence.persister
          (Persistence.CachePersistence storage "kb" "person" (pure 1800000000000))
          coupled
          Persisted.Resource
          (\key _ -> parseJSON key)
      let event =
            BusFrame
              (Channel.channelName Channel.MarkAdded)
              Nothing
              (payload stored {storedEventResponseResourceId = Just resource})
              (Just resource)
          matches info identity = Refresh.subjectResource info == Just identity
      bracket (Cache.newCache (\(_ :: ResourceId) -> pure (1 :: Int)) ((options time) {Cache.cachePersister = Just persister})) Cache.dispose $ \cache -> do
        _ <- Cache.fetch cache resource
        let control = Refresh.Acts (Refresh.cacheTargets cache matches) Nothing Nothing
        bracket (Refresh.newRefresher local carrier (clock time) tableSettings [(Fact.Events, control)]) Refresh.dispose $ \refresher -> do
          Coupled.start coupled (Cache.persistencePending cache) ((||) <$> Cache.fetching cache <*> Refresh.owes refresher)
          Time.settle
          when owing $ do
            Transport.receive input event
            Time.settle
            Transport.receive input event
            Time.settle
            require "a second event in a window did not owe its invalidation" =<< atomically (Refresh.owes refresher)
          Coupled.savePosition coupled resource "p-held-7"
          require "the kept cache owed no save as disposal began" =<< atomically (Cache.persistencePending cache)
          Coupled.dispose coupled
          Refresh.dispose refresher
          Cache.dispose cache
      (,) <$> Storage.get storage (Kept.cacheKey "kb" "person" Persisted.Resource) <*> Storage.get storage (Kept.lastEventIdKey "kb" "person")

-- | An annotation a live event carries is written into its resource's
-- annotation list as the sdk suite's body-updated-appends case holds: one the
-- list lacks is added at its end; one it holds is replaced where it is. The
-- case's annotations, the response fetched and each list it reaches, the list
-- view an observer is shown, are read from the case. The response's total
-- grows by one for each annotation added, as client/refresh.json says.
annotationsWrittenCases :: FilePath -> IO ()
annotationsWrittenCases protocol = do
  suite <- ProtocolData.sdkSuite protocol
  stated <- maybe (ioError (userError "the sdk suite has no body-updated-appends case")) (pure . ProtocolData.corpusCaseJson) (find ((== "body-updated-appends") . ProtocolData.corpusCaseName) suite)
  steps <- case stated of
    Object fields | Just (Array values) <- KM.lookup "steps" fields -> pure (toList values)
    _ -> ioError (userError "body-updated-appends states no steps")
  let field name (Object fields) = KM.lookup name fields
      field _ _ = Nothing
      named = foldr KM.union KM.empty [bindings | step <- steps, Just (Object bindings) <- [field "let" step]]
      resolve value = case value of
        Object fields
          | Just (String name) <- KM.lookup "$var" fields -> maybe (String name) resolve (KM.lookup (Key.fromText name) named)
          | otherwise -> Object (KM.map resolve fields)
        Array values -> Array (fmap resolve values)
        _ -> value
      read' :: (FromJSON value) => Value -> IO value
      read' value = case fromJSON (resolve value) of Error message -> ioError (userError message); Success parsed -> pure parsed
      fetched = [list | step <- steps, field "backend" step == Just (String "annotations"), Just with <- [field "with" step], Just list <- [field "annotations" with]]
      carried = [annotation | step <- steps, field "backend" step == Just (String "record"), Just with <- [field "with" step], Just enriched <- [field "enriched" with], Just annotation <- [field "annotation" enriched]]
      reached = [value | step <- steps, Just _ <- [field "reaches" step], Just state <- [field "state" step], Just value <- [field "value" state]]
  case (fetched, reached) of
    ([list], _ : expected) | length expected == length carried && not (null carried) -> do
      start <- read' list
      written <- traverse read' carried
      lists <- traverse read' expected
      let held = drop 1 (scanl (flip Browse.writtenInto) start written)
          shown = map getAnnotationsResponseAnnotations held
          grown response = getAnnotationsResponseTotal response - getAnnotationsResponseTotal start == toInteger (length (getAnnotationsResponseAnnotations response) - length (getAnnotationsResponseAnnotations start))
      require ("annotations written into a list are not the lists body-updated-appends reaches: " ++ show shown) (shown == (lists :: [[Annotation]]))
      require ("a list's total did not grow by the annotations added to it: " ++ show held) (all grown held)
    _ -> ioError (userError "body-updated-appends is not a fetched list, the annotations written into it and the lists each reaches")

refreshCases :: FilePath -> Map.Map Text Value -> IO ()
refreshCases protocol fixtures = do
  annotationsWrittenCases protocol
  outcome <- timeout 10000000 (windowCases fixtures >> writeCases fixtures >> patchCases fixtures >> reopenCases fixtures >> disposalCases fixtures)
  require "refresh runtime exceeded its liveness guard" (outcome == Just ())
  putStrLn "PASS atomic refresh, coalescing, held-only effects, writes/removals, resumption gaps, trace context and disposal"
