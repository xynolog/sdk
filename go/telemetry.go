package xynolog

// What this SDK's transports tell OpenTelemetry: the spans and the count the
// SDK telemetry table lists (telemetry_gen.go), a span for each frame sent and
// each received, one for each upload and each read, and a count of the emits
// sent. It takes OpenTelemetry's API alone, so every OpenTelemetry choice is
// the application's: nothing here is recorded or sent until the process
// installs a provider, and no trace context travels until it installs a
// propagator (W3C's, for the traceparent and tracestate every Xynolog service
// reads). The tracer, the meter and the propagator are taken at each use, so
// what is installed after a client opened is used all the same.
//
// A request carries the trace it was made in. A frame brings the trace it was
// sent under, and the span that marks its arrival continues it.

import (
	"bytes"
	"context"
	"crypto/rand"
	"encoding/json"
	"fmt"
	"net/http"
	"strings"

	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/metric"
	"go.opentelemetry.io/otel/propagation"
	"go.opentelemetry.io/otel/trace"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/optional"
	"github.com/xynolog/sdk/go/internal/required"
)

// instrumentationScope is the scope every span and count here is made under.
const instrumentationScope = "xynolog"

// telemetrySpan is a span the SDK's transports export: its name, in which
// telemetryChannel stands for the bus channel, and its kind.
type telemetrySpan struct {
	name string
	kind trace.SpanKind
}

// telemetryMetric is a metric the SDK's transports export: its name, and
// what it means, which is its description.
type telemetryMetric struct {
	name    string
	meaning string
}

// carrierOf is trace as a propagator reads it.
func carrierOf(trace *api.TraceCarrier) propagation.MapCarrier {
	carrier := propagation.MapCarrier{"traceparent": trace.Traceparent}
	if trace.Tracestate != nil {
		carrier["tracestate"] = *trace.Tracestate
	}
	return carrier
}

// Continuing is ctx holding trace: a span started under it continues that
// trace, as the work done for a frame continues the trace the frame brought
// (Frame.Trace). With no trace (nil), or no propagator installed to read one,
// it is ctx.
func Continuing(ctx context.Context, trace *api.TraceCarrier) context.Context {
	if trace == nil {
		return ctx
	}
	return otel.GetTextMapPropagator().Extract(ctx, carrierOf(trace))
}

// activeTrace is the trace ctx is in, as the wire carries one: nil when it is
// in none, or no propagator is installed to write one.
func activeTrace(ctx context.Context) *api.TraceCarrier {
	carrier := propagation.MapCarrier{}
	otel.GetTextMapPropagator().Inject(ctx, carrier)
	traceparent := carrier.Get("traceparent")
	if traceparent == "" {
		return nil
	}
	return &api.TraceCarrier{Traceparent: traceparent, Tracestate: optional.Text(carrier.Get("tracestate"))}
}

// asTheWireCarries is begun written as the wire carries a trace, W3C's
// TraceContext, whatever propagator the process has installed.
func asTheWireCarries(begun trace.SpanContext) api.TraceCarrier {
	carrier := propagation.MapCarrier{}
	propagation.TraceContext{}.Inject(trace.ContextWithSpanContext(context.Background(), begun), carrier)
	return api.TraceCarrier{Traceparent: carrier.Get("traceparent"), Tracestate: optional.Text(carrier.Get("tracestate"))}
}

// freshTrace is a trace begun for a job whose reply carried none and was read
// in none, which is so when no tracer is installed to record the reply's
// arrival span, or its sampler dropped that span (received): its ids are
// drawn here from a cryptographic source, never the dropped span's, and it is
// written unsampled, as the flag says the caller may have recorded it and
// nothing did.
func freshTrace() api.TraceCarrier {
	var traceID trace.TraceID
	var spanID trace.SpanID
	_, _ = rand.Read(traceID[:])
	_, _ = rand.Read(spanID[:])
	return asTheWireCarries(trace.NewSpanContext(trace.SpanContextConfig{TraceID: traceID, SpanID: spanID}))
}

// carryTrace puts the trace ctx is in on a request's headers: none when it is
// in none, or no propagator is installed to write one.
func carryTrace(ctx context.Context, header http.Header) {
	otel.GetTextMapPropagator().Inject(ctx, propagation.HeaderCarrier(header))
}

// withoutTrace is a frame's payload without the trace it rides in, and that
// trace read as a TraceCarrier by the required table: nil for none, and for
// one the table refuses. A payload that is not an object carries no trace
// member, and is given as it came.
func withoutTrace(payload json.RawMessage) (rest json.RawMessage, sentUnder *api.TraceCarrier) {
	if !bytes.Contains(payload, []byte(`"`+bus.TraceField+`"`)) {
		return payload, nil
	}
	var fields map[string]json.RawMessage
	if json.Unmarshal(payload, &fields) != nil {
		return payload, nil
	}
	carried, has := fields[bus.TraceField]
	if !has {
		return payload, nil
	}
	delete(fields, bus.TraceField)
	rest, err := json.Marshal(fields)
	if err != nil {
		// Each member was read from JSON just now: writing them again cannot fail.
		panic(fmt.Sprintf("a payload's members, read from JSON, cannot be written again: %v", err))
	}
	stated, held := required.ReadAs[api.TraceCarrier](carried)
	if !held {
		return rest, nil
	}
	return rest, &stated
}

// named is the span's name for a frame on channel.
func (s telemetrySpan) named(channel bus.Channel) string {
	return strings.Replace(s.name, telemetryChannel, string(channel), 1)
}

// startSpan starts a span of the table under ctx.
func startSpan(ctx context.Context, row telemetrySpan, name string, attributes ...attribute.KeyValue) (context.Context, trace.Span) {
	return otel.Tracer(instrumentationScope).Start(ctx, name, trace.WithSpanKind(row.kind), trace.WithAttributes(attributes...))
}

// onTheBus is what a span or a count of the bus carries: the channel, and
// the scope when there is one.
func onTheBus(channel bus.Channel, scope *api.ResourceId) []attribute.KeyValue {
	attributes := []attribute.KeyValue{keyBusChannel.String(string(channel))}
	if scope != nil {
		attributes = append(attributes, keyBusScope.String(scope.String()))
	}
	return attributes
}

// emitting counts an emit as sent and starts its span, which the emit ends.
func emitting(ctx context.Context, channel bus.Channel, scope *api.ResourceId) (context.Context, trace.Span) {
	attributes := onTheBus(channel, scope)
	sent, err := otel.Meter(instrumentationScope).Int64Counter(metricXynologBusSent.name, metric.WithDescription(metricXynologBusSent.meaning))
	if err != nil {
		otel.Handle(err)
	} else {
		sent.Add(ctx, 1, metric.WithAttributes(attributes...))
	}
	return startSpan(ctx, spanBusEmit, spanBusEmit.named(channel), attributes...)
}

// received marks a frame's arrival, in the trace it was sent under, and is
// the trace the work done for the frame continues. A frame sent under a trace
// continues it in its arrival's span, or as it brought it when no propagator
// is installed to continue it. A frame sent under none is read in its
// arrival's span, a root of its own, when the installed tracer records that
// span, whatever propagator is installed; with no tracer installed, or a
// sampler that dropped the span, it is read in none (EVENT-BUS § Trace context
// on a relayed frame).
func received(channel bus.Channel, scope *api.ResourceId, sentUnder *api.TraceCarrier) *api.TraceCarrier {
	ctx, span := startSpan(Continuing(context.Background(), sentUnder), spanBusRecv, spanBusRecv.named(channel), onTheBus(channel, scope)...)
	defer span.End()
	if sentUnder != nil {
		if active := activeTrace(ctx); active != nil {
			return active
		}
		return sentUnder
	}
	if !span.IsRecording() {
		return nil
	}
	begun := asTheWireCarries(span.SpanContext())
	return &begun
}

// uploading starts an upload's span, with its size when its source states
// one.
func uploading(ctx context.Context, format string, sizeBytes *int64) (context.Context, trace.Span) {
	attributes := []attribute.KeyValue{keyContentFormat.String(format)}
	if sizeBytes != nil {
		attributes = append(attributes, keyContentSizeBytes.Int64(*sizeBytes))
	}
	return startSpan(ctx, spanContentPut, spanContentPut.name, attributes...)
}

// getting starts the span of a read of a resource's bytes, whole or as a
// stream.
func getting(ctx context.Context, resource api.ResourceId, stream bool) (context.Context, trace.Span) {
	attributes := []attribute.KeyValue{keyResourceID.String(resource.String())}
	if stream {
		attributes = append(attributes, keyContentStream.Bool(true))
	}
	return startSpan(ctx, spanContentGet, spanContentGet.name, attributes...)
}

// reading starts the span of another read of a resource: its graph, its
// annotations or its anchored text.
func reading(ctx context.Context, row telemetrySpan, resource api.ResourceId) (context.Context, trace.Span) {
	return startSpan(ctx, row, row.name, keyResourceID.String(resource.String()))
}
