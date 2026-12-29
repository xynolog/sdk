// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Take back what identity.workers.grant gave. */
@Generated
@Serializable
public data class IdentityWorkersRevokeParams(
    /** The version of the control API the request is written to. */
    public val apiVersion: ApiVersion,
    public val target: LocalTarget,
    /** The worker, as this knowledge base calls it. */
    @get:JvmExposeBoxed
    public val name: WorkerName,
) {
    /** How Java makes a `IdentityWorkersRevokeParams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val apiVersion: ApiVersion,
        private val target: LocalTarget,
        private val name: WorkerName,
    ) {
        public fun build(): IdentityWorkersRevokeParams = IdentityWorkersRevokeParams(apiVersion = apiVersion, target = target, name = name)
    }

    public companion object {
        /** A builder of a `IdentityWorkersRevokeParams` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(apiVersion: ApiVersion, target: LocalTarget, name: WorkerName): Builder = Builder(apiVersion, target, name)
    }
}
