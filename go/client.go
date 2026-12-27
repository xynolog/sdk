package xynolog

// A client of one knowledge base: its twelve namespaces over a transport, the
// bytes that never ride the bus, and the gateway's own answers.

import (
	"context"
	"errors"
	"sync"
	"time"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/clienttiming"
)

func init() {
	clienttiming.JobAskAgain = func(client any) time.Duration {
		return client.(*Client).links.timing.JobAskAgain
	}
}

// ClientConfig is what a client is made over. Every field is required.
type ClientConfig struct {
	// Transport is the bus.
	Transport Transport
	// Content carries the bytes, which never ride the bus.
	Content ContentTransport
	// Gateway answers for itself. Over HTTP the transport is all three.
	Gateway GatewayOperations
	// Timing is the waits the client keeps, its wire's among them:
	// DefaultClientTiming(), unless a caller that must not wait them out says
	// otherwise.
	Timing ClientTiming
	// Persistence is where the client keeps what its queries hold for one
	// person, so the next client of the same knowledge base, for the same
	// person, shows it at once; nil for a client that keeps nothing.
	Persistence *CachePersistence
}

// Client is a client of one knowledge base. Its namespaces are its fields:
// c.Browse, c.Mark, and so on.
//
// A client owns a bus of its own (Bus). Its transport delivers into that bus
// every frame it receives, and what the client's own parts say to each other
// (a viewer's signals) goes through it and never reaches the wire.
//
// A client does not open or close its transport: whoever opened that closes
// it, after the client.
type Client struct {
	// Transport is the transport the client was made over, for what the
	// namespaces do not cover: a frame on a channel by name, a hold on a
	// resource's scope.
	Transport Transport
	// Bus is the client's own bus: every frame the transport delivered, and
	// every signal the client's parts gave each other.
	Bus *EventBus
	// Wire is the bus over the transport, typed by channel: an emit, a
	// channel's frames, a request (Emit, Frames, FramesOf, Request), which
	// has the client's BusRequestTimeout, and the answer to one (Answer).
	Wire *Wire

	// Frame is the vocabulary: what kinds of things exist.
	Frame FrameNamespace
	// Browse is reads, and this viewer's own signals.
	Browse BrowseNamespace
	// Mark is annotations, a resource's own metadata, the name of a
	// conversation, and the annotating of a resource delegated as a job.
	Mark MarkNamespace
	// Bind is linking a reference to what it refers to.
	Bind BindNamespace
	// Gather is assembling the context a model is given, and what refers to
	// a resource.
	Gather GatherNamespace
	// Match is searching: for what a reference could refer to, and for
	// resources by text.
	Match MatchNamespace
	// Yield is creating resources, and adding a turn to a conversation.
	Yield YieldNamespace
	// Beckon is attention: driving the other participants' viewers.
	Beckon BeckonNamespace
	// Job is jobs: asking for one, taking one and ending one's attempt at it,
	// asking for one to be stopped, how each stands, who takes which, and a
	// worker's claiming of them.
	Job JobNamespace
	// Conversation is what is recorded of a model run over a conversation.
	Conversation ConversationNamespace
	// Auth is the gateway's view of who is signed in.
	Auth AuthNamespace
	// System is what the knowledge base says about itself.
	System SystemNamespace

	links     *links
	live      *live
	refresher *refresher
}

// NewClient is a client over config's transport, content and gateway. A zero
// config.Timing is refused: NewClient panics.
func NewClient(config ClientConfig) *Client {
	own := NewEventBus()
	wire := NewWire(config.Transport, config.Timing)
	life, end := context.WithCancel(context.Background())
	l := &links{transport: config.Transport, wire: wire, own: own, timing: config.Timing, life: life, end: end}
	config.Transport.BridgeInto(own)
	queries := newLive(l, config.Content)
	if config.Persistence != nil {
		// No session keeps for this client: a write its storage refuses is
		// logged.
		persistence := *config.Persistence
		persistence.refused = unsaved
		queries.attach(&persistence)
	}
	keeping := newRefresher(l, queries)
	keeping.start()
	return &Client{
		Transport:    config.Transport,
		Bus:          own,
		Wire:         wire,
		Frame:        &frameNamespace{links: l},
		Browse:       &browseNamespace{links: l, content: config.Content, live: queries},
		Mark:         &markNamespace{links: l},
		Bind:         &bindNamespace{links: l},
		Gather:       &gatherNamespace{links: l, live: queries},
		Match:        &matchNamespace{links: l, live: queries},
		Yield:        &yieldNamespace{links: l, content: config.Content},
		Beckon:       &beckonNamespace{links: l},
		Job:          &jobNamespace{links: l, roster: newRoster(l)},
		Conversation: &conversationNamespace{links: l},
		Auth:         &authNamespace{gateway: config.Gateway},
		System:       &systemNamespace{gateway: config.Gateway},
		links:        l,
		live:         queries,
		refresher:    keeping,
	}
}

// PersistenceSettled reports whether what the client keeps is at rest: its
// refresher owes no refetch (B19), no cache it keeps is fetching, and none
// owes a save.
func (c *Client) PersistenceSettled() bool {
	// The refresher first: a refetch it has run is in flight by the time it
	// owes it no more.
	return !c.refresher.windows.owing() && c.live.persistenceSettled()
}

// Close ends the client. Its queries end first: every watcher's states end,
// what each owed to storage is saved, and a read asked for after is refused
// as closed. Then its own bus ends, so every reader of it and every followed
// job does, and then the work it started has ended. Closing twice is closing
// once.
//
// The places coupled to what it keeps are sealed first, before anything is
// disposed (B17): disposing drops a fetch in flight and a refetch owed, so
// either holds the places back from the saves Close makes. A save owed does
// not: Close makes it.
func (c *Client) Close() {
	if places := c.refresher.places.Load(); places != nil {
		places.seal(func() bool { return !c.refresher.windows.owing() && !c.live.keptFetching() })
	}
	c.refresher.dispose()
	c.live.dispose()
	c.Bus.Close()
	c.links.close()
}

// links is what every namespace reaches the knowledge base through: the
// client's transport, the bus over it, the client's own bus, the waits the
// client keeps, and the work it runs.
type links struct {
	transport Transport
	wire      *Wire
	own       *EventBus
	timing    ClientTiming
	// life is the client's: done once the client has closed.
	life context.Context
	end  context.CancelFunc
	work sync.WaitGroup
}

// run runs work as the client's: given the client's life, and ended by the
// time the client has closed.
func (l *links) run(work func(ctx context.Context)) {
	l.work.Add(1)
	go func() {
		defer l.work.Done()
		work(l.life)
	}()
}

// within is ctx, also done once the client has closed; stop lets it go.
func (l *links) within(ctx context.Context) (inner context.Context, stop func()) {
	inner, cancel := context.WithCancel(ctx)
	unhook := context.AfterFunc(l.life, cancel)
	return inner, func() {
		unhook()
		cancel()
	}
}

// closedUnder is err as its caller hears it: work that ended because the
// client closed, while its caller still waited, failed as closed.
func (l *links) closedUnder(caller context.Context, err error) error {
	if errors.Is(err, context.Canceled) {
		if closed := l.closedBefore(caller); closed != nil {
			return closed
		}
	}
	return err
}

// closedBefore is the failure of work its caller still waited for when the
// client closed; nil when the client is open, or the caller is done.
func (l *links) closedBefore(caller context.Context) *BusRequestError {
	if l.life.Err() != nil && caller.Err() == nil {
		return &BusRequestError{Code: api.BusRequestErrorCodeClosed, Message: "The client closed before the operation ended"}
	}
	return nil
}

// close ends the client's life and waits for the work it started.
func (l *links) close() {
	l.end()
	l.work.Wait()
}

// drive is a drive at the other participants: one frame over the wire, and
// how many of them the gateway reached, or nil when it kept no count.
func drive[P any](ctx context.Context, l *links, c bus.Sendable[P], payload P) (*int64, error) {
	subscribers, counted, err := Emit(ctx, l.wire, c, payload, api.Envelope{})
	if err != nil || !counted {
		return nil, err
	}
	reached := int64(subscribers)
	return &reached, nil
}

// valueOr is what stated points at, or otherwise where stated is nil: an
// option a caller left out is its default.
func valueOr[T any](stated *T, otherwise T) T {
	if stated == nil {
		return otherwise
	}
	return *stated
}

// signal is a signal to the client's own parts. It never reaches the wire. A
// payload that does not write, one holding a NaN or an infinity, which
// WireJSON refuses, is not published, and the signal is a *TransportError
// coded error.
func signal[P any](l *links, c bus.Global[P], payload P, envelope api.Envelope) error {
	return Publish(l.own, c, payload, envelope)
}

// report is a report over the wire that nobody awaits. Its payload is written
// in the caller's call: one that does not write is not sent, and the report
// is a *TransportError coded error. The transport tells its failures of an
// emit it could not send, which is where a failure of the send is heard.
func report[P any](l *links, c bus.Sendable[P], payload P) error {
	object, refused := payloadOf(payload)
	if refused != nil {
		return refused
	}
	l.run(func(ctx context.Context) {
		_, _, _ = l.wire.transport.Emit(ctx, c.Channel(), object, api.Envelope{})
	})
	return nil
}
