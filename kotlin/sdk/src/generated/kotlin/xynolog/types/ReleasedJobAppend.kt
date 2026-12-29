// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A `job:released` to append. */
@Generated
@Serializable
public data class ReleasedJobAppend(
    @EncodeDefault
    public val type: ReleasedJobAppendType = ReleasedJobAppendType.JobReleased,
    public val payload: JobReleasedPayload,
) : JobAppendEvent {
    /** How Java makes a `ReleasedJobAppend`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val payload: JobReleasedPayload,
    ) {
        public fun build(): ReleasedJobAppend = ReleasedJobAppend(payload = payload)
    }

    public companion object {
        /** A builder of a `ReleasedJobAppend` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(payload: JobReleasedPayload): Builder = Builder(payload)
    }
}
