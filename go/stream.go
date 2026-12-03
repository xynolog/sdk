package xynolog

// The stream (protocol/contract/TRANSPORT-HTTP.md § The client): one goroutine
// that owns the subscription, the connections that carry it, and the state
// they add up to.
//
// A client holds one live stream. Two things replace it, and they are
// different things:
//
//   - A drop: the stream ended, or a connect failed with none live. For a
//     while frames are not delivered, the state leaves open, and the stream is
//     opened again on a backoff, naming each scope's last position and the
//     replies still awaited.
//   - A handoff: the subscription changed. A second connection is opened
//     beside the live one and takes over once it is open; the old one keeps
//     being read for the linger and is closed then. Nothing is missed, so the
//     state stays open.
//
// While both connections of a handoff are read, a frame with an identity of
// its own is delivered once: the ids of the last frames delivered are
// remembered, and a frame whose id is among them is dropped.
//
// Connections are goroutines that only read; everything they read comes back
// to the stream's goroutine in order, so the state machine has no locks and
// no races. Nothing the stream knows is touched by any other goroutine.

import (
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"maps"
	"net/http"
	"reflect"
	"slices"
	"strings"
	"sync"
	"time"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/required"
	"github.com/xynolog/sdk/go/internal/timing"
)

type commandKind int

const (
	// commandAddScope is a resource's scope getting its first hold.
	commandAddScope commandKind = iota
	// commandRemoveScope is a resource's scope losing its last hold.
	commandRemoveScope
	// commandTakeUpPlaces is bookmarks whose places begin each scope the
	// stream holds no place in.
	commandTakeUpPlaces
	// commandClose ends the stream.
	commandClose
)

type command struct {
	kind      commandKind
	resource  api.ResourceId
	bookmarks Bookmarks
}

type eventKind int

const (
	// eventOpened is a subscribe response that is streaming.
	eventOpened eventKind = iota
	// eventFrame is an event of the stream, with the id it came under.
	eventFrame
	// eventRefused is a connect the gateway answered, and not with a stream.
	eventRefused
	// eventEnded is a connect that got no answer, or a stream that ended.
	eventEnded
	// eventRenewed is the refresher's answer: a renewed token, or none.
	eventRenewed
)

// streamEvent is what a connection, or the renewal of a token, reports to the
// stream's goroutine.
type streamEvent struct {
	kind  eventKind
	conn  uint64
	id    string
	hasID bool
	data  string
	err   *TransportError
	// token and renewed are a renewal's answer; keepPrevious, whether the
	// connect it is for was a handoff.
	token        string
	renewed      bool
	keepPrevious bool
}

type connection struct {
	cancel context.CancelFunc
	// token is what the connect sent: what is remembered if it is refused.
	token string
	// keepPrevious is whether it was opened beside a live stream, to take
	// over from it.
	keepPrevious bool
	// previous is the connections it retires once it is open.
	previous []uint64
}

// seenIDs is the ids of the frames delivered last.
type seenIDs struct {
	order    []string
	ids      map[string]struct{}
	capacity int
}

// remember remembers id; false when it was already remembered.
func (s *seenIDs) remember(id string) bool {
	if _, ok := s.ids[id]; ok {
		return false
	}
	s.ids[id] = struct{}{}
	s.order = append(s.order, id)
	if len(s.order) > s.capacity {
		delete(s.ids, s.order[0])
		s.order = s.order[1:]
	}
	return true
}

type lingering struct {
	at    time.Time
	conns []uint64
}

type retry struct {
	at           time.Time
	keepPrevious bool
}

type stream struct {
	shared   *transportShared
	state    *Variable[api.ConnectionState]
	commands chan command
	events   chan streamEvent
	// ctx is cancelled when the stream closes; every goroutine it starts ends
	// with it, and wg counts them.
	ctx     context.Context
	cancel  context.CancelFunc
	wg      sync.WaitGroup
	running bool

	// scoped is the subscription's scoped half: each scope held, and its
	// channels.
	scoped map[api.ResourceId][]string
	// watermarks is the last recorded event delivered on each scope, begun
	// from the bookmarks' places. A scope keeps its position after it is let
	// go: taken again, it resumes from there.
	watermarks map[api.ResourceId]string
	seen       seenIDs

	nextConn    uint64
	connections map[uint64]*connection
	// live is the connection whose stream is the client's own; while there
	// is one the state is open.
	live    uint64
	hasLive bool
	// connecting is the connect not yet answered. Changes of subscription
	// asked for meanwhile are served by one follow-up once it opens.
	connecting    uint64
	hasConnecting bool
	reconnectOwed bool
	// superseded is the connections a handoff retired: still read, until
	// their linger ends.
	superseded map[uint64]struct{}
	lingering  []lingering

	// retryAttempt is how many connects have failed since the last open.
	retryAttempt int
	// refusedToken is the token the gateway refused: never sent again.
	refusedToken string
	// refreshBurned is one renewal per outage; a successful open re-arms it.
	refreshBurned bool
	// awaitingCredential is waiting for a credential, with nothing to send
	// until one comes.
	awaitingCredential bool

	retryAt    *retry
	debounceAt *time.Time
	lazyAt     *time.Time
	degradedAt *time.Time
}

func newStream(shared *transportShared, state *Variable[api.ConnectionState], bookmarks Bookmarks) *stream {
	ctx, cancel := context.WithCancel(context.Background())
	watermarks := map[api.ResourceId]string{}
	if bookmarks != nil {
		for scope, place := range bookmarks.Load() {
			watermarks[scope] = string(place)
		}
	}
	return &stream{
		shared:      shared,
		state:       state,
		commands:    make(chan command),
		events:      make(chan streamEvent, 256),
		ctx:         ctx,
		cancel:      cancel,
		scoped:      map[api.ResourceId][]string{},
		watermarks:  watermarks,
		seen:        seenIDs{ids: map[string]struct{}{}, capacity: shared.timing.SeenEventIdsCount},
		connections: map[uint64]*connection{},
		superseded:  map[uint64]struct{}{},
	}
}

func (s *stream) transition(next api.ConnectionState) {
	current := s.state.Value()
	if current == next || !allowed(current, next) {
		return
	}
	// A stream that stays down is degraded once it has been reconnecting for
	// the threshold: the timer runs while the state is reconnecting.
	s.degradedAt = nil
	if next == api.ConnectionStateReconnecting {
		at := time.Now().Add(timing.DegradedThreshold)
		s.degradedAt = &at
	}
	s.state.Set(next)
}

func (s *stream) scheduleRetry(after time.Duration, keepPrevious bool) {
	if s.running {
		s.retryAt = &retry{at: time.Now().Add(after), keepPrevious: keepPrevious}
	}
}

// backoff is equal-jitter exponential backoff: a wait in [cap/2, cap), where
// cap is the reconnect wait doubled per failure up to maxReconnectMs.
func (s *stream) backoff() time.Duration {
	limit := timing.MaxReconnect
	wait := s.shared.timing.Reconnect
	for range s.retryAttempt {
		if wait >= limit {
			break
		}
		wait *= 2
	}
	s.retryAttempt++
	return EqualJitter(min(wait, limit), s.shared.random)
}

func (s *stream) abort(conn uint64) {
	if c, ok := s.connections[conn]; ok {
		c.cancel()
		delete(s.connections, conn)
	}
	delete(s.superseded, conn)
}

func (s *stream) connect(keepPrevious bool) {
	// A transport that carries nothing opens no stream: one held only for the
	// gateway's own operations, or to ask who a token is, makes no request of
	// the bus. Taking a resource's scope gives it something to carry.
	if len(s.shared.global) == 0 && len(s.scoped) == 0 {
		return
	}
	// A connect with no token cannot succeed, and neither can one that sends
	// again the token the gateway just refused. Neither is attempted: the
	// client waits, with no request, for a different one.
	token := s.shared.token.Value()
	if token == "" || token == s.refusedToken {
		if s.running {
			// With a stream still live the state stays open: only the change
			// of subscription is waiting for a credential.
			if !s.hasLive {
				s.transition(api.ConnectionStateUnauthenticated)
			}
			s.awaitingCredential = true
			s.scheduleRetry(s.shared.timing.Reconnect, keepPrevious)
		}
		return
	}
	s.refusedToken = ""
	s.awaitingCredential = false

	previous := slices.Sorted(maps.Keys(s.connections))
	if !keepPrevious {
		// An initial connect, or the recovery of a drop: nothing live is
		// worth keeping.
		for _, conn := range previous {
			s.abort(conn)
		}
		s.hasLive = false
		s.lingering = nil
	}
	// Opening beside a live stream is a handoff, and the state stays open.
	// With none, this is connecting.
	if !s.hasLive {
		s.transition(api.ConnectionStateConnecting)
	}

	body := s.subscription()
	conn := s.nextConn
	s.nextConn++
	ctx, cancel := context.WithCancel(s.ctx)
	c := &connection{cancel: cancel, token: token, keepPrevious: keepPrevious}
	if keepPrevious {
		c.previous = previous
	}
	s.connections[conn] = c
	s.connecting, s.hasConnecting = conn, true
	s.wg.Add(1)
	go func() {
		defer s.wg.Done()
		s.read(ctx, conn, token, body)
	}()
}

// subscription is the matrix a connect names: the global channels, each scope
// with its position, and the replies still awaited.
func (s *stream) subscription() api.BusSubscribeRequest {
	global := make([]string, len(s.shared.global))
	for i, channel := range s.shared.global {
		global[i] = string(channel)
	}
	scoped := []api.BusSubscribeRequestScopedItem{}
	for _, scope := range slices.SortedFunc(maps.Keys(s.scoped), func(a, b api.ResourceId) int {
		return strings.Compare(a.String(), b.String())
	}) {
		entry := api.BusSubscribeRequestScopedItem{Channels: s.scoped[scope], Scope: scope}
		if position, ok := s.watermarks[scope]; ok {
			entry.LastEventId = &position
		}
		scoped = append(scoped, entry)
	}
	body := api.BusSubscribeRequest{ClientId: s.shared.clientID, Global: &global, Scoped: &scoped}
	if awaited := s.shared.router.IDs(); len(awaited) > 0 {
		body.PendingReplies = &awaited
	}
	return body
}

// reconnect hands a changed subscription to a new stream. The live one is not
// touched, and the state does not move.
func (s *stream) reconnect() {
	if !s.running {
		return
	}
	if s.hasConnecting {
		s.reconnectOwed = true
		return
	}
	s.retryAt = nil
	s.connect(true)
}

// settleConnect is the connect conn made, answered. Opened, it serves the
// changes asked for while it was in flight with one follow-up; failed, it
// leaves them to the retry, which reads the same subscription.
func (s *stream) settleConnect(conn uint64, opened bool) {
	if !s.hasConnecting || s.connecting != conn {
		return
	}
	s.hasConnecting = false
	owed := s.reconnectOwed
	s.reconnectOwed = false
	if opened && owed && s.running {
		s.reconnect()
	}
}

func (s *stream) opened(conn uint64) {
	c, ok := s.connections[conn]
	if !ok {
		return
	}
	if c.keepPrevious {
		// The new stream is established, so the ones it replaces are retired
		// by drain: read for the linger more, then closed. Closing them now
		// would discard what they have received and not yet delivered.
		var retired []uint64
		for _, previous := range c.previous {
			if _, ok := s.connections[previous]; ok {
				retired = append(retired, previous)
				s.superseded[previous] = struct{}{}
			}
		}
		s.lingering = append(s.lingering, lingering{at: time.Now().Add(s.shared.timing.Linger), conns: retired})
	}
	s.live, s.hasLive = conn, true
	s.transition(api.ConnectionStateOpen)
	s.retryAttempt = 0
	s.refreshBurned = false
	s.settleConnect(conn, true)
}

// carried is data read as a frame, and true; or, when BusFrame does not allow
// it, its first fault. A frame carries what BusFrame names, and nothing more.
func carried(data string) (Frame, api.Fault, bool) {
	stated, fault, faulty := required.Read([]byte(data), reflect.TypeFor[api.BusFrame]())
	if faulty {
		return Frame{}, fault, false
	}
	// Each member is read once, by its name; the payload is kept as it was
	// written.
	var members map[string]json.RawMessage
	var channel string
	if json.Unmarshal(stated, &members) != nil || json.Unmarshal(members[busFrameChannel], &channel) != nil {
		return Frame{}, required.Undecoded, false
	}
	frame := Frame{Channel: bus.Channel(channel), Payload: members[busFramePayload]}
	if correlationID, has := members[busFrameCorrelationId]; has && json.Unmarshal(correlationID, &frame.CorrelationId) != nil {
		return Frame{}, required.Undecoded, false
	}
	if scope, has := members[busFrameScope]; has && json.Unmarshal(scope, &frame.Scope) != nil {
		return Frame{}, required.Undecoded, false
	}
	return frame, api.Fault{}, true
}

// refusalOf is the refusal of data, which BusFrame refused for fault, and
// true when the channel and the scope it carries name its readers; false
// when they do not, and it names no reader. It carries data's correlation id
// when that can be read, and its payload when that holds no number past the
// greatest double.
func refusalOf(data string, fault api.Fault) (*api.FrameRefusal, bool) {
	var members map[string]json.RawMessage
	if json.Unmarshal([]byte(data), &members) != nil {
		return nil, false
	}
	// They name its readers when a frame of them alone is one BusFrame allows.
	named := map[string]json.RawMessage{busFrameChannel: members[busFrameChannel], busFramePayload: json.RawMessage(`{}`)}
	if scope, has := members[busFrameScope]; has {
		named[busFrameScope] = scope
	}
	readers, ok := framed(named)
	if !ok {
		return nil, false
	}
	readers.Payload = members[busFramePayload]
	// A payload that holds a number no double holds cannot be given as it
	// came, and the refusal carries none.
	if _, past := required.PastDouble(readers.Payload, busFramePayload); past {
		readers.Payload = nil
	}
	// Its correlation id can be read when a frame of it and its readers alone is one BusFrame allows.
	if correlationID, has := members[busFrameCorrelationId]; has {
		named[busFrameCorrelationId] = correlationID
		if read, ok := framed(named); ok {
			readers.CorrelationId = read.CorrelationId
		}
	}
	return frameRefusal(readers, fault), true
}

// framed is members read as a frame, and true; false when BusFrame does not
// allow them.
func framed(members map[string]json.RawMessage) (Frame, bool) {
	written, err := json.Marshal(members)
	if err != nil {
		return Frame{}, false
	}
	frame, _, ok := carried(string(written))
	return frame, ok
}

func (s *stream) frame(conn uint64, id string, hasID bool, data string) {
	if _, ok := s.connections[conn]; !ok {
		return
	}
	if hasID && !s.seen.remember(id) {
		return
	}
	frame, fault, ok := carried(data)
	if !ok {
		refusal, named := refusalOf(data, fault)
		if !named {
			// What names no reader is told to the failure report.
			s.shared.failures.Report(transportErrorWithoutResponse(fmt.Sprintf("the stream carried what is not a frame: %s", fault), api.TransportErrorCodeError))
			return
		}
		s.refuse(refusal)
		return
	}
	// A number no double holds is a fault of the member that holds it, found
	// after the frame's own. Its refusal carries no payload, as none can be
	// given as it came.
	if member, past := required.PastDouble(frame.Payload, busFramePayload); past {
		frame.Payload = nil
		s.refuse(frameRefusal(frame, api.Fault{Member: member, Reason: api.FrameRefusalReasonMalformed}))
		return
	}
	payload, sentUnder := withoutTrace(frame.Payload)
	frame.Payload = payload
	frame.Trace = Received(frame.Channel, frame.Scope, sentUnder)
	busLog(api.ServiceTelemetryLogLinesBusOpsItemRECV, string(frame.Channel), payload, frame.Envelope, frame.Trace)
	if _, retired := s.superseded[conn]; retired {
		// What closing a retired connection at once would have lost.
		busLingered(string(frame.Channel))
	}
	s.shared.router.Route(frame)
	// A scope's position is the last recorded event delivered on it: only an
	// id LastEventIds holds in its scope is one.
	if hasID && frame.Scope != nil && isPlace(*frame.Scope, id) {
		s.watermarks[*frame.Scope] = id
		// The place the event reaches rides with it: the client's refresher
		// notes it once it has taken the event (B17), never the stream.
		frame.place = eventPlace{scope: *frame.Scope, id: id}
	}
	s.shared.hub.Deliver(frame)
}

// refuse tells refusal to the readers it names, and to the request awaiting
// its correlation id.
func (s *stream) refuse(refusal *api.FrameRefusal) {
	s.shared.router.RouteRefusal(refusal)
	s.shared.hub.DeliverRefusal(refusal)
}

func (s *stream) refused(conn uint64, err *TransportError) {
	c, ok := s.connections[conn]
	if !ok {
		return
	}
	delete(s.connections, conn)
	s.settleConnect(conn, false)
	// A refused connect is a request the gateway refused, reported as one. A
	// connect that got no answer is not: it is a state.
	statedWait, _ := err.RetryAfter()
	credentialRefused := err.Code == api.TransportErrorCodeUnauthorized
	s.shared.failures.Report(err)
	_, superseded := s.superseded[conn]
	delete(s.superseded, conn)
	if credentialRefused && s.running && !superseded {
		// Sending this token again gets the same answer, so it is not sent
		// again: the client waits for a different one, and asks its
		// refresher for one once per outage.
		s.refusedToken = c.token
		s.retryAttempt = 0
		if !s.hasLive {
			s.transition(api.ConnectionStateUnauthenticated)
		}
		if s.shared.refresher != nil && !s.refreshBurned {
			s.refreshBurned = true
			refused, keepPrevious := c.token, c.keepPrevious
			s.wg.Add(1)
			go func() {
				defer s.wg.Done()
				token, ok := s.shared.refresher.Refresh(s.ctx, refused)
				select {
				case s.events <- streamEvent{kind: eventRenewed, token: token, renewed: ok, keepPrevious: keepPrevious}:
				case <-s.ctx.Done():
				}
			}()
			return
		}
		s.awaitingCredential = true
		s.scheduleRetry(s.shared.timing.Reconnect, c.keepPrevious)
		return
	}
	s.droppedOrFailed(conn, superseded, statedWait)
}

func (s *stream) ended(conn uint64) {
	if _, ok := s.connections[conn]; !ok {
		return
	}
	delete(s.connections, conn)
	s.settleConnect(conn, false)
	_, superseded := s.superseded[conn]
	delete(s.superseded, conn)
	s.droppedOrFailed(conn, superseded, 0)
}

// droppedOrFailed is a stream that ended, or a connect that failed. A
// superseded connection ending is expected and restarts nothing.
func (s *stream) droppedOrFailed(conn uint64, superseded bool, statedWait time.Duration) {
	if !s.running || superseded {
		return
	}
	if s.hasLive && s.live != conn {
		// A handoff that could not open. The stream it was to replace is
		// still live, so nothing has dropped: it is tried again on the
		// backoff, and the state does not move.
		s.scheduleRetry(max(s.backoff(), statedWait), true)
		return
	}
	// A drop.
	s.hasLive = false
	s.transition(api.ConnectionStateReconnecting)
	if s.hasConnecting {
		// A handoff's connect is in flight: it is the recovery now, and comes
		// back through here if it fails.
		s.transition(api.ConnectionStateConnecting)
		return
	}
	s.scheduleRetry(max(s.backoff(), statedWait), false)
}

func (s *stream) renewed(token string, renewed, keepPrevious bool) {
	if !s.running {
		return
	}
	if renewed && token != "" && token != s.refusedToken {
		s.scheduleRetry(0, keepPrevious)
		return
	}
	s.awaitingCredential = true
	s.scheduleRetry(s.shared.timing.Reconnect, keepPrevious)
}

func (s *stream) command(c command) {
	switch c.kind {
	case commandAddScope:
		channels := make([]string, len(bus.ResourceScopedChannels))
		for i, channel := range bus.ResourceScopedChannels {
			channels[i] = string(channel)
		}
		s.scoped[c.resource] = channels
		// A new scope needs to be live now: additions are gathered for the
		// debounce, and carry any removal waiting with them.
		s.lazyAt = nil
		at := time.Now().Add(timing.ReconnectDebounce)
		s.debounceAt = &at
	case commandTakeUpPlaces:
		for scope, place := range c.bookmarks.Load() {
			if _, held := s.watermarks[scope]; !held {
				s.watermarks[scope] = string(place)
			}
		}
	case commandRemoveScope:
		if _, held := s.scoped[c.resource]; held {
			delete(s.scoped, c.resource)
			if s.debounceAt == nil && s.lazyAt == nil {
				// A removal only narrows what is delivered, so it waits: a
				// client that brushes past scopes would otherwise reopen its
				// stream at each.
				at := time.Now().Add(s.shared.timing.LazyRemove)
				s.lazyAt = &at
			}
		}
	}
}

// tokenChanged is the token changing: a client waiting for a credential
// tries at once.
func (s *stream) tokenChanged() {
	if !s.running {
		if s.state.Value() == api.ConnectionStateInitial && s.shared.token.Value() != "" {
			s.running = true
			s.connect(false)
		}
		return
	}
	if s.awaitingCredential && s.retryAt != nil {
		s.retryAt.at = time.Now()
	}
}

func (s *stream) nextDeadline() (time.Time, bool) {
	var deadlines []time.Time
	if s.retryAt != nil {
		deadlines = append(deadlines, s.retryAt.at)
	}
	for _, at := range []*time.Time{s.debounceAt, s.lazyAt, s.degradedAt} {
		if at != nil {
			deadlines = append(deadlines, *at)
		}
	}
	for _, l := range s.lingering {
		deadlines = append(deadlines, l.at)
	}
	if len(deadlines) == 0 {
		return time.Time{}, false
	}
	return slices.MinFunc(deadlines, func(a, b time.Time) int { return a.Compare(b) }), true
}

func (s *stream) timers() {
	now := time.Now()
	due := func(at *time.Time) bool { return at != nil && !at.After(now) }
	if due(s.degradedAt) {
		s.degradedAt = nil
		if s.state.Value() == api.ConnectionStateReconnecting {
			s.state.Set(api.ConnectionStateDegraded)
		}
	}
	var still []lingering
	for _, l := range s.lingering {
		if l.at.After(now) {
			still = append(still, l)
			continue
		}
		for _, conn := range l.conns {
			s.abort(conn)
		}
	}
	s.lingering = still
	if due(s.debounceAt) || due(s.lazyAt) {
		s.debounceAt, s.lazyAt = nil, nil
		s.reconnect()
	}
	if s.retryAt != nil && !s.retryAt.at.After(now) {
		keepPrevious := s.retryAt.keepPrevious
		s.retryAt = nil
		if s.running {
			s.connect(keepPrevious)
		}
	}
}

// close ends the stream, and returns once every goroutine it started has.
func (s *stream) close() {
	s.running = false
	s.transition(api.ConnectionStateClosed)
	s.cancel()
	clear(s.connections)
	clear(s.superseded)
	s.hasLive, s.hasConnecting = false, false
	s.lingering = nil
	s.retryAt, s.debounceAt, s.lazyAt, s.degradedAt = nil, nil, nil, nil
	s.wg.Wait()
	s.shared.hub.Close()
	s.shared.router.Close()
	s.shared.failures.Close()
}

// run holds the client's stream until it is closed.
func (s *stream) run(stopped chan<- struct{}) {
	defer close(stopped)
	timer := time.NewTimer(time.Hour)
	defer timer.Stop()
	_, tokenChanged := s.shared.token.watch()
	// The stream starts when there is a token to open it with.
	s.tokenChanged()
	for {
		var fired <-chan time.Time
		if at, ok := s.nextDeadline(); ok {
			timer.Reset(time.Until(at))
			fired = timer.C
		} else {
			timer.Stop()
		}
		select {
		case c := <-s.commands:
			if c.kind == commandClose {
				s.close()
				return
			}
			s.command(c)
		case event := <-s.events:
			switch event.kind {
			case eventOpened:
				s.opened(event.conn)
			case eventFrame:
				s.frame(event.conn, event.id, event.hasID, event.data)
			case eventRefused:
				s.refused(event.conn, event.err)
			case eventEnded:
				s.ended(event.conn)
			case eventRenewed:
				s.renewed(event.token, event.renewed, event.keepPrevious)
			}
		case <-tokenChanged:
			_, tokenChanged = s.shared.token.watch()
			s.tokenChanged()
		case <-fired:
			s.timers()
		}
	}
}

// read is one connection: the subscribe request, and every event its stream
// carries, reported to the stream's goroutine in order.
func (s *stream) read(ctx context.Context, conn uint64, token string, body api.BusSubscribeRequest) {
	report := func(event streamEvent) bool {
		event.conn = conn
		select {
		case s.events <- event:
			return true
		case <-ctx.Done():
			return false
		}
	}
	encoded, err := json.Marshal(body)
	if err != nil {
		report(streamEvent{kind: eventEnded})
		return
	}
	// Only the answer's status and headers are waited for against
	// StreamOpenTimeout: once the stream is open, it may be quiet.
	opening, cancel := context.WithCancel(ctx)
	defer cancel()
	request, err := http.NewRequestWithContext(opening, RouteSubscribeToBus.Method, s.shared.baseURL+RouteSubscribeToBus.Path, bytes.NewReader(encoded))
	if err != nil {
		report(streamEvent{kind: eventEnded})
		return
	}
	request.Header.Set("Content-Type", routeSubscribeToBusSends)
	request.Header.Set("Accept", routeSubscribeToBusAnswers)
	request.Header.Set("Authorization", "Bearer "+token)
	deadline := time.AfterFunc(s.shared.timing.StreamOpenTimeout, cancel)
	response, err := s.shared.http.Do(request)
	answered := deadline.Stop()
	if err != nil {
		report(streamEvent{kind: eventEnded})
		return
	}
	defer response.Body.Close()
	if !answered {
		report(streamEvent{kind: eventEnded})
		return
	}
	if response.StatusCode < 200 || response.StatusCode > 299 {
		wait, hasWait := RetryAfter(response.Header.Get(ResponseHeaderRetryAfter))
		// A refusal's body is read within HttpRequestTimeout, as any other
		// answer is: one not read by then is a refusal that says nothing.
		reading := time.AfterFunc(s.shared.timing.HttpRequestTimeout, cancel)
		said, err := io.ReadAll(io.LimitReader(response.Body, 1<<16))
		reading.Stop()
		if err != nil {
			said = nil
		}
		message := fmt.Sprintf("SSE connect failed: %d", response.StatusCode)
		if refused, ok := required.ReadAs[api.ErrorResponse](said); ok {
			message += ": " + refused.Error
		}
		report(streamEvent{kind: eventRefused, err: refusal(message, response.StatusCode, wait, hasWait, said)})
		return
	}
	if !report(streamEvent{kind: eventOpened}) {
		return
	}
	var parser sseParser
	buffer := make([]byte, 32<<10)
	for {
		n, err := response.Body.Read(buffer)
		for _, event := range parser.feed(buffer[:n]) {
			if event.event != string(api.BusEventMessageEventBusEvent) || event.data == "" {
				continue
			}
			if !report(streamEvent{kind: eventFrame, id: event.id, hasID: event.hasID, data: event.data}) {
				return
			}
		}
		if err != nil {
			report(streamEvent{kind: eventEnded})
			return
		}
	}
}

// refusal is a refusal as the transport reports it. A refused credential
// (protocol/contract/TRANSPORT-CONTRACT.md § A refused credential) is unauthorized
// with the status the gateway answered, whatever that was. It keeps the wait
// the gateway stated, which nothing waits out: it is renewed, never retried.
// Any other refusal's status decides its code.
func refusal(message string, status int, wait time.Duration, hasWait bool, body []byte) *TransportError {
	refused := transportErrorOfStatus(message, status, wait, hasWait)
	if code, ok := limitRefusalTransportCode(status, body); ok {
		refused.Code = code
	}
	return refused
}

// limitRefusalTransportCode is the transport code a gateway's refusal of a
// limit is too, when its status and its LimitRefusal code are one of
// api.LimitRefusalTransportCodes: a refused credential's, whose holder has
// had its allowance of refusals. A body that is no LimitRefusal, as the table
// holds it, is none. Any other refusal is its status's.
func limitRefusalTransportCode(status int, body []byte) (api.TransportErrorCode, bool) {
	limit, read := required.ReadAs[api.LimitRefusal](body)
	if !read {
		return "", false
	}
	for _, known := range api.LimitRefusalTransportCodes {
		if known.Status == status && known.Code == string(limit.Code) {
			return known.Transport, true
		}
	}
	return "", false
}
