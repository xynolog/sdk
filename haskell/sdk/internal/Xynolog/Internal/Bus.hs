{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Bus
  ( Bus (..),
    BusOptions (..),
    newBus,
    emit,
    answer,
    frames,
    request,
    requestDelivered,
    Delivered (..),
    FrameRefusal (..),
    Heard (..),
    Carried (..),
    Fault (..),
    heard,
    heardAs,
    replyChannelsFor,
    unsubscribed,
    persistedEventTypes,
  )
where

import Control.Concurrent.Async (race)
import Control.Concurrent.STM
import Control.Exception (SomeAsyncException, SomeException (..), bracket, displayException, fromException, throw, throwIO, try)
import Control.Monad (forM_, unless, void, when)
import Data.Aeson (Result (..), Value (..), fromJSON, toJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.List (nub)
import Data.Maybe (fromMaybe)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import OpenTelemetry.Context.ThreadLocal.Propagation (propagateContext)
import Streaming (Of, Stream)
import Streaming.Prelude qualified as Stream
import Xynolog.Channels
import Xynolog.ErrorCodes hiding (TransportError)
import Xynolog.ErrorCodes qualified as Codes
import Xynolog.Errors
import Xynolog.Internal.Generated.ClientTiming (ClientTiming (..))
import Xynolog.Internal.Generated.FaultSaid (said)
import Xynolog.Internal.Generated.OperationFailure qualified as OperationFailure
import Xynolog.Internal.Required qualified as Required
import Xynolog.Internal.StateValue qualified as State
import Xynolog.Internal.Telemetry (inTrace)
import Xynolog.Internal.Transport (Carried (..))
import Xynolog.Internal.Transport qualified as Transport
import Xynolog.Transport.Facts (userField)
import Xynolog.Types (BusFrame (..), BusFramePayload (..), CommandError (..), ConnectionState (..), Delivered (..), Fault (..), FrameRefusal (..), FrameRefusalReason (..), ResourceId)

data BusOptions = BusOptions
  { -- | Monotonic nanoseconds in the wait's coordinate system.
    requestNow :: IO Integer,
    -- | Interruptible wait to an absolute monotonic nanosecond deadline.
    requestWaitUntil :: Integer -> IO (),
    -- | A fresh unique id for every request on the transport, including settled requests.
    nextCorrelationId :: IO Text
  }

-- | A bus waits, for a request given no deadline of its own, the client
-- timing's busRequestTimeoutMs it was made with.
data Bus = Bus BusOptions Integer Transport.Transport

data Heard payload = Heard (Delivered payload) | Refused FrameRefusal deriving (Eq, Show)

newBus :: BusOptions -> ClientTiming -> Transport.Transport -> Bus
newBus options timing = Bus options (busRequestTimeoutMs timing)

scopeValue :: ScopeArg scope -> Maybe ResourceId
scopeValue NoScope = Nothing
scopeValue (InScope resource) = Just resource

emit :: Bus -> Channel scope payload -> payload -> ScopeArg scope -> Maybe Text -> IO (Maybe Integer)
emit bus channel payload = emitValue bus channel (encodePayload channel payload)

emitValue :: Bus -> Channel scope payload -> Value -> ScopeArg scope -> Maybe Text -> IO (Maybe Integer)
emitValue (Bus _ _ transport) channel value scope correlation = case value of
  Object fields -> case decodePayload channel (Object fields) of
    Left _ -> Transport.raiseTransportError transport (TransportError Codes.TransportError "outgoing payload is not its channel's" Nothing Nothing)
    Right _ -> Transport.emit transport (BusFrame (channelName channel) correlation (BusFramePayload fields) (scopeValue scope))
  _ -> Transport.raiseTransportError transport (TransportError Codes.TransportError "channel payload is not an object" Nothing Nothing)

-- | What a typed read of @channel@ gives for @carried@, one thing its transport carried: a frame, its
-- payload decoded, or the refusal of one whose payload is not the channel's; and a frame the transport
-- refused, its refusal as it came. A program that reads several channels as one stream, in the order
-- they were delivered, reads each frame as its channel's with it. Throws 'TransportError' (@error@) for
-- what was carried on another channel: a typed read of @channel@ is never given it.
heard :: Channel scope payload -> Transport.Carried -> Heard payload
heard channel carried
  | Transport.carriedChannel carried /= channelName channel =
      throw
        ( TransportError
            Codes.TransportError
            ("a frame on " <> Transport.carriedChannel carried <> " read as one on " <> channelName channel)
            Nothing
            Nothing
        )
  | otherwise = heardAs channel carried

-- | What was carried, its payload read as one of @channel@, whichever channel carried it: a payload that
-- is also another channel's is read as that channel's with it. A refusal names the channel that carried it.
heardAs :: Channel scope payload -> Transport.Carried -> Heard payload
heardAs _ (Transport.FrameRejected refusal) = Refused refusal
heardAs channel (Transport.Arrived frame) =
  let raw = busFramePayloadAdditionalProperties (busFramePayload (Transport.wireFrame frame))
      identity = case KM.lookup (Key.fromText userField) raw of
        Nothing -> Right Nothing
        Just value -> case fromJSON value of Success user -> Right (Just user); Error _ -> Left ()
   in case (decodePayload channel (Object raw), identity) of
        (Right payload, Right user) ->
          let wire = Transport.wireFrame frame
           in Heard (Delivered payload (busFrameCorrelationId wire) (busFrameScope wire) user (Transport.frameTrace frame))
        _ ->
          let issue = case Required.faultChannel (channelName channel) (Object raw) of
                Just value -> value
                Nothing -> case identity of Left () -> Fault userField FrameRefusalReasonMalformed; Right _ -> Required.undecoded
              way = if faultMember issue == "" then "payload" else "payload." <> faultMember issue
           in Refused
                ( FrameRefusal
                    { frameRefusalChannel = busFrameChannel (Transport.wireFrame frame),
                      frameRefusalMember = way,
                      frameRefusalReason = faultReason issue,
                      frameRefusalPayload = Just (Object raw),
                      frameRefusalScope = busFrameScope (Transport.wireFrame frame),
                      frameRefusalCorrelationId = busFrameCorrelationId (Transport.wireFrame frame)
                    }
                )

-- | Answers one request of @operation@, as a typed read of its request channel gave it ('frames', or
-- 'heard' for a stream of several channels), under the request's correlation id, and none when it
-- carried none. A delivered request is handed to @handle@ in the trace it was delivered in. What it
-- answers with ('Right') is sent on the operation's result channel; a 'CommandError' it fails with
-- ('Left') on its failure channel as it is, and an exception it throws there as a 'CommandError' whose
-- message is the exception's 'displayException' and nothing else of it. An asynchronous exception is
-- thrown on, never answered. A failure states again, beside the error, each member the operation's
-- failure names ('operationFailureNames') as the request states it.
--
-- A refusal is never handed to @handle@. It is answered on the failure channel with its first fault
-- ('Transport.refusalSaid'), beside what the failure names as the refused payload states it, when the
-- refusal carries a correlation id and the refused payload states each as the failure allows it;
-- otherwise nobody can be told, and it is not answered. Throws what the send throws, a refusal's
-- answer included.
answer :: Bus -> Operation input output failure -> Heard input -> (Delivered input -> IO (Either CommandError output)) -> IO ()
answer bus operation asked handle = case asked of
  Refused refusal -> forM_ (frameRefusalCorrelationId refusal) $ \correlation ->
    case decodePayload failure (failed (frameRefusalPayload refusal) (CommandError Nothing (Transport.refusalSaid refusal) Nothing)) of
      Right payload -> void (emit bus failure payload NoScope (Just correlation))
      Left _ -> pure ()
  Heard delivered -> inTrace (deliveredTrace delivered) $ do
    handled <- try (handle delivered)
    answered <- case handled of
      Right outcome -> pure outcome
      Left raised
        | Just (_ :: SomeAsyncException) <- fromException raised -> throwIO raised
        | SomeException inner <- raised -> pure (Left (CommandError Nothing (Text.pack (displayException inner)) Nothing))
    let correlation = deliveredCorrelationId delivered
    void $ case answered of
      Right payload -> emit bus result payload NoScope correlation
      Left commandError -> emitValue bus failure (failed (Just (encodePayload requested (deliveredPayload delivered))) commandError) NoScope correlation
  where
    (requested, result, failure) = operationChannels operation
    -- The error, beside each member the failure names as the request states it.
    failed stated commandError =
      let named = case stated of
            Just (Object fields) -> KM.filterWithKey (\key _ -> Key.toText key `elem` operationFailureNames operation) fields
            _ -> KM.empty
       in case toJSON commandError of
            Object fields -> Object (fields <> named)
            other -> other

frames :: Bus -> Channel scope payload -> ScopeArg scope -> (Stream (Of (Heard payload)) IO () -> IO result) -> IO result
frames (Bus _ _ transport) channel scope consume = Transport.frames transport (channelName channel) $ \wire ->
  let values = Stream.map (heard channel) (Stream.filter (\frame -> maybe True (\resource -> Transport.carriedScope frame == Just resource) (scopeValue scope)) wire)
   in case scope of
        NoScope -> consume values
        InScope resource -> bracket (Transport.subscribeToResource transport resource) id (const (consume values))

unsubscribed :: Text -> BusRequestError
unsubscribed channel = BusRequestError BusRequestUnsubscribed ("transport does not receive " <> channel) Nothing

replyChannelsFor :: [SomeOperation] -> [Text]
replyChannelsFor operations = nub (concatMap names operations)
  where
    names (SomeOperation operation) = let (_, result, failure) = operationChannels operation in [channelName result, channelName failure]

request :: Bus -> Operation input output failure -> input -> Maybe Integer -> IO output
request bus operation input within = deliveredPayload <$> requestDelivered bus operation input within

payloadRefusalSaid :: FrameRefusal -> Text
payloadRefusalSaid refusal =
  "a payload on "
    <> frameRefusalChannel refusal
    <> " is not that channel's: "
    <> said (Fault (if frameRefusalMember refusal == "payload" then "" else Text.drop 8 (frameRefusalMember refusal)) (frameRefusalReason refusal))

-- A refused reply is told to the request awaiting it and to no one else: the
-- transport's failure report is for a refused frame that names no reader.
requestDelivered :: Bus -> Operation input output failure -> input -> Maybe Integer -> IO (Delivered output)
requestDelivered bus@(Bus options waited transport) operation input within = do
  let timeoutMs = fromMaybe waited within
      (asked, result, failure) = operationChannels operation
      replyChannels = [channelName result, channelName failure]
      timedOut = throwIO (BusRequestError BusRequestTimeout "bus request deadline expired" Nothing)
  forM_ replyChannels $ \channel -> unless (Transport.isSubscribed transport channel) (throwIO (unsubscribed channel))
  connectionBefore <- atomically (State.current (Transport.state transport))
  when (connectionBefore == ConnectionStateClosed) (throwIO (BusRequestError BusRequestClosed "transport is closed" Nothing))
  now <- requestNow options
  when (timeoutMs <= 0) timedOut
  let work = do
        atomically $ do
          connection <- State.current (Transport.state transport)
          case connection of
            ConnectionStateOpen -> pure ()
            ConnectionStateClosed -> throwSTM (BusRequestError BusRequestClosed "transport closed before emit" Nothing)
            _ -> retry
        correlation <- nextCorrelationId options
        Transport.withPendingReply transport correlation (Set.fromList replyChannels) $ \awaitReply -> do
          _ <- emit bus asked input NoScope (Just correlation)
          reply <- atomically awaitReply
          carried <- maybe (throwIO (BusRequestError BusRequestClosed "transport closed before reply" Nothing)) pure reply
          frame <- case carried of
            Transport.Arrived value -> pure value
            Transport.FrameRejected refusal ->
              throwIO
                (TransportError Codes.TransportError (Transport.refusalSaid refusal) Nothing Nothing)
          if busFrameChannel (Transport.wireFrame frame) == channelName result
            then case heard result (Transport.Arrived frame) of
              Heard delivered -> pure delivered
              Refused refusal ->
                throwIO
                  ( TransportError
                      Codes.TransportError
                      (payloadRefusalSaid refusal)
                      Nothing
                      Nothing
                  )
            else do
              -- A failure is held to its channel's shape before it is read, as a result is: one with a
              -- fault is refused, naming the fault, and one without words is never given any. The
              -- request fails with the failure as read, a code the wire does not list left out, with
              -- the code and words of the operation's typed failure.
              let fields = busFramePayloadAdditionalProperties (busFramePayload (Transport.wireFrame frame))
                  refuse issue =
                    throwIO
                      ( TransportError
                          Codes.TransportError
                          ("a payload on " <> channelName failure <> " is not that channel's: " <> said issue)
                          Nothing
                          Nothing
                      )
              case Required.faultChannel (channelName failure) (Object fields) of
                Just issue -> refuse issue
                Nothing -> case heard failure (Transport.Arrived frame) of
                  Refused _ -> refuse Required.undecoded
                  Heard delivered ->
                    throwIO
                      ( BusRequestError
                          (OperationFailure.code operation (deliveredPayload delivered))
                          (OperationFailure.message operation (deliveredPayload delivered))
                          (Just (Required.channelRead (channelName failure) fields))
                      )
  inheritedWork <- propagateContext work
  inheritedWait <- propagateContext (requestWaitUntil options (now + timeoutMs * 1000000))
  outcome <-
    race
      inheritedWork
      ( race
          inheritedWait
          (atomically (State.current (Transport.state transport) >>= check . (== ConnectionStateClosed)))
      )
  case outcome of
    Left value -> pure value
    Right (Left ()) -> timedOut
    Right (Right ()) -> throwIO (BusRequestError BusRequestClosed "transport closed during request" Nothing)
