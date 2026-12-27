module github.com/xynolog/sdk/go

// The oldest Go that builds the module, for a program that requires it.
// The toolchain line below is the Go this repository builds and tests with,
// and a requiring program ignores it.
go 1.27.0

// Pinned to the patch, not the minor: `go 1.27` alone lets CI resolve to
// whatever 1.27.x it happens to have, and a stdlib vulnerability fixed in a later patch
// then fails govulncheck on a compiler nobody chose. actions/setup-go reads
// this line from go-version-file, so the scan and the build agree on one
// compiler.
toolchain go1.27.5

require (
	github.com/google/uuid v1.6.0
	github.com/xynolog/sdk/go/protocoldata v0.0.0-20261226235145-be0856b387bc
	go.opentelemetry.io/otel v1.48.0
	go.opentelemetry.io/otel/metric v1.48.0
	go.opentelemetry.io/otel/trace v1.48.0
	golang.org/x/text v0.45.0
)

require (
	github.com/cespare/xxhash/v2 v2.3.0 // indirect
	github.com/go-logr/logr v1.4.4 // indirect
	github.com/go-logr/stdr v1.2.2 // indirect
	go.opentelemetry.io/auto/sdk v1.2.2 // indirect
	go.opentelemetry.io/otel/log v1.48.0 // indirect
)

// This module's tests read Protocol's printed tree through the module beside
// it, which no package of this one imports. The version required above, a
// commit's, is for a program that requires this module: its go mod tidy
// fetches what these tests import. An old commit does, until the clean room
// (scripts/clean-room.sh) fails on it.
replace github.com/xynolog/sdk/go/protocoldata => ./protocoldata
