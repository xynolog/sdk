package xynolog

// What the conformance suite's telemetry case cannot see: the trace a frame
// brings, taken off its payload, and the trace the work done for it
// continues, with no provider installed, and with and without a propagator;
// and the fresh trace a traceless job is begun in, with a tracer and with
// none.
// The spans and the count are the suite's to hold, from what a driver exports.

import (
	"context"
	"crypto/rand"
	"encoding/json"
	"net/http"
	"reflect"
	"strings"
	"sync"
	"testing"

	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/propagation"
	"go.opentelemetry.io/otel/trace"
	"go.opentelemetry.io/otel/trace/embedded"
	"go.opentelemetry.io/otel/trace/noop"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

const (
	aTraceparent = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01"
	aTracestate  = "congo=t61rcWkgMzE"
)

// aTrace is a trace with a tracestate, as a frame brings one.
func aTrace() *api.TraceCarrier {
	tracestate := aTracestate
	return &api.TraceCarrier{Traceparent: aTraceparent, Tracestate: &tracestate}
}

func TestAFrameWithNoTraceKeepsItsPayloadAsItCame(t *testing.T) {
	payload := json.RawMessage(`{"annotationId":"a-1","note":{"_trace":"inside a value, not the frame's"}}`)
	rest, sentUnder := withoutTrace(payload)
	if string(rest) != string(payload) || sentUnder != nil {
		t.Fatalf("got %s, %+v: a payload with no trace of its own is the frame's as it came", rest, sentUnder)
	}
}

func TestAPayloadThatIsNoObjectCarriesNoTraceAndKeepsItsPayloadAsItCame(t *testing.T) {
	payload := json.RawMessage(`["_trace"]`)
	rest, sentUnder := withoutTrace(payload)
	if string(rest) != string(payload) || sentUnder != nil {
		t.Fatalf("got %s, %+v: a payload that is not an object has no trace member, and is passed on as it came", rest, sentUnder)
	}
}

func TestAFramesTraceIsTakenOffItsPayload(t *testing.T) {
	payload := json.RawMessage(`{"annotationId":"a-1","_trace":{"traceparent":"` + aTraceparent + `","tracestate":"` + aTracestate + `"}}`)
	rest, sentUnder := withoutTrace(payload)
	if string(rest) != `{"annotationId":"a-1"}` {
		t.Fatalf("the payload delivered is %s: it carries the trace still, or lost a field", rest)
	}
	if !reflect.DeepEqual(sentUnder, aTrace()) {
		t.Fatalf("the trace read is %+v", sentUnder)
	}
}

func TestATraceTheRequiredTableRefusesIsNoTraceAndIsStillTakenOff(t *testing.T) {
	for _, carried := range []string{
		`{"tracestate":"` + aTracestate + `"}`,
		`{"traceparent":"` + aTraceparent + `","tracestate":""}`,
	} {
		rest, sentUnder := withoutTrace(json.RawMessage(`{"annotationId":"a-1","_trace":` + carried + `}`))
		if string(rest) != `{"annotationId":"a-1"}` || sentUnder != nil {
			t.Errorf("a frame whose trace is %s: got %s, %+v", carried, rest, sentUnder)
		}
	}
}

// propagating installs propagator as the process's for the test, as an
// application installs its OpenTelemetry, and leaves none installed after.
func propagating(t *testing.T, propagator propagation.TextMapPropagator) {
	t.Helper()
	otel.SetTextMapPropagator(propagator)
	t.Cleanup(func() { otel.SetTextMapPropagator(propagation.NewCompositeTextMapPropagator()) })
}

func TestWorkContinuingATraceIsInThatTrace(t *testing.T) {
	propagating(t, propagation.TraceContext{})
	sent := aTrace()
	if got := activeTrace(Continuing(context.Background(), sent)); !reflect.DeepEqual(got, sent) {
		t.Fatalf("work continuing %+v is in %+v", sent, got)
	}
	if got := activeTrace(Continuing(context.Background(), nil)); got != nil {
		t.Fatalf("work continuing no trace is in %+v", got)
	}
	header := http.Header{}
	carryTrace(Continuing(context.Background(), sent), header)
	if header.Get("traceparent") != aTraceparent {
		t.Errorf("a request made in a trace carries %q", header.Get("traceparent"))
	}
}

// Which propagator carries a trace is the application's to say: with none
// installed, no trace travels, and a frame keeps the one it brought.
func TestWithNoPropagatorNoTraceTravels(t *testing.T) {
	propagating(t, propagation.NewCompositeTextMapPropagator())
	sent := aTrace()
	if got := activeTrace(Continuing(context.Background(), sent)); got != nil {
		t.Errorf("with no propagator, work continuing a trace is in %+v", got)
	}
	// Work that is in a trace, however it came to be: still none travels.
	traceID, _ := trace.TraceIDFromHex("0af7651916cd43dd8448eb211c80319c")
	spanID, _ := trace.SpanIDFromHex("b7ad6b7169203331")
	inTrace := trace.ContextWithRemoteSpanContext(context.Background(), trace.NewSpanContext(trace.SpanContextConfig{
		TraceID: traceID, SpanID: spanID, TraceFlags: trace.FlagsSampled, Remote: true,
	}))
	if got := activeTrace(inTrace); got != nil {
		t.Errorf("with no propagator, work in a trace says it is in %+v", got)
	}
	header := http.Header{}
	carryTrace(inTrace, header)
	if len(header) != 0 {
		t.Errorf("with no propagator, a request made in a trace carries %v", header)
	}
	if got := received(bus.Channel("beckon:focus"), nil, sent); !reflect.DeepEqual(got, sent) {
		t.Errorf("with no propagator, a frame sent under %+v is continued in %+v, not what it brought", sent, got)
	}
}

func TestWithNoProviderAFrameIsContinuedInTheTraceItBrought(t *testing.T) {
	propagating(t, propagation.TraceContext{})
	scope, err := api.ParseResourceId("r-1")
	if err != nil {
		t.Fatal(err)
	}
	sent := aTrace()
	if got := received(bus.Channel("beckon:focus"), &scope, sent); !reflect.DeepEqual(got, sent) {
		t.Fatalf("a frame sent under %+v is continued in %+v", sent, got)
	}
	if got := received(bus.Channel("beckon:focus"), nil, nil); got != nil {
		t.Fatalf("a frame sent under no trace is continued in %+v", got)
	}
}

// samplingTracer is a tracer an application installs, cut down to what the
// SDK asks of one: a span it starts continues its parent's trace, and a root
// begins a trace of its own, sampled as its sampler, which samples every
// trace or none, says. It keeps each root it began.
type samplingTracer struct {
	embedded.Tracer
	samples bool
	mu      sync.Mutex
	roots   []begunRoot
}

// begunRoot is a root span a samplingTracer began: its name and its trace.
type begunRoot struct {
	name  string
	begun trace.SpanContext
}

// samplingProvider is the provider whose every tracer is its samplingTracer.
type samplingProvider struct {
	embedded.TracerProvider
	tracer *samplingTracer
}

func (p samplingProvider) Tracer(string, ...trace.TracerOption) trace.Tracer { return p.tracer }

func (s *samplingTracer) Start(ctx context.Context, name string, options ...trace.SpanStartOption) (context.Context, trace.Span) {
	config := trace.NewSpanStartConfig(options...)
	parent := trace.SpanContextFromContext(ctx)
	var traceID trace.TraceID
	var spanID trace.SpanID
	_, _ = rand.Read(spanID[:])
	flags := trace.TraceFlags(0)
	if parent.IsValid() && !config.NewRoot() {
		traceID, flags = parent.TraceID(), parent.TraceFlags()
	} else {
		_, _ = rand.Read(traceID[:])
		if s.samples {
			flags = trace.FlagsSampled
		}
	}
	begun := trace.NewSpanContext(trace.SpanContextConfig{TraceID: traceID, SpanID: spanID, TraceFlags: flags})
	if !parent.IsValid() || config.NewRoot() {
		s.mu.Lock()
		s.roots = append(s.roots, begunRoot{name: name, begun: begun})
		s.mu.Unlock()
	}
	ctx = trace.ContextWithSpanContext(ctx, begun)
	return ctx, trace.SpanFromContext(ctx)
}

// rootsNamed is each root the tracer began under name, so far.
func (s *samplingTracer) rootsNamed(name string) []begunRoot {
	s.mu.Lock()
	defer s.mu.Unlock()
	var named []begunRoot
	for _, root := range s.roots {
		if root.name == name {
			named = append(named, root)
		}
	}
	return named
}

// tracing installs tracer as the process's for the test, as an application
// installs its OpenTelemetry, and leaves none installed after.
func tracing(t *testing.T, tracer trace.TracerProvider) {
	t.Helper()
	otel.SetTracerProvider(tracer)
	t.Cleanup(func() { otel.SetTracerProvider(noop.NewTracerProvider()) })
}

// traceparentOf is the traceparent a span context is written as.
func traceparentOf(begun trace.SpanContext) string {
	return "00-" + begun.TraceID().String() + "-" + begun.SpanID().String() + "-" + begun.TraceFlags().String()
}

// With no tracer installed, which begins no trace, a traceless job's fresh
// trace has ids of its own and is written unsampled: nothing recorded it.
func TestWithNoTracerAJobsFreshTraceIsWrittenUnsampled(t *testing.T) {
	tracing(t, noop.NewTracerProvider())
	if got := received(bus.JobClaim.Replies().Result, nil, nil); got != nil {
		t.Fatalf("with no tracer, a reply that brought no trace is read in %+v", got)
	}
	seen := map[string]bool{}
	for range 2 {
		fresh := freshTrace()
		parts := strings.Split(fresh.Traceparent, "-")
		if len(parts) != 4 || parts[0] != "00" || parts[3] != "00" || fresh.Tracestate != nil {
			t.Fatalf("the fresh trace is %+v", fresh)
		}
		traceID, err := trace.TraceIDFromHex(parts[1])
		if err != nil || !traceID.IsValid() {
			t.Fatalf("the fresh trace's id %s is no trace id: %v", parts[1], err)
		}
		spanID, err := trace.SpanIDFromHex(parts[2])
		if err != nil || !spanID.IsValid() {
			t.Fatalf("the fresh trace's span id %s is no span id: %v", parts[2], err)
		}
		if seen[parts[1]] {
			t.Errorf("two fresh traces are one, %s", parts[1])
		}
		seen[parts[1]] = true
	}
}

// With a tracer installed, a reply that brought no trace is read in the root
// span the tracer began for its arrival, bus.recv:job:claimed, whatever
// propagator is installed: that is the trace a job it hands over is in,
// sampled as the tracer's sampler said. A reply that brought a trace is read
// in it when no propagator is installed to continue it.
func TestAReplyThatBroughtNoTraceIsInTheTraceTheInstalledTracerBeganForIt(t *testing.T) {
	reply := bus.JobClaim.Replies().Result
	for _, propagator := range []propagation.TextMapPropagator{propagation.TraceContext{}, propagation.NewCompositeTextMapPropagator()} {
		propagating(t, propagator)
		for _, samples := range []bool{true, false} {
			tracer := &samplingTracer{samples: samples}
			tracing(t, samplingProvider{tracer: tracer})
			got := received(reply, nil, nil)
			roots := tracer.rootsNamed(spanBusRecv.named(reply))
			if len(roots) != 1 || got == nil || got.Traceparent != traceparentOf(roots[0].begun) || got.Tracestate != nil {
				t.Fatalf("propagating with %T, sampling %v: the reply is read in %+v, and the tracer began %v", propagator, samples, got, roots)
			}
			if wantFlags := map[bool]string{true: "01", false: "00"}[samples]; !strings.HasSuffix(got.Traceparent, "-"+wantFlags) {
				t.Errorf("propagating with %T, sampling %v: the reply is read in %s", propagator, samples, got.Traceparent)
			}
		}
	}
	propagating(t, propagation.NewCompositeTextMapPropagator())
	tracing(t, samplingProvider{tracer: &samplingTracer{samples: true}})
	if sent := aTrace(); !reflect.DeepEqual(received(reply, nil, sent), sent) {
		t.Errorf("with no propagator, a reply sent under %+v is read in another trace", sent)
	}
}
