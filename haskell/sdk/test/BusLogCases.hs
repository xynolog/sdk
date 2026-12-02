{-# LANGUAGE OverloadedStrings #-}

module BusLogCases (busLogCases, busLineHead) where

import Control.Exception (bracket)
import Control.Monad (forM_, unless)
import Data.Aeson (Value (..), eitherDecodeStrict', encode, object, (.=))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.ByteString.Lazy qualified as Lazy
import Data.Foldable (toList)
import Data.IORef
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import Data.Vector qualified as Vector
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (attachContext, detachContext, getContext)
import OpenTelemetry.Trace.Core qualified as Trace
import OpenTelemetry.Trace.Id qualified as TraceId
import OpenTelemetry.Trace.TraceState qualified as TraceState
import System.FilePath ((</>))
import Xynolog.Channels (Channel (FrameEntityTypeAddOk), channelName)
import Xynolog.Internal.BusLog qualified as Log
import Xynolog.Internal.Generated.BusLogLine (BusOp (..), BusPart (..), busOpText, busPartText)
import Xynolog.Internal.Generated.ChannelRoundTrip (roundTripChannel)
import Xynolog.ServiceTables (serviceTelemetryLogLines)
import Xynolog.Types

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

member :: Text -> Value -> Value
member key (Object fields) = maybe (error "missing bus log case member") id (KM.lookup (Key.fromText key) fields)
member _ _ = error "bus log case is not an object"

busTable :: ServiceTelemetryLogLinesBus
busTable = serviceTelemetryLogLinesBus serviceTelemetryLogLines

-- | A bus line's head as the table writes it, for an op and a channel.
busLineHead :: BusOp -> Text -> Text
busLineHead op channel = Text.replace "{channel}" channel (Text.replace "{op}" (busOpText op) (serviceTelemetryLogLinesBusLine busTable))

-- | The line the table writes: its head, then each of its parts that has a
-- value, in the table's order, cut to its characters, then the payload.
tableLine :: BusOp -> Text -> (BusPart -> Maybe Text) -> Value -> Text
tableLine op channel valued payload =
  busLineHead op channel
    <> Text.concat
      [ Text.replace holder (maybe value (\characters -> Text.take (fromInteger characters) value) (serviceTelemetryLogLinesBusPartsItemCharacters row)) (serviceTelemetryLogLinesBusPartsItemText row)
      | row <- serviceTelemetryLogLinesBusParts busTable,
        part <- [minBound .. maxBound],
        let holder = "{" <> busPartText part <> "}",
        holder `Text.isInfixOf` serviceTelemetryLogLinesBusPartsItemText row,
        Just value <- [valued part],
        not (Text.null value)
      ]
    <> " "
    <> decodeUtf8 (Lazy.toStrict (encode payload))

-- | Each line is the table's form: the head, the parts in the table's order
-- with their characters, a part without a value left out, and the payload;
-- a LINGER line is the head and the table's note.
lineCases :: IO ()
lineCases = do
  scope <- either (ioError . userError) pure (mkResourceId "a-scope-longer-than-any-cut")
  let traceHex = "0af7651916cd43dd8448eb211c80319c" :: Text
  traceIdentity <- either (ioError . userError) pure (TraceId.baseEncodedToTraceId TraceId.Base16 (encodeUtf8 traceHex))
  spanIdentity <- either (ioError . userError) pure (TraceId.baseEncodedToSpanId TraceId.Base16 "b7ad6b7169203331")
  linesSeen <- newIORef []
  let logger = Log.Logger True (\value -> modifyIORef' linesSeen (<> [value]))
      channel = channelName FrameEntityTypeAddOk
      correlation = "a-correlation-longer-than-any-cut"
      payload = object ["name" .= String "document"]
      scoped = BusFrame channel (Just correlation) (BusFramePayload (KM.fromList [("name", String "document")])) (Just scope)
      unscoped = scoped {busFrameScope = Nothing}
      traced = Trace.wrapSpanContext (Trace.SpanContext {Trace.traceFlags = Trace.defaultTraceFlags, Trace.isRemote = True, Trace.traceId = traceIdentity, Trace.spanId = spanIdentity, Trace.traceState = TraceState.empty})
      everyPart BusPartScope = Just (resourceIdValue scope)
      everyPart BusPartCorrelationId = Just correlation
      everyPart BusPartTraceId = Just traceHex
      onlyCorrelation BusPartScope = Nothing
      onlyCorrelation BusPartCorrelationId = Just correlation
      onlyCorrelation BusPartTraceId = Nothing
  outside <- getContext
  bracket (attachContext (Context.insertSpan traced outside)) detachContext $ \_ -> Log.frame logger BusOpEmit scoped
  Log.frame logger BusOpRecv unscoped
  Log.lingered logger channel
  written <- readIORef linesSeen
  require
    "a bus line is not the table's head, parts and payload"
    ( written
        == [ tableLine BusOpEmit channel everyPart payload,
             tableLine BusOpRecv channel onlyCorrelation payload,
             busLineHead BusOpLinger channel <> " " <> serviceTelemetryLogLinesBusLingerNote busTable
           ]
    )

busLogCases :: FilePath -> IO ()
busLogCases root = do
  lineCases
  table <- Bytes.readFile (root </> "protocol/specs/src/bus/log-cases.json") >>= either (ioError . userError) pure . eitherDecodeStrict'
  case member "cases" table of
    Array cases -> forM_ (toList cases) $ \row -> do
      let payload = member "payload" row
      require "bus log exposed a credential or changed another value" (Log.shown payload == member "shown" row)
      case row of
        Object fields -> case KM.lookup "channel" fields of
          Nothing -> pure ()
          Just (String name) ->
            require
              "bus log fixture does not hold to its typed channel payload"
              (case roundTripChannel name payload of Right value -> value == payload; _ -> False)
          _ -> ioError (userError "bus log case channel is not text")
        _ -> ioError (userError "bus log case is not an object")
    _ -> ioError (userError "bus log authority declares no cases")
  forM_ [Null, Bool True, Number 9007199254740993, String "password", toJSONList] $ \payload ->
    require "bus log changed a scalar/array or exposed a nested credential" (Log.shown payload == case payload of Array _ -> shownList; _ -> payload)
  linesSeen <- newIORef []
  let write value = modifyIORef' linesSeen (<> [value])
  Log.content (Log.Logger False write) BusOpGet (object ["token" .= String "not-logged"])
  require "disabled logger wrote a line" . null =<< readIORef linesSeen
  Log.content (Log.Logger True write) BusOpPut (object ["name" .= String "document", "token" .= String "secret-payload"])
  written <- readIORef linesSeen
  require "enabled logger did not write exactly one line" (length written == 1)
  forM_ written $ \line -> do
    require "logger omitted operation/channel" ((busLineHead BusOpPut "content" <> " ") `Text.isPrefixOf` line)
    let (_, payload) = Text.breakOn " {" line
    actual <- either (ioError . userError) pure (eitherDecodeStrict' (encodeUtf8 (Text.drop 1 payload)))
    require "logger serialized an unredacted payload" (actual == object ["name" .= String "document", "token" .= String "[withheld]"])
  putStrLn "PASS every typed bus-log credential-redaction case, actual serialized output, and the table's line form"
  where
    toJSONList = Array (Vector.singleton (object ["nested" .= object ["password" .= String "value"]]))
    shownList = Array (Vector.singleton (object ["nested" .= object ["password" .= String "[withheld]"]]))
