{-# LANGUAGE OverloadedStrings #-}

module StateUnitCases (stateUnitCases) where

import Control.Concurrent.STM
import Control.Exception (bracket)
import Control.Monad (forM_, unless)
import Data.Aeson (FromJSON, Result (..), Value (..), fromJSON, toJSON)
import Data.Aeson.Key (Key)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Streaming.Prelude qualified as Stream
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.State.SessionSignals qualified as Signals
import Xynolog.StateValue qualified as State

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

-- | The argument @key@ of an invoked step.
argument :: Key -> KM.KeyMap Value -> IO Value
argument key args = maybe (ioError (userError ("a notice step's arguments state no " ++ show key))) pure (KM.lookup key args)

decode :: (FromJSON result) => Value -> IO result
decode value = case fromJSON value of Error diagnostic -> ioError (userError diagnostic); Success result -> pure result

stateUnitCases :: FilePath -> IO ()
stateUnitCases protocol = do
  rows <- ProtocolData.clientStateUnitsTableCases <$> ProtocolData.clientStateUnits protocol
  let unit = ProtocolData.clientStateUnitsCasesItemUnit
      supported = ["mark", "yield", "gather", "match", "beckon", "jobs", "hoverDwell", "search", "sessionSignals"]
  require "shared state-unit table added a unit with no native behavior runner" (all ((`elem` supported) . unit) rows)
  require "shared state-unit table lost a native behavior family" (all (\name -> any ((== name) . unit) rows) supported)
  let cases = [row | row <- rows, unit row == "sessionSignals"]
  require "the shared state-unit table lost session notices" (not (null cases))
  forM_ cases $ \row -> bracket Signals.newSessionSignals Signals.dispose $ \signals -> do
    let values =
          Map.fromList
            [ ("sessionEnded", toJSON <$> State.current (Signals.sessionEnded signals)),
              ("permissionDenied", toJSON <$> State.current (Signals.permissionDenied signals)),
              ("kbIdentityConflict", toJSON <$> State.current (Signals.kbIdentityConflict signals))
            ]
        ended :: Map.Map Text (IO Bool)
        ended =
          Map.fromList
            [ ("sessionEnded", State.watch (Signals.sessionEnded signals) (fmap (const True) . Stream.toList_)),
              ("permissionDenied", State.watch (Signals.permissionDenied signals) (fmap (const True) . Stream.toList_)),
              ("kbIdentityConflict", State.watch (Signals.kbIdentityConflict signals) (fmap (const True) . Stream.toList_))
            ]
        invoke name args = case name of
          "notifySessionEnded" -> argument "reason" args >>= decode >>= atomically . Signals.notifySessionEnded signals
          "notifyPermissionDenied" -> argument "detail" args >>= decode >>= atomically . Signals.notifyPermissionDenied signals
          "notifyKbIdentityConflict" -> argument "conflict" args >>= decode >>= atomically . Signals.notifyKbIdentityConflict signals
          "acknowledgeSessionEnded" -> atomically (Signals.acknowledgeSessionEnded signals)
          "acknowledgePermissionDenied" -> atomically (Signals.acknowledgePermissionDenied signals)
          "acknowledgeKbIdentityConflict" -> atomically (Signals.acknowledgeKbIdentityConflict signals)
          _ -> ioError (userError "unimplemented shared notice action")
    forM_ (ProtocolData.clientStateUnitsCasesItemSteps row) $ \step -> case step of
      ProtocolData.ClientStateUnitsStepsItemInvoke invoked ->
        invoke (ProtocolData.clientStateUnitsInvokeInvoke invoked) (ProtocolData.clientStateUnitsInvokeArgs invoked)
      ProtocolData.ClientStateUnitsStepsItemExpect expected -> case KM.lookup "unit" (ProtocolData.clientStateUnitsExpectExpect expected) of
        Just properties -> forM_ (KM.toList properties) $ \(key, value) -> do
          readValue <- maybe (ioError (userError "notice case asks for an unknown observation")) pure (Map.lookup (Key.toText key) values)
          actual <- atomically readValue
          require "session notice differs from the shared state-unit case" (actual == value)
        Nothing -> ioError (userError "notice expectation names no unit")
      ProtocolData.ClientStateUnitsStepsItemDispose disposed
        | ProtocolData.clientStateUnitsDisposeDispose disposed == "unit" -> Signals.dispose signals
      ProtocolData.ClientStateUnitsStepsItemEnded names -> case KM.lookup "unit" (ProtocolData.clientStateUnitsEndedEnded names) of
        Just observations -> forM_ observations $ \name -> do
          readEnded <- maybe (ioError (userError "unknown ended notice")) pure (Map.lookup name ended)
          require "disposed session-notice observation did not end" =<< readEnded
        Nothing -> ioError (userError "ended names no unit")
      _ -> ioError (userError "unimplemented shared notice step")
  putStrLn "PASS every shared sessionSignals state-unit case"
