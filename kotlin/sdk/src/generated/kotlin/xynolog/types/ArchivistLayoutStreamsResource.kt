// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A resource's stream. Its directory also holds the resource's anchored texts, each named by the content it was read from, which is no event file's name. */
@Generated
@Serializable
public data class ArchivistLayoutStreamsResource(
    /** The stream's name: what follows the knowledge base's DID and a `/` in a link to what it is of. */
    public val name: String,
    /** The tree the file is in: `root`, the working tree, or `stateHome`, the state directory. */
    public val tree: ArchivistLayoutStreamsResourceTree,
    /** Its path in its tree, `/`-separated. */
    public val path: String,
) {
    /** How Java makes a `ArchivistLayoutStreamsResource`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val tree: ArchivistLayoutStreamsResourceTree,
        private val path: String,
    ) {
        public fun build(): ArchivistLayoutStreamsResource = ArchivistLayoutStreamsResource(name = name, tree = tree, path = path)
    }

    public companion object {
        /** A builder of a `ArchivistLayoutStreamsResource` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, tree: ArchivistLayoutStreamsResourceTree, path: String): Builder = Builder(name, tree, path)
    }
}
