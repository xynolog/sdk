package xynolog_test

// A number is written as protocol/specs/src/json/number-cases.json states,
// whatever text it was read as. Each case's `read` is run twice through a
// frame read by its channel's typed reader and emitted again: as the
// percentage of a job:report-progress frame, a number its type names, and as
// a member of a browse:resource-result's resource that its type does not
// name, which the resource carries without reading it. The member the emit
// carries is the case's `written`, byte for byte, in both. Each is written so
// by WireJSON too, which writes every JSON text the SDK writes, and by a cache
// that keeps it.

import (
	"context"
	"encoding/json"
	"errors"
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
			emitted := reEmitted(t, bus.JobReportProgress, `{"resourceId":"res-1","jobId":"job-1","jobType":"mark","percentage":`+c.Read+`}`)
			if written := memberText(t, emitted, "percentage"); written != c.Written {
				t.Errorf("%s is written %s, want %s", c.Read, written, c.Written)
			}
		})
	}
}

func TestEveryCarriedNumberIsWrittenAsTheTableStates(t *testing.T) {
	for _, c := range readNumberCases(t) {
		t.Run(c.Why, func(t *testing.T) {
			emitted := reEmitted(t, bus.BrowseResourceResult, `{"response":{"resource":{"@context":"https://schema.org/","@id":"res-1","name":"One","representations":[],"carried":`+c.Read+`},"lastSequence":1}}`)
			if written := memberText(t, emitted, "response", "resource", "carried"); written != c.Written {
				t.Errorf("%s is carried as %s, want %s", c.Read, written, c.Written)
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

// Every number WireJSON writes is written by the rule, whatever holds it: a
// float64, and a number kept as the text it was read as, a json.Number's or
// raw text's, as a union keeps what it read. A string's text is written as
// it is.
func TestWireJSONWritesEveryNumberByTheRule(t *testing.T) {
	negativeZero := math.Copysign(0, -1)
	for _, c := range []struct {
		held    any
		written string
	}{
		{"-0", `"-0"`},
		{`a "-0" b`, `"a \"-0\" b"`},
		{`\`, `"\\"`},
		{"1E2", `"1E2"`},
		{-0.5, `-0.5`},
		{json.RawMessage(`1e-05`), `0.00001`},
		{json.RawMessage(`1E-07`), `1e-7`},
		{json.RawMessage(`{"x":[1E2,-0.0,2.50]}`), `{"x":[100,0,2.5]}`},
		{json.Number("9007199254740993"), `9007199254740992`},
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
	t.Run("a number past the greatest double is refused", func(t *testing.T) {
		_, err := xynolog.WireJSON(json.RawMessage(`[1e400]`))
		var unsupported *json.UnsupportedValueError
		if !errors.As(err, &unsupported) {
			t.Errorf("1e400 was answered %v, want a *json.UnsupportedValueError", err)
		}
	})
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
// Wherever the SDK writes JSON it is refused, loudly, and nothing is sent,
// published or kept: a typed emit's named number, an open payload's number
// and a signal's number, as a payload that does not encode is, a
// *TransportError coded error, in the caller's own call; a kept
// value, as a save refused; and a value put in a cache that keeps its
// values, by the Set or Patch that puts it in, which leaves the cache as it
// was.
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
			t.Run("a signal's number", func(t *testing.T) {
				made := xynologtest.NewTestClient(xynologtest.TestClientConfig{Timing: xynolog.DefaultClientTiming()})
				t.Cleanup(made.Transport.Close)
				t.Cleanup(made.Client.Close)
				annotation, err := api.ParseAnnotationId("ann-1")
				if err != nil {
					t.Fatal(err)
				}
				ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
				defer cancel()
				clicks := xynolog.Published(ctx, made.Client.Bus, bus.BrowseClick)
				refusedAsUnencodable(t, made.Client.Browse.Click(annotation, &api.AnchorRect{X: held}))
				// The same click with a finite rectangle is published: the number is its only fault.
				if err := made.Client.Browse.Click(annotation, &api.AnchorRect{X: 0.5}); err != nil {
					t.Fatal(err)
				}
				heard := false
				for click, err := range clicks {
					if err != nil {
						t.Fatalf("the reader was given %v", err)
					}
					if click.Payload.AnchorRect == nil || click.Payload.AnchorRect.X != 0.5 {
						t.Errorf("the first click published was %+v, want only the finite one", click.Payload)
					}
					heard = true
					break
				}
				if !heard {
					t.Fatal("no click was published")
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
		t.Errorf("the call was answered %v, want a *TransportError coded error naming the unsupported value", err)
	}
}

// reEmitted is payload, the text of a frame on c, read by c's typed reader
// and emitted again: the payload the emit carries. Each call has a transport
// of its own, since what is emitted through one comes back to its listeners.
func reEmitted[P any](t *testing.T, c bus.Emittable[P], payload string) json.RawMessage {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{Channels: []bus.Channel{c.Channel()}})
	w := xynolog.NewWire(transport, xynolog.DefaultClientTiming())
	frames, err := xynolog.Frames(ctx, w, c)
	if err != nil {
		t.Fatal(err)
	}
	transport.Deliver(xynolog.Frame{Channel: c.Channel(), Payload: json.RawMessage(payload)})
	var read P
	delivered := false
	for frame, err := range frames {
		if err != nil {
			t.Fatalf("the reader was given %v", err)
		}
		read, delivered = frame.Payload, true
		break
	}
	if !delivered {
		t.Fatal("the reader was given nothing")
	}
	if _, _, err := xynolog.Emit(ctx, w, c, read, api.Envelope{}); err != nil {
		t.Fatal(err)
	}
	emitted := transport.Emitted()
	if len(emitted) != 1 {
		t.Fatalf("%d frames were emitted, want 1", len(emitted))
	}
	return emitted[0].Payload
}

// memberText is the text of the member at path in the JSON object text.
func memberText(t *testing.T, text json.RawMessage, path ...string) string {
	t.Helper()
	for _, name := range path {
		var members map[string]json.RawMessage
		if err := json.Unmarshal(text, &members); err != nil {
			t.Fatal(err)
		}
		text = members[name]
	}
	return string(text)
}
