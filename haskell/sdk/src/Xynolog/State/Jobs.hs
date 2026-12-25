{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

-- | Every job the queue of a knowledge base has, or those of one of its
-- resources, whoever asked for them: the open ones, and each that ended, for
-- as long as the queue keeps it. It rests on the queue's word alone, the list
-- and the announcements (protocol/contract/JOBS.md § Following every job), and
-- starts no job and cancels none.
module Xynolog.State.Jobs (JobsStateUnit, newJobsStateUnit, state, dispose) where

import Control.Concurrent.Async (race_)
import Control.Concurrent.STM
import Control.Exception (SomeAsyncException, SomeException, finally, fromException, throwIO, try)
import Control.Monad (unless, when)
import Data.List (sortOn)
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Streaming.Prelude qualified as Stream
import Xynolog.Channels (Channel (JobAnnounce), channelName)
import Xynolog.Client qualified as Client
import Xynolog.Internal.Bus qualified as Bus
import Xynolog.Internal.Delegation (asksAgainAfter, metadataOf)
import Xynolog.Internal.Job qualified as Job
import Xynolog.Internal.StateTasks qualified as Tasks
import Xynolog.Internal.StateValue qualified as State
import Xynolog.Internal.Transport qualified as Transport
import Xynolog.Types

data JobsStateUnit = JobsStateUnit
  { tasks :: Tasks.Tasks,
    client :: Client.Client,
    followed :: Maybe ResourceId,
    shown :: State.StateValue JobsState,
    held :: TVar (Map.Map JobId Job),
    -- | The number of the listing begun last. An answer to any other is not read.
    begun :: TVar Integer,
    -- | Of the listing under way, each job it has given, or that was announced
    -- since it began.
    listing :: TVar (Maybe (Set.Set JobId))
  }

-- | How many jobs each page is asked for (protocol/contract/JOBS.md §
-- Following every job).
pageJobs :: Integer
pageJobs = 200

-- | Follows the jobs of one resource, or, given none, every job of the
-- knowledge base.
newJobsStateUnit :: Client.Client -> Maybe ResourceId -> IO JobsStateUnit
newJobsStateUnit following resource = do
  working <- Tasks.newTasks "jobs state unit is closed"
  unit <-
    atomically
      ( JobsStateUnit working following resource
          <$> State.newStateValue (JobsState {jobsStateJobs = [], jobsStateIsListed = False, jobsStateFailure = Nothing})
          <*> newTVar Map.empty
          <*> newTVar 0
          <*> newTVar Nothing
      )
  Tasks.tap working (Client.bus following) (\carried _ -> when (Transport.carriedChannel carried == channelName JobAnnounce) (hear unit (Bus.heard JobAnnounce carried)))
  Tasks.fork working (beginAtEachOpening unit)
  Tasks.fork working (runListings unit)
  pure unit

-- | The jobs, oldest first; whether they have been listed; and why the last
-- listing failed, until one succeeds.
state :: JobsStateUnit -> State.StateValue JobsState
state = shown

hear :: JobsStateUnit -> Bus.Heard JobAnnouncement -> STM ()
hear unit (Bus.Refused _) = begin unit
hear unit (Bus.Heard delivered) = unless (any ofAnother job) $ do
  modifyTVar' (listing unit) (fmap (Set.insert identity))
  before <- readTVar (held unit)
  let after = maybe (Map.delete identity) hold job before
  when (Map.lookup identity after /= Map.lookup identity before) $ do
    writeTVar (held unit) after
    present unit id
  where
    JobAnnouncement {jobAnnouncementJobId = identity, jobAnnouncementJob = job} = Bus.deliveredPayload delivered
    ofAnother one = any (/= jobParamsResourceId (paramsOf one)) (followed unit)

-- | Holds a job, unless the copy held is as late.
hold :: Job -> Map.Map JobId Job -> Map.Map JobId Job
hold job = Map.insertWith later (jobMetadataId (metadataOf job)) job
  where
    later new old = if revision old >= revision new then old else new
    revision = jobMetadataRevision . metadataOf

-- | Shows the jobs held, oldest first, and by id among equals: the queue's own
-- order, which compares both as text.
present :: JobsStateUnit -> (JobsState -> JobsState) -> STM ()
present unit change = do
  jobs <- sortOn ((\one -> (jobMetadataCreated one, jobMetadataId one)) . metadataOf) . Map.elems <$> readTVar (held unit)
  now <- State.current (shown unit)
  State.update (shown unit) (change now) {jobsStateJobs = jobs}

-- | Every opening is one to list at, the first among them: what was announced
-- before it, or while the stream was down, was not heard.
beginAtEachOpening :: JobsStateUnit -> IO ()
beginAtEachOpening unit =
  State.watch (Client.state (client unit)) $
    Stream.mapM_ (\connection -> when (connection == ConnectionStateOpen) (atomically (begin unit)))

-- | Begins a listing, giving up the one under way or the wait after one that
-- failed.
begin :: JobsStateUnit -> STM ()
begin unit = modifyTVar' (begun unit) (+ 1) >> writeTVar (listing unit) (Just Set.empty)

-- | Runs each listing begun until the next is.
runListings :: JobsStateUnit -> IO ()
runListings unit = after 0
  where
    after number = do
      next <- atomically (begunAfter number)
      race_ (atomically (begunAfter next)) (list unit next)
      after next
    begunAfter number = do
      latest <- readTVar (begun unit)
      check (latest /= number)
      pure latest

list :: JobsStateUnit -> Integer -> IO ()
list unit number = try (pagesFrom Nothing) >>= either failed pure
  where
    pagesFrom after = do
      page <- Job.list (Client.job (client unit)) (JobListRequest {jobListRequestResourceId = followed unit, jobListRequestAfter = after, jobListRequestLimit = pageJobs})
      next <- atomically $ do
        latest <- readTVar (begun unit)
        underWay <- readTVar (listing unit)
        case underWay of
          Just heardOf | latest == number -> takePage unit heardOf page >> pure (jobListResponseNext page)
          _ -> pure Nothing
      mapM_ (pagesFrom . Just) next
    failed (problem :: SomeException) = case fromException problem :: Maybe SomeAsyncException of
      Just _ -> throwIO problem
      Nothing -> do
        atomically $ whileLatest $ do
          writeTVar (listing unit) Nothing
          present unit (\now -> now {jobsStateFailure = Just problem})
        when (asksAgainAfter problem) $ do
          Job.awaitStatusPoll (Client.job (client unit))
          atomically (whileLatest (begin unit))
    whileLatest action = do
      latest <- readTVar (begun unit)
      when (latest == number) action

takePage :: JobsStateUnit -> Set.Set JobId -> JobListResponse -> STM ()
takePage unit heardBefore page = do
  current <- readTVar (held unit)
  let (heardOf, jobs) = foldl' given (heardBefore, current) (jobListResponseJobs page)
  case jobListResponseNext page of
    Just _ -> do
      writeTVar (listing unit) (Just heardOf)
      writeTVar (held unit) $! jobs
      present unit id
    Nothing -> do
      writeTVar (listing unit) Nothing
      writeTVar (held unit) $! Map.restrictKeys jobs heardOf
      present unit (\now -> now {jobsStateIsListed = True, jobsStateFailure = Nothing})
  where
    given (heardOf, jobs) job
      -- The queue let go of it since the page was read.
      | Set.member identity heardOf && Map.notMember identity jobs = (heardOf, jobs)
      | otherwise = (Set.insert identity heardOf, hold job jobs)
      where
        identity = jobMetadataId (metadataOf job)

paramsOf :: Job -> JobParams
paramsOf job = case job of
  JobJobPending one -> jobPendingParams one
  JobJobRunning one -> jobRunningParams one
  JobJobComplete one -> jobCompleteParams one
  JobJobFailed one -> jobFailedParams one
  JobJobCancelled one -> jobCancelledParams one

dispose :: JobsStateUnit -> IO ()
dispose unit = Tasks.dispose (tasks unit) `finally` atomically (State.complete (shown unit))
