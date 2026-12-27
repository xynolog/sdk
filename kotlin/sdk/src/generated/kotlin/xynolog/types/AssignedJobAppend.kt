// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A `job:assigned` to append. */
@Generated
@Serializable
public data class AssignedJobAppend(
    @EncodeDefault
    public val type: AssignedJobAppendType = AssignedJobAppendType.JobAssigned,
    public val payload: JobAssignedPayload,
) : JobAppendEvent {
    /** How Java makes a `AssignedJobAppend`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val payload: JobAssignedPayload,
    ) {
        public fun build(): AssignedJobAppend = AssignedJobAppend(payload = payload)
    }

    public companion object {
        /** A builder of a `AssignedJobAppend` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(payload: JobAssignedPayload): Builder = Builder(payload)
    }
}
