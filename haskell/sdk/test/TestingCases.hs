{-# LANGUAGE OverloadedStrings #-}

module TestingCases (testingCases) where

import Control.Concurrent.Async (async, cancel, mapConcurrently_, wait)
import Control.Concurrent.STM
import Control.Exception (SomeException, bracket, displayException, try)
import Control.Monad (forM_, unless, void)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Result (..), Value (..), fromJSON, toJSON)
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import OpenTelemetry.Baggage qualified as Baggage
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (attachContext, detachContext, getContext)
import OpenTelemetry.Propagator qualified as Propagator
import OpenTelemetry.Trace.Core qualified as Trace
import OpenTelemetry.Trace.Id qualified as Id
import OpenTelemetry.Trace.TraceState qualified as TraceState
import SessionCases (jwt)
import Streaming.Prelude qualified as Stream
import System.Timeout (timeout)
import Test.QuickCheck qualified as QC
import Test.QuickCheck.Random qualified as QR
import Xynolog.Bus qualified as Bus
import Xynolog.Channels qualified as Channel
import Xynolog.Client qualified as Client
import Xynolog.Content qualified as Content
import Xynolog.Internal.Generated.OptionDefaults qualified as OptionDefaults
import Xynolog.Registry.Factory qualified as Factory
import Xynolog.Registry.Stored qualified as Stored
import Xynolog.Retry (RetryOptions (..))
import Xynolog.Session qualified as Session
import Xynolog.SessionStorage qualified as Storage
import Xynolog.State.SessionSignals qualified as Signals
import Xynolog.StateValue qualified as State
import Xynolog.Telemetry qualified as Telemetry
import Xynolog.Testing.Client qualified as Testing
import Xynolog.Testing.Liveness qualified as Live
import Xynolog.Testing.Sessions qualified as Sessions
import Xynolog.Testing.Storage qualified as Shared
import Xynolog.Testing.Transport qualified as Faulty
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

fixture :: (FromJSON result) => Map.Map Text Value -> Text -> IO result
fixture fixtures name = case Map.lookup name fixtures of
  Just value -> case fromJSON value of Success parsed -> pure parsed; Error diagnostic -> ioError (userError diagnostic)
  Nothing -> ioError (userError "missing consumer-toolkit fixture")

clockOptions :: Time.ControlledTime -> IO (RetryOptions, Bus.BusOptions)
clockOptions time = do
  ids <- newTVarIO (0 :: Integer)
  pure
    ( RetryOptions (Time.now time) (Time.waitUntil time) (pure 0),
      Bus.BusOptions
        (Time.now time)
        (Time.waitUntil time)
        (atomically (modifyTVar' ids (+ 1) >> Text.pack . show <$> readTVar ids))
    )

qc :: QC.Args
qc = QC.stdArgs {QC.maxSuccess = 8, QC.chatty = False, QC.replay = Just (QR.mkQCGen 71, 0)}

refuses :: String -> IO () -> IO ()
refuses word action = do
  result <- try action :: IO (Either SomeException ())
  require ("testing harness did not refuse a broken " ++ word ++ " subject") (case result of Left problem -> Text.pack word `Text.isInfixOf` Text.pack (displayException problem); Right () -> False)

testingCases :: Map.Map Text Value -> IO ()
testingCases fixtures = do
  result <- timeout 20000000 $ do
    sharedCases
    livenessCases fixtures
    echoCases
    inTraceCases
    sessionCases fixtures
  require "consumer toolkit did not settle" (result == Just ())
  putStrLn "PASS consumer testing toolkit: controlled faults, L1/L2/L3 positive and negative subjects, shared contexts and real sessions"

sharedCases :: IO ()
sharedCases = do
  first <- Shared.newSharedStorage
  second <- Shared.context first
  notes <- newTVarIO []
  detach <- Storage.subscribe (Shared.storage first) (\key value -> atomically (modifyTVar' notes (++ [(key, value)])))
  Storage.set (Shared.storage first) "counter" "0"
  require "shared storage notified its own writer" . null =<< readTVarIO notes
  let increment _ = Storage.update (Shared.storage second) "counter" $ \previous -> case previous >>= readCount of
        Just value -> (Just (Text.pack (show (value + 1))), ())
        Nothing -> error "shared counter disappeared"
      readCount value = case reads (Text.unpack value) of [(count, "")] -> Just (count :: Integer); _ -> Nothing
  mapConcurrently_ increment [1 .. 200 :: Int]
  require "shared storage lost an atomic update" . (== Just "200") =<< Storage.get (Shared.storage first) "counter"
  require "shared storage missed other contexts' writes" . (== 200) . length =<< readTVarIO notes
  sequence_ detach
  Storage.delete (Shared.storage second) "counter"
  require "unsubscribed shared storage still delivered" . (== 200) . length =<< readTVarIO notes

livenessCases :: Map.Map Text Value -> IO ()
livenessCases fixtures = do
  description <- fixture fixtures "KbDescription"
  let answer name _ = if name == Channel.channelName Channel.BrowseKbRequested then pure (Just (toJSON (description :: KbDescription))) else Faulty.refuseUnscriptedOperation name mempty
      subjects = [Faulty.Deliver, Faulty.DropReply, Faulty.Delay 2, Faulty.DuplicateReply, Faulty.RejectEmit]
      runLiveness schedule setup = do
        time <- Time.newTime
        (clock, busOptions) <- clockOptions time
        let spec = Live.LivenessSpec (setup busOptions) 10 0 1 (pure [schedule]) answer clock
        bracket (async (Live.assertLivenessAxioms qc spec)) cancel $ \running -> do
          Time.advance time 100000000
          wait running
      good busOptions over consume = bracket
        (async (void (Bus.request (Bus.newBus busOptions Settings.protocolClientTiming (Faulty.carrier over)) Channel.BrowseKbRequestedOperation (BrowseKbRequest mempty) (Just 10))))
        cancel
        $ \request ->
          consume (Live.LivenessScenario [void (tryWait request)] [void (tryWait request)])
      tryWait request = try (wait request) :: IO (Either SomeException ())
  forM_ subjects (\schedule -> runLiveness schedule good)
  refuses "L1" (runLiveness Faulty.Deliver (\_ _ consume -> consume (Live.LivenessScenario [atomically retry] [])))
  refuses "L2" (runLiveness Faulty.Deliver (\_ _ consume -> consume (Live.LivenessScenario [] [atomically retry])))
  let subject multiply consume = do
        values <- newTVarIO []
        consume (Live.DeliverySubject (\identity -> atomically (modifyTVar' values (++ replicate multiply identity))) (pure ()) (readTVarIO values))
  Live.assertExactlyOnceDelivery qc (Live.deliveryOps 12) (subject 1)
  refuses "L3" (Live.assertExactlyOnceDelivery qc (pure [Live.Write, Live.Transition, Live.Write]) (subject 0))
  refuses "L3" (Live.assertExactlyOnceDelivery qc (pure [Live.Transition, Live.Write]) (subject 2))
  time <- Time.newTime
  (clock, busOptions) <- clockOptions time
  bracket
    (Faulty.newFaultyTransport clock [Faulty.DropReply, Faulty.Deliver] Faulty.refuseUnscriptedOperation (Set.fromList Channel.globalChannels))
    (Transport.dispose . Faulty.carrier)
    $ \over -> do
      Faulty.queueReply over (Channel.channelName Channel.BrowseKbRequested) [Just (toJSON (description :: KbDescription)), Just (toJSON description {kbDescriptionName = "next answer"})]
      let ask = Bus.request (Bus.newBus busOptions Settings.protocolClientTiming (Faulty.carrier over)) Channel.BrowseKbRequestedOperation (BrowseKbRequest mempty) (Just 10)
      bracket (async (void ask)) cancel $ \request -> do
        Time.advance time 10000000
        result <- tryWait request
        require "a dropped reply did not time out" (case result of Left _ -> True; Right () -> False)
      next <- ask
      require "lost reply did not consume its scripted answer" (kbDescriptionName (browseKbResultResponse next) == "next answer")
      require "fault schedule did not record both requests" . (== 2) . length =<< Faulty.requestLog over

-- | An emitted frame comes back to the transport's listeners as a gateway
-- relays it: in the trace it was sent in, written as W3C Trace Context whatever
-- propagator is installed, and in none when it was sent in none. Work
-- continuing a carrier of a version above 00 is in its trace, written as 00,
-- when what follows the flags begins with '-', and in the caller's otherwise,
-- here none.
echoCases :: IO ()
echoCases = do
  time <- Time.newTime
  (clock, _) <- clockOptions time
  let carriedTrace = TraceCarrier {traceCarrierTraceparent = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01", traceCarrierTracestate = Just "congo=t61rcWkgMzE"}
      laterVersion suffix = TraceCarrier {traceCarrierTraceparent = "01-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01" <> suffix, traceCarrierTracestate = Nothing}
      asVersion00 = TraceCarrier {traceCarrierTraceparent = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01", traceCarrierTracestate = Nothing}
      echoChannel = Channel.channelName Channel.FrameEntityTypeAdded
      hostPropagator = Propagator.Propagator ["x-host-trace"] (\_ context -> pure context) (\_ fields -> pure (Propagator.textMapFromList (("x-host-trace", "not a trace field") : Propagator.textMapToList fields)))
      echoedTrace (Transport.Arrived echoed) = Just (Transport.frameTrace echoed)
      echoedTrace (Transport.FrameRejected _) = Nothing
  bracket
    (Faulty.newFaultyTransport clock [] Faulty.refuseUnscriptedOperation (Set.fromList Channel.globalChannels))
    (Transport.dispose . Faulty.carrier)
    $ \over -> do
      let emitOnce = void (Transport.emit (Faulty.carrier over) (BusFrame echoChannel Nothing (BusFramePayload mempty) Nothing))
      Transport.frames (Faulty.carrier over) echoChannel $ \arriving -> do
        emitOnce
        Telemetry.inTrace (Just carriedTrace) emitOnce
        bracket Propagator.getGlobalTextMapPropagator Propagator.setGlobalTextMapPropagator $ \_ -> do
          Propagator.setGlobalTextMapPropagator hostPropagator
          Telemetry.inTrace (Just carriedTrace) emitOnce
        Telemetry.inTrace (Just (laterVersion "-what-01-adds")) emitOnce
        Telemetry.inTrace (Just (laterVersion "x")) emitOnce
        echoes <- timeout 5000000 (Stream.toList_ (Stream.take 5 arriving))
        require
          ("an emitted frame did not come back in the trace it was sent in: " ++ show echoes)
          (fmap (map echoedTrace) echoes == Just [Just Nothing, Just (Just carriedTrace), Just (Just carriedTrace), Just (Just asVersion00), Just Nothing])

-- | Work continuing a carrier (inTrace) is in the carrier's span, in the
-- caller's context otherwise: the caller's baggage survives. With no carrier,
-- or one W3C Trace Context does not read, the caller's span stays current;
-- after it, the caller's context is current again.
inTraceCases :: IO ()
inTraceCases = do
  tenant <- maybe (ioError (userError "the baggage key is not a token")) pure (Baggage.mkToken "tenant")
  callerSpan <- case Id.decodeTraceparent "00-11111111111111111111111111111111-2222222222222222-01" of
    Just (_, callerTraceId, callerSpanId, callerFlags) -> pure (Trace.wrapSpanContext (Trace.SpanContext {Trace.traceFlags = Trace.traceFlagsFromWord8 callerFlags, Trace.isRemote = True, Trace.traceId = callerTraceId, Trace.spanId = callerSpanId, Trace.traceState = TraceState.empty}))
    Nothing -> ioError (userError "the caller's traceparent is not W3C Trace Context")
  let carriedTrace = TraceCarrier {traceCarrierTraceparent = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01", traceCarrierTracestate = Nothing}
      unreadable = TraceCarrier {traceCarrierTraceparent = "01-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01x", traceCarrierTracestate = Nothing}
      observed = do
        context <- getContext
        current <- traverse Trace.getSpanContext (Context.lookupSpan context)
        pure (Id.spanIdBaseEncodedText Id.Base16 . Trace.spanId <$> current, Context.lookupBaggage context >>= Baggage.getValue tenant)
  outside <- getContext
  bracket (attachContext (Context.insertBaggage (Baggage.insert tenant (Baggage.element "acme") Baggage.empty) (Context.insertSpan callerSpan outside))) detachContext $ \_ -> do
    carried <- Telemetry.inTrace (Just carriedTrace) observed
    require ("work continuing a carrier was not in its span with the caller's baggage: " ++ show carried) (carried == (Just "b7ad6b7169203331", Just "acme"))
    unread <- Telemetry.inTrace (Just unreadable) observed
    require ("work continuing an unreadable carrier left the caller's span and baggage: " ++ show unread) (unread == (Just "2222222222222222", Just "acme"))
    none <- Telemetry.inTrace Nothing observed
    require ("work continuing no carrier left the caller's span and baggage: " ++ show none) (none == (Just "2222222222222222", Just "acme"))
    restored <- observed
    require ("the caller's context was not current again after its work: " ++ show restored) (restored == (Just "2222222222222222", Just "acme"))

sessionCases :: Map.Map Text Value -> IO ()
sessionCases fixtures = do
  time <- Time.newTime
  (clock, busOptions) <- clockOptions time
  let contents _ =
        pure
          ( Content.ContentTransport
              (\_ _ -> unexpected)
              (\_ _ _ -> unexpected)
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
              (pure ()),
            Nothing
          )
      unexpected :: IO result
      unexpected = ioError (userError "unscripted content in consumer-session case")
  scripted <-
    Sessions.newScriptedSessions
      clock
      busOptions
      Settings.protocolClientTiming
      Settings.protocolTransportTiming
      (pure 1800000000)
      (\_ name payload -> Faulty.refuseUnscriptedOperation name payload)
      contents
  user <- fixture fixtures "UserResponse"
  originalGrant <- fixture fixtures "StoredSession"
  let grant = originalGrant {storedSessionAccess = AccessToken (jwt 3600 9)}
  Sessions.saysWho scripted (Just user)
  store <- Storage.newMemoryStorage
  Stored.storeSession store "consumer-kb" grant
  consumerDid <- either (ioError . userError) pure (mkKbDid "did:web:consumer.test")
  let kb = KnowledgeBase {knowledgeBaseDid = consumerDid, knowledgeBaseEndpoint = (KbEndpointLocalEndpoint (LocalEndpoint {localEndpointKbId = "consumer-kb", localEndpointKind = LocalEndpointKindLocal})), knowledgeBaseId = "consumer-kb", knowledgeBaseLabel = "Consumer", knowledgeBaseLastRead = Nothing}
  bracket Signals.newSessionSignals Signals.dispose $ \signals -> do
    let inputs = Factory.SessionFactoryOptions kb store signals
    bracket (Factory.openSession (Sessions.factory scripted) inputs) Session.closeOpenedSession $ \opened -> do
      Session.ready (Session.openedSession opened)
      require "scripted factory did not build a real validating session" . (== Just user) =<< atomically (State.current (Session.user (Session.openedSession opened)))
      require "scripted factory did not retain its carrier" . (== 1) . length =<< Sessions.transports scripted "consumer-kb"
      let options =
            Testing.TestSessionOptions
              (Session.client (Session.openedSession opened))
              "borrowed"
              Nothing
              (Stored.keptIn store "none")
              (pure 1800000000)
              clock
              Settings.protocolTransportTiming
      bracket (Testing.createTestSession options) Testing.closeTestSession $ \made -> do
        Session.ready (Testing.testSessionSession made)
        require "a test session given no knowledge base is not with the default one" (Session.kb (Testing.testSessionSession made) == OptionDefaults.testingCreateTestSessionKb)
      require "test session disposed its borrowed client" . (/= Transport.ConnectionStateClosed) =<< atomically (State.current (Client.state (Session.client (Session.openedSession opened))))
    Factory.revokeSession (Sessions.factory scripted) grant
    require "scripted revocation was not recorded" . (== [grant]) =<< Sessions.revoked scripted
