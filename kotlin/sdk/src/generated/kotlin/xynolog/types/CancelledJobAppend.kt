// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A `job:cancelled` to append. */
@Generated
@Serializable
public data class CancelledJobAppend(
    @EncodeDefault
    public val type: CancelledJobAppendType = CancelledJobAppendType.JobCancelled,
    public val payload: JobCancelledPayload,
) : JobAppendEvent {
    /** How Java makes a `CancelledJobAppend`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val payload: JobCancelledPayload,
    ) {
        public fun build(): CancelledJobAppend = CancelledJobAppend(payload = payload)
    }

    public companion object {
        /** A builder of a `CancelledJobAppend` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(payload: JobCancelledPayload): Builder = Builder(payload)
    }
}
