// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class JobEventRefusedData(
    /** The channel the frame came on. */
    public val channel: String,
    /** The member at fault, named by its way from the frame. */
    public val member: String,
    /** Why it is at fault. */
    public val reason: FrameRefusalReason,
) {
    /** How Java makes a `JobEventRefusedData`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val channel: String,
        private val member: String,
        private val reason: FrameRefusalReason,
    ) {
        public fun build(): JobEventRefusedData = JobEventRefusedData(channel = channel, member = member, reason = reason)
    }

    public companion object {
        /** A builder of a `JobEventRefusedData` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(channel: String, member: String, reason: FrameRefusalReason): Builder = Builder(channel, member, reason)
    }
}
