// Package wiretrace writes a trace as the wire carries one, W3C trace context
// (traceparent and tracestate, EVENT-BUS § Trace context on a relayed frame),
// whatever propagator the process installed, or none: for the SDK's
// transports, and for the testing kit's, which stamps a frame emitted through
// it as a gateway does.
package wiretrace

import (
	"context"

	"go.opentelemetry.io/otel/propagation"
	"go.opentelemetry.io/otel/trace"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/optional"
)

// Active is the trace ctx is in, as the wire carries one: nil when it is in
// none.
func Active(ctx context.Context) *api.TraceCarrier {
	active := trace.SpanContextFromContext(ctx)
	if !active.IsValid() {
		return nil
	}
	written := Written(active)
	return &written
}

// Written is begun written as the wire carries a trace.
func Written(begun trace.SpanContext) api.TraceCarrier {
	carrier := propagation.MapCarrier{}
	propagation.TraceContext{}.Inject(trace.ContextWithSpanContext(context.Background(), begun), carrier)
	return api.TraceCarrier{Traceparent: carrier.Get("traceparent"), Tracestate: optional.Text(carrier.Get("tracestate"))}
}
