// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** runtime.start's result: the runtime, which answers. A runtime that answered already is answered at once. */
@Generated
@Serializable
public data class RuntimeStartResult(
    public val runtime: Runtime,
) {
    /** How Java makes a `RuntimeStartResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val runtime: Runtime,
    ) {
        public fun build(): RuntimeStartResult = RuntimeStartResult(runtime = runtime)
    }

    public companion object {
        /** A builder of a `RuntimeStartResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(runtime: Runtime): Builder = Builder(runtime)
    }
}
