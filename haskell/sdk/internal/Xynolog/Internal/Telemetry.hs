{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Telemetry (withSpan, withUpload, sending, withReceived, inTrace, withinTrace, traceContext, withContext, freshTrace, traceCarrier, activeTrace, outgoingHeaders, sentTrace) where

import Control.Exception (bracket)
import Control.Monad (guard)
import Crypto.Random (getRandomBytes)
import Data.Aeson (Result (..), Value, fromJSON)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KM
import Data.ByteArray.Encoding (Base (Base16), convertToBase)
import Data.ByteString qualified as Bytes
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
withSpan kind name attributes action =
  inOwnSpan
    name
    Trace.defaultSpanArguments
      { Trace.kind = kind,
        Trace.attributes = HashMap.fromList attributes
      }
    (const action)

-- | Run an action in a span of its own, begun through the installed tracer;
-- or, where the active span is one the tracer dropped, in that span, as the
-- child would be dropped too. hs-opentelemetry begins a dropped span's child
-- with no span id, which no W3C traceparent carries, so a request sent in it
-- would carry no trace, where the dropped span's carries its own.
inOwnSpan :: Text -> Trace.SpanArguments -> (Trace.Span -> IO result) -> IO result
inOwnSpan name arguments action = do
  active <- Context.lookupSpan <$> getContext
  state <- traverse Trace.toImmutableSpan active
  case (active, state) of
    (Just dropped, Just (Left Trace.SpanDropped)) -> action dropped
    _ -> do
      provider <- Trace.getGlobalTracerProvider
      tracer <- Trace.getTracer provider scope Trace.tracerOptions
      Trace.inSpan'' tracer name arguments action

-- | An upload's span states its size only when each of its sources states its
-- length. The size is learnt inside the span, with whatever else is measured,
-- so a source that cannot state it fails in it.
withUpload :: Text -> IO (measured, Maybe Int64) -> ((measured, Maybe Int64) -> IO result) -> IO result
withUpload format stating action =
  inOwnSpan
    spanContentPut
    Trace.defaultSpanArguments
      { Trace.kind = Trace.Client,
        Trace.attributes = HashMap.fromList [(attributeContentFormat, toAttribute format)]
      }
    $ \putting -> do
      sized <- stating
      mapM_ (Trace.addAttribute putting attributeContentSizeBytes) (snd sized)
      action sized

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
      parent = carriedOnto Context.empty (KM.lookup (Key.fromText traceField) fields >>= traceCarrier)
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

-- | A context with the span a carrier states, read as W3C Trace Context
-- states it, in place of its own: the context unchanged when there is no
-- carrier, or its traceparent is not W3C's.
carriedOnto :: Context.Context -> Maybe TraceCarrier -> Context.Context
carriedOnto context carrier = maybe context (\remote -> Context.insertSpan (Trace.wrapSpanContext remote) context) (carrier >>= remoteContext)

-- | The remote span context a W3C carrier states, or none when its
-- traceparent is not W3C's.
remoteContext :: TraceCarrier -> Maybe Trace.SpanContext
remoteContext carrier = do
  let afterFlags = Text.drop 55 (traceCarrierTraceparent carrier)
  -- hs-opentelemetry's decodeTraceparent reads a version above 00 without
  -- checking that what follows its flags begins with '-', as W3C requires.
  guard (Text.null afterFlags || "-" `Text.isPrefixOf` afterFlags)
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

-- | Run an action in the trace a carrier states: a span begun in it is a
-- child of the carrier's span, and a request sent in it carries that trace.
-- The carrier is read as W3C Trace Context states it, whatever propagator the
-- process installed, or none. The carried span takes the place of the
-- caller's in the caller's context, whose baggage and other values the action
-- keeps; with no carrier, or one whose traceparent is not W3C's, the action
-- runs in the caller's context unchanged. The caller's context is restored
-- after it.
inTrace :: Maybe TraceCarrier -> IO result -> IO result
inTrace carrier action = do
  caller <- getContext
  bracket (attachContext (carriedOnto caller carrier)) detachContext (const action)

-- | Run an action in the trace a carrier states: in the active span when it
-- is a span of that trace, so spans begun in the action still nest in it,
-- and otherwise as 'inTrace' runs it, in the carrier's span. A span of
-- another trace, or none, gives way to the carrier's. A dropped span's child
-- of that trace is kept: what is sent in it carries the trace ('activeTrace').
withinTrace :: TraceCarrier -> IO result -> IO result
withinTrace carrier action = do
  active <- Context.lookupSpan <$> getContext >>= traverse Trace.getSpanContext
  if or (inIt <$> remoteContext carrier <*> active) then action else inTrace (Just carrier) action
  where
    inIt stated current = not (Id.isEmptyTraceId (Trace.traceId current)) && Trace.traceId current == Trace.traceId stated

-- | The context of a trace and of nothing else: the one a carrier states.
traceContext :: TraceCarrier -> Context.Context
traceContext = carriedOnto Context.empty . Just

-- | Run an action in a context, in place of the one it is called in.
withContext :: Context.Context -> IO result -> IO result
withContext context = bracket (attachContext context) detachContext . const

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

-- | A relayed frame's trace field, read by the required table and then as its
-- generated type: a value either refuses carries no trace.
traceCarrier :: Value -> Maybe TraceCarrier
traceCarrier value = case faultOf "TraceCarrier" value of
  Just _ -> Nothing
  Nothing -> case fromJSON value of Success carrier -> Just carrier; Error _ -> Nothing

-- | The trace the active span is in, written as W3C Trace Context states it,
-- the wire's, whatever propagator the process installed, or none: none when
-- no span of a trace is active. A dropped span's child, which
-- hs-opentelemetry begins in its parent's trace with no span id, is written
-- with a span id drawn for it, unsampled as it is, so what is sent in it
-- carries its trace (EVENT-BUS § Trace context on a relayed frame).
activeTrace :: IO (Maybe TraceCarrier)
activeTrace = do
  active <- Context.lookupSpan <$> getContext >>= traverse Trace.getSpanContext
  case active of
    Just context
      | Trace.isValid context -> pure (Just (written context))
      | not (Id.isEmptyTraceId (Trace.traceId context)) -> do
          drawn <- either fail pure . Id.bytesToSpanId =<< getRandomBytes 8
          pure (Just (written context {Trace.spanId = drawn}))
    _ -> pure Nothing

-- | The trace every request to the gateway carries: the active one
-- ('activeTrace'); no header when no span is active.
outgoingHeaders :: IO RequestHeaders
outgoingHeaders = maybe [] traceHeaders <$> activeTrace

-- | A trace as the headers of a request state it.
traceHeaders :: TraceCarrier -> RequestHeaders
traceHeaders carrier = ("traceparent", encodeUtf8 (traceCarrierTraceparent carrier)) : [("tracestate", encodeUtf8 stated) | Just stated <- [traceCarrierTracestate carrier]]

-- | The trace a request sent with these headers travels in: none when they
-- carry no traceparent.
sentTrace :: RequestHeaders -> Maybe TraceCarrier
sentTrace headers =
  (\parent -> TraceCarrier {traceCarrierTraceparent = decodeUtf8 parent, traceCarrierTracestate = lookup "tracestate" headers >>= \state -> if Bytes.null state then Nothing else Just (decodeUtf8 state)})
    <$> lookup "traceparent" headers
