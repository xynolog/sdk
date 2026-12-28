module ControlledTime (ControlledTime, newTime, now, waitUntil, awaitDue, awaited, settle, advance, leap, within, failingIfHung) where

import Control.Concurrent (yield)
import Control.Concurrent.STM
import Control.Exception (BlockedIndefinitelyOnMVar (..), BlockedIndefinitelyOnSTM (..), Handler (..), bracket, bracket_, catches)
import Control.Monad (unless, when)
import Data.Map.Strict qualified as Map
import Foreign.C.Types (CInt (..))

foreign import ccall unsafe "xynolog_test_count_begins" countBegins :: IO ()

foreign import ccall unsafe "xynolog_test_count_ends" countEnds :: IO ()

foreign import ccall safe "xynolog_test_running_threads" runningThreads :: IO CInt

data ControlledTime = ControlledTime (TVar Integer) (TVar Integer) (TVar (Map.Map Integer Integer))

newTime :: IO ControlledTime
newTime = atomically (ControlledTime <$> newTVar 0 <*> newTVar 0 <*> newTVar Map.empty)

now :: ControlledTime -> IO Integer
now (ControlledTime clock _ _) = readTVarIO clock

waitUntil :: ControlledTime -> Integer -> IO ()
waitUntil (ControlledTime clock counter waiting) due =
  bracket
    ( atomically $ do
        key <- readTVar counter
        writeTVar counter (key + 1)
        modifyTVar' waiting (Map.insert key due)
        pure key
    )
    (\key -> atomically (modifyTVar' waiting (Map.delete key)))
    (\_ -> atomically (readTVar clock >>= check . (>= due)))

-- Wait until some worker waits for exactly this instant. Unlike settle, this
-- does not depend on how the worker's threads look on the way there.
awaitDue :: ControlledTime -> Integer -> IO ()
awaitDue (ControlledTime _ _ waiting) due = atomically (readTVar waiting >>= check . elem due . Map.elems)

-- How many workers wait for an instant.
awaited :: ControlledTime -> IO Int
awaited (ControlledTime _ _ waiting) = Map.size <$> readTVarIO waiting

-- Settle the real IO runtime; no elapsed time and no fixed number of yields
-- stand in for a worker reaching its next blocking wait. The threads are
-- counted at one moment, not asked one after another: one that has been asked
-- can be woken by one that has not, which then stops before its turn. One in a
-- system call, for random bytes say, has not stopped.
settle :: IO ()
settle = do
  running <- bracket_ countBegins countEnds runningThreads
  unless (running == 0) (yield >> settle)

advance :: ControlledTime -> Integer -> IO ()
advance time@(ControlledTime clock _ waiting) nanoseconds = do
  when (nanoseconds < 0) (ioError (userError "controlled clock cannot go backwards"))
  settle
  target <- (+ nanoseconds) <$> now time
  let step = do
        next <- atomically $ do
          current <- readTVar clock
          deadlines <- Map.elems <$> readTVar waiting
          let due = filter (\deadline -> deadline > current && deadline <= target) deadlines
          pure (case due of [] -> Nothing; _ -> Just (minimum due))
        case next of
          Nothing -> atomically (writeTVar clock target) >> settle
          Just due -> atomically (writeTVar clock due) >> settle >> step
  step

-- | The clock is at once so many nanoseconds on: whoever waits for an instant
-- on the way wakes late.
leap :: ControlledTime -> Integer -> IO ()
leap (ControlledTime clock _ _) nanoseconds = atomically (modifyTVar' clock (+ nanoseconds)) >> settle

-- | action, failed as `what` hung once it waits on what nothing left can
-- give: every thread is blocked, none of them on real I/O or a real timer,
-- so the runtime finds the waits unreachable and ends them. Nothing waits on
-- the wall clock, and a slow host only makes the action slower. A thread
-- that never blocks is no hang this sees.
failingIfHung :: String -> IO a -> IO a
failingIfHung what action =
  action
    `catches` [ Handler (\BlockedIndefinitelyOnSTM -> hung),
                Handler (\BlockedIndefinitelyOnMVar -> hung)
              ]
  where
    hung = ioError (userError (what ++ " hung: it waits on what nothing left can give"))

-- | Whether probe comes to hold, tried once settled and after each of a
-- hundred moves of the clock by step nanoseconds.
within :: ControlledTime -> Integer -> IO Bool -> IO Bool
within time step probe = go (100 :: Int)
  where
    go left = do
      settle
      held <- probe
      if held || left == 0 then pure held else advance time step >> go (left - 1)
