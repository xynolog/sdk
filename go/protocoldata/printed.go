package protocoldata

import (
	"bytes"
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"reflect"
	"slices"
	"strings"

	"github.com/xynolog/sdk/go/internal/protocoltable"
)

// load is the file at path, from Protocol's root, of the printed tree laid
// at root, read strictly. A file that is not there, or that does not read as
// a T, is a tree not laid as the generator's model of it says, which no test
// can go on from.
func load[T any](root, path string) T {
	text, err := os.ReadFile(filepath.Join(root, filepath.FromSlash(path)))
	if err != nil {
		panic(fmt.Sprintf("Protocol's printed tree: %v", err))
	}
	var item T
	if err := protocoltable.Strict(text, &item); err != nil {
		panic(fmt.Sprintf("%s does not read as %T: %v", path, item, err))
	}
	return item
}

// loadNamed is the file files names by name, loaded as load loads one: a
// schema, by its $id.
func loadNamed[T any](root string, files map[string]string, name string) T {
	path, ok := files[name]
	if !ok {
		panic(fmt.Sprintf("Protocol's printed tree has no file of %q", name))
	}
	return load[T](root, path)
}

// untyped is loader with its result as any, for a list of loaders of several
// types.
func untyped[T any](loader func(root string) T) func(root string) any {
	return func(root string) any { return loader(root) }
}

// kind is the kind of a JSON value, as Protocol's decoder tells the members
// of a oneOf apart by it: a number is a kindInt where it is written with no
// fraction and no exponent.
type kind int

// The kinds of a JSON value.
const (
	kindNull kind = iota
	kindBool
	kindInt
	kindNumber
	kindString
	kindArray
	kindObject
)

// kindOf is raw's kind.
func kindOf(raw []byte) kind {
	text := bytes.TrimLeft(raw, " \t\r\n")
	if len(text) == 0 {
		return kindNull
	}
	switch text[0] {
	case 'n':
		return kindNull
	case 't', 'f':
		return kindBool
	case '"':
		return kindString
	case '[':
		return kindArray
	case '{':
		return kindObject
	}
	if bytes.ContainsAny(text, ".eE") {
		return kindNumber
	}
	return kindInt
}

// member is one member of a oneOf as Protocol's model states it: the kind of
// value it is, and of an object the members it requires, those it states
// and those it fixes, each to a value written as JSON; or, of a member that
// is one value, that value written as JSON (constant). into is a pointer to
// the field the member is read into.
type member struct {
	kind     kind
	required []string
	stated   []string
	fixed    map[string]string
	constant string
	into     any
}

// oneOf reads raw into the one of members it is, as Protocol's decoder reads
// a oneOf: an object, into the one member each of whose required members it
// has and whose fixed members it states, where it states them, as fixed,
// and, where several are, the one that states each member it has; a value of
// another kind, into the member of its kind. Each is read strictly.
func oneOf(raw []byte, members []member) error {
	held := kindOf(raw)
	if held != kindObject {
		for _, m := range members {
			if m.kind == held {
				return readInto(raw, m)
			}
		}
		return fmt.Errorf("%s is none of the oneOf's members", raw)
	}
	var fields map[string]json.RawMessage
	if err := json.Unmarshal(raw, &fields); err != nil {
		return err
	}
	var having []member
	for _, m := range members {
		if m.kind == kindObject && has(fields, m) {
			having = append(having, m)
		}
	}
	if len(having) == 1 {
		return readInto(raw, having[0])
	}
	var stating []member
	for _, m := range having {
		if states(fields, m) {
			stating = append(stating, m)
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

func has(fields map[string]json.RawMessage, m member) bool {
	for _, name := range m.required {
		if _, ok := fields[name]; !ok {
			return false
		}
	}
	for name, value := range m.fixed {
		if found, ok := fields[name]; ok && !sameJSON(found, []byte(value)) {
			return false
		}
	}
	return true
}

func states(fields map[string]json.RawMessage, m member) bool {
	for name := range fields {
		if !slices.Contains(m.stated, name) {
			return false
		}
	}
	return true
}

func readInto(raw []byte, m member) error {
	if m.constant != "" && !sameJSON(raw, []byte(m.constant)) {
		return fmt.Errorf("%s is not %s", strings.TrimSpace(string(raw)), m.constant)
	}
	return protocoltable.Strict(raw, m.into)
}

// sameJSON is whether a and b are the same JSON value.
func sameJSON(a, b []byte) bool {
	var x, y any
	if json.Unmarshal(a, &x) != nil || json.Unmarshal(b, &y) != nil {
		return false
	}
	return reflect.DeepEqual(x, y)
}
