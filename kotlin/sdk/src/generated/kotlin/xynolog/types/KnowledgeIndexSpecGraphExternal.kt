// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A graph store somebody else runs. */
@Generated
@Serializable
public data class KnowledgeIndexSpecGraphExternal(
    @get:JvmExposeBoxed
    public val uri: Neo4jUri,
    public val password: SecretRef,
) {
    /** How Java makes a `KnowledgeIndexSpecGraphExternal`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val uri: Neo4jUri,
        private val password: SecretRef,
    ) {
        public fun build(): KnowledgeIndexSpecGraphExternal = KnowledgeIndexSpecGraphExternal(uri = uri, password = password)
    }

    public companion object {
        /** A builder of a `KnowledgeIndexSpecGraphExternal` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(uri: Neo4jUri, password: SecretRef): Builder = Builder(uri, password)
    }
}
