package required

// client/shape-cases.json: the table every SDK's reading of a value runs.
// Each case's value is held to the schema it names, and its first fault is
// the one the case states, or none.

import (
	"encoding/json"
	"slices"
	"strings"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

// shapeCase is what a case states, whichever it is: a value held to a
// schema, whether it is refused, and the fault it is refused for.
type shapeCase struct {
	why, schema string
	value       json.RawMessage
	refused     bool
	fault       api.Fault
}

func shapeCases(t *testing.T) []shapeCase {
	t.Helper()
	table := protocoldata.LoadClientShapeCases(protocolroot.Root)
	if len(table.Cases) == 0 {
		t.Fatal("shape-cases.json states no case")
	}
	var cases []shapeCase
	for _, item := range table.Cases {
		switch {
		case item.ShapeAccepted != nil:
			c := item.ShapeAccepted
			cases = append(cases, shapeCase{why: c.Why, schema: c.Schema, value: c.Value})
		case item.ShapeRefused != nil:
			c := item.ShapeRefused
			fault := api.Fault{Member: c.Member, Reason: api.FrameRefusalReason(c.Reason)}
			cases = append(cases, shapeCase{why: c.Why, schema: c.Schema, value: c.Value, refused: c.Refused, fault: fault})
		default:
			t.Fatal("a case of no member the table's model states")
		}
	}
	return cases
}

func TestShapeCases(t *testing.T) {
	for _, c := range shapeCases(t) {
		t.Run(c.why, func(t *testing.T) {
			if _, named := schemas()[c.schema]; !named {
				t.Fatalf("the table has no schema %s", c.schema)
			}
			var value any
			if err := json.Unmarshal(c.value, &value); err != nil {
				t.Fatal(err)
			}
			want := none
			if c.refused {
				want = c.fault
			}
			fault, _, faulty := faultOf(&shape{Ref: c.schema}, value, "")
			if faulty != c.refused || fault != want {
				t.Errorf("%s as %s has the fault %+v (%v), not %+v", c.value, c.schema, fault, faulty, want)
			}
		})
	}
}

// codedMembers is what the schema named schema states is a code
// (x-xynolog-codes): each vocabulary name it names, by its member, which is
// empty for the value itself.
func codedMembers(t *testing.T, schema string) map[string][]string {
	t.Helper()
	var ids []string
	for _, id := range protocoldata.SchemaIDs {
		if strings.HasSuffix(id, "/"+schema+".json") {
			ids = append(ids, id)
		}
	}
	if len(ids) != 1 {
		t.Fatalf("the schema %s is named by %d $ids, not one", schema, len(ids))
	}
	type coded struct {
		Codes []string `json:"x-xynolog-codes"`
	}
	var stated struct {
		coded
		Properties map[string]coded `json:"properties"`
	}
	if err := json.Unmarshal(protocoldata.LoadSchema(protocolroot.Root, ids[0]), &stated); err != nil {
		t.Fatal(err)
	}
	members := map[string][]string{}
	if stated.Codes != nil {
		members[""] = stated.Codes
	}
	for member, schema := range stated.Properties {
		if schema.Codes != nil {
			members[member] = schema.Codes
		}
	}
	return members
}

// TestShapeCasesOfCodes holds each case's text that its schema states is a
// code (x-xynolog-codes) to api.CodeVocabularies: it is one of the codes of
// the vocabularies the keyword names, unless the case refuses it there.
func TestShapeCasesOfCodes(t *testing.T) {
	held := 0
	for _, c := range shapeCases(t) {
		var value any
		if err := json.Unmarshal(c.value, &value); err != nil {
			t.Fatal(err)
		}
		for member, names := range codedMembers(t, c.schema) {
			at := value
			if member != "" {
				at = value.(map[string]any)[member]
			}
			text, isText := at.(string)
			if !isText {
				continue
			}
			held++
			isCode := false
			for _, name := range names {
				codes, named := api.CodeVocabularies[name]
				if !named {
					t.Fatalf("%s: %s names %s, which api.CodeVocabularies lacks", c.why, c.schema, name)
				}
				isCode = isCode || slices.Contains(codes, text)
			}
			if refused := c.refused && c.fault.Member == member; isCode == refused {
				t.Errorf("%s: %q is a code of %v: %v", c.why, text, names, isCode)
			}
		}
	}
	if held == 0 {
		t.Fatal("no case's schema states x-xynolog-codes")
	}
}
