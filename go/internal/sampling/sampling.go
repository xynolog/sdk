// Package sampling is a tracer an application installs, cut down to what the
// SDK asks of one, for the SDK's tests: the module takes OpenTelemetry's API
// alone, and no SDK of it.
package sampling

import (
	"context"
	"crypto/rand"
	"slices"
	"sync"

	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/trace"
	"go.opentelemetry.io/otel/trace/embedded"
)

// Tracer samples as OpenTelemetry's default sampler, parent-based, does: a
// span it starts continues its parent's trace, sampled as its parent is, and
// a root begins a trace of its own, sampled when Samples says so. A span is
// recorded when it is sampled, and dropped when it is not. It keeps each span
// it began.
type Tracer struct {
	embedded.Tracer
	Samples bool
	mu      sync.Mutex
	begun   []Span
}

// Span is a span a Tracer began: its name, its parent, which is no span
// context for a root, its own, and the attributes it was begun with.
type Span struct {
	Name       string
	Parent     trace.SpanContext
	Begun      trace.SpanContext
	Attributes attribute.Set
}

// Provider is the provider whose every tracer is s, as a process installs it.
func (s *Tracer) Provider() trace.TracerProvider { return provider{tracer: s} }

// provider is the provider whose every tracer is its tracer.
type provider struct {
	embedded.TracerProvider
	tracer *Tracer
}

func (p provider) Tracer(string, ...trace.TracerOption) trace.Tracer { return p.tracer }

// Start begins a span under ctx's.
func (s *Tracer) Start(ctx context.Context, name string, options ...trace.SpanStartOption) (context.Context, trace.Span) {
	config := trace.NewSpanStartConfig(options...)
	parent := trace.SpanContextFromContext(ctx)
	if config.NewRoot() {
		parent = trace.SpanContext{}
	}
	var traceID trace.TraceID
	var spanID trace.SpanID
	_, _ = rand.Read(spanID[:])
	flags := trace.TraceFlags(0)
	if parent.IsValid() {
		traceID, flags = parent.TraceID(), parent.TraceFlags()
	} else {
		_, _ = rand.Read(traceID[:])
		if s.Samples {
			flags = trace.FlagsSampled
		}
	}
	begun := trace.NewSpanContext(trace.SpanContextConfig{TraceID: traceID, SpanID: spanID, TraceFlags: flags})
	s.mu.Lock()
	s.begun = append(s.begun, Span{Name: name, Parent: parent, Begun: begun, Attributes: attribute.NewSet(config.Attributes()...)})
	s.mu.Unlock()
	span := sampledSpan{trace.SpanFromContext(trace.ContextWithSpanContext(ctx, begun))}
	return trace.ContextWithSpan(ctx, span), span
}

// sampledSpan is a span a Tracer began: recorded when it is sampled, and
// dropped otherwise.
type sampledSpan struct {
	trace.Span
}

func (s sampledSpan) IsRecording() bool { return s.SpanContext().IsSampled() }

// Begun is each span the tracer began, so far.
func (s *Tracer) Begun() []Span {
	s.mu.Lock()
	defer s.mu.Unlock()
	return slices.Clone(s.begun)
}

// Named is each span the tracer began under name, so far.
func (s *Tracer) Named(name string) []Span {
	var named []Span
	for _, span := range s.Begun() {
		if span.Name == name {
			named = append(named, span)
		}
	}
	return named
}

// RootsNamed is each root the tracer began under name, so far.
func (s *Tracer) RootsNamed(name string) []Span {
	var roots []Span
	for _, span := range s.Named(name) {
		if !span.Parent.IsValid() {
			roots = append(roots, span)
		}
	}
	return roots
}
