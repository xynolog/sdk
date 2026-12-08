// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** auth.logout's params. */
@Generated
@Serializable
public data class AuthLogoutParams(
    /** The version of the control API the request is written to. */
    public val apiVersion: ApiVersion,
    /** Which knowledge base's stack. Absent: the one the command line chooses, standing where the control server was started. */
    public val target: Target? = null,
    /** Keep to the local stacks, as --runtime does. */
    public val runtime: Runtime? = null,
) {
    /** How Java makes a `AuthLogoutParams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val apiVersion: ApiVersion,
    ) {
        private var target: Target? = null
        private var runtime: Runtime? = null

        public fun target(target: Target?): Builder = apply { this.target = target }
        public fun runtime(runtime: Runtime?): Builder = apply { this.runtime = runtime }

        public fun build(): AuthLogoutParams = AuthLogoutParams(apiVersion = apiVersion, target = target, runtime = runtime)
    }

    public companion object {
        /** A builder of a `AuthLogoutParams` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(apiVersion: ApiVersion): Builder = Builder(apiVersion)
    }
}
