{-# LANGUAGE OverloadedStrings #-}

-- | The end of an attempt, said until it is answered (WORKER-CONTRACT L5, L6).
module Xynolog.Internal.Worker.Ending (End, Waits (..), newEnd, say, jobError, failed, released, failedAs, wordsOf, trySync) where

import Control.Concurrent.Async (race_)
import Control.Concurrent.STM
import Control.Exception (SomeAsyncException, SomeException, displayException, fromException, throwIO, try)
import Data.Text (Text)
import Data.Text qualified as Text
import OpenTelemetry.Context qualified as Context
import Xynolog.Channels (Operation (JobSettleOperation))
import Xynolog.ErrorCodes (BusRequestCode (..))
import Xynolog.Errors (BusRequestError (..), TransportError (..))
import Xynolog.Internal.Bus qualified as Bus
import Xynolog.Internal.Required (longestOf)
import Xynolog.Internal.RetryPolicy (asksAgainAfter)
import Xynolog.Internal.Telemetry (withContext)
import Xynolog.Types

-- | How an attempt ended, and the context every saying of it is sent in.
data End = End (TVar Saying) Context.Context

-- | What is said, and why what was said first is said no more: the queue
-- refused it.
data Saying = Saying
  { sayingCommand :: JobSettleCommand,
    sayingRefused :: Maybe SomeException
  }

data Waits = Waits
  { -- | How long one saying waits for its answer.
    waitsAnswerMs :: Integer,
    -- | How long after one that failed the end is said again.
    waitsAgainMs :: Integer
  }

newEnd :: JobSettleCommand -> Context.Context -> STM End
newEnd command context = flip End context <$> newTVar (Saying command Nothing)

-- | A text as a job's error, cut to the longest its schema allows.
jobError :: Text -> JobError
jobError text = JobError (maybe text (`Text.take` text) (longestOf "JobError"))

-- | An attempt ended for an error, and nothing more said of it.
failed :: JobId -> JobAttempt -> JobError -> FailedJobSettleCommand
failed identity held problem =
  FailedJobSettleCommand
    { failedJobSettleCommandUserId = Nothing,
      failedJobSettleCommandInstrument = Nothing,
      failedJobSettleCommandJobId = identity,
      failedJobSettleCommandAttempt = held,
      failedJobSettleCommandOutcome = FailedJobSettleCommandOutcomeFailed,
      failedJobSettleCommandError = problem,
      failedJobSettleCommandFailureClass = Nothing,
      failedJobSettleCommandCompletedUnits = Nothing,
      failedJobSettleCommandUnitCursors = Nothing
    }

-- | An attempt given back, and nothing said of what it reached.
released :: JobId -> JobAttempt -> ReleasedJobSettleCommand
released identity held =
  ReleasedJobSettleCommand
    { releasedJobSettleCommandUserId = Nothing,
      releasedJobSettleCommandInstrument = Nothing,
      releasedJobSettleCommandJobId = identity,
      releasedJobSettleCommandAttempt = held,
      releasedJobSettleCommandOutcome = ReleasedJobSettleCommandOutcomeReleased,
      releasedJobSettleCommandCompletedUnits = Nothing,
      releasedJobSettleCommandUnitCursors = Nothing
    }

failedAs :: BusRequestCode -> SomeException -> Bool
failedAs code problem = (busRequestErrorCode <$> fromException problem) == Just code

-- | The words of a request's failure.
wordsOf :: SomeException -> Text
wordsOf problem = case (fromException problem, fromException problem) of
  (Just refused, _) -> busRequestErrorMessage refused
  (_, Just refused) -> transportErrorMessage refused
  _ -> Text.pack (displayException problem)

-- | What an action gave or failed with. An asynchronous exception goes on.
trySync :: IO value -> IO (Either SomeException value)
trySync action =
  try action >>= \outcome -> case outcome of
    Left problem | Just (_ :: SomeAsyncException) <- fromException problem -> throwIO problem
    _ -> pure outcome

-- | The attempt of a refused end said once more, as a failure with an error
-- alone: its own where it had one, and otherwise the refusal's words.
withAnErrorAlone :: JobSettleCommand -> SomeException -> JobSettleCommand
withAnErrorAlone command refusal = JobSettleCommandFailedJobSettleCommand $ case command of
  JobSettleCommandCompletedJobSettleCommand end -> failed (completedJobSettleCommandJobId end) (completedJobSettleCommandAttempt end) theRefusals
  JobSettleCommandReleasedJobSettleCommand end -> failed (releasedJobSettleCommandJobId end) (releasedJobSettleCommandAttempt end) theRefusals
  JobSettleCommandFailedJobSettleCommand end ->
    let own = failedJobSettleCommandError end
     in failed (failedJobSettleCommandJobId end) (failedJobSettleCommandAttempt end) (if Text.null (jobErrorValue own) then theRefusals else own)
  where
    theRefusals = jobError (wordsOf refusal)

-- | Says the end until it is answered: what the queue answered, or why it
-- refused what was said first. 'Nothing' when it was not answered and is said
-- here no more: the client closed, or its worker is stopping, which says each
-- thing once more and no longer. What is said is kept in the end, which can be
-- said on from there.
--
-- An attempt of a job the queue does not have is over, and so is one whose
-- end was refused twice.
say :: Bus.Bus -> Bus.BusOptions -> Waits -> STM Bool -> End -> IO (Maybe (Either SomeException JobReply))
say wire clock waits stopping (End saying context) = withContext context saysIt
  where
    saysIt = do
      command <- sayingCommand <$> readTVarIO saying
      asked <- trySync (Bus.request wire JobSettleOperation command (Just (waitsAnswerMs waits)))
      case asked of
        Right answer -> do
          before <- sayingRefused <$> readTVarIO saying
          pure (Just (maybe (Right (jobSettleResultResponse answer)) Left before))
        Left problem
          | failedAs BusRequestClosed problem -> pure Nothing
          | asksAgainAfter problem -> do
              stops <- atomically stopping
              if stops
                then pure Nothing
                else do
                  now <- Bus.requestNow clock
                  race_
                    (Bus.requestWaitUntil clock (now + waitsAgainMs waits * 1000000))
                    (atomically (stopping >>= check))
                  saysIt
          | otherwise -> do
              before <- sayingRefused <$> readTVarIO saying
              case before of
                Just first -> pure (Just (Left first))
                Nothing
                  | failedAs BusRequestNotFound problem -> pure (Just (Left problem))
                  | otherwise -> do
                      atomically (writeTVar saying (Saying (withAnErrorAlone command problem) (Just problem)))
                      saysIt
