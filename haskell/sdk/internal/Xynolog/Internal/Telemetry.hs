{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Telemetry (withSpan, withUpload, sending, withReceived, inTrace, freshTrace, traceCarrier, outgoingHeaders, sentTrace) where

import Control.Exception (bracket)
import Crypto.Random (getRandomBytes)
import Data.Aeson (Result (..), Value (..), fromJSON, toJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteArray.Encoding (Base (Base16), convertToBase)
import Data.ByteString qualified as Bytes
import Data.CaseInsensitive qualified as CI
import Data.HashMap.Strict qualified as HashMap
import Data.Int (Int64)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding (decodeUtf8, encodeUtf8)
import Data.Version (showVersion)
import Network.HTTP.Types (RequestHeaders)
import OpenTelemetry.Attributes (Attribute, toAttribute)
import OpenTelemetry.Attributes qualified as Attributes
import OpenTelemetry.Context qualified as Context
import OpenTelemetry.Context.ThreadLocal (attachContext, detachContext, getContext)
import OpenTelemetry.Metric.Core qualified as Metric
import OpenTelemetry.Propagator qualified as Propagator
import OpenTelemetry.Trace.Core qualified as Trace
import OpenTelemetry.Trace.Id qualified as Id
import OpenTelemetry.Trace.TraceState qualified as TraceState
import Paths_xynolog (version)
import Xynolog.Internal.Generated.TelemetryKeys (attributeBusChannel, attributeBusScope, attributeContentFormat, attributeContentSizeBytes)
import Xynolog.Internal.Generated.TelemetryNames (metricXynologBusSent, spanBusEmit, spanBusRecv, spanContentPut, telemetryChannel)
import Xynolog.Internal.Required (faultOf)
import Xynolog.Transport.Facts (traceField)
import Xynolog.Types

scope :: Trace.InstrumentationLibrary
scope = Trace.instrumentationLibrary "xynolog" (Text.pack (showVersion version))

-- The shared wire telemetry corpus holds these calls to every declared span,
-- kind and attribute in protocol/specs/src/sdk-telemetry/telemetry.json.
withSpan :: Trace.SpanKind -> Text -> [(Text, Attribute)] -> IO result -> IO result
withSpan kind name attributes action = do
  provider <- Trace.getGlobalTracerProvider
  tracer <- Trace.getTracer provider scope Trace.tracerOptions
  Trace.inSpan''
    tracer
    name
    Trace.defaultSpanArguments
      { Trace.kind = kind,
        Trace.attributes = HashMap.fromList attributes
      }
    (const action)

-- | An upload's span states its size only when its source states one. The
-- size is learnt inside the span, so a source that cannot state it fails in it.
withUpload :: Text -> IO (Maybe Int64) -> (Maybe Int64 -> IO result) -> IO result
withUpload format stating action = do
  provider <- Trace.getGlobalTracerProvider
  tracer <- Trace.getTracer provider scope Trace.tracerOptions
  Trace.inSpan''
    tracer
    spanContentPut
    Trace.defaultSpanArguments
      { Trace.kind = Trace.Client,
        Trace.attributes = HashMap.fromList [(attributeContentFormat, toAttribute format)]
      }
    $ \putting -> do
      size <- stating
      mapM_ (Trace.addAttribute putting attributeContentSizeBytes) size
      action size

sending :: BusFrame -> IO result -> IO result
sending frame action = do
  sent frame
  withSpan Trace.Producer (Text.replace telemetryChannel (busFrameChannel frame) spanBusEmit) (busAttributes frame) action

sent :: BusFrame -> IO ()
sent frame = do
  provider <- Metric.getGlobalMeterProvider
  meter <- Metric.getMeter provider scope
  counter <- Metric.meterCreateCounterInt64 meter metricXynologBusSent Nothing Nothing Metric.defaultAdvisoryParameters
  Metric.counterAdd counter 1 (Attributes.addAttributes Attributes.defaultAttributeLimits Attributes.emptyAttributes (HashMap.fromList (busAttributes frame)))

busAttributes :: BusFrame -> [(Text, Attribute)]
busAttributes frame =
  (attributeBusChannel, toAttribute (busFrameChannel frame))
    : maybe [] (\resource -> [(attributeBusScope, toAttribute (resourceIdValue resource))]) (busFrameScope frame)

-- | Receive a frame in its own span, @bus.recv:{channel}@, begun through the
-- installed tracer: a child of the trace the frame carries, read as W3C Trace
-- Context states it (the wire carries W3C, whatever propagator the process
-- installed), and with no parent when it carries none, whatever span is
-- active. The action is given the trace of that span when the tracer records
-- it, as the wire carries a trace.
withReceived :: BusFrame -> (Maybe TraceCarrier -> IO result) -> IO result
withReceived frame action = do
  provider <- Trace.getGlobalTracerProvider
  tracer <- Trace.getTracer provider scope Trace.tracerOptions
  let fields = busFramePayloadAdditionalProperties (busFramePayload frame)
      parent = maybe Context.empty (\remote -> Context.insertSpan (Trace.wrapSpanContext remote) Context.empty) (KM.lookup (Key.fromText traceField) fields >>= traceCarrier >>= remoteContext)
  bracket (attachContext parent) detachContext $ \_ ->
    Trace.inSpan''
      tracer
      (Text.replace telemetryChannel (busFrameChannel frame) spanBusRecv)
      Trace.defaultSpanArguments
        { Trace.kind = Trace.Consumer,
          Trace.attributes = HashMap.fromList (busAttributes frame)
        }
      $ \receipt -> do
        recording <- Trace.isRecording receipt
        begun <- Trace.getSpanContext receipt
        action (if recording && Trace.isValid begun then Just (written begun) else Nothing)

-- | The remote span context a W3C carrier states, or none when its
-- traceparent is not W3C's.
remoteContext :: TraceCarrier -> Maybe Trace.SpanContext
remoteContext carrier = do
  (_, trace, parent, flags) <- Id.decodeTraceparent (encodeUtf8 (traceCarrierTraceparent carrier))
  pure
    Trace.SpanContext
      { Trace.traceFlags = Trace.traceFlagsFromWord8 flags,
        Trace.isRemote = True,
        Trace.traceId = trace,
        Trace.spanId = parent,
        Trace.traceState = TraceState.fromList [(TraceState.Key key, TraceState.Value value) | member <- maybe [] (Text.splitOn ",") (traceCarrierTracestate carrier), let (key, rest) = Text.breakOn "=" (Text.strip member), not (Text.null key), Just value <- [Text.stripPrefix "=" rest]]
      }

-- | A span context written as W3C Trace Context states it, sampled or not.
written :: Trace.SpanContext -> TraceCarrier
written context =
  TraceCarrier
    { traceCarrierTraceparent = decodeUtf8 (Id.encodeTraceparent 0 (Trace.traceId context) (Trace.spanId context) (if Trace.isSampled (Trace.traceFlags context) then 1 else 0)),
      traceCarrierTracestate = case TraceState.toList (Trace.traceState context) of
        [] -> Nothing
        members -> Just (Text.intercalate "," [key <> "=" <> value | (TraceState.Key key, TraceState.Value value) <- members])
    }

-- | Run an action in the trace a carrier states, apart from the caller's.
inTrace :: TraceCarrier -> IO result -> IO result
inTrace carrier action = do
  propagator <- Propagator.getGlobalTextMapPropagator
  context <- Propagator.extract propagator (carried (Just carrier)) Context.empty
  bracket (attachContext context) detachContext (const action)

-- | A trace begun afresh for a job whose reply arrived in no recorded trace:
-- a trace id and parent id drawn from a cryptographic source, written as W3C
-- Trace Context states one, unsampled. W3C's flag says the caller may have
-- recorded, and nothing has. It is no other's trace, whatever span is active.
freshTrace :: IO TraceCarrier
freshTrace = do
  trace <- getRandomBytes 16
  parent <- getRandomBytes 8
  pure (TraceCarrier {traceCarrierTraceparent = "00-" <> hex trace <> "-" <> hex parent <> "-00", traceCarrierTracestate = Nothing})
  where
    hex :: Bytes.ByteString -> Text
    hex = decodeUtf8 . convertToBase Base16

carried :: Maybe TraceCarrier -> Propagator.TextMap
carried carrier = case toJSON <$> carrier of
  Just (Object values) -> Propagator.textMapFromList [(Key.toText key, value) | (key, String value) <- KM.toList values]
  _ -> Propagator.emptyTextMap

-- | A relayed frame's trace field, read by the required table and then as its
-- generated type: a value either refuses carries no trace.
traceCarrier :: Value -> Maybe TraceCarrier
traceCarrier value = case faultOf "TraceCarrier" value of
  Just _ -> Nothing
  Nothing -> case fromJSON value of Success carrier -> Just carrier; Error _ -> Nothing

-- | The headers the installed propagator writes of the active trace: what a
-- request made now is sent with. Asked for once for each request, and read by
-- its bus log line too.
outgoingHeaders :: IO RequestHeaders
outgoingHeaders = do
  propagator <- Propagator.getGlobalTextMapPropagator
  context <- getContext
  injected <- Propagator.inject propagator context Propagator.emptyTextMap
  pure [(CI.mk (encodeUtf8 key), encodeUtf8 value) | (key, value) <- Propagator.textMapToList injected]

-- | The trace a request sent with these headers travels in: none when they
-- carry no traceparent.
sentTrace :: RequestHeaders -> Maybe TraceCarrier
sentTrace headers =
  (\parent -> TraceCarrier {traceCarrierTraceparent = decodeUtf8 parent, traceCarrierTracestate = lookup "tracestate" headers >>= \state -> if Bytes.null state then Nothing else Just (decodeUtf8 state)})
    <$> lookup "traceparent" headers
