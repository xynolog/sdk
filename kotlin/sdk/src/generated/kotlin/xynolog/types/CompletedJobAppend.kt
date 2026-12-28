// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A `job:completed` to append. */
@Generated
@Serializable
public data class CompletedJobAppend(
    @EncodeDefault
    public val type: CompletedJobAppendType = CompletedJobAppendType.JobCompleted,
    public val payload: JobCompletedPayload,
) : JobAppendEvent {
    /** How Java makes a `CompletedJobAppend`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val payload: JobCompletedPayload,
    ) {
        public fun build(): CompletedJobAppend = CompletedJobAppend(payload = payload)
    }

    public companion object {
        /** A builder of a `CompletedJobAppend` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(payload: JobCompletedPayload): Builder = Builder(payload)
    }
}
