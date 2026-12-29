// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A `job:cancel-accepted` to append. */
@Generated
@Serializable
public data class CancelAcceptedJobAppend(
    @EncodeDefault
    public val type: CancelAcceptedJobAppendType = CancelAcceptedJobAppendType.JobCancelAccepted,
    public val payload: JobCancelAcceptedPayload,
) : JobAppendEvent {
    /** How Java makes a `CancelAcceptedJobAppend`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val payload: JobCancelAcceptedPayload,
    ) {
        public fun build(): CancelAcceptedJobAppend = CancelAcceptedJobAppend(payload = payload)
    }

    public companion object {
        /** A builder of a `CancelAcceptedJobAppend` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(payload: JobCancelAcceptedPayload): Builder = Builder(payload)
    }
}
