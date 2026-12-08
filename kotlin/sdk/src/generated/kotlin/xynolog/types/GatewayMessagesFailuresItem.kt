// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class GatewayMessagesFailuresItem(
    /** The situation's name. */
    public val name: String,
    /** Its `code`. */
    public val code: String,
    /** When the gateway answers it, and what fills each `{name}` of its texts. */
    public val situation: String,
    /** Its text. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies. */
    public val message: String,
) {
    /** How Java makes a `GatewayMessagesFailuresItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val code: String,
        private val situation: String,
        private val message: String,
    ) {
        public fun build(): GatewayMessagesFailuresItem = GatewayMessagesFailuresItem(name = name, code = code, situation = situation, message = message)
    }

    public companion object {
        /** A builder of a `GatewayMessagesFailuresItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, code: String, situation: String, message: String): Builder = Builder(name, code, situation, message)
    }
}
