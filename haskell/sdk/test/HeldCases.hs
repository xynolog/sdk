{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module HeldCases (heldCases, heldClockCases) where

import ClockCases (Scenario (..), clockCasesFor)
import Control.Concurrent (ThreadId, myThreadId, yield)
import Control.Concurrent.Async (Async, AsyncCancelled (..), async, cancel, concurrently, poll, wait, waitCatch, withAsync)
import Control.Concurrent.MVar
import Control.Concurrent.STM
import Control.Exception (IOException, bracket, finally, fromException, try)
import Control.Monad (foldM, forM, forM_, unless, void, when)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Result (..), Value (..), fromJSON, toJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Char (isHexDigit)
import Data.Foldable (toList)
import Data.IORef (readIORef)
import Data.List (find)
import Data.Map.Strict qualified as Map
import Data.Maybe (isJust, isNothing)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding (encodeUtf8)
import GHC.Conc.Sync (ThreadStatus (..), listThreads, threadStatus)
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (getContext)
import OpenTelemetry.Processor.Span (FlushResult (..), ShutdownResult (..), SpanProcessor (..))
import OpenTelemetry.Propagator qualified as Propagator
import OpenTelemetry.Trace.Core (ImmutableSpan (..), SpanHot (..))
import OpenTelemetry.Trace.Core qualified as Trace
import OpenTelemetry.Trace.Id qualified as Id
import OpenTelemetry.Trace.Sampler (alwaysOff)
import Streaming.Prelude qualified as Stream
import System.Timeout (timeout)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels hiding (JobCheckpoint, JobComplete)
import Xynolog.Channels qualified as Ch
import Xynolog.Claims (jobCommitChannels)
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (BusRequestError (..), TransportError (..), requestFailureOf)
import Xynolog.Internal.Transport qualified as Internal
import Xynolog.ProtocolData (ClientClockCasesSubject (..))
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Retry (RetryOptions (..))
import Xynolog.Retry qualified as Retry
import Xynolog.Telemetry qualified as Telemetry
import Xynolog.Testing.Transport qualified as Faulty
import Xynolog.Timing (errorsKeptForFirstReaderCount)
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Transport.Facts (traceField)
import Xynolog.Types
import Xynolog.Worker qualified as Worker

require :: String -> Bool -> IO ()
require label value = unless value (ioError (userError label))

decode :: (FromJSON value) => Value -> IO value
decode value = case fromJSON value of Error message -> ioError (userError message); Success parsed -> pure parsed

fixture :: (FromJSON value) => Map.Map Text Value -> Text -> IO value
fixture values name = maybe (ioError (userError ("missing schema fixture " ++ T.unpack name))) decode (Map.lookup name values)

-- | The worker, its transport's input, each frame it sent with the context it sent it in, the bus clock, and whether
-- sending fails. Its commits have 20 ms: a sending waits 10, and is made again 4 after one that failed otherwise.
data Rig = Rig Worker.Claims Transport.TransportInput (TQueue (BusFrame, Context.Context)) (TVar Integer) (TVar Bool)

rig :: Map.Map Text Value -> (Rig -> IO result) -> IO result
rig fixtures action = do
  sent <- newTQueueIO
  clock <- newTVarIO 0
  ids <- newTVarIO (0 :: Integer)
  failEmission <- newTVarIO False
  filterValue <- fixture fixtures "JobFilter"
  let send frame = do
        broken <- readTVarIO failEmission
        when (broken && busFrameChannel frame /= channelName JobClaim) (ioError (userError "send refused"))
        context <- getContext
        atomically (writeTQueue sent (frame, context))
        pure Nothing
      clockOptions =
        Bus.BusOptions
          (readTVarIO clock)
          (\due -> atomically (readTVar clock >>= check . (>= due)))
          (atomically $ do modifyTVar' ids (+ 1); number <- readTVar ids; pure (T.pack (show number)))
  bracket
    (Transport.newTransport (Transport.TransportOptions "local://worker" (Set.fromList channelNames) send (pure ())))
    (Transport.dispose . fst)
    $ \(carrier, input) -> do
      Transport.setState input Transport.ConnectionStateConnecting
      Transport.setState input Transport.ConnectionStateOpen
      bracket (Worker.newClaims carrier clockOptions Settings.protocolClientTiming (ClaimOptions {claimOptionsAccepts = [filterValue], claimOptionsHeldJobStallCheckMs = Just 100, claimOptionsHeldJobStallMs = Just 1000, claimOptionsJobClaimTimeoutMs = Just 100, claimOptionsMarkCommitTimeoutMs = Just 10, claimOptionsMarkCommitAgainMs = Just 4})) Worker.stop $ \worker -> action (Rig worker input sent clock failEmission)

outgoing :: Rig -> Text -> IO BusFrame
outgoing rigValue expected = fst <$> outgoingIn rigValue expected

-- | The next frame the worker sent, which is on the channel expected, and the context it was sent in.
outgoingIn :: Rig -> Text -> IO (BusFrame, Context.Context)
outgoingIn (Rig _ _ sent _ _) expected = do
  (frame, context) <- atomically (readTQueue sent)
  require ("unexpected worker channel: " ++ T.unpack (busFrameChannel frame)) (busFrameChannel frame == expected)
  pure (frame, context)

reply :: Rig -> BusFrame -> Channel 'Global payload -> payload -> IO ()
reply rigValue = replyIn rigValue Nothing

-- | A reply carried in the trace given.
replyIn :: Rig -> Maybe TraceCarrier -> BusFrame -> Channel 'Global payload -> payload -> IO ()
replyIn (Rig _ input _ _ _) carrier request channel payload = case encodePayload channel payload of
  Object fields -> Transport.receive input (BusFrame (channelName channel) (busFrameCorrelationId request) (BusFramePayload (maybe fields (\value -> KM.insert (Key.fromText traceField) (toJSON value) fields) carrier)) Nothing)
  _ -> ioError (userError "reply fixture is no object")

record :: Map.Map Text Value -> IO JobRunning
record fixtures = do
  value <- fixture fixtures "JobRunning"
  pure
    value
      { jobRunningMetadata = (jobRunningMetadata value) {jobMetadataType = JobTypeMark, jobMetadataRetryCount = 1, jobMetadataMaxRetries = 3},
        jobRunningParams = (jobRunningParams value) {jobParamsAdditionalProperties = highlighting}
      }

-- | A highlighting job's params, as the caller sent them.
highlighting :: KM.KeyMap Value
highlighting = KM.singleton "motivation" (String "highlighting")

-- | A yield job's params: what it makes, from a context gathered for focus.
generation :: Map.Map Text Value -> Value -> IO (KM.KeyMap Value)
generation fixtures focus = do
  context <- fixture fixtures "GatheredContext"
  case context of
    Object fields -> pure (KM.fromList [("yields", String "resource"), ("title", String "A summary"), ("storageUri", String "file://summary.md"), ("context", Object (KM.insert "focus" focus fields))])
    _ -> ioError (userError "gathered context fixture is no object")

-- | A gathered context's focus on the fixture resource.
onResource :: Map.Map Text Value -> IO Value
onResource fixtures = do
  resource <- fixture fixtures "ResourceDescriptor" :: IO Value
  pure (Object (KM.fromList [("kind", String "resource"), ("resource", resource)]))

-- | A gathered context's focus on the fixture annotation, and that annotation's id.
onAnnotation :: Map.Map Text Value -> IO (Value, AnnotationId)
onAnnotation fixtures = do
  annotation <- fixture fixtures "Annotation"
  resource <- fixture fixtures "ResourceDescriptor" :: IO Value
  pure (Object (KM.fromList [("kind", String "annotation"), ("annotation", toJSON (annotation :: Annotation)), ("sourceResource", resource)]), annotationId annotation)

-- | The claim the worker asks answered, in the trace given, with job, of type kind and budget retryCount of
-- maxRetries, and params.
answerClaim :: Rig -> Maybe TraceCarrier -> JobRunning -> Text -> JobType -> Integer -> Integer -> KM.KeyMap Value -> IO ()
answerClaim rigValue carrier running identity kind retries budget sent = do
  asked <- outgoing rigValue (channelName JobClaim)
  named <- decode (String identity)
  replyIn
    rigValue
    carrier
    asked
    JobClaimed
    ( JobClaimedResult
        running
          { jobRunningMetadata = (jobRunningMetadata running) {jobMetadataId = named, jobMetadataType = kind, jobMetadataRetryCount = retries, jobMetadataMaxRetries = budget},
            jobRunningParams = (jobRunningParams running) {jobParamsAdditionalProperties = sent}
          }
    )

acquire :: Map.Map Text Value -> Rig -> IO (Worker.HeldJob MarkJobResult)
acquire fixtures rigValue = acquireIn fixtures rigValue Nothing

-- | A mark job the worker holds, its claim's reply carried in the trace given.
acquireIn :: Map.Map Text Value -> Rig -> Maybe TraceCarrier -> IO (Worker.HeldJob MarkJobResult)
acquireIn fixtures rigValue@(Rig worker _ _ _ _) carrier = do
  reader <- async (Worker.next worker)
  asked <- outgoing rigValue (channelName JobClaim)
  running <- record fixtures
  replyIn rigValue carrier asked JobClaimed (JobClaimedResult running)
  answer <- wait reader
  case answer of { Just (Worker.HeldMark job) -> pure job; _ -> ioError (userError "claim did not hand over a typed mark job") }

-- | A job the worker accepts is announced as queued.
announceJob :: Map.Map Text Value -> Rig -> IO ()
announceJob fixtures (Rig _ input _ _ _) = do
  filterValue <- fixture fixtures "JobFilter"
  case toJSON (filterValue :: JobFilter) of
    Object fields -> Transport.receive input (BusFrame (channelName JobQueued) Nothing (BusFramePayload fields) Nothing)
    _ -> ioError (userError "filter was not an object")

-- | The held-job cases, a case file's names bound to what bound gives them. Each of failures is a code a failure reply
-- states and the one its request fails as.
heldCases :: FilePath -> KM.KeyMap Value -> [(Text, Code.BusRequestCode)] -> Map.Map Text Value -> IO ()
heldCases protocol bound failures fixtures = do
  result <-
    timeout
      15000000
      ( lifecycle fixtures
          >> commits failures fixtures
          >> failedSettle fixtures
          >> stopping fixtures
          >> instruments fixtures
          >> stoppingInTrace fixtures
          >> heldJobTraces fixtures
          >> idleAndStalled fixtures
          >> yieldJob fixtures
          >> textJob fixtures
          >> malformedParams fixtures
          >> freshTraces fixtures
          >> heldOverTheDouble fixtures
          >> describedJobs protocol bound fixtures
          >> refusalsKept fixtures
          >> stallsKept fixtures
      )
  require "held-job liveness deadline expired" (result == Just ())
  putStrLn "PASS worker lifecycle, cancellation, commits sent again, ended and abandoned, atomic settlement, scoped shutdown, what each act was done with, and what refusals and stalls keep for a first reader"

lifecycle :: Map.Map Text Value -> IO ()
lifecycle fixtures = rig fixtures $ \rigValue@(Rig worker input sent _ _) -> do
  job <- acquire fixtures rigValue
  require "attempt was not read from the claimed record" (Worker.retryCount job == 1 && Worker.maxRetries job == 3 && Worker.attempt job == 2)
  require "first attempt checkpoint was manufactured" (null (Worker.completedUnits job) && KM.null (Worker.unitCursors job))
  require "claim identity changed" (Worker.resourceId job == jobParamsResourceId (Worker.params job) && Worker.jobType job == JobTypeMark)
  require "mark job was anchored to an annotation" (Worker.annotationId job == Nothing)
  Worker.start job Nothing
  _ <- outgoing rigValue (channelName JobStart)
  repeated <- try (Worker.start job Nothing)
  require "start was emitted twice" (repeated == Left Worker.StartAlreadySaid)
  value <- fixture fixtures "JobProgress"
  Worker.progress job value
  _ <- outgoing rigValue (channelName JobReportProgress)
  Worker.checkpoint job (JobCheckpoint ["done"] Nothing)
  _ <- outgoing rigValue (channelName Ch.JobCheckpoint)
  let cancelPayload identity = Object (KM.singleton "jobId" (toJSON identity))
  other <- (decode (String "another-job") :: IO JobId)
  let sendCancel identity = case cancelPayload identity of
        Object fields -> Transport.receive input (BusFrame (channelName JobCancelRequested) Nothing (BusFramePayload fields) Nothing)
        _ -> ioError (userError "cancel is not an object")
  sendCancel other
  atomically (Worker.cancelled job) >>= require "another job's cancellation was signalled" . not
  sendCancel (Worker.jobId job)
  atomically (Worker.cancelled job >>= check)
  Worker.commit job (Worker.resourceId job) [] Nothing
  empty <- atomically (isEmptyTQueue sent)
  require "empty commit sent a request" empty
  result <- fixture fixtures "MarkJobResult"
  (first, second) <- concurrently (try (Worker.complete job result Nothing)) (try (Worker.complete job result Nothing))
  require "two settlements both took effect" ((first == Right () && second == Left Worker.JobAlreadySettled) || (second == Right () && first == Left Worker.JobAlreadySettled))
  _ <- outgoing rigValue (channelName Ch.JobComplete)
  _ <- outgoing rigValue (channelName JobClaim)
  stats <- Worker.vitals worker
  require "completed job remained held or uncounted" (workerVitalsJobsCompleted stats == 1 && workerVitalsActiveJob stats == Nothing && workerVitalsLastFinishedAt stats /= Nothing)
  after <- try (Worker.progress job value)
  require "settled job still reported progress" (after == Left Worker.JobAlreadySettled)

-- | The rig's clock moved to a time, in ms, once every thread has met what came before, and each it wakes let come to
-- its next wait.
clockTo :: Rig -> Integer -> IO ()
clockTo (Rig _ _ _ clock _) time = Time.settle >> atomically (writeTVar clock (time * 1000000)) >> Time.settle

-- | The job's commit of one annotation on its own resource, under way while body runs.
underCommit :: Map.Map Text Value -> Worker.HeldJob MarkJobResult -> (Async () -> IO ()) -> IO ()
underCommit fixtures job body = do
  annotation <- fixture fixtures "Annotation"
  withAsync (Worker.commit job (Worker.resourceId job) [annotation] Nothing) body

acknowledge :: Map.Map Text Value -> Rig -> BusFrame -> IO ()
acknowledge fixtures rigValue asked = fixture fixtures "MarkCommitOk" >>= reply rigValue asked Ch.MarkCommitOk

-- | The gateway's word that nobody who records annotations is connected.
nobodyConnected :: CommandError
nobodyConnected = CommandError {commandErrorCode = Just CommandErrorCodePeerUnavailable, commandErrorDetails = Nothing, commandErrorMessage = "nobody answers mark:commit"}

nothingSent :: String -> Rig -> IO ()
nothingSent label (Rig _ _ sent _ _) = atomically (isEmptyTQueue sent) >>= require (label ++ ": more was sent")

-- | Nothing is sent, though the clock moves past every wait a commit has. It moves a ms at a time: a commit that woke
-- to find its time spent would send nothing.
nothingMore :: String -> Rig -> IO ()
nothingMore label rigValue@(Rig _ _ _ clock _) = do
  passed <- (`div` 1000000) <$> readTVarIO clock
  forM_ [passed + 1 .. 60] (clockTo rigValue)
  nothingSent label rigValue

-- | The commit has neither ended nor sent more.
waitsOn :: String -> Rig -> Async () -> IO ()
waitsOn label rigValue running = do
  nothingSent label rigValue
  poll running >>= require (label ++ ": the commit ended") . isNothing

-- | The commit ends as expected: established, or failed with a request's code.
endsAs :: String -> Async () -> Either (Maybe RequestFailureCode) () -> IO ()
endsAs label running expected = do
  outcome <- either (Left . requestFailureOf) Right <$> waitCatch running
  require (label ++ ": the commit ended as " ++ show outcome) (outcome == expected)

busFailure :: Code.BusRequestCode -> Either (Maybe RequestFailureCode) ()
busFailure = Left . Just . RequestFailureCodeBusRequest

-- | A held job commits for itself (WORKER-CONTRACT A1, A4, A5 and L10).
commits :: [(Text, Code.BusRequestCode)] -> Map.Map Text Value -> IO ()
commits failures fixtures = do
  require
    ("a worker that commits reads " ++ show jobCommitChannels)
    (jobCommitChannels == ["mark:commit-ok", "mark:commit-failed"] && jobCommitChannels == Bus.replyChannelsFor [SomeOperation MarkCommitOperation])
  acknowledgedCommit fixtures
  refusedCommit fixtures
  unansweredCommit fixtures
  unreadableCommit fixtures
  followedCommit failures fixtures
  spentCommit fixtures
  endedCommit fixtures
  abandonedCommit fixtures

-- | A commit cites its job, and is established when the record acknowledges it, and not before.
acknowledgedCommit :: Map.Map Text Value -> IO ()
acknowledgedCommit fixtures = rig fixtures $ \rigValue -> do
  job <- acquire fixtures rigValue
  annotation <- fixture fixtures "Annotation"
  underCommit fixtures job $ \running -> do
    asked <- outgoing rigValue (channelName MarkCommit)
    stated <- decode (Object (busFramePayloadAdditionalProperties (busFramePayload asked)))
    require
      ("a commit does not state its job and its batch: " ++ show stated)
      (stated == MarkCommitCommand {markCommitCommandUserId = Nothing, markCommitCommandRoles = Nothing, markCommitCommandInstrument = Nothing, markCommitCommandJobId = Just (Worker.jobId job), markCommitCommandResourceId = Worker.resourceId job, markCommitCommandAnnotations = [annotation]})
    clockTo rigValue 9
    waitsOn "not acknowledged yet" rigValue running
    acknowledge fixtures rigValue asked
    endsAs "acknowledged" running (Right ())
  nothingMore "acknowledged" rigValue

-- | The record's refusal fails a commit at once, with its reason, and the batch is not sent again. So does one whose
-- code this SDK does not list, which it is given as a refusal without one.
refusedCommit :: Map.Map Text Value -> IO ()
refusedCommit fixtures = forM_ [[], [("code", String "not-a-code-yet")]] $ \unlisted -> rig fixtures $ \rigValue@(Rig _ input _ _ _) -> do
  job <- acquire fixtures rigValue
  underCommit fixtures job $ \running -> do
    asked <- outgoing rigValue (channelName MarkCommit)
    Transport.receive input (BusFrame (channelName MarkCommitFailed) (busFrameCorrelationId asked) (BusFramePayload (KM.fromList (("message", String "the record could not append") : unlisted))) Nothing)
    outcome <- try (wait running)
    require
      ("a refused commit ended as " ++ show outcome)
      (outcome == Left (BusRequestError Code.BusRequestRejected "the record could not append" (Just (KM.singleton "message" (String "the record could not append")))))
  nothingMore "refused" rigValue

-- | A commit nobody answers is sent again at once, the same batch as a request of its own, and no third time. An answer
-- to its first sending is none to its second. The job of one that failed is still held, and fails as any other.
unansweredCommit :: Map.Map Text Value -> IO ()
unansweredCommit fixtures = forM_ [True, False] $ \answered -> rig fixtures $ \rigValue -> do
  job <- acquire fixtures rigValue
  underCommit fixtures job $ \running -> do
    first <- outgoing rigValue (channelName MarkCommit)
    clockTo rigValue 10
    second <- outgoing rigValue (channelName MarkCommit)
    require "a batch sent again is another batch" (busFramePayload second == busFramePayload first)
    require
      "a batch sent again is no request of its own"
      (isJust (busFrameCorrelationId first) && isJust (busFrameCorrelationId second) && busFrameCorrelationId second /= busFrameCorrelationId first)
    if answered
      then acknowledge fixtures rigValue second >> endsAs "answered at last" running (Right ())
      else do
        acknowledge fixtures rigValue first
        clockTo rigValue 19
        waitsOn "sent twice" rigValue running
        clockTo rigValue 20
        endsAs "never answered" running (busFailure Code.BusRequestTimeout)
  nothingMore "sent twice" rigValue
  Worker.fail job "the batch was not saved" Nothing Nothing
  said <- outgoing rigValue (channelName JobFail)
  payload <- decode (Object (busFramePayloadAdditionalProperties (busFramePayload said)))
  require ("a job that committed misstated its retry budget: " ++ show payload) (jobFailCommandWillRetry payload == Just True)

-- | An acknowledgement that cannot be read is no yes, and no refusal either: the batch is sent again, once.
unreadableCommit :: Map.Map Text Value -> IO ()
unreadableCommit fixtures = forM_ [True, False] $ \readAtLast -> rig fixtures $ \rigValue@(Rig _ input _ _ _) -> do
  job <- acquire fixtures rigValue
  let uncounted = KM.singleton "response" (Object (KM.singleton "annotationIds" (Array mempty)))
      unreadable asked = Transport.receive input (BusFrame (channelName Ch.MarkCommitOk) (busFrameCorrelationId asked) (BusFramePayload uncounted) Nothing)
  underCommit fixtures job $ \running -> do
    outgoing rigValue (channelName MarkCommit) >>= unreadable
    clockTo rigValue 3
    waitsOn "unreadable once" rigValue running
    clockTo rigValue 4
    second <- outgoing rigValue (channelName MarkCommit)
    if readAtLast
      then acknowledge fixtures rigValue second >> endsAs "read at last" running (Right ())
      else unreadable second >> endsAs "unreadable twice" running (Left (Just (RequestFailureCodeTransport Code.TransportError)))
  nothingMore "unreadable" rigValue

-- | A commit answered with a code is sent again exactly when the follow rule names what its request then failed as.
followedCommit :: [(Text, Code.BusRequestCode)] -> Map.Map Text Value -> IO ()
followedCommit failures fixtures = do
  followed <- forM failures $ \(stated, failure) -> rig fixtures $ \rigValue -> do
    listed <- decode (String stated)
    job <- acquire fixtures rigValue
    let refusal = CommandError {commandErrorCode = Just listed, commandErrorDetails = Nothing, commandErrorMessage = "refused"}
        named = Retry.retryable Retry.Follow Nothing Nothing False (Just (RequestFailureCodeBusRequest failure))
    underCommit fixtures job $ \running -> do
      asked <- outgoing rigValue (channelName MarkCommit)
      reply rigValue asked MarkCommitFailed refusal
      if named
        then do
          clockTo rigValue 4
          outgoing rigValue (channelName MarkCommit) >>= acknowledge fixtures rigValue
          endsAs (show failure) running (Right ())
        else endsAs (show failure) running (busFailure failure)
    nothingMore (show failure) rigValue
    pure named
  require "the follow rule names every code a commit is answered with, or none" (or followed && not (and followed))

-- | A commit is over, at once and as its last sending failed, when its next would begin at the end of its time or
-- later. A sending made before then waits only what is left of it.
spentCommit :: Map.Map Text Value -> IO ()
spentCommit fixtures = do
  let answeredAt rigValue times = forM_ times $ \time -> do
        clockTo rigValue time
        asked <- outgoing rigValue (channelName MarkCommit)
        reply rigValue asked MarkCommitFailed nobodyConnected
  rig fixtures $ \rigValue -> do
    job <- acquire fixtures rigValue
    underCommit fixtures job $ \running -> do
      answeredAt rigValue [0, 4, 8, 12, 16]
      endsAs "a next sending at the end of its time" running (busFailure Code.BusRequestPeerUnavailable)
    nothingMore "a next sending at the end of its time" rigValue
  rig fixtures $ \rigValue -> do
    job <- acquire fixtures rigValue
    underCommit fixtures job $ \running -> do
      answeredAt rigValue [0, 4, 8]
      clockTo rigValue 12
      _ <- outgoing rigValue (channelName MarkCommit)
      clockTo rigValue 19
      waitsOn "a sending given 8 ms" rigValue running
      clockTo rigValue 20
      endsAs "a sending given 8 ms" running (busFailure Code.BusRequestTimeout)
    nothingMore "a sending given 8 ms" rigValue
  rig fixtures $ \rigValue -> do
    job <- acquire fixtures rigValue
    underCommit fixtures job $ \running -> do
      answeredAt rigValue [0]
      clockTo rigValue 25
      endsAs "a wait that ended past its time" running (busFailure Code.BusRequestPeerUnavailable)
    nothingMore "a wait that ended past its time" rigValue

-- | What a commit waits for.
data Awaits = Answer | NextSending deriving (Eq, Show)

-- | The job's commit, a ms into what it awaits, while body runs.
waitingCommit :: Map.Map Text Value -> Rig -> Worker.HeldJob MarkJobResult -> Awaits -> (Async () -> IO ()) -> IO ()
waitingCommit fixtures rigValue@(Rig _ input _ _ _) job awaits body = underCommit fixtures job $ \running -> do
  asked <- outgoing rigValue (channelName MarkCommit)
  when (awaits == NextSending) (reply rigValue asked MarkCommitFailed nobodyConnected)
  clockTo rigValue 1
  waitsOn (show awaits) rigValue running
  (_, _, replies, _) <- atomically (Transport.subscriptions input)
  require ("a commit that awaits " ++ show awaits ++ " awaits the replies " ++ show replies) (null replies == (awaits == NextSending))
  body running

-- | A settle, or a stop of the worker, does not wait with a commit: what it says is sent at once, and the commit fails
-- as closed and is not sent again (WORKER-CONTRACT L10).
endedCommit :: Map.Map Text Value -> IO ()
endedCommit fixtures = do
  result <- fixture fixtures "MarkJobResult"
  let endings =
        [ ("a completion", \_ job -> Worker.complete job result Nothing, [channelName Ch.JobComplete, channelName JobClaim]),
          ("a failure", \_ job -> Worker.fail job "work failed" Nothing Nothing, [channelName JobFail, channelName JobClaim]),
          ("a cancel", \_ job -> Worker.cancel job Nothing, [channelName JobCancel, channelName JobClaim]),
          ("a stop", \worker _ -> Worker.stop worker, [channelName JobFail])
        ]
  forM_ ((,) <$> endings <*> [Answer, NextSending]) $ \((ending, settle, says), awaits) -> rig fixtures $ \rigValue@(Rig worker _ _ _ _) -> do
    let label = ending ++ " during a commit that awaits " ++ show awaits
    job <- acquire fixtures rigValue
    waitingCommit fixtures rigValue job awaits $ \running -> do
      settle worker job
      endsAs label running (busFailure Code.BusRequestClosed)
    mapM_ (outgoing rigValue) says
    after <- try (Worker.commit job (Worker.resourceId job) [] Nothing)
    require (label ++ ": the settled job commits") (after == Left Worker.JobAlreadySettled)
    nothingMore label rigValue

-- | The other threads yet to end, once each has come to a wait. One that still runs as they are listed may be about to
-- end, so they are listed again until none does.
unfinishedThreads :: IO [ThreadId]
unfinishedThreads = do
  Time.settle
  caller <- myThreadId
  others <- filter (/= caller) <$> listThreads
  states <- traverse threadStatus others
  if ThreadRunning `elem` states
    then unfinishedThreads
    else pure [thread | (thread, state) <- zip others states, state `notElem` [ThreadFinished, ThreadDied]]

-- | A commit whose thread is cancelled ends as cancelled and is not sent again. It leaves no thread and no reply
-- awaited, and its job held.
abandonedCommit :: Map.Map Text Value -> IO ()
abandonedCommit fixtures = forM_ [Answer, NextSending] $ \awaits -> rig fixtures $ \rigValue@(Rig _ input _ _ _) -> do
  let label = "a commit abandoned as it awaits " ++ show awaits
  job <- acquire fixtures rigValue
  before <- unfinishedThreads
  waitingCommit fixtures rigValue job awaits $ \running -> do
    cancel running
    outcome <- waitCatch running
    require (label ++ " ended as " ++ show outcome) (either ((== Just AsyncCancelled) . fromException) (const False) outcome)
  left <- filter (`notElem` before) <$> unfinishedThreads
  require (label ++ " left running " ++ show left) (null left)
  (_, _, replies, _) <- atomically (Transport.subscriptions input)
  require (label ++ " left awaited " ++ show replies) (null replies)
  nothingMore label rigValue
  atomically (Worker.settled job) >>= require (label ++ " settled its job") . not

failedSettle :: Map.Map Text Value -> IO ()
failedSettle fixtures = rig fixtures $ \rigValue@(Rig _ _ _ _ broken) -> do
  job <- acquire fixtures rigValue
  atomically (writeTVar broken True)
  failure <- try (Worker.fail job "work failed" (Just (JobFailure Nothing Nothing (Just FailureClassWithheld))) Nothing) :: IO (Either IOException ())
  require "settle emission unexpectedly succeeded" (either (const True) (const False) failure)
  atomically (Worker.settled job) >>= require "failed emission did not settle the job"
  _ <- outgoing rigValue (channelName JobClaim)
  pure ()

stopping :: Map.Map Text Value -> IO ()
stopping fixtures = rig fixtures $ \rigValue@(Rig worker _ _ _ _) -> do
  job <- acquire fixtures rigValue
  ((), ()) <- concurrently (Worker.stop worker) (Worker.stop worker)
  said <- outgoing rigValue (channelName JobFail)
  payload <- decode (Object (busFramePayloadAdditionalProperties (busFramePayload said)))
  require "stop did not fail the held job for retry" (jobFailCommandWillRetry payload == Just True && jobFailCommandFailureClass payload == Nothing)
  atomically (Worker.settled job) >>= require "stop left an unsettled job"
  answer <- Worker.next worker
  require "stopped claims did not end" (case answer of Nothing -> True; _ -> False)
  observer <- async (Worker.refused worker Stream.toList_)
  readBack <- wait observer
  require "stopped worker retained its refusal stream" (null readBack)

-- | What an act was done with: one thing, of the name given.
madeWith :: Text -> Maybe [Instrument]
madeWith name = Just [Instrument {instrumentName = name, instrumentProvider = Nothing, instrumentVersion = Nothing, instrumentSettings = Nothing}]

-- | The next message, on the channel expected, states the instrument its call was given, and has no such member where
-- it was given none.
statesInstrument :: Rig -> Text -> Maybe [Instrument] -> IO BusFrame
statesInstrument rigValue expected given = do
  frame <- outgoing rigValue expected
  let stated = KM.lookup "instrument" (busFramePayloadAdditionalProperties (busFramePayload frame))
  require (T.unpack expected ++ " states the instrument " ++ show stated ++ ", and its call was given " ++ show given) (stated == (toJSON <$> given))
  pure frame

-- | A held job's start, commit, complete and fail each state the instrument that call was given, whatever the others
-- were given: none is kept from one for the next. A batch sent again states its commit's, and the failure of a job held
-- as the worker stops states none (WORKER-CONTRACT L9). An empty list is not taken for none: the bus refuses it, as it
-- does every payload that is not its channel's.
instruments :: Map.Map Text Value -> IO ()
instruments fixtures = do
  annotation <- fixture fixtures "Annotation"
  result <- fixture fixtures "MarkJobResult"
  let settlements =
        [ (channelName Ch.JobComplete, \job -> Worker.complete job result),
          (channelName JobFail, \job -> Worker.fail job "work failed" Nothing)
        ]
  forM_ settlements $ \(settled, settle) ->
    forM_ ((,,) <$> [Nothing, madeWith "start"] <*> [Nothing, madeWith "commit"] <*> [Nothing, madeWith "settlement"]) $ \(starting, committing, settling) ->
      rig fixtures $ \rigValue -> do
        job <- acquire fixtures rigValue
        Worker.start job starting
        _ <- statesInstrument rigValue (channelName JobStart) starting
        withAsync (Worker.commit job (Worker.resourceId job) [annotation] committing) $ \running -> do
          asked <- statesInstrument rigValue (channelName MarkCommit) committing
          acknowledge fixtures rigValue asked
          wait running
        settle job settling
        void (statesInstrument rigValue settled settling)
  rig fixtures $ \rigValue@(Rig worker _ _ _ _) -> do
    job <- acquire fixtures rigValue
    Worker.start job (madeWith "start")
    _ <- outgoing rigValue (channelName JobStart)
    withAsync (Worker.commit job (Worker.resourceId job) [annotation] (madeWith "commit")) $ \running -> do
      _ <- outgoing rigValue (channelName MarkCommit)
      clockTo rigValue 10
      statesInstrument rigValue (channelName MarkCommit) (madeWith "commit") >>= acknowledge fixtures rigValue
      wait running
    Worker.stop worker
    void (statesInstrument rigValue (channelName JobFail) Nothing)
  rig fixtures $ \rigValue@(Rig _ _ sent _ _) -> do
    job <- acquire fixtures rigValue
    refusal <- try (Worker.start job (Just []))
    require
      ("a start given an empty instrument did not fail as a payload that is not its channel's: " ++ show refusal)
      (refusal == Left (TransportError Code.TransportError "outgoing payload is not its channel's" Nothing Nothing))
    atomically (isEmptyTQueue sent) >>= require "a start given an empty instrument was sent"

idleAndStalled :: Map.Map Text Value -> IO ()
idleAndStalled fixtures = rig fixtures $ \rigValue@(Rig worker input _ clock _) -> do
  readyRefused <- newEmptyMVar
  refusalReader <- async $ Worker.refused worker $ \events -> putMVar readyRefused () >> Stream.head_ events
  takeMVar readyRefused
  reader <- async (Worker.next worker)
  firstClaim <- outgoing rigValue (channelName JobClaim)
  let waitStamp = do
        stats <- Worker.vitals worker
        case workerVitalsLastQueuedEventAt stats of { Nothing -> yield >> waitStamp; Just _ -> pure () }
  announceJob fixtures rigValue
  waitStamp
  reply rigValue firstClaim JobClaimFailed (CommandError {commandErrorCode = (Just CommandErrorCodeNonePending), commandErrorDetails = Nothing, commandErrorMessage = "empty"})
  secondClaim <- outgoing rigValue (channelName JobClaim)
  reply rigValue secondClaim JobClaimFailed (CommandError {commandErrorCode = (Just CommandErrorCodeUnauthorized), commandErrorDetails = Nothing, commandErrorMessage = "refused"})
  refusal <- wait refusalReader
  require "none-pending was reported or refusal lost its code" (fmap claimRefusalCode refusal == Just (Just Code.BusRequestUnauthorized))
  Transport.setState input Transport.ConnectionStateReconnecting
  Transport.setState input Transport.ConnectionStateConnecting
  Transport.setState input Transport.ConnectionStateOpen
  reopened <- outgoing rigValue (channelName JobClaim)
  running <- record fixtures
  reply rigValue reopened JobClaimed (JobClaimedResult running)
  received <- wait reader
  job <- case received of Just (Worker.HeldMark value) -> pure value; _ -> ioError (userError "reopen did not resume claiming")
  readyStalled <- newEmptyMVar
  stallReader <- async $ Worker.stalled worker $ \events -> putMVar readyStalled () >> Stream.head_ events
  takeMVar readyStalled
  atomically (writeTVar clock 1100000000)
  event <- wait stallReader
  require "held job stall was not reported" (fmap heldJobStallJobId event == Just (Worker.jobId job))
  Worker.cancel job (Just (JobReached (Just ["done"]) Nothing))
  frame <- outgoing rigValue (channelName JobCancel)
  value <- decode (Object (busFramePayloadAdditionalProperties (busFramePayload frame)))
  require "cancel checkpoint was not retained" (jobCancelCommandCompletedUnits value == Just ["done"])

-- | Claims, each refused for its reason with nobody reading the refusals; then body is handed the worker.
refusing :: Map.Map Text Value -> [Text] -> (Worker.Claims -> IO ()) -> IO ()
refusing fixtures reasons body = rig fixtures $ \rigValue@(Rig worker _ _ _ _) -> withAsync (Worker.next worker) $ \_ -> do
  forM_ reasons $ \reason -> do
    asked <- outgoing rigValue (channelName JobClaim)
    reply rigValue asked JobClaimFailed (CommandError {commandErrorCode = (Just CommandErrorCodeUnauthorized), commandErrorDetails = Nothing, commandErrorMessage = reason})
    -- A job announced wakes the worker to claim again once the refusal is said.
    announceJob fixtures rigValue
  -- The claim after the last refusal: every refusal was said before it.
  _ <- outgoing rigValue (channelName JobClaim)
  body worker

-- | A worker nobody reads the refusals of meets more than it keeps for a first reader: the first reader is given the
-- latest errorsKeptForFirstReaderCount, in the order met, and no more. What it keeps as it stops is dropped.
refusalsKept :: Map.Map Text Value -> IO ()
refusalsKept fixtures = do
  let beyond = 3 :: Int
      reasons = ["claim " <> T.pack (show serial) <> " refused" | serial <- [1 .. fromInteger errorsKeptForFirstReaderCount + beyond]]
  refusing fixtures reasons $ \worker -> do
    heard <- Worker.refused worker (\given -> Worker.stop worker >> Stream.toList_ given)
    require
      ("the first reader was not given the latest refusals, in order: " ++ show (map claimRefusalMessage heard))
      (map claimRefusalMessage heard == drop beyond reasons)
  refusing fixtures ["refused before the stop"] $ \worker -> do
    Worker.stop worker
    afterStop <- Worker.refused worker Stream.toList_
    require "a reader who came after the stop was given the refusal kept" (null afterStop)

-- | Jobs held one at a time, each named by jobs, each let go quiet past the rig's stall threshold and its stall said
-- with nobody reading the stalls, then completed; then body is handed the worker.
stalling :: Map.Map Text Value -> [JobId] -> (Worker.Claims -> IO ()) -> IO ()
stalling fixtures jobs body = rig fixtures $ \rigValue@(Rig worker _ _ clock _) -> do
  running <- record fixtures
  result <- fixture fixtures "MarkJobResult"
  forM_ jobs $ \identity -> do
    reader <- async (Worker.next worker)
    asked <- outgoing rigValue (channelName JobClaim)
    let named = running {jobRunningMetadata = (jobRunningMetadata running) {jobMetadataId = identity}}
    reply rigValue asked JobClaimed (JobClaimedResult named)
    received <- wait reader
    job <- case received of Just (Worker.HeldMark value) -> pure value; _ -> ioError (userError "claim did not hand over a typed mark job")
    atomically (modifyTVar' clock (+ 1100000000))
    -- The stall check has woken to the quiet and said the stall.
    Time.settle
    Worker.complete job result Nothing
    _ <- outgoing rigValue (channelName Ch.JobComplete)
    pure ()
  body worker

-- | Stalls nobody reads are kept for a first reader as refusals are, and dropped as the worker stops.
stallsKept :: Map.Map Text Value -> IO ()
stallsKept fixtures = do
  let beyond = 3 :: Int
  jobs <- mapM (\serial -> decode (String ("job-" <> T.pack (show serial)))) [1 .. fromInteger errorsKeptForFirstReaderCount + beyond]
  stalling fixtures jobs $ \worker -> do
    heard <- Worker.stalled worker (\given -> Worker.stop worker >> Stream.toList_ given)
    require
      ("the first reader was not given the latest stalls, in order: " ++ show (map heldJobStallJobId heard))
      (map heldJobStallJobId heard == drop beyond jobs)
  quiet <- decode (String "job-stalled-before-the-stop")
  stalling fixtures [quiet] $ \worker -> do
    Worker.stop worker
    afterStop <- Worker.stalled worker Stream.toList_
    require "a reader who came after the stop was given the stall kept" (null afterStop)

-- | A yield job focused on a resource is anchored to none, and one focused on an annotation to it. Its completion
-- states the instrument its call was given.
yieldJob :: Map.Map Text Value -> IO ()
yieldJob fixtures = do
  resource <- onResource fixtures
  (annotation, identity) <- onAnnotation fixtures
  forM_ [(resource, Nothing), (annotation, Just identity)] $ \(focus, anchor) -> rig fixtures $ \rigValue@(Rig worker _ _ _ _) -> do
    reader <- async (Worker.next worker)
    running <- record fixtures
    generation fixtures focus >>= answerClaim rigValue Nothing running "job-1" JobTypeYield 0 3
    received <- wait reader
    case received of
      Just (Worker.HeldYield job) -> do
        require "yield job was not anchored as its context's focus says" (Worker.annotationId job == anchor)
        value <- fixture fixtures "YieldJobResult"
        Worker.complete job value (madeWith "completion")
        void (statesInstrument rigValue (channelName Ch.JobComplete) (madeWith "completion"))
      _ -> ioError (userError "yield job was not handed over with its own result type")

-- | A job that reads a file for its text is a yield job too: its description is that kind's params, no annotation
-- anchors it, and its start says what it yields, as a generation's does and a mark job's does not. No message after the
-- start says it.
textJob :: Map.Map Text Value -> IO ()
textJob fixtures = do
  resource <- onResource fixtures
  generating <- generation fixtures resource
  let reading = KM.fromList [("yields", String "anchored-text"), ("mediaType", String "application/pdf"), ("replaces", String (T.replicate 64 "5"))]
      read' = AnchoredTextJobDone {anchoredTextJobDoneAnchoredText = AnchoredTextJobDoneAnchoredTextAdded, anchoredTextJobDoneContentChecksum = Just (T.replicate 8 "9f86d081")}
      members frame = busFramePayloadAdditionalProperties (busFramePayload frame)
  forM_ [(JobTypeYield, reading, Just "anchored-text"), (JobTypeYield, generating, Just "resource"), (JobTypeMark, highlighting, Nothing)] $ \(kind, sent, yielded) -> rig fixtures $ \rigValue@(Rig worker _ _ _ _) -> do
    reader <- async (Worker.next worker)
    running <- record fixtures
    answerClaim rigValue Nothing running "job-1" kind 0 3 sent
    some <- wait reader >>= maybe (ioError (userError "a job was not handed over")) pure
    let saying :: Worker.HeldJob result -> IO ()
        saying job = do
          Worker.start job Nothing
          started <- outgoing rigValue (channelName JobStart)
          require ("a start does not say what its job yields: " ++ show started) (KM.lookup "yields" (members started) == (String <$> yielded))
          fixture fixtures "JobProgress" >>= Worker.progress job
          progressed <- outgoing rigValue (channelName JobReportProgress)
          require "a message after the start says what the job yields" (not (KM.member "yields" (members progressed)))
        settled frame = require "a job's end says what the job yields" (not (KM.member "yields" (members frame)))
    case some of
      Worker.HeldYield job | yielded == Just "anchored-text" -> do
        described <- decode (Object reading)
        require "a job for a text is described otherwise than by its params" (case Worker.description job of Worker.YieldDescription params -> params == YieldJobParamsAnchoredTextJobParams described)
        require "a job for a text was anchored to an annotation" (Worker.annotationId job == Nothing)
        saying job
        Worker.complete job (YieldJobResultAnchoredTextJobDone read') Nothing
        completed <- outgoing rigValue (channelName Ch.JobComplete)
        settled completed
        require "a job for a text did not complete with what became of it" (KM.lookup "result" (members completed) == Just (toJSON read'))
      Worker.HeldYield job -> saying job >> Worker.fail job "done" Nothing Nothing >> outgoing rigValue (channelName JobFail) >>= settled
      Worker.HeldMark job -> saying job >> Worker.fail job "done" Nothing Nothing >> outgoing rigValue (channelName JobFail) >>= settled

-- | Whether a context's span is the one a carrier's traceparent names, read as W3C Trace Context states it.
inSpanOf :: TraceCarrier -> Context.Context -> IO Bool
inSpanOf carrier context = do
  active <- traverse Trace.getSpanContext (Context.lookupSpan context)
  pure (case (active, Id.decodeTraceparent (encodeUtf8 (traceCarrierTraceparent carrier))) of (Just stated, Just (_, carriedTrace, carriedSpan, _)) -> Trace.traceId stated == carriedTrace && Trace.spanId stated == carriedSpan; _ -> False)

-- | A trace a caller sent, as W3C Trace Context states one, and whether a context is in its span, for as long as action
-- runs: once with no propagator installed, and once with a host's propagator that reads and writes no W3C Trace
-- Context, which the SDK never calls. A carried trace is read as W3C Trace Context states it, whichever is installed.
withCarriedTrace :: (TraceCarrier -> (Context.Context -> IO Bool) -> IO ()) -> IO ()
withCarriedTrace action = do
  hostCalls <- newTVarIO (0 :: Int)
  let carrier = TraceCarrier {traceCarrierTraceparent = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01", traceCarrierTracestate = Just "congo=t61rcWkgMzE"}
      noPropagator = Propagator.Propagator [] (\_ context -> pure context) (\_ fields -> pure fields)
      hostPropagator = Propagator.Propagator ["x-host-trace"] (\_ context -> atomically (modifyTVar' hostCalls (+ 1)) >> pure context) (\_ fields -> atomically (modifyTVar' hostCalls (+ 1)) >> pure fields)
  forM_ [noPropagator, hostPropagator] $ \propagator ->
    bracket Propagator.getGlobalTextMapPropagator Propagator.setGlobalTextMapPropagator $ \_ -> do
      Propagator.setGlobalTextMapPropagator propagator
      action carrier (inSpanOf carrier)
  readTVarIO hostCalls >>= require "the SDK read or wrote a trace with the host's propagator" . (== 0)

-- | A job held when the worker stops is failed in its own trace, the one its claim's reply arrived in, not in that of
-- whoever stopped the worker (WORKER-CONTRACT T1).
stoppingInTrace :: Map.Map Text Value -> IO ()
stoppingInTrace fixtures = withCarriedTrace $ \carrier inCarriedTrace -> rig fixtures $ \rigValue@(Rig worker _ _ _ _) -> do
  _ <- acquireIn fixtures rigValue (Just carrier)
  Worker.stop worker
  (_, context) <- outgoingIn rigValue (channelName JobFail)
  inCarriedTrace context >>= require "a job held when the worker stopped was not failed in its own trace"

-- | Each message of a held job goes in the job's own trace, the one it states, whatever trace the code sending it runs
-- in (WORKER-CONTRACT T1). Code in a span of another trace sends the job's lifecycle, and its commits each time they are
-- sent, in the job's trace. Code in a span of the job's own trace sends in that span, so a worker's spans for the job
-- still nest. So under no tracer, one that records every span, and one whose sampler drops every span, where a dropped
-- span's child, begun with no span id, is kept too: what is sent in it carries the job's trace.
heldJobTraces :: Map.Map Text Value -> IO ()
heldJobTraces fixtures = do
  ambient <- Trace.getGlobalTracerProvider
  let anyProcessor =
        SpanProcessor
          { spanProcessorOnStart = \_ _ -> pure (),
            spanProcessorOnEnd = \_ -> pure (),
            spanProcessorShutdown = pure ShutdownSuccess,
            spanProcessorForceFlush = pure FlushSuccess
          }
      jobTrace = TraceCarrier {traceCarrierTraceparent = "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01", traceCarrierTracestate = Nothing}
      otherTrace = TraceCarrier {traceCarrierTraceparent = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01", traceCarrierTracestate = Nothing}
      tracers =
        [ ("no tracer", [], Trace.emptyTracerProviderOptions),
          ("a recording tracer", [anyProcessor], Trace.emptyTracerProviderOptions),
          ("a dropping tracer", [anyProcessor], Trace.emptyTracerProviderOptions {Trace.tracerProviderOptionsSampler = alwaysOff})
        ]
  wrong <- flip finally (Trace.setGlobalTracerProvider ambient) $ fmap concat $ forM tracers $ \(tracerName, processors, options) -> do
    provider <- Trace.createTracerProvider processors options
    Trace.setGlobalTracerProvider provider
    tracer <- Trace.getTracer provider (Trace.instrumentationLibrary "held-cases" "0") Trace.tracerOptions
    let inSpanNamed :: Text -> IO result -> IO result
        inSpanNamed name action = Trace.inSpan'' tracer name Trace.defaultSpanArguments (const action)
        elsewhere = Telemetry.inTrace (Just otherTrace) . inSpanNamed "elsewhere"
        spanOf context = traverse Trace.getSpanContext (Context.lookupSpan context)
        activeSpan = getContext >>= spanOf
        -- The next frame, on the channel named, and what is wrong of it when it was not sent in the job's trace.
        sentElsewhere rigValue job channel = do
          (frame, context) <- outgoingIn rigValue channel
          inside <- inSpanOf (Worker.trace job) context
          pure (frame, [T.unpack channel ++ " sent from another trace under " ++ tracerName ++ " was not sent in the job's" | not inside])
    lifecycleWrong <- rig fixtures $ \rigValue -> do
      job <- acquireIn fixtures rigValue (Just jobTrace)
      annotation <- fixture fixtures "Annotation"
      progressValue <- fixture fixtures "JobProgress"
      result <- fixture fixtures "MarkJobResult"
      elsewhere (Worker.start job Nothing)
      (_, started) <- sentElsewhere rigValue job (channelName JobStart)
      elsewhere (Worker.progress job progressValue)
      (_, reported) <- sentElsewhere rigValue job (channelName JobReportProgress)
      elsewhere (Worker.checkpoint job (JobCheckpoint ["done"] Nothing))
      (_, checkpointed) <- sentElsewhere rigValue job (channelName Ch.JobCheckpoint)
      running <- async (elsewhere (Worker.commit job (Worker.resourceId job) [annotation] Nothing))
      (refused, committed) <- sentElsewhere rigValue job (channelName MarkCommit)
      reply rigValue refused MarkCommitFailed nobodyConnected
      clockTo rigValue 4
      (_, recommitted) <- sentElsewhere rigValue job (channelName MarkCommit)
      clockTo rigValue 14
      (answered, committedLast) <- sentElsewhere rigValue job (channelName MarkCommit)
      acknowledge fixtures rigValue answered
      wait running
      elsewhere (Worker.complete job result Nothing)
      (_, completed) <- sentElsewhere rigValue job (channelName Ch.JobComplete)
      pure (concat [started, reported, checkpointed, committed, recommitted, committedLast, completed])
    settledWrong <- forM [(\job -> Worker.fail job "work failed" Nothing Nothing, channelName JobFail), (\job -> Worker.cancel job Nothing, channelName JobCancel)] $ \(settle, channel) ->
      rig fixtures $ \rigValue -> do
        job <- acquireIn fixtures rigValue (Just jobTrace)
        elsewhere (settle job)
        snd <$> sentElsewhere rigValue job channel
    keptWrong <- rig fixtures $ \rigValue -> do
      job <- acquireIn fixtures rigValue (Just jobTrace)
      progressValue <- fixture fixtures "JobProgress"
      annotation <- fixture fixtures "Annotation"
      let inJobs = Telemetry.inTrace (Just (Worker.trace job))
          -- What is wrong of the next frame, on the channel named, sent by code whose active span, one of the job's
          -- trace, was called: it was not sent in that span.
          kept label called channel = do
            (_, context) <- outgoingIn rigValue channel
            sentFrom <- spanOf context
            pure [label ++ " under " ++ tracerName ++ " was sent in " ++ show sentFrom ++ ", called in " ++ show called | sentFrom /= called]
      startedIn <- inJobs (inSpanNamed "the worker's" (Worker.start job Nothing >> activeSpan))
      started <- kept "a start made in a span of the job's trace" startedIn (channelName JobStart)
      reportedIn <- inJobs (inSpanNamed "the worker's" (inSpanNamed "a step" (Worker.progress job progressValue >> activeSpan)))
      reported <- kept "a progress made in a span's child, of the job's trace" reportedIn (channelName JobReportProgress)
      calledIn <- newEmptyMVar
      let committing = activeSpan >>= putMVar calledIn >> Worker.commit job (Worker.resourceId job) [annotation] Nothing >> activeSpan
      committed <- withAsync (inJobs (inSpanNamed "the worker's" committing)) $ \_ -> do
        committedIn <- takeMVar calledIn
        kept "a commit made in a span of the job's trace" committedIn (channelName MarkCommit)
      pure (started ++ reported ++ committed)
    pure (lifecycleWrong ++ concat settledWrong ++ keptWrong)
  require (unlines ("a held job sent a message out of its own trace:" : wrong)) (null wrong)

-- | A job whose params are not its job type's is failed at once, in the trace its claim's reply arrived in, said by its
-- first fault, never handed out, and the worker claims again (WORKER-CONTRACT R3).
malformedParams :: Map.Map Text Value -> IO ()
malformedParams fixtures = withCarriedTrace (malformedParamsIn fixtures)

malformedParamsIn :: Map.Map Text Value -> TraceCarrier -> (Context.Context -> IO Bool) -> IO ()
malformedParamsIn fixtures carrier inCarriedTrace = rig fixtures $ \rigValue@(Rig worker _ sent _ _) -> do
  running <- record fixtures
  resource <- onResource fixtures
  (annotation, _) <- onAnnotation fixtures
  untitled <- KM.delete "title" <$> generation fixtures resource
  anchored <- generation fixtures annotation
  noSemantics <- case KM.lookup "context" anchored of
    Just (Object fields) -> pure (KM.insert "context" (Object (KM.insert "semanticContext" Null fields)) anchored)
    _ -> ioError (userError "generation params have no context")
  let failed identity kind attemptNumber message =
        Object
          ( KM.fromList
              [ ("resourceId", toJSON (jobParamsResourceId (jobRunningParams running))),
                ("jobId", String identity),
                ("jobType", String kind),
                ("attempt", Number attemptNumber),
                ("error", String message),
                ("failureClass", String "deterministic"),
                ("willRetry", Bool False)
              ]
          )
      saysFailed traced expected = do
        (said, context) <- outgoingIn rigValue (channelName JobFail)
        let payload = Object (busFramePayloadAdditionalProperties (busFramePayload said))
        require ("a malformed job's failure was not said as R3 says it: " ++ show payload) (payload == expected)
        inCarried <- inCarriedTrace context
        require "a malformed job's failure was not sent in the trace its claim's reply arrived in" (inCarried == traced)
  reader <- async (Worker.next worker)
  answerClaim rigValue (Just carrier) running "job-1" JobTypeYield 0 3 untitled
  saysFailed True (failed "job-1" "yield" 1 "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`")
  answerClaim rigValue Nothing running "job-2" JobTypeMark 1 3 (KM.fromList [("motivation", String "highlighting"), ("density", String "many")])
  saysFailed False (failed "job-2" "mark" 2 "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed")
  answerClaim rigValue Nothing running "job-3" JobTypeYield 0 3 noSemantics
  saysFailed False (failed "job-3" "yield" 1 "the params of a `yield` job are not `YieldJobParams`'s: its `context.semanticContext` is malformed")
  answerClaim rigValue Nothing running "job-4" JobTypeMark 0 3 highlighting
  received <- wait reader
  job <- case received of Just (Worker.HeldMark value) -> pure value; _ -> ioError (userError "the well-formed job was not handed over")
  require "a job other than the well-formed one was handed over" (toJSON (Worker.jobId job) == String "job-4")
  atomically (isEmptyTQueue sent) >>= require "a malformed job was started or the worker said more than its failures"

-- | A job whose claim's reply carried no trace has one of its own all the same, begun afresh as the reply was read:
-- what the SDK sends of it, the failure R3 makes and a stop's among them, is sent in that trace, which is the trace the
-- held job states and no other job's (WORKER-CONTRACT T1, the worker suite's job-trace-traceless case).
-- A fresh trace is written unsampled.
tracelessJobs :: Map.Map Text Value -> IO ()
tracelessJobs fixtures = do
  let wellFormed parent = case T.splitOn "-" parent of
        ["00", identity, parentId, "00"] -> T.length identity == 32 && T.length parentId == 16 && T.all isHexDigit (identity <> parentId) && T.any (/= '0') identity && T.any (/= '0') parentId
        _ -> False
  rig fixtures $ \rigValue@(Rig worker _ _ _ _) -> do
    running <- record fixtures
    resource <- onResource fixtures
    untitled <- KM.delete "title" <$> generation fixtures resource
    reader <- async (Worker.next worker)
    answerClaim rigValue Nothing running "job-1" JobTypeYield 0 3 untitled
    (_, failedIn) <- outgoingIn rigValue (channelName JobFail)
    answerClaim rigValue Nothing running "job-2" JobTypeMark 0 3 highlighting
    received <- wait reader
    job <- case received of Just (Worker.HeldMark value) -> pure value; _ -> ioError (userError "the traceless job was not handed over")
    malformed <- traverse Trace.getSpanContext (Context.lookupSpan failedIn)
    let held = traceCarrierTraceparent (Worker.trace job)
    require ("a traceless job's failure for its params was not sent in a trace begun afresh: " ++ show malformed) (maybe False (\stated -> Trace.isValid stated && not (Trace.isSampled (Trace.traceFlags stated))) malformed)
    require ("a traceless job held states no trace begun afresh: " ++ show held) (wellFormed held)
    inSpanOf (Worker.trace job) failedIn >>= require "two traceless jobs are in one trace" . not
    Worker.stop worker
    (_, stoppedIn) <- outgoingIn rigValue (channelName JobFail)
    inSpanOf (Worker.trace job) stoppedIn >>= require "a traceless job held when the worker stopped was not failed in the trace it states"

-- | A job whose claim's reply arrived in no recorded trace has a fresh one,
-- drawn afresh and unsampled, whatever tracer is installed: the rig receives
-- the reply in no span of its receipt, and no other span stands in for one.
-- A reply whose receipt was recorded gives the job that receipt's trace.
freshTraces :: Map.Map Text Value -> IO ()
freshTraces fixtures = do
  ambient <- Trace.getGlobalTracerProvider
  let recording =
        SpanProcessor
          { spanProcessorOnStart = \_ _ -> pure (),
            spanProcessorOnEnd = \_ -> pure (),
            spanProcessorShutdown = pure ShutdownSuccess,
            spanProcessorForceFlush = pure FlushSuccess
          }
  flip finally (Trace.setGlobalTracerProvider ambient) $ do
    Trace.createTracerProvider [] Trace.emptyTracerProviderOptions >>= Trace.setGlobalTracerProvider
    tracelessJobs fixtures
    Trace.createTracerProvider [recording] Trace.emptyTracerProviderOptions >>= Trace.setGlobalTracerProvider
    tracelessJobs fixtures
  rig fixtures $ \rigValue@(Rig worker input _ _ _) -> do
    let receipt = TraceCarrier {traceCarrierTraceparent = "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01", traceCarrierTracestate = Nothing}
    reader <- async (Worker.next worker)
    asked <- outgoing rigValue (channelName JobClaim)
    running <- record fixtures
    case encodePayload JobClaimed (JobClaimedResult running) of
      Object fields -> atomically (Internal.receiveContextSTM Nothing (Just receipt) input (BusFrame (channelName JobClaimed) (busFrameCorrelationId asked) (BusFramePayload fields) Nothing))
      _ -> ioError (userError "reply fixture is no object")
    held <- wait reader
    case held of
      Just (Worker.HeldMark job) -> require ("a job whose reply's receipt was recorded is not in that receipt's trace: " ++ show (Worker.trace job)) (Worker.trace job == receipt)
      _ -> ioError (userError "the claim whose receipt was recorded did not hand over a mark job")

-- | A job claimed over the testing kit's transport, its reply sent under no
-- trace, is in the trace its reply's arrival began, as over the wire: the
-- double marks a frame's arrival as the HTTP transport does, one root
-- @bus.recv:job:claimed@ span, so the installed tracer's sampler, parent-based
-- as a deployment's is, records what is done for the job.
heldOverTheDouble :: Map.Map Text Value -> IO ()
heldOverTheDouble fixtures = do
  ambient <- Trace.getGlobalTracerProvider
  ended <- newTVarIO []
  let recording =
        SpanProcessor
          { spanProcessorOnStart = \_ _ -> pure (),
            spanProcessorOnEnd = \done -> do
              hot <- readIORef (spanHot done)
              parent <- traverse Trace.getSpanContext (spanParent done)
              atomically (modifyTVar' ended (++ [(hotName hot, spanContext done, parent)])),
            spanProcessorShutdown = pure ShutdownSuccess,
            spanProcessorForceFlush = pure FlushSuccess
          }
      arrivalName = "bus.recv:" <> channelName JobClaimed
      workedName = "the worker's"
  flip finally (Trace.setGlobalTracerProvider ambient) $ do
    Trace.createTracerProvider [recording] Trace.emptyTracerProviderOptions >>= Trace.setGlobalTracerProvider
    running <- record fixtures
    filterValue <- fixture fixtures "JobFilter"
    offered <- newTVarIO [running]
    clock <- newTVarIO 0
    ids <- newTVarIO (0 :: Integer)
    let retryClock = RetryOptions (readTVarIO clock) (\due -> atomically (readTVar clock >>= check . (>= due))) (pure 0)
        busClock =
          Bus.BusOptions
            (readTVarIO clock)
            (\due -> atomically (readTVar clock >>= check . (>= due)))
            (atomically $ do modifyTVar' ids (+ 1); number <- readTVar ids; pure (T.pack (show number)))
        dispatching name _
          | name == channelName JobClaim = atomically $ do
              held <- readTVar offered
              case held of
                next : rest -> writeTVar offered rest >> pure (Just (toJSON next))
                [] -> pure Nothing
          | otherwise = ioError (userError ("nothing is scripted to answer " ++ T.unpack name))
    bracket (Faulty.newFaultyTransport retryClock [] dispatching (Set.fromList channelNames)) (Transport.dispose . Faulty.carrier) $ \over -> do
      Faulty.refuseWhen over $ \name _ -> do
        pending <- readTVarIO offered
        pure (if name == channelName JobClaim && null pending then Just (KM.fromList [("message", String "No pending job matches"), ("code", String "none-pending")]) else Nothing)
      bracket (Worker.newClaims (Faulty.carrier over) busClock Settings.protocolClientTiming (ClaimOptions {claimOptionsAccepts = [filterValue], claimOptionsHeldJobStallCheckMs = Nothing, claimOptionsHeldJobStallMs = Nothing, claimOptionsJobClaimTimeoutMs = Nothing, claimOptionsMarkCommitTimeoutMs = Nothing, claimOptionsMarkCommitAgainMs = Nothing})) Worker.stop $ \worker -> do
        received <- timeout 5000000 (Worker.next worker)
        job <- case received of
          Just (Just (Worker.HeldMark value)) -> pure value
          _ -> ioError (userError "the job claimed over the testing kit's transport was not handed over within 5 s")
        provider <- Trace.getGlobalTracerProvider
        tracer <- Trace.getTracer provider (Trace.instrumentationLibrary "held-cases" "0") Trace.tracerOptions
        Telemetry.inTrace (Just (Worker.trace job)) (Trace.inSpan tracer workedName Trace.defaultSpanArguments (pure ()))
        spans <- timeout 5000000 $ atomically $ do
          held <- readTVar ended
          let arrivals = [(context, parent) | (name, context, parent) <- held, name == arrivalName]
              worked = [parent | (name, _, parent) <- held, name == workedName]
          check (not (null arrivals) && not (null worked))
          pure (arrivals, worked)
        let hex context = Id.traceIdBaseEncodedText Id.Base16 (Trace.traceId context) <> "-" <> Id.spanIdBaseEncodedText Id.Base16 (Trace.spanId context)
        case spans of
          Just ([(arrival, Nothing)], [Just parent]) -> do
            require ("the reply's arrival was not sampled: " ++ show arrival) (Trace.isSampled (Trace.traceFlags arrival))
            require
              ("the held job is not in the trace its reply's arrival began: " ++ show (Worker.trace job, arrival))
              (traceCarrierTraceparent (Worker.trace job) == "00-" <> hex arrival <> "-01")
            require ("what was done for the job was not recorded as its arrival's child: " ++ show (parent, arrival)) (hex parent == hex arrival)
          _ -> ioError (userError ("the reply's arrival was not recorded as one span of no parent, with the job's work its child: " ++ show spans))

-- | A held job gives its params as the worker read them, its verb's, without
-- what the dispatcher adds (WORKER-CONTRACT R3): each case's claim is answered
-- with the job its backend hands over, and the held job describes the params
-- that reply carried.
describedJobs :: FilePath -> KM.KeyMap Value -> Map.Map Text Value -> IO ()
describedJobs protocol bound fixtures = do
  suite <- ProtocolData.workerSuite protocol
  forM_ ["lifecycle", "anchored-job"] $ \caseName -> do
    stated <- maybe (ioError (userError ("the worker suite has no " ++ caseName ++ " case"))) (pure . ProtocolData.corpusCaseJson) (find ((== T.pack caseName) . ProtocolData.corpusCaseName) suite)
    steps <- case stated of
      Object fields | Just (Array values) <- KM.lookup "steps" fields -> pure (toList values)
      _ -> ioError (userError (caseName ++ " states no steps"))
    let field key (Object fields) = KM.lookup key fields
        field _ _ = Nothing
        resolve names value = case value of
          Object fields
            | Just (String key) <- KM.lookup "$var" fields -> KM.lookup (Key.fromText key) names
            | otherwise -> Object <$> traverse (resolve names) fields
          Array values -> Array <$> traverse (resolve names) values
          _ -> Just value
        bind names bindings = maybe (ioError (userError (caseName ++ " binds a name to a name it binds nowhere"))) (pure . (<> names)) (traverse (resolve names) bindings)
    named <- foldM bind bound [bindings | step <- steps, Just (Object bindings) <- [field "let" step]]
    handedOver <- case [payload | step <- steps, field "backend" step == Just (String "emit"), Just with <- [field "with" step], field "channel" with == Just (String (channelName JobClaimed)), Just payload <- [field "payload" with]] of
      [payload] | Just (Object fields) <- resolve named payload -> pure fields
      _ -> ioError (userError (caseName ++ " does not hand over one job"))
    running <- maybe (ioError (userError (caseName ++ "'s reply carries no job"))) decode (KM.lookup "response" handedOver)
    rig fixtures $ \rigValue@(Rig worker input _ _ _) -> do
      reader <- async (Worker.next worker)
      asked <- outgoing rigValue (channelName JobClaim)
      Transport.receive input (BusFrame (channelName JobClaimed) (busFrameCorrelationId asked) (BusFramePayload handedOver) Nothing)
      received <- timeout 5000000 (wait reader)
      described <- case received of
        Just (Just (Worker.HeldMark job)) -> case Worker.description job of Worker.MarkDescription params -> pure (toJSON params)
        Just (Just (Worker.HeldYield job)) -> case Worker.description job of Worker.YieldDescription params -> pure (toJSON params)
        _ -> ioError (userError (caseName ++ "'s job was not handed over within 5 s"))
      let sent = Object (jobParamsAdditionalProperties (jobRunningParams running))
      require (caseName ++ ": the held job describes " ++ show described ++ ", and its reply carried " ++ show sent) (described == sent)

-- Public worker owner for the heldJobStall subjects of the clock table.
heldClockCases :: FilePath -> Map.Map Text Value -> IO [ClientClockCasesSubject]
heldClockCases protocol fixtures = do
  table <- ProtocolData.clientClockCases protocol
  clockCasesFor table [ClientClockCasesSubjectHeldJobStall] $ \clock _ -> do
    sent <- newTQueueIO
    ids <- newTVarIO (0 :: Integer)
    stalls <- newTVarIO 0
    accepts <- fixture fixtures "JobFilter"
    running <- record fixtures
    progressValue <- fixture fixtures "JobProgress"
    let options =
          Bus.BusOptions
            (Time.now clock)
            (Time.waitUntil clock)
            (atomically (modifyTVar' ids (+ 1) >> T.pack . show <$> readTVar ids))
        send frame = atomically (writeTQueue sent frame) >> pure Nothing
    (carrier, input) <- Transport.newTransport (Transport.TransportOptions "local://clock-worker" (Set.fromList channelNames) send (pure ()))
    Transport.setState input Transport.ConnectionStateConnecting
    Transport.setState input Transport.ConnectionStateOpen
    worker <- Worker.newClaims carrier options Settings.protocolClientTiming (ClaimOptions {claimOptionsAccepts = [accepts], claimOptionsHeldJobStallCheckMs = Nothing, claimOptionsHeldJobStallMs = Nothing, claimOptionsJobClaimTimeoutMs = Nothing, claimOptionsMarkCommitTimeoutMs = Nothing, claimOptionsMarkCommitAgainMs = Nothing})
    observer <- async (Worker.stalled worker (Stream.mapM_ (\_ -> atomically (modifyTVar' stalls (+ 1)))))
    reader <- async (Worker.next worker)
    asked <- atomically (readTQueue sent)
    require "clock worker did not claim" (busFrameChannel asked == channelName JobClaim)
    case encodePayload JobClaimed (JobClaimedResult running) of
      Object fields -> Transport.receive input (BusFrame (channelName JobClaimed) (busFrameCorrelationId asked) (BusFramePayload fields) Nothing)
      _ -> ioError (userError "clock claim reply is not an object")
    received <- wait reader
    job <- case received of Just (Worker.HeldMark value) -> pure value; _ -> ioError (userError "clock worker did not receive its held job")
    pure
      ( Scenario
          (Worker.progress job progressValue)
          (readTVarIO stalls)
          (cancel observer >> Worker.stop worker >> Transport.dispose carrier)
      )
