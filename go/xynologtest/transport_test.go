package xynologtest_test

// The double's failures, as a transport's are told
// (protocol/contract/TRANSPORT-CONTRACT.md § Failures), and the frames sent
// through it, as a gateway relays them (EVENT-BUS § Trace context on a
// relayed frame).

import (
	"context"
	"encoding/json"
	"fmt"
	"iter"
	"reflect"
	"slices"
	"testing"

	"go.opentelemetry.io/otel"
	"go.opentelemetry.io/otel/trace/noop"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/sampling"
	"github.com/xynolog/sdk/go/internal/timing"
	"github.com/xynolog/sdk/go/xynologtest"
)

// The first listener of the double's failures is told, of those failed
// before it listened, the latest ErrorsKeptForFirstReaderCount, in order,
// and then what follows; a later listener is told only what follows it.
func TestTheFirstListenerOfTheDoublesFailuresIsToldTheLatestFailedBeforeIt(t *testing.T) {
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{})
	defer transport.Close()
	most := timing.ErrorsKeptForFirstReaderCount
	beyond := 5
	failed := make([]*xynolog.TransportError, most+beyond)
	for n := range failed {
		failed[n] = &xynolog.TransportError{Code: api.TransportErrorCodeUnavailable, Message: fmt.Sprintf("failure %d", n)}
		transport.Fail(failed[n])
	}

	var first, later []*xynolog.TransportError
	stopFirst := transport.Failures(func(failure *xynolog.TransportError) { first = append(first, failure) })
	defer stopFirst()
	stopLater := transport.Failures(func(failure *xynolog.TransportError) { later = append(later, failure) })
	defer stopLater()
	following := &xynolog.TransportError{Code: api.TransportErrorCodeUnavailable, Message: "after both listened"}
	transport.Fail(following)

	if want := append(slices.Clone(failed[beyond:]), following); !slices.Equal(first, want) {
		t.Errorf("the first listener was told %d failures, want the latest %d failed before it, in order, and what followed", len(first), most)
	}
	if want := []*xynolog.TransportError{following}; !slices.Equal(later, want) {
		t.Errorf("a later listener was told %v, want %v", later, want)
	}
}

// A first listener who comes after the double has closed is told nothing:
// what was kept for it was let go of at the close.
func TestAFirstListenerWhoComesAfterTheDoubleHasClosedIsToldNothing(t *testing.T) {
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{})
	transport.Fail(&xynolog.TransportError{Code: api.TransportErrorCodeUnavailable, Message: "HTTP 503"})
	transport.Close()

	var told []*xynolog.TransportError
	stop := transport.Failures(func(failure *xynolog.TransportError) { told = append(told, failure) })
	stop()

	if len(told) != 0 {
		t.Errorf("a first listener after the close was told %v, want nothing", told)
	}
}

// heard is what a double delivers into a bus bridged into it.
type heard struct {
	frames  []xynolog.Frame
	refused []*api.FrameRefusal
}

func (h *heard) Deliver(frame xynolog.Frame)              { h.frames = append(h.frames, frame) }
func (h *heard) DeliverRefusal(refusal *api.FrameRefusal) { h.refused = append(h.refused, refusal) }

// sentUnder is the trace a test sends in.
func sentUnder() *api.TraceCarrier {
	state := "congo=t61rcWkgMzE"
	return &api.TraceCarrier{Traceparent: "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01", Tracestate: &state}
}

// traces is the trace of each of frames.
func traces(frames []xynolog.Frame) []*api.TraceCarrier {
	of := make([]*api.TraceCarrier, len(frames))
	for i, frame := range frames {
		of[i] = frame.Trace
	}
	return of
}

// A frame emitted through the double comes back to a stream that names its
// channel, and is kept in Emitted, in the trace it was sent in, written as
// W3C trace context, as a gateway stamps the trace its request carried; one
// sent in no trace has none. One on a channel the stream does not name is
// kept, and does not come back.
func TestAFrameEmittedThroughTheDoubleComesBackInTheTraceItWasSentIn(t *testing.T) {
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: []bus.Channel{bus.BeckonFocus.Channel()}})
	defer transport.Close()
	var listener heard
	transport.BridgeInto(&listener)
	traced := xynolog.Continuing(context.Background(), sentUnder())
	focus := map[string]any{"resourceId": "res-1"}

	for _, emit := range []struct {
		ctx     context.Context
		channel bus.Channel
		payload map[string]any
	}{
		{traced, bus.BeckonFocus.Channel(), focus},
		{context.Background(), bus.BeckonFocus.Channel(), focus},
		{traced, bus.BeckonSparkle.Channel(), map[string]any{"annotationId": "ann-1"}},
	} {
		if _, _, err := transport.Emit(emit.ctx, emit.channel, emit.payload, api.Envelope{}); err != nil {
			t.Fatalf("emitting on %s: %v", emit.channel, err)
		}
	}

	if want := []*api.TraceCarrier{sentUnder(), nil}; !reflect.DeepEqual(traces(listener.frames), want) {
		t.Errorf("the frames that came back are in %+v, want %+v", traces(listener.frames), want)
	}
	for _, frame := range listener.frames {
		if frame.Channel != bus.BeckonFocus.Channel() {
			t.Errorf("a frame on %s came back to a stream that does not name it", frame.Channel)
		}
	}
	if want := []*api.TraceCarrier{sentUnder(), nil, sentUnder()}; !reflect.DeepEqual(traces(transport.Emitted()), want) {
		t.Errorf("Emitted keeps traces %+v, want %+v", traces(transport.Emitted()), want)
	}
}

// A request comes back in the trace it was sent in before its reply, which
// comes in none, as a gateway relays it; a request the wire rejects never
// reached the gateway, and does not come back.
func TestARequestComesBackBeforeItsReplyAndNoneTheWireRejects(t *testing.T) {
	operation := bus.BrowseKbRequested
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{
		Schedule: []xynologtest.FaultAction{xynologtest.Deliver{}, xynologtest.RejectEmit{}},
		MakeResponse: func(bus.Channel, json.RawMessage) (json.RawMessage, error) {
			return json.RawMessage(`{"name":"KB","domain":"example.org"}`), nil
		},
		Channels: []bus.Channel{operation.Request().Channel(), operation.Result().Channel(), operation.Failure().Channel()},
	})
	defer transport.Close()
	var listener heard
	transport.BridgeInto(&listener)
	traced := xynolog.Continuing(context.Background(), sentUnder())

	first, second := "c-1", "c-2"
	if _, _, err := transport.Emit(traced, operation.Request().Channel(), map[string]any{}, api.Envelope{CorrelationId: &first}); err != nil {
		t.Fatalf("the first request: %v", err)
	}
	if _, _, err := transport.Emit(traced, operation.Request().Channel(), map[string]any{}, api.Envelope{CorrelationId: &second}); err == nil {
		t.Fatal("the request the schedule rejects was accepted")
	}

	got := make([]string, len(listener.frames))
	for i, frame := range listener.frames {
		got[i] = fmt.Sprintf("%s %s", frame.Channel, *frame.CorrelationId)
	}
	if want := []string{"browse:kb-requested c-1", "browse:kb-result c-1"}; !slices.Equal(got, want) {
		t.Fatalf("came back %v, want %v", got, want)
	}
	if want := []*api.TraceCarrier{sentUnder(), nil}; !reflect.DeepEqual(traces(listener.frames), want) {
		t.Errorf("the request and its reply came back in %+v, want %+v", traces(listener.frames), want)
	}
	if len(listener.refused) != 0 {
		t.Errorf("refused %v", listener.refused)
	}
}

// A job a claim over the double is handed, in a reply of no trace, is in the
// trace that reply's arrival began, as it is over the wire (WORKER-CONTRACT
// T1): the double marks the arrival as a transport does, as a root of its
// own, never a child of the claim's emit. So the installed tracer's sampler,
// parent-based as OpenTelemetry's default is, records what is done for the
// job.
func TestAJobHeldOverTheDoubleIsInItsRepliesArrivalsTraceAndWhatIsDoneForItIsRecorded(t *testing.T) {
	tracer := &sampling.Tracer{Samples: true}
	otel.SetTracerProvider(tracer.Provider())
	t.Cleanup(func() { otel.SetTracerProvider(noop.NewTracerProvider()) })

	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: xynolog.JobClaimChannels})
	defer transport.Close()
	transport.QueueReply(bus.JobRegisterWorkers.Request().Channel(), json.RawMessage(`{"held":[]}`))
	transport.QueueReply(bus.JobClaim.Request().Channel(), json.RawMessage(`{"job":{"status":"running","metadata":{"id":"job-1","type":"mark",`+
		`"userId":"did:web:example.org:users:alice","created":"2026-10-01T00:00:00.000Z","revision":2,"retryCount":0,"maxRetries":1},`+
		`"params":{"resourceId":"res-1","motivation":"highlighting"},"attempt":1,"holder":"did:web:example.org:agents:worker",`+
		`"startedAt":"2026-10-01T00:00:01.000Z","progress":{},"heardAt":"2026-10-01T00:00:01.000Z"}}`))
	client := xynologtest.NewTestClient(xynologtest.TestClientConfig{Transport: transport, Timing: xynolog.DefaultClientTiming()}).Client
	defer client.Close()
	var marks []api.JobFilter
	if err := json.Unmarshal([]byte(`[{"jobType":"mark","params":{"motivation":"highlighting"}}]`), &marks); err != nil {
		t.Fatal(err)
	}
	claims := client.Job.Claim(xynolog.NewWorker(marks, nil, nil), nil)
	next, stop := iter.Pull2(claims.All())
	defer stop()
	job, err, more := next()
	if !more || err != nil {
		t.Fatalf("no job was held: %v", err)
	}

	arrivals := tracer.Named("bus.recv:" + string(bus.JobClaim.Replies().Result))
	if len(arrivals) != 1 {
		t.Fatalf("the reply's arrival was marked by %+v", arrivals)
	}
	arrival := arrivals[0]
	if arrival.Parent.IsValid() || !arrival.Begun.IsSampled() {
		t.Fatalf("the reply's arrival is marked under %+v, in %+v: not a sampled root", arrival.Parent, arrival.Begun)
	}
	in := "00-" + arrival.Begun.TraceID().String() + "-" + arrival.Begun.SpanID().String() + "-" + arrival.Begun.TraceFlags().String()
	held := job.Trace()
	if held.Traceparent != in || held.Tracestate != nil {
		t.Fatalf("the job is held in %+v, not its reply's arrival's %s", held, in)
	}

	_, work := otel.Tracer("worker").Start(xynolog.Continuing(context.Background(), &held), "work")
	work.End()
	worked := tracer.Named("work")
	if len(worked) != 1 || worked[0].Parent.SpanID() != arrival.Begun.SpanID() || worked[0].Parent.TraceID() != arrival.Begun.TraceID() || !work.IsRecording() {
		t.Fatalf("what was done for the job, %+v, is not recorded as the arrival's child", worked)
	}
}
