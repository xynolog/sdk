-- | The job a state unit delegated last: whether it is under way, the job as
-- it stands and then as it ended, and why it ended without completing.
--
-- The job is held from the queue's answer to its creation, and stays once it
-- has ended, until it is dismissed or the next is asked for. A job asked for
-- before the last goes on, and is shown no more.
module Xynolog.Internal.Delegated (Delegated, newDelegated, underWay, job, failure, request, dismiss, complete) where

import Control.Concurrent.STM
import Control.Exception (Handler (..), catches)
import Control.Monad (forM_, unless, void, when)
import Control.Monad.IO.Class (liftIO)
import Streaming.Prelude qualified as Stream
import Xynolog.Internal.Delegation (DelegationFailure (..))
import Xynolog.Internal.Running (Running, withReports)
import Xynolog.Internal.StateTasks (Tasks)
import Xynolog.Internal.StateTasks qualified as Tasks
import Xynolog.Internal.StateValue (StateValue)
import Xynolog.Internal.StateValue qualified as State
import Xynolog.Types (Job, JobComplete)

data Delegated way = Delegated
  { idle :: way,
    -- | What the unit says of the job that is under way.
    underWay :: StateValue way,
    -- | The job asked for last, as the queue has it and then as it ended.
    job :: StateValue (Maybe Job),
    -- | Why the last job ended without completing, or could be followed no
    -- further.
    failure :: StateValue (Maybe DelegationFailure),
    -- | How many were asked for: the last is the one shown.
    asked :: TVar Integer
  }

newDelegated :: way -> STM (Delegated way)
newDelegated none = Delegated none <$> State.newStateValue none <*> State.newStateValue Nothing <*> State.newStateValue Nothing <*> newTVar 0

-- | Asks for a job, and shows it in place of the one before, as under way until
-- it ends. The asking is made ready on the caller's own thread, so jobs asked
-- for one after another are sent in that order.
request :: Tasks -> Delegated way -> way -> IO (Running Job JobComplete) -> IO ()
request tasks delegated way asking = do
  running <- asking
  turn <- atomically $ do
    over <- Tasks.closed tasks
    if over
      then pure Nothing
      else do
        modifyTVar' (asked delegated) (+ 1)
        State.update (underWay delegated) way
        State.update (job delegated) Nothing
        State.update (failure delegated) Nothing
        Just <$> readTVar (asked delegated)
  forM_ turn $ \number -> do
    let whileLast change = atomically (readTVar (asked delegated) >>= \latest -> when (latest == number) change)
        ended why = whileLast $ do
          mapM_ (State.update (failure delegated) . Just) why
          State.update (underWay delegated) (idle delegated)
        follows = do
          withReports running (void . Stream.mapM_ (liftIO . whileLast . State.update (job delegated) . Just))
          ended Nothing
    Tasks.fork tasks $
      follows
        `catches` [ Handler (ended . Just . DelegationFailureJob),
                    Handler (ended . Just . DelegationFailureBusRequest),
                    Handler (ended . Just . DelegationFailureTransport)
                  ]

-- | Shows the last job no more, nor why it ended.
dismiss :: Tasks -> Delegated way -> STM ()
dismiss tasks delegated =
  Tasks.closed tasks >>= \over -> unless over (State.update (job delegated) Nothing >> State.update (failure delegated) Nothing)

-- | Nothing is under way any more. The job is left as it was seen last.
complete :: Delegated way -> STM ()
complete delegated = do
  State.update (underWay delegated) (idle delegated)
  State.complete (underWay delegated)
  State.complete (job delegated)
  State.complete (failure delegated)
