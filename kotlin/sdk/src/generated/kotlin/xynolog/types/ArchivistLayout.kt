// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** definitions/tables/archivist/layout.ml: where the Archivist keeps the record on disk. */
@Generated
@Serializable
public data class ArchivistLayout(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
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
    /** An entry of the anchored-text store, keyed by the checksum of the content it was extracted from. */
    public val anchoredTextEntry: ArchivistLayoutAnchoredTextEntry,
    /** The file holding the stamp the anchored-text store's entries are taken under: the stamp, followed by a newline. */
    public val anchoredTextStamp: ArchivistLayoutAnchoredTextStamp,
) {
    /** How Java makes a `ArchivistLayout`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val streams: ArchivistLayoutStreams,
        private val chosenFiles: ArchivistLayoutChosenFiles,
        private val eventFile: ArchivistLayoutEventFile,
        private val storedEvent: JsonElement,
        private val view: ArchivistLayoutView,
        private val projections: ArchivistLayoutProjections,
        private val storageUriIndex: ArchivistLayoutStorageUriIndex,
        private val anchoredTextEntry: ArchivistLayoutAnchoredTextEntry,
        private val anchoredTextStamp: ArchivistLayoutAnchoredTextStamp,
    ) {
        public fun build(): ArchivistLayout = ArchivistLayout(comment = comment, streams = streams, chosenFiles = chosenFiles, eventFile = eventFile, storedEvent = storedEvent, view = view, projections = projections, storageUriIndex = storageUriIndex, anchoredTextEntry = anchoredTextEntry, anchoredTextStamp = anchoredTextStamp)
    }

    public companion object {
        /** A builder of a `ArchivistLayout` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, streams: ArchivistLayoutStreams, chosenFiles: ArchivistLayoutChosenFiles, eventFile: ArchivistLayoutEventFile, storedEvent: JsonElement, view: ArchivistLayoutView, projections: ArchivistLayoutProjections, storageUriIndex: ArchivistLayoutStorageUriIndex, anchoredTextEntry: ArchivistLayoutAnchoredTextEntry, anchoredTextStamp: ArchivistLayoutAnchoredTextStamp): Builder = Builder(comment, streams, chosenFiles, eventFile, storedEvent, view, projections, storageUriIndex, anchoredTextEntry, anchoredTextStamp)
    }
}
