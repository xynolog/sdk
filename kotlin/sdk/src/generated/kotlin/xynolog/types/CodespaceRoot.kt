// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.identifiers.KbDid

/** A codespace root: a codespace stack recorded on this machine. */
@Serializable
public data class CodespaceRoot(
    /** Its stack runs in a GitHub codespace whose knowledge base is forwarded here. */
    @EncodeDefault
    public val placement: CodespaceRootPlacement = CodespaceRootPlacement.Codespace,
    /** owner/name GitHub slug — present for codespace placements, where the repo is the stack's identity */
    public val repo: String,
    /** The codespace's name. */
    public val codespace: String,
    /** Whether the registry (roots.json) records it. */
    public val registered: Boolean,
    /** Whether a stack of it is recorded on this machine. */
    public val running: Boolean,
    /** The KB's did:web identifier, from its committed .xynolog/config.yaml — "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no domain has no identity to publish, and the launcher refuses to start it rather than inventing or defaulting one. NOT unique within a document: a did names the knowledge base, not a running copy of it, so a local clone and a codespace of the same repo legitimately share one and both are published. host:port is the unique field (at most one entry per address), so consumers look up by ADDRESS and use the did to VERIFY that the copy they reached is the KB they meant — an address alone cannot say which KB is which, and an identity alone cannot say which copy. */
    @get:JvmExposeBoxed
    public val did: KbDid? = null,
    /** Human-readable site name from the KB's .xynolog/config.yaml (site.siteName), for display */
    public val siteName: String? = null,
    /** GitHub's word for the codespace's state (Available, Shutdown), when gh answered. */
    public val codespaceState: String? = null,
    /** The port on this machine its knowledge base is forwarded to, when one is recorded. */
    public val forwardPort: Long? = null,
    /** Whether the recorded forward is alive. */
    public val forwarded: Boolean? = null,
    /** Whether its knowledge base answers through the forward. */
    public val reachable: Boolean? = null,
) : Root {
    /** How Java makes a `CodespaceRoot`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val repo: String,
        private val codespace: String,
        private val registered: Boolean,
        private val running: Boolean,
    ) {
        private var did: KbDid? = null
        private var siteName: String? = null
        private var codespaceState: String? = null
        private var forwardPort: Long? = null
        private var forwarded: Boolean? = null
        private var reachable: Boolean? = null

        @JvmExposeBoxed
        public fun did(did: KbDid?): Builder = apply { this.did = did }

        public fun siteName(siteName: String?): Builder = apply { this.siteName = siteName }
        public fun codespaceState(codespaceState: String?): Builder = apply { this.codespaceState = codespaceState }
        public fun forwardPort(forwardPort: Long?): Builder = apply { this.forwardPort = forwardPort }
        public fun forwarded(forwarded: Boolean?): Builder = apply { this.forwarded = forwarded }
        public fun reachable(reachable: Boolean?): Builder = apply { this.reachable = reachable }

        public fun build(): CodespaceRoot = CodespaceRoot(repo = repo, codespace = codespace, registered = registered, running = running, did = did, siteName = siteName, codespaceState = codespaceState, forwardPort = forwardPort, forwarded = forwarded, reachable = reachable)
    }

    public companion object {
        /** A builder of a `CodespaceRoot` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(repo: String, codespace: String, registered: Boolean, running: Boolean): Builder = Builder(repo, codespace, registered, running)
    }
}
