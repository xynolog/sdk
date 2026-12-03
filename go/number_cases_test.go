package xynolog_test

// A number is written as protocol/specs/src/json/number-cases.json states,
// whatever text it was read as. Each case's `read` is the percentage of a
// job:report-progress frame, read by the channel's typed reader and emitted
// again, and the percentage the emit carries is the case's `written`, byte
// for byte. Each is written so by WireJSON too, which writes every JSON text
// the SDK writes, and by a cache that keeps it.

import (
	"context"
	"encoding/json"
	"errors"
	"iter"
	"math"
	"net/http"
	"net/http/httptest"
	"os"
	"strings"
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

func readNumberCases(t *testing.T) []numberCase {
	t.Helper()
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
	return table.Cases
}

// heldAs is the double text is read as.
func heldAs(t *testing.T, text string) float64 {
	t.Helper()
	var held float64
	if err := json.Unmarshal([]byte(text), &held); err != nil {
		t.Fatal(err)
	}
	return held
}

func TestEveryNumberIsWrittenAsTheTableStates(t *testing.T) {
	for _, c := range readNumberCases(t) {
		t.Run(c.Why, func(t *testing.T) {
			if written := emittedNumber(t, c.Read); written != c.Written {
				t.Errorf("%s is written %s, want %s", c.Read, written, c.Written)
			}
		})
	}
}

func TestWireJSONWritesEveryNumberAsTheTableStates(t *testing.T) {
	for _, c := range readNumberCases(t) {
		t.Run(c.Why, func(t *testing.T) {
			held := heldAs(t, c.Read)
			written, err := xynolog.WireJSON(map[string]any{"n": []any{held, map[string]float64{"n": held}}})
			if err != nil {
				t.Fatal(err)
			}
			if want := `{"n":[` + c.Written + `,{"n":` + c.Written + `}]}`; string(written) != want {
				t.Errorf("%s is written %s, want %s", c.Read, written, want)
			}
		})
	}
}

// Only a number that is negative zero is written `0`: a string's text, any
// other negative number, and an exponent's sign, are written as they are.
func TestWireJSONUnsignsOnlyNegativeZero(t *testing.T) {
	negativeZero := math.Copysign(0, -1)
	for _, c := range []struct {
		held    any
		written string
	}{
		{"-0", `"-0"`},
		{`a "-0" b`, `"a \"-0\" b"`},
		{`\`, `"\\"`},
		{-0.5, `-0.5`},
		{json.RawMessage(`1e-05`), `1e-05`},
		{json.RawMessage(`1E-07`), `1E-07`},
	} {
		t.Run(c.written, func(t *testing.T) {
			written, err := xynolog.WireJSON([]any{c.held, negativeZero})
			if err != nil {
				t.Fatal(err)
			}
			if want := `[` + c.written + `,0]`; string(written) != want {
				t.Errorf("%#v is written %s, want %s", c.held, written, want)
			}
		})
	}
}

func TestAKeptNumberIsWrittenAsTheTableStates(t *testing.T) {
	for _, c := range readNumberCases(t) {
		t.Run(c.Why, func(t *testing.T) {
			storage := xynolog.NewMemoryStorage()
			if err := xynolog.NewStoragePersister[string, float64](storage, "kept").Save(map[string]float64{"n": heldAs(t, c.Read)}); err != nil {
				t.Fatal(err)
			}
			text, _ := storage.Get("kept")
			var document struct {
				Entries [][]json.RawMessage `json:"entries"`
			}
			if err := json.Unmarshal([]byte(text), &document); err != nil {
				t.Fatal(err)
			}
			if len(document.Entries) != 1 || len(document.Entries[0]) != 3 {
				t.Fatalf("the kept document is %s", text)
			}
			if written := string(document.Entries[0][1]); written != c.Written {
				t.Errorf("%s is kept as %s, want %s", c.Read, written, c.Written)
			}
		})
	}
}

// A NaN or an infinity has no JSON text, and RFC 8785 refuses to write one.
// Wherever the SDK writes JSON it is refused, loudly, and nothing is sent or
// kept: a typed emit's named number and an open payload's number, as a
// payload that does not encode is, a *TransportError coded error; a local
// signal's number, which returns nothing, by a panic in the signal's own
// call, which publishes nothing; a kept value, as a save refused; and a value
// put in a cache that keeps its values, by the Set or Patch that puts it in,
// which leaves the cache as it was.
func TestANumberWithNoFiniteValueIsRefusedWhereverItIsWritten(t *testing.T) {
	for name, held := range map[string]float64{"NaN": math.NaN(), "+Infinity": math.Inf(1), "-Infinity": math.Inf(-1)} {
		t.Run(name, func(t *testing.T) {
			t.Run("a typed emit's named number", func(t *testing.T) {
				transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: []bus.Channel{bus.JobReportProgress.Channel()}})
				w := xynolog.NewWire(transport, xynolog.DefaultClientTiming())
				var progress api.JobReportProgressCommand
				if err := json.Unmarshal([]byte(`{"resourceId":"res-1","jobId":"job-1","jobType":"mark","percentage":50}`), &progress); err != nil {
					t.Fatal(err)
				}
				// The same command with a finite percentage is sent: the number is its only fault.
				if _, _, err := xynolog.Emit(context.Background(), w, bus.JobReportProgress, progress, api.Envelope{}); err != nil {
					t.Fatal(err)
				}
				progress.Percentage = held
				_, _, err := xynolog.Emit(context.Background(), w, bus.JobReportProgress, progress, api.Envelope{})
				refusedAsUnencodable(t, err)
				if emitted := transport.Emitted(); len(emitted) != 1 {
					t.Errorf("%d frames were emitted, want only the finite one", len(emitted))
				}
			})
			t.Run("an open payload's number", func(t *testing.T) {
				gateway := httptest.NewServer(http.HandlerFunc(func(_ http.ResponseWriter, r *http.Request) {
					if r.URL.Path == xynolog.RouteEmitOnBus.Path {
						t.Error("an emit was sent")
					}
				}))
				t.Cleanup(gateway.Close)
				transport := xynolog.NewHTTPTransport(xynolog.HTTPTransportConfig{BaseURL: gateway.URL, Token: xynolog.NewVariable(""), HTTP: &http.Client{}, Timing: xynolog.DefaultTransportTiming()})
				t.Cleanup(transport.Close)
				_, _, err := transport.Emit(context.Background(), bus.JobReportProgress.Channel(), map[string]any{"n": []any{map[string]any{"n": held}}}, api.Envelope{})
				refusedAsUnencodable(t, err)
			})
			t.Run("a local signal's number", func(t *testing.T) {
				client := xynolog.NewClient(xynolog.ClientConfig{
					Transport: xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{}), Content: xynologtest.NewInMemoryContent(),
					Gateway: &xynologtest.StubGateway{}, Timing: xynolog.DefaultClientTiming(),
				})
				t.Cleanup(client.Close)
				ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
				defer cancel()
				next, stop := iter.Pull2(client.Bus.FramesOn(ctx, bus.BrowseClick.Channel(), nil))
				defer stop()
				annotation, err := api.ParseAnnotationId("ann-1")
				if err != nil {
					t.Fatal(err)
				}
				func() {
					defer func() {
						if message, _ := recover().(string); !strings.Contains(message, "unsupported value") {
							t.Errorf("the click panicked with %q, want the refusal naming the unsupported value", message)
						}
					}()
					client.Browse.Click(annotation, &api.AnchorRect{X: held})
				}()
				// A click with a finite rectangle is published: the first
				// frame heard is it, so the refused one was never published.
				client.Browse.Click(annotation, &api.AnchorRect{X: 1})
				frame, err, ok := next()
				if !ok || err != nil {
					t.Fatalf("no click was heard (%v)", err)
				}
				var heard api.BrowseClickEvent
				if err := json.Unmarshal(frame.Payload, &heard); err != nil {
					t.Fatal(err)
				}
				if heard.AnchorRect == nil || heard.AnchorRect.X != 1 {
					t.Errorf("the first click heard is %s, want the finite one", frame.Payload)
				}
			})
			t.Run("a kept value", func(t *testing.T) {
				storage := xynolog.NewMemoryStorage()
				err := xynolog.NewStoragePersister[string, float64](storage, "kept").Save(map[string]float64{"finite": 0.5, "n": held})
				var unsupported *json.UnsupportedValueError
				if !errors.As(err, &unsupported) {
					t.Errorf("the save was answered %v, want a *json.UnsupportedValueError", err)
				}
				if text, kept := storage.Get("kept"); kept {
					t.Errorf("the refused save kept %s", text)
				}
			})
			t.Run("a value put in a cache that keeps its values", func(t *testing.T) {
				fetch := func(context.Context, string) (float64, error) { return 0, errors.New("nothing is asked for") }
				run := func(work func(ctx context.Context)) { go work(context.Background()) }
				c := xynolog.NewCache(fetch, run, xynolog.NewStoragePersister[string, float64](xynolog.NewMemoryStorage(), "kept"))
				t.Cleanup(c.Close)
				if err := c.Set("finite", 0.5); err != nil {
					t.Fatal(err)
				}
				for refusal, err := range map[string]error{
					"a new key's Set":    c.Set("n", held),
					"a held key's Set":   c.Set("finite", held),
					"a held key's Patch": c.Patch("finite", func(float64) float64 { return held }),
				} {
					var unsupported *json.UnsupportedValueError
					if !errors.As(err, &unsupported) {
						t.Errorf("%s was answered %v, want a *json.UnsupportedValueError", refusal, err)
					}
				}
				if value, has := c.Get("n"); has {
					t.Errorf("the cache holds the refused %v", value)
				}
				if value, _ := c.Get("finite"); value != 0.5 {
					t.Errorf("the held value is %v, want 0.5 as it was", value)
				}
			})
		})
	}
}

// refusedAsUnencodable fails t unless err is the refusal of a payload that
// does not encode for the value encoding/json has no text for.
func refusedAsUnencodable(t *testing.T, err error) {
	t.Helper()
	var refused *xynolog.TransportError
	if !errors.As(err, &refused) || refused.Code != api.TransportErrorCodeError || !strings.Contains(refused.Message, "unsupported value") {
		t.Errorf("the emit was answered %v, want a *TransportError coded error naming the unsupported value", err)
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
