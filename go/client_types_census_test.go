package xynolog_test

// Envelope is written by hand, for its zero values; this census holds it to
// its schema in protocol/specs/src/client/types, by the names below, so a
// field the census does not name fails.

import (
	"encoding/json"
	"os"
	"path/filepath"
	"reflect"
	"slices"
	"testing"

	xynolog "github.com/xynolog/sdk/go"
)

type objectSchema struct {
	Properties map[string]json.RawMessage `json:"properties"`
}

func clientType[T any](t *testing.T, name string) T {
	t.Helper()
	text, err := os.ReadFile(filepath.Join("..", "protocol", "specs", "src", "client", "types", name+".json"))
	if err != nil {
		t.Fatal(err)
	}
	var schema T
	if err := json.Unmarshal(text, &schema); err != nil {
		t.Fatal(err)
	}
	return schema
}

func sortedKeys[V any](m map[string]V) []string {
	keys := make([]string, 0, len(m))
	for key := range m {
		keys = append(keys, key)
	}
	slices.Sort(keys)
	return keys
}

// envelopeMembers is the schema's name for each field of an Envelope, which
// is written by hand so that a frame on no scope or no request holds zero
// values, where api.Envelope holds nil pointers.
var envelopeMembers = map[string]string{
	"CorrelationID": "correlationId",
	"Scope":         "scope",
}

// fieldNames is t's fields by name.
func fieldNames(t reflect.Type) []string {
	var names []string
	for i := range t.NumField() {
		names = append(names, t.Field(i).Name)
	}
	return names
}

// heldToSchema fails unless typ's fields, by the schema names census gives
// them, are the members of the client type schema name states.
func heldToSchema(t *testing.T, name string, typ reflect.Type, census map[string]string) {
	t.Helper()
	schema := clientType[objectSchema](t, name)
	var members []string
	for _, field := range fieldNames(typ) {
		member, ok := census[field]
		if !ok {
			t.Fatalf("%s holds %s, which the census names no member of the schema", name, field)
		}
		members = append(members, member)
	}
	slices.Sort(members)
	if want := sortedKeys(schema.Properties); !slices.Equal(members, want) {
		t.Fatalf("%s holds %v, and the schema states %v", name, members, want)
	}
}

func TestEnvelopeHasTheSchemasMembers(t *testing.T) {
	heldToSchema(t, "Envelope", reflect.TypeFor[xynolog.Envelope](), envelopeMembers)
}
