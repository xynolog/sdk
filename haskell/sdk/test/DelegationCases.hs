{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module DelegationCases (delegationCases) where

import Control.Concurrent.Async (async, cancel, poll, wait)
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
    fixtures :: Map.Map Text Value
  }

-- | A fixture's metadata and params as those of the job of a type a rig follows.
followed :: JobId -> JobType -> JobMetadata -> JobMetadata
followed identity kind metadata = metadata {jobMetadataId = identity, jobMetadataType = kind}

about :: ResourceId -> JobParams -> JobParams
about resource params = params {jobParamsResourceId = resource}

-- | The followed job, of the type given, as the queue holds it running since a revision.
runningJob :: Rig -> JobType -> Integer -> IO Job
runningJob rig kind revision = do
  held <- fixture (fixtures rig) "JobRunning"
  pure (JobJobRunning held {jobRunningMetadata = (followed (jobId rig) kind (jobRunningMetadata held)) {jobMetadataRevision = revision}, jobRunningParams = about (resourceId rig) (jobRunningParams held)})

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
                kept <- readTVarIO statusHeld
                unless kept (readTVarIO current >>= answer Channel.JobStatusResult correlation . (\value -> JobStatusResult value))
              else
                if busFrameChannel frame == Channel.channelName Channel.JobCancelRequested
                  then do
                    value <- fixture samples (Channel.channelName Channel.JobCancelOk)
                    answer Channel.JobCancelOk correlation value
                  else ioError (userError ("unexpected follower request " ++ show frame))
        pure Nothing
      unexpected :: IO value
      unexpected = ioError (userError "unexpected content call in follower test")
      content =
        Content.ContentTransport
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
  pure (Rig owned source clock calls createHeld statusHeld current identity resource samples)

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

-- | The queue's announcement of the followed job as it now has it.
announced :: Rig -> Job -> IO ()
announced rig job =
  Transport.receive (input rig) $
    BusFrame (Channel.channelName Channel.JobAnnounce) Nothing (payload Channel.JobAnnounce (JobAnnouncement {jobAnnouncementUserId = Nothing, jobAnnouncementJobId = jobId rig, jobAnnouncementJob = Just job})) Nothing

-- | A frame on one of the job's channels that cannot be read, so may be the
-- job's: its follower asks for its status.
unread :: Rig -> IO ()
unread rig = do
  setback <- swept rig 1 True
  let lacking = case payload Channel.JobConclude setback of BusFramePayload fields -> BusFramePayload (KM.delete "willRetry" fields)
  Transport.receive (input rig) (BusFrame (Channel.channelName Channel.JobConclude) Nothing lacking Nothing)

-- | The stream drops and opens again before anything else runs.
reopen :: Rig -> IO ()
reopen rig = mapM_ (Transport.setState (input rig)) [Transport.ConnectionStateReconnecting, Transport.ConnectionStateConnecting, Transport.ConnectionStateOpen]

-- | That nothing more is asked, however long it is waited for.
asksNoMore :: Rig -> String -> IO ()
asksNoMore rig label = do
  Time.advance (time rig) (3600 * 1000000000)
  atomically (isEmptyTQueue (requests rig)) >>= require label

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
  unread rig
  swept rig 1 True >>= concluded rig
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
  asksNoMore rig "an ended delegation asked for its job's status"

-- | The job as the queue has it, announced or asked for, ends its follower as it says.
statusCases :: Map.Map Text Value -> IO ()
statusCases samples = do
  let unsaid = JobStoredResultEmpty (MkJobStoredResultEmpty KM.empty)
      ended code message failureClass rig = Left (Report.JobError code (jobId rig) message failureClass Nothing)
      -- A completion learned from the queue's copy is the job's own, and says nothing the queue does not hold.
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
      asked rig job = atomically (writeTVar (statusValue rig) job) >> unread rig
      told = [announced, asked]
  forM_ ((,) <$> told <*> endings) $ \(tell, (queued, expected)) -> withRig samples $ \rig -> do
    operation <- markRun rig
    worker <- async (try (Running.await operation) :: IO (Either Report.JobError MarkJobCompleteCommand))
    void (nextRequest rig (Channel.channelName Channel.JobCreate))
    queued rig >>= tell rig
    outcome <- wait worker
    require ("a copy of the job that is an end did not end the follower as it says: " ++ show outcome) (outcome == expected rig)
  forM_ ((,) <$> told <*> [True, False]) $ \(tell, wrongType) -> withRig samples $ \rig -> do
    otherResult <- fixture samples "YieldJobDone"
    queued <- if wrongType then completedJob rig JobTypeYield unsaid else completedJob rig JobTypeMark (JobStoredResultJobResult (JobResultYieldJobDone otherResult))
    operation <- markRun rig
    worker <- async (try (Running.await operation) :: IO (Either TransportError MarkJobCompleteCommand))
    void (nextRequest rig (Channel.channelName Channel.JobCreate))
    tell rig queued
    wait worker >>= require "another verb's job became this job's completion" . either ((== Code.TransportError) . transportErrorCode) (const False)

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
  require ("an announced cancellation did not end its job's follower: " ++ show outcome) (outcome == Left (Report.JobError Code.JobCancelled (jobId rig) Nothing Nothing Nothing))
  given <- atomically (flushTQueue notices)
  require "another job's cancellation was not passed over" (case given of [JobEventCreated _, JobEventProgress _] -> True; _ -> False)
  asksNoMore rig "a job announced as cancelled was asked for its status"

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
  swept rig 2 False >>= concluded rig
  outcome <- wait worker
  require ("a final sweep did not end the follower as the failure it is: " ++ show outcome) (outcome == Left (Report.JobError Code.JobFailed (jobId rig) (Just "worker presumed dead") (Just FailureClassTransient) Nothing))

-- | A generation that says nothing for its deadline is cancelled and ends as
-- stalled, though a frame was refused meanwhile and an ask is unanswered.
stallCase :: Map.Map Text Value -> IO ()
stallCase samples = withRig samples $ \rig -> do
  atomically (writeTVar (holdStatus rig) True)
  params <- fixture samples "GenerationJobParams"
  operation <- Yield.delegate (Client.yield (client rig)) params (Just 17)
  worker <- async (try (Running.await operation) :: IO (Either Report.JobError YieldJobCompleteCommand))
  void (nextRequest rig (Channel.channelName Channel.JobCreate))
  runningJob rig JobTypeYield 2 >>= announced rig
  Time.advance (time rig) 16000000
  unread rig
  void (nextRequest rig (Channel.channelName Channel.JobStatusRequested))
  poll worker >>= require "a generation was given up on before its deadline" . maybe True (const False)
  Time.advance (time rig) 1000000
  outcome <- wait worker
  require ("a stalled generation lost its deadline or job: " ++ show outcome) (outcome == Left (Report.JobError Code.JobStalled (jobId rig) Nothing Nothing (Just 17)))
  void (nextRequest rig (Channel.channelName Channel.JobCancelRequested))
  asksNoMore rig "a stalled generation was asked about again"

-- | A page that is read says nothing, and a scan's may take minutes: no
-- silence is a stall of a job for a text, and nobody cancels it. The completion
-- learned of then is that job's.
textCase :: Map.Map Text Value -> IO ()
textCase samples = withRig samples $ \rig -> do
  let params = AnchoredTextJobParams {anchoredTextJobParamsYields = AnchoredTextJobParamsYieldsAnchoredText, anchoredTextJobParamsMediaType = DerivedTextMediaTypeApplicationPdf, anchoredTextJobParamsReplaces = Nothing}
      added = AnchoredTextJobDone {anchoredTextJobDoneAnchoredText = AnchoredTextJobDoneAnchoredTextAdded, anchoredTextJobDoneContentChecksum = Just (Text.replicate 8 "9f86d081")}
  operation <- Yield.delegateAnchoredText (Client.yield (client rig)) (resourceId rig) params
  worker <- async (Running.await operation)
  void (nextRequest rig (Channel.channelName Channel.JobCreate))
  runningJob rig JobTypeYield 2 >>= announced rig
  asksNoMore rig "a job for a text that said nothing was asked about or cancelled"
  Time.advance (time rig) (3 * 3600 * 1000000000)
  poll worker >>= require "a job for a text that said nothing was given up on" . maybe True (const False)
  completed <- completedJob rig JobTypeYield (JobStoredResultJobResult (JobResultAnchoredTextJobDone added))
  announced rig $ case completed of
    JobJobComplete held -> JobJobComplete held {jobCompleteMetadata = (jobCompleteMetadata held) {jobMetadataRevision = 3}}
    other -> other
  learned <- wait worker
  require ("a job for a text did not complete with what became of it: " ++ show learned) (yieldJobCompleteCommandResult learned == Just (YieldJobResultAnchoredTextJobDone added))
  asksNoMore rig "a job for a text that is over was asked about"

defaultStallCase :: Map.Map Text Value -> IO ()
defaultStallCase samples = withRig samples $ \rig -> do
  params <- fixture samples "GenerationJobParams"
  let floorMs = Timing.generationStallFloorMs
  require "the floor case no longer has a sub-floor token budget" (floorMs > Timing.generationStallPerTokenMs)
  operation <- Yield.delegate (Client.yield (client rig)) params {generationJobParamsMaxTokens = Just 1} Nothing
  worker <- async (try (Running.await operation) :: IO (Either Report.JobError YieldJobCompleteCommand))
  void (nextRequest rig (Channel.channelName Channel.JobCreate))
  runningJob rig JobTypeYield 2 >>= announced rig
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

-- | An ask that failed with a code the follow rule does not name ends the
-- follower with it, and nothing cancels the job.
followCase :: Map.Map Text Value -> IO ()
followCase samples = withRig samples $ \rig -> do
  atomically (writeTVar (holdStatus rig) True)
  operation <- markRun rig
  worker <- async (try (Running.await operation) :: IO (Either BusRequestError MarkJobCompleteCommand))
  void (nextRequest rig (Channel.channelName Channel.JobCreate))
  unread rig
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
  asksNoMore rig "a follower a refused ask ended cancelled its job or asked again"

-- | A drop that is over before the follower runs again is asked about once. A
-- stream handed over with no drop is not, nor the first opening of one that was
-- down when the follower began.
reopenedCases :: Map.Map Text Value -> IO ()
reopenedCases samples = do
  withRig samples $ \rig -> do
    worker <- markRun rig >>= async . Running.await
    void (nextRequest rig (Channel.channelName Channel.JobCreate))
    Time.settle
    Transport.setState (input rig) Transport.ConnectionStateOpen
    asksNoMore rig "a stream handed over was taken for one that dropped"
    reopen rig
    void (nextRequest rig (Channel.channelName Channel.JobStatusRequested))
    asksNoMore rig "a drop was asked about twice"
    completedMark rig worker
  withRig samples $ \rig -> do
    atomically (writeTVar (holdCreate rig) True)
    worker <- markRun rig >>= async . Running.await
    created <- nextRequest rig (Channel.channelName Channel.JobCreate)
    unread rig
    reopen rig
    unread rig
    Time.settle
    atomically (isEmptyTQueue (requests rig)) >>= require "a job with no id yet was asked about"
    creationAnswer rig created
    void (nextRequest rig (Channel.channelName Channel.JobStatusRequested))
    asksNoMore rig "what came up before the job had its id was asked about twice"
    completedMark rig worker
  withRig samples $ \rig -> do
    Transport.setState (input rig) Transport.ConnectionStateReconnecting
    worker <- markRun rig >>= async . Running.await
    Time.settle
    mapM_ (Transport.setState (input rig)) [Transport.ConnectionStateConnecting, Transport.ConnectionStateOpen]
    void (nextRequest rig (Channel.channelName Channel.JobCreate))
    asksNoMore rig "a first opening was taken for one after a drop"
    reopen rig
    void (nextRequest rig (Channel.channelName Channel.JobStatusRequested))
    completedMark rig worker
  where
    completedMark rig worker = do
      done <- markDone rig
      complete rig done
      wait worker >>= require "a follower that asked lost its job's completion" . (== done)

-- | A follower let go of while an ask is unanswered, while one that failed waits
-- to be made again, or while its job runs, asks nothing more and leaves nothing
-- waiting for an instant.
letGoCases :: Map.Map Text Value -> IO ()
letGoCases samples = forM_ [asking, waiting, running] $ \reach -> withRig samples $ \rig -> do
  atomically (writeTVar (holdStatus rig) True)
  params <- fixture samples "GenerationJobParams"
  operation <- Yield.delegate (Client.yield (client rig)) params Nothing
  worker <- async (Running.await operation)
  void (nextRequest rig (Channel.channelName Channel.JobCreate))
  Time.settle
  reach rig
  Time.settle
  Time.awaited (time rig) >>= require "the follower to let go of waits for nothing" . (> 0)
  cancel worker
  Time.awaited (time rig) >>= require "a follower let go of still waits for an instant" . (== 0)
  unread rig
  reopen rig
  asksNoMore rig "a follower let go of asked for its job's status"
  where
    asking rig = unread rig >> void (nextRequest rig (Channel.channelName Channel.JobStatusRequested))
    waiting rig = do
      unread rig
      ask <- nextRequest rig (Channel.channelName Channel.JobStatusRequested)
      refuseStatus rig ask (Just CommandErrorCodePeerUnavailable)
    running rig = runningJob rig JobTypeYield 2 >>= announced rig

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
  outcome <- timeout 15000000 (bufferedCases samples >> statusCases samples >> announcedCancellationCase samples >> sweptCase samples >> stallCase samples >> textCase samples >> defaultStallCase samples >> followCase samples >> reopenedCases samples >> letGoCases samples >> disposalCases samples)
  require "delegation lifecycle did not settle" (outcome == Just ())
  putStrLn "PASS lazy delegation, ordered early reports, the queue's own copies, the dispatcher's conclusions, the follow rule, typed endings, stall cancellation, drops over at once, followers let go of and joined disposal"
