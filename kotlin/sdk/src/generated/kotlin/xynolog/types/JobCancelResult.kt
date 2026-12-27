// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The reply to a `job:cancel-requested`. */
@Generated
@Serializable
public data class JobCancelResult(
    public val response: JobReply,
) {
    /** How Java makes a `JobCancelResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val response: JobReply,
    ) {
        public fun build(): JobCancelResult = JobCancelResult(response = response)
    }

    public companion object {
        /** A builder of a `JobCancelResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(response: JobReply): Builder = Builder(response)
    }
}
