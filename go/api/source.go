package api

import (
	"bytes"
	"io"
)

// BytesSource is b as a ByteSource: each opening reads b from its first
// byte, and its length is b's.
func BytesSource(b []byte) ByteSource {
	return ByteSource{
		Open:   func() (io.ReadCloser, error) { return io.NopCloser(bytes.NewReader(b)), nil },
		Length: new(int64(len(b))),
	}
}
