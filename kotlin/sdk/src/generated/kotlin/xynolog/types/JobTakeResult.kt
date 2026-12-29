// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The reply to a `job:take`. */
@Generated
@Serializable
public data class JobTakeResult(
    public val response: JobTakeReply,
) {
    /** How Java makes a `JobTakeResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val response: JobTakeReply,
    ) {
        public fun build(): JobTakeResult = JobTakeResult(response = response)
    }

    public companion object {
        /** A builder of a `JobTakeResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(response: JobTakeReply): Builder = Builder(response)
    }
}
