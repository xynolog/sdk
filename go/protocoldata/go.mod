// The reader of Protocol's printed tree, for tests: a module of its own, so
// that the SDK's module holds none of it.
module github.com/xynolog/sdk/go/protocoldata

go 1.27.0

toolchain go1.27.5

require github.com/xynolog/sdk/go v0.0.0

// Its tests, and the SDK's, read it beside the SDK of this checkout.
replace github.com/xynolog/sdk/go => ../
