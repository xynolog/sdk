{-# LANGUAGE OverloadedStrings #-}

-- | Each job has a trace of its own (WORKER-CONTRACT T1): the one the answer to
-- its claim arrived in, or, when it arrived in none, one begun as the job was
-- read. What is said of the job is said in it, whatever code says it. A claim
-- and a list of workers are of no job, and are said in none.
module HeldTraceCases (heldTraceCases) where

import Control.Concurrent.STM
import Control.Exception (bracket, finally)
import Control.Monad (forM_, void)
import Data.Aeson (Value (..), object, toJSON, (.=))
import Data.Aeson.KeyMap qualified as KM
import Data.Char (isHexDigit)
import Data.IORef (readIORef)
import Data.Maybe (isJust)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import JobStage
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (getContext)
import OpenTelemetry.Processor.Span (FlushResult (..), ShutdownResult (..), SpanProcessor (..))
import OpenTelemetry.Propagator qualified as Propagator
import OpenTelemetry.Trace.Core (ImmutableSpan (..), SpanHot (..))
import OpenTelemetry.Trace.Core qualified as Trace
import OpenTelemetry.Trace.Id qualified as Id
import OpenTelemetry.Trace.Sampler (alwaysOff)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels qualified as Channel
import Xynolog.Client qualified as Client
import Xynolog.Internal.Transport qualified as Internal
import Xynolog.Job qualified as Job
import Xynolog.Retry (RetryOptions (..))
import Xynolog.Telemetry qualified as Telemetry
import Xynolog.Testing.Transport qualified as Faulty
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types
import Xynolog.Worker qualified as Worker

heldTraceCases :: IO ()
heldTraceCases = namedCases "a held job's trace" cases

-- | A trace as W3C Trace Context states one, whose ids repeat a digit: no
-- job's, as a worker's code serving something else is in.
elsewhere :: Char -> TraceCarrier
elsewhere digit = TraceCarrier {traceCarrierTraceparent = Text.intercalate "-" ["00", Text.replicate 32 (Text.singleton digit), Text.replicate 16 (Text.singleton digit), "01"], traceCarrierTracestate = Nothing}

-- | The trace an answer arrives in.
arriving :: TraceCarrier
arriving = TraceCarrier {traceCarrierTraceparent = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01", traceCarrierTracestate = Just "congo=t61rcWkgMzE"}

inTraceOf :: TraceCarrier -> IO result -> IO result
inTraceOf = Telemetry.inTrace . Just

-- | The id of the trace a carrier states.
idOf :: TraceCarrier -> Text
idOf carrier = case Text.splitOn "-" (traceCarrierTraceparent carrier) of
  _ : identity : _ -> identity
  _ -> ""

-- | The id of the trace each frame on a channel was sent in: none for one sent
-- in none.
idsOn :: Stage -> Text -> IO [Maybe Text]
idsOn stage name = map (fmap idOf) <$> tracesOn stage name

aMark :: Text -> Value
aMark identity = running identity "mark" [] highlighting

-- | A mark job whose params are not a mark job's.
malformed :: Text -> Value
malformed identity = running identity "mark" [] (with ["density" .= ("many" :: Text)] highlighting)

claimsAt :: Client.Client -> IO Worker.Claims
claimsAt owned = do
  accepts <- decoded (object ["jobType" .= ("mark" :: Text), "params" .= object ["motivation" .= ("highlighting" :: Text)]])
  worker <- Worker.newWorker [accepts] Nothing Nothing
  Job.claim (Client.job owned) worker Nothing

asMark :: Worker.SomeHeldJob -> IO (Worker.HeldJob MarkJobResult)
asMark job = case job of
  Worker.HeldMark held' -> pure held'
  Worker.HeldYield _ -> ioError (userError "it is no mark job")

finish :: Worker.HeldJob MarkJobResult -> IO ()
finish job = decoded (object ["found" .= (0 :: Integer)]) >>= \result -> void (Worker.complete job result Nothing)

commitOf :: Worker.HeldJob MarkJobResult -> IO ()
commitOf job = decoded (annotated "ann-1") >>= \annotation -> Worker.commit job (Worker.resourceId job) [annotation] Nothing

-- | Everything a held job sends up to its completion, by the channel it is sent
-- on.
sendings :: [(Text, Worker.HeldJob MarkJobResult -> IO ())]
sendings =
  [ ("job:report-progress", \job -> decoded (object ["percentage" .= (50 :: Integer)]) >>= Worker.progress job),
    ("job:checkpoint", \job -> decoded (object ["completedUnits" .= ["Person" :: Text]]) >>= Worker.checkpoint job),
    ("mark:commit", commitOf),
    ("job:settle", finish)
  ]

quietly :: SpanProcessor
quietly = observing (const (pure ()))

observing :: (ImmutableSpan -> IO ()) -> SpanProcessor
observing ended' =
  SpanProcessor
    { spanProcessorOnStart = \_ _ -> pure (),
      spanProcessorOnEnd = ended',
      spanProcessorShutdown = pure ShutdownSuccess,
      spanProcessorForceFlush = pure FlushSuccess
    }

-- | Runs an action under a tracer, which is the process's until it ends.
under :: [SpanProcessor] -> Trace.TracerProviderOptions -> IO result -> IO result
under processors options action = do
  ambient <- Trace.getGlobalTracerProvider
  (Trace.createTracerProvider processors options >>= Trace.setGlobalTracerProvider >> action) `finally` Trace.setGlobalTracerProvider ambient

inSpanNamed :: Text -> IO result -> IO result
inSpanNamed name action = do
  provider <- Trace.getGlobalTracerProvider
  tracer <- Trace.getTracer provider (Trace.instrumentationLibrary "held-trace-cases" "0") Trace.tracerOptions
  Trace.inSpan'' tracer name Trace.defaultSpanArguments (const action)

activeSpan :: IO (Maybe Trace.SpanContext)
activeSpan = Context.lookupSpan <$> getContext >>= traverse Trace.getSpanContext

-- | Runs an action once with no propagator installed, and once with a host's
-- that reads and writes no W3C Trace Context, which the SDK never calls: a
-- trace an answer carries is read as W3C Trace Context states it, whichever is
-- installed.
whateverThePropagator :: IO () -> IO ()
whateverThePropagator action = do
  hostCalls <- newTVarIO (0 :: Int)
  let calls value = atomically (modifyTVar' hostCalls (+ 1)) >> pure value
      noPropagator = Propagator.Propagator [] (\_ context -> pure context) (\_ fields -> pure fields)
      hosts = Propagator.Propagator ["x-host-trace"] (const calls) (const calls)
  forM_ [noPropagator, hosts] $ \propagator ->
    bracket Propagator.getGlobalTextMapPropagator Propagator.setGlobalTextMapPropagator $ \_ -> Propagator.setGlobalTextMapPropagator propagator >> action
  readTVarIO hostCalls >>= \count -> equal "how often the host's propagator was asked" count 0

cases :: [(String, IO ())]
cases =
  [ ( "a claim is made in no trace, whatever span the job before it was ended in",
      withStage [] $ \stage -> do
        mapM_ (offer stage . aMark) ["job-1", "job-2", "job-3"]
        claims <- claimsAt (client stage)
        first <- held stage claims >>= asMark
        inTraceOf (Worker.trace first) (inSpanNamed "the worker's" (commitOf first >> finish first))
        second <- held stage claims >>= asMark
        _ <- inTraceOf (elsewhere '8') (Worker.fail second "kaboom" Nothing Nothing)
        third <- held stage claims >>= asMark
        _ <- inTraceOf (elsewhere '9') (Worker.release third Nothing Nothing)
        _ <- awaitSent stage "job:claim" 4
        idsOn stage "mark:commit" >>= \ids -> equal "a commit made in the job's span" ids [Just (idOf (Worker.trace first))]
        tracesOn stage "job:claim" >>= \traces -> equal "the claims" traces [Nothing, Nothing, Nothing, Nothing]
    ),
    ( "the first claim, the list before it, and the claim an announcement wakes are made in no trace",
      withStage [] $ \stage -> do
        claims <- claimsAt (client stage)
        -- The claims are first read inside a span.
        reading <- inTraceOf (elsewhere '9') (given stage claims)
        _ <- awaitSent stage "job:claim" 1
        offer stage (aMark "job-1")
        inTraceOf (elsewhere '7') (announce stage (waiting "highlighting"))
        _ <- reading
        tracesOn stage "job:claim" >>= \traces -> equal "the claims" traces [Nothing, Nothing]
        tracesOn stage "job:register-workers" >>= \traces -> equal "the list" traces [Nothing]
    ),
    ( "a held job states the trace its answer arrived in, and one of its own when it arrived in none",
      whateverThePropagator . withStage [] $ \stage -> do
        mapM_ (offer stage . aMark) ["job-1", "job-2", "job-3"]
        arrivesIn stage "job:claim" [arriving]
        claims <- claimsAt (client stage)
        first <- held stage claims >>= asMark
        equal "the trace the answer arrived in" (Worker.trace first) arriving
        inTraceOf (elsewhere '7') (finish first)
        second <- held stage claims >>= asMark
        require ("a trace begun for a job is no fresh one, unsampled: " ++ show (Worker.trace second)) (fresh (Worker.trace second))
        finish second
        third <- held stage claims >>= asMark
        equal "each has its own" (Set.size (Set.fromList (idOf (elsewhere '7') : map (idOf . Worker.trace) [first, second, third]))) 4
    ),
    ( "a job whose params are not its job type's is failed in the trace its answer arrived in, or in one of its own",
      whateverThePropagator . withStage [] $ \stage -> do
        mapM_ (offer stage) [malformed "job-1", malformed "job-2", malformed "job-3", aMark "job-4"]
        arrivesIn stage "job:claim" [arriving]
        job <- claimsAt (client stage) >>= held stage >>= asMark
        failures <- idsOn stage "job:settle"
        equal "how many" (length failures) 3
        equal "the first" (take 1 failures) [Just (idOf arriving)]
        require "a job said its end in no trace" (all isJust failures)
        equal "each has its own, and so has the job held after them" (Set.size (Set.fromList (Just (idOf (Worker.trace job)) : failures))) 4
        tracesOn stage "job:claim" >>= \traces -> equal "the claims" traces [Nothing, Nothing, Nothing, Nothing]
    ),
    ( "a job is given back at a stop in its own trace, not the stopper's",
      whateverThePropagator . forM_ [[arriving], []] $ \arrivedIn -> withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        arrivesIn stage "job:claim" arrivedIn
        claims <- claimsAt (client stage)
        job <- held stage claims >>= asMark
        inTraceOf (elsewhere '9') (Worker.stop claims)
        idsOn stage "job:settle" >>= \ids -> equal "the end" ids [Just (idOf (Worker.trace job))]
    ),
    ( "a job its code goes on from without an end is failed in its own trace",
      whateverThePropagator . withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        arrivesIn stage "job:claim" [arriving]
        claims <- claimsAt (client stage)
        _ <- inTraceOf (elsewhere '9') (Worker.next claims (const (pure ())))
        _ <- awaitSent stage "job:settle" 1
        idsOn stage "job:settle" >>= \ids -> equal "the end" ids [Just (idOf arriving)]
    ),
    ( "how a held job stands is asked in the job's trace",
      withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        job <- claimsAt (client stage) >>= held stage >>= asMark
        refuseAnnouncement stage
        _ <- awaitSent stage "job:status-requested" 1
        idsOn stage "job:status-requested" >>= \ids -> equal "the question" ids [Just (idOf (Worker.trace job))]
    ),
    ( "what a job sends from code in no trace, or in another's, is sent in the job's own, whatever tracer is installed",
      forM_ tracers $ \(tracer, processors, options) -> under processors options . forM_ [id, inTraceOf (elsewhere '9') . inSpanNamed "elsewhere"] $ \calling -> withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        arrivesIn stage "job:claim" [arriving]
        job <- claimsAt (client stage) >>= held stage >>= asMark
        forM_ sendings $ \(channel, send) -> do
          calling (send job)
          tracesOn stage channel >>= \traces -> equal (Text.unpack channel ++ " under " ++ tracer) traces [Just arriving]
    ),
    ( "what a job sends from a span of its own trace is sent in that span, whatever tracer is installed",
      forM_ tracers $ \(tracer, processors, options) -> under processors options . withStage [] $ \stage -> do
        offer stage (aMark "job-1")
        arrivesIn stage "job:claim" [arriving]
        job <- claimsAt (client stage) >>= held stage >>= asMark
        forM_ sendings $ \(channel, send) -> do
          called <- inTraceOf (Worker.trace job) (inSpanNamed "the worker's" (inSpanNamed "a step" (send job >> activeSpan)))
          spans <- map sentSpan <$> sentOn stage channel
          equal (Text.unpack channel ++ " under " ++ tracer) spans [called]
          require "the span is of no trace" (isJust called)
    ),
    ( "a job failed or given back from code in another trace is ended in its own",
      withStage [] $ \stage -> do
        mapM_ (offer stage . aMark) ["job-1", "job-2"]
        claims <- claimsAt (client stage)
        first <- held stage claims >>= asMark
        _ <- inTraceOf (elsewhere '8') (Worker.fail first "kaboom" Nothing Nothing)
        second <- held stage claims >>= asMark
        _ <- inTraceOf (elsewhere '9') (Worker.release second Nothing Nothing)
        idsOn stage "job:settle" >>= \ids -> equal "their ends" ids (map (Just . idOf . Worker.trace) [first, second])
    ),
    ( "a job whose answer's receipt was recorded is in that receipt's trace, and one whose receipt was not has a fresh one",
      do
        forM_ [[], [quietly]] $ \processors -> under processors Trace.emptyTracerProviderOptions . withStage [] $ \stage -> do
          offer stage (aMark "job-1")
          job <- claimsAt (client stage) >>= held stage >>= asMark
          require ("a trace begun for a job is no fresh one, unsampled: " ++ show (Worker.trace job)) (fresh (Worker.trace job))
        withStage [Answered, Lost] $ \stage -> do
          offer stage (aMark "job-1")
          reading <- claimsAt (client stage) >>= given stage
          _ <- awaitSent stage "job:claim" 1
          correlated <- map (busFrameCorrelationId . sentFrame) <$> sentOn stage "job:claim"
          forM_ correlated $ \correlation ->
            atomically (Internal.receiveContextSTM Nothing (Just arriving) (input stage) (BusFrame "job:claimed" correlation (BusFramePayload (KM.singleton "response" (object ["job" .= aMark "job-1"]))) Nothing))
          reading >>= \handed -> case handed of
            Just (Right job) -> equal "the trace of its receipt" (Worker.withHeldJob job Worker.trace) arriving
            _ -> ioError (userError "no job was handed over")
    ),
    ("a job claimed over the testing kit's transport is in the trace its answer's arrival began", overTheDouble)
  ]
  where
    tracers =
      [ ("no tracer", [], Trace.emptyTracerProviderOptions),
        ("a recording tracer", [quietly], Trace.emptyTracerProviderOptions),
        ("a dropping tracer", [quietly], Trace.emptyTracerProviderOptions {Trace.tracerProviderOptionsSampler = alwaysOff})
      ]
    fresh carrier = case Text.splitOn "-" (traceCarrierTraceparent carrier) of
      ["00", identity, parent, "00"] -> Text.length identity == 32 && Text.length parent == 16 && Text.all isHexDigit (identity <> parent) && Text.any (/= '0') identity && Text.any (/= '0') parent
      _ -> False

-- | A job claimed over the testing kit's transport, its answer sent under no
-- trace, is in the trace its answer's arrival began, as over the wire: the
-- double marks a frame's arrival as the HTTP transport does, one root
-- @bus.recv:job:claimed@ span, so the installed tracer's sampler, parent-based
-- as a deployment's is, records what is done for the job.
overTheDouble :: IO ()
overTheDouble = do
  seen <- newTVarIO []
  let recording = observing $ \done -> do
        hot <- readIORef (spanHot done)
        parent <- traverse Trace.getSpanContext (spanParent done)
        atomically (modifyTVar' seen (++ [(hotName hot, spanContext done, parent)]))
      job = aMark "job-1"
  under [recording] Trace.emptyTracerProviderOptions $ do
    offered' <- newTVarIO True
    clock' <- newTVarIO 0
    ids <- newTVarIO (0 :: Integer)
    let waits due = atomically (readTVar clock' >>= check . (>= due))
        busClock = Bus.BusOptions (readTVarIO clock') waits (atomically (modifyTVar' ids (+ 1) >> Text.pack . show <$> readTVar ids))
        answers name payload = case name of
          "job:register-workers" -> pure (Just (object ["held" .= ([] :: [Value])]))
          "job:claim" -> Just (object ["job" .= job]) <$ atomically (writeTVar offered' False)
          "job:settle" -> pure (Just (object ["accepted" .= True, "job" .= ended job (Object payload)]))
          _ -> ioError (userError ("nothing is scripted to answer " ++ Text.unpack name))
    over' <- Faulty.newFaultyTransport (RetryOptions (readTVarIO clock') waits (pure 0)) [] answers (Set.fromList Channel.channelNames)
    Faulty.refuseWhen over' $ \name _ -> do
      left <- readTVarIO offered'
      pure (if name == "job:claim" && not left then Just (KM.fromList [("message", "No pending job matches"), ("code", "none-pending")]) else Nothing)
    bracket (Client.newClient (Faulty.carrier over') noContent Nothing busClock Settings.protocolClientTiming Settings.protocolTransportTiming Nothing) Client.dispose $ \owned -> do
      claims <- claimsAt owned
      _ <- Worker.next claims $ \handed -> case handed of
        Right some -> do
          mine <- asMark some
          inTraceOf (Worker.trace mine) (inSpanNamed "the worker's" (pure ()))
          (arrivals', worked) <- atomically $ do
            spans <- readTVar seen
            let named name = [(context, parent) | (called, context, parent) <- spans, called == name]
                pair = (named "bus.recv:job:claimed", named "the worker's")
            check (not (null (fst pair)) && not (null (snd pair)))
            pure pair
          let hex context = Id.traceIdBaseEncodedText Id.Base16 (Trace.traceId context) <> "-" <> Id.spanIdBaseEncodedText Id.Base16 (Trace.spanId context)
          case (arrivals', worked) of
            ([(arrival, Nothing)], [(_, Just parent)]) -> do
              require "the answer's arrival was not sampled" (Trace.isSampled (Trace.traceFlags arrival))
              equal "the job's trace" (toJSON (traceCarrierTraceparent (Worker.trace mine))) (String ("00-" <> hex arrival <> "-01"))
              equal "what was done for the job is its arrival's child" (hex parent) (hex arrival)
            _ -> ioError (userError ("the arrival was not recorded as one span of no parent, with the job's work its child: " ++ show (arrivals', worked)))
          finish mine
        Left refusal -> ioError (userError ("the claim was refused: " ++ show refusal))
      Transport.dispose (Faulty.carrier over')
