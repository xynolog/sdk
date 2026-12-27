-- | A worker, which is its program's and outlives a client: what it takes, the
-- engine it does it with, and the job it has in hand.
--
-- The job in hand is the worker's, and not its client's. A client can close
-- while the worker's code is busy with the job, or before the end of its
-- attempt is answered. The next client the worker is given to says that end,
-- before the worker claims again.
module Xynolog.Internal.Worker.Own
  ( Worker,
    newWorker,
    workerId,
    accepts,
    engine,
    limits,
    setLimits,
    At (..),
    ClaimTiming (..),
    Told (..),
    sameAt,
    Holding (..),
    Outcome (..),
    Moment,
    stamp,
    attach,
    detach,
    clientOf,
    inHand,
    hold,
    finished,
    active,
    heard,
    stallOf,
    vitalsOf,
    listed,
    tellGiven,
    awaitGiven,
    isSettled,
    endOf,
    settle,
    endUnasked,
    giveBack,
    letGo,
    answered,
    signal,
    stands,
    isOf,
  )
where

import Control.Concurrent.STM
import Control.Exception (SomeException)
import Control.Monad (forM_, unless, void, when)
import Data.Maybe (isJust, isNothing)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Time (defaultTimeLocale, formatTime, getCurrentTime)
import OpenTelemetry.Context qualified as Context
import Xynolog.Internal.Bus qualified as Bus
import Xynolog.Internal.FreshId (freshId)
import Xynolog.Internal.JobDescription (metadataOf)
import Xynolog.Internal.Telemetry (traceContext)
import Xynolog.Internal.Worker.Ending (End, newEnd, released)
import Xynolog.Types

-- | One of the things a program runs that take jobs: what it takes, and the
-- engine it does them with. A program makes one for each of its loops when it
-- starts, and gives it to 'Xynolog.Job.claim' of whatever client it has. So a
-- client made after a new sign-in finds that the job in hand is its worker's,
-- and says the end that is still to be said before it claims.
--
-- It is given to one client at a time: given to another, it is taken from the
-- first, whose claims end.
data Worker = Worker
  { -- | Made with the worker, and never another's.
    workerId :: JobWorkerId,
    -- | The jobs it takes.
    accepts :: [JobFilter],
    -- | What it does them with. One that reads files for their text has none.
    engine :: Maybe Engine,
    ownLimits :: TVar (Maybe InferenceLimits),
    ownClient :: TVar (Maybe At),
    ownHeld :: TVar (Maybe Holding),
    ownSeen :: TVar Seen,
    -- | The attempt in hand was given its end.
    ownGiven :: TVar Bool
  }

-- | A moment, by the clock a silence is measured on and by the one it is told
-- in.
type Moment = (Integer, Text)

data Seen = Seen
  { seenQueued :: Maybe Text,
    seenClaim :: Maybe Text,
    seenFinished :: Maybe Text,
    seenActivity :: Maybe Moment,
    seenHeldSince :: Maybe Text,
    seenCompleted :: Integer
  }

-- | The run of claims a worker is given to: one client's.
data At = At
  { atWire :: Bus.Bus,
    atClock :: Bus.BusOptions,
    atTiming :: ClaimTiming,
    -- | Asks the client to say its list of workers.
    atAsk :: STM (),
    -- | What the client's list came to.
    atTold :: TQueue Told,
    -- | Whether the worker has been given to another client since.
    atDisplaced :: TVar Bool,
    -- | Whether these claims have ended.
    atOver :: TVar Bool
  }

-- | The waits a worker keeps, in milliseconds: the timing table's, but for
-- those its 'ClaimOptions' state.
data ClaimTiming = ClaimTiming
  { claimAnswerMs :: Integer,
    stallAfterMs :: Integer,
    stallCheckMs :: Integer,
    commitAnswerMs :: Integer,
    commitAgainMs :: Integer
  }

-- | What a worker's claims are told of their client's list.
data Told
  = -- | The stream dropped: the list is to be said again before the worker
    -- claims.
    Dropped
  | Listed
  | NotTaken ClaimRefusal
  | -- | The client's stream has ended.
    Closed

sameAt :: At -> At -> Bool
sameAt one other = atOver one == atOver other

-- | The attempt a worker has in hand: what its messages name it by, how the
-- job stands as far as it knows, and its end once it has one.
data Holding = Holding
  { holdingRecord :: HeldJobRecord,
    -- | The trace the reply that handed the job over arrived in, or the one
    -- begun for it when that reply arrived in none.
    holdingTrace :: TraceCarrier,
    -- | Of the last copy taken of the job.
    holdingRevision :: TVar Integer,
    -- | Whether the work was told to stop: somebody asked for it, or the
    -- attempt is over.
    holdingCancelled :: TVar Bool,
    -- | Given once, by whoever is first: the job's code, or its worker's stop.
    holdingGiven :: TVar (Maybe Given),
    holdingStallReported :: TVar Bool
  }

data Given = Given
  { givenEnd :: End,
    -- | Whether it was ended as done.
    givenCompletes :: Bool,
    givenOutcome :: TMVar Outcome
  }

-- | What the call that gave an end gets.
data Outcome
  = -- | What the queue answered, or why it refused the end.
    Answered (Either SomeException JobReply)
  | -- | Its client says it no more: it is the worker's to say at the next.
    LeftToTheNext

-- | A worker that takes the jobs its filters describe, with an id made here.
-- The engine is what it does them with, and the limits that engine's, where
-- they are known.
newWorker :: [JobFilter] -> Maybe Engine -> Maybe InferenceLimits -> IO Worker
newWorker filters with known = do
  identity <- JobWorkerId <$> freshId
  Worker identity filters with
    <$> newTVarIO known
    <*> newTVarIO Nothing
    <*> newTVarIO Nothing
    <*> newTVarIO (Seen Nothing Nothing Nothing Nothing Nothing 0)
    <*> newTVarIO False

-- | Its engine's limits, where they are known.
limits :: Worker -> IO (Maybe InferenceLimits)
limits = readTVarIO . ownLimits

-- | Its engine's limits from now on. The client it is given to says so to the
-- queue, when they are others than it had.
setLimits :: Worker -> InferenceLimits -> IO ()
setLimits worker known = atomically $ do
  before <- readTVar (ownLimits worker)
  when (before /= Just known) $ do
    writeTVar (ownLimits worker) (Just known)
    readTVar (ownClient worker) >>= mapM_ atAsk

stamp :: Bus.BusOptions -> IO Moment
stamp clock = (,) <$> Bus.requestNow clock <*> wallTimestamp

wallTimestamp :: IO Text
wallTimestamp = Text.pack . formatTime defaultTimeLocale "%Y-%m-%dT%H:%M:%S%3QZ" <$> getCurrentTime

-- | Gives the worker to a client's claims, and takes it from where it was.
attach :: Worker -> At -> STM ()
attach worker at = do
  before <- swapTVar (ownClient worker) (Just at)
  forM_ before (\earlier -> writeTVar (atDisplaced earlier) True)

-- | These claims have ended. A call that waits for the answer to an end is
-- let go, and the end stays the worker's to say. A commit that waits for the
-- record ends too.
detach :: Worker -> At -> STM ()
detach worker at = do
  writeTVar (atOver at) True
  current <- readTVar (ownClient worker)
  when (maybe False (sameAt at) current) $ do
    writeTVar (ownClient worker) Nothing
    readTVar (ownHeld worker) >>= mapM_ letGo

-- | The client the worker is given to.
clientOf :: Worker -> STM (Maybe At)
clientOf = readTVar . ownClient

-- | The attempt in hand: one its code works on, or one whose end is still to
-- be said.
inHand :: Worker -> STM (Maybe Holding)
inHand = readTVar . ownHeld

hold :: Worker -> Moment -> Holding -> STM ()
hold worker now@(_, told) holding = do
  writeTVar (ownHeld worker) (Just holding)
  modifyTVar' (ownSeen worker) (\seen -> seen {seenClaim = Just told, seenActivity = Just now, seenHeldSince = Just told})

-- | The end of the attempt in hand was answered: whether as done, and taken.
finished :: Worker -> Moment -> Bool -> STM ()
finished worker now@(_, told) completed = do
  writeTVar (ownHeld worker) Nothing
  modifyTVar' (ownSeen worker) $ \seen ->
    seen
      { seenHeldSince = Nothing,
        seenFinished = Just told,
        seenActivity = Just now,
        seenCompleted = seenCompleted seen + (if completed then 1 else 0)
      }

-- | The work showed it is alive.
active :: Worker -> Moment -> STM ()
active worker now = modifyTVar' (ownSeen worker) (\seen -> seen {seenActivity = Just now})

-- | A job that waits was heard of.
heard :: Worker -> Moment -> STM ()
heard worker (_, told) = modifyTVar' (ownSeen worker) (\seen -> seen {seenQueued = Just told})

-- | The attempt in hand, when it has shown no activity for longer than the
-- client's claims allow. One is given once. One whose end waits for its answer
-- is never stalled.
stallOf :: Worker -> ClaimTiming -> Integer -> STM (Maybe HeldJobStall)
stallOf worker timing now = do
  held <- readTVar (ownHeld worker)
  seen <- readTVar (ownSeen worker)
  case (held, seenActivity seen, seenHeldSince seen) of
    (Just holding, Just (since, told), Just begun) -> do
      ended <- isSettled holding
      reported <- readTVar (holdingStallReported holding)
      if ended || reported || now - since <= stallAfterMs timing * 1000000
        then pure Nothing
        else do
          writeTVar (holdingStallReported holding) True
          pure
            ( Just
                HeldJobStall
                  { heldJobStallJobId = heldJobRecordJobId (holdingRecord holding),
                    heldJobStallJobType = heldJobRecordJobType (holdingRecord holding),
                    heldJobStallHeldSince = begun,
                    heldJobStallLastActivityAt = told,
                    heldJobStallSilentForMs = (now - since) `div` 1000000,
                    heldJobStallThresholdMs = stallAfterMs timing
                  }
            )
    _ -> pure Nothing

vitalsOf :: Worker -> STM WorkerVitals
vitalsOf worker = do
  seen <- readTVar (ownSeen worker)
  held <- readTVar (ownHeld worker)
  pure
    WorkerVitals
      { workerVitalsLastQueuedEventAt = seenQueued seen,
        workerVitalsLastClaimAt = seenClaim seen,
        workerVitalsLastFinishedAt = seenFinished seen,
        workerVitalsLastActivityAt = snd <$> seenActivity seen,
        workerVitalsActiveJob = (\holding -> WorkerActiveJob (heldJobRecordJobId (holdingRecord holding)) (heldJobRecordJobType (holdingRecord holding))) <$> held <*> seenHeldSince seen,
        workerVitalsJobsCompleted = seenCompleted seen
      }

-- | The worker as its client lists it: with its id when it takes jobs, and
-- without when it takes none.
listed :: Worker -> Bool -> STM JobWorker
listed worker takes = do
  known <- readTVar (ownLimits worker)
  pure
    JobWorker
      { jobWorkerId = if takes then Just (workerId worker) else Nothing,
        jobWorkerAccepts = accepts worker,
        jobWorkerEngine = engine worker,
        jobWorkerLimits = known
      }

tellGiven :: Worker -> STM ()
tellGiven worker = writeTVar (ownGiven worker) True

-- | Waits until the attempt in hand was given its end, once for each.
awaitGiven :: Worker -> STM ()
awaitGiven worker = readTVar (ownGiven worker) >>= check >> writeTVar (ownGiven worker) False

isSettled :: Holding -> STM Bool
isSettled holding = isJust <$> readTVar (holdingGiven holding)

endOf :: Holding -> STM (Maybe End)
endOf holding = fmap givenEnd <$> readTVar (holdingGiven holding)

-- | Gives the attempt its end, which is said in the context. What the call
-- that gave it waits for, or 'Nothing' where the attempt was ended before.
settle :: Holding -> JobSettleCommand -> Context.Context -> STM (Maybe (TMVar Outcome))
settle holding command context = do
  before <- readTVar (holdingGiven holding)
  case before of
    Just _ -> pure Nothing
    Nothing -> do
      end <- newEnd command context
      outcome <- newEmptyTMVar
      writeTVar (holdingGiven holding) (Just (Given end completes outcome))
      pure (Just outcome)
  where
    completes = case command of
      JobSettleCommandCompletedJobSettleCommand _ -> True
      _ -> False

-- | Gives the worker's attempt an end that nobody waits for the answer of,
-- said in the job's own trace. One that was ended before keeps its end.
endUnasked :: Worker -> Holding -> JobSettleCommand -> STM ()
endUnasked worker holding command = do
  given <- settle holding command (traceContext (holdingTrace holding))
  when (isJust given) (tellGiven worker)

-- | Gives the worker's attempt back, unless it was ended before.
giveBack :: Worker -> Holding -> STM ()
giveBack worker holding =
  endUnasked worker holding (JobSettleCommandReleasedJobSettleCommand (released (heldJobRecordJobId record) (heldJobRecordAttempt record)))
  where
    record = holdingRecord holding

-- | Its client says its end no more.
letGo :: Holding -> STM ()
letGo holding = tellOutcome holding LeftToTheNext

-- | The end of the attempt in hand was answered so. It is in hand no more.
answered :: Worker -> Moment -> Holding -> Either SomeException JobReply -> STM ()
answered worker now holding outcome = do
  given <- readTVar (holdingGiven holding)
  finished worker now (maybe False givenCompletes given && either (const False) jobReplyAccepted outcome)
  tellOutcome holding (Answered outcome)

tellOutcome :: Holding -> Outcome -> STM ()
tellOutcome holding outcome =
  readTVar (holdingGiven holding) >>= mapM_ (\given -> void (tryPutTMVar (givenOutcome given) outcome))

-- | Tells the work, once, that it should stop. An attempt that was ended is
-- told nothing.
signal :: Holding -> STM ()
signal holding = do
  ended <- isSettled holding
  unless ended (writeTVar (holdingCancelled holding) True)

-- | The job as the queue has it. The work is told when a stop was asked for,
-- and when the job does not run in this attempt. A copy no later than the last
-- taken says nothing.
stands :: Holding -> Job -> STM ()
stands holding job = do
  let revision = jobMetadataRevision (metadataOf job)
  taken <- readTVar (holdingRevision holding)
  when (revision > taken) $ do
    writeTVar (holdingRevision holding) revision
    case job of
      JobJobRunning running
        | jobRunningAttempt running == heldJobRecordAttempt (holdingRecord holding) && isNothing (jobRunningCancelRequested running) -> pure ()
      _ -> signal holding

isOf :: Holding -> JobHeld -> Bool
isOf holding named =
  heldJobRecordJobId (holdingRecord holding) == jobHeldJobId named
    && heldJobRecordAttempt (holdingRecord holding) == jobHeldAttempt named
