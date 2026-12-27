{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RankNTypes #-}

-- | A job a worker holds, from its claim until its attempt is over.
module Xynolog.Internal.Worker.Held
  ( HeldJob,
    SomeHeldJob (..),
    withHeldJob,
    Description (..),
    description,
    trace,
    accepted,
    cancelled,
    settled,
    progress,
    checkpoint,
    commit,
    complete,
    fail,
    release,
    letGoOf,
    giveBack,
    claimedJob,
  )
where

import Control.Concurrent.Async (race)
import Control.Concurrent.STM
import Control.Exception (throwIO)
import Control.Monad (unless, void, when)
import Data.Aeson (toJSON)
import Data.Aeson.KeyMap qualified as KM
import Data.Maybe (fromMaybe, isJust)
import Data.Text (Text)
import OpenTelemetry.Context.ThreadLocal (getContext)
import OpenTelemetry.Context.ThreadLocal.Propagation (propagateContext)
import Xynolog.Channels (Channel, Operation (MarkCommitOperation), Scope (Global), ScopeArg (NoScope), channelName)
import Xynolog.Channels qualified as Channel
import Xynolog.ErrorCodes (BusRequestCode (..))
import Xynolog.ErrorCodes qualified as Codes
import Xynolog.Errors (BusRequestError (..), TransportError (..), requestFailureOf)
import Xynolog.Internal.Bus qualified as Bus
import Xynolog.Internal.Generated.HeldJob
import Xynolog.Internal.JobDescription (claimedParams, filtered)
import Xynolog.Internal.RetryPolicy (asksAgainAfter)
import Xynolog.Internal.Telemetry (freshTrace, traceContext, withinTrace)
import Xynolog.Internal.Worker.Ending (failed, failedAs, jobError, released, trySync)
import Xynolog.Internal.Worker.Own (At (..), ClaimTiming (..), Holding (..), Outcome (..), Worker)
import Xynolog.Internal.Worker.Own qualified as Own
import Xynolog.JobFilter (jobMatchesFilter)
import Xynolog.Types
import Prelude hiding (fail)

-- | A job this worker holds, from its claim until its attempt is over, typed
-- by what its verb's jobs are completed with.
data HeldJob result = HeldJob
  { heldWorker :: Worker,
    heldHolding :: Holding,
    heldDescription :: Description result
  }

-- | A held job, as its verb's. A completion is its verb's, so the verb is
-- matched before 'complete' is called.
data SomeHeldJob = HeldMark (HeldJob MarkJobResult) | HeldYield (HeldJob YieldJobResult)

-- | A held job's params as its verb's schema reads them, with what the
-- dispatcher adds left out (WORKER-CONTRACT R3).
data Description result where
  MarkDescription :: MarkJobParams -> Description MarkJobResult
  YieldDescription :: YieldJobParams -> Description YieldJobResult

instance HasHeldJobRecord (HeldJob result) where heldJobRecord = holdingRecord . heldHolding

instance HasHeldJobRecord SomeHeldJob where heldJobRecord job = withHeldJob job heldJobRecord

-- | What every held job has, of a job of either verb.
withHeldJob :: SomeHeldJob -> (forall result. HeldJob result -> value) -> value
withHeldJob (HeldMark job) use = use job
withHeldJob (HeldYield job) use = use job

-- | The job's params, read once, as the job was claimed: whoever holds the
-- job reads them here and never decodes its params again.
description :: HeldJob result -> Description result
description = heldDescription

-- | The trace the job is run in: the one its reply arrived in, or, for a reply
-- that arrived in none, the one begun for the job as it was read
-- (WORKER-CONTRACT T1).
trace :: HeldJob result -> TraceCarrier
trace = holdingTrace . heldHolding

-- | Whether a filter of its worker's accepts it. The dispatcher hands out only
-- what one does, so a job none accepts is one the two disagree about.
accepted :: HeldJob result -> Bool
accepted job = any (`jobMatchesFilter` filtered (jobType job) (params job)) (Own.accepts (heldWorker job))

-- | Whether the work should stop: somebody asked for a stop, or the attempt is
-- over at the queue. The work stops where it can, and the worker says
-- 'release'.
cancelled :: HeldJob result -> STM Bool
cancelled = readTVar . holdingCancelled . heldHolding

-- | Whether the attempt has been ended here: completed, failed or released.
settled :: HeldJob result -> STM Bool
settled = Own.isSettled . heldHolding

alreadySettled :: HeldJob result -> Text -> TransportError
alreadySettled job saying =
  TransportError Codes.TransportError ("Job " <> jobIdValue (jobId job) <> " is already settled: it cannot say " <> saying) Nothing Nothing

closed :: Text -> BusRequestError
closed message = BusRequestError BusRequestClosed message Nothing

-- | The claims the job's messages go by: the client its worker is given to.
sayable :: HeldJob result -> Text -> STM At
sayable job saying = do
  over <- settled job
  when over (throwSTM (alreadySettled job saying))
  client <- Own.clientOf (heldWorker job)
  maybe (throwSTM (closed ("Job " <> jobIdValue (jobId job) <> " is held by a worker that no client has: it cannot say " <> saying))) pure client

activeAt :: HeldJob result -> At -> IO ()
activeAt job at = Own.stamp (atClock at) >>= atomically . Own.active (heldWorker job)

-- | Every message of a held job is sent in the job's trace, whatever trace the
-- code sending it runs in (WORKER-CONTRACT T1): in the active span when it is
-- one of the job's trace, else in the job's.
emit :: HeldJob result -> Channel 'Global payload -> payload -> IO ()
emit job channel payload = do
  at <- atomically (sayable job (channelName channel))
  activeAt job at
  withinTrace (trace job) (void (Bus.emit (atWire at) channel payload NoScope Nothing))

-- | Says how far the work is. Counts as activity.
progress :: HeldJob result -> JobProgress -> IO ()
progress job reached =
  emit
    job
    Channel.JobReportProgress
    JobReportProgressCommand
      { jobReportProgressCommandUserId = Nothing,
        jobReportProgressCommandJobId = jobId job,
        jobReportProgressCommandAttempt = attempt job,
        jobReportProgressCommandProgress = reached
      }

-- | Says what a later attempt resumes from: the units finished, and the
-- furthest each unit begun got, a finished unit's cursor where it ended.
-- Counts as activity.
checkpoint :: HeldJob result -> JobCheckpoint -> IO ()
checkpoint job reached =
  emit
    job
    Channel.JobCheckpoint
    JobCheckpointCommand
      { jobCheckpointCommandUserId = Nothing,
        jobCheckpointCommandJobId = jobId job,
        jobCheckpointCommandAttempt = attempt job,
        jobCheckpointCommandCompletedUnits = jobCheckpointCompletedUnits reached,
        jobCheckpointCommandUnitCursors = jobCheckpointUnitCursors reached
      }

-- | Commits annotations on a resource for the job, each recorded with the
-- instrument, and returns once the record says it holds them (WORKER-CONTRACT
-- A4, A5). Counts as activity. A batch the record has not answered for is sent
-- again, for up to twice 'claimOptionsMarkCommitTimeoutMs' from the call: an
-- annotation is recorded once, by its id. The record's refusal fails the
-- commit at once, with its reason. Any other failure is the last sending's
-- own, and the record may hold the batch in spite of it. A batch of no
-- annotations sends nothing.
--
-- A commit that waits for the record while the attempt is ended, or its worker
-- stops, fails then as 'BusRequestClosed'. One whose thread is cancelled is
-- abandoned. Neither sends anything more.
commit :: HeldJob result -> ResourceId -> [Annotation] -> Maybe [Instrument] -> IO ()
commit job resource annotations instrument = do
  at <- atomically (sayable job saying)
  unless (null annotations) $ do
    activeAt job at
    establishing <- propagateContext (withinTrace (trace job) (establish at (ended at) batch))
    outcome <- race (atomically (ended at >>= maybe retry pure)) establishing
    case outcome of
      Left what -> throwIO (closed (what <> " while " <> saying <> " of job " <> jobIdValue (jobId job) <> " waited for the record"))
      Right () -> pure ()
  where
    saying = channelName Channel.MarkCommit
    ended at = do
      over <- settled job
      stopped <- readTVar (atOver at)
      pure (if over then Just "The attempt was ended" else if stopped then Just "The worker stopped" else Nothing)
    batch =
      MarkCommitCommand
        { markCommitCommandUserId = Nothing,
          markCommitCommandInstrument = instrument,
          markCommitCommandJobId = Just (jobId job),
          markCommitCommandAttempt = Just (attempt job),
          markCommitCommandResourceId = resource,
          markCommitCommandAnnotations = annotations
        }

-- | Sends a batch until the record answers for it, or the commit's time is
-- spent (WORKER-CONTRACT A5). A commit that is over fails as its last sending
-- did.
establish :: At -> STM (Maybe ended) -> MarkCommitCommand -> IO ()
establish at ended batch = do
  called <- Bus.requestNow clock
  sending called (called + 2 * each) False False
  where
    clock = atClock at
    each = commitAnswerMs (atTiming at) * 1000000
    sending began ends timedOut unread = do
      -- A commit that is over sends nothing more: its caller is being told.
      atomically (ended >>= check . not . isJust)
      let within = min each (ends - began)
      outcome <- trySync (Bus.request (atWire at) MarkCommitOperation batch (Just ((within + 999999) `div` 1000000)))
      case outcome of
        Right _ -> pure ()
        Left problem
          | failedAs BusRequestTimeout problem ->
              if timedOut || within < each then throwIO problem else again 0 True unread
          | asksAgainAfter problem -> again (commitAgainMs (atTiming at)) timedOut unread
          | requestFailureOf problem == Just (RequestFailureCodeTransport Codes.TransportError) && not unread -> again (commitAgainMs (atTiming at)) timedOut True
          | otherwise -> throwIO problem
          where
            again pauseMs nowTimedOut nowUnread = do
              due <- (+ pauseMs * 1000000) <$> Bus.requestNow clock
              beginningAt due
              Bus.requestWaitUntil clock due
              -- The wait can end late.
              begins <- Bus.requestNow clock
              beginningAt begins
              sending begins ends nowTimedOut nowUnread
            beginningAt moment = when (moment >= ends) (throwIO problem)

-- | Ends the attempt: the job is done, with what its verb's jobs report. The
-- queue's answer.
complete :: HeldJob result -> result -> Maybe [Instrument] -> IO JobReply
complete job result instrument =
  end job $
    JobSettleCommandCompletedJobSettleCommand
      CompletedJobSettleCommand
        { completedJobSettleCommandUserId = Nothing,
          completedJobSettleCommandInstrument = instrument,
          completedJobSettleCommandJobId = jobId job,
          completedJobSettleCommandAttempt = attempt job,
          completedJobSettleCommandOutcome = CompletedJobSettleCommandOutcomeCompleted,
          completedJobSettleCommandResult = Just made
        }
  where
    made = case heldDescription job of
      MarkDescription _ -> case result of
        MarkJobResultMarkJobDone done -> JobResultMarkJobDone done
        MarkJobResultJobDeclined declined -> JobResultJobDeclined declined
      YieldDescription _ -> case result of
        YieldJobResultYieldJobDone done -> JobResultYieldJobDone done
        YieldJobResultAnchoredTextJobDone done -> JobResultAnchoredTextJobDone done
        YieldJobResultJobDeclined declined -> JobResultJobDeclined declined

-- | Ends the attempt: it could not be done, for the error, and for the class
-- of the failure where that is known. An error longer than a job's may be is
-- cut to its longest. The queue decides whether the job is tried again, and
-- its answer shows it.
fail :: HeldJob result -> Text -> Maybe JobFailure -> Maybe [Instrument] -> IO JobReply
fail job problem failure instrument =
  end job $
    JobSettleCommandFailedJobSettleCommand
      (failed (jobId job) (attempt job) (jobError problem))
        { failedJobSettleCommandInstrument = instrument,
          failedJobSettleCommandFailureClass = failure >>= jobFailureFailureClass,
          failedJobSettleCommandCompletedUnits = failure >>= jobFailureCompletedUnits,
          failedJobSettleCommandUnitCursors = failure >>= jobFailureUnitCursors
        }

-- | Ends the attempt: lets go of the job, once the work has stopped, with what
-- it reached: the units it finished, and the furthest each unit begun got, a
-- finished unit's cursor where it ended. The job is cancelled when a stop was
-- asked for, and otherwise waits for somebody again, with no retry spent.
release :: HeldJob result -> Maybe JobReached -> Maybe [Instrument] -> IO JobReply
release job reached instrument =
  end job $
    JobSettleCommandReleasedJobSettleCommand
      (released (jobId job) (attempt job))
        { releasedJobSettleCommandInstrument = instrument,
          releasedJobSettleCommandCompletedUnits = reached >>= jobReachedCompletedUnits,
          releasedJobSettleCommandUnitCursors = reached >>= jobReachedUnitCursors
        }

-- | Ends the attempt once. The worker's claims say it until it is answered, so
-- a caller that waits no longer takes nothing back. It is said in the active
-- span when it is one of the job's trace, else in the job's.
end :: HeldJob result -> JobSettleCommand -> IO JobReply
end job command = do
  context <- withinTrace (trace job) getContext
  outcome <- atomically $ do
    given <- Own.settle holding command context
    case given of
      Nothing -> throwSTM (alreadySettled job (channelName Channel.JobSettle))
      Just outcome -> do
        client <- Own.clientOf worker
        when (null client) (Own.letGo holding)
        Own.tellGiven worker
        pure outcome
  ended <- atomically (readTMVar outcome)
  case ended of
    Answered answer -> either throwIO pure answer
    LeftToTheNext ->
      throwIO (closed ("The client closed before the end of job " <> jobIdValue (jobId job) <> " was answered: the next one its worker is given to says it"))
  where
    holding = heldHolding job
    worker = heldWorker job

-- | Ends the attempt of a job its code goes on from without having ended it,
-- as @failed@ and of no class: code that lets go of its job has not done it,
-- and the job's budget says whether it is tried again.
letGoOf :: SomeHeldJob -> STM ()
letGoOf some = withHeldJob some $ \job ->
  Own.endUnasked (heldWorker job) (heldHolding job) (JobSettleCommandFailedJobSettleCommand (failed (jobId job) (attempt job) (jobError "The worker let go of the job without settling it")))

-- | Gives back the attempt of a job, unless it was ended before.
giveBack :: SomeHeldJob -> STM ()
giveBack some = withHeldJob some (\job -> Own.giveBack (heldWorker job) (heldHolding job))

-- | The attempt a claim was answered with, in the trace the answer arrived in,
-- or, when it arrived in none, one of its own, begun here (WORKER-CONTRACT
-- T1); and the job, for its code. No job where the params are not its job
-- type's: the attempt is ended here, and never run (R3). Params that are wrong
-- are wrong at every attempt.
claimedJob :: Worker -> JobClaimReply -> Maybe TraceCarrier -> IO (Holding, Maybe SomeHeldJob)
claimedJob worker (JobClaimReply running context) arrivedIn = do
  begun <- maybe freshTrace pure arrivedIn
  atomically $ do
    holding <-
      Holding record begun
        <$> newTVar (jobMetadataRevision metadata)
        <*> newTVar (isJust (jobRunningCancelRequested running))
        <*> newTVar Nothing
        <*> newTVar False
    let held :: (HeldJob result -> SomeHeldJob) -> Description result -> Maybe SomeHeldJob
        held make = Just . make . HeldJob worker holding
        notIts problem = do
          let wrong = (failed (jobMetadataId metadata) (jobRunningAttempt running) (jobError problem)) {failedJobSettleCommandFailureClass = Just FailureClassDeterministic}
          _ <- Own.settle holding (JobSettleCommandFailedJobSettleCommand wrong) (traceContext begun)
          pure Nothing
    (,) holding <$> case kind of
      JobTypeMark -> either notIts (pure . held HeldMark . MarkDescription) (claimedParams kind sent)
      JobTypeYield -> either notIts (pure . held HeldYield . YieldDescription) (claimedParams kind sent)
  where
    metadata = jobRunningMetadata running
    kind = jobMetadataType metadata
    asked = jobRunningParams running
    -- What a yield job is to make its resource from stands beside the job, and
    -- is held with the rest of its params (R1).
    sent = maybe asked (\made -> asked {jobParamsAdditionalProperties = KM.insert "context" (toJSON made) (jobParamsAdditionalProperties asked)}) context
    record =
      HeldJobRecord
        { heldJobRecordJobId = jobMetadataId metadata,
          heldJobRecordJobType = kind,
          heldJobRecordResourceId = jobParamsResourceId asked,
          heldJobRecordParams = sent,
          heldJobRecordAttempt = jobRunningAttempt running,
          -- Both appear on the metadata once an attempt has said it reached
          -- something. Absent, each is none.
          heldJobRecordCompletedUnits = fromMaybe [] (jobMetadataCompletedUnits metadata),
          heldJobRecordUnitCursors = fromMaybe KM.empty (jobMetadataUnitCursors metadata),
          heldJobRecordRetryCount = jobMetadataRetryCount metadata,
          heldJobRecordMaxRetries = jobMetadataMaxRetries metadata
        }
