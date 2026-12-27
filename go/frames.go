package xynolog

// What a transport delivers, and to whom: frames by channel, and the failures
// it met. Each listener of frames has a queue of its own (kept.Queue), and
// delivering to it never waits: a slow listener delays no other listener and
// no reply, and is given every item, in order. Each failure a transport meets
// is told to its listeners within its report.

import (
	"context"
	"encoding/json"
	"iter"
	"slices"
	"sync"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/internal/kept"
)

// Frame is a frame as a transport delivers it: its channel, its envelope, its
// payload, and the trace it was sent under. The payload carries no routing,
// and not the trace.
type Frame struct {
	Channel bus.Channel
	api.Envelope
	Payload json.RawMessage
	// Trace is the trace the work done for the frame continues (Continuing):
	// for a frame sent under none, the root span of its arrival when the
	// installed tracer records it, and nil when no tracer is installed or its
	// sampler dropped that span.
	Trace *api.TraceCarrier
	// place is the place a recorded event delivered on its scope reaches,
	// kept when the frame is bridged into a client's bus for everyone; the
	// zero eventPlace for any other frame.
	place eventPlace
}

// eventPlace is a scope's place: the scope a recorded event was delivered
// on, and the event's id, a PersistedEventId.
type eventPlace struct {
	scope api.ResourceId
	id    string
}

// frameRefusal is the refusal of frame for fault: what a channel's readers are
// given in its place, by its transport, as one BusFrame does not allow whose
// channel and scope name its readers, or by its channel's typed reader, as
// one whose payload is not its channel's. It carries the frame's payload as
// it came, and its scope and correlation id when it names them.
func frameRefusal(frame Frame, fault api.Fault) *api.FrameRefusal {
	refusal := &api.FrameRefusal{Channel: string(frame.Channel), Member: fault.Member, Reason: fault.Reason}
	if frame.Payload != nil {
		refusal.Payload = frame.Payload
	}
	refusal.Scope = frame.Scope
	refusal.CorrelationId = frame.CorrelationId
	return refusal
}

// refusedFrame is the frame refusal names: its channel and envelope, and no
// payload.
func refusedFrame(refusal *api.FrameRefusal) Frame {
	return Frame{Channel: bus.Channel(refusal.Channel), Envelope: api.Envelope{CorrelationId: refusal.CorrelationId, Scope: refusal.Scope}}
}

// arrival is what a channel's readers are given: a frame, or the refusal of
// one in its place.
type arrival struct {
	frame   Frame
	refusal *api.FrameRefusal
}

// told is the arrival as a sequence of frames gives it: the frame and no
// error, or the channel and envelope the refused frame names, with its
// refusal as the error.
func (a arrival) told() (Frame, error) {
	if a.refusal != nil {
		return refusedFrame(a.refusal), a.refusal
	}
	return a.frame, nil
}

// toldFrames is arrivals, each as told gives it.
func toldFrames(arrivals iter.Seq[arrival]) iter.Seq2[Frame, error] {
	return func(yield func(Frame, error) bool) {
		for one := range arrivals {
			if !yield(one.told()) {
				return
			}
		}
	}
}

// FrameSink is where a transport delivers every frame it receives, and the
// refusal of each frame it refuses that names its readers: its client's own
// bus.
type FrameSink interface {
	// Deliver takes one frame, as the transport delivered it.
	Deliver(frame Frame)
	// DeliverRefusal takes the refusal of one frame, in its place.
	DeliverRefusal(refusal *api.FrameRefusal)
}

// FrameHub is the frames of every channel anybody listens to, a broadcast per
// channel, the buses every frame is bridged into, and the requests that await
// a reply. What a transport delivers goes through one; so does what a test
// double of a transport delivers.
//
// A reply is given to the buses and the listeners first, and then to the
// request that awaits it. So what a request's caller says on its client's bus,
// once it is answered, is heard after the reply it was answered with.
type FrameHub struct {
	router *ReplyRouter

	mu       sync.Mutex
	channels map[bus.Channel]*kept.Broadcast[arrival]
	bridged  []FrameSink
	closed   bool
}

// NewFrameHub is a hub with no listener, which hands router the replies its
// requests await.
func NewFrameHub(router *ReplyRouter) *FrameHub {
	return &FrameHub{router: router, channels: map[bus.Channel]*kept.Broadcast[arrival]{}}
}

// Frames is the frames delivered on any of channels from now on, in the order
// they were delivered, the refusal of a frame refused in its place as its
// error: one listener, taken when Frames is called, and let go when the loop
// over what it returns stops, ctx is done or the hub closes. Of a closed hub,
// a sequence that has ended.
func (h *FrameHub) Frames(ctx context.Context, channels ...bus.Channel) iter.Seq2[Frame, error] {
	q := kept.NewQueue[arrival]()
	h.mu.Lock()
	defer h.mu.Unlock()
	if h.closed {
		q.Close()
		return toldFrames(q.All(nil, func() {}))
	}
	joined := make([]*kept.Broadcast[arrival], 0, len(channels))
	for _, channel := range channels {
		b, ok := h.channels[channel]
		if !ok {
			b = kept.NewBroadcast[arrival]()
			h.channels[channel] = b
		}
		b.Join(q)
		joined = append(joined, b)
	}
	return toldFrames(q.All(ctx.Done(), func() {
		for _, b := range joined {
			b.Leave(q)
		}
	}))
}

// Bridge delivers into sink every frame delivered here from now on, whatever
// its channel. Each is published to everyone there, whichever scope it came
// on: a client's bus keeps its scopes for what the client's own parts say to
// each other. Of a closed hub, nothing.
func (h *FrameHub) Bridge(sink FrameSink) {
	h.mu.Lock()
	defer h.mu.Unlock()
	if !h.closed {
		h.bridged = append(h.bridged, sink)
	}
}

// Deliver hands frame to every bus bridged into, to its channel's listeners,
// and then to the request that awaits it, if one does.
func (h *FrameHub) Deliver(frame Frame) {
	bridged, listening := h.listeners(frame.Channel)
	everyone := frame
	everyone.Scope = nil
	for _, sink := range bridged {
		sink.Deliver(everyone)
	}
	if listening != nil {
		listening.Give(arrival{frame: frame})
	}
	h.router.route(frame)
}

// DeliverRefusal hands the refusal of a frame, in its place, to every bus
// bridged into, to its channel's listeners, and then to the request that
// awaits the frame, if one does.
func (h *FrameHub) DeliverRefusal(refusal *api.FrameRefusal) {
	bridged, listening := h.listeners(bus.Channel(refusal.Channel))
	everyone := *refusal
	everyone.Scope = nil
	for _, sink := range bridged {
		sink.DeliverRefusal(&everyone)
	}
	if listening != nil {
		listening.Give(arrival{refusal: refusal})
	}
	h.router.routeRefusal(refusal)
}

// listeners is the buses bridged into, and channel's listeners: nil when
// nobody has listened to it.
func (h *FrameHub) listeners(channel bus.Channel) ([]FrameSink, *kept.Broadcast[arrival]) {
	h.mu.Lock()
	defer h.mu.Unlock()
	return slices.Clone(h.bridged), h.channels[channel]
}

// Close ends every listener's sequence, and every one taken later.
func (h *FrameHub) Close() {
	h.mu.Lock()
	defer h.mu.Unlock()
	h.closed = true
	for _, b := range h.channels {
		b.Close()
	}
	h.bridged = nil
}
