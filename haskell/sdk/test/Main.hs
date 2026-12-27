module Main (main) where

import ActorCases (actorCases)
import Control.Exception (SomeException, try)
import GHC.Clock (getMonotonicTimeNSec)
import GHC.IO.Encoding (setFileSystemEncoding, utf8)
import System.Environment (getArgs)

main :: IO ()
main = do
  setFileSystemEncoding utf8
  arguments <- getArgs
  case arguments of
    [root, times] -> do
      began <- getMonotonicTimeNSec
      ended <- mapM (\_ -> try (actorCases (root ++ "/protocol"))) [1 .. read times :: Int] :: IO [Either SomeException ()]
      over <- getMonotonicTimeNSec
      let bad = [problem | Left problem <- ended]
      putStrLn ("runs " ++ show (length ended) ++ " failed " ++ show (length bad) ++ " in " ++ show ((over - began) `div` 1000000000) ++ " s")
      mapM_ (putStrLn . ("  " ++) . take 200 . show) bad
    _ -> pure ()
