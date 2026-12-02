package xynolog

// What a request by its channel settles as, the wire driver's `request`:
// held to protocol/conformance/sdk/wire/job-cancel-outcomes.json and
// failure-codes.json, read as they are written. Each `request` step is asked
// of a transport that answers it with the frame the `emit` after it states,
// on the channel it names, and settles as the `settles` step that names it
// says: what it returns, or the code it fails with. A cancellation the
// dispatcher did not act on returns `cancelled: false`; a failure with words
// and no code is rejected; one with no words is not its channel's, and fails
// as the transport's `error`.

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"os"
	"path/filepath"
	"reflect"
	"testing"
	"time"

	"github.com/xynolog/sdk/go/bus"
)

func TestARequestSettlesAsTheCasesOfItsOutcomesSay(t *testing.T) {
	for _, name := range []string{"job-cancel-outcomes.json", "failure-codes.json"} {
		text, err := os.ReadFile(filepath.Join("..", "protocol", "conformance", "sdk", "wire", name))
		if err != nil {
			t.Fatal(err)
		}
		decoder := json.NewDecoder(bytes.NewReader(text))
		decoder.UseNumber()
		var stating struct {
			Steps []map[string]any `json:"steps"`
		}
		if err := decoder.Decode(&stating); err != nil {
			t.Fatal(err)
		}
		names := corpusBound()
		type asking struct {
			Operation bus.Channel    `json:"operation"`
			Payload   map[string]any `json:"payload"`
			TimeoutMs int            `json:"timeoutMs"`
		}
		var asked *asking
		var as string
		settled := map[string]any{}
		settles := 0
		for _, step := range stating.Steps {
			switch {
			case step["driver"] == "request":
				request := statedAs[asking](t, names, step["with"])
				asked, as = &request, step["as"].(string)
			case step["backend"] == "emit" && asked != nil:
				// Its correlation id is the run's: what it answers is the request asked.
				emitted := step["with"].(map[string]any)
				with := statedAs[struct {
					Channel bus.Channel     `json:"channel"`
					Payload json.RawMessage `json:"payload"`
				}](t, names, map[string]any{"channel": emitted["channel"], "payload": emitted["payload"]})
				replies := bus.Operations[asked.Operation]
				if with.Channel != replies.Result && with.Channel != replies.Failure {
					t.Fatalf("%s: %s answers %s on %s, which is neither of its replies", name, as, asked.Operation, with.Channel)
				}
				wire := newWorkerWire()
				wire.answer = func(bus.Channel, map[string]any) (string, bool, bool) {
					return string(with.Payload), with.Channel == replies.Failure, true
				}
				response, err := RequestOf(context.Background(), wire, asked.Operation, asked.Payload, time.Duration(asked.TimeoutMs)*time.Millisecond)
				wire.Close()
				if err != nil {
					settled[as] = err
				} else {
					settled[as] = plain(t, map[string]any{"response": response})
				}
				asked = nil
			case step["settles"] != nil:
				named := step["settles"].(string)
				got, ok := settled[named]
				if !ok {
					t.Fatalf("%s: %s settles before it was asked", name, named)
				}
				settles++
				if returns, ok := step["returns"]; ok {
					if want := plain(t, statedAs[any](t, names, returns)); !reflect.DeepEqual(got, want) {
						t.Errorf("%s: %s settled as %v, want it to return %v", name, named, got, want)
					}
					continue
				}
				want := statedAs[struct {
					Code string `json:"code"`
				}](t, names, step["fails"]).Code
				var coded CodedError
				if failed, isErr := got.(error); !isErr || !errors.As(failed, &coded) || coded.ErrorCode() != want {
					t.Errorf("%s: %s settled as %v, want it to fail as %s", name, named, got, want)
				}
			}
		}
		if settles == 0 {
			t.Fatalf("%s settles nothing: it was not read", name)
		}
	}
}
