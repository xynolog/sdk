// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Let a worker somebody else runs in to one local knowledge base's launcher-managed Keycloak realm, by the public half of its key. */
@Generated
@Serializable
public data class IdentityWorkersGrantParams(
    /** The version of the control API the request is written to. */
    public val apiVersion: ApiVersion,
    public val target: LocalTarget,
    /** What the worker is called at this knowledge base. A name this machine's own worker has there is refused. */
    @get:JvmExposeBoxed
    public val name: WorkerName,
    /** The public half of the worker's key, as xynolog worker key prints it on the machine that runs the worker: a JWK Set of one RSA key, or its PEM. A private key is refused, and nothing is registered. */
    public val key: String,
) {
    /** How Java makes a `IdentityWorkersGrantParams`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val apiVersion: ApiVersion,
        private val target: LocalTarget,
        private val name: WorkerName,
        private val key: String,
    ) {
        public fun build(): IdentityWorkersGrantParams = IdentityWorkersGrantParams(apiVersion = apiVersion, target = target, name = name, key = key)
    }

    public companion object {
        /** A builder of a `IdentityWorkersGrantParams` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(apiVersion: ApiVersion, target: LocalTarget, name: WorkerName, key: String): Builder = Builder(apiVersion, target, name, key)
    }
}
