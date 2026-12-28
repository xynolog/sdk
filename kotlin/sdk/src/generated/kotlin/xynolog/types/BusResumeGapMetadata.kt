// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Where the gap stands in the resource's record. Stated with `no-last-event-id`, and with no other reason. */
@Generated
@Serializable
public data class BusResumeGapMetadata(
    /** The gap stands for every event up to this one, and those after it follow on the stream. The message's id carries it (PersistedEventId), so it is sent back as the scope's `lastEventId`. 0 when the gap stands before the first event. */
    public val sequenceNumber: Long,
) {
    /** How Java makes a `BusResumeGapMetadata`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val sequenceNumber: Long,
    ) {
        public fun build(): BusResumeGapMetadata = BusResumeGapMetadata(sequenceNumber = sequenceNumber)
    }

    public companion object {
        /** A builder of a `BusResumeGapMetadata` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(sequenceNumber: Long): Builder = Builder(sequenceNumber)
    }
}
