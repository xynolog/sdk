// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A text given to a model: its instructions, or its tool definitions. */
@Generated
@Serializable
public data class ArchivistLayoutChosenFilesGivenText(
    /** The tree the file is in: `root`, the working tree, `stateHome`, the state directory, or `anchoredTextDir`, the anchored-text store. */
    public val tree: ArchivistLayoutStreamsResourceTree,
    /** Its path in its tree, `/`-separated. */
    public val path: String,
) {
    /** How Java makes a `ArchivistLayoutChosenFilesGivenText`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val tree: ArchivistLayoutStreamsResourceTree,
        private val path: String,
    ) {
        public fun build(): ArchivistLayoutChosenFilesGivenText = ArchivistLayoutChosenFilesGivenText(tree = tree, path = path)
    }

    public companion object {
        /** A builder of a `ArchivistLayoutChosenFilesGivenText` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(tree: ArchivistLayoutStreamsResourceTree, path: String): Builder = Builder(tree, path)
    }
}
