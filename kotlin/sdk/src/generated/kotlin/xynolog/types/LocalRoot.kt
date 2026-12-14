// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.KbDid

/** A local root: a clone of a knowledge base on this machine, registered, with a stack recorded, or both. */
@Generated
@Serializable
public data class LocalRoot(
    /** Its stack runs on this machine. */
    @EncodeDefault
    public val placement: LocalRootPlacement = LocalRootPlacement.Local,
    /** The clone's path. */
    public val path: String,
    /** Whether the directory exists. A registered root whose directory is gone is kept, and says so. */
    public val present: Boolean,
    /** How the control server's own directory selects it, when it does — standing in it (cwd), or XYNOLOG_ROOT. */
    public val current: LocalRootCurrent? = null,
    /** Whether the registry (roots.json) records it. */
    public val registered: Boolean,
    /** Whether a stack of it is recorded on this machine, whether or not any of its containers run. status.snapshot says whether it runs. */
    public val recorded: Boolean,
    /** When a command last used it, in RFC 3339, as the registry records it. */
    public val lastUsed: String? = null,
    /** The KB's did:web identifier, from its committed .xynolog/config.yaml — "did:web:" + its site.domain, verbatim. REQUIRED: a KB that declares no domain has no identity to publish, and the launcher refuses to start it rather than inventing or defaulting one. NOT unique within a document: a did names the knowledge base, not a running copy of it, so a local clone and a codespace of the same repo legitimately share one and both are published. host:port is the unique field (at most one entry per address), so consumers look up by ADDRESS and use the did to VERIFY that the copy they reached is the KB they meant — an address alone cannot say which KB is which, and an identity alone cannot say which copy. */
    @get:JvmExposeBoxed
    public val did: KbDid? = null,
    /** Human-readable site name from the KB's .xynolog/config.yaml (site.siteName), for display */
    public val siteName: String? = null,
    /** Why its identity could not be read from its clone, when it could not. */
    public val identityError: String? = null,
    /** The Inference document a start of it runs, as the registry records it. */
    public val config: String? = null,
    /** When its directory is present: the Inference documents its clone has, as start --config names them. */
    public val configs: kotlin.collections.List<String>? = null,
) : Root {
    /** How Java makes a `LocalRoot`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val path: String,
        private val present: Boolean,
        private val registered: Boolean,
        private val recorded: Boolean,
    ) {
        private var current: LocalRootCurrent? = null
        private var lastUsed: String? = null
        private var did: KbDid? = null
        private var siteName: String? = null
        private var identityError: String? = null
        private var config: String? = null
        private var configs: kotlin.collections.List<String>? = null

        public fun current(current: LocalRootCurrent?): Builder = apply { this.current = current }
        public fun lastUsed(lastUsed: String?): Builder = apply { this.lastUsed = lastUsed }

        @JvmExposeBoxed
        public fun did(did: KbDid?): Builder = apply { this.did = did }

        public fun siteName(siteName: String?): Builder = apply { this.siteName = siteName }
        public fun identityError(identityError: String?): Builder = apply { this.identityError = identityError }
        public fun config(config: String?): Builder = apply { this.config = config }
        public fun configs(configs: kotlin.collections.List<String>?): Builder = apply { this.configs = configs }

        public fun build(): LocalRoot = LocalRoot(path = path, present = present, current = current, registered = registered, recorded = recorded, lastUsed = lastUsed, did = did, siteName = siteName, identityError = identityError, config = config, configs = configs)
    }

    public companion object {
        /** A builder of a `LocalRoot` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(path: String, present: Boolean, registered: Boolean, recorded: Boolean): Builder = Builder(path, present, registered, recorded)
    }
}
