{-# LANGUAGE OverloadedStrings #-}

module FlowCases (flowCases) where

import Control.Concurrent.STM
import Control.Exception (bracket)
import Control.Monad (forM_, unless)
import ControlledTime qualified as Time
import Data.Aeson (FromJSON, Result (..), Value (..), fromJSON, toJSON)
import Data.Aeson.Key (Key)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Data.Text qualified as Text
import Streaming.Prelude qualified as Stream
import System.Timeout (timeout)
import Xynolog.Channels (Channel (BeckonHover), channelName)
import Xynolog.Internal.Generated.TimingValues (timingValues)
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Retry (RetryOptions (..))
import Xynolog.State.HoverDwell qualified as Hover
import Xynolog.State.Search qualified as Search
import Xynolog.StateValue qualified as State
import Xynolog.Timing qualified as Timing

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

decode :: (FromJSON result) => Value -> IO result
decode value = case fromJSON value of Error diagnostic -> ioError (userError diagnostic); Success result -> pure result

-- | The argument @key@ of an invoked step.
argument :: Key -> KM.KeyMap Value -> IO Value
argument key args = maybe (ioError (userError ("a flow step's arguments state no " ++ show key))) pure (KM.lookup key args)

-- | The value of the timing @name@.
timingNamed :: Text -> Rational
timingNamed name = case toJSON timingValues of
  Object timings | Just (Number value) <- KM.lookup (Key.fromText name) timings -> toRational value
  _ -> error ("no timing " ++ Text.unpack name)

-- | How long a step passes, in milliseconds.
duration :: ProtocolData.ClientStateUnitsPass -> Rational
duration (ProtocolData.ClientStateUnitsPassInteger milliseconds) = toRational milliseconds
duration (ProtocolData.ClientStateUnitsPassObject stated) =
  timingNamed (ProtocolData.clientStateUnitsObjectTiming stated) * maybe 1 toRational (ProtocolData.clientStateUnitsObjectTimes stated)
    + maybe 0 toRational (ProtocolData.clientStateUnitsObjectPlusMs stated)

data Subject = Subject
  { invoke :: Text -> KM.KeyMap Value -> IO (),
    observations :: Map.Map Text (STM Value),
    endings :: Map.Map Text (IO Bool),
    heard :: IO Value,
    searched :: IO Value,
    answer :: Int -> Maybe [Text] -> IO (),
    close :: IO ()
  }

flowCases :: FilePath -> IO ()
flowCases protocol = do
  table <- ProtocolData.clientStateUnits protocol
  let rows = [row | row <- ProtocolData.clientStateUnitsTableCases table, ProtocolData.clientStateUnitsCasesItemUnit row `elem` ["hoverDwell", "search"]]
  require "shared flow cases are absent" (not (null rows))
  forM_ rows $ \row -> do
    outcome <- timeout 10000000 $ do
      time <- Time.newTime
      inputs <- maybe (ioError (userError "a flow case makes no unit")) pure (KM.lookup "unit" (ProtocolData.clientStateUnitsCasesItemMade row))
      let clock = RetryOptions (Time.now time) (Time.waitUntil time) (pure 0)
          made = case ProtocolData.clientStateUnitsCasesItemUnit row of
            "hoverDwell" -> do
              notes <- newTVarIO []
              delay <- maybe (ioError (userError "a hover case makes its unit with no delay")) (pure . duration) (ProtocolData.clientStateUnitsMadeValueDelayMs inputs)
              unit <- Hover.newHoverDwell clock (round delay) $ \identity ->
                atomically (modifyTVar' notes (++ [toJSON identity]))
              pure
                Subject
                  { invoke = \name args -> case name of
                      "enter" -> argument "annotationId" args >>= decode >>= Hover.enter unit
                      "leave" -> Hover.leave unit
                      _ -> ioError (userError "unknown hover action"),
                    observations = Map.empty,
                    endings = Map.empty,
                    heard = atomically $ do
                      items <- readTVar notes
                      writeTVar notes []
                      pure (toJSON [KM.fromList [("channel", String (channelName BeckonHover)), ("payload", Object (KM.singleton "annotationId" item))] | item <- items]),
                    searched = pure (toJSON ([] :: [Text])),
                    answer = \_ _ -> ioError (userError "hover has no search"),
                    close = Hover.dispose unit
                  }
            "search" -> do
              queries <- newTVarIO []
              streams <- newTVarIO []
              let source text publish = do
                    queue <- newTQueueIO
                    atomically $ do modifyTVar' queries (++ [text]); modifyTVar' streams (++ [queue])
                    let next = atomically (readTQueue queue) >>= publish >> next
                    next
                  debounce = fromMaybe Timing.searchDebounceMs (ProtocolData.clientStateUnitsMadeValueDebounceMs inputs)
                  initial = fromMaybe "" (ProtocolData.clientStateUnitsMadeValueInitialQuery inputs)
              unit <- Search.newSearchPipeline clock debounce initial source
              pure
                Subject
                  { invoke = \name args -> case name of
                      "setQuery" -> argument "value" args >>= decode >>= Search.setQuery unit
                      _ -> ioError (userError "unknown search action"),
                    observations = Map.fromList [("query", toJSON <$> State.current (Search.query unit)), ("state", toJSON <$> State.current (Search.state unit))],
                    endings = Map.fromList [("query", State.watch (Search.query unit) (fmap (const True) . Stream.toList_)), ("state", State.watch (Search.state unit) (fmap (const True) . Stream.toList_))],
                    heard = pure (toJSON ([] :: [Value])),
                    searched = toJSON <$> readTVarIO queries,
                    answer = \index results -> do
                      queues <- readTVarIO streams
                      case drop index queues of { queue : _ -> atomically (writeTQueue queue results); [] -> ioError (userError "unknown shared search") },
                    close = Search.dispose unit
                  }
            _ -> ioError (userError "unknown flow subject")
      bracket made close $ \subject -> do
        Time.settle
        forM_ (ProtocolData.clientStateUnitsCasesItemSteps row) $ \step -> do
          case step of
            ProtocolData.ClientStateUnitsStepsItemString -> pure ()
            ProtocolData.ClientStateUnitsStepsItemInvoke invoked ->
              invoke subject (ProtocolData.clientStateUnitsInvokeInvoke invoked) (ProtocolData.clientStateUnitsInvokeArgs invoked)
            ProtocolData.ClientStateUnitsStepsItemPass passed ->
              Time.advance time (round (duration (ProtocolData.clientStateUnitsStepsItemPassPass passed) * 1000000))
            ProtocolData.ClientStateUnitsStepsItemHeard expected ->
              require "hover signal differs from shared case" . (== toJSON (ProtocolData.clientStateUnitsHeardHeard expected)) =<< heard subject
            ProtocolData.ClientStateUnitsStepsItemSearched expected ->
              require "search queries differ from shared case" . (== toJSON (ProtocolData.clientStateUnitsSearchedSearched expected)) =<< searched subject
            ProtocolData.ClientStateUnitsStepsItemAnswerSearch answered ->
              answer
                subject
                (fromInteger (ProtocolData.clientStateUnitsAnswerSearchAnswerSearch answered))
                (ProtocolData.clientStateUnitsAnswerSearchResults answered)
            ProtocolData.ClientStateUnitsStepsItemDispose disposed
              | ProtocolData.clientStateUnitsDisposeDispose disposed == "unit" -> close subject
            ProtocolData.ClientStateUnitsStepsItemEnded expected -> case KM.lookup "unit" (ProtocolData.clientStateUnitsEndedEnded expected) of
              Just names -> forM_ names $ \name -> do
                ended <- maybe (ioError (userError "unknown ended flow observation")) pure (Map.lookup name (endings subject))
                require "flow observation did not end" =<< ended
              Nothing -> ioError (userError "flow ending names no unit")
            ProtocolData.ClientStateUnitsStepsItemExpect expected -> case KM.lookup "unit" (ProtocolData.clientStateUnitsExpectExpect expected) of
              Just properties -> forM_ (KM.toList properties) $ \(key, value) -> do
                getter <- maybe (ioError (userError "unknown flow observation")) pure (Map.lookup (Key.toText key) (observations subject))
                require ("flow observation differs: " ++ show row ++ " at " ++ show key) . (== value) =<< atomically getter
              Nothing -> ioError (userError "flow expectation names no unit")
            _ -> ioError (userError "unknown shared flow step")
          Time.settle
    require ("flow case did not settle: " ++ show row) (outcome == Just ())
  putStrLn "PASS every shared hoverDwell and search state-unit case on the controlled clock"
