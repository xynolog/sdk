// Code generated from protocol/specs/src/client/fault-words.json; DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/fault_words/go.ml)

package api_test

import "github.com/xynolog/sdk/go/api"

// faultSaid is a fault, and what the table says of it.
type faultSaid struct {
	fault api.Fault
	said  string
}

// faultSaidRows is each kind of fault, its member the placeholder the table
// writes for one, with what the table says of it.
var faultSaidRows = []faultSaid{
	{fault: api.Fault{Member: "{member}", Reason: api.FrameRefusalReasonLacks}, said: "it has no `{member}`"},
	{fault: api.Fault{Member: "{member}", Reason: api.FrameRefusalReasonMalformed}, said: "its `{member}` is malformed"},
	{fault: api.Fault{Member: "", Reason: api.FrameRefusalReasonMalformed}, said: "it is malformed"},
}
