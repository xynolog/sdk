// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** runtime.start's params: what xynolog runtime start takes. */
@Generated
@Serializable
public data class RuntimeStartParams(
    /** The version of the control API the request is written to. */
    public val apiVersion: ApiVersion,
    /** The container runtime to start. */
    public val runtime: Runtime,
) {
    /** How Java makes a `RuntimeStartParams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val apiVersion: ApiVersion,
        private val runtime: Runtime,
    ) {
        public fun build(): RuntimeStartParams = RuntimeStartParams(apiVersion = apiVersion, runtime = runtime)
    }

    public companion object {
        /** A builder of a `RuntimeStartParams` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(apiVersion: ApiVersion, runtime: Runtime): Builder = Builder(apiVersion, runtime)
    }
}
