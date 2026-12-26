// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Where the file of a resource is, when the Archivist chooses its place and no sender names one. */
@Generated
@Serializable
public data class ArchivistLayoutChosenFiles(
    /** A message of a conversation. */
    public val message: ArchivistLayoutChosenFilesMessage,
    /** A text given to a model: its instructions, or its tool definitions. */
    public val givenText: ArchivistLayoutChosenFilesGivenText,
) {
    /** How Java makes a `ArchivistLayoutChosenFiles`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val message: ArchivistLayoutChosenFilesMessage,
        private val givenText: ArchivistLayoutChosenFilesGivenText,
    ) {
        public fun build(): ArchivistLayoutChosenFiles = ArchivistLayoutChosenFiles(message = message, givenText = givenText)
    }

    public companion object {
        /** A builder of a `ArchivistLayoutChosenFiles` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(message: ArchivistLayoutChosenFilesMessage, givenText: ArchivistLayoutChosenFilesGivenText): Builder = Builder(message, givenText)
    }
}
