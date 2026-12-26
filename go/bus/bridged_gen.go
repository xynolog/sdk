// Code generated from protocol/specs/src/bus/registry.json — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/bus/go.ml)

package bus

// BridgedBroadcasts: channels with no owning operation — job lifecycle, KB
// vocabulary changes, attention signals, SSE infrastructure. These are what a
// client subscribes to when it wants to watch a KB rather than await a reply.
var BridgedBroadcasts = []Channel{
	"job:report-progress",
	"job:complete",
	"job:fail",
	"job:conclude",
	"job:announce",
	"smelt:settled",
	"frame:entity-type-added",
	"frame:tag-schema-added",
	"yield:created",
	"yield:updated",
	"yield:cloned",
	"yield:moved",
	"beckon:focus",
	"beckon:sparkle",
	"bus:resume-gap",
	"browse:resource-open",
	"browse:resource-viewed",
	"session:joined",
	"session:left",
	"browse:click",
	"yield:turn-added",
	"mark:conversation-named",
	"conversation:run-started",
	"conversation:run-ended",
}

// ResourceScopedChannels: the channels a resource's scope carries, which a
// client holding the scope names in that scope's entry of its subscription.
// Disjoint from BridgedChannels: a channel in both would reach a client twice,
// under two ids.
var ResourceScopedChannels = []Channel{
	"mark:body-updated",
	"yield:representation-added",
	"yield:representation-removed",
	"mark:added",
	"mark:removed",
	"mark:entity-tag-added",
	"mark:entity-tag-removed",
	"mark:archived",
	"mark:unarchived",
	"job:started",
	"job:assigned",
	"job:completed",
	"job:failed",
	"job:cancelled",
}

// PersistedEventTypes: the channels of the events of the record, each named
// for the event it carries: every event the event log holds. A follower of the
// record receives each of them (protocol/contract/TRANSPORT-CONTRACT.md § What
// repairs a passing frame).
var PersistedEventTypes = []Channel{
	"yield:created",
	"yield:cloned",
	"yield:updated",
	"yield:moved",
	"yield:representation-added",
	"yield:representation-removed",
	"yield:turn-added",
	"mark:added",
	"mark:removed",
	"mark:body-updated",
	"mark:entity-tag-added",
	"mark:entity-tag-removed",
	"mark:archived",
	"mark:unarchived",
	"mark:conversation-named",
	"frame:entity-type-added",
	"frame:tag-schema-added",
	"principal:profiled",
	"job:started",
	"job:assigned",
	"job:completed",
	"job:failed",
	"job:cancelled",
	"conversation:run-started",
	"conversation:tools-called",
	"conversation:tool-returned",
	"conversation:run-ended",
}
