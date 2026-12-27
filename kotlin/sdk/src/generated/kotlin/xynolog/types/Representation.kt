// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.KeepGeneratedSerializer
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.Transient
import kotlinx.serialization.json.JsonObject
import xynolog.Generated

/** A specific, byte-addressable rendition of a resource (file/asset/variant). */
@Generated
@Serializable(with = Representation.Serializer::class)
@KeepGeneratedSerializer
public data class Representation(
    /** Stable ID for this representation. */
    @SerialName("@id")
    public val id: String? = null,
    /** Type(s), e.g., schema:MediaObject. */
    @SerialName("@type")
    public val type: OneOrMoreStrings? = null,
    /** MIME/media type (e.g., text/markdown, image/png). */
    public val mediaType: String,
    /** Working-tree URI identifying where this rendition's bytes live. Only file:// is supported (e.g. file://docs/overview.md). The single home of the storage location: maintained across moves (yield:moved relocates it), absent when the rendition has no stored bytes. */
    public val storageUri: String? = null,
    public val filename: String? = null,
    /** Size of the payload in bytes. */
    public val byteSize: Long? = null,
    /** The SHA-256 of the bytes, as 64 lower-case hexadecimal digits with nothing before them. Whatever compares the checksums of two representations compares this text. */
    public val checksum: String? = null,
    /** Compression/transfer encoding if applicable. */
    public val encoding: String? = null,
    /** IETF BCP 47 language tag (e.g., en, es-ES). */
    public val language: String? = null,
    /** Pixels (images/video). */
    public val width: Long? = null,
    /** Pixels (images/video). */
    public val height: Long? = null,
    /** Seconds (audio/video). */
    public val duration: WireNumber? = null,
    public val created: String? = null,
    public val modified: String? = null,
    /** Profile/shape the bytes conform to (e.g., a JSON profile or SVG profile). */
    public val conformsTo: OneOrMoreUris? = null,
    public val tags: kotlin.collections.List<String>? = null,
    /** What this rendition is for. `display`: what a reader shows and annotations attach to, the resource's content; a resource has one. `source`: what the display was made from, in the form it is edited in (a drawing beside its picture, Markdown beside its PDF). `thumbnail`, `preview`, `optimized`: the display made smaller or quicker to show. `anchored-text`: the content's words and where each is. `other`: none of these. Where a rendition came from is not said here. */
    public val rel: RepresentationRel? = null,
    /** The checksum of the content an anchored text was read from, as its upload states. A resource shows the text of its display's present bytes alone. An event that adds one may be of a text read from content the resource had before: where this is not the display's `checksum`, the text is not what the display says. No other rendition has it. */
    public val contentChecksum: String? = null,
    /** Who added this rendition to the resource: the verified sender of the upload, a person or software alike. Never accepted from an uploader. The display has none: the resource's `generator` made it. A rendition read from the graph, as a search's may be, does not carry it. */
    public val generator: Agent? = null,
    /** What this rendition was made with, each thing by its name, as the upload or command that gave its bytes states: their own word, which nothing checks. New bytes for a resource's display are a new rendition, so the display carries what they were made with, or nothing where nothing was stated. A rendition read from the graph, as a search's may be, does not carry it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    /** Every property the schema does not name, as it came. */
    @Transient
    public val rest: JsonObject = JsonObject(emptyMap()),
) : ResourceDescriptorRepresentations {
    /** How Java makes a `Representation`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val mediaType: String,
    ) {
        private var id: String? = null
        private var type: OneOrMoreStrings? = null
        private var storageUri: String? = null
        private var filename: String? = null
        private var byteSize: Long? = null
        private var checksum: String? = null
        private var encoding: String? = null
        private var language: String? = null
        private var width: Long? = null
        private var height: Long? = null
        private var duration: Double? = null
        private var created: String? = null
        private var modified: String? = null
        private var conformsTo: OneOrMoreUris? = null
        private var tags: kotlin.collections.List<String>? = null
        private var rel: RepresentationRel? = null
        private var contentChecksum: String? = null
        private var generator: Agent? = null
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var rest: JsonObject = JsonObject(emptyMap())

        public fun id(id: String?): Builder = apply { this.id = id }
        public fun type(type: OneOrMoreStrings?): Builder = apply { this.type = type }
        public fun storageUri(storageUri: String?): Builder = apply { this.storageUri = storageUri }
        public fun filename(filename: String?): Builder = apply { this.filename = filename }
        public fun byteSize(byteSize: Long?): Builder = apply { this.byteSize = byteSize }
        public fun checksum(checksum: String?): Builder = apply { this.checksum = checksum }
        public fun encoding(encoding: String?): Builder = apply { this.encoding = encoding }
        public fun language(language: String?): Builder = apply { this.language = language }
        public fun width(width: Long?): Builder = apply { this.width = width }
        public fun height(height: Long?): Builder = apply { this.height = height }
        public fun duration(duration: Double?): Builder = apply { this.duration = duration }
        public fun created(created: String?): Builder = apply { this.created = created }
        public fun modified(modified: String?): Builder = apply { this.modified = modified }
        public fun conformsTo(conformsTo: OneOrMoreUris?): Builder = apply { this.conformsTo = conformsTo }
        public fun tags(tags: kotlin.collections.List<String>?): Builder = apply { this.tags = tags }
        public fun rel(rel: RepresentationRel?): Builder = apply { this.rel = rel }
        public fun contentChecksum(contentChecksum: String?): Builder = apply { this.contentChecksum = contentChecksum }
        public fun generator(generator: Agent?): Builder = apply { this.generator = generator }
        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }
        public fun rest(rest: JsonObject): Builder = apply { this.rest = rest }

        public fun build(): Representation = Representation(id = id, type = type, mediaType = mediaType, storageUri = storageUri, filename = filename, byteSize = byteSize, checksum = checksum, encoding = encoding, language = language, width = width, height = height, duration = duration, created = created, modified = modified, conformsTo = conformsTo, tags = tags, rel = rel, contentChecksum = contentChecksum, generator = generator, instrument = instrument, rest = rest)
    }

    public companion object {
        /** A builder of a `Representation` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(mediaType: String): Builder = Builder(mediaType)
    }

    internal object Serializer : OpenObjectSerializer<Representation>(
        Representation.generatedSerializer(),
        Representation::rest,
        { named, rest -> named.copy(rest = rest) },
    )
}
