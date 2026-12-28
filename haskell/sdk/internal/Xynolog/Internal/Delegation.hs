{-# LANGUAGE OverloadedStrings #-}

-- | Following a job from its creation to its end (protocol/contract/JOBS.md
-- § Following a job).
--
-- A follower gives the job, each time it learns of a change of it. It is told
-- how its job goes, and never asks because time has passed. It asks for the
-- job's status when it may have missed something: its stream opened again
-- after a drop, an announcement was refused, or the queue let go of the job.
-- It gives up on no job by itself, however long nothing is said of it: whoever
-- has it may be a person, who may need days for it.
module Xynolog.Internal.Delegation
  ( Follower,
    newFollower,
    asking,
    follow,
    run,
    dispose,
    JobError (..),
    DelegationFailure (..),
    delegationFailureOf,
  )
where

import Control.Concurrent.Async (Async, cancel, waitSTM)
import Control.Concurrent.STM
import Control.Exception (Exception, SomeException, bracket, fromException, throwIO)
import Control.Monad (when)
import Data.Foldable (asum)
import Data.Maybe (isNothing)
import Data.Text (Text)
import Xynolog.Channels (Channel (JobAnnounce), Operation (JobCreateOperation, JobStatusRequestedOperation), channelName)
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (BusRequestError (..), TransportError (..))
import Xynolog.Internal.Bus qualified as Bus
import Xynolog.Internal.FreshId (freshId)
import Xynolog.Internal.Generated.TimingSettings qualified as Timing
import Xynolog.Internal.JobDescription (metadataOf)
import Xynolog.Internal.Lifetime qualified as Lifetime
import Xynolog.Internal.RetryPolicy (asksAgainAfter)
import Xynolog.Internal.Running qualified as Running
import Xynolog.Internal.StateValue qualified as State
import Xynolog.Internal.Transport qualified as Local
import Xynolog.Internal.Worker.Ending (trySync)
import Xynolog.Types hiding (JobError)
import Xynolog.Types qualified as Types

-- | How a job ended without being done: it failed, with its last attempt's
-- error, or it was cancelled.
data JobError = JobError
  { jobErrorCode :: Code.JobCode,
    jobErrorJobId :: JobId,
    jobErrorMessage :: Text,
    jobErrorFailureClass :: Maybe FailureClass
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

data Follower = Follower Bus.Bus Local.EventBus Local.Transport Bus.BusOptions Timing.Settings Lifetime.Lifetime

newFollower :: Bus.Bus -> Local.EventBus -> Local.Transport -> Bus.BusOptions -> Timing.Settings -> IO Follower
newFollower wire local carrier clock timing = do
  when
    (Timing.jobAskAgainMs timing <= 0)
    (ioError (userError "job following needs a positive wait before it asks again"))
  Follower wire local carrier clock timing <$> Lifetime.newLifetime "the client closed while this was under way"

run :: Follower -> IO value -> IO value
run (Follower _ _ _ _ _ lifetime) = Lifetime.run lifetime

dispose :: Follower -> IO ()
dispose (Follower _ _ _ _ _ lifetime) = Lifetime.close lifetime

-- | The asking for a job, of somebody by name where one is given. Its key is
-- made here, a new one for each: asked twice, two jobs are.
asking :: JobDescription -> Maybe UserId -> IO JobCreateCommand
asking wanted askedOf = do
  key <- freshId
  pure
    JobCreateCommand
      { jobCreateCommandUserId = Nothing,
        jobCreateCommandKey = key,
        jobCreateCommandAskedOf = askedOf,
        jobCreateCommandJob = wanted
      }

data Step
  = Created (Either SomeException Job)
  | Connection ConnectionState
  | Said (Bus.Heard JobAnnouncement)
  | Status (Either SomeException Job)
  | AskAgain

data Following = Following
  { -- | The creation, until it is answered.
    creating :: Maybe (Async (Either SomeException Job)),
    -- | The job, and the revision of the last copy given of it.
    followed :: Maybe (JobId, Integer),
    -- | What was announced before the job had an id.
    heldBack :: [JobAnnouncement],
    -- | Whether the stream has been open since the follower began. The opening
    -- that the creation waited for follows no drop.
    hasOpened :: Bool,
    -- | Whether something has come up that no ask has been made for since.
    mayHaveMissed :: Bool,
    ask :: Maybe (Async (Either SomeException Job)),
    askAgain :: Maybe (Async ())
  }

-- | Asks for the job, and follows it: each copy of it later than the last
-- given is a report, the one it ended with last. A job that does not complete
-- ends the follower with a 'JobError', and a request of the follower that
-- fails, with the request's failure. The job is not cancelled then: the
-- follower is what ends.
follow :: Follower -> JobDescription -> Maybe UserId -> IO (Running.Running Job JobComplete)
follow (Follower wire local carrier clock timing lifetime) wanted askedOf = do
  command <- asking wanted askedOf
  Running.newRunning $ \report -> Lifetime.run lifetime $ do
    announcements <- newTQueueIO
    connections <- newTQueueIO
    -- It listens before it asks for the job: an announcement of the job can
    -- come beside the answer that names it.
    bracket (Local.tapLocal local (\carried _ -> when (Local.carriedChannel carried == channelName JobAnnounce) (writeTQueue announcements carried))) id $ \_ ->
      bracket (atomically (State.relay (Local.state carrier) (writeTQueue connections))) atomically $ \_ ->
        bracket (Lifetime.newLifetime "the follower has ended") Lifetime.close $ \tasks -> do
          creation <- Lifetime.start tasks (trySync (jobCreatedResultResponse <$> Bus.request wire JobCreateOperation command Nothing))
          let turn before = do
                now <- asks before
                step <- atomically (next now)
                (after, copies) <- taken now step
                given after copies

              asks now = case followed now of
                Just (identity, _) | mayHaveMissed now && isNothing (ask now) -> do
                  mapM_ cancel (askAgain now)
                  question <- Lifetime.start tasks (trySync (jobStatusResultResponse <$> Bus.request wire JobStatusRequestedOperation (JobStatusRequest identity) Nothing))
                  pure now {mayHaveMissed = False, ask = Just question, askAgain = Nothing}
                _ -> pure now

              next now =
                asum
                  ( [Created <$> waitSTM answer | Just answer <- [creating now]]
                      ++ [Connection <$> readTQueue connections]
                      ++ [Said . Bus.heard JobAnnounce <$> readTQueue announcements]
                      ++ [Status <$> waitSTM answer | Just answer <- [ask now]]
                      ++ [AskAgain <$ waitSTM timer | Just timer <- [askAgain now]]
                  )

              -- What a step changes, and the copies of the job it brings.
              taken now step = case step of
                Created answer -> do
                  job <- either throwIO pure answer
                  let identity = jobMetadataId (metadataOf job)
                      (missed, copies) = ofJob identity (reverse (heldBack now))
                  pure (now {creating = Nothing, followed = Just (identity, 0), heldBack = [], mayHaveMissed = mayHaveMissed now || missed}, job : copies)
                Connection ConnectionStateOpen -> pure (now {hasOpened = True, mayHaveMissed = mayHaveMissed now || hasOpened now}, [])
                Connection ConnectionStateClosed -> throwIO (BusRequestError Code.BusRequestClosed "The client closed while it was following a job" Nothing)
                Connection _ -> pure (now, [])
                Said (Bus.Refused _) -> pure (now {mayHaveMissed = True}, [])
                Said (Bus.Heard said) -> case followed now of
                  Nothing -> pure (now {heldBack = Bus.deliveredPayload said : heldBack now}, [])
                  Just (identity, _) ->
                    let (missed, copies) = ofJob identity [Bus.deliveredPayload said]
                     in pure (now {mayHaveMissed = mayHaveMissed now || missed}, copies)
                AskAgain -> pure (now {askAgain = Nothing, mayHaveMissed = True}, [])
                Status (Right job) -> pure (now {ask = Nothing}, [job])
                Status (Left problem)
                  | asksAgainAfter problem -> do
                      from <- Bus.requestNow clock
                      timer <- Lifetime.start tasks (Bus.requestWaitUntil clock (from + Timing.jobAskAgainMs timing * 1000000))
                      pure (now {ask = Nothing, askAgain = Just timer}, [])
                  | otherwise -> throwIO problem

              -- The copies of the job that were announced, and whether the
              -- queue let go of it: its status says so too, as the end.
              ofJob identity said =
                let ours = map jobAnnouncementJob (filter ((== identity) . jobAnnouncementJobId) said)
                 in (any isNothing ours, [job | Just job <- ours])

              given now copies = case (copies, followed now) of
                (job : rest, Just (identity, last')) -> do
                  let revision = jobMetadataRevision (metadataOf job)
                  if revision <= last'
                    then given now rest
                    else do
                      report job
                      case job of
                        JobJobComplete done -> pure done
                        JobJobFailed failed -> throwIO (JobError Code.JobFailed identity (Types.jobErrorValue (jobFailedError failed)) (jobFailedFailureClass failed))
                        JobJobCancelled _ -> throwIO (JobError Code.JobCancelled identity "The job was cancelled" Nothing)
                        _ -> given now {followed = Just (identity, revision)} rest
                _ -> turn now
          turn (Following (Just creation) Nothing [] False False Nothing Nothing)
