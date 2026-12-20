// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.KbDid

/** The Librarian's health answer (LIBRARIAN.md § Health): six members, each from what the Librarian holds, for it asks nothing of the gateway, its stores or its models to answer. `status` is `ok` whenever it answers, and says what else is so in the members beside it. Its port opens last, after it has begun to take requests from the bus, so a Librarian whose health answers has begun to answer. */
@Generated
@Serializable
public data class LibrarianHealth(
    @EncodeDefault
    public val status: LibrarianHealthStatus = LibrarianHealthStatus.Ok,
    /** The DID of the knowledge base it serves: the one its document names, which that knowledge base said it is before the Librarian reached its stores. */
    @get:JvmExposeBoxed
    public val kb: KbDid,
    /** The two actors it runs, `matcher` and `gatherer`. */
    public val actors: kotlin.collections.List<LibrarianHealthActorsItem>,
    /** The state of its own stream of the bus, one of definitions/tables/client/connection_states.ml's. Requests reach it while it is `open`. */
    public val stream: ConnectionState,
    /** How the last thing it asked of each of its stores ended. */
    public val stores: LibrarianHealthStores,
    /** How the last thing it asked of each of its models ended. */
    public val models: LibrarianHealthModels,
) {
    /** How Java makes a `LibrarianHealth`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val kb: KbDid,
        private val actors: kotlin.collections.List<LibrarianHealthActorsItem>,
        private val stream: ConnectionState,
        private val stores: LibrarianHealthStores,
        private val models: LibrarianHealthModels,
    ) {
        public fun build(): LibrarianHealth = LibrarianHealth(kb = kb, actors = actors, stream = stream, stores = stores, models = models)
    }

    public companion object {
        /** A builder of a `LibrarianHealth` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(kb: KbDid, actors: kotlin.collections.List<LibrarianHealthActorsItem>, stream: ConnectionState, stores: LibrarianHealthStores, models: LibrarianHealthModels): Builder = Builder(kb, actors, stream, stores, models)
    }
}
