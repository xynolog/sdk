// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/archivist/layout.ml: what a knowledge base's folder is called, and every kind of file in it. */
@Generated
@Serializable
public data class ArchivistLayout(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** What a knowledge base's folder is called. It is at the top of the working tree. */
    public val folder: String,
    /** Every kind of file in the folder, by its name. A file there that is of none of them is no part of a knowledge base. */
    public val files: ArchivistLayoutFiles,
    /** What fills each part of a path that is in braces. */
    public val holes: kotlin.collections.List<PathHole>,
    /** The directory the stack's documents are in, from the root of the working tree. The launcher reads them, and the Archivist does not. */
    public val stackDirectory: String,
    /** Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. */
    public val streams: ArchivistLayoutStreams,
    /** The files of a stream. */
    public val eventFile: ArchivistLayoutEventFile,
) {
    /** How Java makes a `ArchivistLayout`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val folder: String,
        private val files: ArchivistLayoutFiles,
        private val holes: kotlin.collections.List<PathHole>,
        private val stackDirectory: String,
        private val streams: ArchivistLayoutStreams,
        private val eventFile: ArchivistLayoutEventFile,
    ) {
        public fun build(): ArchivistLayout = ArchivistLayout(comment = comment, folder = folder, files = files, holes = holes, stackDirectory = stackDirectory, streams = streams, eventFile = eventFile)
    }

    public companion object {
        /** A builder of a `ArchivistLayout` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, folder: String, files: ArchivistLayoutFiles, holes: kotlin.collections.List<PathHole>, stackDirectory: String, streams: ArchivistLayoutStreams, eventFile: ArchivistLayoutEventFile): Builder = Builder(comment, folder, files, holes, stackDirectory, streams, eventFile)
    }
}
