// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The projections of what the vocabulary's stream and the principals' add up to, in the state directory. */
@Generated
@Serializable
public data class ArchivistLayoutProjections(
    /** The tree the file is in: `root`, the working tree, `stateHome`, the state directory, or `anchoredTextDir`, the anchored-text store. */
    public val tree: ArchivistLayoutStreamsResourceTree,
    /** The directory that holds them, in its tree, `/`-separated. */
    public val path: String,
    /** Each projection's file. */
    public val files: kotlin.collections.List<ArchivistLayoutProjectionsFilesItem>,
) {
    /** How Java makes a `ArchivistLayoutProjections`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val tree: ArchivistLayoutStreamsResourceTree,
        private val path: String,
        private val files: kotlin.collections.List<ArchivistLayoutProjectionsFilesItem>,
    ) {
        public fun build(): ArchivistLayoutProjections = ArchivistLayoutProjections(tree = tree, path = path, files = files)
    }

    public companion object {
        /** A builder of a `ArchivistLayoutProjections` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(tree: ArchivistLayoutStreamsResourceTree, path: String, files: kotlin.collections.List<ArchivistLayoutProjectionsFilesItem>): Builder = Builder(tree, path, files)
    }
}
