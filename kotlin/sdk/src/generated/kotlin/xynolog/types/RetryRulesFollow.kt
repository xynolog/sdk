// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A request its sender sends again itself, asked about the code it failed with: a job's follower's ask for the job's status (`job:status-requested`, contract/JOBS.md § Following a job), and a held job's commit (`mark:commit`, contract/WORKER-CONTRACT.md § Committing annotations). */
@Generated
@Serializable
public data class RetryRulesFollow(
    /** The codes such a request is sent again at, in the order definitions/tables/errors/codes.ml states them, its vocabularies in order. Any other ends the follower with that code. A commit is also sent again, once, after `error` (contract/WORKER-CONTRACT.md A5). */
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
