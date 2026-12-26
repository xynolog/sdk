// Package protocoltable reads a table of protocol/specs/src that the SDK
// carries, as the generated code that holds it asks (retry_gen.go,
// servicetables/tables_gen.go). Strict is how the test module
// go/protocoldata reads each file of Protocol's printed tree, too.
package protocoltable

import (
	"bytes"
	"encoding/json"
	"fmt"
	"reflect"
	"slices"
	"strings"
)

// Read is text read as a T, refusing a member T does not name: a table is
// read once, when its package is, and one that does not read as its schema's
// type is a generator's fault, not a caller's.
func Read[T any](text string) T {
	var table T
	if err := Strict([]byte(text), &table); err != nil {
		panic(fmt.Sprintf("a table that does not read as %T: %v", table, err))
	}
	return table
}

// Strict reads text into into, refusing a member into's type does not name,
// and the absence of one it requires: a field whose json tag is not
// omitempty, which Go's decoding would fill with its zero value.
func Strict(text []byte, into any) error {
	decoder := json.NewDecoder(bytes.NewReader(text))
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(into); err != nil {
		return err
	}
	return present(text, reflect.TypeOf(into).Elem())
}

var unmarshaler = reflect.TypeFor[json.Unmarshaler]()

// present is whether raw, a value read as a held, has each member held and
// each type within it requires. A type that reads itself holds what it
// reads to what it requires, or requires nothing (json.RawMessage).
func present(raw []byte, held reflect.Type) error {
	if string(bytes.TrimSpace(raw)) == "null" || reflect.PointerTo(held).Implements(unmarshaler) {
		return nil
	}
	switch held.Kind() {
	case reflect.Pointer:
		return present(raw, held.Elem())
	case reflect.Struct:
		var members map[string]json.RawMessage
		if err := json.Unmarshal(raw, &members); err != nil {
			return err
		}
		for i := range held.NumField() {
			field := held.Field(i)
			name, options, _ := strings.Cut(field.Tag.Get("json"), ",")
			if name == "" || name == "-" {
				continue
			}
			member, stated := members[name]
			if !stated {
				if slices.Contains(strings.Split(options, ","), "omitempty") {
					continue
				}
				return fmt.Errorf("%s requires the member %q, which is absent", held, name)
			}
			if err := present(member, field.Type); err != nil {
				return fmt.Errorf("%s: %w", name, err)
			}
		}
	case reflect.Slice:
		var items []json.RawMessage
		if err := json.Unmarshal(raw, &items); err != nil {
			return err
		}
		for i, item := range items {
			if err := present(item, held.Elem()); err != nil {
				return fmt.Errorf("[%d]: %w", i, err)
			}
		}
	case reflect.Map:
		var values map[string]json.RawMessage
		if err := json.Unmarshal(raw, &values); err != nil {
			return err
		}
		for key, value := range values {
			if err := present(value, held.Elem()); err != nil {
				return fmt.Errorf("%s: %w", key, err)
			}
		}
	}
	return nil
}
