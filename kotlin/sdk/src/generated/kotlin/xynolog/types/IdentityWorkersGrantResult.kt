// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.KbDid

/** The account the worker was let in by, and what whoever runs it needs to have it serve this knowledge base: xynolog worker kb add takes the last three. None of it is secret. */
@Generated
@Serializable
public data class IdentityWorkersGrantResult(
    public val worker: IdentityWorker,
    /** Whether the account is new. false: the name had one, which now holds this key, and the worker is the same one in the record. */
    public val created: Boolean,
    @get:JvmExposeBoxed
    public val did: KbDid,
    /** The base URL the knowledge base's documents state for its gateway. */
    public val gateway: String,
    /** The client the worker signs in as there. */
    public val clientId: String,
) {
    /** How Java makes a `IdentityWorkersGrantResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val worker: IdentityWorker,
        private val created: Boolean,
        private val did: KbDid,
        private val gateway: String,
        private val clientId: String,
    ) {
        public fun build(): IdentityWorkersGrantResult = IdentityWorkersGrantResult(worker = worker, created = created, did = did, gateway = gateway, clientId = clientId)
    }

    public companion object {
        /** A builder of a `IdentityWorkersGrantResult` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(worker: IdentityWorker, created: Boolean, did: KbDid, gateway: String, clientId: String): Builder = Builder(worker, created, did, gateway, clientId)
    }
}
