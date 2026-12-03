{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.BusLog (Logger (..), environmentLogger, shown, frame, content, lingered) where

import Control.Monad (void)
import Data.Aeson (Value (..))
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteString qualified as Bytes
import Data.ByteString.Lazy qualified as Lazy
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import System.Environment (lookupEnv)
import System.IO (hFlush, stderr)
import Xynolog.Internal.Generated.BusLog qualified as Policy
import Xynolog.Internal.Generated.BusLogLine (BusPart (..), busPartText)
import Xynolog.ServiceEnvironment (xynologBusLog)
import Xynolog.ServiceTables (serviceTelemetryLogLines)
import Xynolog.Types
import Xynolog.WireJson (wireJson)

-- The existing cross-SDK switch is read at the HTTP owner's creation. It is
-- the only process environment consulted by this SDK.
data Logger = Logger Bool (Text -> IO ())

environmentLogger :: IO Logger
environmentLogger = do
  setting <- lookupEnv xynologBusLog
  pure (Logger (maybe False (not . null) setting) (\written -> Bytes.hPut stderr (encodeUtf8 (written <> "\n")) >> hFlush stderr))

shown :: Value -> Value
shown (Object fields) = Object (KM.mapWithKey (\key value -> if Key.toText key `elem` Policy.withheldNames then String "[withheld]" else shown value) fields)
shown (Array values) = Array (fmap shown values)
shown value = value

-- | The table's bus line.
bus :: ServiceTelemetryLogLinesBus
bus = serviceTelemetryLogLinesBus serviceTelemetryLogLines

heading :: ServiceTelemetryLogLinesBusOpsItem -> Text -> Text
heading op channel = Text.replace "{channel}" channel (Text.replace "{op}" (serviceTelemetryLogLinesBusOpsItemText op) (serviceTelemetryLogLinesBusLine bus))

placeholder :: BusPart -> Text
placeholder part = "{" <> busPartText part <> "}"

-- | Each of the table's parts, in its order, with the part its text holds.
parts :: [(BusPart, ServiceTelemetryLogLinesBusPartsItem)]
parts =
  [ case [part | part <- [minBound .. maxBound], placeholder part `Text.isInfixOf` serviceTelemetryLogLinesBusPartsItemText row] of
      [part] -> (part, row)
      _ -> error ("service-telemetry/log-lines.json bus part " ++ show (serviceTelemetryLogLinesBusPartsItemText row) ++ " holds no one BusPart")
  | row <- serviceTelemetryLogLinesBusParts bus
  ]

-- | The line of one frame sent or received, or of one read or upload of
-- content, that travels in @trace@: for what is sent, the trace it is sent
-- with; for a frame received, the trace it is delivered in. A payload with no
-- JSON text has no line: its refusal is answered instead, and a line never
-- fails the call it logs.
line :: Logger -> ServiceTelemetryLogLinesBusOpsItem -> Text -> Maybe ResourceId -> Maybe Text -> Value -> Maybe TraceCarrier -> IO (Maybe Text)
line (Logger False _) _ _ _ _ _ _ = pure Nothing
line (Logger True write) op channel scope correlation payload trace = do
  let valued BusPartScope = resourceIdValue <$> scope
      valued BusPartCorrelationId = correlation
      -- A traceparent's second field is the trace's id.
      valued BusPartTraceId =
        trace >>= \carrier -> case Text.splitOn "-" (traceCarrierTraceparent carrier) of
          _ : identity : _ -> Just identity
          _ -> Nothing
      written (part, row) = case valued part of
        Just value
          | not (Text.null value) ->
              Text.replace
                (placeholder part)
                (maybe value (\characters -> Text.take (fromInteger characters) value) (serviceTelemetryLogLinesBusPartsItemCharacters row))
                (serviceTelemetryLogLinesBusPartsItemText row)
        _ -> ""
  case wireJson (shown payload) of
    Left refusal -> pure (Just refusal)
    Right text -> Nothing <$ write (heading op channel <> foldMap written parts <> " " <> decodeUtf8 (Lazy.toStrict text))

-- | What a connection a handoff retired delivered, said after its RECV line.
lingered :: Logger -> Text -> IO ()
lingered (Logger False _) _ = pure ()
lingered (Logger True write) channel = write (heading ServiceTelemetryLogLinesBusOpsItemLINGER channel <> " " <> serviceTelemetryLogLinesBusLingerNote bus)

frame :: Logger -> ServiceTelemetryLogLinesBusOpsItem -> BusFrame -> Maybe TraceCarrier -> IO (Maybe Text)
frame logger op value =
  line
    logger
    op
    (busFrameChannel value)
    (busFrameScope value)
    (busFrameCorrelationId value)
    (Object (busFramePayloadAdditionalProperties (busFramePayload value)))

-- | A content line's payload is the SDK's own account of a read or an
-- upload; the call it logs refuses one with no JSON text itself.
content :: Logger -> ServiceTelemetryLogLinesBusOpsItem -> Value -> Maybe TraceCarrier -> IO ()
content logger op payload = void . line logger op "content" Nothing Nothing payload
