// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A `job:failed` to append. */
@Generated
@Serializable
public data class FailedJobAppend(
    @EncodeDefault
    public val type: FailedJobAppendType = FailedJobAppendType.JobFailed,
    public val payload: JobFailedPayload,
) : JobAppendEvent {
    /** How Java makes a `FailedJobAppend`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val payload: JobFailedPayload,
    ) {
        public fun build(): FailedJobAppend = FailedJobAppend(payload = payload)
    }

    public companion object {
        /** A builder of a `FailedJobAppend` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(payload: JobFailedPayload): Builder = Builder(payload)
    }
}
