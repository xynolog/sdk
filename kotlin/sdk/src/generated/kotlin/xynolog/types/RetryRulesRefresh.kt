// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Exchanging a refresh token at its issuer, asked about the issuer's answer. */
@Generated
@Serializable
public data class RetryRulesRefresh(
    /** The statuses the rule retries, in ascending order. */
    public val statuses: kotlin.collections.List<HttpStatus>,
    /** Every status at or above this one is retried too. It is above every status of `statuses`. */
    @get:JvmExposeBoxed
    public val statusFrom: HttpStatus,
    /** Whether the exchange is retried when the issuer gave no answer at all. */
    public val noResponse: Boolean,
) {
    /** How Java makes a `RetryRulesRefresh`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val statuses: kotlin.collections.List<HttpStatus>,
        private val statusFrom: HttpStatus,
        private val noResponse: Boolean,
    ) {
        public fun build(): RetryRulesRefresh = RetryRulesRefresh(statuses = statuses, statusFrom = statusFrom, noResponse = noResponse)
    }

    public companion object {
        /** A builder of a `RetryRulesRefresh` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(statuses: kotlin.collections.List<HttpStatus>, statusFrom: HttpStatus, noResponse: Boolean): Builder = Builder(statuses, statusFrom, noResponse)
    }
}
