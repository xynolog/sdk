package xynolog

// What a stream's reader takes for a frame, held to bus/frame-cases.json: the
// table every SDK's stream reader runs.
//
// Each case's line is carried by a stream, and after it a frame of each
// channel read by type here that is read cleanly, so the stream is seen to go
// on past it. What the transport delivers or refuses, what a typed read of
// beckon:focus, of browse:resource-result, of browse:resource-failed and of
// gather:failed is given, what the failure report is told, and what becomes
// of a request awaiting the case's reply are each held to the case.

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"iter"
	"net/http"
	"reflect"
	"slices"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

// quotedID is the correlation id a case states, quoted, or "none".
func quotedID(correlationID *string) string {
	if correlationID == nil {
		return "none"
	}
	return fmt.Sprintf("%q", *correlationID)
}

// frameCase is what a case of the table states, whichever of its members it
// is.
type frameCase struct {
	Why string
	// Frame is the case's frame as JSON; nil for a case whose line is Data.
	Frame json.RawMessage
	// Read is what the typed reader of the frame's channel reads of its
	// payload, where that is not the payload as the frame states it.
	Read json.RawMessage
	// Data is the line of a case that is no JSON, or that holds a number no
	// double holds, in place of a frame.
	Data    string
	Refused bool
	Member  string
	Reason  api.FrameRefusalReason
	Told    protocoldata.BusFrameCasesTold
	// Payload is the payload the case's refusal carries: `as it came`, its
	// frame's payload as the frame states it, or `none`.
	Payload protocoldata.BusFrameCasesPayload
	// CorrelationID is the correlation id the case's refusal carries; nil
	// when it carries none.
	CorrelationID *string
	// Request is what becomes of a request awaiting the reply awaitedID
	// names on the frame's channel; nil for a case that states no request.
	Request *protocoldata.BusFrameCasesRequest
}

// line is the data line the case's stream carries: its frame on one line, as
// BusFrame says a frame is serialised, or its data as the table spells it.
func (c frameCase) line(t *testing.T) string {
	if c.Frame == nil {
		return c.Data
	}
	var one bytes.Buffer
	if err := json.Compact(&one, c.Frame); err != nil {
		t.Fatal(err)
	}
	return one.String()
}

// statedFrame is what a case's line states of its frame's channel and
// payload.
type statedFrame struct {
	Channel bus.Channel     `json:"channel"`
	Payload json.RawMessage `json:"payload"`
}

// stated is what the case's line states of its frame's channel and payload:
// its frame's, or its data's, which is JSON whose numbers no double holds are
// kept here as their text.
func (c frameCase) stated(t *testing.T) statedFrame {
	t.Helper()
	text := []byte(c.Data)
	if c.Frame != nil {
		text = c.Frame
	}
	var stated statedFrame
	if err := json.Unmarshal(text, &stated); err != nil {
		t.Fatalf("%s: %v", c.Why, err)
	}
	return stated
}

// refusedPayload is the payload the case's refusal carries, as its `payload`
// states it.
func (c frameCase) refusedPayload(t *testing.T) json.RawMessage {
	t.Helper()
	switch c.Payload {
	case protocoldata.BusFrameCasesPayloadNone:
		return nil
	case protocoldata.BusFrameCasesPayloadAsItCame:
		var payload json.RawMessage
		if c.Frame != nil {
			payload = c.stated(t).Payload
		}
		if payload == nil {
			t.Fatalf("%s: its refusal carries its frame's payload as it came, and the case states no frame's payload", c.Why)
		}
		return payload
	default:
		t.Fatalf("%s: a payload the table does not give: %q", c.Why, c.Payload)
		return nil
	}
}

func readFrameCases(t *testing.T) []frameCase {
	t.Helper()
	table := protocoldata.LoadBusFrameCases(protocolroot.Root)
	if len(table.Cases) == 0 {
		t.Fatal("the table was not read")
	}
	var cases []frameCase
	for _, item := range table.Cases {
		switch {
		case item.Delivered != nil:
			row := item.Delivered
			frame, err := json.Marshal(row.Frame)
			if err != nil {
				t.Fatal(err)
			}
			cases = append(cases, frameCase{Why: row.Why, Frame: frame, Read: row.Read})
		case item.FrameRefused != nil:
			row := item.FrameRefused
			cases = append(cases, frameCase{Why: row.Why, Frame: row.Frame, Refused: row.Refused, Member: row.Member, Reason: api.FrameRefusalReason(row.Reason),
				Told: row.Told, Payload: row.Payload, CorrelationID: row.CorrelationId, Request: row.Request})
		case item.LineRefused != nil:
			row := item.LineRefused
			cases = append(cases, frameCase{Why: row.Why, Data: row.Data, Refused: row.Refused, Member: row.Member, Reason: api.FrameRefusalReason(row.Reason),
				Told: row.Told, Payload: protocoldata.BusFrameCasesPayload(row.Payload), CorrelationID: row.CorrelationId, Request: row.Request})
		default:
			t.Fatal("a case of no member the table's model states")
		}
	}
	return cases
}

// namedChannels is each channel a case's frame, or its data line, names by
// a string: the channels this runner's transport subscribes to.
func namedChannels(cases []frameCase) []bus.Channel {
	var named []bus.Channel
	for _, c := range cases {
		text := []byte(c.Data)
		if c.Frame != nil {
			text = c.Frame
		}
		var line struct {
			Channel any `json:"channel"`
		}
		if json.Unmarshal(text, &line) != nil {
			continue
		}
		if channel, isText := line.Channel.(string); isText && !slices.Contains(named, bus.Channel(channel)) {
			named = append(named, bus.Channel(channel))
		}
	}
	return named
}

// awaitedID is the correlation id a request's case names its request's by.
const awaitedID = "c-1"

// after is the frame each case's line is followed by, last.
const after = `{"channel":"beckon:focus","payload":{"resourceId":"after"}}`

// afterResult is the frame of browse:resource-result each case's line is
// followed by, before after.
const afterResult = `{"channel":"browse:resource-result","payload":{"response":{"resource":{"@context":"https://schema.org/","@id":"after","name":"after","representations":[]},"lastSequence":1}}}`

func isAfter(t *testing.T, frame Frame) bool {
	return frame.Channel == bus.BeckonFocus.Channel() && sameJSON(t, string(frame.Payload), `{"resourceId":"after"}`)
}

func isAfterResult(t *testing.T, frame Frame) bool {
	return frame.Channel == bus.BrowseResourceResult.Channel() && sameJSON(t, string(frame.Payload), `{"response":{"resource":{"@context":"https://schema.org/","@id":"after","name":"after","representations":[]},"lastSequence":1}}`)
}

// afterFailures is the frame of each failure channel read by type here each
// case's line is followed by, before afterResult.
var afterFailures = map[bus.Channel]string{
	bus.BrowseResourceFailed.Channel(): `{"channel":"browse:resource-failed","payload":{"message":"after"}}`,
	bus.GatherFailed.Channel():         `{"channel":"gather:failed","payload":{"message":"after","annotationId":"after"}}`,
}

func isAfterFailure(t *testing.T, frame Frame) bool {
	after, read := afterFailures[frame.Channel]
	if !read {
		return false
	}
	var stated struct {
		Payload json.RawMessage `json:"payload"`
	}
	if err := json.Unmarshal([]byte(after), &stated); err != nil {
		t.Fatal(err)
	}
	return sameJSON(t, string(frame.Payload), string(stated.Payload))
}

// typedRead is what a typed read gives until the frame it stops at: each
// payload it reads, written again as JSON, and each error, which must be a
// *api.FrameRefusal.
func typedRead[P any](t *testing.T, why string, next func() (api.Delivered[P], error, bool), stop func(api.Delivered[P]) bool) ([]string, []*api.FrameRefusal) {
	t.Helper()
	var reads []string
	var refusals []*api.FrameRefusal
	for {
		read, err, ok := next()
		if !ok {
			t.Fatalf("%s: a typed read ended", why)
		}
		if err == nil {
			if stop(read) {
				return reads, refusals
			}
			written, err := json.Marshal(read.Payload)
			if err != nil {
				t.Fatalf("%s: what a typed read gives does not encode: %v", why, err)
			}
			reads = append(reads, string(written))
			continue
		}
		var refusal *api.FrameRefusal
		if !errors.As(err, &refusal) {
			t.Fatalf("%s: a typed read gives %v in a frame's place, which is no *api.FrameRefusal", why, err)
		}
		refusals = append(refusals, refusal)
	}
}

// pulledByType is the frames a typed read of c gives, one at a time, until
// stop stops the read.
func pulledByType[P any](t *testing.T, ctx context.Context, w *Wire, c bus.Global[P]) (next func() (api.Delivered[P], error, bool), stop func()) {
	t.Helper()
	frames, err := Frames(ctx, w, c)
	if err != nil {
		t.Fatal(err)
	}
	return iter.Pull2(frames)
}

// refusedAsStated is whether refusal is the case's refusal of a frame on
// channel whose payload is payload: on no scope, naming the member and
// reason it states, and carrying the correlation id it states.
func refusedAsStated(t *testing.T, c frameCase, channel bus.Channel, payload json.RawMessage, refusal *api.FrameRefusal) bool {
	carried, isJSON := refusal.Payload.(json.RawMessage)
	samePayload := (refusal.Payload == nil) == (payload == nil) && (payload == nil || isJSON && sameJSON(t, string(carried), string(payload)))
	named := refusedFrame(refusal)
	return named.Channel == channel && refusal.Member == c.Member && refusal.Reason == c.Reason && reflect.DeepEqual(named.CorrelationId, c.CorrelationID) && refusal.Scope == nil && samePayload
}

func TestEachFrameOfTheTableIsDeliveredAsItStatesOrRefusedAndToldToWhomItStates(t *testing.T) {
	gateway := newRecordingGateway(t)
	cases := readFrameCases(t)
	channels := namedChannels(cases)
	transport := NewHTTPTransport(HTTPTransportConfig{
		BaseURL:  gateway.URL,
		Token:    NewVariable("t"),
		Channels: channels,
		HTTP:     &http.Client{Transport: &http.Transport{}},
		Timing:   DefaultTransportTiming(),
	})
	defer transport.Close()
	var toldMu sync.Mutex
	var told []*TransportError
	defer transport.Failures(func(failure *TransportError) {
		toldMu.Lock()
		defer toldMu.Unlock()
		told = append(told, failure)
	})()
	reading, stop := context.WithTimeout(context.Background(), time.Minute)
	defer stop()
	raw, err := transport.Frames(reading, channels...)
	if err != nil {
		t.Fatal(err)
	}
	nextFrame, stopFrames := iter.Pull2(raw)
	defer stopFrames()
	wire := NewWire(transport, DefaultClientTiming())
	nextFocus, stopFocus := pulledByType(t, reading, wire, bus.BeckonFocus)
	defer stopFocus()
	nextResult, stopResults := pulledByType(t, reading, wire, bus.BrowseResourceResult)
	defer stopResults()
	nextResourceFailure, stopResourceFailures := pulledByType(t, reading, wire, bus.BrowseResourceFailed)
	defer stopResourceFailures()
	nextGatherFailure, stopGatherFailures := pulledByType(t, reading, wire, bus.GatherFailed)
	defer stopGatherFailures()
	until(t, "the stream to open", func() bool { return transport.State().Value() == api.ConnectionStateOpen })

	for at, c := range cases {
		var pending *PendingReply
		if c.Request != nil {
			pending = transport.TrackReply(awaitedID, bus.BrowseResourceRequested.Result().Channel(), bus.BrowseResourceRequested.Failure().Channel())
		}
		gateway.sendData(fmt.Sprintf("line-%d", at), c.line(t))
		for channel, failure := range afterFailures {
			gateway.sendData(fmt.Sprintf("after-%s-%d", channel, at), failure)
		}
		gateway.sendData(fmt.Sprintf("after-result-%d", at), afterResult)
		gateway.sendData(fmt.Sprintf("after-%d", at), after)

		var delivered []Frame
		var refused []*api.FrameRefusal
		for {
			frame, err, ok := nextFrame()
			if !ok {
				t.Fatalf("%s: the transport's frames ended", c.Why)
			}
			if err != nil {
				refusal, isRefusal := err.(*api.FrameRefusal)
				if !isRefusal {
					t.Fatalf("%s: the transport gives %v in a frame's place, which is no *api.FrameRefusal", c.Why, err)
				}
				if named := refusedFrame(refusal); frame.Channel != named.Channel || !reflect.DeepEqual(frame.Envelope, named.Envelope) || frame.Payload != nil {
					t.Errorf("%s: the transport gives %+v beside its refusal, and not the channel and envelope it names", c.Why, frame)
				}
				refused = append(refused, refusal)
				continue
			}
			if isAfter(t, frame) {
				break
			}
			if isAfterResult(t, frame) || isAfterFailure(t, frame) {
				continue
			}
			delivered = append(delivered, frame)
		}
		readBy := map[bus.Channel][]*api.FrameRefusal{}
		// readAs is what each failure channel's typed reader reads, written again as JSON.
		readAs := map[bus.Channel][]string{}
		_, readBy[bus.BeckonFocus.Channel()] = typedRead(t, c.Why, nextFocus, func(focus api.Delivered[api.BeckonFocusEvent]) bool {
			return focus.Payload.ResourceId.String() == "after"
		})
		_, readBy[bus.BrowseResourceResult.Channel()] = typedRead(t, c.Why, nextResult, func(result api.Delivered[api.BrowseResourceResult]) bool {
			return result.Payload.Response.Resource.Name == "after"
		})
		readAs[bus.BrowseResourceFailed.Channel()], readBy[bus.BrowseResourceFailed.Channel()] = typedRead(t, c.Why, nextResourceFailure, func(failure api.Delivered[api.CommandError]) bool {
			return failure.Payload.Message == "after"
		})
		readAs[bus.GatherFailed.Channel()], readBy[bus.GatherFailed.Channel()] = typedRead(t, c.Why, nextGatherFailure, func(failure api.Delivered[api.GatherFailed]) bool {
			return failure.Payload.Message == "after"
		})
		// readOnlyOn holds every failure channel's typed reader to read nothing, but the reader of on.
		readOnlyOn := func(on bus.Channel) {
			for channel, reads := range readAs {
				if channel != on && len(reads) != 0 {
					t.Errorf("%s: the typed reader of %s reads %v, and the table delivers it nothing", c.Why, channel, reads)
				}
			}
		}
		toldMu.Lock()
		failures := told
		told = nil
		toldMu.Unlock()
		var reported []string
		for _, failure := range failures {
			_, stated := failure.Status()
			reported = append(reported, fmt.Sprintf("%s %v %s", failure.Code, stated, failure.Message))
		}

		if pending != nil {
			switch *c.Request {
			case protocoldata.BusFrameCasesRequestFails:
				stated := c.stated(t)
				select {
				case refusal := <-pending.Refused():
					if !refusedAsStated(t, c, stated.Channel, c.refusedPayload(t), refusal) {
						t.Errorf("%s: the request awaiting %s is told %+v, and the table states %s refused at %q, %s", c.Why, awaitedID, refusal, c.line(t), c.Member, c.Reason)
					}
				case reply := <-pending.Reply():
					t.Errorf("%s: the request awaiting %s is answered with %+v, and the table says it fails with the refusal", c.Why, awaitedID, reply)
				default:
					t.Errorf("%s: the request awaiting %s is told nothing, and the table says it fails with the refusal", c.Why, awaitedID)
				}
			case protocoldata.BusFrameCasesRequestWaits:
				select {
				case refusal := <-pending.Refused():
					t.Errorf("%s: the request awaiting %s is told %+v, and the table says it goes on waiting", c.Why, awaitedID, refusal)
				case reply := <-pending.Reply():
					t.Errorf("%s: the request awaiting %s is answered with %+v, and the table says it goes on waiting", c.Why, awaitedID, reply)
				default:
				}
			default:
				t.Fatalf("%s: a request the table does not give: %q", c.Why, *c.Request)
			}
			pending.Release()
		}

		if !c.Refused {
			stated := c.stated(t)
			var envelope api.Envelope
			if err := json.Unmarshal(c.Frame, &envelope); err != nil {
				t.Fatal(err)
			}
			if len(delivered) != 1 {
				t.Errorf("%s: delivered %+v, and the table states one frame", c.Why, delivered)
			} else if frame := delivered[0]; frame.Channel != stated.Channel || !reflect.DeepEqual(frame.Envelope, envelope) || !sameJSON(t, string(frame.Payload), string(stated.Payload)) {
				t.Errorf("%s: read as %+v, and the table states %s", c.Why, frame, c.Frame)
			}
			// The table states what its transport delivers, and a reply it delivers may not be its channel's by type: only beckon:focus's typed reader is held here, and the typed reader of a failure's channel.
			if refusals := readBy[bus.BeckonFocus.Channel()]; len(refused) != 0 || len(refusals) != 0 || len(reported) != 0 {
				t.Errorf("%s: a frame delivered is refused as %v, to the reader of beckon:focus as %v, or told to the failure report as %v", c.Why, refused, refusals, reported)
			}
			readOnlyOn(stated.Channel)
			reads, readByType := readAs[stated.Channel]
			if !readByType {
				if c.Read != nil {
					t.Fatalf("%s: the table states what the typed reader of %s reads, and this runner reads it by no type", c.Why, stated.Channel)
				}
				continue
			}
			// What the typed reader reads, by the table: the payload as the frame states it, unless the case says otherwise.
			want := stated.Payload
			if c.Read != nil {
				want = c.Read
			}
			if refusals := readBy[stated.Channel]; len(refusals) != 0 || len(reads) != 1 || !sameJSON(t, reads[0], string(want)) {
				t.Errorf("%s: the typed reader of %s reads %v and refuses %v, and the table says it reads %s", c.Why, stated.Channel, reads, refusals, want)
			}
			continue
		}
		readOnlyOn("")

		fault := api.Fault{Member: c.Member, Reason: c.Reason}
		switch c.Told {
		case protocoldata.BusFrameCasesToldReaders:
			stated := c.stated(t)
			payload := c.refusedPayload(t)
			refusals, read := readBy[stated.Channel]
			if !read {
				t.Fatalf("%s: the case is told to the readers of %s, and this runner reads %v", c.Why, stated.Channel, channels)
			}
			want := fmt.Sprintf("a frame on %s is not that channel's: %s", stated.Channel, fault)
			if len(refusals) != 1 || refusals[0].Error() != want || !refusedAsStated(t, c, stated.Channel, payload, refusals[0]) {
				t.Errorf("%s: its reader is given %+v, and the table says it is given one refusal, %q, carrying %s", c.Why, refusals, want, quotedID(c.CorrelationID))
			}
			for channel, others := range readBy {
				if channel != stated.Channel && len(others) != 0 {
					t.Errorf("%s: the reader of %s is given %+v, and the frame is on %s", c.Why, channel, others, stated.Channel)
				}
			}
			if len(reported) != 0 {
				t.Errorf("%s: told to the failure report as %v, and the table says it is told to its readers", c.Why, reported)
			}
			// BusFrame takes any object for a payload: a fault within one is its channel's reader's to find, and the transport delivers the frame. A line stated as data holds a number no double holds, which the transport refuses wherever it is.
			if c.Frame != nil && strings.HasPrefix(c.Member, "payload.") {
				if len(delivered) != 1 || len(refused) != 0 {
					t.Errorf("%s: the transport delivers %+v and refuses %+v, and BusFrame allows the frame", c.Why, delivered, refused)
				}
				continue
			}
			if len(delivered) != 0 || len(refused) != 1 {
				t.Errorf("%s: the transport delivers %+v and refuses %+v, and the table says it refuses the frame once", c.Why, delivered, refused)
				continue
			}
			if !refusedAsStated(t, c, stated.Channel, payload, refused[0]) {
				t.Errorf("%s: refused as %+v, and the table states %s refused at %q, %s, carrying %s", c.Why, refused[0], c.line(t), c.Member, c.Reason, quotedID(c.CorrelationID))
			}
		case protocoldata.BusFrameCasesToldFailureReport:
			if c.refusedPayload(t) != nil {
				t.Fatalf("%s: the table says the failure report is told, which is given no payload, and its refusal carries one", c.Why)
			}
			want := fmt.Sprintf("%s false the stream carried what is not a frame: %s", api.TransportErrorCodeError, fault)
			if len(reported) != 1 || reported[0] != want {
				t.Errorf("%s: the failure report is told %v, and the table says it is told %q", c.Why, reported, want)
			}
			if len(delivered) != 0 || len(refused) != 0 {
				t.Errorf("%s: delivered as %+v, or refused as %+v, and the table says the frame names no reader", c.Why, delivered, refused)
			}
			for channel, refusals := range readBy {
				if len(refusals) != 0 {
					t.Errorf("%s: the reader of %s is given %+v, and the table says the frame names no reader", c.Why, channel, refusals)
				}
			}
		default:
			t.Fatalf("%s: told to whom the table does not give: %q", c.Why, c.Told)
		}
	}
}
