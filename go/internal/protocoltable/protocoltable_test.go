package protocoltable

import "testing"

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
	return OneOf(raw, []Member{
		{Kind: Object, Stated: []string{"name", "nullable", "optional"}, Into: &v.Record},
		{Kind: String, Into: &v.Text},
	})
}

type holder struct {
	Records []record          `json:"records"`
	ByName  map[string]record `json:"byName"`
	Either  variant           `json:"either"`
}

const whole = `{"name": "n", "nullable": null}`

func TestStrictReadsWhatItsTypeRequires(t *testing.T) {
	for name, text := range map[string]string{
		"each member required, one of them null": `{"records": [` + whole + `], "byName": {"k": ` + whole + `}, "either": ` + whole + `}`,
		"an optional member, too":                `{"records": [{"name": "n", "nullable": "x", "optional": 1}], "byName": {}, "either": "text"}`,
	} {
		t.Run(name, func(t *testing.T) {
			var into holder
			if err := Strict([]byte(text), &into); err != nil {
				t.Fatal(err)
			}
		})
	}
}

func TestStrictRefusesAnAbsentMemberItsTypeRequires(t *testing.T) {
	for name, text := range map[string]string{
		"of the value itself":    `{"records": [], "byName": {}}`,
		"of an item of a list":   `{"records": [` + whole + `, {"name": "n"}], "byName": {}, "either": "text"}`,
		"of a value of a map":    `{"records": [], "byName": {"k": {"nullable": null}}, "either": "text"}`,
		"of a member of a oneOf": `{"records": [], "byName": {}, "either": {"name": "n"}}`,
	} {
		t.Run(name, func(t *testing.T) {
			var into holder
			if err := Strict([]byte(text), &into); err == nil {
				t.Fatalf("%s reads as a %T", text, into)
			}
		})
	}
}

func TestStrictRefusesAMemberItsTypeDoesNotName(t *testing.T) {
	var into record
	if err := Strict([]byte(`{"name": "n", "nullable": null, "other": 1}`), &into); err == nil {
		t.Fatal("a member the record does not name reads")
	}
}
