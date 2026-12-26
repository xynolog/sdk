{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module DelegationCases (delegationCases, followerClockCases) where

import ClockCases (Scenario (..), clockCasesFor)
import Control.Concurrent.Async (async, poll, wait, waitCatch)
import Control.Concurrent.STM
import Control.Exception (bracket, toException, try)
import Control.Monad (forM_, unless, void)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Result (..), Value (..), fromJSON, object, toJSON, (.=))
import Data.Aeson.KeyMap qualified as KM
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Streaming.Prelude qualified as Stream
import System.Timeout (timeout)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels qualified as Channel
import Xynolog.Client qualified as Client
import Xynolog.Content qualified as Content
import Xynolog.Delegation qualified as Report
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (BusRequestError (..), TransportError (..), requestFailureOf)
import Xynolog.Mark qualified as Mark
import Xynolog.ProtocolData (ClientClockCasesSubject (..))
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Running qualified as Running
import Xynolog.Timing qualified as Timing
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types
import Xynolog.Yield qualified as Yield

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

fixture :: (FromJSON value) => Map.Map Text Value -> Text -> IO value
fixture fixtures name = case Map.lookup name fixtures of
  Nothing -> ioError (userError ("missing follower fixture " ++ Text.unpack name))
  Just value -> case fromJSON value of Error message -> ioError (userError message); Success parsed -> pure parsed

payload :: Channel.Channel scope value -> value -> BusFramePayload
payload channel value = case Channel.encodePayload channel value of Object fields -> BusFramePayload fields; _ -> error "follower payload is not an object"

data Rig = Rig
  { client :: Client.Client,
    input :: Transport.TransportInput,
    time :: Time.ControlledTime,
    requests :: TQueue BusFrame,
    holdCreate :: TVar Bool,
    holdStatus :: TVar Bool,
    statusValue :: TVar Job,
    jobId :: JobId,
    resourceId :: ResourceId,
    fixtures :: Map.Map Text Value,
    statusCount :: TVar Integer
  }

-- | A fixture's metadata and params as those of the job of a type a rig follows.
followed :: JobId -> JobType -> JobMetadata -> JobMetadata
followed identity kind metadata = metadata {jobMetadataId = identity, jobMetadataType = kind}

about :: ResourceId -> JobParams -> JobParams
about resource params = params {jobParamsResourceId = resource}

-- | The followed job, of the type given, as the queue holds it completed with a result.
completedJob :: Rig -> JobType -> JobStoredResult -> IO Job
completedJob rig kind result = do
  held <- fixture (fixtures rig) "JobComplete"
  pure (JobJobComplete held {jobCompleteMetadata = followed (jobId rig) kind (jobCompleteMetadata held), jobCompleteParams = about (resourceId rig) (jobCompleteParams held), jobCompleteResult = result})

-- | The followed job as the queue holds it failed for good.
failedJob :: Rig -> IO Job
failedJob rig = do
  held <- fixture (fixtures rig) "JobFailed"
  pure (JobJobFailed held {jobFailedMetadata = followed (jobId rig) JobTypeMark (jobFailedMetadata held), jobFailedParams = about (resourceId rig) (jobFailedParams held), jobFailedError = "the worker gave up", jobFailedFailureClass = Just FailureClassDeterministic})

-- | The followed job as the queue holds it cancelled.
cancelledJob :: Rig -> IO Job
cancelledJob rig = do
  held <- fixture (fixtures rig) "JobCancelled"
  pure (JobJobCancelled held {jobCancelledMetadata = followed (jobId rig) JobTypeMark (jobCancelledMetadata held), jobCancelledParams = about (resourceId rig) (jobCancelledParams held)})

newRig :: Map.Map Text Value -> Time.ControlledTime -> IO Rig
newRig samples clock = do
  calls <- newTQueueIO
  createHeld <- newTVarIO False
  statusHeld <- newTVarIO False
  count <- newTVarIO 0
  ids <- newTVarIO (0 :: Integer)
  sourceCell <- newEmptyTMVarIO
  identity <- either (ioError . userError) pure (mkJobId "followed-job")
  resource <- either (ioError . userError) pure (mkResourceId "followed-resource")
  held <- fixture samples "JobRunning"
  current <- newTVarIO (JobJobRunning held {jobRunningMetadata = followed identity JobTypeMark (jobRunningMetadata held), jobRunningParams = about resource (jobRunningParams held)})
  let answer :: Channel.Channel scope value -> Maybe Text -> value -> IO ()
      answer channel correlation value = do
        source <- atomically (readTMVar sourceCell)
        Transport.receive source (BusFrame (Channel.channelName channel) correlation (payload channel value) Nothing)
      send frame = do
        atomically (writeTQueue calls frame)
        let correlation = busFrameCorrelationId frame
        if busFrameChannel frame == Channel.channelName Channel.JobCreate
          then do
            kept <- readTVarIO createHeld
            unless kept (answer Channel.JobCreated correlation (JobCreatedResult (JobCreatedResultResponse identity)))
          else
            if busFrameChannel frame == Channel.channelName Channel.JobStatusRequested
              then do
                atomically (modifyTVar' count (+ 1))
                kept <- readTVarIO statusHeld
                unless kept (readTVarIO current >>= answer Channel.JobStatusResult correlation . (\value -> JobStatusResult value))
              else
                if busFrameChannel frame == Channel.channelName Channel.JobCancelRequested
                  then do
                    value <- fixture samples "JobCancelResultBusEnvelope"
                    answer Channel.JobCancelOk correlation value
                  else ioError (userError ("unexpected follower request " ++ show frame))
        pure Nothing
      unexpected :: IO value
      unexpected = ioError (userError "unexpected content call in follower test")
      content =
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
          (Time.now clock)
          (Time.waitUntil clock)
          (atomically $ do modifyTVar' ids (+ 1); Text.pack . show <$> readTVar ids)
  (carrier, source) <- Transport.newTransport (Transport.TransportOptions "local://follower" (Set.fromList Channel.channelNames) send (pure ()))
  atomically (putTMVar sourceCell source)
  Transport.setState source Transport.ConnectionStateConnecting
  Transport.setState source Transport.ConnectionStateOpen
  owned <- Client.newClient carrier content Nothing options Settings.protocolClientTiming Settings.protocolTransportTiming Nothing
  pure (Rig owned source clock calls createHeld statusHeld current identity resource samples count)

withRig :: Map.Map Text Value -> (Rig -> IO result) -> IO result
withRig samples action = Time.newTime >>= \clock -> bracket (newRig samples clock) (Client.dispose . client) action

markRun :: Rig -> IO (Running.Running (JobEvent MarkJobCompleteCommand) MarkJobCompleteCommand)
markRun rig = fixture (fixtures rig) "MarkJobParams" >>= Mark.delegate (Client.mark (client rig)) (resourceId rig)

nextRequest :: Rig -> Text -> IO BusFrame
nextRequest rig expected = do
  frame <- atomically (readTQueue (requests rig))
  require "follower sent another request" (busFrameChannel frame == expected)
  pure frame

markDone :: Rig -> IO MarkJobCompleteCommand
markDone rig = do
  value <- fixture (fixtures rig) "MarkJobCompleteCommand"
  pure value {markJobCompleteCommandJobId = jobId rig, markJobCompleteCommandResourceId = resourceId rig}

progress :: Rig -> IO ()
progress rig = do
  value <- fixture (fixtures rig) "JobReportProgressCommand"
  detail <- fixture (fixtures rig) "JobProgress"
  Transport.receive
    (input rig)
    ( BusFrame
        (Channel.channelName Channel.JobReportProgress)
        Nothing
        (payload Channel.JobReportProgress value {jobReportProgressCommandJobId = jobId rig, jobReportProgressCommandResourceId = resourceId rig, jobReportProgressCommandProgress = Just detail})
        Nothing
    )

complete :: Rig -> MarkJobCompleteCommand -> IO ()
complete rig value =
  Transport.receive
    (input rig)
    ( BusFrame
        (Channel.channelName Channel.JobComplete)
        Nothing
        (payload Channel.JobComplete (JobCompleteCommandMarkJobCompleteCommand value))
        Nothing
    )

-- | The dispatcher's word that the job named was cancelled.
cancellation :: Rig -> JobId -> IO JobConclusion
cancellation rig identity = do
  value <- fixture (fixtures rig) "CancelledJobConclusion"
  pure (JobConclusionCancelledJobConclusion value {cancelledJobConclusionJobId = identity, cancelledJobConclusionResourceId = resourceId rig, cancelledJobConclusionCancelledBy = Just (cancelledJobConclusionRequester value)})

-- | The dispatcher's conclusion of an attempt at the followed job whose worker went silent.
swept :: Rig -> Integer -> Bool -> IO JobConclusion
swept rig attempt willRetry = do
  requester <- either (ioError . userError) pure (mkUserId "did:web:example.org:users:alice")
  dispatcher <- either (ioError . userError) pure (mkUserId "did:web:example.org:services:dispatcher")
  pure
    ( JobConclusionFailedJobConclusion
        FailedJobConclusion
          { failedJobConclusionUserId = Just dispatcher,
            failedJobConclusionJobId = jobId rig,
            failedJobConclusionJobType = JobTypeMark,
            failedJobConclusionResourceId = resourceId rig,
            failedJobConclusionOutcome = FailedJobConclusionOutcomeFailed,
            failedJobConclusionRequester = requester,
            failedJobConclusionAttempt = attempt,
            failedJobConclusionError = "worker presumed dead",
            failedJobConclusionFailureClass = FailureClassTransient,
            failedJobConclusionWillRetry = willRetry
          }
    )

concluded :: Rig -> JobConclusion -> IO ()
concluded rig value = Transport.receive (input rig) (BusFrame (Channel.channelName Channel.JobConclude) Nothing (payload Channel.JobConclude value) Nothing)

creationAnswer :: Rig -> BusFrame -> IO ()
creationAnswer rig frame =
  Transport.receive
    (input rig)
    ( BusFrame
        (Channel.channelName Channel.JobCreated)
        (busFrameCorrelationId frame)
        (payload Channel.JobCreated (JobCreatedResult (JobCreatedResultResponse (jobId rig))))
        Nothing
    )

bufferedCases :: Map.Map Text Value -> IO ()
bufferedCases samples = withRig samples $ \rig -> do
  atomically (writeTVar (holdCreate rig) True)
  operation <- markRun rig
  atomically (isEmptyTQueue (requests rig)) >>= require "constructing a delegation created a job"
  reports <- newTQueueIO
  consumer <- async (Running.withReports operation (\events -> Stream.mapM_ (atomically . writeTQueue reports) events))
  asked <- nextRequest rig (Channel.channelName Channel.JobCreate)
  progress rig
  setback <- swept rig 1 True
  let unread = case payload Channel.JobConclude setback of BusFramePayload fields -> BusFramePayload (KM.delete "willRetry" fields)
  Transport.receive (input rig) (BusFrame (Channel.channelName Channel.JobConclude) Nothing unread Nothing)
  concluded rig setback
  done <- markDone rig
  complete rig done
  Time.settle
  atomically (isEmptyTQueue reports) >>= require "a lifecycle frame escaped before the creation report"
  creationAnswer rig asked
  wait consumer >>= require "report consumption lost its terminal result" . (== done)
  notices <- atomically (flushTQueue reports)
  require
    "early frames were not released in order after creation"
    ( case notices of
        [JobEventCreated _, JobEventProgress _, JobEventRefused refused, JobEventFailed failure, JobEventComplete value] ->
          refused == JobEventRefusedData "job:conclude" "payload.willRetry" FrameRefusalReasonLacks && jobFailCommandAttempt failure == Just 1 && value == done
        _ -> False
    )
  twice <- try (Running.await operation) :: IO (Either Running.ConsumptionError MarkJobCompleteCommand)
  require "a delegated job could be created twice" (twice == Left Running.AlreadyConsumed)
  Time.advance (time rig) (3600 * 1000000000)
  atomically (isEmptyTQueue (requests rig)) >>= require "an ended delegation kept polling"

retryCases :: Map.Map Text Value -> IO ()
retryCases samples = withRig samples $ \rig -> do
  operation <- markRun rig
  notices <- newTQueueIO
  consumer <- async (Running.withReports operation (Stream.mapM_ (atomically . writeTQueue notices)))
  void (nextRequest rig (Channel.channelName Channel.JobCreate))
  atomically (readTQueue notices) >>= \notice -> require "creation was not the first report" (case notice of JobEventCreated _ -> True; _ -> False)
  atomically (writeTVar (holdStatus rig) True)
  Time.advance (time rig) ((Settings.jobSilenceMs Settings.protocolClientTiming) * 1000000)
  oldAsk <- nextRequest rig (Channel.channelName Channel.JobStatusRequested)
  failure <- fixture samples "JobFailCommand"
  Transport.receive
    (input rig)
    ( BusFrame
        (Channel.channelName Channel.JobFail)
        Nothing
        (payload Channel.JobFail failure {jobFailCommandJobId = jobId rig, jobFailCommandResourceId = resourceId rig, jobFailCommandWillRetry = Just True})
        Nothing
    )
  atomically (readTQueue notices) >>= \notice -> require "retryable failure ended the stream" (case notice of JobEventFailed _ -> True; _ -> False)
  failed <- failedJob rig
  Transport.receive
    (input rig)
    ( BusFrame
        (Channel.channelName Channel.JobStatusResult)
        (busFrameCorrelationId oldAsk)
        (payload Channel.JobStatusResult (JobStatusResult failed))
        Nothing
    )
  Time.advance (time rig) ((Settings.jobSilenceMs Settings.protocolClientTiming) * 1000000)
  atomically (isEmptyTQueue (requests rig)) >>= require "a failed attempt continued polling before another progress report"
  progress rig
  atomically (readTQueue notices) >>= \notice -> require "progress after a retry was lost" (case notice of JobEventProgress _ -> True; _ -> False)
  done <- markDone rig
  complete rig done
  wait consumer >>= require "a retry changed the completed job" . (== done)

statusCases :: Map.Map Text Value -> IO ()
statusCases samples = do
  let unsaid = JobStoredResultEmpty (MkJobStoredResultEmpty KM.empty)
      ended code message failureClass rig = Left (Report.JobError code (Just (jobId rig)) message failureClass Nothing)
      -- A completion learned from a status is the job's own, and says nothing the queue does not hold.
      finished rig =
        Right
          MarkJobCompleteCommand
            { markJobCompleteCommandUserId = Nothing,
              markJobCompleteCommandInstrument = Nothing,
              markJobCompleteCommandAttempt = Nothing,
              markJobCompleteCommandJobId = jobId rig,
              markJobCompleteCommandJobType = MarkJobCompleteCommandJobTypeMark,
              markJobCompleteCommandResourceId = resourceId rig,
              markJobCompleteCommandResult = Nothing
            }
      endings =
        [ (\rig -> completedJob rig JobTypeMark unsaid, finished),
          (cancelledJob, ended Code.JobCancelled Nothing Nothing),
          (failedJob, ended Code.JobFailed (Just "the worker gave up") (Just FailureClassDeterministic))
        ]
  forM_ endings $ \(queued, expected) -> withRig samples $ \rig -> do
    queued rig >>= atomically . writeTVar (statusValue rig)
    operation <- markRun rig
    worker <- async (try (Running.await operation) :: IO (Either Report.JobError MarkJobCompleteCommand))
    void (nextRequest rig (Channel.channelName Channel.JobCreate))
    Time.advance (time rig) ((Settings.jobSilenceMs Settings.protocolClientTiming) * 1000000)
    outcome <- wait worker
    require ("a status that is an end did not end the follower as it says: " ++ show outcome) (outcome == expected rig)
  forM_ [True, False] $ \wrongType -> withRig samples $ \rig -> do
    otherResult <- fixture samples "YieldJobDone"
    queued <- if wrongType then completedJob rig JobTypeYield unsaid else completedJob rig JobTypeMark (JobStoredResultJobResult (JobResultYieldJobDone otherResult))
    atomically (writeTVar (statusValue rig) queued)
    operation <- markRun rig
    worker <- async (try (Running.await operation) :: IO (Either TransportError MarkJobCompleteCommand))
    void (nextRequest rig (Channel.channelName Channel.JobCreate))
    Time.advance (time rig) ((Settings.jobSilenceMs Settings.protocolClientTiming) * 1000000)
    wait worker >>= require "another verb's status became this job's completion" . either ((== Code.TransportError) . transportErrorCode) (const False)

-- | A cancellation the dispatcher announces ends the follower of its job alone, with no status asked for.
announcedCancellationCase :: Map.Map Text Value -> IO ()
announcedCancellationCase samples = withRig samples $ \rig -> do
  operation <- markRun rig
  notices <- newTQueueIO
  worker <- async (try (Running.withReports operation (Stream.mapM_ (atomically . writeTQueue notices))) :: IO (Either Report.JobError MarkJobCompleteCommand))
  void (nextRequest rig (Channel.channelName Channel.JobCreate))
  another <- either (ioError . userError) pure (mkJobId "another-job")
  cancellation rig another >>= concluded rig
  progress rig
  cancellation rig (jobId rig) >>= concluded rig
  outcome <- wait worker
  require ("an announced cancellation did not end its job's follower: " ++ show outcome) (outcome == Left (Report.JobError Code.JobCancelled (Just (jobId rig)) Nothing Nothing Nothing))
  given <- atomically (flushTQueue notices)
  require "another job's cancellation was not passed over" (case given of [JobEventCreated _, JobEventProgress _] -> True; _ -> False)
  Time.advance (time rig) (Settings.jobSilenceMs Settings.protocolClientTiming * 1000000)
  atomically (isEmptyTQueue (requests rig)) >>= require "a job announced as cancelled was asked for its status"

-- | The conclusion of a job whose worker went silent is the job:fail it stands for: a setback says what a job:fail
-- names and nothing else, and one that is final ends the follower with its class.
sweptCase :: Map.Map Text Value -> IO ()
sweptCase samples = withRig samples $ \rig -> do
  operation <- markRun rig
  notices <- newTQueueIO
  worker <- async (try (Running.withReports operation (Stream.mapM_ (atomically . writeTQueue notices))) :: IO (Either Report.JobError MarkJobCompleteCommand))
  void (nextRequest rig (Channel.channelName Channel.JobCreate))
  atomically (readTQueue notices) >>= \notice -> require "creation was not the first report" (case notice of JobEventCreated _ -> True; _ -> False)
  swept rig 1 True >>= concluded rig
  setback <- atomically (readTQueue notices)
  require
    ("a swept attempt is not the job:fail it stands for: " ++ show setback)
    ( toJSON setback
        == object
          [ "kind" .= ("failed" :: Text),
            "data"
              .= object
                [ "_userId" .= ("did:web:example.org:services:dispatcher" :: Text),
                  "resourceId" .= resourceId rig,
                  "jobId" .= jobId rig,
                  "jobType" .= JobTypeMark,
                  "attempt" .= (1 :: Integer),
                  "error" .= ("worker presumed dead" :: Text),
                  "failureClass" .= FailureClassTransient,
                  "willRetry" .= True
                ]
          ]
    )
  Time.advance (time rig) (3 * Settings.jobSilenceMs Settings.protocolClientTiming * 1000000)
  atomically (isEmptyTQueue (requests rig)) >>= require "the attempt that died was asked about"
  swept rig 2 False >>= concluded rig
  outcome <- wait worker
  require ("a final sweep did not end the follower as the failure it is: " ++ show outcome) (outcome == Left (Report.JobError Code.JobFailed (Just (jobId rig)) (Just "worker presumed dead") (Just FailureClassTransient) Nothing))

stallCases :: Map.Map Text Value -> IO ()
stallCases samples = forM_ [False, True] $ \beforeCreation -> withRig samples $ \rig -> do
  atomically (writeTVar (holdCreate rig) beforeCreation)
  params <- fixture samples "GenerationJobParams"
  operation <- Yield.delegate (Client.yield (client rig)) params (Just 17)
  worker <- async (try (Running.await operation) :: IO (Either Report.JobError YieldJobCompleteCommand))
  void (nextRequest rig (Channel.channelName Channel.JobCreate))
  Time.advance (time rig) 16000000
  Time.advance (time rig) 1000000
  outcome <- wait worker
  require
    "a stalled generation lost its deadline or known job identity"
    ( either
        ( \problem ->
            Report.jobErrorCode problem == Code.JobStalled
              && Report.jobErrorDeadlineMs problem == Just 17
              && Report.jobErrorJobId problem == (if beforeCreation then Nothing else Just (jobId rig))
        )
        (const False)
        outcome
    )
  Time.settle
  if beforeCreation
    then atomically (isEmptyTQueue (requests rig)) >>= require "a stalled unanswered creation fabricated a cancellation id"
    else void (nextRequest rig (Channel.channelName Channel.JobCancelRequested))

defaultStallCase :: Map.Map Text Value -> IO ()
defaultStallCase samples = withRig samples $ \rig -> do
  params <- fixture samples "GenerationJobParams"
  let floorMs = Timing.generationStallFloorMs
  require "the floor case no longer has a sub-floor token budget" (floorMs > Timing.generationStallPerTokenMs)
  operation <- Yield.delegate (Client.yield (client rig)) params {generationJobParamsMaxTokens = Just 1} Nothing
  worker <- async (try (Running.await operation) :: IO (Either Report.JobError YieldJobCompleteCommand))
  void (nextRequest rig (Channel.channelName Channel.JobCreate))
  Time.advance (time rig) ((floorMs - 1) * 1000000)
  poll worker >>= require "default generation guard fired before its protocol floor" . maybe True (const False)
  progress rig
  Time.advance (time rig) ((floorMs - 1) * 1000000)
  poll worker >>= require "a progress frame did not restart the generation guard" . maybe True (const False)
  Time.advance (time rig) 1000000
  outcome <- wait worker
  require
    "default generation guard did not end at its restarted deadline"
    ( either
        (\problem -> Report.jobErrorCode problem == Code.JobStalled && Report.jobErrorDeadlineMs problem == Just (fromInteger floorMs))
        (const False)
        outcome
    )

-- | Answers a status ask with a refusal of the code given.
refuseStatus :: Rig -> BusFrame -> Maybe CommandErrorCode -> IO ()
refuseStatus rig ask code =
  Transport.receive
    (input rig)
    ( BusFrame
        (Channel.channelName Channel.JobStatusFailed)
        (busFrameCorrelationId ask)
        (payload Channel.JobStatusFailed (CommandError code "scripted refusal" Nothing))
        Nothing
    )

-- | A failed status ask is asked again at the next poll when the follow rule
-- names its code; any other ends the follower with it, and nothing cancels
-- the job.
followCases :: Map.Map Text Value -> IO ()
followCases samples = do
  withRig samples $ \rig -> do
    atomically (writeTVar (holdStatus rig) True)
    operation <- markRun rig
    worker <- async (Running.await operation)
    void (nextRequest rig (Channel.channelName Channel.JobCreate))
    Time.advance (time rig) ((Settings.jobSilenceMs Settings.protocolClientTiming) * 1000000)
    ask <- nextRequest rig (Channel.channelName Channel.JobStatusRequested)
    refuseStatus rig ask (Just CommandErrorCodePeerUnavailable)
    Time.settle
    poll worker >>= require "an ask the peer was not there for ended the follower" . maybe True (const False)
    Time.advance (time rig) ((Settings.jobStatusPollMs Settings.protocolClientTiming) * 1000000)
    void (nextRequest rig (Channel.channelName Channel.JobStatusRequested))
    done <- markDone rig
    complete rig done
    wait worker >>= require "a follower asked again lost its job's completion" . (== done)
  withRig samples $ \rig -> do
    atomically (writeTVar (holdStatus rig) True)
    operation <- markRun rig
    worker <- async (try (Running.await operation) :: IO (Either BusRequestError MarkJobCompleteCommand))
    void (nextRequest rig (Channel.channelName Channel.JobCreate))
    Time.advance (time rig) ((Settings.jobSilenceMs Settings.protocolClientTiming) * 1000000)
    ask <- nextRequest rig (Channel.channelName Channel.JobStatusRequested)
    refuseStatus rig ask Nothing
    outcome <- wait worker
    require
      "a refused ask did not end the follower with its code"
      ( either
          ( \problem ->
              busRequestErrorCode problem == Code.BusRequestRejected
                && requestFailureOf (toException problem) == Just (RequestFailureCodeBusRequest Code.BusRequestRejected)
                && Report.delegationFailureOf (toException problem) == Just (DelegationFailureCodeBusRequest Code.BusRequestRejected)
          )
          (const False)
          outcome
      )
    Time.advance (time rig) ((Settings.jobStatusPollMs Settings.protocolClientTiming) * 1000000)
    atomically (isEmptyTQueue (requests rig)) >>= require "a follower a refused ask ended cancelled its job or asked again"

disposalCases :: Map.Map Text Value -> IO ()
disposalCases samples = withRig samples $ \rig -> do
  atomically (writeTVar (holdCreate rig) True)
  operation <- markRun rig
  worker <- async (try (Running.await operation) :: IO (Either BusRequestError MarkJobCompleteCommand))
  void (nextRequest rig (Channel.channelName Channel.JobCreate))
  Client.dispose (client rig)
  wait worker >>= require "disposing a client left a follower waiting" . either ((== Code.BusRequestClosed) . busRequestErrorCode) (const False)

delegationCases :: Map.Map Text Value -> IO ()
delegationCases samples = do
  outcome <- timeout 15000000 (bufferedCases samples >> retryCases samples >> statusCases samples >> announcedCancellationCase samples >> sweptCase samples >> stallCases samples >> defaultStallCase samples >> followCases samples >> disposalCases samples)
  require "delegation lifecycle did not settle" (outcome == Just ())
  putStrLn "PASS lazy delegation, ordered early reports, retry recovery, status fallback, the dispatcher's conclusions, the follow rule, typed endings, stall cancellation and joined disposal"

-- Runs the clock table's jobFollower cases through the shared controlled-clock step runner.
followerClockCases :: FilePath -> Map.Map Text Value -> IO [ClientClockCasesSubject]
followerClockCases protocol samples = do
  table <- ProtocolData.clientClockCases protocol
  clockCasesFor table [ClientClockCasesSubjectJobFollower] $ \clock _ -> do
    rig <- newRig samples clock
    operation <- markRun rig
    worker <- async (Running.await operation)
    pure (Scenario (progress rig) (readTVarIO (statusCount rig)) (Client.dispose (client rig) >> void (waitCatch worker)))
