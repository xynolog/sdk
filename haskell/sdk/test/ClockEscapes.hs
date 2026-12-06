{-# LANGUAGE OverloadedStrings #-}

-- | Nothing in the library waits, measures an interval or draws a jitter
-- outside what its caller controls. Each wait and each monotonic reading is
-- the RetryOptions a maker was handed, each draw its retryRandom, and each
-- deadline such a wait raced against the work, never http-client's own. A
-- reading of the wall clock is no wait, and passes. The census reads the
-- library's sources and refuses each name bare or qualified, since an import
-- renames no function:
--
-- * an import of a module that keeps time or draws of its own: GHC.Clock,
--   System.Clock, System.Timeout, System.Random and those under it,
--   Control.Concurrent.Thread.Delay;
-- * a wait or a monotonic reading on the system's clock: threadDelay,
--   registerDelay, registerTimeout, getMonotonicTime, getMonotonicTimeNSec;
-- * a draw from a random source no caller gave: randomIO, randomRIO,
--   newStdGen, initStdGen, getStdGen, globalStdGen, mkStdGen, newQCGen;
-- * a deadline of http-client's own: responseTimeoutMicro,
--   responseTimeoutDefault, a manager of its default settings
--   (newTlsManager, getGlobalManager), and a manager built (newManager,
--   newTlsManagerWith) in a source that gives fewer managers
--   managerResponseTimeout = responseTimeoutNone than it builds.
module ClockEscapes (clockEscapes, clockEscapesCensus) where

import Control.Monad (unless)
import Data.ByteString qualified as Bytes
import Data.Char (isAlphaNum, isUpper)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8)

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

refusedModules :: [Text]
refusedModules = ["GHC.Clock", "System.Clock", "System.Timeout", "System.Random", "Control.Concurrent.Thread.Delay"]

-- Each name refused wherever it is named, with why.
refusedNames :: [(Text, Text)]
refusedNames =
  [(name, "waits or reads time on the system's clock: keep it on the RetryOptions it was handed") | name <- ["threadDelay", "registerDelay", "registerTimeout", "getMonotonicTime", "getMonotonicTimeNSec"]]
    ++ [(name, "draws from a random source no caller gave: draw with the retryRandom it was handed") | name <- ["randomIO", "randomRIO", "newStdGen", "initStdGen", "getStdGen", "globalStdGen", "mkStdGen", "newQCGen"]]
    ++ [(name, "keeps a deadline of http-client's own: race the work against a wait on the caller's clock") | name <- ["responseTimeoutMicro", "responseTimeoutDefault", "newTlsManager", "getGlobalManager"]]

managerMakers :: [Text]
managerMakers = ["newManager", "newTlsManagerWith"]

-- | The source as code: each comment and the inside of each string and
-- character literal blanked, each line where it was.
asCode :: String -> String
asCode = scan ' '
  where
    scan _ ('{' : '-' : rest) = block (1 :: Int) rest
    scan before ('-' : '-' : rest)
      | not (symbol before), after <- dropWhile (== '-') rest, all (not . symbol) (take 1 after) = scan '\n' (dropWhile (/= '\n') after)
    scan _ ('"' : rest) = '"' : '"' : string rest
    scan before ('\'' : rest)
      | not (identifier before), Just after <- character rest = '\'' : '\'' : scan '\'' after
    scan _ (next : rest) = next : scan next rest
    scan _ [] = []
    block depth ('-' : '}' : rest) = if depth == 1 then scan ' ' rest else block (depth - 1) rest
    block depth ('{' : '-' : rest) = block (depth + 1) rest
    block depth ('\n' : rest) = '\n' : block depth rest
    block depth (_ : rest) = block depth rest
    block _ [] = []
    string ('\\' : escaped : rest) = [escaped | escaped == '\n'] ++ string rest
    string ('"' : rest) = scan '"' rest
    string ('\n' : rest) = '\n' : string rest
    string (_ : rest) = string rest
    string [] = []
    character ('\\' : _ : rest) = case break (== '\'') rest of
      (_, '\'' : after) -> Just after
      _ -> Nothing
    character (_ : '\'' : after) = Just after
    character _ = Nothing
    identifier next = isAlphaNum next || next == '_' || next == '\''
    symbol next = next `elem` ("!#$%&*+./<=>?@\\^|-~:" :: String)

-- | Each line of a source that names what waits, measures or draws outside
-- what the library's caller controls: its number, the name as written, and why.
clockEscapes :: Text -> [(Int, Text, Text)]
clockEscapes source =
  [ found
  | (number, line) <- zip [1 ..] (Text.lines code),
    found <- [(number, named, why) | Just (named, why) <- [refusedImport line]] ++ concatMap (refusedWord number) (wordsOf line)
  ]
  where
    code = Text.pack (asCode (Text.unpack source))
    wordsOf = filter (not . Text.null) . Text.split (\next -> not (isAlphaNum next || next `elem` ("_'." :: String)))
    nameOf = last . Text.splitOn "."
    built = length [() | word <- wordsOf code, nameOf word `elem` managerMakers]
    unbuilt = built > Text.count "managerResponseTimeout = responseTimeoutNone" (Text.unwords (Text.words code))
    refusedWord number word = case lookup (nameOf word) refusedNames of
      Just why -> [(number, word, why)]
      Nothing -> [(number, word, "builds a manager this source does not give managerResponseTimeout = responseTimeoutNone") | unbuilt, nameOf word `elem` managerMakers]
    refusedImport line = case Text.words line of
      "import" : rest -> case filter (\word -> maybe False (isUpper . fst) (Text.uncons word)) rest of
        imported : _
          | any (\refused -> imported == refused || (refused <> ".") `Text.isPrefixOf` imported) refusedModules ->
              Just (imported, "is a module that keeps time or draws of its own: keep time on the RetryOptions it was handed")
        _ -> Nothing
      _ -> Nothing

sample :: Text
sample =
  Text.unlines
    [ "import GHC.Clock (getMonotonicTimeNSec)",
      "import System.Timeout qualified as T",
      "import qualified System.Random.Stateful as R",
      "import Control.Concurrent (forkIO, threadDelay)",
      "wait = threadDelay 5 >> Conc.registerDelay 5 >> T.timeout 5 work",
      "drawn = R.uniformM R.globalStdGen >> randomRIO (0, 1) >> newStdGen",
      "-- threadDelay in a comment {- threadDelay -}",
      "quoted = \"threadDelay\" <> show 'x' <> foldl' f z '\\''",
      "manager = newManager settings {managerResponseTimeout = responseTimeoutMicro 5}",
      "kept = getGlobalManager >>= \\held -> newTlsManager",
      "stamp = getCurrentTime >>= \\now -> getMonotonicTime",
      "{- a block that",
      "   names threadDelay -} waited = retryWaitUntil clock due >> race work wait"
    ]

shown :: [(Int, Text)]
shown =
  [ (1, "GHC.Clock"),
    (1, "getMonotonicTimeNSec"),
    (2, "System.Timeout"),
    (3, "System.Random.Stateful"),
    (4, "threadDelay"),
    (5, "threadDelay"),
    (5, "Conc.registerDelay"),
    (6, "R.globalStdGen"),
    (6, "randomRIO"),
    (6, "newStdGen"),
    (9, "newManager"),
    (9, "responseTimeoutMicro"),
    (10, "getGlobalManager"),
    (10, "newTlsManager"),
    (11, "getMonotonicTime")
  ]

keepsNoDeadline :: Text
keepsNoDeadline =
  Text.unlines
    [ "pool = newManager settings {managerResponseTimeout = responseTimeoutNone}",
      "asked = template {responseTimeout = responseTimeoutNone}"
    ]

-- | Holds every source of the library to the census, once the census reads
-- what it is shown.
clockEscapesCensus :: [FilePath] -> IO ()
clockEscapesCensus library = do
  let seen = [(number, named) | (number, named, _) <- clockEscapes sample]
  require ("the clock census misreads its sample: " ++ show seen) (seen == shown)
  require "the clock census refuses a manager that keeps no deadline of its own" (null (clockEscapes keepsNoDeadline))
  require "the clock census read no source" (not (null library))
  found <-
    concat
      <$> mapM
        (\path -> map (\(number, named, why) -> path ++ ":" ++ show number ++ ": " ++ Text.unpack named ++ " " ++ Text.unpack why) . clockEscapes . decodeUtf8 <$> Bytes.readFile path)
        library
  require ("the library waits, measures or draws outside what its caller controls:\n" ++ unlines found) (null found)
  putStrLn "PASS the library waits, measures and draws only on what its caller hands it"
