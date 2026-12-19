// Code generated from protocol/specs/src/client/fault-words.json; DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/fault_words/go.ml)

package api

// String is what every SDK says of the fault, in the words of
// protocol/specs/src/client/fault-words.json.
func (f Fault) String() string {
	switch f.Reason {
	case FrameRefusalReasonLacks:
		return "it has no `" + f.Member + "`"
	default:
		if f.Member == "" {
			return "it is malformed"
		}
		return "its `" + f.Member + "` is malformed"
	}
}
