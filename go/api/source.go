package api

import (
	"bytes"
	"io"
)

// ByteSourceOf is b as produced bytes: each opening reads b from its first
// byte, and its length is b's.
func ByteSourceOf(b []byte) ProducedBytes {
	return ProducedBytes{
		Open:   func() (io.ReadCloser, error) { return io.NopCloser(bytes.NewReader(b)), nil },
		Length: new(int64(len(b))),
	}
}
