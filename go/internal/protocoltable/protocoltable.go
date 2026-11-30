// Package protocoltable reads a table of protocol/specs/src that the SDK
// carries, as the generated code that holds it asks (retry_gen.go,
// servicetables/tables_gen.go).
package protocoltable

import (
	"bytes"
	"encoding/json"
	"fmt"
)

// Read is text read as a T, refusing a member T does not name: a table is
// read once, when its package is, and one that does not read as its schema's
// type is a generator's fault, not a caller's.
func Read[T any](text string) T {
	var table T
	decoder := json.NewDecoder(bytes.NewReader([]byte(text)))
	decoder.DisallowUnknownFields()
	if err := decoder.Decode(&table); err != nil {
		panic(fmt.Sprintf("a table that does not read as %T: %v", table, err))
	}
	return table
}
