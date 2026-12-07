// Package protocoltable reads a table of protocol/specs/src that the SDK
// carries, as the generated code that holds it asks (retry_gen.go,
// servicetables/tables_gen.go), and each file of Protocol's printed tree
// that package protocoldata loads, as its generated loaders ask.
package protocoltable

import (
	"bytes"
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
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

// Load is the file at path, from Protocol's root, of the printed tree laid
// at root, read as Read reads a table. A file that is not there, or that does
// not read as a T, is a tree not laid as the generator's model of it says,
// which no test can go on from.
func Load[T any](root, path string) T {
	text, err := os.ReadFile(filepath.Join(root, filepath.FromSlash(path)))
	if err != nil {
		panic(fmt.Sprintf("Protocol's printed tree: %v", err))
	}
	var item T
	if err := Strict(text, &item); err != nil {
		panic(fmt.Sprintf("%s does not read as %T: %v", path, item, err))
	}
	return item
}

// LoadNamed is the file files names by name, loaded as Load loads one: a
// schema, by its $id.
func LoadNamed[T any](root string, files map[string]string, name string) T {
	path, ok := files[name]
	if !ok {
		panic(fmt.Sprintf("Protocol's printed tree has no file of %q", name))
	}
	return Load[T](root, path)
}

// Untyped is load with its result as any, for a list of loaders of several
// types.
func Untyped[T any](load func(root string) T) func(root string) any {
	return func(root string) any { return load(root) }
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
// reads to what it requires (a oneOf, through OneOf), or requires nothing
// (json.RawMessage).
func present(raw []byte, held reflect.Type) error {
	if kindOf(raw) == Null || reflect.PointerTo(held).Implements(unmarshaler) {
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

// Kind is the kind of a JSON value, as Protocol's decoder tells the members
// of a oneOf apart by it: a number is an Int where it is written with no
// fraction and no exponent.
type Kind int

// The kinds of a JSON value.
const (
	Null Kind = iota
	Bool
	Int
	Number
	String
	Array
	Object
)

// kindOf is raw's kind.
func kindOf(raw []byte) Kind {
	text := bytes.TrimLeft(raw, " \t\r\n")
	if len(text) == 0 {
		return Null
	}
	switch text[0] {
	case 'n':
		return Null
	case 't', 'f':
		return Bool
	case '"':
		return String
	case '[':
		return Array
	case '{':
		return Object
	}
	if bytes.ContainsAny(text, ".eE") {
		return Number
	}
	return Int
}

// Member is one member of a oneOf as Protocol's model states it: the kind of
// value it is, and of an object the members it requires, those it states
// and those it fixes, each to a value written as JSON; or, of a member that
// is one value, that value written as JSON (Constant). Into is a pointer to
// the field the member is read into.
type Member struct {
	Kind     Kind
	Required []string
	Stated   []string
	Fixed    map[string]string
	Constant string
	Into     any
}

// OneOf reads raw into the one of members it is, as Protocol's decoder reads
// a oneOf: an object, into the one member each of whose required members it
// has and whose fixed members it states, where it states them, as fixed,
// and, where several are, the one that states each member it has; a value of
// another kind, into the member of its kind. Each is read strictly, as Read
// reads a table.
func OneOf(raw []byte, members []Member) error {
	kind := kindOf(raw)
	if kind != Object {
		for _, member := range members {
			if member.Kind == kind {
				return readInto(raw, member)
			}
		}
		return fmt.Errorf("%s is none of the oneOf's members", raw)
	}
	var fields map[string]json.RawMessage
	if err := json.Unmarshal(raw, &fields); err != nil {
		return err
	}
	var having []Member
	for _, member := range members {
		if member.Kind == Object && has(fields, member) {
			having = append(having, member)
		}
	}
	if len(having) == 1 {
		return readInto(raw, having[0])
	}
	var stating []Member
	for _, member := range having {
		if states(fields, member) {
			stating = append(stating, member)
		}
	}
	switch len(stating) {
	case 1:
		return readInto(raw, stating[0])
	case 0:
		return fmt.Errorf("%s is none of the oneOf's members", raw)
	default:
		return fmt.Errorf("%s is more than one of the oneOf's members", raw)
	}
}

func has(fields map[string]json.RawMessage, member Member) bool {
	for _, name := range member.Required {
		if _, ok := fields[name]; !ok {
			return false
		}
	}
	for name, value := range member.Fixed {
		if found, ok := fields[name]; ok && !sameJSON(found, []byte(value)) {
			return false
		}
	}
	return true
}

func states(fields map[string]json.RawMessage, member Member) bool {
	for name := range fields {
		if !slices.Contains(member.Stated, name) {
			return false
		}
	}
	return true
}

func readInto(raw []byte, member Member) error {
	if member.Constant != "" && !sameJSON(raw, []byte(member.Constant)) {
		return fmt.Errorf("%s is not %s", strings.TrimSpace(string(raw)), member.Constant)
	}
	return Strict(raw, member.Into)
}

// sameJSON is whether a and b are the same JSON value.
func sameJSON(a, b []byte) bool {
	var x, y any
	if json.Unmarshal(a, &x) != nil || json.Unmarshal(b, &y) != nil {
		return false
	}
	return reflect.DeepEqual(x, y)
}
