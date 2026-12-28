module SettleCases (settleCases) where

import Control.Concurrent.Async (concurrently_, withAsync)
import Control.Concurrent.STM
import Control.Monad (replicateM_, unless)
import ControlledTime qualified as Time
import Foreign.C.Types (CInt (..), CUInt (..))
import System.Timeout (timeout)

foreign import ccall safe "usleep" sleepInTheSystem :: CUInt -> IO CInt

settleCases :: IO ()
settleCases = do
  cameBack <- newTVarIO False
  withAsync (sleepInTheSystem 20000 >> atomically (writeTVar cameBack True)) $ \_ -> do
    Time.settle
    waited <- readTVarIO cameBack
    unless waited (ioError (userError "settled while a thread was in a system call"))
  let settling = replicateM_ 100 Time.settle
  both <- timeout 10000000 (concurrently_ settling settling)
  unless (both == Just ()) (ioError (userError "two threads that settle at once wait for each other"))
  putStrLn "PASS settling waits for a thread in a system call, and two threads settle at once"
