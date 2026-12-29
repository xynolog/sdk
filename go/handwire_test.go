package xynolog

// A transport for this package's own tests, which xynologtest's double cannot be
// given to: it imports this package.

import (
	"context"
	"encoding/json"
	"iter"
	"slices"
	"sync"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// handWire is a transport a test answers by hand: every request goes to answer,
// and the channel of every other emit is kept, in order.
type handWire struct {
	hub    *FrameHub
	router *ReplyRouter
	state  *Variable[api.ConnectionState]
	// answer is what a request is answered with: the reply's payload, and
	// whether it is the failure.
	answer func(request bus.Channel, payload map[string]any) (reply string, refused bool)

	mu   sync.Mutex
	said []bus.Channel
	once sync.Once
}

var _ Transport = (*handWire)(nil)

func newHandWire() *handWire {
	router := NewReplyRouter()
	return &handWire{hub: NewFrameHub(router), router: router, state: NewVariable(api.ConnectionStateOpen)}
}

func (w *handWire) BaseURL() string { return "http://gateway.test" }

func (w *handWire) Emit(_ context.Context, channel bus.Channel, payload map[string]any, envelope api.Envelope) (int, bool, error) {
	replies, isRequest := bus.Operations[channel]
	if envelope.CorrelationId == nil || !isRequest {
		w.mu.Lock()
		defer w.mu.Unlock()
		w.said = append(w.said, channel)
		return 0, false, nil
	}
	reply, refused := w.answer(channel, payload)
	frame := Frame{Channel: replies.Result, Envelope: api.Envelope{CorrelationId: envelope.CorrelationId}, Payload: json.RawMessage(reply)}
	if refused {
		frame.Channel = replies.Failure
	}
	w.hub.Deliver(frame)
	return 0, false, nil
}

func (w *handWire) Frames(ctx context.Context, channels ...bus.Channel) (iter.Seq2[Frame, error], error) {
	return w.hub.Frames(ctx, channels...), nil
}

func (w *handWire) IsSubscribed(bus.Channel) bool { return true }

func (w *handWire) SubscribeToResource(api.ResourceId) (release func()) { return func() {} }

func (w *handWire) TrackReply(correlationID string, channels ...bus.Channel) *PendingReply {
	return w.router.Track(correlationID, channels)
}

func (w *handWire) State() Watched[api.ConnectionState] { return w.state }

func (w *handWire) BridgeInto(sink FrameSink) { w.hub.Bridge(sink) }

func (w *handWire) Failures(func(*TransportError)) (stop func()) { return func() {} }

func (w *handWire) Close() {
	w.once.Do(func() {
		w.state.Set(api.ConnectionStateClosed)
		w.router.Close()
		w.hub.Close()
	})
}

// sent is the channel of every emit so far that is no request, in order.
func (w *handWire) sent() []bus.Channel {
	w.mu.Lock()
	defer w.mu.Unlock()
	return slices.Clone(w.said)
}
