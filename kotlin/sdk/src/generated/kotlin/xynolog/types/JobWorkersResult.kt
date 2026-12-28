// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The reply to `job:workers-requested`: each account that has said what it takes. */
@Generated
@Serializable
public data class JobWorkersResult(
    public val response: JobWorkersResultResponse,
) {
    /** How Java makes a `JobWorkersResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val response: JobWorkersResultResponse,
    ) {
        public fun build(): JobWorkersResult = JobWorkersResult(response = response)
    }

    public companion object {
        /** A builder of a `JobWorkersResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(response: JobWorkersResultResponse): Builder = Builder(response)
    }
}
