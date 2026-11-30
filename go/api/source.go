package api

import (
	"bytes"
	"io"
)

// BytesSource is b as produced bytes: each opening reads b from its first
// byte, and its length is b's.
func BytesSource(b []byte) ProducedBytes {
	return ProducedBytes{
		Open:   func() (io.ReadCloser, error) { return io.NopCloser(bytes.NewReader(b)), nil },
		Length: new(int64(len(b))),
	}
}
