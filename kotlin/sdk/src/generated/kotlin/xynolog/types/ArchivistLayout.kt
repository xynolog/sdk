// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** definitions/tables/archivist/layout.ml: what a knowledge base's folder is called, where each thing in it is, and where the Archivist keeps the record on disk. */
@Generated
@Serializable
public data class ArchivistLayout(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** What a knowledge base's folder is called: it is at the top of the working tree, and holds all that is the knowledge base's own but its content. */
    public val folder: String,
    /** The project file's path in the working tree, `/`-separated, as each path here is. */
    public val projectFile: String,
    /** Where the stack's documents are in the working tree: the launcher reads them, and the Archivist does not. */
    public val stack: ArchivistLayoutStack,
    /** Each kind of stream the record has, as definitions/tables/bus/registry.ml says which kind an event is in: what a stream of it is called, and its directory. */
    public val streams: ArchivistLayoutStreams,
    /** Where the file of a resource is, when the Archivist chooses its place and no sender names one. */
    public val chosenFiles: ArchivistLayoutChosenFiles,
    /** The files of a stream. */
    public val eventFile: ArchivistLayoutEventFile,
    /** The schema a stored event, one line of an event file, is. */
    public val storedEvent: JsonElement,
    /** A resource's view, in the state directory. */
    public val view: ArchivistLayoutView,
    /** The projections of what the vocabulary's stream and the principals' add up to, in the state directory. */
    public val projections: ArchivistLayoutProjections,
    /** An entry of the storage-uri index, which names the resource that holds the file at a storage URI, as its display or as another of its representations. */
    public val storageUriIndex: ArchivistLayoutStorageUriIndex,
) {
    /** How Java makes a `ArchivistLayout`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val folder: String,
        private val projectFile: String,
        private val stack: ArchivistLayoutStack,
        private val streams: ArchivistLayoutStreams,
        private val chosenFiles: ArchivistLayoutChosenFiles,
        private val eventFile: ArchivistLayoutEventFile,
        private val storedEvent: JsonElement,
        private val view: ArchivistLayoutView,
        private val projections: ArchivistLayoutProjections,
        private val storageUriIndex: ArchivistLayoutStorageUriIndex,
    ) {
        public fun build(): ArchivistLayout = ArchivistLayout(comment = comment, folder = folder, projectFile = projectFile, stack = stack, streams = streams, chosenFiles = chosenFiles, eventFile = eventFile, storedEvent = storedEvent, view = view, projections = projections, storageUriIndex = storageUriIndex)
    }

    public companion object {
        /** A builder of a `ArchivistLayout` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, folder: String, projectFile: String, stack: ArchivistLayoutStack, streams: ArchivistLayoutStreams, chosenFiles: ArchivistLayoutChosenFiles, eventFile: ArchivistLayoutEventFile, storedEvent: JsonElement, view: ArchivistLayoutView, projections: ArchivistLayoutProjections, storageUriIndex: ArchivistLayoutStorageUriIndex): Builder = Builder(comment, folder, projectFile, stack, streams, chosenFiles, eventFile, storedEvent, view, projections, storageUriIndex)
    }
}
