// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class WorkerMessagesFactoryItem(
    /** The situation's name. */
    public val name: String,
    /** When it is written, and what fills each `{name}` of its text. */
    public val situation: String,
    /** The refusal. A `{name}` in it is filled with what the row's `situation` names, and nothing else in it varies. */
    public val refused: String,
) {
    /** How Java makes a `WorkerMessagesFactoryItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val situation: String,
        private val refused: String,
    ) {
        public fun build(): WorkerMessagesFactoryItem = WorkerMessagesFactoryItem(name = name, situation = situation, refused = refused)
    }

    public companion object {
        /** A builder of a `WorkerMessagesFactoryItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, situation: String, refused: String): Builder = Builder(name, situation, refused)
    }
}
