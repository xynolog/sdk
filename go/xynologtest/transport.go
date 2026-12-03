package xynologtest

// A scriptable xynolog.Transport with no wire, for tests.
//
// Two things are scripted, and they are different things. The wire, by a
// schedule of faults applied one to each request in turn: deliver its reply,
// drop it, delay it, deliver it twice, or refuse the emit. And the gateway,
// by the responses queued for each operation. So "the first reply is lost and
// the retry sees the next page" can be said: a dropped reply still spends its
// queued response, because the gateway answered and the wire ate it.
//
// A request can be scripted to be answered with a failure (RefuseWhen): the
// answer a peer gives when it will not do what was asked. That is not the
// wire failing, and the schedule applies to it as to any reply.
//
// A request nobody scripted a response for is refused, naming the operation.
// A double that answered it with an empty success would hand its caller a
// reply whose every field is absent, which fails far from its cause.
//
// What is emitted through it is delivered through it, to whoever listens, as
// a gateway gives a frame to its subscribers, in the trace it was sent in,
// written as W3C trace context as the gateway stamps the traceparent its
// request carried; a reply is sent in none. Each frame it carries arrives as
// a frame the SDK's transport reads arrives: its arrival is marked in the
// trace it was sent under (xynolog.Received), and it is delivered in the
// trace that marking returns. So a job a claim is answered with is in the
// trace its reply's arrival began when the installed tracer records that
// span, as it is over the wire (WORKER-CONTRACT T1). All of its variation
// comes in through the schedule, so a test that fixes the schedule fixes the
// run.

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"iter"
	"slices"
	"sort"
	"strings"
	"sync"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/kept"
	"github.com/xynolog/sdk/go/internal/timing"
	"github.com/xynolog/sdk/go/internal/wiretrace"
)

// MakeResponse is what the gateway answers a request with, given its
// operation (the request's channel) and its payload as it was sent: the
// reply's response, or nil for a reply that carries none. An error refuses
// the emit, as RefuseUnscriptedOperation does.
type MakeResponse func(operation bus.Channel, payload json.RawMessage) (json.RawMessage, error)

// Refuse is the failure the gateway answers a request with, when it answers
// it with one: the payload of the operation's failure channel, such as
// {"code":"not-found","message":"…"}; nil when it does not refuse it.
type Refuse func(operation bus.Channel, payload json.RawMessage) json.RawMessage

// stamped is what a gateway stamps on a payload: no part of what was asked.
var stamped = []string{bus.TraceField, bus.UserField}

// RetryKeyOf is a request's identity across retries: its channel and its
// payload, less what the gateway stamps on it, its members in name order.
func RetryKeyOf(channel bus.Channel, payload json.RawMessage) string {
	var members map[string]json.RawMessage
	if err := json.Unmarshal(payload, &members); err != nil {
		panic(fmt.Sprintf("xynologtest: a request's payload is not an object: %s", payload))
	}
	names := make([]string, 0, len(members))
	for name := range members {
		if !slices.Contains(stamped, name) {
			names = append(names, name)
		}
	}
	sort.Strings(names)
	var b bytes.Buffer
	b.WriteByte('[')
	for i, name := range names {
		if i > 0 {
			b.WriteByte(',')
		}
		quoted, _ := json.Marshal(name)
		b.WriteByte('[')
		b.Write(quoted)
		b.WriteByte(',')
		if err := json.Compact(&b, members[name]); err != nil {
			panic(fmt.Sprintf("xynologtest: %s of a request's payload is not JSON: %v", name, err))
		}
		b.WriteByte(']')
	}
	b.WriteByte(']')
	return string(channel) + " " + b.String()
}

// RefuseUnscriptedOperation is what answers a request nothing was scripted
// for: a refusal that names the operation, never a response made up.
func RefuseUnscriptedOperation(operation bus.Channel, _ json.RawMessage) (json.RawMessage, error) {
	return nil, &xynolog.TransportError{
		Code: api.TransportErrorCodeError,
		Message: fmt.Sprintf(`No response scripted for bus operation %q. `+
			`Script one with QueueReply(%q, …) or build the transport with a MakeResponse that answers it.`, operation, operation),
	}
}

// FaultyConfig is how a FaultyTransport answers.
type FaultyConfig struct {
	// Schedule is what the wire does to each request: the i-th meets
	// Schedule[i % len(Schedule)]. With none, every reply is delivered.
	Schedule []FaultAction
	// MakeResponse answers every request no queued response does. With none,
	// such a request is refused by name (RefuseUnscriptedOperation).
	MakeResponse MakeResponse
	// Channels is the global channels its stream names, as a transport's
	// are: a frame of no scope arrives only on one of them, and a read of
	// any other global channel is refused, as unsubscribed. With none named,
	// it names none. A client's stream names bus.BridgedChannels, and a
	// worker's xynolog.JobClaimChannels.
	Channels []bus.Channel
}

// FaultyTransport is a xynolog.Transport with no wire (see the file's
// documentation). The i-th request meets its schedule's action. What
// arrives, a frame delivered, a reply, or a frame it is sent coming back to
// it, arrives as a gateway sends a stream a frame: one of no scope on a
// channel the stream names, and one on a resource's scope on a channel a
// scope carries, while that scope is held. Anything else is dropped. Its
// connection is open from the start. An emit reports no count of its
// subscribers until a test says one (Counted).
type FaultyTransport struct {
	config FaultyConfig

	mu      sync.Mutex
	refuse  Refuse
	replies map[bus.Channel][]json.RawMessage
	log     []RequestLogEntry
	emitted []xynolog.Frame
	// held is how many holds each resource's scope has.
	held        map[api.ResourceId]int
	subscribers int
	counted     bool
	closed      bool

	hub      *xynolog.FrameHub
	router   *xynolog.ReplyRouter
	state    *xynolog.Variable[api.ConnectionState]
	failures *kept.Telling[*xynolog.TransportError]
}

var _ xynolog.Transport = (*FaultyTransport)(nil)

// NewFaultyTransport is a FaultyTransport that answers as config says.
func NewFaultyTransport(config FaultyConfig) *FaultyTransport {
	return &FaultyTransport{
		config:   config,
		replies:  map[bus.Channel][]json.RawMessage{},
		held:     map[api.ResourceId]int{},
		hub:      xynolog.NewFrameHub(),
		router:   xynolog.NewReplyRouter(),
		state:    xynolog.NewVariable(api.ConnectionStateOpen),
		failures: kept.NewTelling[*xynolog.TransportError](timing.ErrorsKeptForFirstReaderCount),
	}
}

// ── What a test says ────────────────────────────────────────────────────

// QueueReply queues what the gateway answers the next requests of operation
// with, one each, before MakeResponse is asked. Each is a response, or nil
// for a reply that carries none. A reply that names what it answers for
// beside its response (the resource a context was gathered for, the
// reference a search was for) names what its request did, as a gateway's
// does: a test queues the response alone.
func (f *FaultyTransport) QueueReply(operation bus.Channel, responses ...json.RawMessage) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.replies[operation] = append(f.replies[operation], responses...)
}

// RefuseWhen has the gateway answer with a failure every request refuse
// gives one for. It is asked before anything queued or scripted to answer.
func (f *FaultyTransport) RefuseWhen(refuse Refuse) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.refuse = refuse
}

// Fail tells a failure to every listener of the transport's failures before
// it returns, as a transport does of a request the gateway refused; before
// anyone listens, it is kept for the first listener, as a transport's is.
func (f *FaultyTransport) Fail(err *xynolog.TransportError) { f.failures.Report(err) }

// SetState changes the connection's state, as a wire would. A closed
// transport's is closed.
func (f *FaultyTransport) SetState(state api.ConnectionState) { f.state.Set(state) }

// Counted makes every emit from here on report that the gateway counted n
// subscribers. Zero is a room nobody is in.
func (f *FaultyTransport) Counted(n int) {
	f.mu.Lock()
	defer f.mu.Unlock()
	f.subscribers, f.counted = n, true
}

// Deliver delivers frame as if the bus had carried it: to the request
// awaiting it, and to whoever listens on its channel. frame.Trace is the
// trace it was sent under: its arrival is marked as a transport marks it
// (xynolog.Received), and it is delivered in the trace that returns. A frame
// its stream does not carry is dropped, as a gateway never sends it. A
// closed transport has nobody to deliver to.
func (f *FaultyTransport) Deliver(frame xynolog.Frame) {
	if !f.carries(frame.Channel, frame.Scope) {
		return
	}
	frame.Trace = xynolog.Received(frame.Channel, frame.Scope, frame.Trace)
	f.router.Route(frame)
	f.hub.Deliver(frame)
}

// DeliverRefusal delivers refusal in place of a frame the bus carried and
// this transport refused, as a transport does: to the request awaiting the
// correlation id it carries, and to whoever listens on its channel. A
// refusal of a frame its stream does not carry is dropped, as the frame
// would be.
func (f *FaultyTransport) DeliverRefusal(refusal *api.FrameRefusal) {
	if !f.carries(bus.Channel(refusal.Channel), refusal.Scope) {
		return
	}
	f.router.RouteRefusal(refusal)
	f.hub.DeliverRefusal(refusal)
}

// carries reports whether its stream carries a frame on channel and scope:
// one of no scope when its channel is one the stream names, and one on a
// resource's scope when its channel is one a scope carries and the scope is
// held.
func (f *FaultyTransport) carries(channel bus.Channel, scope *api.ResourceId) bool {
	if scope == nil {
		return f.IsSubscribed(channel)
	}
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.held[*scope] > 0 && slices.Contains(bus.ResourceScopedChannels, channel)
}

// ── What a test reads ───────────────────────────────────────────────────

// RequestLog is every request sent, in order.
func (f *FaultyTransport) RequestLog() []RequestLogEntry {
	f.mu.Lock()
	defer f.mu.Unlock()
	return slices.Clone(f.log)
}

// Emitted is every frame emitted through it, in order: the requests, and
// what was only sent, each in the trace it was sent in.
func (f *FaultyTransport) Emitted() []xynolog.Frame {
	f.mu.Lock()
	defer f.mu.Unlock()
	return slices.Clone(f.emitted)
}

// Holds is how many holds there are on a resource's scope.
func (f *FaultyTransport) Holds(resource api.ResourceId) int {
	f.mu.Lock()
	defer f.mu.Unlock()
	return f.held[resource]
}

// Scopes is the resources whose scope is held, in name order.
func (f *FaultyTransport) Scopes() []api.ResourceId {
	f.mu.Lock()
	defer f.mu.Unlock()
	scopes := make([]api.ResourceId, 0, len(f.held))
	for resource := range f.held {
		scopes = append(scopes, resource)
	}
	slices.SortFunc(scopes, func(a, b api.ResourceId) int { return strings.Compare(a.String(), b.String()) })
	return scopes
}

// PendingReplies is the correlation ids of the replies still awaited, in
// name order.
func (f *FaultyTransport) PendingReplies() []string { return f.router.IDs() }

// ── The transport ───────────────────────────────────────────────────────

func (f *FaultyTransport) BaseURL() string { return "faulty://simulator" }

// Emit records the frame, and answers a request (an emit on an operation's
// request channel) as the gateway and the schedule say: the gateway answers
// once per request that reaches it, whatever the wire then does to the
// answer. A reply the schedule delivers arrives once the request has been
// given back to the stream, before Emit returns; the client awaits it from
// before it emits. A delayed one arrives later, by the clock. A frame emitted
// on a closed transport goes nowhere.
func (f *FaultyTransport) Emit(ctx context.Context, channel bus.Channel, payload map[string]any, envelope api.Envelope) (int, bool, error) {
	// As it was sent: its caller changing its own payload afterwards rewrites nothing here.
	sent, err := xynolog.WireJSON(payload)
	if err != nil {
		return 0, false, err
	}
	// In the trace it was sent in, as a gateway stamps the trace its request's headers carry.
	request := xynolog.Frame{Channel: channel, Envelope: envelope, Payload: sent, Trace: wiretrace.Active(ctx)}
	f.mu.Lock()
	if f.closed {
		f.mu.Unlock()
		return 0, false, nil
	}
	f.emitted = append(f.emitted, request)
	subscribers, counted := f.subscribers, f.counted
	operation, isOperation := bus.Operations[channel]
	if !isOperation {
		f.mu.Unlock()
		f.Deliver(request)
		return subscribers, counted, nil
	}
	action := FaultAction(Deliver{})
	if n := len(f.config.Schedule); n > 0 {
		action = f.config.Schedule[len(f.log)%n]
	}
	f.log = append(f.log, RequestLogEntry{Channel: channel, Action: action, CorrelationId: envelope.CorrelationId, RetryKey: RetryKeyOf(channel, sent), Payload: sent, Scope: envelope.Scope})
	if _, rejected := action.(RejectEmit); rejected {
		f.mu.Unlock()
		return 0, false, &xynolog.TransportError{Code: api.TransportErrorCodeError, Message: fmt.Sprintf("FaultyTransport: emit rejected by schedule on %s", channel)}
	}
	refuse := f.refuse
	f.mu.Unlock()

	reply, err := f.answer(channel, operation, request, refuse)
	if err != nil {
		return 0, false, err
	}
	f.Deliver(request)
	switch action := action.(type) {
	case Deliver:
		f.arrive(reply, 1)
	case DuplicateReply:
		f.arrive(reply, 2)
	case Delay:
		time.AfterFunc(action.For, func() { f.arrive(reply, 1) })
	case DropReply:
	default:
		panic(fmt.Sprintf("xynologtest: the transport makes no reply for a %s fault", action.Kind()))
	}
	return subscribers, counted, nil
}

// answer is the gateway's answer to request: its failure, when refuse gives
// one; else its result, of the response queued for its operation or the one
// MakeResponse makes.
func (f *FaultyTransport) answer(channel bus.Channel, operation bus.Replies, request xynolog.Frame, refuse Refuse) (xynolog.Frame, error) {
	answering := api.Envelope{CorrelationId: request.CorrelationId}
	if refuse != nil {
		if refused := refuse(channel, request.Payload); refused != nil {
			return xynolog.Frame{Channel: operation.Failure, Envelope: answering, Payload: refused}, nil
		}
	}
	response, queued := f.next(channel)
	if !queued {
		makeResponse := f.config.MakeResponse
		if makeResponse == nil {
			makeResponse = RefuseUnscriptedOperation
		}
		made, err := makeResponse(channel, request.Payload)
		if err != nil {
			return xynolog.Frame{}, err
		}
		response = made
	}
	var asked map[string]json.RawMessage
	if err := json.Unmarshal(request.Payload, &asked); err != nil {
		return xynolog.Frame{}, err
	}
	answered := map[string]json.RawMessage{}
	// A reply that names what it answers for names what its request did, as a gateway's does.
	for _, named := range operation.ReplyNames {
		value, stated := asked[named]
		if !stated {
			return xynolog.Frame{}, &xynolog.TransportError{Code: api.TransportErrorCodeError, Message: fmt.Sprintf("FaultyTransport: the reply to %s names %q, which this request does not state", channel, named)}
		}
		answered[named] = value
	}
	if response != nil {
		answered["response"] = response
	}
	payload, err := json.Marshal(answered)
	if err != nil {
		return xynolog.Frame{}, err
	}
	return xynolog.Frame{Channel: operation.Result, Envelope: answering, Payload: payload}, nil
}

// next takes the response queued next for operation; false when none is.
func (f *FaultyTransport) next(operation bus.Channel) (json.RawMessage, bool) {
	f.mu.Lock()
	defer f.mu.Unlock()
	queued := f.replies[operation]
	if len(queued) == 0 {
		return nil, false
	}
	f.replies[operation] = queued[1:]
	return queued[0], true
}

// arrive delivers reply copies times; a reply on its way when the transport
// closes is dropped.
func (f *FaultyTransport) arrive(reply xynolog.Frame, copies int) {
	f.mu.Lock()
	closed := f.closed
	f.mu.Unlock()
	if closed {
		return
	}
	for range copies {
		f.Deliver(reply)
	}
}

func (f *FaultyTransport) Frames(ctx context.Context, channels ...bus.Channel) (iter.Seq2[xynolog.Frame, error], error) {
	if len(channels) == 0 {
		return nil, fmt.Errorf("Frames names no channel to listen to")
	}
	for _, channel := range channels {
		if !f.IsSubscribed(channel) && !slices.Contains(bus.ResourceScopedChannels, channel) {
			return nil, xynolog.Unsubscribed(channel)
		}
	}
	return f.hub.Frames(ctx, channels...), nil
}

func (f *FaultyTransport) IsSubscribed(channel bus.Channel) bool {
	return slices.Contains(f.config.Channels, channel)
}

// SubscribeToResource takes one hold on resource's scope, which Holds counts;
// release lets it go, once. A frame on the scope arrives from its first hold
// to its last release, as a real transport's stream carries the scope.
func (f *FaultyTransport) SubscribeToResource(resource api.ResourceId) (release func()) {
	f.mu.Lock()
	f.held[resource]++
	f.mu.Unlock()
	var once sync.Once
	return func() {
		once.Do(func() {
			f.mu.Lock()
			defer f.mu.Unlock()
			if f.held[resource]--; f.held[resource] == 0 {
				delete(f.held, resource)
			}
		})
	}
}

func (f *FaultyTransport) TrackReply(correlationID string, channels ...bus.Channel) *xynolog.PendingReply {
	return f.router.Track(correlationID, channels)
}

func (f *FaultyTransport) State() xynolog.Watched[api.ConnectionState] { return f.state.Reading() }

func (f *FaultyTransport) BridgeInto(sink xynolog.FrameSink) { f.hub.Bridge(sink) }

// Failures tells told each failure Fail reports from now on, until stop or
// the transport closes. The first listener is told first the latest
// errorsKeptForFirstReaderCount (protocol/specs/src/client/timing.json) since
// the transport was made; one who comes after the transport has closed,
// nothing.
func (f *FaultyTransport) Failures(told func(*xynolog.TransportError)) (stop func()) {
	return f.failures.Listen(told)
}

func (f *FaultyTransport) Close() {
	f.mu.Lock()
	if f.closed {
		f.mu.Unlock()
		return
	}
	f.closed = true
	f.mu.Unlock()
	f.state.Set(api.ConnectionStateClosed)
	f.state.End()
	f.hub.Close()
	f.router.Close()
	f.failures.Close()
}
