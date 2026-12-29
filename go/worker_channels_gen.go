// Code generated from protocol/specs/src/client/surface.json and bus/registry.json; DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/worker_channels/go.ml)

package xynolog

import "github.com/xynolog/sdk/go/bus"

// JobClaimChannels is the replies of job:register-workers, job:claim,
// job:settle and job:status-requested, then job:announce.
var JobClaimChannels = []bus.Channel{
	"job:register-workers-ok",
	"job:register-workers-failed",
	"job:claimed",
	"job:claim-failed",
	"job:settle-ok",
	"job:settle-failed",
	"job:status-result",
	"job:status-failed",
	"job:announce",
}

// JobCommitChannels is the replies of mark:commit.
var JobCommitChannels = []bus.Channel{
	"mark:commit-ok",
	"mark:commit-failed",
}
