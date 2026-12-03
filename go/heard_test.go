package xynolog

import (
	"context"
	"encoding/json"
	"errors"
	"reflect"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// heardFrame is what a typed read gives for one thing its transport carried.
type heardFrame struct {
	frame api.Delivered[api.BeckonFocusEvent]
	err   error
}

func TestWhatWasCarriedIsHeardAsATypedReadOfItsChannelGivesIt(t *testing.T) {
	ctx := context.Background()
	b := NewEventBus()
	typedRead := Published(ctx, b, bus.BeckonFocus)
	among := b.FramesAmong(ctx, bus.BeckonFocus.Channel())
	cid := "cid-2"
	b.Deliver(Frame{Channel: "beckon:focus", Payload: json.RawMessage(`{"resourceId":"res-1","annotationId":"ann-1"}`)})
	b.Deliver(Frame{Channel: "beckon:focus", Payload: json.RawMessage(`{"annotationId":"ann-1"}`)})
	b.DeliverRefusal(&api.FrameRefusal{Channel: "beckon:focus", Member: "payload", Reason: api.FrameRefusalReasonMalformed, CorrelationId: &cid})
	b.Close()

	var want, got []heardFrame
	for frame, err := range typedRead {
		want = append(want, heardFrame{frame, err})
	}
	for frame, refused := range among {
		heard, err := Heard(bus.BeckonFocus, frame, refused)
		got = append(got, heardFrame{heard, err})

		// What was carried on another channel is never read as this one's.
		_, elsewhere := Heard(bus.BrowseResourceFailed, frame, refused)
		var transportError *TransportError
		if !errors.As(elsewhere, &transportError) || transportError.Code != api.TransportErrorCodeError ||
			transportError.Message != "a frame on beckon:focus read as one on browse:resource-failed" {
			t.Errorf("another channel's read of %s gave %v", frame.Channel, elsewhere)
		}
	}
	if len(want) != 3 || !reflect.DeepEqual(got, want) {
		t.Fatalf("heard %+v, want %+v: what a typed read of the channel gives", got, want)
	}
}
