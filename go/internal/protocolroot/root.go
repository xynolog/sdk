// Package protocolroot names, once for every test of the module, where
// Protocol's printed tree is laid: this repository's protocol checkout,
// which scripts/print-protocol.sh lays the tree over before a test runs.
// Each test hands it to package protocoldata's loaders.
package protocolroot

import (
	"path/filepath"
	"runtime"
)

// Root is the protocol checkout, found from this file's own place in the
// repository, go/internal/protocolroot: a test runs in its package's
// directory, and the packages are at several depths.
var Root = func() string {
	_, file, _, ok := runtime.Caller(0)
	if !ok {
		panic("protocolroot: the runtime names no source of this file")
	}
	return filepath.Join(filepath.Dir(file), "..", "..", "..", "protocol")
}()
