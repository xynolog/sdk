package xynolog_test

// A service's answer to a request of an operation, held to
// protocol/specs/src/bus/answer-cases.json: each case's frame is read as
// Heard reads it on the operation's request channel, answered by Answer with
// a handler that does what the case says, and what was sent is what the case
// says it sends.

import (
	"context"
	"encoding/json"
	"errors"
	"os"
	"path/filepath"
	"reflect"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/bus"
	"github.com/xynolog/sdk/go/xynologtest"
)

// answerFrame is a frame as a case states it: carried on a request channel,
// or sent in answer.
type answerFrame struct {
	Channel       bus.Channel     `json:"channel"`
	CorrelationId *string         `json:"correlationId"`
	Payload       json.RawMessage `json:"payload"`
}

type answerCase struct {
	Why       string      `json:"why"`
	Operation bus.Channel `json:"operation"`
	Frame     answerFrame `json:"frame"`
	// Handled is what the handler does when it is handed the request: nil
	// when it is never handed one.
	Handled *struct {
		Answers json.RawMessage `json:"answers"`
		Fails   json.RawMessage `json:"fails"`
		Raises  *string         `json:"raises"`
	} `json:"handled"`
	// Sends is what the answer sends: nil when it sends nothing.
	Sends *answerFrame `json:"sends"`
}

// answeredBy is a case answered by Answer for its operation, over w.
type answeredBy func(t *testing.T, w *xynolog.Wire, c answerCase) error

// answeredAs is how a case of op is answered: its frame read as Heard reads
// it on op's request channel, and handed to Answer with a handler that does
// what the case says.
func answeredAs[Q, R, F any](op bus.Operation[Q, R, F]) answeredBy {
	return func(t *testing.T, w *xynolog.Wire, c answerCase) error {
		carried := xynolog.Frame{Channel: c.Frame.Channel, Envelope: api.Envelope{CorrelationId: c.Frame.CorrelationId}, Payload: c.Frame.Payload}
		asked, refused := xynolog.Heard(op.Request(), carried, nil)
		return xynolog.Answer(context.Background(), w, op, asked, refused, func(_ context.Context, request api.Delivered[Q]) (R, error) {
			var none R
			switch {
			case c.Handled == nil:
				t.Errorf("%s: the handler was handed %+v, and is never handed one", c.Why, request)
				return none, errors.New("handed what it is never handed")
			case c.Handled.Answers != nil:
				var answered R
				if err := json.Unmarshal(c.Handled.Answers, &answered); err != nil {
					t.Fatalf("%s: %s is no result of %s: %v", c.Why, c.Handled.Answers, op.Request().Channel(), err)
				}
				return answered, nil
			case c.Handled.Fails != nil:
				var failed api.CommandError
				if err := json.Unmarshal(c.Handled.Fails, &failed); err != nil {
					t.Fatalf("%s: %s is no CommandError: %v", c.Why, c.Handled.Fails, err)
				}
				return none, &failed
			case c.Handled.Raises != nil:
				return none, errors.New(*c.Handled.Raises)
			default:
				t.Fatalf("%s: the handler answers, fails or raises, and it states none", c.Why)
				return none, nil
			}
		})
	}
}

// answeredOperations is how a case is answered, by the operation it names.
var answeredOperations = map[bus.Channel]answeredBy{
	bus.GatherLimitsRequested.Request().Channel():    answeredAs(bus.GatherLimitsRequested),
	bus.BrowseDirectoryRequested.Request().Channel(): answeredAs(bus.BrowseDirectoryRequested),
	bus.BrowseResourceRequested.Request().Channel():  answeredAs(bus.BrowseResourceRequested),
}

func TestARequestIsAnsweredAsAnswerCasesSays(t *testing.T) {
	text, err := os.ReadFile(filepath.FromSlash("../protocol/specs/src/bus/answer-cases.json"))
	if err != nil {
		t.Fatal(err)
	}
	var table struct {
		Cases []answerCase `json:"cases"`
	}
	if err := json.Unmarshal(text, &table); err != nil {
		t.Fatal(err)
	}
	if len(table.Cases) == 0 {
		t.Fatal("bus/answer-cases.json states no case")
	}
	for _, c := range table.Cases {
		t.Run(c.Why, func(t *testing.T) {
			answer, ok := answeredOperations[c.Operation]
			if !ok {
				t.Fatalf("no answer here of a request of %s: name it in answeredOperations", c.Operation)
			}
			transport := xynologtest.NewFaultyTransport(xynologtest.FaultyConfig{})
			defer transport.Close()
			if err := answer(t, xynolog.NewWire(transport, xynolog.DefaultClientTiming()), c); err != nil {
				t.Fatalf("the answer failed: %v", err)
			}
			sent := transport.Emitted()
			if c.Sends == nil {
				if len(sent) != 0 {
					t.Fatalf("sent %d frames, the first on %s: %s, and sends nothing", len(sent), sent[0].Channel, sent[0].Payload)
				}
				return
			}
			if len(sent) != 1 {
				t.Fatalf("sent %d frames, and sends one", len(sent))
			}
			if sent[0].Channel != c.Sends.Channel {
				t.Errorf("sent on %s, want %s", sent[0].Channel, c.Sends.Channel)
			}
			if !reflect.DeepEqual(sent[0].CorrelationId, c.Sends.CorrelationId) {
				t.Errorf("sent under correlation id %v, want %v", sent[0].CorrelationId, c.Sends.CorrelationId)
			}
			var got, want any
			if err := json.Unmarshal(sent[0].Payload, &got); err != nil {
				t.Fatal(err)
			}
			if err := json.Unmarshal(c.Sends.Payload, &want); err != nil {
				t.Fatal(err)
			}
			if !reflect.DeepEqual(got, want) {
				t.Errorf("sent %s, want %s", sent[0].Payload, c.Sends.Payload)
			}
		})
	}
}
