package xynolog_test

// The bus code a peer's wire code becomes, held to errors/codes.json, read
// through protocoldata. That each vocabulary's constants are the table's
// codes, and the code an HTTP status becomes, are the drift gate's: codegen
// writes api/errorcodes_gen.go from the table, and make check-generated holds
// it to that.

import (
	"strings"
	"testing"

	"github.com/xynolog/sdk/go/api"
	"github.com/xynolog/sdk/go/internal/protocolroot"
	"github.com/xynolog/sdk/go/protocoldata"
)

func TestAWireCodeBecomesTheBusCodeThatRestatesIt(t *testing.T) {
	table := protocoldata.LoadErrorsCodes(protocolroot.Root).BusRequest
	if len(table.Codes) == 0 {
		t.Fatal("the table states no bus codes: this test would pass for the wrong reason")
	}
	unrecognized := api.BusRequestErrorCode(table.UnrecognizedFailure)
	for _, entry := range table.Codes {
		code := api.BusRequestErrorCode(entry.Code)
		wire, restates := code.Wire()
		if entry.Wire == nil {
			if restates {
				t.Errorf("%q restates the wire code %q; the table says it restates none", code, wire)
			}
			continue
		}
		if !restates || wire != *entry.Wire {
			t.Errorf("%q restates %q (%v); the table says %q", code, wire, restates, *entry.Wire)
		}
		if got := api.BusRequestErrorCodeOfWire(entry.Wire); got != code {
			t.Errorf("the wire code %q becomes %q; the table says %q", *entry.Wire, got, code)
		}
	}
	if got := api.BusRequestErrorCodeOfWire(nil); got != unrecognized {
		t.Errorf("a failure that states no code becomes %q; the table says %q", got, unrecognized)
	}
}

// A failure is read with no code CommandErrorCode does not name: its reader
// leaves one the required table does not recognize out
// (replies_test.go's rejection in its own words). Given one, the mapping says
// the table and CommandError disagree, and becomes no code.
func TestACodeCommandErrorCodeDoesNotNameBecomesNoBusCode(t *testing.T) {
	unknown := api.CommandErrorCode("a-code-no-table-names")
	// What the mapping gives, or what it panics with.
	said := func() (said any) {
		defer func() {
			if refused := recover(); refused != nil {
				said = refused
			}
		}()
		return api.BusRequestErrorCodeOfWire(&unknown)
	}()
	if message, ok := said.(string); !ok || !strings.Contains(message, `"a-code-no-table-names" is none of CommandErrorCode's`) {
		t.Errorf("a code CommandErrorCode does not name is mapped to %v", said)
	}
}
