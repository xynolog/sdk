package xynolog_test

// protocol/specs/src/json/binary-cases.json: the text a Binary is held as in
// JSON. Each case's text is the data of a ResourceRepresentation read as the
// SDK reads a value of its type: a case with bytes is read as them, and one
// without is refused, its data malformed. Each case's bytes, held as a
// caller holds them (no bytes as nil), are written by WireJSON as its text.

import (
	"bytes"
	"encoding/json"
	"reflect"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/required"
)

type binaryCase struct {
	Why   string  `json:"why"`
	Text  string  `json:"text"`
	Bytes *string `json:"bytes"`
}

func readBinaryCases(t *testing.T) []binaryCase {
	t.Helper()
	var table struct {
		Cases []binaryCase `json:"cases"`
	}
	if err := json.Unmarshal(readSpec(t, "json", "binary-cases.json"), &table); err != nil {
		t.Fatal(err)
	}
	if len(table.Cases) == 0 {
		t.Fatal("the table states no case")
	}
	return table.Cases
}

// representationOf is the JSON of a ResourceRepresentation whose data is text.
func representationOf(t *testing.T, text string) []byte {
	t.Helper()
	payload, err := json.Marshal(map[string]string{"data": text, "contentType": "application/octet-stream"})
	if err != nil {
		t.Fatal(err)
	}
	return payload
}

func TestEveryBinaryTextIsReadAsTheTableStates(t *testing.T) {
	for _, c := range readBinaryCases(t) {
		t.Run(c.Why, func(t *testing.T) {
			read, fault, faulty := required.Read(representationOf(t, c.Text), reflect.TypeFor[api.ResourceRepresentation]())
			if c.Bytes == nil {
				want := api.Fault{Member: "data", Reason: api.FrameRefusalReasonMalformed}
				if !faulty || fault != want {
					t.Errorf("%q has the fault %+v (%v), not %+v", c.Text, fault, faulty, want)
				}
				return
			}
			if faulty {
				t.Fatalf("%q is refused: %+v", c.Text, fault)
			}
			var representation api.ResourceRepresentation
			if err := json.Unmarshal(read, &representation); err != nil {
				t.Fatalf("%q is not decoded: %v", c.Text, err)
			}
			if want := bytesOf(t, *c.Bytes); !bytes.Equal(representation.Data, want) {
				t.Errorf("%q is read as % x, not % x", c.Text, []byte(representation.Data), want)
			}
		})
	}
}

func TestEveryBinaryIsWrittenAsTheTableStates(t *testing.T) {
	for _, c := range readBinaryCases(t) {
		if c.Bytes == nil {
			continue
		}
		t.Run(c.Why, func(t *testing.T) {
			held := bytesOf(t, *c.Bytes)
			if len(held) == 0 {
				held = nil
			}
			written, err := xynolog.WireJSON(api.ResourceRepresentation{Data: held, ContentType: "application/octet-stream"})
			if err != nil {
				t.Fatal(err)
			}
			var members map[string]json.RawMessage
			if err := json.Unmarshal(written, &members); err != nil {
				t.Fatal(err)
			}
			want, err := json.Marshal(c.Text)
			if err != nil {
				t.Fatal(err)
			}
			if !bytes.Equal(members["data"], want) {
				t.Errorf("% x is written %s, not %s", held, members["data"], want)
			}
		})
	}
}
