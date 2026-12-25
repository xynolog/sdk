{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Xynolog.Internal.Delegation
  ( Follower,
    Verb (..),
    newFollower,
    follow,
    run,
    dispose,
    JobError (..),
    DelegationFailure (..),
    delegationFailureOf,
    deriveStallDeadlineMs,
    metadataOf,
    asksAgainAfter,
  )
where

import Control.Concurrent.Async (race)
import Control.Concurrent.STM
import Control.Exception (Exception, SomeAsyncException, SomeException, bracket, finally, fromException, mask, throwIO, try)
import Control.Monad (forever, unless, void, when)
import Data.Either (isLeft)
import Data.Foldable (asum)
import Data.Maybe (fromMaybe)
import Data.Scientific (Scientific)
import Data.Text (Text)
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (attachContext, detachContext, getContext)
import OpenTelemetry.Context.ThreadLocal.Propagation (tracedWithAsync)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels hiding (JobComplete)
import Xynolog.Channels qualified as Channel
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (BusRequestError (..), TransportError (..), requestFailureOf)
import Xynolog.Internal.Bus qualified as Typed
import Xynolog.Internal.Generated.TimingSettings qualified as Timing
import Xynolog.Internal.Lifetime qualified as Lifetime
import Xynolog.Internal.RetryPolicy qualified as Retry
import Xynolog.Internal.Running qualified as Running
import Xynolog.Internal.Transport qualified as Local
import Xynolog.Timing qualified as Base
import Xynolog.Types

-- Native exception data retains absent failure words and an unknown job id.
data JobError = JobError
  { jobErrorCode :: Code.JobCode,
    jobErrorJobId :: Maybe JobId,
    jobErrorMessage :: Maybe Text,
    jobErrorFailureClass :: Maybe FailureClass,
    jobErrorDeadlineMs :: Maybe Scientific
  }
  deriving (Eq, Show)

instance Exception JobError

-- | Why a follower ended without its job's result: how the job ended, or why
-- a request of the follower failed. Each carries its code as a
-- 'DelegationFailureCode'.
data DelegationFailure
  = DelegationFailureJob JobError
  | DelegationFailureBusRequest BusRequestError
  | DelegationFailureTransport TransportError
  deriving (Eq, Show)

-- | The code a follower ended with when it ended without its job's result:
-- how the job ended, or why a request of the follower failed.
delegationFailureOf :: SomeException -> Maybe DelegationFailureCode
delegationFailureOf problem =
  asum
    [ DelegationFailureCodeJob . jobErrorCode <$> fromException problem,
      DelegationFailureCodeBusRequest . busRequestErrorCode <$> fromException problem,
      DelegationFailureCodeTransport . transportErrorCode <$> fromException problem
    ]

data Verb completion = Verb
  { heard :: JobCompleteCommand -> Maybe completion,
    learned :: JobComplete -> Maybe completion
  }

data Follower = Follower Bus.Bus Local.EventBus Bus.BusOptions Timing.Settings Lifetime.Lifetime

data FrameEvent = Advanced JobReportProgressCommand | Finished JobCompleteCommand | FailedAttempt JobFailCommand | CancelledJob JobId | Unreadable Bus.FrameRefusal

type Parent = Maybe Context.Context

data Event
  = CreatedAnswer (Either SomeException JobCreatedResult)
  | Frame Parent FrameEvent
  | Status Integer (Either SomeException Job)
  | Stalled Integer

deriveStallDeadlineMs :: Maybe Integer -> Integer
deriveStallDeadlineMs tokens =
  max
    Base.generationStallFloorMs
    (fromMaybe Base.generationStallAssumedTokensCount tokens * Base.generationStallPerTokenMs)

newFollower :: Bus.Bus -> Local.EventBus -> Bus.BusOptions -> Timing.Settings -> IO Follower
newFollower wire local clock timing = do
  when
    (Timing.jobSilenceMs timing < 0 || Timing.jobStatusPollMs timing <= 0)
    (ioError (userError "job following needs nonnegative silence and a positive polling interval"))
  Follower wire local clock timing <$> Lifetime.newLifetime "delegation is disposed"

run :: Follower -> IO value -> IO value
run (Follower _ _ _ _ lifetime) = Lifetime.run lifetime

dispose :: Follower -> IO ()
dispose (Follower _ _ _ _ lifetime) = Lifetime.close lifetime

withParent :: Parent -> IO value -> IO value
withParent parent = bracket (attachContext (fromMaybe Context.empty parent)) detachContext . const

-- | A refused frame as a delegation reports it: its channel, the member at
-- fault, and why.
refusedData :: FrameRefusal -> JobEventRefusedData
refusedData refusal = JobEventRefusedData (frameRefusalChannel refusal) (frameRefusalMember refusal) (frameRefusalReason refusal)

frameIdentity :: FrameEvent -> Maybe JobId
frameIdentity (Advanced value) = Just (jobReportProgressCommandJobId value)
frameIdentity (FailedAttempt value) = Just (jobFailCommandJobId value)
frameIdentity (CancelledJob identity) = Just identity
frameIdentity (Unreadable _) = Nothing
frameIdentity (Finished value) = Just $ case value of
  JobCompleteCommandMarkJobCompleteCommand completed -> markJobCompleteCommandJobId completed
  JobCompleteCommandYieldJobCompleteCommand completed -> yieldJobCompleteCommandJobId completed

receive :: TQueue Event -> Local.Carried -> Parent -> STM ()
receive events frame parent
  | name == channelName JobReportProgress = offer JobReportProgress Advanced
  | name == channelName Channel.JobComplete = offer Channel.JobComplete Finished
  | name == channelName JobFail = offer JobFail FailedAttempt
  | name == channelName JobConclude = offer JobConclude concluded
  | otherwise = pure ()
  where
    name = Local.carriedChannel frame
    offer channel make = writeTQueue events . Frame parent $! said make (Typed.heard channel frame)
    said make given = case given of
      Bus.Heard value -> make (Bus.deliveredPayload value)
      Bus.Refused refusal -> Unreadable refusal
    concluded conclusion = case conclusion of
      JobConclusionCancelledJobConclusion cancelled -> CancelledJob (cancelledJobConclusionJobId cancelled)
      -- A failed conclusion is a job:fail that states more, which reading it as one leaves behind.
      JobConclusionFailedJobConclusion _ -> said FailedAttempt (Typed.heardAs JobFail frame)

metadataOf :: Job -> JobMetadata
metadataOf job = case job of
  JobJobPending held -> jobPendingMetadata held
  JobJobRunning held -> jobRunningMetadata held
  JobJobComplete held -> jobCompleteMetadata held
  JobJobFailed held -> jobFailedMetadata held
  JobJobCancelled held -> jobCancelledMetadata held

-- | Whether the follow rule asks again after a request that failed so.
asksAgainAfter :: SomeException -> Bool
asksAgainAfter = Retry.retryable Retry.Follow Nothing Nothing False . requestFailureOf

-- | How the follower of a job ends once the job was cancelled, whether it
-- heard so or learned it from the job's status.
cancelledJob :: JobId -> JobError
cancelledJob identity = JobError Code.JobCancelled (Just identity) Nothing Nothing Nothing

follow ::
  Follower ->
  JobCreateCommand ->
  Verb completion ->
  Maybe Scientific ->
  IO (Running.Running (JobEvent completion) completion)
follow (Follower wire local clock timing lifetime) command verb stallMs = do
  when (maybe False (< 0) stallMs) (ioError (userError "negative generation stall deadline"))
  Running.newRunning $ \report -> Lifetime.run lifetime $ mask $ \restore -> do
    events <- newTQueueIO
    polls <- newTQueueIO
    pollPlan <- newTVarIO Nothing
    pollEpoch <- newTVarIO (0 :: Integer)
    asking <- newTVarIO False
    activeId <- newTVarIO Nothing
    began <- Bus.requestNow clock
    caller <- getContext
    activity <- newTVarIO (0 :: Integer, began, Just caller)
    let resetStall parent = do
          now <- Bus.requestNow clock
          atomically (modifyTVar' activity (\(generation, _, _) -> (generation + 1, now, parent)))
        silence parent identity = do
          now <- Bus.requestNow clock
          atomically $ do
            modifyTVar' pollEpoch (+ 1)
            writeTVar pollPlan (Just (identity, now + Timing.jobSilenceMs timing * 1000000, parent))
        stopPoll = atomically $ modifyTVar' pollEpoch (+ 1) >> writeTVar pollPlan Nothing
        creation = do
          result <- try (Bus.request wire JobCreateOperation command Nothing)
          atomically (writeTQueue events (CreatedAnswer result))
        pollTimer = forever $ do
          (generation, identity, due, parent) <- atomically $ do
            planned <- readTVar pollPlan
            case planned of
              Nothing -> retry
              Just (identity, due, parent) -> (,,,) <$> readTVar pollEpoch <*> pure identity <*> pure due <*> pure parent
          reached <- isLeft <$> race (Bus.requestWaitUntil clock due) (atomically (readTVar pollEpoch >>= check . (/= generation)))
          when reached $ do
            now <- Bus.requestNow clock
            atomically $ do
              current <- readTVar pollEpoch
              when (current == generation) $ do
                writeTVar pollPlan (Just (identity, now + Timing.jobStatusPollMs timing * 1000000, parent))
                busy <- readTVar asking
                unless busy $ do
                  writeTVar asking True
                  writeTQueue polls (generation, identity, parent)
        pollWorker = forever $ do
          (generation, identity, parent) <- atomically (readTQueue polls)
          let ask = do
                result <-
                  try
                    $ withParent parent
                    $ jobStatusResultResponse <$> Bus.request wire JobStatusRequestedOperation (JobStatusRequest identity) Nothing
                case result of
                  Left problem | Just (_ :: SomeAsyncException) <- fromException problem -> throwIO problem
                  _ -> atomically (writeTQueue events (Status generation result))
          ask `finally` atomically (writeTVar asking False)
        stallTimer threshold = do
          (generation, lastHeard, _) <- readTVarIO activity
          reached <-
            isLeft
              <$> race
                (Bus.requestWaitUntil clock (lastHeard + ceiling (threshold * 1000000)))
                (atomically (readTVar activity >>= check . (\(current, _, _) -> current /= generation)))
          if reached
            then do
              accepted <- atomically $ do
                (current, _, _) <- readTVar activity
                if current /= generation then pure False else writeTQueue events (Stalled generation) >> pure True
              when accepted (atomically (readTVar activity >>= check . (\(current, _, _) -> current /= generation)))
              stallTimer threshold
            else stallTimer threshold
        failure value =
          throwIO
            ( JobError
                Code.JobFailed
                (Just (jobFailCommandJobId value))
                (Just (jobFailCommandError value))
                (jobFailCommandFailureClass value)
                Nothing
            )
        complete result = case result of
          Nothing -> throwIO (TransportError Code.TransportError "job completion is not the delegated verb's" Nothing Nothing)
          Just value -> report (JobEventComplete value) >> pure (Just value)
        consume identity parent frame
          | maybe False (/= identity) (frameIdentity frame) = pure Nothing
          | otherwise = case frame of
              Unreadable refusal -> report (JobEventRefused (refusedData refusal)) >> pure Nothing
              Advanced value -> do
                mapM_ (report . JobEventProgress) (jobReportProgressCommandProgress value)
                silence parent identity
                resetStall parent
                pure Nothing
              Finished value -> complete (heard verb value)
              FailedAttempt value | jobFailCommandWillRetry value == Just True -> do
                report (JobEventFailed value)
                stopPoll
                resetStall parent
                pure Nothing
              FailedAttempt value -> failure value
              CancelledJob cancelled -> throwIO (cancelledJob cancelled)
        buffered identity held = case held of
          [] -> loop (Just identity) []
          (parent, value) : rest -> consume identity parent value >>= maybe (buffered identity rest) pure
        loop known held = do
          event <- atomically (readTQueue events)
          case event of
            CreatedAnswer (Left problem) -> throwIO problem
            CreatedAnswer (Right value) -> do
              let created = jobCreatedResultResponse value
                  identity = jobCreatedResultResponseJobId created
              atomically (writeTVar activeId (Just identity))
              report (JobEventCreated created)
              silence (Just caller) identity
              resetStall (Just caller)
              buffered identity (reverse held)
            Frame parent value -> case known of
              Nothing -> loop Nothing ((parent, value) : held)
              Just identity -> consume identity parent value >>= maybe (loop known []) pure
            Status generation answer -> do
              current <- readTVarIO pollEpoch
              if current /= generation
                then loop known held
                else case answer of
                  -- An ask that failed is asked again at the next poll only
                  -- when the follow rule names its code; any other ends the
                  -- follower with it, and the job is left to run.
                  Left problem
                    | asksAgainAfter problem -> loop known held
                    | otherwise -> throwIO problem
                  Right job
                    | Just identity <- known,
                      jobMetadataId (metadataOf job) /= identity ->
                        throwIO (TransportError Code.TransportError "job status names another job" Nothing Nothing)
                  Right job -> case job of
                    JobJobPending _ -> loop known held
                    JobJobRunning _ -> loop known held
                    JobJobComplete ended -> complete (learned verb ended) >>= maybe (loop known held) pure
                    JobJobFailed ended ->
                      throwIO
                        ( JobError
                            Code.JobFailed
                            (Just (jobMetadataId (jobFailedMetadata ended)))
                            (Just (jobFailedError ended))
                            (jobFailedFailureClass ended)
                            Nothing
                        )
                    JobJobCancelled ended -> throwIO (cancelledJob (jobMetadataId (jobCancelledMetadata ended)))
            Stalled generation -> do
              (current, _, parent) <- readTVarIO activity
              if current /= generation
                then loop known held
                else do
                  identity <- readTVarIO activeId
                  mapM_
                    ( \jobId -> void $ Lifetime.start lifetime $ withParent parent $ do
                        result <- try (Bus.request wire JobCancelRequestedOperation (JobCancelRequest {jobCancelRequestUserId = Nothing, jobCancelRequestJobId = jobId}) Nothing)
                        case result of
                          Left problem | Just (_ :: SomeAsyncException) <- fromException problem -> throwIO problem
                          _ -> pure ()
                    )
                    identity
                  throwIO (JobError Code.JobStalled identity Nothing Nothing stallMs)
    bracket (Local.tapLocal local (receive events)) id $ \_ ->
      tracedWithAsync (restore creation) $ \_ ->
        tracedWithAsync (restore pollTimer) $ \_ ->
          tracedWithAsync (restore pollWorker) $ \_ ->
            tracedWithAsync (restore (maybe (atomically retry) stallTimer stallMs)) $ \_ -> restore (loop Nothing [])
