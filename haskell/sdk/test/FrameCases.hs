{-# LANGUAGE DataKinds #-}
{-# LANGUAGE OverloadedStrings #-}

module FrameCases (frameCases) where

import Control.Applicative ((<|>))
import Control.Concurrent.Async (wait, withAsync)
import Control.Concurrent.STM
import Control.Exception (SomeException, bracket, fromException, try)
import Control.Monad (forM_, unless, when)
import Data.Aeson (Result (..), ToJSON, Value (..), encode, fromJSON, toJSON)
import Data.Aeson.Key (Key)
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString.Lazy qualified as Lazy
import Data.Maybe (isNothing)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import Streaming.Prelude qualified as Stream
import System.Timeout (timeout)
import Xynolog.Bus qualified as Bus
import Xynolog.Channels hiding (BrowseResourceResult)
import Xynolog.Channels qualified as Channel
import Xynolog.ErrorCodes qualified as Code
import Xynolog.Errors (BusRequestError (..), TransportError (..))
import Xynolog.Internal.Generated.FaultSaid (faultSaid)
import Xynolog.Internal.ReadJson (readStreamLine)
import Xynolog.Internal.Required qualified as Required
import Xynolog.Internal.StreamFrame qualified as Frame
import Xynolog.ProtocolData qualified as ProtocolData
import Xynolog.Timing.Settings qualified as Settings
import Xynolog.Transport qualified as Transport
import Xynolog.Types

require :: String -> Bool -> IO ()
require label value = unless value (ioError (userError label))

frameCases :: FilePath -> IO ()
frameCases protocol = do
  result <- timeout 5000000 (runCases protocol)
  require "frame cases did not settle their readers and requests" (result == Just ())
  putStrLn "PASS every shared stream frame, typed refusal, typed read, destination and pending-request case"

-- | A transport over no wire that receives every channel and puts asked when it sends, and a bus over it whose clock
-- moves only when the runner moves it.
withBus :: (TMVar () -> TVar Integer -> Transport.Transport -> Transport.TransportInput -> Bus.Bus -> IO result) -> IO result
withBus action = do
  asked <- newEmptyTMVarIO
  bracket
    ( Transport.newTransport
        ( Transport.TransportOptions
            "local://frame-cases"
            (Set.fromList channelNames)
            (\_ -> atomically (putTMVar asked ()) >> pure Nothing)
            (pure ())
        )
    )
    (Transport.dispose . fst)
    $ \(transport, input) -> do
      Transport.setState input Transport.ConnectionStateConnecting
      Transport.setState input Transport.ConnectionStateOpen
      clock <- newTVarIO 0
      let bus =
            Bus.newBus
              ( Bus.BusOptions
                  (readTVarIO clock)
                  (\deadline -> atomically (readTVar clock >>= check . (>= deadline)))
                  (pure "c-1")
              )
              Settings.protocolClientTiming
              transport
      action asked clock transport input bus

-- | What a delivered frame's typed reader reads of its payload, or nothing when it refuses the frame.
typedRead :: (ToJSON payload) => Channel 'Global payload -> BusFrame -> IO (Maybe Value)
typedRead channel frame = withBus $ \_ _ _ input bus -> Bus.frames bus channel NoScope $ \values -> do
  Transport.receive input frame
  heard <- Stream.head_ values
  pure (case heard of Just (Bus.Heard delivered) -> Just (toJSON (Bus.deliveredPayload delivered)); _ -> Nothing)

-- | A refused case, of a frame or of a line that is none, as the runner reads it: the line it carries, the frame as it
-- states it if it states one, the member, reason and reader its refusal names, the payload its readers are given, the
-- correlation id it carries, and what becomes of a request awaiting its reply.
data Refused = Refused
  { refusedLine :: Text,
    refusedFrame :: Maybe Value,
    refusedMember :: Text,
    refusedReason :: ProtocolData.BusFrameCasesFrameRefusalReason,
    refusedTold :: ProtocolData.BusFrameCasesTold,
    refusedPayload :: Text,
    refusedCorrelationId :: Maybe Text,
    refusedRequest :: Maybe ProtocolData.BusFrameCasesRequest
  }

member :: Key -> Value -> Value
member key (Object fields) = maybe (error ("missing frame member " ++ show key)) id (KM.lookup key fields)
member _ _ = error "frame is not an object"

encoded :: Value -> Text
encoded = decodeUtf8 . Lazy.toStrict . encode

runCases :: FilePath -> IO ()
runCases protocol = do
  table <- ProtocolData.busFrameCases protocol
  forM_ (ProtocolData.busFrameCasesTableCases table) $ \row -> case row of
    ProtocolData.BusFrameCasesCasesItemDelivered delivered -> deliveredCase delivered
    ProtocolData.BusFrameCasesCasesItemFrameRefused refused ->
      refusedCase
        Refused
          { refusedLine = encoded (ProtocolData.busFrameCasesFrameRefusedFrame refused),
            refusedFrame = Just (ProtocolData.busFrameCasesFrameRefusedFrame refused),
            refusedMember = ProtocolData.busFrameCasesFrameRefusedMember refused,
            refusedReason = ProtocolData.busFrameCasesFrameRefusedReason refused,
            refusedTold = ProtocolData.busFrameCasesFrameRefusedTold refused,
            refusedPayload = ProtocolData.busFrameCasesPayloadText (ProtocolData.busFrameCasesFrameRefusedPayload refused),
            refusedCorrelationId = ProtocolData.busFrameCasesFrameRefusedCorrelationId refused,
            refusedRequest = ProtocolData.busFrameCasesFrameRefusedRequest refused
          }
    ProtocolData.BusFrameCasesCasesItemLineRefused refused ->
      refusedCase
        Refused
          { refusedLine = ProtocolData.busFrameCasesLineRefusedData refused,
            refusedFrame = Nothing,
            refusedMember = ProtocolData.busFrameCasesLineRefusedMember refused,
            refusedReason = ProtocolData.busFrameCasesLineRefusedReason refused,
            refusedTold = ProtocolData.busFrameCasesLineRefusedTold refused,
            refusedPayload = ProtocolData.busFrameCasesLineRefusedPayload refused,
            refusedCorrelationId = ProtocolData.busFrameCasesLineRefusedCorrelationId refused,
            refusedRequest = ProtocolData.busFrameCasesLineRefusedRequest refused
          }

-- | A frame the stream delivers as it states it, and its payload as a typed reader of its channel reads it.
deliveredCase :: ProtocolData.BusFrameCasesDelivered -> IO ()
deliveredCase row = do
  let stated = ProtocolData.busFrameCasesDeliveredFrame row
      tabled = ProtocolData.busFrameCasesDeliveredRead row
  case Frame.readFrame (encoded (toJSON stated)) of
    Frame.Accepted frame -> do
      require "a stream frame changed on reading" (toJSON frame == toJSON stated)
      let channel = busFrameChannel frame
          expected = tabled <|> Just (ProtocolData.busFrameCasesBusFramePayload stated)
      reading <-
        if channel == channelName Channel.BrowseResourceFailed
          then Just <$> typedRead Channel.BrowseResourceFailed frame
          else
            if channel == channelName Channel.GatherFailed
              then Just <$> typedRead Channel.GatherFailed frame
              else pure Nothing
      case reading of
        Just found -> require ("a typed reader read otherwise than the case states: " ++ show (row, found)) (found == expected)
        Nothing -> require "a frame case states a typed read on a channel its runner reads by no type" (isNothing tabled)
    _ -> ioError (userError ("a valid stream frame was refused: " ++ show row))

refusedCase :: Refused -> IO ()
refusedCase row = do
  let text = refusedLine row
      parsed = Frame.readFrame text
      payloadIs = (== refusedPayload row) . ProtocolData.busFrameCasesPayloadText
      reason = case fromJSON (toJSON (refusedReason row)) of Success known -> known; Error unread -> error unread
      verify told issue = do
        require "a frame refusal named the wrong member" (Bus.faultMember issue == refusedMember row)
        require "a frame refusal named the wrong reason" (Bus.faultReason issue == reason)
        require "a frame refusal found the wrong reader" (told == refusedTold row)
      publish input = case parsed of
        Frame.Accepted frame -> Transport.receive input frame
        Frame.Refused refusal -> Transport.receiveRefusal input refusal
        Frame.Rejected issue -> Transport.reportError input (Frame.notAFrame issue)
      -- What becomes of a request awaiting the reply `c-1` on the frame's channel when the line is carried.
      requested :: TMVar () -> TVar Integer -> Transport.Transport -> Transport.TransportInput -> Bus.Bus -> IO ()
      requested asked clock transport input bus = forM_ (refusedRequest row) $ \expected -> Transport.errors transport $ \observations -> do
        resource <- either (ioError . userError) pure (mkResourceId "res-1")
        let action =
              try (Bus.request bus BrowseResourceRequestedOperation (BrowseResourceRequest resource) (Just 100)) ::
                IO (Either SomeException BrowseResourceResult)
        withAsync action $ \pending -> do
          atomically (takeTMVar asked)
          publish input
          when (expected == ProtocolData.BusFrameCasesRequestWaits) (atomically (writeTVar clock 100000000))
          answer <- wait pending
          case (expected, answer) of
            (ProtocolData.BusFrameCasesRequestFails, Left problem) | Just failure <- fromException problem -> do
              let issue = Bus.Fault (refusedMember row) reason
              require
                "request did not fail with its frame refusal"
                ( failure
                    == TransportError
                      Code.TransportError
                      ("a frame on browse:resource-result is not that channel's: " <> faultSaid issue)
                      Nothing
                      Nothing
                )
            (ProtocolData.BusFrameCasesRequestWaits, Left problem)
              | Just failure <- fromException problem ->
                  require "a reply without a readable correlation id reached the request" (busRequestErrorCode failure == Code.BusRequestTimeout)
            _ -> ioError (userError "unread request outcome in frame cases")
        -- A refusal told to its readers is told to no failure report: the report's first
        -- observation is a marker reported after the request settled. A line that is no
        -- frame is told to the failure report alone.
        let marker = TransportError Code.TransportError "reported after the request settled" Nothing Nothing
        Transport.reportError input marker
        noticed <- Stream.toList_ (Stream.take 1 observations)
        case parsed of
          Frame.Rejected issue -> require "a line that is no frame was not told to the failure report" (noticed == [Frame.notAFrame issue])
          _ -> require "a refused reply reached the transport's failure report" (noticed == [marker])
  case parsed of
    Frame.Rejected issue -> do
      verify ProtocolData.BusFrameCasesToldFailureReport issue
      require "a line that is no frame states a payload its failure report is given" (payloadIs ProtocolData.BusFrameCasesPayloadNone)
      withBus $ \asked clock transport input bus -> requested asked clock transport input bus
    _ -> withBus $ \asked clock transport input bus -> do
      raw <- case refusedFrame row of
        Just frame -> pure frame
        Nothing -> either (ioError . userError) (pure . fst) (readStreamLine (encodeUtf8 text))
      payload <- case refusedFrame row of
        Just (Object stated) | payloadIs ProtocolData.BusFrameCasesPayloadAsItCame, Just given <- KM.lookup "payload" stated -> pure (Just given)
        _ | payloadIs ProtocolData.BusFrameCasesPayloadNone -> pure Nothing
        _ -> ioError (userError ("a refusal's payload is stated as no runner reads it: " ++ show (refusedPayload row)))
      let channel = member "channel" raw
          inspect values = do
            publish input
            heard <- Stream.head_ values
            refusal <- case heard of Just (Bus.Refused value) -> pure value; _ -> ioError (userError "typed reader lost a refused frame")
            verify ProtocolData.BusFrameCasesToldReaders (Bus.Fault (Bus.frameRefusalMember refusal) (Bus.frameRefusalReason refusal))
            require "refusal gave other than the payload it is to give" (Transport.frameRefusalPayload refusal == payload)
            require "refusal carried the wrong correlation id" (Transport.frameRefusalCorrelationId refusal == refusedCorrelationId row)
      if channel == String (channelName BeckonFocus)
        then Bus.frames bus BeckonFocus NoScope inspect
        else
          if channel == String (channelName Channel.BrowseResourceResult)
            then Bus.frames bus Channel.BrowseResourceResult NoScope inspect
            else
              if channel == String (channelName Channel.BrowseResourceFailed)
                then Bus.frames bus Channel.BrowseResourceFailed NoScope inspect
                else ioError (userError "unread typed channel in frame cases")
      requested asked clock transport input bus
