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

import Control.Applicative ((<|>))
import Control.Concurrent.Async (race, race_)
import Control.Concurrent.STM
import Control.Exception (Exception, SomeAsyncException, SomeException, bracket, fromException, throwIO, try)
import Control.Monad (forM_, forever, void, when)
import Data.Either (isLeft)
import Data.Foldable (asum)
import Data.Maybe (fromMaybe, isJust, isNothing)
import Data.Scientific (Scientific)
import Data.Text (Text)
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (attachContext, detachContext, getContext)
import OpenTelemetry.Context.ThreadLocal.Propagation (tracedWithAsync)
import Streaming.Prelude qualified as Stream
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
import Xynolog.Internal.StateValue qualified as State
import Xynolog.Internal.Transport qualified as Local
import Xynolog.Timing qualified as Base
import Xynolog.Types

-- Native exception data retains absent failure words.
data JobError = JobError
  { jobErrorCode :: Code.JobCode,
    jobErrorJobId :: JobId,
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

data Follower = Follower Bus.Bus Local.EventBus Local.Transport Bus.BusOptions Timing.Settings Lifetime.Lifetime

data FrameEvent = Advanced JobReportProgressCommand | Finished JobCompleteCommand | FailedAttempt JobFailCommand | CancelledJob JobId | Announced JobAnnouncement | Unreadable Bus.FrameRefusal

type Parent = Maybe Context.Context

data Event
  = Frame Parent FrameEvent
  | Status Parent (Either SomeException Job)
  | -- | The instant the job was given up on at.
    Stalled Integer

deriveStallDeadlineMs :: Maybe Integer -> Integer
deriveStallDeadlineMs tokens =
  max
    Base.generationStallFloorMs
    (fromMaybe Base.generationStallAssumedTokensCount tokens * Base.generationStallPerTokenMs)

newFollower :: Bus.Bus -> Local.EventBus -> Local.Transport -> Bus.BusOptions -> Timing.Settings -> IO Follower
newFollower wire local carrier clock timing = do
  when
    (Timing.jobAskAgainMs timing <= 0)
    (ioError (userError "job following needs a positive wait before it asks again"))
  Follower wire local carrier clock timing <$> Lifetime.newLifetime "delegation is disposed"

run :: Follower -> IO value -> IO value
run (Follower _ _ _ _ _ lifetime) = Lifetime.run lifetime

dispose :: Follower -> IO ()
dispose (Follower _ _ _ _ _ lifetime) = Lifetime.close lifetime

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
frameIdentity (Announced value) = Just (jobAnnouncementJobId value)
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
  | name == channelName JobAnnounce = offer JobAnnounce Announced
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
-- heard so or learned it from the job as the queue has it.
cancelledJob :: JobId -> JobError
cancelledJob identity = JobError Code.JobCancelled identity Nothing Nothing Nothing

follow ::
  Follower ->
  JobCreateCommand ->
  Verb completion ->
  Maybe Scientific ->
  IO (Running.Running (JobEvent completion) completion)
follow (Follower wire local carrier clock timing lifetime) command verb stallMs = do
  when (maybe False (< 0) stallMs) (ioError (userError "negative generation stall deadline"))
  Running.newRunning $ \report -> Lifetime.run lifetime $ do
    events <- newTQueueIO
    -- While the follower may have missed something of its job: the trace to ask
    -- for the job's status in.
    missed <- newTVarIO (Nothing :: Maybe Parent)
    -- Whether an ask is out whose answer the follower has not taken.
    asking <- newTVarIO False
    -- While the job runs: when it is given up on unless it says something
    -- first, and the trace to cancel it in.
    stallsAt <- newTVarIO (Nothing :: Maybe (Integer, Parent))
    -- The revision of the latest copy of the job taken, announced or asked for.
    latest <- newTVarIO Nothing
    caller <- getContext
    let ask parent = atomically (writeTVar missed (Just parent))
        runs parent = forM_ stallMs $ \threshold -> do
          now <- Bus.requestNow clock
          atomically (writeTVar stallsAt (Just (now + ceiling (threshold * 1000000), parent)))
        waits = atomically (writeTVar stallsAt Nothing)
        -- Asks at each opening of the stream after a drop, and not at a first
        -- one, which job:create waits for: nothing was said of the job before
        -- it.
        askAtReopenings =
          Stream.foldM_
            ( \wasOpen connection -> do
                let isOpen = connection == ConnectionStateOpen
                when (wasOpen && isOpen) (ask (Just caller))
                pure (wasOpen || isOpen)
            )
            (pure False)
            pure
        askWhenMissed identity = forever $ do
          parent <- atomically $ do
            readTVar asking >>= check . not
            parent <- readTVar missed >>= maybe retry pure
            writeTVar missed Nothing
            writeTVar asking True
            pure parent
          result <-
            try
              $ withParent parent
              $ jobStatusResultResponse <$> Bus.request wire JobStatusRequestedOperation (JobStatusRequest identity) Nothing
          case result of
            Left problem
              | Just (_ :: SomeAsyncException) <- fromException problem -> throwIO problem
              | asksAgainAfter problem -> do
                  failed <- Bus.requestNow clock
                  race_
                    (Bus.requestWaitUntil clock (failed + Timing.jobAskAgainMs timing * 1000000))
                    (atomically (readTVar missed >>= check . isJust))
                  atomically (modifyTVar' missed (<|> Just parent) >> writeTVar asking False)
            _ -> atomically (writeTQueue events (Status parent result))
        stallTimer = forever $ do
          (due, _) <- atomically (readTVar stallsAt >>= maybe retry pure)
          let moved = atomically (readTVar stallsAt >>= check . (/= Just due) . fmap fst)
          reached <- isLeft <$> race (Bus.requestWaitUntil clock due) moved
          when reached (atomically (writeTQueue events (Stalled due)) >> moved)
        complete result = case result of
          Nothing -> throwIO (TransportError Code.TransportError "job completion is not the delegated verb's" Nothing Nothing)
          Just value -> report (JobEventComplete value) >> pure (Just value)
        loop identity = atomically (readTQueue events) >>= consume identity >>= maybe (loop identity) pure
        consumeEach identity held = case held of
          [] -> pure Nothing
          event : rest -> consume identity event >>= maybe (consumeEach identity rest) (pure . Just)
        consume identity event = case event of
          Frame _ frame | maybe False (/= identity) (frameIdentity frame) -> pure Nothing
          Frame parent frame -> case frame of
            Unreadable refusal -> do
              report (JobEventRefused (refusedData refusal))
              ask parent
              pure Nothing
            Advanced value -> do
              mapM_ (report . JobEventProgress) (jobReportProgressCommandProgress value)
              -- One heard while the job waits may be of an attempt that is
              -- over: the channels have no order between them.
              running <- isJust <$> readTVarIO stallsAt
              when running (runs parent)
              pure Nothing
            Finished value -> complete (heard verb value)
            FailedAttempt value | jobFailCommandWillRetry value == Just True -> do
              report (JobEventFailed value)
              waits
              pure Nothing
            FailedAttempt value ->
              throwIO
                ( JobError
                    Code.JobFailed
                    (jobFailCommandJobId value)
                    (Just (jobFailCommandError value))
                    (jobFailCommandFailureClass value)
                    Nothing
                )
            CancelledJob cancelled -> throwIO (cancelledJob cancelled)
            -- With no job, the queue let go of it, which its status says too,
            -- as the end.
            Announced said -> maybe (Nothing <$ ask parent) (given identity parent) (jobAnnouncementJob said)
          -- A failure the follow rule does not name ends the follower with it,
          -- and the job is left to run.
          Status _ (Left problem) -> throwIO problem
          Status parent (Right job) -> do
            ended <- given identity parent job
            when (isNothing ended) (atomically (writeTVar asking False))
            pure ended
          Stalled due -> do
            current <- readTVarIO stallsAt
            case current of
              Just (still, parent) | still == due -> do
                void $ Lifetime.start lifetime $ withParent parent $ do
                  result <- try (Bus.request wire JobCancelRequestedOperation (JobCancelRequest {jobCancelRequestUserId = Nothing, jobCancelRequestJobId = identity}) Nothing)
                  case result of
                    Left problem | Just (_ :: SomeAsyncException) <- fromException problem -> throwIO problem
                    _ -> pure ()
                throwIO (JobError Code.JobStalled identity Nothing Nothing stallMs)
              _ -> pure Nothing
        -- The job as the queue has it, announced or asked for. A copy no later
        -- than the latest taken changes nothing.
        given identity parent job = do
          let metadata = metadataOf job
              revision = Just (jobMetadataRevision metadata)
          when (jobMetadataId metadata /= identity) (throwIO (TransportError Code.TransportError "the queue's copy of the job is another job's" Nothing Nothing))
          before <- readTVarIO latest
          if revision <= before
            then pure Nothing
            else do
              atomically (writeTVar latest revision)
              case job of
                JobJobPending _ -> Nothing <$ waits
                JobJobRunning _ -> Nothing <$ runs parent
                JobJobComplete ended -> complete (learned verb ended)
                JobJobFailed ended -> throwIO (JobError Code.JobFailed identity (Just (jobFailedError ended)) (jobFailedFailureClass ended) Nothing)
                JobJobCancelled _ -> throwIO (cancelledJob identity)
    bracket (Local.tapLocal local (receive events)) id $ \_ ->
      State.watch (Local.state carrier) $ \connections ->
        tracedWithAsync (askAtReopenings connections) $ \_ -> do
          created <- jobCreatedResultResponse <$> Bus.request wire JobCreateOperation command Nothing
          let identity = jobCreatedResultResponseJobId created
          report (JobEventCreated created)
          -- What came before the id is taken whole first, so that all of it is
          -- asked about once, and none of it once the job has ended.
          ended <- atomically (flushTQueue events) >>= consumeEach identity
          case ended of
            Just value -> pure value
            Nothing ->
              tracedWithAsync (askWhenMissed identity) $ \_ ->
                tracedWithAsync stallTimer $ \_ -> loop identity
