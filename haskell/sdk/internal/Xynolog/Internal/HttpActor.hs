{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Xynolog.Internal.HttpActor (runActor) where

import Control.Concurrent.Async (Async, cancel, waitCatchSTM)
import Control.Concurrent.STM
import Control.Exception (SomeAsyncException, SomeException (..), bracket, catch, finally, fromException, throwIO, try)
import Control.Monad (forM_, unless, void, when)
import Data.Aeson (Result (..), Value (..), fromJSON)
import Data.ByteString qualified as Bytes
import Data.ByteString.Char8 qualified as Char8
import Data.Char (isSpace, toLower)
import Data.Map.Strict qualified as Map
import Data.Maybe (isNothing)
import Data.Sequence (Seq, (|>))
import Data.Sequence qualified as Seq
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Typeable (typeOf)
import Network.HTTP.Client (brRead, responseBody, responseHeaders, responseStatus)
import Network.HTTP.Types (statusCode)
import OpenTelemetry.Context.ThreadLocal (getContext)
import Xynolog.Channels (scopedChannels)
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors
import Xynolog.Http.Routes
import Xynolog.Internal.BusLog qualified as BusLog
import Xynolog.Internal.Http
import Xynolog.Internal.Sse qualified as SSE
import Xynolog.Internal.StateValue qualified as State
import Xynolog.Internal.StreamFrame qualified as StreamFrame
import Xynolog.Internal.Telemetry qualified as Telemetry
import Xynolog.Internal.Transport qualified as Transport
import Xynolog.Retry qualified as Retry
import Xynolog.Timing qualified as Timing
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Types

-- | A stream's reader, its opening, and whether a handoff retired it: a
-- retired stream is still read for lingerMs after its replacement opened.
data Connection = Connection (Async ()) (TMVar (Either HttpFailure ())) (TVar Bool)

-- | The ids of the events delivered last, and of those a stream's reader is
-- delivering.
data Seen = Seen (TVar (Seq Text)) (TVar (Set.Set Text))

done :: Connection -> STM ()
done (Connection worker _ _) = void (waitCatchSTM worker)

stop :: Connection -> IO ()
stop (Connection worker _ _) = cancel worker

retire :: Connection -> IO ()
retire (Connection _ _ retired) = atomically (writeTVar retired True)

runActor :: Http -> IO ()
runActor http = do
  seen <- Seen <$> newTVarIO Seq.empty <*> newTVarIO Set.empty
  let reportFatal exception@(SomeException cause) = case fromException exception :: Maybe SomeAsyncException of
        Just _ -> throwIO exception
        Nothing ->
          Transport.reportError
            (input http)
            ( TransportError
                Code.TransportError
                ("HTTP stream owner failed (" <> Text.pack (show (typeOf cause)) <> ")")
                Nothing
                Nothing
            )
  loop seen Nothing Nothing (Settings.reconnectMs (httpTiming (options http))) Nothing False
    `catch` reportFatal
    `finally` Transport.dispose (transport http)
  where
    transition next = do
      before <- atomically (State.current (Transport.state (transport http)))
      when (before == ConnectionStateOpen && next /= ConnectionStateOpen && next /= ConnectionStateClosed) (Transport.setState (input http) ConnectionStateReconnecting)
      when
        (next == ConnectionStateOpen && before `elem` [ConnectionStateReconnecting, ConnectionStateDegraded, ConnectionStateUnauthenticated, ConnectionStateInitial])
        (Transport.setState (input http) ConnectionStateConnecting)
      Transport.setState (input http) next
    snapshot = atomically $ do
      (_, scopes, pending, _) <- Transport.subscriptions (input http)
      pure (scopes, pending)
    now = Retry.retryNow (httpTime (options http))
    loop seen live retiring cap outage renewedOutage = do
      token <- currentToken http
      (scopes, pending) <- snapshot
      if token == Nothing
        then do
          forM_ live stop
          forM_ retiring cancel
          transition ConnectionStateUnauthenticated
          pause http (Settings.reconnectMs (httpTiming (options http)))
          loop seen Nothing Nothing (Settings.reconnectMs (httpTiming (options http))) Nothing renewedOutage
        else
          if Set.null (httpGlobalChannels (options http)) && null scopes
            then do
              forM_ live stop
              forM_ retiring cancel
              case live of { Just _ -> transition ConnectionStateReconnecting; Nothing -> pure () }
              atomically $ do
                (_, desired, _, _) <- Transport.subscriptions (input http)
                check (not (null desired))
              loop seen Nothing Nothing cap outage renewedOutage
            else do
              before <- atomically (State.current (Transport.state (transport http)))
              case live of { Nothing -> unless (before == ConnectionStateConnecting) (transition ConnectionStateConnecting); Just _ -> pure () }
              saved <- Map.union <$> readTVarIO (positions http) <*> httpLoadPositions (options http)
              let body =
                    BusSubscribeRequest {busSubscribeRequestClientId = (clientId http), busSubscribeRequestGlobal = (Just (Set.toAscList (httpGlobalChannels (options http)))), busSubscribeRequestPendingReplies = (Just pending), busSubscribeRequestScoped = (Just [BusSubscribeRequestScopedItem {busSubscribeRequestScopedItemChannels = scopedChannels, busSubscribeRequestScopedItemLastEventId = (Map.lookup scope saved), busSubscribeRequestScopedItemScope = scope} | scope <- scopes])}
              connection <- connect seen token body
              let awaitOpen = case connection of
                    Connection worker opened _ ->
                      atomically
                        ( readTMVar opened `orElse` do
                            outcome <- waitCatchSTM worker
                            case outcome of
                              Left exception -> throwSTM exception
                              Right () -> throwSTM (HttpFailure (TransportError Code.TransportError "HTTP stream ended before attachment" Nothing Nothing) False Nothing)
                        )
              outcome <- case live of
                Nothing -> awaitOpen
                Just current -> do
                  raced <- raceOwned http awaitOpen (atomically (done current))
                  case raced of
                    Left opened -> pure opened
                    Right () -> transition ConnectionStateReconnecting >> awaitOpen
              case outcome of
                Left problem -> do
                  stop connection
                  forM_ (httpStatus (failure problem)) (const (Transport.reportError (input http) (failure problem)))
                  active <- case live of
                    Nothing -> pure Nothing
                    Just current -> do
                      ended <- atomically ((done current >> pure True) `orElse` pure False)
                      pure (if ended then Nothing else live)
                  if transportErrorCode (failure problem) == Code.TransportUnauthorized
                    then do
                      forM_ active stop
                      forM_ retiring cancel
                      forM_ token (quarantine http)
                      unless renewedOutage (forM_ token (void . renew http))
                      transition ConnectionStateUnauthenticated
                      loop seen Nothing Nothing (Settings.reconnectMs (httpTiming (options http))) outage True
                    else do
                      case active of { Nothing -> transition ConnectionStateReconnecting; Just _ -> pure () }
                      started <- maybe now pure outage
                      elapsed <- now
                      when (isNothing active && elapsed - started >= Timing.degradedThresholdMs * 1000000) (transition ConnectionStateDegraded)
                      (nextLive, nextOutage) <- recover active cap (retryAfterMs (failure problem)) (if isNothing active then Just started else Nothing)
                      loop seen nextLive retiring (min Timing.maxReconnectMs (cap * 2)) nextOutage renewedOutage
                Right () -> do
                  forM_ retiring cancel
                  draining <- case live of
                    Nothing -> pure Nothing
                    Just current -> do
                      retire current
                      Just <$> spawn http (pause http (Settings.lingerMs (httpTiming (options http))) `finally` stop current)
                  transition ConnectionStateOpen
                  let changed = atomically $ do
                        (_, actual, _, _) <- Transport.subscriptions (input http)
                        check (actual /= scopes)
                        pure actual
                      waitForChange = do
                        actual <- changed
                        pause http (if any (`notElem` scopes) actual then Timing.reconnectDebounceMs else (Settings.lazyRemoveMs (httpTiming (options http))))
                  result <- raceOwned http (atomically (done connection)) waitForChange
                  case result of
                    Left () -> do
                      transition ConnectionStateReconnecting
                      started <- now
                      _ <- recover Nothing (Settings.reconnectMs (httpTiming (options http))) Nothing (Just started)
                      loop seen Nothing draining (min Timing.maxReconnectMs ((Settings.reconnectMs (httpTiming (options http))) * 2)) (Just started) False
                    Right () -> loop seen (Just connection) draining (Settings.reconnectMs (httpTiming (options http))) Nothing False

    recover live cap floorDelay outage = do
      draw <- Retry.retryRandom (httpTime (options http))
      unless (draw >= 0 && draw <= 1) (throwIO Retry.InvalidJitter)
      began <- now
      let due = began + 1000000 * max (ceiling (fromInteger cap * (1 + toRational draw) / 2)) (maybe 0 id floorDelay)
          waitUntil = Retry.retryWaitUntil (httpTime (options http))
          withoutLive started = do
            elapsed <- raceOwned http (waitUntil due) (waitUntil (started + Timing.degradedThresholdMs * 1000000))
            case elapsed of { Left () -> pure (); Right () -> transition ConnectionStateDegraded >> waitUntil due }
            pure (Nothing, Just started)
      case live of
        Nothing -> withoutLive (maybe began id outage)
        Just current -> do
          result <- raceOwned http (waitUntil due) (atomically (done current))
          case result of
            Left () -> pure (live, Nothing)
            Right () -> transition ConnectionStateReconnecting >> now >>= withoutLive

    connect seen token body = do
      opened <- newEmptyTMVarIO
      retired <- newTVarIO False
      worker <- spawn http $ do
        encoded <- jsonBody SubscribeToBus body
        trace <- Telemetry.outgoingHeaders
        asked <- request http SubscribeToBus [] [] token trace encoded
        let consume response = do
              when
                (statusCode (responseStatus response) /= routeStatus SubscribeToBus)
                (refusal http response >>= throwIO)
              let media = Char8.map toLower . Char8.dropWhileEnd isSpace . Char8.dropWhile isSpace . Char8.takeWhile (/= ';')
              unless
                (fmap media (lookup "Content-Type" (responseHeaders response)) == Just (routeMediaType SubscribeToBus))
                (throwIO (HttpFailure (TransportError Code.TransportError "HTTP subscribe did not return an event stream" (Just (routeStatus SubscribeToBus)) Nothing) False Nothing))
              atomically (putTMVar opened (Right ()))
              readChunks retired seen SSE.newParser response
        result <- try (openScoped http (Settings.streamOpenTimeoutMs (httpTiming (options http))) asked consume)
        case result of
          Left problem -> atomically (void (tryPutTMVar opened (Left problem)))
          Right () -> pure ()
      pure (Connection worker opened retired)

    readChunks retired seen parser response = do
      bytes <- brRead (responseBody response)
      unless (Bytes.null bytes) $ do
        let (next, messages) = SSE.feed parser bytes
        forM_ messages $ \message -> case message of
          SSE.Message event | SSE.eventType event == busEventName -> do
            let identity = SSE.assignedId event >>= \value -> if Text.null value then Nothing else Just value
            once seen identity $ \mark -> case StreamFrame.readFrame (SSE.eventData event) of
              StreamFrame.Rejected issue -> atomically (mark >> Transport.reportErrorSTM (input http) (StreamFrame.notAFrame issue))
              StreamFrame.Refused refused -> do
                context <- getContext
                atomically (mark >> Transport.receiveRefusalSTM (Just context) (input http) refused)
              StreamFrame.Accepted frame -> do
                saved <-
                  Telemetry.withReceived
                    frame
                    ( \receipt -> do
                        -- Written in the trace the frame is delivered in.
                        let delivered = Transport.delivered receipt frame
                        BusLog.frame (logger http) ServiceTelemetryLogLinesBusOpsItemRECV (Transport.wireFrame delivered) (Transport.frameTrace delivered)
                        lingering <- readTVarIO retired
                        when lingering (BusLog.lingered (logger http) (busFrameChannel frame))
                        context <- getContext
                        atomically $ do
                          mark
                          closed <- isClosed
                          if closed
                            then pure Nothing
                            else do
                              Transport.receiveContextSTM (Just context) receipt (input http) frame
                              case (busFrameScope frame, identity) of
                                (Just scope, Just value) | isPosition value -> do
                                  modifyTVar' (positions http) (Map.insert scope value)
                                  pure (Just (scope, value))
                                _ -> pure Nothing
                    )
                forM_ saved (uncurry (httpSavePosition (options http)))
          _ -> pure ()
        readChunks retired seen next response
    isClosed = (== ConnectionStateClosed) <$> State.current (Transport.state (transport http))
    -- Both streams of a handoff carry an event. The reader that takes it first
    -- delivers it, and marks it in the transaction that does. The other waits
    -- until it has, since a reader cancelled before then never will: it lets
    -- the event go, for the other to deliver.
    once (Seen deliveredLast delivering) identity deliver = case identity of
      Nothing -> atomically isClosed >>= \closed -> unless closed (deliver (pure ()))
      Just value ->
        bracket
          ( atomically $ do
              known <- elem value <$> readTVar deliveredLast
              closed <- isClosed
              let taken = not (known || closed)
              when taken $ do
                readTVar delivering >>= check . Set.notMember value
                modifyTVar' delivering (Set.insert value)
              pure taken
          )
          (\taken -> when taken (atomically (modifyTVar' delivering (Set.delete value))))
          (\taken -> when taken (deliver (modifyTVar' deliveredLast (trim . (|> value)))))
    trim queue =
      let keep = Settings.seenEventIdsCount (httpTiming (options http))
       in if toInteger (Seq.length queue) > keep then Seq.drop (Seq.length queue - fromInteger keep) queue else queue
    isPosition value = case fromJSON (String value) :: Result PersistedEventId of Success _ -> True; Error _ -> False
