{-# LANGUAGE OverloadedStrings #-}

module BusLogCases (busLogCases, busLineHead, tableParts) where

import Control.Monad (forM_, unless)
import Data.Aeson (Value (..), eitherDecodeStrict', object, (.=))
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
import System.FilePath ((</>))
import Xynolog.Channels (Channel (FrameEntityTypeAddOk), channelName)
import Xynolog.Internal.BusLog qualified as Log
import Xynolog.Internal.Generated.BusLogLine (BusPart (..), busPartText)
import Xynolog.Internal.Generated.ChannelRoundTrip (roundTripChannel)
import Xynolog.ServiceTables (serviceTelemetryLogLines)
import Xynolog.Types
import Xynolog.WireJson (wireJson)

require :: String -> Bool -> IO ()
require label good = unless good (ioError (userError label))

member :: Text -> Value -> Value
member key (Object fields) = maybe (error "missing bus log case member") id (KM.lookup (Key.fromText key) fields)
member _ _ = error "bus log case is not an object"

busTable :: ServiceTelemetryLogLinesBus
busTable = serviceTelemetryLogLinesBus serviceTelemetryLogLines

-- | A bus line's head as the table writes it, for an op and a channel.
busLineHead :: ServiceTelemetryLogLinesBusOpsItem -> Text -> Text
busLineHead op channel = Text.replace "{channel}" channel (Text.replace "{op}" (serviceTelemetryLogLinesBusOpsItemText op) (serviceTelemetryLogLinesBusLine busTable))

-- | The line the table writes: its head, then each of its parts that has a
-- value, then the payload.
tableLine :: ServiceTelemetryLogLinesBusOpsItem -> Text -> (BusPart -> Maybe Text) -> Value -> Text
tableLine op channel valued payload =
  busLineHead op channel <> tableParts valued <> " " <> either (error . Text.unpack) (decodeUtf8 . Lazy.toStrict) (wireJson payload)

-- | Each of the table's parts that has a value, in the table's order, cut to
-- its characters.
tableParts :: (BusPart -> Maybe Text) -> Text
tableParts valued =
  Text.concat
    [ Text.replace holder (maybe value (\characters -> Text.take (fromInteger characters) value) (serviceTelemetryLogLinesBusPartsItemCharacters row)) (serviceTelemetryLogLinesBusPartsItemText row)
    | row <- serviceTelemetryLogLinesBusParts busTable,
      part <- [minBound .. maxBound],
      let holder = "{" <> busPartText part <> "}",
      holder `Text.isInfixOf` serviceTelemetryLogLinesBusPartsItemText row,
      Just value <- [valued part],
      not (Text.null value)
    ]

-- | Each line is the table's form: the head, the parts in the table's order
-- with their characters, a part without a value left out, and the payload;
-- a LINGER line is the head and the table's note.
lineCases :: IO ()
lineCases = do
  scope <- either (ioError . userError) pure (mkResourceId "a-scope-longer-than-any-cut")
  let traceHex = "0af7651916cd43dd8448eb211c80319c" :: Text
  linesSeen <- newIORef []
  let logger = Log.Logger True (\value -> modifyIORef' linesSeen (<> [value]))
      channel = channelName FrameEntityTypeAddOk
      correlation = "a-correlation-longer-than-any-cut"
      payload = object ["name" .= String "document"]
      scoped = BusFrame channel (Just correlation) (BusFramePayload (KM.fromList [("name", String "document")])) (Just scope)
      unscoped = scoped {busFrameScope = Nothing}
      traced = TraceCarrier {traceCarrierTraceparent = "00-" <> traceHex <> "-b7ad6b7169203331-01", traceCarrierTracestate = Nothing}
      everyPart BusPartScope = Just (resourceIdValue scope)
      everyPart BusPartCorrelationId = Just correlation
      everyPart BusPartTraceId = Just traceHex
      onlyCorrelation BusPartScope = Nothing
      onlyCorrelation BusPartCorrelationId = Just correlation
      onlyCorrelation BusPartTraceId = Nothing
  sent <- Log.frame logger ServiceTelemetryLogLinesBusOpsItemEMIT scoped (Just traced)
  received <- Log.frame logger ServiceTelemetryLogLinesBusOpsItemRECV unscoped Nothing
  require "a bus line refused a payload with JSON text" (sent == Nothing && received == Nothing)
  -- A payload holding a number beyond the greatest double has no JSON text:
  -- it has no line, and its refusal is answered.
  refused <- Log.frame logger ServiceTelemetryLogLinesBusOpsItemRECV (unscoped {busFramePayload = BusFramePayload (KM.fromList [("carried", Number 1e400)])}) Nothing
  require ("a bus line did not answer the refusal of 1e400: " ++ show refused) (refused == Just "1e+400 is no JSON number")
  Log.lingered logger channel
  written <- readIORef linesSeen
  require
    "a bus line is not the table's head, parts and payload"
    ( written
        == [ tableLine ServiceTelemetryLogLinesBusOpsItemEMIT channel everyPart payload,
             tableLine ServiceTelemetryLogLinesBusOpsItemRECV channel onlyCorrelation payload,
             busLineHead ServiceTelemetryLogLinesBusOpsItemLINGER channel <> " " <> serviceTelemetryLogLinesBusLingerNote busTable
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
  Log.content (Log.Logger False write) ServiceTelemetryLogLinesBusOpsItemGET (object ["token" .= String "not-logged"]) Nothing
  require "disabled logger wrote a line" . null =<< readIORef linesSeen
  Log.content (Log.Logger True write) ServiceTelemetryLogLinesBusOpsItemPUT (object ["name" .= String "document", "token" .= String "secret-payload"]) Nothing
  written <- readIORef linesSeen
  require "enabled logger did not write exactly one line" (length written == 1)
  forM_ written $ \line -> do
    require "logger omitted operation/channel" ((busLineHead ServiceTelemetryLogLinesBusOpsItemPUT "content" <> " ") `Text.isPrefixOf` line)
    let (_, payload) = Text.breakOn " {" line
    actual <- either (ioError . userError) pure (eitherDecodeStrict' (encodeUtf8 (Text.drop 1 payload)))
    require "logger serialized an unredacted payload" (actual == object ["name" .= String "document", "token" .= String "[withheld]"])
  numbered <- newIORef []
  Log.content (Log.Logger True (\value -> modifyIORef' numbered (<> [value]))) ServiceTelemetryLogLinesBusOpsItemPUT (object ["large" .= (1e21 :: Double), "small" .= (1e-7 :: Double)]) Nothing
  require "a bus line's payload did not write its numbers as ECMA-262 writes them" . (\logged -> length logged == 1 && all (" {\"large\":1e+21,\"small\":1e-7}" `Text.isSuffixOf`) logged) =<< readIORef numbered
  putStrLn "PASS every typed bus-log credential-redaction case, actual serialized output, and the table's line form"
  where
    toJSONList = Array (Vector.singleton (object ["nested" .= object ["password" .= String "value"]]))
    shownList = Array (Vector.singleton (object ["nested" .= object ["password" .= String "[withheld]"]]))
