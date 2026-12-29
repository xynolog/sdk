package xynolog

// What of a client an outside test cannot reach: a report whose payload holds
// a number, which the one report a caller can make does not.

import (
	"encoding/json"
	"errors"
	"math"
	"slices"
	"strings"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
)

// A report whose payload does not write, one holding a NaN, is refused in the
// caller's own call, as a *TransportError coded error, and nothing is sent.
func TestAReportThatDoesNotWriteIsRefusedInItsCallAndNothingIsSent(t *testing.T) {
	wire := newHandWire()
	client := NewClient(ClientConfig{Transport: wire, Timing: DefaultClientTiming()})
	var progress api.JobReportProgressCommand
	if err := json.Unmarshal([]byte(`{"jobId":"job-1","attempt":1,"progress":{"percentage":50}}`), &progress); err != nil {
		t.Fatal(err)
	}
	// The same report with a finite percentage is sent: the number is its only fault.
	if err := report(client.links, bus.JobReportProgress, progress); err != nil {
		t.Fatal(err)
	}
	progress.Progress.Percentage = math.NaN()
	err := report(client.links, bus.JobReportProgress, progress)
	var refused *TransportError
	if !errors.As(err, &refused) || refused.Code != api.TransportErrorCodeError || !strings.Contains(refused.Message, "unsupported value") {
		t.Errorf("the report was answered %v, want a *TransportError coded error naming the unsupported value", err)
	}
	// Closing waits for the sends the client started.
	client.Close()
	wire.Close()
	if sent := wire.sent(); !slices.Equal(sent, []bus.Channel{bus.JobReportProgress.Channel()}) {
		t.Errorf("sent %v, want only the finite report", sent)
	}
}
