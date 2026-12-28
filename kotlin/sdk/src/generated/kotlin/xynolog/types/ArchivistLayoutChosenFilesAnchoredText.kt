// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The anchored text of one content of a resource, which has at most one: it is in the resource's directory, named by that content's checksum. */
@Generated
@Serializable
public data class ArchivistLayoutChosenFilesAnchoredText(
    /** The tree the file is in: `root`, the working tree, or `stateHome`, the state directory. */
    public val tree: ArchivistLayoutStreamsResourceTree,
    /** Its path in its tree, `/`-separated. */
    public val path: String,
) {
    /** How Java makes a `ArchivistLayoutChosenFilesAnchoredText`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val tree: ArchivistLayoutStreamsResourceTree,
        private val path: String,
    ) {
        public fun build(): ArchivistLayoutChosenFilesAnchoredText = ArchivistLayoutChosenFilesAnchoredText(tree = tree, path = path)
    }

    public companion object {
        /** A builder of a `ArchivistLayoutChosenFilesAnchoredText` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(tree: ArchivistLayoutStreamsResourceTree, path: String): Builder = Builder(tree, path)
    }
}
