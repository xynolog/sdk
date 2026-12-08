// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** An HTTP client's request, asked about a response's status, the request's method, and whether it carries an `Idempotency-Key`. It is retried at one of `statuses` when it carries a key or its method is one of `idempotentMethods`, and at no other status. */
@Generated
@Serializable
public data class RetryRulesTransport(
    /** The statuses the rule retries, in ascending order. */
    public val statuses: kotlin.collections.List<HttpStatus>,
    /** The methods a repeat of which cannot cause a second effect (RFC 9110 § 9.2.2), in capitals. A request's method is read in any case. */
    public val idempotentMethods: kotlin.collections.List<String>,
) {
    /** How Java makes a `RetryRulesTransport`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val statuses: kotlin.collections.List<HttpStatus>,
        private val idempotentMethods: kotlin.collections.List<String>,
    ) {
        public fun build(): RetryRulesTransport = RetryRulesTransport(statuses = statuses, idempotentMethods = idempotentMethods)
    }

    public companion object {
        /** A builder of a `RetryRulesTransport` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(statuses: kotlin.collections.List<HttpStatus>, idempotentMethods: kotlin.collections.List<String>): Builder = Builder(statuses, idempotentMethods)
    }
}
