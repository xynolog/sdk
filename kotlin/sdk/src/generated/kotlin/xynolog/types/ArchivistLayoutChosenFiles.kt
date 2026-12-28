// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Where the file of a resource is, when the Archivist chooses its place and no sender names one. */
@Generated
@Serializable
public data class ArchivistLayoutChosenFiles(
    /** A message of a conversation, in the conversation's directory. */
    public val message: ArchivistLayoutChosenFilesMessage,
    /** A text given to a model: its instructions, or its tool definitions. */
    public val givenText: ArchivistLayoutChosenFilesGivenText,
    /** The anchored text of one content of a resource, which has at most one: it is in the resource's directory, named by that content's checksum. */
    public val anchoredText: ArchivistLayoutChosenFilesAnchoredText,
) {
    /** How Java makes a `ArchivistLayoutChosenFiles`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val message: ArchivistLayoutChosenFilesMessage,
        private val givenText: ArchivistLayoutChosenFilesGivenText,
        private val anchoredText: ArchivistLayoutChosenFilesAnchoredText,
    ) {
        public fun build(): ArchivistLayoutChosenFiles = ArchivistLayoutChosenFiles(message = message, givenText = givenText, anchoredText = anchoredText)
    }

    public companion object {
        /** A builder of a `ArchivistLayoutChosenFiles` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(message: ArchivistLayoutChosenFilesMessage, givenText: ArchivistLayoutChosenFilesGivenText, anchoredText: ArchivistLayoutChosenFilesAnchoredText): Builder = Builder(message, givenText, anchoredText)
    }
}
