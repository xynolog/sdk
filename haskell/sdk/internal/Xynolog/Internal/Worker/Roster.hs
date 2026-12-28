{-# LANGUAGE OverloadedStrings #-}

-- | Which workers a client's program runs, said to the queue (WORKER-CONTRACT
-- § Saying who works here).
--
-- A client says one list, of every worker it was given, and its answer says
-- what the account's workers hold. The list is the client's to say, and no
-- worker says one of its own. One list is unanswered at a time, and whatever
-- asks for another meanwhile has one more said, as things are by then.
module Xynolog.Internal.Worker.Roster
  ( Roster,
    newRoster,
    rosterWire,
    rosterClock,
    rosterTransport,
    rosterAgainMs,
    rosterTasks,
    ask,
    join,
    stop,
    leave,
    speak,
    dispose,
    refusalOf,
  )
where

import Control.Concurrent.Async (Async, cancel, waitSTM)
import Control.Concurrent.STM
import Control.Exception (SomeException, bracket, fromException, onException)
import Control.Monad (forM_, unless, void, when)
import Data.Foldable (asum)
import Data.List (find)
import Data.Maybe (isJust, isNothing, mapMaybe)
import Data.Text (Text)
import OpenTelemetry.Context qualified as Context
import Xynolog.Channels (Operation (JobRegisterWorkersOperation))
import Xynolog.ErrorCodes (BusRequestCode (BusRequestClosed))
import Xynolog.Errors (BusRequestError (..))
import Xynolog.Internal.Bus qualified as Bus
import Xynolog.Internal.FreshId (freshId)
import Xynolog.Internal.Lifetime (Lifetime)
import Xynolog.Internal.Lifetime qualified as Lifetime
import Xynolog.Internal.RetryPolicy (asksAgainAfter)
import Xynolog.Internal.StateValue qualified as State
import Xynolog.Internal.Telemetry (freshTrace, traceContext, withContext)
import Xynolog.Internal.Transport (Transport)
import Xynolog.Internal.Transport qualified as Transport
import Xynolog.Internal.Worker.Ending (Waits (..), failed, failedAs, jobError, newEnd, say, trySync, wordsOf)
import Xynolog.Internal.Worker.Own (At (..), ClaimTiming (..), Told (..), Worker, sameAt, workerId)
import Xynolog.Internal.Worker.Own qualified as Own
import Xynolog.Types

-- | The workers a client was given.
data Roster = Roster
  { rosterTransport :: Transport,
    rosterWire :: Bus.Bus,
    rosterClock :: Bus.BusOptions,
    -- | How long after a request that failed so it is made again.
    rosterAgainMs :: Integer,
    -- | The client's own id, made with it.
    rosterClient :: Text,
    rosterList :: TVar List,
    rosterChanged :: TVar Bool,
    -- | What says the lists, and each worker's claiming.
    rosterTasks :: Lifetime
  }

data List = List
  { -- | How many lists have been said.
    listNumber :: Integer,
    listMembers :: [Member],
    -- | Whether a list is to be said.
    listAsked :: Bool,
    -- | Whether somebody says the lists: while a worker's claims go on.
    listSpoken :: Bool
  }

-- | A worker the client was given.
data Member = Member
  { memberWorker :: Worker,
    memberStanding :: Standing,
    -- | Its claims, until they end.
    memberAt :: Maybe At,
    -- | The stop that waits for the next list's answer.
    memberStop :: Maybe LastList
  }

-- | What the account's workers hold by a list's answer, or 'Nothing' where it
-- got none.
type LastList = TMVar (Maybe [JobHeld])

data Standing
  = Takes
  | -- | It was told to stop, and is listed as one that takes none.
    Stopped
  | -- | It was given to another client, which lists it.
    Elsewhere
  deriving (Eq)

-- | A list as it was said.
data Said = Said
  { saidCommand :: JobRegisterWorkersCommand,
    -- | How long it waits for its answer.
    saidWithinMs :: Integer,
    -- | Whether it lists a worker that takes jobs.
    saidTakes :: Bool,
    saidStops :: [LastList]
  }

newRoster :: Transport -> Bus.Bus -> Bus.BusOptions -> Integer -> IO Roster
newRoster carrier wire clock againMs =
  Roster carrier wire clock againMs
    <$> freshId
    <*> newTVarIO (List 0 [] False False)
    <*> newTVarIO False
    <*> Lifetime.newLifetime "the client is disposed"

-- | Ends every worker's claims at this client.
dispose :: Roster -> IO ()
dispose = Lifetime.close . rosterTasks

changing :: Roster -> (List -> List) -> STM ()
changing roster change = modifyTVar' (rosterList roster) change >> writeTVar (rosterChanged roster) True

-- | Has a list said, or one more when one is unanswered.
ask :: Roster -> STM ()
ask roster = changing roster (\list -> list {listAsked = True})

-- | The worker takes jobs here, by these claims, which are told what becomes
-- of each list from now on. Whether 'speak' is to begin.
join :: Roster -> Worker -> At -> STM Bool
join roster worker at = do
  before <- readTVar (rosterList roster)
  let others = filter ((/= workerId worker) . workerId . memberWorker) (listMembers before)
  changing roster (\list -> list {listMembers = others ++ [Member worker Takes (Just at) Nothing], listAsked = True, listSpoken = True})
  pure (not (listSpoken before))

-- | The worker of these claims takes no more jobs: a list says so at once.
-- What the account's workers hold by its answer.
stop :: Roster -> At -> STM LastList
stop roster at = do
  answer <- newEmptyTMVar
  list <- readTVar (rosterList roster)
  if isJust (find (isAt at) (listMembers list))
    then changing roster (withMember at (\member -> member {memberStanding = Stopped, memberStop = Just answer}) . (\held -> held {listAsked = True}))
    else putTMVar answer Nothing
  pure answer

-- | These claims have ended: they are told nothing more. A worker that went to
-- another client is on this one's list no more, of which nothing is said.
leave :: Roster -> At -> STM ()
leave roster at = do
  displaced <- readTVar (atDisplaced at)
  changing roster . withMember at $ \member ->
    member {memberStanding = if displaced then Elsewhere else memberStanding member, memberAt = Nothing}

isAt :: At -> Member -> Bool
isAt at = maybe False (sameAt at) . memberAt

withMember :: At -> (Member -> Member) -> List -> List
withMember at change list = list {listMembers = map (\member -> if isAt at member then change member else member) (listMembers list)}

-- | Tells each worker's claims.
tell :: Roster -> Told -> STM ()
tell roster told = do
  list <- readTVar (rosterList roster)
  forM_ (mapMaybe memberAt (listMembers list)) (\at -> writeTQueue (atTold at) told)

-- | The list to be said, if any. One waits for the stream to be open, unless a
-- worker is stopping: that is said at once, and its wait covers the opening.
toSay :: Roster -> Bool -> STM (Maybe Said)
toSay roster open = do
  list <- readTVar (rosterList roster)
  let members = listMembers list
      stops = mapMaybe memberStop members
      waits = [claimAnswerMs (atTiming at) | at <- mapMaybe memberAt members]
  if not (listAsked list) || not (open || not (null stops)) || null waits
    then pure Nothing
    else do
      let number = listNumber list + 1
          here = filter ((/= Elsewhere) . memberStanding) members
      workers <- mapM (\member -> Own.listed (memberWorker member) (memberStanding member == Takes)) here
      writeTVar (rosterList roster) list {listNumber = number, listAsked = False, listMembers = [member {memberStop = Nothing} | member <- members]}
      pure
        ( Just
            Said
              { saidCommand =
                  JobRegisterWorkersCommand
                    { jobRegisterWorkersCommandUserId = Nothing,
                      jobRegisterWorkersCommandClient = rosterClient roster,
                      jobRegisterWorkersCommandNumber = number,
                      jobRegisterWorkersCommandWorkers = workers
                    },
                saidWithinMs = maximum waits,
                saidTakes = any ((== Takes) . memberStanding) here,
                saidStops = stops
              }
        )

-- | Whether no worker's claims are left to say a list for. Nobody says one
-- then, until a worker is given.
ends :: Roster -> STM Bool
ends roster = do
  list <- readTVar (rosterList roster)
  let none = all (isNothing . memberAt) (listMembers list)
  when none (writeTVar (rosterList roster) list {listSpoken = False})
  pure none

-- | The client's stream has ended, and with it each worker's claims.
close :: Roster -> STM ()
close roster = do
  tell roster Closed
  list <- readTVar (rosterList roster)
  forM_ (mapMaybe memberStop (listMembers list)) (\stopping -> putTMVar stopping Nothing)
  writeTVar (rosterList roster) list {listSpoken = False, listMembers = [member {memberAt = Nothing, memberStop = Nothing} | member <- listMembers list]}

-- | What a worker's code is told of a request that failed. A failure that no
-- peer stated, of a reply that cannot be read among them, has no code.
refusalOf :: SomeException -> ClaimRefusal
refusalOf problem = ClaimRefusal (busRequestErrorCode <$> fromException problem) (wordsOf problem)

-- | Ends an attempt an earlier run of the program left behind. How it is
-- answered is nobody's to act on: the attempt is over, or the next list shows
-- it again.
endLeftBehind :: Roster -> Integer -> JobHeld -> IO ()
endLeftBehind roster withinMs left = do
  context <- traceContext <$> freshTrace
  end <- atomically (newEnd (JobSettleCommandFailedJobSettleCommand unsaid) context)
  void (say (rosterWire roster) (rosterClock roster) (Waits withinMs (rosterAgainMs roster)) (pure False) end)
  where
    unsaid =
      (failed (jobHeldJobId left) (jobHeldAttempt left) (jobError "The program that was doing this job ended without saying how it went."))
        { failedJobSettleCommandFailureClass = Just FailureClassTransient
        }

-- | What the saying of the lists knows.
data Speaking = Speaking
  { speakingConnection :: ConnectionState,
    speakingSaid :: Maybe (Said, Async (Either SomeException [JobHeld])),
    speakingAgain :: Maybe (Async ()),
    -- | The attempts of an earlier run that are being ended, and those that a
    -- list whose answer is still to be told showed.
    speakingEnding :: [Async ()],
    speakingLeftBehind :: [JobHeld],
    speakingAnswered :: Bool
  }

data Event
  = Connection ConnectionState
  | Answer Said (Either SomeException [JobHeld])
  | EndedOne (Async ())
  | Changed
  | Again

-- | Says the client's lists, while it has a worker's claims to say them for.
-- Each is said in no trace, whoever asked for it.
speak :: Roster -> IO ()
speak roster = withContext Context.empty speaks `onException` atomically (close roster)
  where
    clock = rosterClock roster

    speaks = bracket (Lifetime.newLifetime "the list of workers is said no more") Lifetime.close $ \tasks -> do
      connections <- newTQueueIO
      bracket (atomically (State.relay (Transport.state (rosterTransport roster)) (writeTQueue connections))) atomically $ \_ -> do
        first <- atomically (readTQueue connections)
        turn tasks connections (Speaking first Nothing Nothing [] [] False)

    turn tasks connections now
      | speakingConnection now == ConnectionStateClosed = atomically (close roster)
      | speakingAnswered now && null (speakingEnding now) = do
          -- A list asked for since is as things are by then, and is told when
          -- it is answered.
          atomically $ do
            asked <- listAsked <$> readTVar (rosterList roster)
            unless asked (tell roster Listed)
          turn tasks connections now {speakingAnswered = False, speakingLeftBehind = []}
      | otherwise = do
          next <- maybe (atomically (toSay roster (speakingConnection now == ConnectionStateOpen))) (const (pure Nothing)) (speakingSaid now)
          said <- maybe (pure now) (saying tasks now) next
          over <- if isNothing (speakingSaid said) && null (speakingEnding said) then atomically (ends roster) else pure False
          unless over (atomically (event connections said) >>= heard tasks said >>= turn tasks connections)

    saying tasks now list = do
      mapM_ cancel (speakingAgain now)
      answer <-
        Lifetime.start tasks . trySync $
          jobRegisterWorkersResultResponseHeld . jobRegisterWorkersResultResponse
            <$> Bus.request (rosterWire roster) JobRegisterWorkersOperation (saidCommand list) (Just (saidWithinMs list))
      pure now {speakingSaid = Just (list, answer), speakingAgain = Nothing, speakingAnswered = False}

    event connections now =
      asum
        ( [Connection <$> readTQueue connections]
            ++ [Answer list <$> waitSTM answer | Just (list, answer) <- [speakingSaid now]]
            ++ [EndedOne ending <$ waitSTM ending | ending <- speakingEnding now]
            ++ [Changed <$ (readTVar (rosterChanged roster) >>= check >> writeTVar (rosterChanged roster) False)]
            ++ [Again <$ waitSTM timer | Just timer <- [speakingAgain now]]
        )

    heard tasks now what = case what of
      Connection connection -> do
        atomically (tell roster Dropped >> ask roster)
        pure now {speakingConnection = connection, speakingAnswered = False}
      Answer list outcome -> answered tasks now {speakingSaid = Nothing} list outcome
      EndedOne ending -> pure now {speakingEnding = filter (/= ending) (speakingEnding now)}
      Changed -> pure now
      Again -> do
        atomically (ask roster)
        pure now {speakingAgain = Nothing}

    answered tasks now list outcome = do
      atomically (forM_ (saidStops list) (\stopping -> putTMVar stopping (either (const Nothing) Just outcome)))
      case outcome of
        Right held -> do
          given <- atomically (map (workerId . memberWorker) . listMembers <$> readTVar (rosterList roster))
          let left = [one | one <- held, jobHeldWorker one `notElem` given, one `notElem` speakingLeftBehind now]
          ending <- mapM (Lifetime.start tasks . endLeftBehind roster (saidWithinMs list)) left
          pure
            now
              { speakingEnding = speakingEnding now ++ ending,
                speakingLeftBehind = speakingLeftBehind now ++ left,
                speakingAnswered = speakingConnection now == ConnectionStateOpen
              }
        Left problem
          -- The client closes, which its claims see for themselves. A list
          -- said for a stop alone is said once, and nobody is told of its
          -- failure.
          | not (saidTakes list) || failedAs BusRequestClosed problem -> pure now
          | otherwise -> do
              again <- if asksAgainAfter problem then Just <$> after tasks (rosterAgainMs roster) else pure Nothing
              atomically (tell roster (NotTaken (refusalOf problem)))
              pure now {speakingAgain = again}

    after tasks ms = do
      from <- Bus.requestNow clock
      Lifetime.start tasks (Bus.requestWaitUntil clock (from + ms * 1000000))
