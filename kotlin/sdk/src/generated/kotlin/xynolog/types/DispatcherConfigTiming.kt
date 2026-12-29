// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The queue's clocks, in milliseconds. None of them is on how long a job is held. The launcher writes the values a deployment runs with; a test harness shrinks them. */
@Generated
@Serializable
public data class DispatcherConfigTiming(
    /** How soon the Steward asks again for what it could not read or ask for. */
    public val askAgainMs: Long,
    /** How long the broker waits, after this dispatcher stops renewing a job's lease, before redelivering its message. */
    public val ackWaitMs: Long,
    /** How long the queue keeps a job once it has ended, and a job record that does not decode after its last write. Past it no list and no status gives the job. */
    public val retentionMs: Long,
    /** How often the jobs and records past `retentionMs` are announced as let go of, and deleted, and how often the Steward looks at every resource. */
    public val retentionSweepMs: Long,
    /** The least time between two progress writes for one job. A report that comes sooner waits, in place of any that waits already, and is written when this has passed. */
    public val progressWriteIntervalMs: Long,
    /** How long the dispatcher waits at boot for the broker before it exits, so that a restart policy can retry. */
    public val bootDeadlineMs: Long,
) {
    /** How Java makes a `DispatcherConfigTiming`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val askAgainMs: Long,
        private val ackWaitMs: Long,
        private val retentionMs: Long,
        private val retentionSweepMs: Long,
        private val progressWriteIntervalMs: Long,
        private val bootDeadlineMs: Long,
    ) {
        public fun build(): DispatcherConfigTiming = DispatcherConfigTiming(askAgainMs = askAgainMs, ackWaitMs = ackWaitMs, retentionMs = retentionMs, retentionSweepMs = retentionSweepMs, progressWriteIntervalMs = progressWriteIntervalMs, bootDeadlineMs = bootDeadlineMs)
    }

    public companion object {
        /** A builder of a `DispatcherConfigTiming` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(askAgainMs: Long, ackWaitMs: Long, retentionMs: Long, retentionSweepMs: Long, progressWriteIntervalMs: Long, bootDeadlineMs: Long): Builder = Builder(askAgainMs, ackWaitMs, retentionMs, retentionSweepMs, progressWriteIntervalMs, bootDeadlineMs)
    }
}
