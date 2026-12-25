{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RankNTypes #-}
{-# LANGUAGE ScopedTypeVariables #-}

-- | One lazy, single-reader worker. Stop it before closing its transport.
module Xynolog.Worker
  ( Claims,
    newClaims,
    next,
    refused,
    stalled,
    vitals,
    stop,
    HeldJob,
    SomeHeldJob (..),
    WorkerError (..),
    module Xynolog.Internal.Generated.HeldJob,
    Description (..),
    description,
    attempt,
    annotationId,
    trace,
    cancelled,
    settled,
    start,
    progress,
    checkpoint,
    commit,
    complete,
    fail,
    cancel,
  )
where

import Control.Concurrent.Async (Async, async, waitCatch)
import Control.Concurrent.Async qualified as Async
import Control.Concurrent.MVar
import Control.Concurrent.STM
import Control.Exception
import Control.Monad (forM_, forever, unless, void, when)
import Control.Monad.IO.Class (liftIO)
import Data.Aeson (FromJSON, Result (..), Value (..), fromJSON)
import Data.Aeson.KeyMap qualified as KM
import Data.Maybe (fromMaybe, isJust)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Time (defaultTimeLocale, formatTime, getCurrentTime)
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (attachContext, detachContext)
import Streaming (Of, Stream)
import Streaming.Prelude qualified as Stream
import Xynolog.Channels hiding (JobCheckpoint, JobComplete)
import Xynolog.Channels qualified as Ch
import Xynolog.Claims (jobClaimChannels, willRetryAfter)
import Xynolog.ErrorCodes
import Xynolog.Errors (BusRequestError (..))
import Xynolog.Internal.Broadcast qualified as Broadcast
import Xynolog.Internal.Bus qualified as Bus
import Xynolog.Internal.Generated.FaultSaid (said)
import Xynolog.Internal.Generated.HeldJob
import Xynolog.Internal.Generated.JobParamsSchema (jobTypeParamsSchema)
import Xynolog.Internal.Required (faultOf, undecoded)
import Xynolog.Internal.Telemetry (freshTrace, inTrace, withinTrace)
import Xynolog.JobFilter (jobMatchesFilter)
import Xynolog.StateValue qualified as State
import Xynolog.Timing qualified as Timing
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types hiding (JobComplete, annotationId)
import Xynolog.Types qualified as Types
import Prelude hiding (fail)

data WorkerError = ClaimsAlreadyReading | JobAlreadySettled | StartAlreadySaid | InvalidClaimOptions deriving (Eq, Show)

instance Exception WorkerError

data Phase = Unread | Claiming | Stopped deriving (Eq)

data JobPhase = Claimed | Begun | Settled deriving (Eq)

data SomeHeldJob = HeldMark (HeldJob MarkJobResult) | HeldYield (HeldJob YieldJobResult)

-- | A held job's params as the worker read them, without what the dispatcher
-- adds: its verb's, as the result it completes with says (WORKER-CONTRACT R3).
data Description result where
  MarkDescription :: MarkJobParams -> Description MarkJobResult
  YieldDescription :: GenerationJobParams -> Description YieldJobResult

data HeldJob result = HeldJob
  { heldClaims :: Claims,
    heldRecord :: HeldJobRecord,
    heldBudget :: JobMetadata,
    heldDescription :: Description result,
    heldTrace :: TraceCarrier,
    heldState :: TVar JobPhase,
    heldCancelled :: TVar Bool,
    heldDurability :: TVar (Maybe DurabilityEvidence),
    heldGate :: MVar ()
  }

data ClaimsRuntime = ClaimsRuntime
  { phase :: Phase,
    held :: Maybe SomeHeldJob,
    heldAt :: Maybe (Integer, Text),
    lastActive :: Maybe (Integer, Text),
    lastQueued :: Maybe Text,
    lastClaim :: Maybe Text,
    lastFinished :: Maybe Text,
    completedCount :: Integer,
    stallReported :: Bool
  }

data Claims = Claims
  { accepts :: [JobFilter],
    clock :: Bus.BusOptions,
    claimWaitMs :: Integer,
    stallAfterMs :: Integer,
    stallCheckEveryMs :: Integer,
    commitWaitMs :: Integer,
    transport :: Transport.Transport,
    wire :: Bus.Bus,
    runtime :: TVar ClaimsRuntime,
    wake :: TMVar (),
    jobs :: TQueue SomeHeldJob,
    refusals :: Broadcast.Broadcast ClaimRefusal,
    stalls :: Broadcast.Broadcast HeldJobStall,
    workers :: MVar [Async ()],
    reading :: MVar (),
    stopping :: MVar (Maybe (Async ())),
    fatal :: TMVar SomeException
  }

-- | Claims on the transport, waiting by the bus clock, each wait the claim
-- options leave out the table's.
newClaims :: Transport.Transport -> Bus.BusOptions -> Settings.ClientTiming -> ClaimOptions -> IO Claims
newClaims carrier busClock timing (ClaimOptions {claimOptionsAccepts = filters, claimOptionsHeldJobStallCheckMs = stallCheckMs, claimOptionsHeldJobStallMs = stallMs, claimOptionsJobClaimTimeoutMs = claimTimeoutMs, claimOptionsMarkCommitTimeoutMs = commitTimeoutMs}) = do
  let claimWait = fromMaybe Timing.jobClaimTimeoutMs claimTimeoutMs
      stallAfter = fromMaybe Timing.heldJobStallMs stallMs
      stallCheck = fromMaybe Timing.heldJobStallCheckMs stallCheckMs
      commitWait = fromMaybe Timing.markCommitTimeoutMs commitTimeoutMs
  when
    (null filters || stallCheck <= 0 || any (< 0) [claimWait, stallAfter, commitWait])
    (throwIO InvalidClaimOptions)
  cell <- newTVarIO (ClaimsRuntime Unread Nothing Nothing Nothing Nothing Nothing Nothing 0 False)
  Claims filters busClock claimWait stallAfter stallCheck commitWait carrier (Bus.newBus busClock timing carrier) cell
    <$> newEmptyTMVarIO
    <*> newTQueueIO
    <*> atomically Broadcast.newKeptEvents
    <*> atomically Broadcast.newKeptEvents
    <*> newMVar []
    <*> newMVar ()
    <*> newMVar Nothing
    <*> newEmptyTMVarIO

instance HasHeldJobRecord (HeldJob result) where heldJobRecord = heldRecord

attempt :: HeldJob result -> Integer
attempt = attemptOf . heldBudget

-- | Which attempt a claimed job's is, 1-based.
attemptOf :: JobMetadata -> Integer
attemptOf = (+ 1) . jobMetadataRetryCount

-- | The job's params as the worker read them, its verb's: whoever holds the
-- job reads them here and never decodes its params again (WORKER-CONTRACT R3).
description :: HeldJob result -> Description result
description = heldDescription

-- | The annotation the job is anchored to, the one a yield job's context is
-- focused on. A yield job focused on a resource is anchored to none, and so is
-- a mark job.
annotationId :: HeldJob result -> Maybe AnnotationId
annotationId job = case heldDescription job of
  MarkDescription _ -> Nothing
  YieldDescription generation -> case gatheredContextFocus (generationJobParamsContext generation) of
    GatheredContextFocusAnnotation focus -> Just (Types.annotationId (gatheredContextFocusAnnotationAnnotation focus))
    GatheredContextFocusResource _ -> Nothing

-- | A claimed job's params read as its job type's schema, with what the
-- dispatcher adds left out (WORKER-CONTRACT R3), or what its job:fail says of
-- the first fault.
paramsOf :: (FromJSON params) => JobType -> JobParams -> Either Text params
paramsOf kind sent = case faultOf paramsSchema callers of
  Just fault -> Left (notIts fault)
  Nothing -> case fromJSON callers of Success value -> Right value; Error _ -> Left (notIts undecoded)
  where
    callers = Object (jobParamsAdditionalProperties sent)
    paramsSchema = jobTypeParamsSchema kind
    notIts fault = "the params of a `" <> jobTypeText kind <> "` job are not `" <> paramsSchema <> "`'s: " <> said fault

-- | The trace the job is in: the one its claim's reply carried, or, where it
-- carried none, one begun afresh as the reply was read (WORKER-CONTRACT T1).
trace :: HeldJob result -> TraceCarrier
trace = heldTrace

cancelled :: HeldJob result -> STM Bool
cancelled = readTVar . heldCancelled

settled :: HeldJob result -> STM Bool
settled job = (== Settled) <$> readTVar (heldState job)

withSome :: SomeHeldJob -> (forall result. HeldJob result -> value) -> value
withSome (HeldMark job) f = f job
withSome (HeldYield job) f = f job

stamp :: Claims -> IO (Integer, Text)
stamp claims = (,) <$> Bus.requestNow (clock claims) <*> wallTimestamp

-- | The wall time an ISO 8601 stamp says. Deadlines use the bus's monotonic clock.
wallTimestamp :: IO Text
wallTimestamp = T.pack . formatTime defaultTimeLocale "%Y-%m-%dT%H:%M:%S%QZ" <$> getCurrentTime

wakeIdle :: Claims -> STM ()
wakeIdle claims = do
  current <- readTVar (runtime claims)
  when (phase current == Claiming && maybe True (const False) (held current)) (void (tryPutTMVar (wake claims) ()))

observe :: Broadcast.Broadcast value -> (Stream (Of value) IO () -> IO result) -> IO result
observe broadcast consume = Broadcast.withSubscription broadcast $ \reader ->
  let loop = do
        value <- liftIO (atomically (Broadcast.next reader))
        case value of { Nothing -> pure (); Just item -> Stream.yield item >> loop }
   in consume loop

-- | Each claim that failed for any reason but no job pending, in the order
-- met. The first reader is given
-- first the latest 'Xynolog.Timing.errorsKeptForFirstReaderCount' said
-- before it came, in that order, the oldest beyond them dropped. The stream
-- ends when the claims stop, and what is still kept then is dropped: a
-- reader who comes after is given nothing.
refused :: Claims -> (Stream (Of ClaimRefusal) IO () -> IO result) -> IO result
refused = observe . refusals

-- | Each held job that went quiet too long, once per job, kept for a first
-- reader and dropped at the stop as 'refused' is.
stalled :: Claims -> (Stream (Of HeldJobStall) IO () -> IO result) -> IO result
stalled = observe . stalls

next :: Claims -> IO (Maybe SomeHeldJob)
next claims = mask $ \restore -> do
  acquired <- tryTakeMVar (reading claims)
  unless (acquired == Just ()) (throwIO ClaimsAlreadyReading)
  restore
    ( begin claims
        >> atomically
          ( (Just <$> readTQueue (jobs claims)) `orElse` (readTMVar (fatal claims) >>= throwSTM) `orElse` do
              current <- readTVar (runtime claims)
              check (phase current == Stopped)
              pure Nothing
          )
    )
    `onException` stop claims
    `finally` putMVar (reading claims) ()

begin :: Claims -> IO ()
begin claims = modifyMVar_ (workers claims) $ \existing -> mask $ \restore -> do
  fresh <- atomically $ do
    current <- readTVar (runtime claims)
    case phase current of
      Unread -> writeTVar (runtime claims) current {phase = Claiming} >> pure True
      Claiming -> pure False
      Stopped -> pure False
  if not fresh
    then pure existing
    else do
      forM_ jobClaimChannels $ \channel -> unless (Transport.isSubscribed (transport claims) channel) $ do
        atomically $ do
          modifyTVar' (runtime claims) (\s -> s {phase = Stopped})
          Broadcast.close (refusals claims)
          Broadcast.close (stalls claims)
        throwIO (Bus.unsubscribed channel)
      readyQueued <- newEmptyMVar
      readyCancel <- newEmptyMVar
      readyState <- newEmptyMVar
      readyStall <- newEmptyMVar
      let spawn action =
            async
              ( restore action `catch` \(problem :: SomeException) ->
                  case fromException problem :: Maybe SomeAsyncException of
                    Just _ -> throwIO problem
                    Nothing -> atomically (void (tryPutTMVar (fatal claims) problem))
              )
      queuedWorker <- spawn $ Transport.stream (transport claims) (channelName JobQueued) $ \events -> do
        putMVar readyQueued ()
        Stream.mapM_ (either (const (refusedAnnouncement claims)) (announced claims)) events
      cancelWorker <- spawn $ Transport.stream (transport claims) (channelName JobCancelRequested) $ \events -> do
        putMVar readyCancel ()
        Stream.mapM_ (either (const (pure ())) (cancellation claims)) events
      stateWorker <- spawn $ State.watch (Transport.state (transport claims)) $ \states -> do
        putMVar readyState ()
        let loop wasOpen source = do
              item <- Stream.next source
              case item of
                Left () -> pure ()
                Right (value, rest) -> do
                  let isOpen = value == Transport.ConnectionStateOpen
                  when (isOpen && not wasOpen) (atomically (wakeIdle claims))
                  loop isOpen rest
        loop False states
      stallWorker <- spawn (checkStalls claims (putMVar readyStall ()))
      let monitors = [queuedWorker, cancelWorker, stateWorker, stallWorker]
      restore
        ( void
            ( Async.race
                (mapM_ takeMVar [readyQueued, readyCancel, readyState, readyStall])
                (atomically (readTMVar (fatal claims)) >>= throwIO)
            )
        )
        `onException` mapM_ Async.cancel monitors
      actor <- spawn (claimLoop claims)
      pure (actor : monitors)

refusedAnnouncement :: Claims -> IO ()
refusedAnnouncement claims = do
  timestamp <- wallTimestamp
  atomically $ do
    modifyTVar' (runtime claims) (\current -> current {lastQueued = Just timestamp})
    wakeIdle claims

announced :: Claims -> KM.KeyMap Value -> IO ()
announced claims payload = do
  timestamp <- wallTimestamp
  atomically $ do
    modifyTVar' (runtime claims) (\current -> current {lastQueued = Just timestamp})
    case decodePayload JobQueued (Object payload) of
      Left _ -> wakeIdle claims
      Right _ -> when (any (\filterValue -> jobMatchesFilter filterValue (Object payload)) (accepts claims)) (wakeIdle claims)

cancellation :: Claims -> KM.KeyMap Value -> IO ()
cancellation claims payload = case fromJSON (Object payload) of
  Error _ -> pure ()
  Success named -> atomically $ do
    current <- readTVar (runtime claims)
    forM_ (held current) $ \job -> withSome job $ \value ->
      when (jobCancelRequestJobId named == jobId value) $ do
        over <- settled value
        unless over (writeTVar (heldCancelled value) True)

trySync :: IO value -> IO (Either SomeException value)
trySync action =
  try action >>= \result -> case result of
    Left problem | Just (_ :: SomeAsyncException) <- fromException problem -> throwIO problem
    _ -> pure result

claimLoop :: Claims -> IO ()
claimLoop claims = forever $ mask $ \restore -> do
  atomically $ do
    current <- readTVar (runtime claims)
    check (phase current == Claiming && maybe True (const False) (held current))
    connection <- State.current (Transport.state (transport claims))
    check (connection == Transport.ConnectionStateOpen)
    takeTMVar (wake claims)
  let command = JobClaimCommand {jobClaimCommandRoles = Nothing, jobClaimCommandUserId = Nothing, jobClaimCommandAccepts = (accepts claims)}
      rooted action = bracket (attachContext Context.empty) detachContext (const action)
  outcome <-
    restore
      $ rooted
      $ trySync
      $ Bus.requestDelivered
        (wire claims)
        JobClaimOperation
        command
        (Just (claimWaitMs claims))
  case outcome of
    Left problem -> case fromException problem of
      Just refusal | busRequestErrorCode refusal == BusRequestNonePending -> pure ()
      maybeRefusal -> atomically $ do
        current <- readTVar (runtime claims)
        when (phase current == Claiming) $
          Broadcast.publish
            (refusals claims)
            (ClaimRefusal (busRequestErrorCode <$> maybeRefusal) (maybe (T.pack (displayException problem)) busRequestErrorMessage maybeRefusal))
    Right delivered -> do
      let running = jobClaimedResultResponse (Bus.deliveredPayload delivered)
          metadata = jobRunningMetadata running
      carrier <- maybe (restore freshTrace) pure (Bus.deliveredTrace delivered)
      -- Params that are not the job type's are wrong at every attempt: the job
      -- is failed at once, in its trace, never handed out, and the worker
      -- claims again (R3).
      let kind = jobMetadataType metadata
          sent = jobRunningParams running
          failed message = do
            let failure = Just FailureClassDeterministic
            void
              $ restore
              $ inTrace (Just carrier)
              $ trySync
              $ Bus.emit
                (wire claims)
                JobFail
                (JobFailCommand {jobFailCommandUserId = Nothing, jobFailCommandInstrument = Nothing, jobFailCommandAnnotationId = Nothing, jobFailCommandAttempt = Just (attemptOf metadata), jobFailCommandCompletedUnits = Nothing, jobFailCommandDurability = Nothing, jobFailCommandError = message, jobFailCommandFailureClass = failure, jobFailCommandJobId = jobMetadataId metadata, jobFailCommandJobType = kind, jobFailCommandResourceId = jobParamsResourceId sent, jobFailCommandUnitCursors = Nothing, jobFailCommandWillRetry = Just (willRetryAfter metadata failure)})
                NoScope
                Nothing
            atomically (wakeIdle claims)
      case kind of
        JobTypeMark -> either failed (hold claims restore carrier running HeldMark . MarkDescription) (paramsOf kind sent)
        JobTypeYield -> either failed (hold claims restore carrier running HeldYield . YieldDescription) (paramsOf kind sent)

-- | Hold the job a claim was answered with, as its job type's, described by
-- the params read as its verb's, in its trace.
hold :: Claims -> (forall a. IO a -> IO a) -> TraceCarrier -> JobRunning -> (HeldJob result -> SomeHeldJob) -> Description result -> IO ()
hold claims restore carrier running some described = do
  let metadata = jobRunningMetadata running
      record =
        HeldJobRecord
          { heldJobRecordJobId = jobMetadataId metadata,
            heldJobRecordJobType = jobMetadataType metadata,
            heldJobRecordResourceId = jobParamsResourceId (jobRunningParams running),
            heldJobRecordParams = jobRunningParams running,
            heldJobRecordCompletedUnits = fromMaybe [] (jobMetadataCompletedUnits metadata),
            heldJobRecordUnitCursors = fromMaybe KM.empty (jobMetadataUnitCursors metadata),
            heldJobRecordRetryCount = jobMetadataRetryCount metadata,
            heldJobRecordMaxRetries = jobMetadataMaxRetries metadata
          }
  state <- newTVarIO Claimed
  cancellationCell <- newTVarIO False
  durability <- newTVarIO Nothing
  gate <- newMVar ()
  let job = some (HeldJob claims record metadata described carrier state cancellationCell durability gate)
  now <- restore (stamp claims)
  kept <- atomically $ do
    current <- readTVar (runtime claims)
    if phase current /= Claiming
      then pure False
      else do
        _ <- tryTakeTMVar (wake claims)
        writeTVar (runtime claims) current {held = Just job, heldAt = Just now, lastActive = Just now, lastClaim = Just (snd now), stallReported = False}
        writeTQueue (jobs claims) job
        pure True
  unless kept (void (restore (trySync (withSome job (\value -> fail value stoppedMessage Nothing Nothing)))))

checkStalls :: Claims -> IO () -> IO ()
checkStalls claims ready = do
  now <- Bus.requestNow busClock
  ready
  loop now
  where
    busClock = clock claims
    loop before = do
      Bus.requestWaitUntil busClock (before + stallCheckEveryMs claims * 1000000)
      currentTime <- Bus.requestNow busClock
      atomically $ do
        current <- readTVar (runtime claims)
        case (held current, heldAt current, lastActive current) of
          (Just job, Just (_, since), Just (active, activeStamp))
            | not (stallReported current) && currentTime - active > stallAfterMs claims * 1000000 -> do
                Broadcast.publish
                  (stalls claims)
                  ( withSome job $ \value ->
                      HeldJobStall
                        (jobId value)
                        (jobType value)
                        since
                        activeStamp
                        ((currentTime - active) `div` 1000000)
                        (stallAfterMs claims)
                  )
                writeTVar (runtime claims) current {stallReported = True}
          _ -> pure ()
      loop currentTime

vitals :: Claims -> IO WorkerVitals
vitals claims = atomically $ do
  current <- readTVar (runtime claims)
  let active = case (held current, heldAt current) of
        (Just job, Just (_, since)) -> Just (withSome job $ \value -> WorkerActiveJob (jobId value) (jobType value) since)
        _ -> Nothing
  pure (WorkerVitals (lastQueued current) (lastClaim current) (lastFinished current) (snd <$> lastActive current) active (fromInteger (completedCount current)))

stoppedMessage :: Text
stoppedMessage = "The worker stopped while it held the job"

stop :: Claims -> IO ()
stop claims = mask $ \restore -> do
  closer <- modifyMVar (stopping claims) $ \previous -> case previous of
    Just child -> pure (previous, child)
    Nothing -> do
      child <- async (stopNow claims)
      pure (Just child, child)
  restore (Async.wait closer)

stopNow :: Claims -> IO ()
stopNow claims = mask $ \restore -> do
  previous <- atomically $ do
    current <- readTVar (runtime claims)
    writeTVar (runtime claims) current {phase = Stopped}
    _ <- flushTQueue (jobs claims)
    pure (held current)
  active <- modifyMVar (workers claims) (\running -> pure ([], running))
  let finish = atomically (Broadcast.close (refusals claims) >> Broadcast.close (stalls claims))
  ( do
      mapM_ Async.cancel active
      mapM_ waitCatch active
      forM_ previous $ \job -> withSome job $ \value -> do
        over <- atomically (settled value)
        unless over (void (restore (trySync (fail value stoppedMessage Nothing Nothing))))
    )
    `finally` finish

unsettled :: HeldJob result -> STM ()
unsettled job = settled job >>= \over -> when over (throwSTM JobAlreadySettled)

-- | Every message of a held job is sent in the job's trace, whatever trace
-- the code sending it runs in (WORKER-CONTRACT T1): in the active span when
-- it is one of the job's trace, else in the job's.
emit :: HeldJob result -> Channel 'Global payload -> payload -> IO ()
emit job channel payload = withinTrace (trace job) (void (Bus.emit (wire (heldClaims job)) channel payload NoScope Nothing))

markActivity :: HeldJob result -> IO ()
markActivity job = do
  now <- stamp (heldClaims job)
  atomically (modifyTVar' (runtime (heldClaims job)) (\current -> current {lastActive = Just now}))

-- | 'start', 'commit', 'complete' and 'fail' each take last what that act was
-- done with. Its message states that and nothing an earlier call was given
-- (WORKER-CONTRACT L9).
start :: HeldJob result -> Maybe [Instrument] -> IO ()
start job instrument = withMVar (heldGate job) $ \() -> do
  atomically $ do
    unsettled job
    before <- readTVar (heldState job)
    unless (before == Claimed) (throwSTM StartAlreadySaid)
    writeTVar (heldState job) Begun
  emit job JobStart (JobStartCommand {jobStartCommandUserId = Nothing, jobStartCommandInstrument = instrument, jobStartCommandAnnotationId = (annotationId job), jobStartCommandAttempt = (Just (attempt job)), jobStartCommandJobId = (jobId job), jobStartCommandJobType = (jobType job), jobStartCommandResourceId = (resourceId job)})

progress :: HeldJob result -> JobProgress -> IO ()
progress job value = withMVar (heldGate job) $ \() -> do
  atomically (unsettled job >> writeTVar (heldState job) Begun)
  markActivity job
  let report = case annotationId job of Nothing -> value; Just identity -> value {jobProgressAnnotationId = Just identity}
  emit
    job
    JobReportProgress
    (JobReportProgressCommand {jobReportProgressCommandUserId = Nothing, jobReportProgressCommandAnnotationId = (annotationId job), jobReportProgressCommandAttempt = (Just (attempt job)), jobReportProgressCommandJobId = (jobId job), jobReportProgressCommandJobType = (jobType job), jobReportProgressCommandPercentage = (jobProgressPercentage value), jobReportProgressCommandProgress = (Just report), jobReportProgressCommandResourceId = (resourceId job)})

checkpoint :: HeldJob result -> JobCheckpoint -> IO ()
checkpoint job value = withMVar (heldGate job) $ \() -> do
  atomically (unsettled job >> writeTVar (heldState job) Begun)
  markActivity job
  emit
    job
    Ch.JobCheckpoint
    (JobCheckpointCommand {jobCheckpointCommandUserId = Nothing, jobCheckpointCommandCompletedUnits = (jobCheckpointCompletedUnits value), jobCheckpointCommandJobId = (jobId job), jobCheckpointCommandUnitCursors = jobCheckpointUnitCursors value})

weakness :: DurabilityEvidence -> Int
weakness DurabilityEvidenceAcknowledged = 0
weakness DurabilityEvidenceProbeConfirmed = 1
weakness DurabilityEvidenceProbeRefused = 2
weakness DurabilityEvidenceProbeUnreachable = 2

observeDurability :: HeldJob result -> DurabilityEvidence -> IO ()
observeDurability job observed = atomically $ modifyTVar' (heldDurability job) $ \prior ->
  case prior of Just value | weakness value >= weakness observed -> prior; _ -> Just observed

commit :: HeldJob result -> ResourceId -> [Annotation] -> Maybe [Instrument] -> IO ()
commit job resource annotations instrument = withMVar (heldGate job) $ \() -> do
  atomically (unsettled job)
  case reverse annotations of
    [] -> pure ()
    lastAnnotation : _ -> do
      let claims = heldClaims job
          timeoutMs = commitWaitMs claims
          send = withinTrace (trace job) $ Bus.request (wire claims) MarkCommitOperation (MarkCommitCommand {markCommitCommandRoles = Nothing, markCommitCommandUserId = Nothing, markCommitCommandInstrument = instrument, markCommitCommandAnnotations = annotations, markCommitCommandJobId = (Just (jobId job)), markCommitCommandResourceId = resource}) (Just timeoutMs)
      result <- try send
      case result of
        Right _ -> observeDurability job DurabilityEvidenceAcknowledged
        Left (problem :: BusRequestError) | busRequestErrorCode problem == BusRequestTimeout -> do
          probe <-
            trySync
              ( withinTrace (trace job) $
                  Bus.request
                    (wire claims)
                    BrowseAnnotationRequestedOperation
                    (BrowseAnnotationRequest {browseAnnotationRequestAnnotationId = (Types.annotationId lastAnnotation), browseAnnotationRequestResourceId = resource})
                    (Just timeoutMs)
              )
          let evidence = case probe of
                Right _ -> DurabilityEvidenceProbeConfirmed
                -- A failure reply is an answer, and not the annotation. Only peer-unavailable is no answer: it is the
                -- gateway's word that no service is connected to give one.
                Left failure | Just refusedProbe <- fromException failure, isJust (busRequestFailure refusedProbe), busRequestErrorCode refusedProbe /= BusRequestPeerUnavailable -> DurabilityEvidenceProbeRefused
                Left _ -> DurabilityEvidenceProbeUnreachable
          observeDurability job evidence
          unless (evidence == DurabilityEvidenceProbeConfirmed) (throwIO problem)
        Left problem -> throwIO problem

release :: HeldJob result -> Bool -> IO ()
release job completed = do
  now <- stamp (heldClaims job)
  let claims = heldClaims job
  atomically $ do
    current <- readTVar (runtime claims)
    when (maybe False (\value -> withSome value (\other -> jobId other == jobId job)) (held current)) $ do
      writeTVar
        (runtime claims)
        current
          { held = Nothing,
            heldAt = Nothing,
            lastFinished = Just (snd now),
            lastActive = Just now,
            completedCount = completedCount current + if completed then 1 else 0
          }
      wakeIdle claims

settle :: HeldJob result -> Bool -> IO () -> IO ()
settle job completed action = withMVar (heldGate job) $ \() -> mask $ \restore -> do
  atomically (unsettled job >> writeTVar (heldState job) Settled)
  restore action `finally` release job completed

complete :: HeldJob result -> result -> Maybe [Instrument] -> IO ()
complete job result instrument = settle job True $ do
  durability <- readTVarIO (heldDurability job)
  let payload = case heldDescription job of
        MarkDescription _ ->
          JobCompleteCommandMarkJobCompleteCommand
            (MarkJobCompleteCommand {markJobCompleteCommandUserId = Nothing, markJobCompleteCommandInstrument = instrument, markJobCompleteCommandAttempt = (Just (attempt job)), markJobCompleteCommandDurability = durability, markJobCompleteCommandJobId = (jobId job), markJobCompleteCommandJobType = MarkJobCompleteCommandJobTypeMark, markJobCompleteCommandResourceId = (resourceId job), markJobCompleteCommandResult = (Just result)})
        YieldDescription _ ->
          JobCompleteCommandYieldJobCompleteCommand
            (YieldJobCompleteCommand {yieldJobCompleteCommandUserId = Nothing, yieldJobCompleteCommandInstrument = instrument, yieldJobCompleteCommandAnnotationId = (annotationId job), yieldJobCompleteCommandAttempt = (Just (attempt job)), yieldJobCompleteCommandDurability = durability, yieldJobCompleteCommandJobId = (jobId job), yieldJobCompleteCommandJobType = YieldJobCompleteCommandJobTypeYield, yieldJobCompleteCommandResourceId = (resourceId job), yieldJobCompleteCommandResult = (Just result)})
  emit job Ch.JobComplete payload

fail :: HeldJob result -> Text -> Maybe JobFailure -> Maybe [Instrument] -> IO ()
fail job message failure instrument = settle job False $ do
  observed <- readTVarIO (heldDurability job)
  let durability = observed >>= \value -> if weakness value > weakness DurabilityEvidenceProbeConfirmed then Just value else Nothing
      classification = failure >>= jobFailureFailureClass
      units = failure >>= jobFailureCompletedUnits
      cursors = failure >>= jobFailureUnitCursors
  emit
    job
    JobFail
    (JobFailCommand {jobFailCommandUserId = Nothing, jobFailCommandInstrument = instrument, jobFailCommandAnnotationId = (annotationId job), jobFailCommandAttempt = (Just (attempt job)), jobFailCommandCompletedUnits = units, jobFailCommandDurability = durability, jobFailCommandError = message, jobFailCommandFailureClass = classification, jobFailCommandJobId = (jobId job), jobFailCommandJobType = (jobType job), jobFailCommandResourceId = (resourceId job), jobFailCommandUnitCursors = cursors, jobFailCommandWillRetry = (Just (willRetryAfter (heldBudget job) classification))})

cancel :: HeldJob result -> Maybe JobReached -> IO ()
cancel job reached =
  settle job False $
    emit
      job
      JobCancel
      (JobCancelCommand {jobCancelCommandUserId = Nothing, jobCancelCommandAnnotationId = (annotationId job), jobCancelCommandCompletedUnits = (reached >>= jobReachedCompletedUnits), jobCancelCommandJobId = (jobId job), jobCancelCommandJobType = (jobType job), jobCancelCommandResourceId = (resourceId job), jobCancelCommandUnitCursors = reached >>= jobReachedUnitCursors})
