package api

import (
	"encoding/base64"
	"encoding/json"
)

// MarshalJSON writes b as protocol/specs/src/json/binary-cases.json states: the
// standard base64 of its bytes, padded. No bytes are the empty text, nil among
// them, which Go's own writing of a []byte makes null.
func (b Binary) MarshalJSON() ([]byte, error) {
	return json.Marshal(base64.StdEncoding.EncodeToString(b))
}
