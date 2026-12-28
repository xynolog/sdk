// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The account of a worker somebody else runs, in a knowledge base's launcher-managed identity realm. Its key is never included. */
@Generated
@Serializable
public data class IdentityWorker(
    @get:JvmExposeBoxed
    public val name: WorkerName,
    /** The identity the account acts under in Xynolog. */
    public val identity: String,
    /** Whether the identity provider currently allows this account to sign in. */
    public val enabled: Boolean,
) {
    /** How Java makes a `IdentityWorker`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: WorkerName,
        private val identity: String,
        private val enabled: Boolean,
    ) {
        public fun build(): IdentityWorker = IdentityWorker(name = name, identity = identity, enabled = enabled)
    }

    public companion object {
        /** A builder of a `IdentityWorker` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(name: WorkerName, identity: String, enabled: Boolean): Builder = Builder(name, identity, enabled)
    }
}
