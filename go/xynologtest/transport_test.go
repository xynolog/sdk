package xynologtest_test

// The double's failures, as a transport's are told
// (protocol/contract/TRANSPORT-CONTRACT.md § Failures), and the frames sent
// through it, as a gateway relays them (EVENT-BUS § Trace context on a
// relayed frame).

import (
	"context"
	"encoding/json"
	"fmt"
	"reflect"
	"slices"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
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
		{traced, bus.BeckonHover.Channel(), map[string]any{"annotationId": "ann-1"}},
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
