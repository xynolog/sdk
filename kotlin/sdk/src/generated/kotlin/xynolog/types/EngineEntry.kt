// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One of the knowledge base's engines: a provider and a model its Inference document names. An engine is not a principal: whoever takes a job does it, under their own account, and names on each write the engine they used, if any. Who takes which jobs, and with what engine, the dispatcher says (`job:workers-requested`). */
@Generated
@Serializable
public data class EngineEntry(
    public val engine: Engine,
) {
    /** How Java makes a `EngineEntry`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val engine: Engine,
    ) {
        public fun build(): EngineEntry = EngineEntry(engine = engine)
    }

    public companion object {
        /** A builder of a `EngineEntry` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(engine: Engine): Builder = Builder(engine)
    }
}
