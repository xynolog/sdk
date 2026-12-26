package protocoldata

import (
	"testing"

	"github.com/xynolog/sdk/go/internal/protocoltable"
)

type record struct {
	Name     string  `json:"name"`
	Nullable *string `json:"nullable"`
	Optional *int    `json:"optional,omitempty"`
}

type variant struct {
	Record *record
	Text   *string
}

func (v *variant) UnmarshalJSON(raw []byte) error {
	return oneOf(raw, []member{
		{kind: kindObject, stated: []string{"name", "nullable", "optional"}, into: &v.Record},
		{kind: kindString, into: &v.Text},
	})
}

type holder struct {
	Either variant `json:"either"`
}

func TestAOneOfReadsAsTheMemberItIs(t *testing.T) {
	for name, text := range map[string]string{
		"an object":           `{"either": {"name": "n", "nullable": null}}`,
		"a value of its kind": `{"either": "text"}`,
	} {
		t.Run(name, func(t *testing.T) {
			var into holder
			if err := protocoltable.Strict([]byte(text), &into); err != nil {
				t.Fatal(err)
			}
			if object := into.Either.Record != nil; object == (into.Either.Text != nil) || object != (name == "an object") {
				t.Fatalf("%s reads as %+v", text, into.Either)
			}
		})
	}
}

func TestAOneOfRefusesWhatNoMemberIs(t *testing.T) {
	for name, text := range map[string]string{
		"the oneOf absent":                        `{}`,
		"a member without what its type requires": `{"either": {"name": "n"}}`,
		"a value of no member's kind":             `{"either": 1}`,
	} {
		t.Run(name, func(t *testing.T) {
			var into holder
			if err := protocoltable.Strict([]byte(text), &into); err == nil {
				t.Fatalf("%s reads as %+v", text, into)
			}
		})
	}
}
