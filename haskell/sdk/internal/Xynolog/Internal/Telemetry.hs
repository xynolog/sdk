{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Internal.Telemetry (withSpan, withUpload, sending, withReceived, inTrace, freshTrace, traceCarrier, outgoingHeaders) where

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

withReceived :: BusFrame -> IO result -> IO result
withReceived frame action = do
  parent <- getContext
  propagator <- Propagator.getGlobalTextMapPropagator
  let fields = busFramePayloadAdditionalProperties (busFramePayload frame)
  context <- Propagator.extract propagator (carried (KM.lookup (Key.fromText traceField) fields >>= traceCarrier)) parent
  bracket (attachContext context) detachContext $ \_ ->
    withSpan Trace.Consumer (Text.replace telemetryChannel (busFrameChannel frame) spanBusRecv) (busAttributes frame) action

-- | Run an action in the trace a carrier states, apart from the caller's.
inTrace :: TraceCarrier -> IO result -> IO result
inTrace carrier action = do
  propagator <- Propagator.getGlobalTextMapPropagator
  context <- Propagator.extract propagator (carried (Just carrier)) Context.empty
  bracket (attachContext context) detachContext (const action)

-- | A trace begun afresh for a reply on @channel@ that carried none, written
-- as W3C Trace Context states one, whatever propagator the process installed.
-- The installed tracer begins it, as the root span of the reply's receipt, so
-- its sampler decides whether the trace is sampled. A tracer that begins no
-- span in a valid trace, as when none is installed, leaves a trace id and
-- parent id drawn from a cryptographic source, unsampled: W3C's flag says the
-- caller may have recorded, and nothing has. It is no other's trace, whatever
-- the process was doing.
freshTrace :: Text -> IO TraceCarrier
freshTrace channel = do
  provider <- Trace.getGlobalTracerProvider
  tracer <- Trace.getTracer provider scope Trace.tracerOptions
  receipt <-
    Trace.createSpanWithoutCallStack
      tracer
      Context.empty
      (Text.replace telemetryChannel channel spanBusRecv)
      Trace.defaultSpanArguments
        { Trace.kind = Trace.Consumer,
          Trace.attributes = HashMap.fromList [(attributeBusChannel, toAttribute channel)]
        }
  begun <- Trace.getSpanContext receipt
  Trace.endSpan receipt Nothing
  if Trace.isValid begun
    then pure (traceparent (Id.traceIdBaseEncodedText Id.Base16 (Trace.traceId begun)) (Id.spanIdBaseEncodedText Id.Base16 (Trace.spanId begun)) (Trace.isSampled (Trace.traceFlags begun)))
    else do
      trace <- getRandomBytes 16
      parent <- getRandomBytes 8
      pure (traceparent (hex trace) (hex parent) False)
  where
    hex :: Bytes.ByteString -> Text
    hex = decodeUtf8 . convertToBase Base16
    traceparent trace parent sampled =
      TraceCarrier {traceCarrierTraceparent = "00-" <> trace <> "-" <> parent <> (if sampled then "-01" else "-00"), traceCarrierTracestate = Nothing}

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

outgoingHeaders :: IO RequestHeaders
outgoingHeaders = do
  propagator <- Propagator.getGlobalTextMapPropagator
  context <- getContext
  injected <- Propagator.inject propagator context Propagator.emptyTextMap
  pure [(CI.mk (encodeUtf8 key), encodeUtf8 value) | (key, value) <- Propagator.textMapToList injected]
