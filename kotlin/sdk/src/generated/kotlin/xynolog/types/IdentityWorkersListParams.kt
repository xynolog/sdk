// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** List the workers other people run that one local knowledge base's launcher-managed Keycloak realm lets in. */
@Generated
@Serializable
public data class IdentityWorkersListParams(
    /** The version of the control API the request is written to. */
    public val apiVersion: ApiVersion,
    public val target: LocalTarget,
) {
    /** How Java makes a `IdentityWorkersListParams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val apiVersion: ApiVersion,
        private val target: LocalTarget,
    ) {
        public fun build(): IdentityWorkersListParams = IdentityWorkersListParams(apiVersion = apiVersion, target = target)
    }

    public companion object {
        /** A builder of a `IdentityWorkersListParams` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(apiVersion: ApiVersion, target: LocalTarget): Builder = Builder(apiVersion, target)
    }
}
