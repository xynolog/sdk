package xynolog_test

// A number is written as protocol/specs/src/json/number-cases.json states,
// whatever text it was read as. Each case's `read` is the percentage of a
// job:report-progress frame, read by the channel's typed reader and emitted
// again, and the percentage the emit carries is the case's `written`, byte
// for byte.

import (
	"context"
	"encoding/json"
	"os"
	"testing"
	"time"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/xynologtest"
)

type numberCase struct {
	Why     string `json:"why"`
	Read    string `json:"read"`
	Written string `json:"written"`
}

func TestEveryNumberIsWrittenAsTheTableStates(t *testing.T) {
	text, err := os.ReadFile("../protocol/specs/src/json/number-cases.json")
	if err != nil {
		t.Fatal(err)
	}
	var table struct {
		Cases []numberCase `json:"cases"`
	}
	if err := json.Unmarshal(text, &table); err != nil {
		t.Fatal(err)
	}
	if len(table.Cases) == 0 {
		t.Fatal("the table states no case")
	}
	for _, c := range table.Cases {
		t.Run(c.Why, func(t *testing.T) {
			if written := emittedNumber(t, c.Read); written != c.Written {
				t.Errorf("%s is written %s, want %s", c.Read, written, c.Written)
			}
		})
	}
}

// emittedNumber is the text a percentage read as read is emitted as. Each
// call has a transport of its own, since what is emitted through one comes
// back to its listeners.
func emittedNumber(t *testing.T, read string) string {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: []bus.Channel{bus.JobReportProgress.Channel()}})
	w := xynolog.NewWire(transport, xynolog.DefaultClientTiming())
	frames, err := xynolog.Frames(ctx, w, bus.JobReportProgress)
	if err != nil {
		t.Fatal(err)
	}
	transport.Deliver(xynolog.Frame{
		Channel: bus.JobReportProgress.Channel(),
		Payload: json.RawMessage(`{"resourceId":"res-1","jobId":"job-1","jobType":"mark","percentage":` + read + `}`),
	})
	var progress api.JobReportProgressCommand
	delivered := false
	for frame, err := range frames {
		if err != nil {
			t.Fatalf("the reader was given %v", err)
		}
		progress, delivered = frame.Payload, true
		break
	}
	if !delivered {
		t.Fatal("the reader was given nothing")
	}
	if _, _, err := xynolog.Emit(ctx, w, bus.JobReportProgress, progress, api.Envelope{}); err != nil {
		t.Fatal(err)
	}
	emitted := transport.Emitted()
	if len(emitted) != 1 {
		t.Fatalf("%d frames were emitted, want 1", len(emitted))
	}
	var members map[string]json.RawMessage
	if err := json.Unmarshal(emitted[0].Payload, &members); err != nil {
		t.Fatal(err)
	}
	return string(members["percentage"])
}
