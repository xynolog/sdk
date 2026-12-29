// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class JobWorkersResultResponse(
    public val accounts: kotlin.collections.List<JobWorkersOfAccount>,
) {
    /** How Java makes a `JobWorkersResultResponse`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val accounts: kotlin.collections.List<JobWorkersOfAccount>,
    ) {
        public fun build(): JobWorkersResultResponse = JobWorkersResultResponse(accounts = accounts)
    }

    public companion object {
        /** A builder of a `JobWorkersResultResponse` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(accounts: kotlin.collections.List<JobWorkersOfAccount>): Builder = Builder(accounts)
    }
}
