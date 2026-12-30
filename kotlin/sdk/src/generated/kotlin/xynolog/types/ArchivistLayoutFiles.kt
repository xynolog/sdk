// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. */
@Generated
@Serializable
public data class ArchivistLayoutFiles(
    public val projectFile: KnowledgeBaseFile,
    public val knowledgeBase: KnowledgeBaseFile,
    public val knowledgeIndex: KnowledgeBaseFile,
    public val inference: KnowledgeBaseFile,
    public val resourceEvents: KnowledgeBaseFile,
    public val vocabularyEvents: KnowledgeBaseFile,
    public val principalEvents: KnowledgeBaseFile,
    public val conversationEvents: KnowledgeBaseFile,
    public val message: KnowledgeBaseFile,
    public val givenText: KnowledgeBaseFile,
    public val anchoredText: KnowledgeBaseFile,
) {
    /** How Java makes a `ArchivistLayoutFiles`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val projectFile: KnowledgeBaseFile,
        private val knowledgeBase: KnowledgeBaseFile,
        private val knowledgeIndex: KnowledgeBaseFile,
        private val inference: KnowledgeBaseFile,
        private val resourceEvents: KnowledgeBaseFile,
        private val vocabularyEvents: KnowledgeBaseFile,
        private val principalEvents: KnowledgeBaseFile,
        private val conversationEvents: KnowledgeBaseFile,
        private val message: KnowledgeBaseFile,
        private val givenText: KnowledgeBaseFile,
        private val anchoredText: KnowledgeBaseFile,
    ) {
        public fun build(): ArchivistLayoutFiles = ArchivistLayoutFiles(projectFile = projectFile, knowledgeBase = knowledgeBase, knowledgeIndex = knowledgeIndex, inference = inference, resourceEvents = resourceEvents, vocabularyEvents = vocabularyEvents, principalEvents = principalEvents, conversationEvents = conversationEvents, message = message, givenText = givenText, anchoredText = anchoredText)
    }

    public companion object {
        /** A builder of a `ArchivistLayoutFiles` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(projectFile: KnowledgeBaseFile, knowledgeBase: KnowledgeBaseFile, knowledgeIndex: KnowledgeBaseFile, inference: KnowledgeBaseFile, resourceEvents: KnowledgeBaseFile, vocabularyEvents: KnowledgeBaseFile, principalEvents: KnowledgeBaseFile, conversationEvents: KnowledgeBaseFile, message: KnowledgeBaseFile, givenText: KnowledgeBaseFile, anchoredText: KnowledgeBaseFile): Builder = Builder(projectFile, knowledgeBase, knowledgeIndex, inference, resourceEvents, vocabularyEvents, principalEvents, conversationEvents, message, givenText, anchoredText)
    }
}
