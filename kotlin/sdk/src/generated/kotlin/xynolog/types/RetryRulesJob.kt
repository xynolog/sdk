// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A job's retry budget, asked about a response's status. */
@Generated
@Serializable
public data class RetryRulesJob(
    /** The statuses the rule retries, in ascending order. */
    public val statuses: kotlin.collections.List<HttpStatus>,
    /** Every status at or above this one is retried too. It is above every status of `statuses`. */
    @get:JvmExposeBoxed
    public val statusFrom: HttpStatus,
) {
    /** How Java makes a `RetryRulesJob`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val statuses: kotlin.collections.List<HttpStatus>,
        private val statusFrom: HttpStatus,
    ) {
        public fun build(): RetryRulesJob = RetryRulesJob(statuses = statuses, statusFrom = statusFrom)
    }

    public companion object {
        /** A builder of a `RetryRulesJob` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(statuses: kotlin.collections.List<HttpStatus>, statusFrom: HttpStatus): Builder = Builder(statuses, statusFrom)
    }
}
