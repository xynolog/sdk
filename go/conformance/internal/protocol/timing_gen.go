// Code generated from protocol/specs/src/client/timing.json; DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/timing/go.ml)
// The TypeScript, Python and Rust constants are generated from the same table.

package protocol

import (
	"github.com/xynolog/sdk/go"
	"github.com/xynolog/sdk/go/api"
)

// clientTimingRows is each entry of protocol/specs/src/client/timing.json
// that ClientTiming holds, by its name, read into its field.
func clientTimingRows(timing *xynolog.ClientTiming) map[string]timingRow {
	return map[string]timingRow{
		"busRequestTimeoutMs":  durationRow(&timing.BusRequestTimeout),
		"invalidationWindowMs": durationRow(&timing.InvalidationWindow),
		"jobSilenceMs":         durationRow(&timing.JobSilence),
		"jobStatusPollMs":      durationRow(&timing.JobStatusPoll),
	}
}

// transportTimingRows is each entry of protocol/specs/src/client/timing.json
// that TransportTiming holds, by its name, read into its field.
func transportTimingRows(timing *xynolog.TransportTiming) map[string]timingRow {
	return map[string]timingRow{
		"emitRetry":            budgetRow(&timing.EmitRetry),
		"httpRequestTimeoutMs": durationRow(&timing.HttpRequestTimeout),
		"streamOpenTimeoutMs":  durationRow(&timing.StreamOpenTimeout),
		"reconnectMs":          durationRow(&timing.Reconnect),
		"lingerMs":             durationRow(&timing.Linger),
		"seenEventIdsCount":    countRow(&timing.SeenEventIdsCount),
		"lazyRemoveMs":         durationRow(&timing.LazyRemove),
	}
}

// claimOptionsRows is each wait a worker's claims keep, by the name of its
// entry of protocol/specs/src/client/timing.json, read into the member of
// ClaimOptions that holds it.
func claimOptionsRows(options *api.ClaimOptions) map[string]timingRow {
	return map[string]timingRow{
		"jobClaimTimeoutMs":   optionRow(&options.JobClaimTimeoutMs),
		"heldJobStallMs":      optionRow(&options.HeldJobStallMs),
		"heldJobStallCheckMs": optionRow(&options.HeldJobStallCheckMs),
		"markCommitTimeoutMs": optionRow(&options.MarkCommitTimeoutMs),
		"markCommitAgainMs":   optionRow(&options.MarkCommitAgainMs),
	}
}
