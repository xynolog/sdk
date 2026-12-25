{-# LANGUAGE OverloadedStrings #-}

module BusCases (busCases) where

import Control.Concurrent.Async (async, cancel, wait)
import Control.Concurrent.STM
import Control.Exception (AsyncException (UserInterrupt), bracket, evaluate, finally, throwIO, try)
import Control.Monad (forM_, unless)
import Data.Aeson (Value (..), parseJSON, toJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Aeson.Types (parseEither)
import Data.Foldable (toList)
import Data.List (find)
import Data.Set qualified as Set
import Data.Text qualified as Text
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (attachContext, detachContext, getContext)
import Streaming (Of, Stream)
import Streaming.Prelude qualified as Stream
import System.Timeout (timeout)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors
import Xynolog.EventBus qualified as Local
import Xynolog.Internal.Running qualified as Running
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.StateValue qualified as State
import Xynolog.Timing qualified as Timing
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Transport.Facts (traceField, userField)
import Xynolog.Types

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

body :: Value -> BusFramePayload
body (Object fields) = BusFramePayload fields
body _ = error "test payload is not an object"

ready :: Transport.TransportInput -> IO ()
ready input = Transport.setState input Transport.ConnectionStateConnecting >> Transport.setState input Transport.ConnectionStateOpen

-- The failure report's first observation is a marker reported after a request settled, so the
-- request's refusal was never published to it.
unreported :: Transport.TransportInput -> Stream (Of TransportError) IO () -> IO ()
unreported input observations = do
  let marker = TransportError Code.TransportError "reported after the request settled" Nothing Nothing
  Transport.reportError input marker
  noticed <- Stream.toList_ (Stream.take 1 observations)
  require "a refused reply was published to the transport's failure report" (noticed == [marker])

rig :: (BusFrame -> IO (Maybe Integer)) -> IO () -> (Transport.Transport -> Transport.TransportInput -> IO result) -> IO result
rig send shutdown action =
  bracket
    (Transport.newTransport (Transport.TransportOptions "local://haskell" (Set.fromList channelNames) send shutdown))
    (Transport.dispose . fst)
    (uncurry action)

requestOptions :: TVar Integer -> TQueue Integer -> IO Bus.BusOptions
requestOptions clock waits = do
  ids <- newTVarIO (0 :: Integer)
  pure
    Bus.BusOptions
      { Bus.requestNow = readTVarIO clock,
        Bus.requestWaitUntil = \deadline -> do
          atomically (writeTQueue waits deadline)
          atomically (readTVar clock >>= check . (>= deadline)),
        Bus.nextCorrelationId = atomically $ do
          modifyTVar' ids (+ 1)
          number <- readTVar ids
          pure ("request-" <> Text.pack (show number))
      }

-- | Each failure row: the code a peer's failure states, the code its request fails with, and the code the failure is
-- read with.
busCases :: FilePath -> FrameAddEntityTypeCommand -> BrowseResourceRequest -> Value -> [(Maybe Text.Text, Code.BusRequestCode, Maybe Text.Text)] -> IO ()
busCases protocol command browse event failureRows = do
  result <- timeout 10000000 (requests command >> requestFailures command browse failureRows >> jobCancelOutcomes protocol >> scopesAndFrames event >> heardCases >> lifecycle >> keptForFirstReader >> contextCases command)
  require "typed bus liveness deadline expired" (result == Just ())
  putStrLn "PASS typed bus attachment, correlation, deadlines, scopes, identity, traces and disposal"

-- | The sdk suite's job-cancel-outcomes case run against the typed request: each request the case
-- asks is answered with the frame its backend emits next, and settles as the case says.
jobCancelOutcomes :: FilePath -> IO ()
jobCancelOutcomes protocol = do
  suite <- ProtocolData.sdkSuite protocol
  stated <- maybe (ioError (userError "the sdk suite has no job-cancel-outcomes case")) (pure . ProtocolData.corpusCaseJson) (find ((== "job-cancel-outcomes") . ProtocolData.corpusCaseName) suite)
  steps <- case stated of
    Object fields | Just (Array values) <- KM.lookup "steps" fields -> pure (toList values)
    _ -> ioError (userError "job-cancel-outcomes states no steps")
  let field name (Object fields) = KM.lookup name fields
      field _ _ = Nothing
      asked = [with | step <- steps, field "driver" step == Just (String "request"), Just with <- [field "with" step]]
      answered = [with | step <- steps, field "backend" step == Just (String "emit"), Just with <- [field "with" step]]
      settled = [step | step <- steps, Just _ <- [field "settles" step]]
  unless (length asked == length answered && length asked == length settled && not (null asked)) $
    ioError (userError "job-cancel-outcomes is not requests each answered once and settled once")
  forM_ (zip3 asked answered settled) $ \(askedWith, answeredWith, settledAs) -> do
    cancellation <- maybe (ioError (userError "a request states no payload")) (either (ioError . userError) pure . parseEither parseJSON) (field "payload" askedWith)
    (answeredOn, answerPayload) <- case (field "channel" answeredWith, field "payload" answeredWith) of
      (Just (String named), Just (Object fields)) -> pure (named, fields)
      _ -> ioError (userError "an answer states no channel and payload")
    inputCell <- newEmptyTMVarIO
    let send frame = do
          input <- atomically (readTMVar inputCell)
          Transport.receive input (BusFrame answeredOn (busFrameCorrelationId frame) (BusFramePayload answerPayload) Nothing)
          pure Nothing
    rig send (pure ()) $ \transport input -> do
      atomically (putTMVar inputCell input)
      ready input
      clock <- newTVarIO 0
      waits <- newTQueueIO
      options <- requestOptions clock waits
      outcome <- try (Bus.request (Bus.newBus options Settings.protocolClientTiming transport) JobCancelRequestedOperation cancellation Nothing) :: IO (Either BusRequestError JobCancelResultBusEnvelope)
      case (outcome, field "returns" settledAs, field "fails" settledAs >>= field "code") of
        (Right returned, Just expected, Nothing) -> require "a job cancellation returned other than job-cancel-outcomes says" (toJSON returned == expected)
        (Left problem, Nothing, Just expected) -> require "a job cancellation failed with another code than job-cancel-outcomes says" (toJSON (busRequestErrorCode problem) == expected)
        _ -> ioError (userError ("a job cancellation settled otherwise than job-cancel-outcomes says: " ++ show outcome))

-- | What an entity type new to the vocabulary is answered with.
added :: FrameAddOk
added = FrameAddOk (FrameAddOkResponse True)

requestFailures :: FrameAddEntityTypeCommand -> BrowseResourceRequest -> [(Maybe Text.Text, Code.BusRequestCode, Maybe Text.Text)] -> IO ()
requestFailures command browse failureRows = do
  let operation = FrameAddEntityTypeOperation
      (_, _, failure) = operationChannels operation
      failureWith code =
        KM.fromList
          ( ("message", String "peer refused")
              : ("details", String "preserved")
              : maybe [] (\value -> [("code", String value)]) code
          )
  mapM_
    ( \(stated, expected, readCode) -> do
        inputCell <- newEmptyTMVarIO
        let payload = failureWith stated
            send frame = do
              input <- atomically (readTMVar inputCell)
              Transport.receive input (BusFrame (channelName failure) (busFrameCorrelationId frame) (BusFramePayload payload) Nothing)
              pure Nothing
        rig send (pure ()) $ \transport input -> do
          atomically (putTMVar inputCell input)
          ready input
          clock <- newTVarIO 0
          waits <- newTQueueIO
          options <- requestOptions clock waits
          outcome <- try (Bus.request (Bus.newBus options Settings.protocolClientTiming transport) operation command Nothing) :: IO (Either BusRequestError FrameAddOk)
          case outcome of
            Left problem ->
              require
                "peer failure lost its code, its words, or the failure as read"
                (busRequestErrorCode problem == expected && busRequestErrorMessage problem == "peer refused" && busRequestFailure problem == Just (failureWith readCode))
            Right _ -> ioError (userError "failure reply became a successful result")
    )
    failureRows
  -- A failure that is not its channel's is refused, naming its first fault, and is never given words.
  -- It is told to the request awaiting it, and the transport's failure report carries nothing.
  mapM_
    ( \(payload, said) -> do
        inputCell <- newEmptyTMVarIO
        let send frame = do
              input <- atomically (readTMVar inputCell)
              Transport.receive input (BusFrame (channelName failure) (busFrameCorrelationId frame) (BusFramePayload payload) Nothing)
              pure Nothing
        rig send (pure ()) $ \transport input -> do
          atomically (putTMVar inputCell input)
          ready input
          clock <- newTVarIO 0
          waits <- newTQueueIO
          options <- requestOptions clock waits
          Transport.errors transport $ \observations -> do
            outcome <- try (Bus.request (Bus.newBus options Settings.protocolClientTiming transport) operation command Nothing) :: IO (Either TransportError FrameAddOk)
            case outcome of
              Left problem ->
                require
                  ("a failure that is not its channel's was not refused as " ++ Text.unpack said)
                  ( transportErrorCode problem == Code.TransportError
                      && transportErrorMessage problem == "a payload on " <> channelName failure <> " is not that channel's: " <> said
                  )
              Right _ -> ioError (userError "a failure that is not its channel's became a successful result")
            unreported input observations
    )
    [ (KM.empty, "it has no `message`"),
      (KM.fromList [("code", String "not-found")], "it has no `message`"),
      (KM.fromList [("message", String "peer refused"), ("code", Number 7)], "its `code` is malformed")
    ]
  -- A malformed result is an error at the typed boundary, told to the request awaiting it alone.
  inputCell <- newEmptyTMVarIO
  let (_, result, _) = operationChannels BrowseResourceRequestedOperation
      send frame = do
        input <- atomically (readTMVar inputCell)
        Transport.receive input (BusFrame (channelName result) (busFrameCorrelationId frame) (BusFramePayload KM.empty) Nothing)
        pure Nothing
  rig send (pure ()) $ \transport input -> do
    atomically (putTMVar inputCell input)
    ready input
    clock <- newTVarIO 0
    waits <- newTQueueIO
    options <- requestOptions clock waits
    Transport.errors transport $ \observations -> do
      outcome <- try (Bus.request (Bus.newBus options Settings.protocolClientTiming transport) BrowseResourceRequestedOperation browse Nothing) :: IO (Either TransportError BrowseResourceResult)
      case outcome of
        Left problem -> require "malformed result did not name its missing member" (transportErrorCode problem == Code.TransportError && Text.isInfixOf "it has no `response`" (transportErrorMessage problem))
        Right _ -> ioError (userError "malformed result was accepted")
      unreported input observations
  bracket
    ( Transport.newTransport
        ( Transport.TransportOptions
            "local://unsubscribed"
            Set.empty
            (const (ioError (userError "unsubscribed request emitted")))
            (pure ())
        )
    )
    (Transport.dispose . fst)
    $ \(transport, _) -> do
      clock <- newTVarIO 0
      waits <- newTQueueIO
      options <- requestOptions clock waits
      outcome <- try (Bus.request (Bus.newBus options Settings.protocolClientTiming transport) operation command Nothing) :: IO (Either BusRequestError FrameAddOk)
      require "unsubscribed request waited or emitted" (fmap busRequestErrorCode (either Just (const Nothing) outcome) == Just Code.BusRequestUnsubscribed)
  rig (const (ioError (userError "invalid-correlation request emitted"))) (pure ()) $ \transport input -> do
    ready input
    clock <- newTVarIO 0
    waits <- newTQueueIO
    options <- requestOptions clock waits
    let invalid = options {Bus.nextCorrelationId = pure ""}
    outcome <- try (Bus.request (Bus.newBus invalid Settings.protocolClientTiming transport) operation command Nothing) :: IO (Either TransportError FrameAddOk)
    require "invalid correlation was not refused" (fmap transportErrorCode (either Just (const Nothing) outcome) == Just Code.TransportError)
    (_, _, pending, _) <- atomically (Transport.subscriptions input)
    require "invalid correlation entered the retention snapshot" (null pending)
  sent <- newEmptyTMVarIO
  rig (\_ -> atomically (putTMVar sent ()) >> pure Nothing) (pure ()) $ \transport input -> do
    ready input
    clock <- newTVarIO 0
    waits <- newTQueueIO
    options <- requestOptions clock waits
    let repeated = options {Bus.nextCorrelationId = pure "same-correlation"}
        bus = Bus.newBus repeated Settings.protocolClientTiming transport
    first <- async (Bus.request bus operation command Nothing)
    atomically (takeTMVar sent)
    second <- try (Bus.request bus operation command Nothing) :: IO (Either TransportError FrameAddOk)
    require "duplicate correlation replaced a live request" (fmap transportErrorCode (either Just (const Nothing) second) == Just Code.TransportConflict)
    (_, _, pending, _) <- atomically (Transport.subscriptions input)
    require "duplicate refusal forgot the first request" (pending == ["same-correlation"])
    cancel first
    (_, _, after, _) <- atomically (Transport.subscriptions input)
    require "cancelled duplicate-test request remained retained" (null after)

requests :: FrameAddEntityTypeCommand -> IO ()
requests command = do
  clock <- newTVarIO 0
  waits <- newTQueueIO
  options <- requestOptions clock waits
  inputCell <- newEmptyTMVarIO
  emitted <- newTQueueIO
  let operation = FrameAddEntityTypeOperation
      (_, result, _) = operationChannels operation
      resultName = channelName result
      reply frame payload = BusFrame resultName (busFrameCorrelationId frame) (body payload) Nothing
      send frame = do
        input <- atomically (readTMVar inputCell)
        (_, _, pending, _) <- atomically (Transport.subscriptions input)
        require "request was sent before its reply was tracked" (maybe False (`elem` pending) (busFrameCorrelationId frame))
        atomically (writeTQueue emitted frame)
        Transport.receive input (reply frame (encodePayload result added))
        pure (Just 1)
  rig send (pure ()) $ \transport input -> do
    atomically (putTMVar inputCell input)
    local <- Local.newEventBus
    releaseOne <- Transport.bridgeInto transport local
    releaseTwo <- Transport.bridgeInto transport local
    let bus = Bus.newBus options Settings.protocolClientTiming {Settings.busRequestTimeoutMs = 4321} transport
    Local.events local resultName $ \observations -> do
      worker <- async $ do
        value <- Bus.request bus operation command Nothing
        Local.local local (Transport.Frame (BusFrame resultName Nothing (body (toJSON value)) Nothing) Nothing)
        pure value
      deadline <- atomically (readTQueue waits)
      require "a request given no deadline did not wait its client's" (deadline == 4321 * 1000000)
      before <- atomically (tryReadTQueue emitted)
      require "request emitted before the stream opened" (before == Nothing)
      ready input
      answer <- wait worker
      seen <- Stream.toList_ (Stream.take 2 observations)
      require "typed request returned the wrong result" (answer == added)
      require
        "a duplicate bridge duplicated a raw frame, or the continuation overtook it"
        (map Transport.carriedCorrelationId seen == [Just "request-1", Nothing])
      (_, _, pending, _) <- atomically (Transport.subscriptions input)
      require "settled request remained tracked" (null pending)
    releaseOne >> releaseOne >> releaseTwo
    Local.closeEventBus local
  firstEmits <- atomically (flushTQueue emitted)
  require "request emitted more than once" (length firstEmits == 1)
  -- Cancellation while attachment is pending leaves no later emit.
  sent <- newTVarIO (0 :: Int)
  rig (\_ -> atomically (modifyTVar' sent (+ 1)) >> pure Nothing) (pure ()) $ \transport input -> do
    busOptions <- requestOptions clock waits
    let bus = Bus.newBus busOptions Settings.protocolClientTiming transport
    worker <- async (Bus.request bus operation command Nothing)
    _ <- atomically (readTQueue waits)
    cancel worker
    ready input
    count <- readTVarIO sent
    require "abandoned request emitted after attachment" (count == 0)
  -- The same deadline includes waiting for attachment.
  atomically (writeTVar clock 0)
  rig (\_ -> atomically (modifyTVar' sent (+ 1)) >> pure Nothing) (pure ()) $ \transport input -> do
    busOptions <- requestOptions clock waits
    let bus = Bus.newBus busOptions Settings.protocolClientTiming transport
    worker <- async (try (Bus.request bus operation command Nothing) :: IO (Either BusRequestError FrameAddOk))
    deadline <- atomically (readTQueue waits)
    atomically (writeTVar clock deadline)
    outcome <- wait worker
    require "attachment did not expire at the request deadline" (fmap busRequestErrorCode (either Just (const Nothing) outcome) == Just Code.BusRequestTimeout)
    ready input
    count <- readTVarIO sent
    require "timed-out request emitted after attachment" (count == 0)
  -- Timeout after send releases the retention hold; it is one emit, with no retry.
  atomically (writeTVar clock 0)
  rig (\frame -> atomically (writeTQueue emitted frame) >> pure Nothing) (pure ()) $ \transport input -> do
    ready input
    busOptions <- requestOptions clock waits
    let bus = Bus.newBus busOptions Settings.protocolClientTiming transport
    worker <- async (try (Bus.request bus operation command (Just 250)) :: IO (Either BusRequestError FrameAddOk))
    _ <- atomically (readTQueue emitted)
    deadline <- atomically (readTQueue waits)
    require "a request's own deadline did not replace its client's" (deadline == 250 * 1000000)
    atomically (writeTVar clock (deadline - 1))
    (_, _, pending, _) <- atomically (Transport.subscriptions input)
    require "request released tracking before its deadline" (pending == ["request-1"])
    atomically (writeTVar clock deadline)
    outcome <- wait worker
    require "sent request did not time out" (fmap busRequestErrorCode (either Just (const Nothing) outcome) == Just Code.BusRequestTimeout)
    (_, _, after, _) <- atomically (Transport.subscriptions input)
    require "timed-out request retained its correlation" (null after)
  -- Closing during a blocked emit cancels that emit and reports closed.
  atomically (writeTVar clock 0)
  entered <- newEmptyTMVarIO
  released <- newEmptyTMVarIO
  rig (\_ -> (atomically (putTMVar entered ()) >> atomically retry) `finally` atomically (putTMVar released ())) (pure ()) $ \transport input -> do
    ready input
    busOptions <- requestOptions clock waits
    worker <- async (try (Bus.request (Bus.newBus busOptions Settings.protocolClientTiming transport) operation command Nothing) :: IO (Either BusRequestError FrameAddOk))
    atomically (takeTMVar entered)
    Transport.dispose transport
    outcome <- wait worker
    require "closing during emit did not report closed" (fmap busRequestErrorCode (either Just (const Nothing) outcome) == Just Code.BusRequestClosed)
    cleanup <- atomically (tryTakeTMVar released)
    require "closing left the request's emit running" (cleanup == Just ())

-- | What a typed read of a channel gives for each thing its transport carried: a frame, a frame whose
-- payload is not the channel's, and a frame its transport refused; and what was carried on another
-- channel is never read as the channel's.
heardCases :: IO ()
heardCases = do
  resource <- either (ioError . userError) pure (mkResourceId "res-1")
  let focus = channelName BeckonFocus
      refusal =
        Bus.FrameRefusal
          { Bus.frameRefusalChannel = focus,
            Bus.frameRefusalMember = "correlationId",
            Bus.frameRefusalReason = FrameRefusalReasonMalformed,
            Bus.frameRefusalPayload = Nothing,
            Bus.frameRefusalScope = Nothing,
            Bus.frameRefusalCorrelationId = Nothing
          }
      carried =
        [ Transport.Arrived (Transport.Frame (BusFrame focus (Just "c-1") (body (Object (KM.fromList [("resourceId", String "res-1")]))) Nothing) Nothing),
          Transport.Arrived (Transport.Frame (BusFrame focus Nothing (body (Object (KM.fromList [("resourceId", Number 1998)]))) Nothing) Nothing),
          Transport.FrameRejected refusal
        ]
  case map (Bus.heard BeckonFocus) carried of
    [Bus.Heard delivered, Bus.Refused unread, Bus.Refused refused] -> do
      require "heard lost the frame's payload" (Bus.deliveredPayload delivered == BeckonFocusEvent Nothing resource)
      require "heard lost the frame's correlation id" (Bus.deliveredCorrelationId delivered == Just "c-1")
      require "heard named another fault" (Bus.frameRefusalMember unread == "payload.resourceId" && Bus.frameRefusalReason unread == FrameRefusalReasonMalformed)
      require "heard changed the transport's refusal" (refused == refusal)
    _ -> ioError (userError "heard did not give what a typed read of its channel gives")
  forM_ carried $ \one -> do
    elsewhere <- try (evaluate (Bus.heard BrowseResourceFailed one)) :: IO (Either TransportError (Bus.Heard CommandError))
    case elsewhere of
      Left failure ->
        require
          "another channel's frame failed in other words"
          (transportErrorCode failure == Code.TransportError && transportErrorMessage failure == "a frame on beckon:focus read as one on browse:resource-failed")
      Right _ -> ioError (userError "heard read another channel's frame as its own")

scopesAndFrames :: Value -> IO ()
scopesAndFrames event = rig (const (pure Nothing)) (pure ()) $ \transport input -> do
  clock <- newTVarIO 0
  waits <- newTQueueIO
  options <- requestOptions clock waits
  resource <- either (ioError . userError) pure (mkResourceId "scope-one")
  other <- either (ioError . userError) pure (mkResourceId "scope-two")
  user <- either (ioError . userError) pure (mkUserId "did:web:example.org:users:alice")
  let carrier = TraceCarrier "00-0123456789abcdef0123456789abcdef-0123456789abcdef-01" (Just "vendor=one")
      traced trace = case event of Object fields -> Object (KM.insert (Key.fromText userField) (toJSON user) (KM.insert (Key.fromText traceField) (toJSON trace) fields)); _ -> error "event fixture is not an object"
      payload = traced carrier
      refusedTrace = traced (carrier {traceCarrierTracestate = Just ""})
      frame scope value = BusFrame (channelName MarkAdded) Nothing (body value) (Just scope)
      bus = Bus.newBus options Settings.protocolClientTiming transport
  one <- Transport.subscribeToResource transport resource
  two <- Transport.subscribeToResource transport resource
  different <- Transport.subscribeToResource transport other
  one >> one
  (_, held, _, _) <- atomically (Transport.subscriptions input)
  require "scope references did not compose" (Set.fromList held == Set.fromList [resource, other])
  two >> different
  Bus.frames bus MarkAdded (InScope resource) $ \values -> Transport.stream transport (channelName MarkAdded) $ \carried -> do
    (_, attached, _, _) <- atomically (Transport.subscriptions input)
    require "typed observation did not hold its scope" (attached == [resource])
    Transport.receive input (frame other payload)
    Transport.receive input (frame resource (Object KM.empty))
    Transport.receive input (frame resource payload)
    Transport.receive input (frame resource refusedTrace)
    seen <- Stream.toList_ (Stream.take 3 values)
    arrived <- timeout 5000000 (Stream.toList_ (Stream.take 4 carried))
    payloads <- maybe (ioError (userError "the transport did not carry the channel's four frames")) pure arrived
    case seen of
      [Bus.Refused refusal, Bus.Heard delivered, Bus.Heard untraced] -> do
        require "missing member refusal lost its path" (Bus.frameRefusalReason refusal == FrameRefusalReasonLacks && Bus.frameRefusalMember refusal /= "")
        require "frame lost its authenticated emitter" (Bus.deliveredUserId delivered == Just user)
        require "frame lost its trace carrier" (Bus.deliveredTrace delivered == Just carrier)
        require "frame lost its scope" (Bus.deliveredScope delivered == Just resource)
        require "a trace carrier the required table refuses carried a trace" (Bus.deliveredTrace untraced == Nothing)
        require "trace metadata remained in a carried payload" (not (any (either (const False) (KM.member (Key.fromText traceField))) payloads))
      _ -> ioError (userError "typed frame refusal stopped the stream or lost order")
  (_, attachedAfter, _, _) <- atomically (Transport.subscriptions input)
  require "typed observation leaked its scope" (null attachedAfter)
  interrupted <- try (Bus.frames bus MarkAdded (InScope resource) (const (throwIO UserInterrupt))) :: IO (Either AsyncException ())
  require "scope swallowed caller cancellation" (interrupted == Left UserInterrupt)
  (_, attachedCancelled, _, _) <- atomically (Transport.subscriptions input)
  require "cancelled observation leaked a scope" (null attachedCancelled)

lifecycle :: IO ()
lifecycle = do
  closed <- newTVarIO (0 :: Int)
  rig (const (pure Nothing)) (atomically (modifyTVar' closed (+ 1))) $ \transport input -> do
    observations <- State.watch (Transport.state transport) $ \values -> do
      ready input
      Stream.toList_ (Stream.take 3 values)
    require "state watcher lost its initial value or ordering" (observations == [Transport.ConnectionStateInitial, Transport.ConnectionStateConnecting, Transport.ConnectionStateOpen])
    handover <- State.watch (Transport.state transport) $ \values -> do
      Transport.setState input Transport.ConnectionStateOpen
      Transport.setState input Transport.ConnectionStateReconnecting
      Stream.toList_ (Stream.take 2 values)
    require "an unchanged stream advertised a false reopen" (handover == [Transport.ConnectionStateOpen, Transport.ConnectionStateReconnecting])
    Transport.setState input Transport.ConnectionStateConnecting >> Transport.setState input Transport.ConnectionStateOpen
    ended <- newEmptyTMVarIO
    release <- Transport.on transport (channelName BeckonFocus) (\_ -> atomically (putTMVar ended ()) >> Transport.dispose transport)
    Transport.receive input (BusFrame (channelName BeckonFocus) Nothing (BusFramePayload KM.empty) Nothing)
    atomically (takeTMVar ended)
    Transport.dispose transport
    release >> release
    count <- readTVarIO closed
    require "owned callback disposal deadlocked or closed more than once" (count == 1)
    final <- atomically (State.current (Transport.state transport))
    require "closed state was not retained" (final == Transport.ConnectionStateClosed)
    replay <- State.watch (Transport.state transport) Stream.toList_
    require "closed state observation did not complete" (replay == [Transport.ConnectionStateClosed])
  -- Cancelling one close waiter does not abandon the transport's teardown.
  entered <- newEmptyTMVarIO
  finish <- newEmptyTMVarIO
  shutdowns <- newTVarIO (0 :: Int)
  rig
    (const (pure Nothing))
    (atomically (modifyTVar' shutdowns (+ 1) >> putTMVar entered ()) >> atomically (takeTMVar finish))
    $ \transport _ -> do
      first <- async (Transport.dispose transport)
      atomically (takeTMVar entered)
      cancel first
      second <- async (Transport.dispose transport)
      atomically (putTMVar finish ())
      wait second
      count <- readTVarIO shutdowns
      require "close waiter cancellation abandoned or repeated driver teardown" (count == 1)
  -- A driver's own close callback can close its handle without joining itself.
  transportCell <- newEmptyTMVarIO
  rig (const (pure Nothing)) (atomically (readTMVar transportCell) >>= Transport.dispose) $ \transport _ -> do
    atomically (putTMVar transportCell transport)
    Transport.dispose transport
  -- Closing is observable before teardown finishes; a producer racing that
  -- teardown must not publish another failure into the still-open queue.
  shuttingDown <- newEmptyTMVarIO
  finishClose <- newEmptyTMVarIO
  rig
    (const (pure Nothing))
    (atomically (putTMVar shuttingDown ()) >> atomically (takeTMVar finishClose))
    $ \transport input ->
      Transport.errors transport $ \observations -> do
        closer <- async (Transport.dispose transport)
        atomically (takeTMVar shuttingDown)
        Transport.reportError input (TransportError Code.TransportError "late producer failure" Nothing Nothing)
        atomically (putTMVar finishClose ())
        wait closer
        noticed <- Stream.toList_ observations
        require "a closing transport published a late producer failure" (null noticed)

-- | A transport nobody has read meets more failures than it keeps for a first
-- reader: the first reader is given the latest errorsKeptForFirstReaderCount,
-- in the order met, and then what comes after; a reader after it is given only
-- what comes after. What one keeps when it closes is dropped: a reader who
-- comes after is given nothing.
keptForFirstReader :: IO ()
keptForFirstReader = do
  let beyond = 3
      met =
        [ TransportError Code.TransportUnavailable (Text.pack ("request " <> show serial <> " unanswered")) Nothing Nothing
        | serial <- [1 .. fromInteger Timing.errorsKeptForFirstReaderCount + beyond]
        ]
      later = TransportError Code.TransportUnavailable "met once the first reader came" Nothing Nothing
  rig (const (pure Nothing)) (pure ()) $ \transport input -> do
    mapM_ (Transport.reportError input) met
    (first, second) <- Transport.errors transport $ \firstReader -> Transport.errors transport $ \secondReader -> do
      Transport.reportError input later
      Transport.dispose transport
      (,) <$> Stream.toList_ firstReader <*> Stream.toList_ secondReader
    require
      "the first reader was not given the latest the transport met before it came, in order, and then what came after"
      (first == drop beyond met <> [later])
    require "a reader after the first was given what was kept for the first" (second == [later])
  rig (const (pure Nothing)) (pure ()) $ \transport input -> do
    Transport.reportError input (TransportError Code.TransportUnavailable "met before the transport closed" Nothing Nothing)
    Transport.dispose transport
    afterEnd <- Transport.errors transport Stream.toList_
    require "a reader who came after the transport closed was given what was kept" (null afterEnd)

contextCases :: FrameAddEntityTypeCommand -> IO ()
contextCases command = do
  key <- Context.newKey "sdk.context.case" :: IO (Context.Key Text.Text)
  outside <- getContext
  bracket (attachContext (Context.insert key "caller" outside)) detachContext $ \_ -> do
    let inherited = do
          context <- getContext
          require "SDK-owned async work lost its caller context" (Context.lookup key context == Just "caller")
    running <- Running.newRunning $ \report -> inherited >> report () >> pure ()
    Running.withReports running Stream.effects
    inputCell <- newEmptyTMVarIO
    let (_, result, _) = operationChannels FrameAddEntityTypeOperation
        send frame = do
          inherited
          input <- atomically (readTMVar inputCell)
          Transport.receive input (BusFrame (channelName result) (busFrameCorrelationId frame) (body (toJSON added)) Nothing)
          pure Nothing
    rig send inherited $ \transport input -> do
      atomically (putTMVar inputCell input)
      ready input
      clock <- newTVarIO 0
      waits <- newTQueueIO
      options <- requestOptions clock waits
      _ <- Bus.request (Bus.newBus options Settings.protocolClientTiming transport) FrameAddEntityTypeOperation command Nothing
      heard <- newEmptyTMVarIO
      release <- Transport.on transport (channelName BeckonFocus) (\_ -> inherited >> atomically (putTMVar heard ()))
      Transport.receive input (BusFrame (channelName BeckonFocus) Nothing (BusFramePayload KM.empty) Nothing)
      atomically (takeTMVar heard)
      release
  after <- getContext
  require "SDK operation changed its caller context" (Context.lookup key after == Context.lookup key outside)
