// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A boot pass or a bus request, asked about a response's status. */
@Generated
@Serializable
public data class RetryRulesBoot(
    /** The statuses the rule retries, in ascending order. */
    public val statuses: kotlin.collections.List<HttpStatus>,
) {
    /** How Java makes a `RetryRulesBoot`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val statuses: kotlin.collections.List<HttpStatus>,
    ) {
        public fun build(): RetryRulesBoot = RetryRulesBoot(statuses = statuses)
    }

    public companion object {
        /** A builder of a `RetryRulesBoot` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(statuses: kotlin.collections.List<HttpStatus>): Builder = Builder(statuses)
    }
}
