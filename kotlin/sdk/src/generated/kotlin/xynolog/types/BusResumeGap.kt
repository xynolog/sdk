// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** The payload of `bus:resume-gap`: the client cannot trust that it has every persisted event of a scope and must refetch what it caches for it. Either the scope's `lastEventId` could not be honoured, or its entry carried none, and events may have been recorded after the client last asked and before the stream carried the scope. Written by the gateway, never by a participant. */
@Generated
@Serializable
public data class BusResumeGap(
    /** The scope of the subscription entry it is about. */
    @get:JvmExposeBoxed
    public val scope: ResourceId,
    /** The watermark the entry carried. Absent when it carried none. */
    public val lastSeenId: String? = null,
    /** Where the gap stands in the resource's record. Stated with `no-last-event-id`, and with no other reason. */
    public val metadata: BusResumeGapMetadata? = null,
    /** `no-last-event-id`: the entry carried no watermark. `unparseable-last-event-id`: the watermark is not a PersistedEventId. `scope-mismatch`: it names another scope. `retention-exceeded`: the record no longer holds the events after it (what it still holds is replayed first). `query-error`: the record could not be read, for an entry with a watermark or with none. */
    public val reason: BusResumeGapReason,
) {
    /** How Java makes a `BusResumeGap`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val scope: ResourceId,
        private val reason: BusResumeGapReason,
    ) {
        private var lastSeenId: String? = null
        private var metadata: BusResumeGapMetadata? = null

        public fun lastSeenId(lastSeenId: String?): Builder = apply { this.lastSeenId = lastSeenId }
        public fun metadata(metadata: BusResumeGapMetadata?): Builder = apply { this.metadata = metadata }

        public fun build(): BusResumeGap = BusResumeGap(scope = scope, lastSeenId = lastSeenId, metadata = metadata, reason = reason)
    }

    public companion object {
        /** A builder of a `BusResumeGap` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(scope: ResourceId, reason: BusResumeGapReason): Builder = Builder(scope, reason)
    }
}
