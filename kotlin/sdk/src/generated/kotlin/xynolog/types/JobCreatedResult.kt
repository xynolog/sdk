// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The reply to a `job:create`, or to a `job:ask`: the job, which the queue has. */
@Generated
@Serializable
public data class JobCreatedResult(
    public val response: Job,
) {
    /** How Java makes a `JobCreatedResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val response: Job,
    ) {
        public fun build(): JobCreatedResult = JobCreatedResult(response = response)
    }

    public companion object {
        /** A builder of a `JobCreatedResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(response: Job): Builder = Builder(response)
    }
}
