package xynolog

import (
	"context"
	"encoding/json"
	"fmt"
	"slices"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

func numbered(channel bus.Channel, n int) Frame {
	return Frame{Channel: channel, Payload: json.RawMessage(fmt.Sprintf(`{"n":%d}`, n))}
}

// A job's progress and its completion are two channels; a follower reading
// them must read the progress first, as it was delivered.
func TestOneListenerOfSeveralChannelsHearsThemInTheOrderDelivered(t *testing.T) {
	hub := NewFrameHub(NewReplyRouter())
	frames := hub.Frames(context.Background(), "job:report-progress", "job:complete")
	for n, channel := range []bus.Channel{"job:report-progress", "job:complete", "job:report-progress", "job:fail", "job:complete"} {
		hub.Deliver(numbered(channel, n))
	}
	hub.Close()
	var got []string
	for frame := range frames {
		got = append(got, string(frame.Payload))
	}
	want := []string{`{"n":0}`, `{"n":1}`, `{"n":2}`, `{"n":4}`}
	if !slices.Equal(got, want) {
		t.Fatalf("heard %v, want %v: the frames of its channels, in the order delivered, and no other", got, want)
	}
}

func TestALoopThatStopsLetsGoOfEveryChannelItListenedTo(t *testing.T) {
	hub := NewFrameHub(NewReplyRouter())
	frames := hub.Frames(context.Background(), "job:report-progress", "job:complete")
	hub.Deliver(numbered("job:complete", 0))
	for range frames {
		break
	}
	for _, channel := range []bus.Channel{"job:report-progress", "job:complete"} {
		if listening := hub.channels[channel].Give(arrival{frame: numbered(channel, 1)}); listening != 0 {
			t.Errorf("%s still has %d listener(s) after the loop stopped", channel, listening)
		}
	}
}

// answeredFirst is a client's bus that notes, of each thing it is given,
// whether the request awaiting it had it already.
type answeredFirst struct {
	pending *PendingReply
	noted   []bool
}

func (a *answeredFirst) Deliver(Frame) { a.noted = append(a.noted, len(a.pending.reply) > 0) }

func (a *answeredFirst) DeliverRefusal(*api.FrameRefusal) {
	a.noted = append(a.noted, len(a.pending.refused) > 0)
}

// A caller may publish on its client's bus as soon as its request is
// answered, and what it says is heard after the reply only if the bus had the
// reply by then.
func TestTheBusIsGivenAReplyBeforeTheRequestThatAwaitsIt(t *testing.T) {
	const channel = bus.Channel("match:search-failed")
	id := "asked-1"
	for given, give := range map[string]func(*FrameHub){
		"the reply": func(hub *FrameHub) {
			hub.Deliver(Frame{Channel: channel, Envelope: api.Envelope{CorrelationId: &id}, Payload: json.RawMessage(`{}`)})
		},
		"its refusal": func(hub *FrameHub) {
			hub.DeliverRefusal(&api.FrameRefusal{Channel: string(channel), CorrelationId: &id, Member: "payload", Reason: api.FrameRefusalReasonMalformed})
		},
	} {
		router := NewReplyRouter()
		hub := NewFrameHub(router)
		pending := router.Track(id, []bus.Channel{channel})
		own := &answeredFirst{pending: pending}
		hub.Bridge(own)
		give(hub)
		if !slices.Equal(own.noted, []bool{false}) {
			t.Errorf("%s: the bus was given it %d time(s), the request answered first: %v", given, len(own.noted), own.noted)
		}
		if len(pending.reply)+len(pending.refused) != 1 {
			t.Errorf("%s did not reach the request that awaits it", given)
		}
	}
}
