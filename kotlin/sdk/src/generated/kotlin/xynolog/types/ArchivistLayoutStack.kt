// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Where the stack's documents are in the working tree: the launcher reads them, and the Archivist does not. */
@Generated
@Serializable
public data class ArchivistLayoutStack(
    /** The directory they are in. */
    public val directory: String,
    /** The KnowledgeBase document. */
    public val knowledgeBase: String,
    /** The KnowledgeIndex document. */
    public val knowledgeIndex: String,
    /** An Inference document, by its `metadata.name`. */
    public val inference: String,
) {
    /** How Java makes a `ArchivistLayoutStack`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val directory: String,
        private val knowledgeBase: String,
        private val knowledgeIndex: String,
        private val inference: String,
    ) {
        public fun build(): ArchivistLayoutStack = ArchivistLayoutStack(directory = directory, knowledgeBase = knowledgeBase, knowledgeIndex = knowledgeIndex, inference = inference)
    }

    public companion object {
        /** A builder of a `ArchivistLayoutStack` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(directory: String, knowledgeBase: String, knowledgeIndex: String, inference: String): Builder = Builder(directory, knowledgeBase, knowledgeIndex, inference)
    }
}
