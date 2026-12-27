{-# LANGUAGE OverloadedStrings #-}

-- | One worker's claiming at one client: it claims, follows the job it holds,
-- and says how each attempt ended (WORKER-CONTRACT).
--
-- The claiming runs in a thread of its own, begun when the claims are first
-- read. So a stop reaches the held job, a stall is looked for, and every
-- announcement is read, while whoever holds the job is busy with the work.
module Xynolog.Internal.Worker.Claiming
  ( Claims,
    WorkerError (..),
    newClaims,
    next,
    stalled,
    vitals,
    stop,
  )
where

import Control.Concurrent.Async (Async, cancel, race, waitSTM)
import Control.Concurrent.STM
import Control.Exception (Exception, SomeException, bracket, finally, mask, throwIO, try)
import Control.Monad (join, unless, void, when)
import Control.Monad.IO.Class (liftIO)
import Data.Aeson (Value (..), toJSON)
import Data.Aeson.KeyMap qualified as KM
import Data.Foldable (asum)
import Data.List (partition)
import Data.Maybe (fromMaybe, isJust, isNothing)
import Data.Sequence (Seq, ViewL (..), viewl, (|>))
import Data.Sequence qualified as Seq
import Data.Text qualified as Text
import OpenTelemetry.Context qualified as Context
import Streaming (Of, Stream)
import Streaming.Prelude qualified as Stream
import Xynolog.Channels (Channel (JobAnnounce), Operation (JobClaimOperation, JobStatusRequestedOperation), channelName)
import Xynolog.ErrorCodes (BusRequestCode (..))
import Xynolog.Errors (BusRequestError)
import Xynolog.Internal.Broadcast qualified as Broadcast
import Xynolog.Internal.Bus qualified as Bus
import Xynolog.Internal.Generated.WorkerChannels (jobClaimChannels)
import Xynolog.Internal.Lifetime (Lifetime)
import Xynolog.Internal.Lifetime qualified as Lifetime
import Xynolog.Internal.RetryPolicy (asksAgainAfter)
import Xynolog.Internal.Telemetry (freshTrace, inTrace, traceContext, withContext)
import Xynolog.Internal.Transport qualified as Transport
import Xynolog.Internal.Worker.Ending (Waits (..), failedAs, newEnd, released, say, trySync)
import Xynolog.Internal.Worker.Held (SomeHeldJob, claimedJob, giveBack, letGoOf, settled, withHeldJob)
import Xynolog.Internal.Worker.Own (At (..), ClaimTiming (..), Holding (..), Told (..), Worker)
import Xynolog.Internal.Worker.Own qualified as Own
import Xynolog.Internal.Worker.Roster (Roster, refusalOf, rosterAgainMs, rosterClock, rosterTasks, rosterTransport, rosterWire)
import Xynolog.Internal.Worker.Roster qualified as Roster
import Xynolog.JobFilter (jobMatchesFilter)
import Xynolog.Timing qualified as Timing
import Xynolog.Types

-- | A wait of 'ClaimOptions' is negative, or stalls are to be looked for
-- without a pause.
data WorkerError = InvalidClaimOptions deriving (Eq, Show)

instance Exception WorkerError

-- | A worker's claims: each job the worker comes to hold, one at a time, and
-- each refusal. The next job is claimed when the end of the one held is
-- answered.
--
-- Claiming begins when the claims are first read ('next'). It ends when 'stop'
-- is called, when the worker is given to another client, or when the client's
-- stream ends.
data Claims = Claims
  { claimsWorker :: Worker,
    claimsRoster :: Roster,
    claimsTiming :: ClaimTiming,
    claimsHanding :: Handing,
    claimsStalls :: Broadcast.Broadcast HeldJobStall,
    claimsBegun :: TVar Bool,
    claimsStopped :: TVar Bool,
    -- | Whether the claiming is over.
    claimsOver :: TVar Bool
  }

-- | What the claims hand to whoever reads them, in order: at most one job, and
-- the latest 'Timing.errorsKeptForFirstReaderCount' refusals nobody has read,
-- and whether nothing more is handed out. A reader busy with its job reads
-- nothing, and refusals may come meanwhile.
data Handing = Handing (TVar (Seq (Either ClaimRefusal SomeHeldJob))) (TVar Bool)

-- | A worker's claims at a client, each wait the options leave out the timing
-- table's.
newClaims :: Roster -> Worker -> Maybe ClaimOptions -> IO Claims
newClaims roster worker options = do
  let stated wait table = fromMaybe table (options >>= wait)
      timing =
        ClaimTiming
          { claimAnswerMs = stated claimOptionsJobClaimTimeoutMs Timing.jobClaimTimeoutMs,
            stallAfterMs = stated claimOptionsHeldJobStallMs Timing.heldJobStallMs,
            stallCheckMs = stated claimOptionsHeldJobStallCheckMs Timing.heldJobStallCheckMs,
            commitAnswerMs = stated claimOptionsMarkCommitTimeoutMs Timing.markCommitTimeoutMs,
            commitAgainMs = stated claimOptionsMarkCommitAgainMs Timing.markCommitAgainMs
          }
  when
    (stallCheckMs timing <= 0 || any (< 0) [claimAnswerMs timing, stallAfterMs timing, commitAnswerMs timing, commitAgainMs timing])
    (throwIO InvalidClaimOptions)
  Claims worker roster timing
    <$> (Handing <$> newTVarIO Seq.empty <*> newTVarIO False)
    <*> atomically Broadcast.newKeptEvents
    <*> newTVarIO False
    <*> newTVarIO False
    <*> newTVarIO False

-- | Hands the next job this worker holds to the action, or the next refusal:
-- of a claim, or of a list of its client's workers. 'Nothing' once the
-- claiming has ended. A refusal does not end it: the worker waits for its next
-- idle moment, and what the refusal means is its host's to judge.
--
-- The job is the action's until it returns or throws. An attempt it has not
-- ended by then is ended as failed, of no class. Several readers take turns: a
-- job is handed to one of them.
next :: Claims -> (Either ClaimRefusal SomeHeldJob -> IO result) -> IO (Maybe result)
next claims use = mask $ \restore -> do
  begin claims
  handed <- atomically (take' (claimsHanding claims))
  case handed of
    Nothing -> pure Nothing
    Just (Right job) -> Just <$> (restore (use (Right job)) `finally` atomically (letGoOf job))
    Just refusal -> Just <$> restore (use refusal)

-- | Each held job that has shown no activity for longer than
-- 'claimOptionsHeldJobStallMs', once each. The first reader is given first the
-- latest 'Timing.errorsKeptForFirstReaderCount' said before it came, in order,
-- the oldest beyond them dropped. The stream ends when the claiming does, and
-- what is still kept then is dropped: a reader who comes after is given
-- nothing.
stalled :: Claims -> (Stream (Of HeldJobStall) IO () -> IO result) -> IO result
stalled claims consume = Broadcast.withSubscription (claimsStalls claims) $ \reader ->
  let loop = liftIO (atomically (Broadcast.next reader)) >>= maybe (pure ()) (\stall -> Stream.yield stall >> loop)
   in consume loop

-- | What the worker can say of itself.
vitals :: Claims -> IO WorkerVitals
vitals = atomically . Own.vitalsOf . claimsWorker

-- | Takes no more jobs, and lets go of the one in hand. The client says so,
-- and what the answer shows the worker to hold is given back; an end that is
-- being said is waited for instead. It returns once each has been answered, or
-- has waited as long as a claim does.
stop :: Claims -> IO ()
stop claims = do
  atomically $ do
    writeTVar (claimsStopped claims) True
    -- Claiming that never began never will.
    begun <- swapTVar (claimsBegun claims) True
    unless begun (ended claims)
  atomically (readTVar (claimsOver claims) >>= check)

-- | Nothing more is handed out or reported. What was handed out, and was not
-- read, still is.
ended :: Claims -> STM ()
ended claims = do
  let Handing _ closed = claimsHanding claims
  writeTVar closed True
  Broadcast.close (claimsStalls claims)
  writeTVar (claimsOver claims) True

hand :: Handing -> Either ClaimRefusal SomeHeldJob -> STM ()
hand (Handing waiting _) handed = modifyTVar' waiting (withoutTheOldest . (|> handed))
  where
    withoutTheOldest items
      | Seq.length (Seq.filter isRefusal items) > fromInteger Timing.errorsKeptForFirstReaderCount = maybe items (`Seq.deleteAt` items) (Seq.findIndexL isRefusal items)
      | otherwise = items
    isRefusal = either (const True) (const False)

take' :: Handing -> STM (Maybe (Either ClaimRefusal SomeHeldJob))
take' handing@(Handing waiting closed) = do
  items <- readTVar waiting
  case viewl items of
    EmptyL -> readTVar closed >>= check >> pure Nothing
    first :< rest -> do
      writeTVar waiting rest
      -- A job its worker gave back meanwhile is nobody's.
      gone <- either (const (pure False)) (`withHeldJob` settled) first
      if gone then take' handing else pure (Just first)

-- | Takes back the job nobody has read, if any, to give it back.
unread :: Handing -> STM (Maybe SomeHeldJob)
unread (Handing waiting _) = do
  items <- readTVar waiting
  let (jobs, others) = Seq.partition (either (const False) (const True)) items
  writeTVar waiting others
  pure (case viewl jobs of Right job :< _ -> Just job; _ -> Nothing)

-- | Begins the claiming, once.
begin :: Claims -> IO ()
begin claims = do
  begun <- atomically (swapTVar (claimsBegun claims) True)
  unless begun $ case filter (not . Transport.isSubscribed (rosterTransport roster)) jobClaimChannels of
    -- A worker on a stream that does not name these would never be answered,
    -- woken or told of a stop, with nothing to show for it.
    unnamed@(_ : _) -> atomically $ do
      hand
        (claimsHanding claims)
        ( Left
            ClaimRefusal
              { claimRefusalCode = Just BusRequestUnsubscribed,
                claimRefusalMessage =
                  "This transport's stream does not name "
                    <> Text.intercalate ", " unnamed
                    <> ": a worker on it would never be answered, woken or told of a stop. Give the transport jobClaimChannels."
              }
        )
      ended claims
    [] -> do
      at <-
        At (rosterWire roster) (rosterClock roster) (claimsTiming claims) (Roster.ask roster)
          <$> newTQueueIO
          <*> newTVarIO False
          <*> newTVarIO False
      announcements <- newTQueueIO
      detach <- Transport.tapWire (rosterTransport roster) $ \carried ->
        when (Transport.carriedChannel carried == channelName JobAnnounce) (writeTQueue announcements carried)
      speaks <- atomically (Own.attach worker at >> Roster.join roster worker at)
      begins <- try $ do
        when speaks (void (Lifetime.start (rosterTasks roster) (Roster.speak roster)))
        void (Lifetime.start (rosterTasks roster) (claiming claims at announcements `finally` over at detach))
      case begins of
        Right () -> pure ()
        -- The client is disposed.
        Left (_ :: BusRequestError) -> over at detach
  where
    worker = claimsWorker claims
    roster = claimsRoster claims
    over at detach = do
      atomically $ do
        displaced <- readTVar (atDisplaced at)
        unless displaced (Own.detach worker at)
        writeTVar (atOver at) True
        Roster.leave roster at
        -- A job nobody was handed is given back, by whatever client says it.
        unread (claimsHanding claims) >>= mapM_ giveBack
        ended claims
      detach

data Claimed
  = -- | An attempt to hold, and the job for its code: none where the job was
    -- not one that can be run (WORKER-CONTRACT R3).
    Holds Holding (Maybe SomeHeldJob)
  | Failed SomeException

-- | What the claiming knows of its client's list, of the claim it makes, and
-- of what is under way.
data State = State
  { -- | Whether the client's list was ever answered, and whether it is: a drop
    -- takes it back.
    known :: Bool,
    isListed :: Bool,
    takes :: Bool,
    -- | Whether an idle moment has asked for a claim. While one is in flight it
    -- earns one more.
    want :: Bool,
    claim :: Maybe (Async Claimed),
    claimAgain :: Maybe (Async ()),
    -- | Whether the client says its list again because the queue did not know
    -- the worker, and whether the claim in flight is the first after that.
    unknown :: Bool,
    firstSince :: Bool,
    -- | What was said, while the claim was in flight, that may be of the job it
    -- is answered with: the answer and an announcement reach the claiming by
    -- different ways.
    early :: Seq Transport.Carried,
    ending :: Maybe (Async (Maybe (Either SomeException JobReply))),
    -- | Whether the end of the attempt in hand went unanswered, and is said
    -- here no more: it is the worker's to say at its next client.
    unanswered :: Bool,
    -- | Whether the job held may have changed unheard since it was last asked
    -- for.
    missed :: Bool,
    asking :: Maybe (Async (Either SomeException Job)),
    askAgain :: Maybe (Async ()),
    -- | Since the worker takes no more: what its client's last list shows it to
    -- hold, if anything answered; the attempt that was in hand as that list was
    -- asked for, and whether nobody had been handed it; and those of nobody
    -- here, as they are given back.
    lastList :: Maybe (Async (Maybe [JobHeld])),
    inHandAtStop :: Maybe Holding,
    takenBack :: Bool,
    givingBack :: [Async ()],
    stallCheck :: Async ()
  }

data Event
  = Displaced
  | StopWanted
  | Heard Told
  | ClaimAnswered Claimed
  | EndAnswered (Maybe (Either SomeException JobReply))
  | StatusAnswered (Either SomeException Job)
  | LastListed (Maybe [JobHeld])
  | GaveBack (Async ())
  | Announced Transport.Carried
  | EndGiven
  | ClaimAgain
  | AskAgain
  | StallCheck

-- | One worker's claiming at one client, until it stops, its client's stream
-- ends, or it is given to another client.
claiming :: Claims -> At -> TQueue Transport.Carried -> IO ()
claiming claims at announcements = withContext Context.empty $
  bracket (Lifetime.newLifetime "the claiming is over") Lifetime.close $ \tasks -> do
    firstCheck <- after tasks (stallCheckMs timing)
    turn
      tasks
      State
        { known = False,
          isListed = False,
          takes = True,
          want = False,
          claim = Nothing,
          claimAgain = Nothing,
          unknown = False,
          firstSince = False,
          early = Seq.empty,
          ending = Nothing,
          unanswered = False,
          -- What an earlier client missed of a job in hand is not known.
          missed = True,
          asking = Nothing,
          askAgain = Nothing,
          lastList = Nothing,
          inHandAtStop = Nothing,
          takenBack = False,
          givingBack = [],
          stallCheck = firstCheck
        }
  where
    worker = claimsWorker claims
    roster = claimsRoster claims
    timing = claimsTiming claims
    handing = claimsHanding claims
    clock = atClock at
    againMs = rosterAgainMs roster
    stopping = readTVar (claimsStopped claims)
    moment = Own.stamp clock

    after :: Lifetime -> Integer -> IO (Async ())
    after tasks ms = do
      from <- Bus.requestNow clock
      Lifetime.start tasks (Bus.requestWaitUntil clock (from + ms * 1000000))

    turn tasks before = do
      now <- begins tasks before
      finished <- isFinished now
      unless finished $
        atomically (event now) >>= \what -> case what of
          Displaced -> pure ()
          Heard Closed -> pure ()
          _ -> heardOf tasks now what >>= turn tasks

    -- Begins what the state asks for: the end of the attempt in hand said, the
    -- job's status asked for, or a claim made.
    begins tasks now = do
      (held, over) <- atomically $ do
        held <- Own.inHand worker
        (,) held . join <$> traverse Own.endOf held
      case (held, over) of
        (Just _, Just end) -> do
          mapM_ cancel (asking now)
          mapM_ cancel (askAgain now)
          let asked = now {asking = Nothing, askAgain = Nothing}
          if known now && not (unanswered now) && isNothing (ending now)
            then do
              saying <- Lifetime.start tasks (say (atWire at) clock (Waits (claimAnswerMs timing) againMs) stopping end)
              pure asked {ending = Just saying}
            else pure asked
        (Just holding, Nothing)
          | isListed now && missed now && isNothing (asking now) -> do
              mapM_ cancel (askAgain now)
              -- In the job's trace, as every message of the job is (T1).
              question <-
                Lifetime.start tasks . trySync . inTrace (Just (holdingTrace holding)) $
                  jobStatusResultResponse <$> Bus.request (atWire at) JobStatusRequestedOperation (JobStatusRequest (heldJobRecordJobId (holdingRecord holding))) Nothing
              pure now {missed = False, askAgain = Nothing, asking = Just question}
        (Nothing, _)
          | takes now && isListed now && want now && isNothing (claim now) -> do
              mapM_ cancel (claimAgain now)
              question <- Lifetime.start tasks claims'
              pure now {want = False, claimAgain = Nothing, claim = Just question, firstSince = unknown now, unknown = False}
        _ -> pure now

    -- Asks once. A claim names its worker, never a job. An answer that does not
    -- read as a claimed job is refused, and never run (WORKER-CONTRACT C9).
    claims' =
      trySync (Bus.requestDelivered (atWire at) JobClaimOperation (JobClaimCommand Nothing Nothing (Own.workerId worker)) (Just (claimAnswerMs timing)))
        >>= either (pure . Failed) (\answer -> uncurry Holds <$> claimedJob worker (jobClaimedResultResponse (Bus.deliveredPayload answer)) (Bus.deliveredTrace answer))

    -- Whether the worker takes no more, and has nothing left to say here. An
    -- attempt that could not be ended as it stopped is the worker's still.
    isFinished now
      | takes now || isJust (lastList now) || not (null (givingBack now)) = pure False
      | otherwise = (\held -> isNothing held || isNothing (ending now)) <$> atomically (Own.inHand worker)

    event now =
      asum
        ( [Displaced <$ (readTVar (atDisplaced at) >>= check)]
            ++ [StopWanted <$ (stopping >>= check) | takes now]
            ++ [Heard <$> readTQueue (atTold at)]
            ++ [ClaimAnswered <$> waitSTM made | Just made <- [claim now]]
            ++ [EndAnswered <$> waitSTM said | Just said <- [ending now]]
            ++ [StatusAnswered <$> waitSTM asked | Just asked <- [asking now]]
            ++ [LastListed <$> waitSTM answer | Just answer <- [lastList now]]
            ++ [GaveBack giving <$ waitSTM giving | giving <- givingBack now]
            ++ [Announced <$> readTQueue announcements]
            ++ [EndGiven <$ Own.awaitGiven worker]
            ++ [ClaimAgain <$ waitSTM timer | Just timer <- [claimAgain now]]
            ++ [AskAgain <$ waitSTM timer | Just timer <- [askAgain now]]
            ++ [StallCheck <$ waitSTM (stallCheck now)]
        )

    heardOf tasks now what = case what of
      Displaced -> pure now
      StopWanted -> noMore tasks now
      Heard told -> case told of
        Dropped -> pure now {isListed = False, missed = True}
        Listed -> pure now {known = True, isListed = True, want = True}
        NotTaken refusal -> now <$ atomically (hand handing (Left refusal))
        Closed -> pure now
      ClaimAnswered answer -> claimed tasks now {claim = Nothing, early = Seq.empty} (early now) answer
      EndAnswered answer -> endAnswered now {ending = Nothing} answer
      StatusAnswered answer -> status tasks now {asking = Nothing} answer
      LastListed answer -> lastListed tasks now {lastList = Nothing} answer
      GaveBack giving -> pure now {givingBack = filter (/= giving) (givingBack now)}
      Announced carried -> announced now carried
      EndGiven -> pure now
      ClaimAgain -> pure now {claimAgain = Nothing, want = True}
      AskAgain -> pure now {askAgain = Nothing, missed = True}
      StallCheck -> do
        at' <- Bus.requestNow clock
        atomically (Own.stallOf worker timing at' >>= mapM_ (Broadcast.publish (claimsStalls claims)))
        again <- after tasks (stallCheckMs timing)
        pure now {stallCheck = again}

    claimed tasks now heardMeanwhile answer = case answer of
      Holds holding job -> do
        told <- moment
        atomically $ do
          Own.hold worker told holding
          mapM_ (hand handing . Right) job
        -- What was said of the job while the stream was down is not known.
        foldl' (\before carried -> before >>= (`announced` carried)) (pure now {missed = not (isListed now)}) heardMeanwhile
      Failed problem
        | failedAs BusRequestNonePending problem -> pure now
        | failedAs BusRequestNotRegistered problem && not (firstSince now) -> do
            atomically (Roster.ask roster)
            pure now {unknown = True, isListed = False}
        | otherwise -> do
            again <- if asksAgainAfter problem then Just <$> after tasks againMs else pure Nothing
            atomically (hand handing (Left (refusalOf problem)))
            pure now {claimAgain = again}

    endAnswered now answer = do
      told <- moment
      atomically $ do
        held <- Own.inHand worker
        case (answer, held) of
          (Just outcome, Just holding) -> do
            Own.answered worker told holding outcome
            pure now {want = True}
          _ -> pure now {unanswered = True}

    status tasks now answer = do
      held <- atomically (Own.inHand worker)
      case (held, answer) of
        (Nothing, _) -> pure now
        (Just holding, Right job) -> now <$ atomically (Own.stands holding job)
        (Just holding, Left problem)
          | failedAs BusRequestNotFound problem -> now <$ atomically (Own.signal holding)
          | asksAgainAfter problem -> do
              again <- after tasks againMs
              pure now {askAgain = Just again}
          | otherwise -> pure now

    -- An announcement, read as it came, and not as this SDK types it: the
    -- comparison of a job with a filter knows no field by name, so a job this
    -- SDK cannot type still wakes a worker that takes it.
    announced now carried = do
      told <- moment
      atomically $ do
        held <- Own.inHand worker
        over <- maybe (pure False) Own.isSettled held
        case carried of
          -- One refused was received all the same, and may have been of any job.
          Transport.FrameRejected _ -> do
            Own.heard worker told
            pure (kept now (maybe now {want = True} (const now {missed = True}) held))
          Transport.Arrived frame -> do
            let payload = busFramePayloadAdditionalProperties (busFramePayload (Transport.wireFrame frame))
                job = object =<< KM.lookup "job" payload
                is state = (KM.lookup "status" =<< job) == Just (String state)
            when (is "pending") (Own.heard worker told)
            case held of
              Nothing
                | is "pending" -> pure (if maybe False taken job then now {want = True} else now)
                -- The answer to its claim was lost, or is still to come.
                | is "running" && (KM.lookup "worker" =<< job) == Just (toJSON (Own.workerId worker)) -> pure (kept now now {want = True})
                | otherwise -> pure (kept now now)
              Just holding
                | over || KM.lookup "jobId" payload /= Just (toJSON (heldJobRecordJobId (holdingRecord holding))) -> pure now
                | otherwise -> case Bus.heard JobAnnounce carried of
                    Bus.Heard said -> now <$ maybe (Own.signal holding) (Own.stands holding) (jobAnnouncementJob (Bus.deliveredPayload said))
                    Bus.Refused _ -> pure now {missed = True}
      where
        kept before after' = if isJust (claim before) then after' {early = early after' |> carried} else after'
        object value = case value of Object fields -> Just fields; _ -> Nothing
        taken job = any (`jobMatchesFilter` described job) (Own.accepts worker)
        described job =
          Object . KM.fromList $
            [("jobType", kind) | Just kind <- [KM.lookup "type" =<< object =<< KM.lookup "metadata" job]]
              ++ [("params", sent) | Just sent <- [KM.lookup "params" job]]

    -- The worker takes no more jobs. Its client says so, and what the answer
    -- shows the worker to hold is let go of. What the claim in flight is given,
    -- that answer shows.
    noMore tasks now = do
      mapM_ cancel (claim now)
      mapM_ cancel (claimAgain now)
      (back, inHand, answer) <- atomically ((,,) <$> unread handing <*> Own.inHand worker <*> Roster.stop roster at)
      from <- Bus.requestNow clock
      waiting <-
        Lifetime.start tasks $
          either (const Nothing) id
            <$> race (Bus.requestWaitUntil clock (from + claimAnswerMs timing * 1000000)) (atomically (readTMVar answer))
      pure
        now
          { takes = False,
            claim = Nothing,
            claimAgain = Nothing,
            early = Seq.empty,
            lastList = Just waiting,
            inHandAtStop = inHand,
            takenBack = isJust back
          }

    lastListed tasks now answer = do
      let mine = filter ((== Own.workerId worker) . jobHeldWorker) (fromMaybe [] answer)
          isHeld left = maybe False (`Own.isOf` left) (inHandAtStop now)
          (inHand, others) = partition isHeld mine
      -- One nobody was handed is given back whatever the answer. What this
      -- client does not say of it, the worker's next one says.
      when (takenBack now || not (null inHand)) (atomically (mapM_ (Own.giveBack worker) (inHandAtStop now)))
      giving <- mapM (Lifetime.start tasks . givesBack) others
      pure
        now
          { known = known now || isJust answer,
            unanswered = unanswered now || isNothing answer,
            takenBack = False,
            givingBack = givingBack now ++ giving
          }

    -- An attempt nobody here has the job of, given back once.
    givesBack left = do
      context <- traceContext <$> freshTrace
      end <- atomically (newEnd (JobSettleCommandReleasedJobSettleCommand (released (jobHeldJobId left) (jobHeldAttempt left))) context)
      void (say (atWire at) clock (Waits (claimAnswerMs timing) 0) (pure True) end)
