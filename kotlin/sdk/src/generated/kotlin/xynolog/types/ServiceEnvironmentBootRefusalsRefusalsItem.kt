// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class ServiceEnvironmentBootRefusalsRefusalsItem(
    /** The situation's name. */
    public val name: String,
    /** When it is written, and what fills each `{name}` of its text. */
    public val situation: String,
    /** Its text. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies. */
    public val refusal: String,
) {
    /** How Java makes a `ServiceEnvironmentBootRefusalsRefusalsItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val situation: String,
        private val refusal: String,
    ) {
        public fun build(): ServiceEnvironmentBootRefusalsRefusalsItem = ServiceEnvironmentBootRefusalsRefusalsItem(name = name, situation = situation, refusal = refusal)
    }

    public companion object {
        /** A builder of a `ServiceEnvironmentBootRefusalsRefusalsItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, situation: String, refusal: String): Builder = Builder(name, situation, refusal)
    }
}
