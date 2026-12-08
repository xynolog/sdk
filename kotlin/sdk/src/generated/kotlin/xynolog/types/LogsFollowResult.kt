// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A follow whose every source ended on its own. A follow the client cancels is answered with control.cancelled. */
@Generated
@Serializable
public data class LogsFollowResult(
    /** The roles whose containers were followed. */
    public val services: kotlin.collections.List<ServiceRole>,
) {
    /** How Java makes a `LogsFollowResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val services: kotlin.collections.List<ServiceRole>,
    ) {
        public fun build(): LogsFollowResult = LogsFollowResult(services = services)
    }

    public companion object {
        /** A builder of a `LogsFollowResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(services: kotlin.collections.List<ServiceRole>): Builder = Builder(services)
    }
}
