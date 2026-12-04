package required

// protocol/specs/src/client/shape-cases.json: the table every SDK's reading of
// a value runs. Each case's value is held to the schema it names, and its first
// fault is the one the case states, or none.

import (
	"encoding/json"
	"io/fs"
	"os"
	"path/filepath"
	"slices"
	"testing"

	"github.com/xynolog/sdk/go/api"
)

type shapeCase struct {
	Why     string                 `json:"why"`
	Schema  string                 `json:"schema"`
	Value   json.RawMessage        `json:"value"`
	Refused bool                   `json:"refused"`
	Member  string                 `json:"member"`
	Reason  api.FrameRefusalReason `json:"reason"`
}

var specs = filepath.Join("..", "..", "..", "protocol", "specs", "src")

func shapeCases(t *testing.T) []shapeCase {
	t.Helper()
	text, err := os.ReadFile(filepath.Join(specs, "client", "shape-cases.json"))
	if err != nil {
		t.Fatal(err)
	}
	var table struct {
		Cases []shapeCase `json:"cases"`
	}
	if err := json.Unmarshal(text, &table); err != nil {
		t.Fatal(err)
	}
	if len(table.Cases) == 0 {
		t.Fatal("shape-cases.json states no case")
	}
	return table.Cases
}

func TestShapeCases(t *testing.T) {
	for _, c := range shapeCases(t) {
		t.Run(c.Why, func(t *testing.T) {
			if _, named := schemas()[c.Schema]; !named {
				t.Fatalf("the table has no schema %s", c.Schema)
			}
			var value any
			if err := json.Unmarshal(c.Value, &value); err != nil {
				t.Fatal(err)
			}
			want := none
			if c.Refused {
				want = api.Fault{Member: c.Member, Reason: c.Reason}
			}
			fault, _, faulty := faultOf(&shape{Ref: c.Schema}, value, "")
			if faulty != c.Refused || fault != want {
				t.Errorf("%s as %s has the fault %+v (%v), not %+v", c.Value, c.Schema, fault, faulty, want)
			}
		})
	}
}

// codedMembers is what the schema named schema, the file of that name under
// specs, states is a code (x-xynolog-codes): each vocabulary name it names, by
// its member, which is empty for the value itself.
func codedMembers(t *testing.T, schema string) map[string][]string {
	t.Helper()
	var files []string
	err := filepath.WalkDir(specs, func(path string, entry fs.DirEntry, err error) error {
		if err == nil && entry.Name() == schema+".json" {
			files = append(files, path)
		}
		return err
	})
	if err != nil {
		t.Fatal(err)
	}
	if len(files) != 1 {
		t.Fatalf("the schema %s is the file of %d files of specs/src, not one", schema, len(files))
	}
	text, err := os.ReadFile(files[0])
	if err != nil {
		t.Fatal(err)
	}
	type coded struct {
		Codes []string `json:"x-xynolog-codes"`
	}
	var stated struct {
		coded
		Properties map[string]coded `json:"properties"`
	}
	if err := json.Unmarshal(text, &stated); err != nil {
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
		if err := json.Unmarshal(c.Value, &value); err != nil {
			t.Fatal(err)
		}
		for member, names := range codedMembers(t, c.Schema) {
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
					t.Fatalf("%s: %s names %s, which api.CodeVocabularies lacks", c.Why, c.Schema, name)
				}
				isCode = isCode || slices.Contains(codes, text)
			}
			if refused := c.Refused && c.Member == member; isCode == refused {
				t.Errorf("%s: %q is a code of %v: %v", c.Why, text, names, isCode)
			}
		}
	}
	if held == 0 {
		t.Fatal("no case's schema states x-xynolog-codes")
	}
}
