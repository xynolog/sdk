{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module ClockCases (clockCasesFor, clockCensus, Scenario (..), cacheClockCases, httpClockCases, discoveryClockCases, clientClockCases, jobPollClockCases) where

import Control.Concurrent.Async (async, cancel, poll)
import Control.Concurrent.STM
import Control.Exception (SomeException, bracket, finally, throwIO, try)
import Control.Monad (forM_, unless, when)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Result (..), Value (..), fromJSON, toJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.ByteString.Char8 qualified as Char8
import Data.IORef
import Data.List (nub)
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (encodeUtf8)
import Data.UUID.Types qualified as UUID
import Network.HTTP.Client (defaultManagerSettings, managerRawConnection, noProxy)
import Network.HTTP.Client.Internal (makeConnection)
import Streaming.Prelude qualified as Stream
import Xynolog.Browse qualified as Browse
import Xynolog.Bus qualified as Bus
import Xynolog.Cache qualified as Cache
import Xynolog.Channels qualified as Channel
import Xynolog.Client qualified as Client
import Xynolog.Content qualified as Content
import Xynolog.Discovery qualified as Discovery
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (BusRequestError (..))
import Xynolog.Gateway qualified as Gateway
import Xynolog.Http qualified as Http
import Xynolog.Http.Routes qualified as Route
import Xynolog.Internal.Generated.TimingValues (timingValues)
import Xynolog.Job qualified as Job
import Xynolog.ProtocolData (ClientClockCasesSubject (..))
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Retry qualified as Retry
import Xynolog.StateValue qualified as State
import Xynolog.Timing qualified as Timing
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types

data Scenario = Scenario {act :: IO (), counted :: IO Integer, close :: IO ()}

member :: Text -> Value -> Value
member name (Object fields) = maybe (error ("missing clock case member " ++ Text.unpack name)) id (KM.lookup (Key.fromText name) fields)
member _ _ = error "clock case is not an object"

number :: Value -> Rational
number (Number value) = toRational value
number _ = error "clock case number is not a number"

-- Runs every case of the subjects a runner builds, of the clock table, and answers those subjects for clockCensus.
clockCasesFor :: ProtocolData.ClientClockCasesTable -> [ClientClockCasesSubject] -> (Time.ControlledTime -> ProtocolData.ClientClockCasesCasesItem -> IO Scenario) -> IO [ClientClockCasesSubject]
clockCasesFor table subjects make = do
  let cases = [row | row <- ProtocolData.clientClockCasesTableCases table, ProtocolData.clientClockCasesCasesItemSubject row `elem` subjects]
      settings = toJSON timingValues
      duration (ProtocolData.ClientClockCasesPassPassInteger milliseconds) = toRational milliseconds
      duration (ProtocolData.ClientClockCasesPassPassObject stated) =
        let timing = foldl (flip member) settings (Text.splitOn "." (ProtocolData.clientClockCasesObjectTiming stated))
         in number timing * maybe 1 toRational (ProtocolData.clientClockCasesObjectTimes stated)
              + maybe 0 toRational (ProtocolData.clientClockCasesObjectPlusMs stated)
  unless
    (all (\subject -> any ((== subject) . ProtocolData.clientClockCasesCasesItemSubject) cases) subjects)
    (ioError (userError "a controlled-clock subject has no authority cases"))
  forM_ cases $ \row -> do
    Time.failingIfHung ("controlled clock subject " ++ show row) $ do
      clock <- Time.newTime
      bracket (make clock row) close $ \scenario -> do
        Time.settle
        forM_ (ProtocolData.clientClockCasesCasesItemSteps row) $ \step -> do
          case step of
            ProtocolData.ClientClockCasesStepsItemString ProtocolData.ClientClockCasesItemStepsItemAct -> act scenario
            ProtocolData.ClientClockCasesStepsItemString ProtocolData.ClientClockCasesItemStepsItemSettle -> pure ()
            ProtocolData.ClientClockCasesStepsItemPass passed -> Time.advance clock (round (duration (ProtocolData.clientClockCasesPassPass passed) * 1000000))
            ProtocolData.ClientClockCasesStepsItemCounted stated -> do
              let count = ProtocolData.clientClockCasesCountedCounted stated
              Time.settle
              actual <- counted scenario
              unless
                (actual == count)
                ( ioError
                    ( userError
                        ("controlled clock mismatch: " ++ show row ++ "; expected " ++ show count ++ ", got " ++ show actual)
                    )
                )
          Time.settle
  putStrLn ("PASS shared clock cases: " ++ show (map ProtocolData.clientClockCasesSubjectText subjects))
  pure subjects

-- Fails when the clock table holds a subject no runner built, so a subject the table gains is never skipped.
clockCensus :: FilePath -> [ClientClockCasesSubject] -> IO ()
clockCensus protocol built = do
  table <- ProtocolData.clientClockCases protocol
  let unbuilt = nub [subject | row <- ProtocolData.clientClockCasesTableCases table, let subject = ProtocolData.clientClockCasesCasesItemSubject row, subject `notElem` built]
  unless (null unbuilt) (ioError (userError ("clock cases no runner builds: " ++ show (map ProtocolData.clientClockCasesSubjectText unbuilt))))
  putStrLn "PASS every clock-case subject has a runner"

-- An in-memory HTTP connection holds real http-client requests and responses.
-- Time, including the open-headers deadline, belongs to the public HttpOptions.
httpClockCases :: FilePath -> IO [ClientClockCasesSubject]
httpClockCases protocol = do
  table <- ProtocolData.clientClockCases protocol
  clockCasesFor
    table
    [ ClientClockCasesSubjectRefusedStream,
      ClientClockCasesSubjectUnansweredStream,
      ClientClockCasesSubjectDegradedStream,
      ClientClockCasesSubjectScopeTaken,
      ClientClockCasesSubjectScopeLetGo,
      ClientClockCasesSubjectHandoffLinger,
      ClientClockCasesSubjectUnansweredRequest,
      ClientClockCasesSubjectUnansweredEmit,
      ClientClockCasesSubjectRefusedBusRequest,
      ClientClockCasesSubjectTimedOutBusRequest
    ]
    $ \clock row -> do
      let subject = ProtocolData.clientClockCasesCasesItemSubject row
          busRequest = subject `elem` [ClientClockCasesSubjectRefusedBusRequest, ClientClockCasesSubjectTimedOutBusRequest]
          retryAfter = ProtocolData.clientClockCasesCasesItemGiven row >>= ProtocolData.clientClockCasesGivenRetryAfterSeconds
      asks <- newTVarIO 0
      closed <- newTVarIO 0
      degraded <- newTVarIO 0
      failures <- newTVarIO 0
      ids <- newTVarIO 0
      let fresh = atomically $ do
            modifyTVar' ids (+ 1)
            value <- readTVar ids
            pure (UUID.fromWords 0 0 0 (fromInteger value))
          requestStart route = Route.routeMethod route <> " " <> encodeUtf8 (Route.routePath route) <> " "
          connect _ _ _ = do
            seen <- newIORef Bytes.empty
            assigned <- newIORef False
            output <- newTQueueIO
            stopped <- newTVarIO False
            let readBytes = atomically (readTQueue output `orElse` (readTVar stopped >>= check >> pure Bytes.empty))
                writeBytes bytes = do
                  accumulated <- atomicModifyIORef' seen (\prior -> let next = prior <> bytes in (next, next))
                  sent <- readIORef assigned
                  when (not sent && "\r\n\r\n" `Bytes.isInfixOf` accumulated) $ do
                    writeIORef assigned True
                    let header = Char8.takeWhile (/= '\r') accumulated
                        subscribe = requestStart Route.SubscribeToBus `Bytes.isPrefixOf` header
                        emit = requestStart Route.EmitOnBus `Bytes.isPrefixOf` header
                        health = requestStart Route.GetHealth `Bytes.isPrefixOf` header
                    when
                      (if subject `elem` [ClientClockCasesSubjectUnansweredEmit, ClientClockCasesSubjectRefusedBusRequest] then emit else if subject == ClientClockCasesSubjectUnansweredRequest then health else subscribe)
                      (atomically (modifyTVar' asks (+ 1)))
                    if subscribe
                      then case subject of
                        ClientClockCasesSubjectUnansweredStream -> pure ()
                        ClientClockCasesSubjectRefusedStream -> refuse output
                        ClientClockCasesSubjectDegradedStream -> refuse output
                        _ -> atomically (writeTQueue output "HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nTransfer-Encoding: chunked\r\n\r\n")
                      else
                        if emit && busRequest
                          then refuse output
                          else unless (emit || health) (ioError (userError ("unexpected controlled HTTP request " ++ show header)))
                stop = atomically $ do
                  prior <- readTVar stopped
                  unless prior $ do
                    writeTVar stopped True
                    modifyTVar' closed (+ 1)
            makeConnection readBytes writeBytes stop
          refuse output = do
            let retryHeader = case retryAfter of
                  Nothing -> Bytes.empty
                  Just seconds -> "Retry-After: " <> Char8.pack (show seconds) <> "\r\n"
            atomically (writeTQueue output ("HTTP/1.1 503 Unavailable\r\nConnection: close\r\nContent-Type: application/json\r\nContent-Length: 2\r\n" <> retryHeader <> "\r\n{}"))
          time = Retry.RetryOptions (Time.now clock) (Time.waitUntil clock) (pure 0)
      pool <- Http.newHttpClient noProxy defaultManagerSettings {managerRawConnection = pure connect}
      let token = if subject == ClientClockCasesSubjectUnansweredRequest then Nothing else Just "clock-token"
          options =
            Http.HttpOptions
              "http://clock.test"
              pool
              (pure token)
              (const (pure Nothing))
              time
              Settings.protocolTransportTiming
              fresh
              (Set.fromList Channel.globalChannels)
              (pure Map.empty)
              (\_ _ -> pure ())
      http <- Http.newHttpTransport options
      watcher <-
        async
          ( State.watch
              (Transport.state (Http.transport http))
              ( Stream.mapM_
                  ( \state ->
                      when (state == Transport.ConnectionStateDegraded) (atomically (modifyTVar' degraded (+ 1)))
                  )
              )
          )
      resource <- either (ioError . userError) pure (mkResourceId "clock-resource")
      owned <- case subject of
        _
          | busRequest ->
              Just
                <$> async
                  ( do
                      let wire = Bus.newBus (Bus.BusOptions (Time.now clock) (Time.waitUntil clock) (UUID.toText <$> fresh)) Settings.protocolClientTiming (Http.transport http)
                      result <-
                        try
                          ( Bus.request
                              wire
                              Channel.BrowseEventsRequestedOperation
                              (BrowseEventsRequest {browseEventsRequestLimit = Nothing, browseEventsRequestResourceId = resource, browseEventsRequestType = Nothing, browseEventsRequestUserId = Nothing})
                              Nothing
                          ) ::
                          IO (Either BusRequestError BrowseEventsResult)
                      case result of
                        Left failure | busRequestErrorCode failure == Code.BusRequestTimeout -> atomically (modifyTVar' failures (+ 1))
                        Left failure -> ioError (userError ("refused bus request failed but not as timed out: " ++ show failure))
                        Right _ -> ioError (userError "refused bus request returned")
                  )
        ClientClockCasesSubjectUnansweredRequest ->
          Just
            <$> async
              ( do
                  result <- try (Gateway.healthCheck (Http.gateway http)) :: IO (Either SomeException HealthResponse)
                  case result of { Left _ -> atomically (modifyTVar' failures (+ 1)); Right _ -> ioError (userError "unanswered health request returned") }
              )
        ClientClockCasesSubjectUnansweredEmit ->
          Just
            <$> async
              ( do
                  result <-
                    try
                      ( Transport.emit
                          (Http.transport http)
                          (BusFrame (Channel.channelName Channel.FrameAddEntityType) Nothing (BusFramePayload (KM.singleton "entityType" (String "clock"))) Nothing)
                      ) ::
                      IO (Either SomeException (Maybe Integer))
                  case result of { Left _ -> pure (); Right _ -> ioError (userError "unanswered emit returned") }
              )
        _ -> pure Nothing
      release <- newIORef (pure ())
      when (subject == ClientClockCasesSubjectScopeLetGo) $ do
        Time.settle
        Transport.subscribeToResource (Http.transport http) resource >>= writeIORef release
      let action = case subject of
            ClientClockCasesSubjectScopeTaken -> Transport.subscribeToResource (Http.transport http) resource >>= writeIORef release
            ClientClockCasesSubjectScopeLetGo -> readIORef release >>= id
            ClientClockCasesSubjectHandoffLinger -> Transport.subscribeToResource (Http.transport http) resource >>= writeIORef release
            _ -> pure ()
          count =
            readTVarIO
              ( if subject == ClientClockCasesSubjectDegradedStream
                  then degraded
                  else
                    if subject == ClientClockCasesSubjectHandoffLinger
                      then closed
                      else if subject `elem` [ClientClockCasesSubjectUnansweredRequest, ClientClockCasesSubjectTimedOutBusRequest] then failures else asks
              )
          finish =
            (readIORef release >>= id)
              `finally` (mapM_ cancel owned `finally` (cancel watcher `finally` Http.dispose http))
      pure (Scenario action count finish)

discoveryClockCases :: FilePath -> DiscoveredKB -> IO [ClientClockCasesSubject]
discoveryClockCases protocol kb = do
  table <- ProtocolData.clientClockCases protocol
  clockCasesFor table [ClientClockCasesSubjectDiscovery] $ \clock _ -> do
    readCount <- newTVarIO 0
    let transport = Discovery.DiscoveryTransport $ atomically $ do
          count <- readTVar readCount
          writeTVar readCount (count + 1)
          pure
            ( if count == 0
                then DiscoveryReadDiscoveryManaged (DiscoveryManaged DiscoveryManagedKindManaged [kb])
                else DiscoveryReadDiscoveryUnchanged (DiscoveryUnchanged DiscoveryUnchangedKindUnchanged)
            )
        options = Discovery.DiscoveryOptions (Time.now clock) (Time.waitUntil clock) Timing.discoveryIntervalMs
    worker <- async (Stream.effects (Discovery.subscribeDiscovery options transport))
    pure (Scenario (pure ()) (readTVarIO readCount) (cancel worker))

cacheClockCases :: FilePath -> IO [ClientClockCasesSubject]
cacheClockCases protocol = do
  table <- ProtocolData.clientClockCases protocol
  clockCasesFor table [ClientClockCasesSubjectSaveDebounce] $ \clock _ -> do
    saves <- newTVarIO 0
    values <- newIORef (0 :: Int)
    let persister = Cache.CachePersister (pure []) (\_ -> atomically (modifyTVar' saves (+ 1))) (pure ())
        options =
          Cache.CacheOptions
            (Time.now clock)
            (Time.waitUntil clock)
            (Just persister)
            (const (pure (pure ())))
    cache <- Cache.newCache (pure :: Int -> IO Int) options
    let action = atomicModifyIORef' values (\n -> (n + 1, n + 1)) >>= Cache.set cache 1
    pure (Scenario action (readTVarIO saves) (Cache.dispose cache))

fixture :: (FromJSON value) => Map.Map Text Value -> Text -> IO value
fixture fixtures name = case Map.lookup name fixtures of
  Nothing -> ioError (userError ("missing client clock fixture " ++ Text.unpack name))
  Just value -> case fromJSON value of Error message -> ioError (userError message); Success parsed -> pure parsed

-- | A client over an in-process transport that hands each frame it sends to answer, with the input it replies on.
inProcessClient :: Time.ControlledTime -> (Transport.TransportInput -> BusFrame -> IO ()) -> IO (Client.Client, Transport.TransportInput)
inProcessClient time answer = do
  ids <- newTVarIO (0 :: Integer)
  inputCell <- newEmptyTMVarIO
  let unexpected :: IO value
      unexpected = ioError (userError "unexpected content read in a client clock case")
      contents =
        Content.ContentTransport
          (\_ _ -> unexpected)
          (\_ _ _ -> unexpected)
          (\_ _ _ _ -> unexpected)
          (\_ _ -> unexpected)
          (\_ _ -> unexpected)
          (\_ _ _ -> unexpected)
          (\_ -> unexpected)
          (\_ -> unexpected)
          (\_ -> unexpected)
          (\_ -> unexpected)
          (\_ _ -> unexpected)
          (pure ())
      options =
        Bus.BusOptions
          (Time.now time)
          (Time.waitUntil time)
          (atomically $ do modifyTVar' ids (+ 1); Text.pack . show <$> readTVar ids)
      send frame = do
        input <- atomically (readTMVar inputCell)
        answer input frame
        pure Nothing
  (carrier, input) <- Transport.newTransport (Transport.TransportOptions "local://clock" (Set.fromList Channel.channelNames) send (pure ()))
  atomically (putTMVar inputCell input)
  Transport.setState input Transport.ConnectionStateConnecting
  Transport.setState input Transport.ConnectionStateOpen
  client <- Client.newClient carrier contents Nothing options Settings.protocolClientTiming Settings.protocolTransportTiming Nothing
  pure (client, input)

-- | Answers the request a frame asks, on channel, with value.
reply :: Transport.TransportInput -> BusFrame -> Channel.Channel scope value -> value -> IO ()
reply input frame channel value = case Channel.encodePayload channel value of
  Object fields -> Transport.receive input (BusFrame (Channel.channelName channel) (busFrameCorrelationId frame) (BusFramePayload fields) Nothing)
  _ -> ioError (userError "a client clock case's reply is not an object")

clientClockCases :: FilePath -> Map.Map Text Value -> IO [ClientClockCasesSubject]
clientClockCases protocol fixtures = do
  table <- ProtocolData.clientClockCases protocol
  clockCasesFor table [ClientClockCasesSubjectInvalidationWindow] $ \time _ -> do
    count <- newTVarIO 0
    identity <- either (ioError . userError) pure (mkResourceId "clock-resource")
    response <- fixture fixtures "BrowseEventsResult"
    (client, input) <- inProcessClient time $ \input frame -> do
      unless (busFrameChannel frame == Channel.channelName Channel.BrowseEventsRequested) (ioError (userError "unexpected client clock request"))
      atomically (modifyTVar' count (+ 1))
      reply input frame Channel.BrowseEventsResult response
    observer <- async (Cache.watch (Browse.events (Client.browse client) identity) (Stream.mapM_ (const (pure ()))))
    stored <- fixture fixtures "StoredEventResponse"
    let payload = case toJSON stored {storedEventResponseResourceId = Just identity} of Object fields -> BusFramePayload fields; _ -> error "stored event is not an object"
        action = Transport.receive input (BusFrame (Channel.channelName Channel.MarkAdded) Nothing payload (Just identity))
    pure (Scenario action (readTVarIO count) (Client.dispose client `finally` cancel observer))

-- | A client's job.pollUntilComplete of one job, naming no interval and no limit, over a transport that answers every
-- status request with that job running.
jobPollClockCases :: FilePath -> Map.Map Text Value -> IO [ClientClockCasesSubject]
jobPollClockCases protocol fixtures = do
  table <- ProtocolData.clientClockCases protocol
  clockCasesFor table [ClientClockCasesSubjectJobPoll, ClientClockCasesSubjectJobPollTimeout] $ \time row -> do
    asks <- newTVarIO 0
    timedOut <- newTVarIO 0
    identity <- either (ioError . userError) pure (mkJobId "polled-job")
    held <- fixture fixtures "JobRunning"
    let running = JobStatusResult (JobJobRunning held {jobRunningMetadata = (jobRunningMetadata held) {jobMetadataId = identity}})
    (client, _) <- inProcessClient time $ \input frame -> do
      unless (busFrameChannel frame == Channel.channelName Channel.JobStatusRequested) (ioError (userError "unexpected job poll request"))
      atomically (modifyTVar' asks (+ 1))
      reply input frame Channel.JobStatusResult running
    poller <- async $ do
      outcome <- try (Job.pollUntilComplete (Client.job client) identity Nothing Nothing)
      case outcome of
        Left failure | busRequestErrorCode failure == Code.BusRequestTimeout -> atomically (modifyTVar' timedOut (+ 1))
        Left failure -> throwIO failure
        Right _ -> ioError (userError "the poll of a running job ended")
    let counter = if ProtocolData.clientClockCasesCasesItemSubject row == ClientClockCasesSubjectJobPoll then asks else timedOut
        count = do
          ended <- poll poller
          case ended of
            Just (Left problem) -> throwIO problem
            _ -> readTVarIO counter
    pure (Scenario (pure ()) count (Client.dispose client `finally` cancel poller))
