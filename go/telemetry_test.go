package xynolog

// What the conformance suite's telemetry case cannot see: the trace a frame
// brings, taken off its payload, and the trace the work done for it
// continues, with no provider installed, with a tracer that records its
// arrival span and one whose sampler drops it, and whatever propagator is
// installed, since a trace is read and written as W3C trace context; and the
// fresh trace a traceless job is begun in.
// The spans and the count are the suite's to hold, from what a driver exports.

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"iter"
	"net/http"
	"net/http/httptest"
	"reflect"
	"strings"
	"testing"
	"time"

	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/attribute"
	"go.opentelemetry.io/otel/propagation"
	"go.opentelemetry.io/otel/trace"
	"go.opentelemetry.io/otel/trace/noop"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/sampling"
	"github.com/xynolog/sdk/go/internal/wiretrace"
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

// eachPropagator is each propagator an application may install, as the SDK
// sees it: W3C trace context's, none, and one that carries baggage and no
// trace.
var eachPropagator = []propagation.TextMapPropagator{
	propagation.TraceContext{},
	propagation.NewCompositeTextMapPropagator(),
	propagation.Baggage{},
}

// inASpan is a context whose span is the one aTraceparent and aTracestate
// write, begun here rather than carried.
func inASpan(t *testing.T) context.Context {
	t.Helper()
	traceID, err := trace.TraceIDFromHex("0af7651916cd43dd8448eb211c80319c")
	if err != nil {
		t.Fatal(err)
	}
	spanID, err := trace.SpanIDFromHex("b7ad6b7169203331")
	if err != nil {
		t.Fatal(err)
	}
	state, err := trace.ParseTraceState(aTracestate)
	if err != nil {
		t.Fatal(err)
	}
	return trace.ContextWithSpanContext(context.Background(), trace.NewSpanContext(trace.SpanContextConfig{
		TraceID: traceID, SpanID: spanID, TraceFlags: trace.FlagsSampled, TraceState: state,
	}))
}

// A trace is read and written as the wire carries one, W3C trace context,
// whatever propagator the application installed, or none.
func TestWorkContinuingATraceIsInThatTraceWhateverPropagatorIsInstalled(t *testing.T) {
	sent := aTrace()
	for _, propagator := range eachPropagator {
		propagating(t, propagator)
		if got := wiretrace.Active(Continuing(context.Background(), sent)); !reflect.DeepEqual(got, sent) {
			t.Errorf("propagating with %T: work continuing %+v is in %+v", propagator, sent, got)
		}
		if got := wiretrace.Active(Continuing(context.Background(), nil)); got != nil {
			t.Errorf("propagating with %T: work continuing no trace is in %+v", propagator, got)
		}
		if got := wiretrace.Active(inASpan(t)); !reflect.DeepEqual(got, sent) {
			t.Errorf("propagating with %T: work in a span says it is in %+v", propagator, got)
		}
		header := http.Header{}
		carryTrace(inASpan(t), header)
		if header.Get("traceparent") != aTraceparent || header.Get("tracestate") != aTracestate {
			t.Errorf("propagating with %T: a request made in a span carries %v", propagator, header)
		}
		header = http.Header{}
		carryTrace(context.Background(), header)
		if len(header) != 0 {
			t.Errorf("propagating with %T: a request made in no trace carries %v", propagator, header)
		}
	}
}

// With no propagator installed, or one that writes no W3C trace context, a
// span started continuing a carried trace is its child, and a frame that
// brought a trace is read in its arrival's span, a child of that trace.
func TestACarriedTraceIsContinuedWithNoW3CPropagatorInstalled(t *testing.T) {
	sent := aTrace()
	focus := bus.BeckonFocus.Channel()
	for _, propagator := range eachPropagator[1:] {
		propagating(t, propagator)
		tracer := &sampling.Tracer{Samples: true}
		tracing(t, tracer.Provider())
		continued := Continuing(context.Background(), sent)
		parent := trace.SpanContextFromContext(continued)
		if !parent.IsRemote() || traceparentOf(parent) != aTraceparent || parent.TraceState().String() != aTracestate {
			t.Fatalf("propagating with %T: continuing %+v holds %+v", propagator, sent, parent)
		}
		_, work := otel.Tracer("test").Start(continued, "work")
		work.End()
		begun := work.SpanContext()
		if begun.TraceID() != parent.TraceID() || begun.SpanID() == parent.SpanID() || len(tracer.RootsNamed("work")) != 0 {
			t.Errorf("propagating with %T: a span started continuing %s is %s, and the tracer began %v", propagator, aTraceparent, traceparentOf(begun), tracer.RootsNamed("work"))
		}
		got := Received(focus, nil, sent)
		arrivals := tracer.RootsNamed(spanBusRecv.named(focus))
		if got == nil || len(arrivals) != 0 {
			t.Fatalf("propagating with %T: a frame sent under %s is read in %+v, and the tracer began %v", propagator, aTraceparent, got, arrivals)
		}
		if parts := strings.Split(got.Traceparent, "-"); len(parts) != 4 || parts[1] != parent.TraceID().String() || parts[2] == parent.SpanID().String() {
			t.Errorf("propagating with %T: a frame sent under %s is read in %s, not its arrival's span", propagator, aTraceparent, got.Traceparent)
		}
	}
}

// A frame that brought a trace whose arrival span the installed sampler drops,
// as a sampler that follows its parent drops a child of a trace sent
// unsampled, is delivered in the trace it brought, as it brought it: the
// dropped span's ids are never handed on.
func TestACarriedTraceWhoseArrivalSpanIsDroppedIsDeliveredAsItCame(t *testing.T) {
	tracestate := aTracestate
	sent := &api.TraceCarrier{Traceparent: "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-00", Tracestate: &tracestate}
	for _, propagator := range eachPropagator {
		propagating(t, propagator)
		tracing(t, (&sampling.Tracer{Samples: true}).Provider())
		if got := Received(bus.BeckonFocus.Channel(), nil, sent); !reflect.DeepEqual(got, sent) {
			t.Errorf("propagating with %T: a frame sent under %+v, whose arrival span was dropped, is delivered in %+v", propagator, sent, got)
		}
	}
}

// An emit from inside a span carries that span's trace in its traceparent and
// tracestate headers, whatever propagator the application installed.
func TestAnEmitCarriesItsSpansTraceWhateverPropagatorIsInstalled(t *testing.T) {
	tracing(t, noop.NewTracerProvider())
	focus := bus.BeckonFocus.Channel()
	gateway := newRecordingGateway(t)
	transport := gateway.transport(nil, []bus.Channel{focus})
	defer transport.Close()
	until(t, "the stream to open", func() bool { return transport.State().Value() == api.ConnectionStateOpen })
	for _, propagator := range eachPropagator {
		propagating(t, propagator)
		if _, _, err := transport.Emit(inASpan(t), focus, map[string]any{}, api.Envelope{}); err != nil {
			t.Fatalf("propagating with %T: emit: %v", propagator, err)
		}
	}
	carried := gateway.tracesEmitted()
	if len(carried) != len(eachPropagator) {
		t.Fatalf("the gateway was sent %d emits", len(carried))
	}
	for at, header := range carried {
		if header.Get("traceparent") != aTraceparent || header.Get("tracestate") != aTracestate {
			t.Errorf("propagating with %T: an emit made in a span carries %v", eachPropagator[at], header)
		}
	}
}

func TestWithNoProviderAFrameIsContinuedInTheTraceItBrought(t *testing.T) {
	scope, err := api.ParseResourceId("r-1")
	if err != nil {
		t.Fatal(err)
	}
	sent := aTrace()
	if got := Received(bus.Channel("beckon:focus"), &scope, sent); !reflect.DeepEqual(got, sent) {
		t.Fatalf("a frame sent under %+v is continued in %+v", sent, got)
	}
	if got := Received(bus.Channel("beckon:focus"), nil, nil); got != nil {
		t.Fatalf("a frame sent under no trace is continued in %+v", got)
	}
}

// An upload's span states the size of all its files, and none when one of them
// states no length.
func TestAnUploadsSpanStatesTheSizeOfAllItsFiles(t *testing.T) {
	gateway := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = io.Copy(io.Discard, r.Body)
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(`{"resourceId":"res-1"}`))
	}))
	defer gateway.Close()
	transport := transportTo(gateway.URL, gateway.Client(), NewVariable("a-token"), nil)
	defer transport.Close()
	unsized := api.ProducedBytes{Open: func() (io.ReadCloser, error) { return io.NopCloser(strings.NewReader("strokes")), nil }}
	for _, c := range []struct {
		further api.ByteSource
		size    attribute.Value
		stated  bool
	}{
		{api.ByteSourceOf([]byte("strokes")), attribute.Int64Value(14), true},
		{unsized, attribute.Value{}, false},
	} {
		tracer := &sampling.Tracer{Samples: true}
		tracing(t, tracer.Provider())
		request := api.PutBinaryRequest{Name: "A sketch", File: api.ByteSourceOf([]byte("picture")), Format: "image/png", StorageUri: "file://sketch.png", Representations: &[]api.PutRepresentationRequest{{File: c.further, Format: "application/vnd.apple.drawing", Rel: api.AddedRepresentationRoleSource, StorageUri: "file://sketch.drawing"}}}
		if _, err := NewHTTPContentTransport(transport).PutBinary(context.Background(), request).Wait(context.Background()); err != nil {
			t.Fatal(err)
		}
		begun := tracer.Named(spanContentPut.name)
		if len(begun) != 1 {
			t.Fatalf("the upload began %d spans of its own, want one", len(begun))
		}
		if size, stated := begun[0].Attributes.Value(keyContentSizeBytes); stated != c.stated || size != c.size {
			t.Errorf("the upload's span states the size %v (%v), want %v (%v)", size.AsInterface(), stated, c.size.AsInterface(), c.stated)
		}
	}
}

// A message's upload and a given text's are each one content.put span, with
// the media type and the size of what is sent, and a read of a conversation or
// of a run begins none (service-telemetry/spans.json).
func TestAConversationsUploadsAreSpansAndItsReadsAreNone(t *testing.T) {
	gateway := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = io.Copy(io.Discard, r.Body)
		w.Header().Set("Content-Type", "application/json")
		_, _ = w.Write([]byte(`{"resourceId":"res-1"}`))
	}))
	defer gateway.Close()
	transport := transportTo(gateway.URL, gateway.Client(), NewVariable("a-token"), nil)
	defer transport.Close()
	content, ctx := NewHTTPContentTransport(transport), context.Background()
	conversation, turn, run := mustID(t, api.ParseConversationId, "c-1"), mustID(t, api.ParseTurnId, "t-1"), mustID(t, api.ParseRunId, "run-1")
	for _, c := range []struct {
		name string
		make func() error
		// format is what the one span states of what is sent, "" for no span.
		format string
	}{
		{"a message", func() error {
			_, err := content.PutMessage(ctx, conversation, turn, api.PutMessageRequest{Name: "Asked", File: api.ByteSourceOf([]byte("five!")), Format: "text/markdown"}).Wait(ctx)
			return err
		}, "text/markdown"},
		{"a given text", func() error {
			_, err := content.PutGivenText(ctx, api.PutGivenTextRequest{MadeAs: api.GivenTextKindToolDefinitions, File: api.ByteSourceOf([]byte("five!"))}).Wait(ctx)
			return err
		}, "application/json"},
		// The gateway's answer is no conversation and no run: the read is made, and fails.
		{"a conversation", func() error { _, _ = content.GetConversation(ctx, conversation); return nil }, ""},
		{"a run", func() error { _, _ = content.GetConversationRun(ctx, conversation, run); return nil }, ""},
	} {
		tracer := &sampling.Tracer{Samples: true}
		tracing(t, tracer.Provider())
		if err := c.make(); err != nil {
			t.Fatal(err)
		}
		begun := tracer.Begun()
		if c.format == "" {
			if len(begun) != 0 {
				t.Errorf("a read of %s began %+v, want no span", c.name, begun)
			}
			continue
		}
		if len(begun) != 1 || begun[0].Name != spanContentPut.name {
			t.Fatalf("%s's upload began %+v, want one %s", c.name, begun, spanContentPut.name)
		}
		if format, _ := begun[0].Attributes.Value(keyContentFormat); format.AsString() != c.format {
			t.Errorf("%s's span states the format %q, want %q", c.name, format.AsString(), c.format)
		}
		if size, _ := begun[0].Attributes.Value(keyContentSizeBytes); size.AsInt64() != 5 {
			t.Errorf("%s's span states the size %v, want 5", c.name, size.AsInterface())
		}
	}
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
	if got := Received(bus.JobClaim.Replies().Result, nil, nil); got != nil {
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

// A frame that brought no trace, on any channel, is read in the root span the
// installed tracer began for its arrival, bus.recv:{channel}, when the tracer
// records that span, whatever propagator is installed: that is the trace the
// work done for it continues, and the trace a job a reply hands over is in. A
// sampler that drops the span leaves the frame in no trace: the dropped
// span's ids are never handed on.
func TestAFrameThatBroughtNoTraceIsInItsArrivalsSpanOnlyWhenTheInstalledTracerRecordsIt(t *testing.T) {
	reply := bus.JobClaim.Replies().Result
	for _, channel := range []bus.Channel{bus.BeckonFocus.Channel(), reply} {
		for _, propagator := range eachPropagator {
			propagating(t, propagator)
			for _, samples := range []bool{true, false} {
				tracer := &sampling.Tracer{Samples: samples}
				tracing(t, tracer.Provider())
				got := Received(channel, nil, nil)
				roots := tracer.RootsNamed(spanBusRecv.named(channel))
				if len(roots) != 1 {
					t.Fatalf("%s, propagating with %T, sampling %v: the tracer began %v", channel, propagator, samples, roots)
				}
				if !samples {
					if got != nil {
						t.Errorf("%s, propagating with %T: a frame whose arrival span was dropped is read in %+v, and the tracer began %v", channel, propagator, got, roots)
					}
					continue
				}
				if got == nil || got.Traceparent != traceparentOf(roots[0].Begun) || got.Tracestate != nil || !strings.HasSuffix(got.Traceparent, "-01") {
					t.Errorf("%s, propagating with %T: a frame whose arrival span was recorded is read in %+v, and the tracer began %v", channel, propagator, got, roots)
				}
			}
		}
	}
}

// Through the transport's own receive path, a frame the frame table delivers,
// which brings no trace, is delivered in its arrival span's trace only when
// the installed tracer records that span: with no tracer installed, and with
// a sampler that drops the span, it is delivered in none. The frame the
// transport delivers and its typed read are in the same trace.
func TestATracelessFrameIsDeliveredInItsArrivalsTraceOnlyWhenTheInstalledTracerRecordsIt(t *testing.T) {
	focus := bus.BeckonFocus.Channel()
	var line string
	for _, c := range readFrameCases(t) {
		var stated struct {
			Channel bus.Channel `json:"channel"`
		}
		if c.Refused || c.Frame == nil || c.Read != nil || json.Unmarshal(c.Frame, &stated) != nil || stated.Channel != focus {
			continue
		}
		line = c.line(t)
		break
	}
	if line == "" {
		t.Fatalf("the frame table delivers no frame of %s", focus)
	}
	if strings.Contains(line, `"`+bus.TraceField+`"`) {
		t.Fatalf("the table's frame %s brings a trace", line)
	}

	gateway := newRecordingGateway(t)
	transport := gateway.transport(nil, []bus.Channel{focus})
	defer transport.Close()
	reading, stop := context.WithTimeout(context.Background(), time.Minute)
	defer stop()
	raw, err := transport.Frames(reading, focus)
	if err != nil {
		t.Fatal(err)
	}
	nextFrame, stopFrames := iter.Pull2(raw)
	defer stopFrames()
	nextFocus, stopFocus := pulledByType(t, reading, NewWire(transport, DefaultClientTiming()), bus.BeckonFocus)
	defer stopFocus()
	until(t, "the stream to open", func() bool { return transport.State().Value() == api.ConnectionStateOpen })

	recording, dropping := &sampling.Tracer{Samples: true}, &sampling.Tracer{Samples: false}
	for at, setup := range []struct {
		name     string
		provider trace.TracerProvider
		// began is the tracer installed, nil for none.
		began *sampling.Tracer
	}{
		{"with no tracer installed", noop.NewTracerProvider(), nil},
		{"with a tracer that records the arrival span", recording.Provider(), recording},
		{"with a sampler that drops the arrival span", dropping.Provider(), dropping},
	} {
		tracing(t, setup.provider)
		gateway.sendData(fmt.Sprintf("traceless-%d", at), line)
		frame, err, ok := nextFrame()
		if !ok || err != nil {
			t.Fatalf("%s: the transport does not deliver the frame: %v", setup.name, err)
		}
		typed, err, ok := nextFocus()
		if !ok || err != nil {
			t.Fatalf("%s: the typed read does not read the frame: %v", setup.name, err)
		}
		var want *api.TraceCarrier
		if setup.began != nil {
			roots := setup.began.RootsNamed(spanBusRecv.named(focus))
			if len(roots) != 1 {
				t.Fatalf("%s: the tracer began %v", setup.name, roots)
			}
			if setup.began.Samples {
				want = &api.TraceCarrier{Traceparent: traceparentOf(roots[0].Begun)}
			}
		}
		if !reflect.DeepEqual(frame.Trace, want) {
			t.Errorf("%s: the frame is delivered in %+v, want %+v", setup.name, frame.Trace, want)
		}
		if !reflect.DeepEqual(typed.Trace, frame.Trace) {
			t.Errorf("%s: the typed read is in %+v, and the frame in %+v", setup.name, typed.Trace, frame.Trace)
		}
	}
}
