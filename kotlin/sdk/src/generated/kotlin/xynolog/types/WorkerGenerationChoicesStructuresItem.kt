// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class WorkerGenerationChoicesStructuresItem(
    /** What the job states. */
    public val value: String,
    /** What a client calls it, where it offers it. */
    public val label: String,
    /** What the model is asked for, in prose. */
    public val asks: String,
) {
    /** How Java makes a `WorkerGenerationChoicesStructuresItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val value: String,
        private val label: String,
        private val asks: String,
    ) {
        public fun build(): WorkerGenerationChoicesStructuresItem = WorkerGenerationChoicesStructuresItem(value = value, label = label, asks = asks)
    }

    public companion object {
        /** A builder of a `WorkerGenerationChoicesStructuresItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(value: String, label: String, asks: String): Builder = Builder(value, label, asks)
    }
}
