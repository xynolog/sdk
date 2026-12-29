// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The reply to `job:register-workers`: what the account's workers hold, whichever registration they claimed under. A job that the account took by its id is not among them. */
@Generated
@Serializable
public data class JobRegisterWorkersResult(
    public val response: JobRegisterWorkersResultResponse,
) {
    /** How Java makes a `JobRegisterWorkersResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val response: JobRegisterWorkersResultResponse,
    ) {
        public fun build(): JobRegisterWorkersResult = JobRegisterWorkersResult(response = response)
    }

    public companion object {
        /** A builder of a `JobRegisterWorkersResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(response: JobRegisterWorkersResultResponse): Builder = Builder(response)
    }
}
