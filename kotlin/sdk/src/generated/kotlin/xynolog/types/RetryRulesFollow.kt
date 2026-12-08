// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A job's follower's ask for the job's status (`job:status-requested`), asked about the code the ask failed with (contract/JOBS.md § Following a job). */
@Generated
@Serializable
public data class RetryRulesFollow(
    /** The codes an ask is asked again at, in the order definitions/tables/errors/codes.ml states them, its vocabularies in order. Any other ends the follower with that code. */
    public val codes: kotlin.collections.List<xynolog.errors.RequestFailureCode>,
) {
    /** How Java makes a `RetryRulesFollow`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val codes: kotlin.collections.List<xynolog.errors.RequestFailureCode>,
    ) {
        public fun build(): RetryRulesFollow = RetryRulesFollow(codes = codes)
    }

    public companion object {
        /** A builder of a `RetryRulesFollow` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(codes: kotlin.collections.List<xynolog.errors.RequestFailureCode>): Builder = Builder(codes)
    }
}
