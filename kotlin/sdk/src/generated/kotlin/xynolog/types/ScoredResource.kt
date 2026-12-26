// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.KeepGeneratedSerializer
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.Transient
import kotlinx.serialization.json.JsonObject
import xynolog.Generated
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ResourceId

/** A resource returned by a search, carrying its relevance score and the reason it matched. */
@Generated
@Serializable(with = ScoredResource.Serializer::class)
@KeepGeneratedSerializer
public data class ScoredResource(
    /** JSON-LD context; URI, object, or array of these. */
    @SerialName("@context")
    public val context: ResourceDescriptorContext,
    /** The id of the resource being described. */
    @SerialName("@id")
    @get:JvmExposeBoxed
    public val id: ResourceId,
    /** Type(s) of the resource (IRIs/CURIEs via @context). */
    @SerialName("@type")
    public val type: OneOrMoreStrings? = null,
    public val name: String,
    public val description: String? = null,
    /** Persistent identifiers (e.g., DOI, URN). */
    public val identifier: ResourceDescriptorIdentifier? = null,
    /** Topics (IRIs or strings). */
    public val about: OneOrMoreStrings? = null,
    /** Equivalent/authoritative references. */
    public val sameAs: kotlin.collections.List<String>? = null,
    public val isPartOf: kotlin.collections.List<String>? = null,
    public val hasPart: kotlin.collections.List<String>? = null,
    public val license: String? = null,
    public val version: String? = null,
    public val dateCreated: String? = null,
    public val dateModified: String? = null,
    /** W3C PROV: the resource, or resources, this one was derived from, each by its id */
    public val wasDerivedFrom: ResourceDescriptorWasDerivedFrom? = null,
    /** W3C PROV — every party responsible for this resource, derived by the knowledge base at creation from verified identities: `[requester, generator]` for a resource a job made, collapsed to the one agent when the requester made it. Never accepted from an emitter. */
    public val wasAttributedTo: OneOrMoreAgents? = null,
    /** Who made this resource (W3C Web Annotation model): the verified emitter of the write that created it, a person or software alike. Never accepted from an emitter. What the maker used is `instrument`. A descriptor read from the graph, as a search's may be, does not carry it. */
    public val generator: Agent? = null,
    /** What the resource was made with, each thing by its name, as the upload or command that made it states: its maker's own word, which nothing checks. It says how the resource came to be, so new content leaves it as it is; what the new content was made with is on the resource's display. A clone's is its own, and never its source's. A descriptor read from the record carries it when one was stated. One read from the graph, as a search's may be, does not carry it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    /** Profile/shape URI this resource description conforms to. */
    public val conformsTo: OneOrMoreUris? = null,
    /** Convenience set summarizing media types across representations. */
    public val availableFormats: kotlin.collections.List<String>? = null,
    /** Managed or referenced byte-level renditions of this resource, each with its `rel`. The one whose `rel` is `display` is the resource's content. */
    public val representations: ResourceDescriptorRepresentations,
    /** Application-specific: Whether this resource is archived */
    public val archived: Boolean? = null,
    /** Application-specific: Entity types for this resource */
    public val entityTypes: kotlin.collections.List<String>? = null,
    /** Application-specific: Whether this resource is a draft */
    public val isDraft: Boolean? = null,
    /** What the resource was made as, when it was made for a conversation, as its `yield:created` records it. Absent for any other: a clone of a message is a document of its own, and a document a turn points to stays one. */
    public val madeAs: MadeAs? = null,
    /** Application-specific: ID of annotation that triggered generation */
    @get:JvmExposeBoxed
    public val sourceAnnotationId: AnnotationId? = null,
    /** Application-specific: ID of source resource for clones/derivatives */
    @get:JvmExposeBoxed
    public val sourceResourceId: ResourceId? = null,
    /** The address this resource came from and how it was learned, as its `yield:created` records them. It says how the resource came to be, so new content leaves it as it is. A descriptor read from the record carries it when one was stated. One read from the graph, as a search's may be, does not carry it. A clone has none of its own; its source, `sourceResourceId`, may. */
    public val originatedFrom: ResourceOrigin? = null,
    /** Relevance score assigned by the matcher; higher is a better candidate. */
    public val score: WireNumber? = null,
    /** Human-readable reason for the match. */
    public val matchReason: String? = null,
    /** Every property the schema does not name, as it came. */
    @Transient
    public val rest: JsonObject = JsonObject(emptyMap()),
) {
    /** How Java makes a `ScoredResource`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val context: ResourceDescriptorContext,
        private val id: ResourceId,
        private val name: String,
        private val representations: ResourceDescriptorRepresentations,
    ) {
        private var type: OneOrMoreStrings? = null
        private var description: String? = null
        private var identifier: ResourceDescriptorIdentifier? = null
        private var about: OneOrMoreStrings? = null
        private var sameAs: kotlin.collections.List<String>? = null
        private var isPartOf: kotlin.collections.List<String>? = null
        private var hasPart: kotlin.collections.List<String>? = null
        private var license: String? = null
        private var version: String? = null
        private var dateCreated: String? = null
        private var dateModified: String? = null
        private var wasDerivedFrom: ResourceDescriptorWasDerivedFrom? = null
        private var wasAttributedTo: OneOrMoreAgents? = null
        private var generator: Agent? = null
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var conformsTo: OneOrMoreUris? = null
        private var availableFormats: kotlin.collections.List<String>? = null
        private var archived: Boolean? = null
        private var entityTypes: kotlin.collections.List<String>? = null
        private var isDraft: Boolean? = null
        private var madeAs: MadeAs? = null
        private var sourceAnnotationId: AnnotationId? = null
        private var sourceResourceId: ResourceId? = null
        private var originatedFrom: ResourceOrigin? = null
        private var score: Double? = null
        private var matchReason: String? = null
        private var rest: JsonObject = JsonObject(emptyMap())

        public fun type(type: OneOrMoreStrings?): Builder = apply { this.type = type }
        public fun description(description: String?): Builder = apply { this.description = description }
        public fun identifier(identifier: ResourceDescriptorIdentifier?): Builder = apply { this.identifier = identifier }
        public fun about(about: OneOrMoreStrings?): Builder = apply { this.about = about }
        public fun sameAs(sameAs: kotlin.collections.List<String>?): Builder = apply { this.sameAs = sameAs }
        public fun isPartOf(isPartOf: kotlin.collections.List<String>?): Builder = apply { this.isPartOf = isPartOf }
        public fun hasPart(hasPart: kotlin.collections.List<String>?): Builder = apply { this.hasPart = hasPart }
        public fun license(license: String?): Builder = apply { this.license = license }
        public fun version(version: String?): Builder = apply { this.version = version }
        public fun dateCreated(dateCreated: String?): Builder = apply { this.dateCreated = dateCreated }
        public fun dateModified(dateModified: String?): Builder = apply { this.dateModified = dateModified }
        public fun wasDerivedFrom(wasDerivedFrom: ResourceDescriptorWasDerivedFrom?): Builder = apply { this.wasDerivedFrom = wasDerivedFrom }
        public fun wasAttributedTo(wasAttributedTo: OneOrMoreAgents?): Builder = apply { this.wasAttributedTo = wasAttributedTo }
        public fun generator(generator: Agent?): Builder = apply { this.generator = generator }
        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }
        public fun conformsTo(conformsTo: OneOrMoreUris?): Builder = apply { this.conformsTo = conformsTo }
        public fun availableFormats(availableFormats: kotlin.collections.List<String>?): Builder = apply { this.availableFormats = availableFormats }
        public fun archived(archived: Boolean?): Builder = apply { this.archived = archived }
        public fun entityTypes(entityTypes: kotlin.collections.List<String>?): Builder = apply { this.entityTypes = entityTypes }
        public fun isDraft(isDraft: Boolean?): Builder = apply { this.isDraft = isDraft }
        public fun madeAs(madeAs: MadeAs?): Builder = apply { this.madeAs = madeAs }

        @JvmExposeBoxed
        public fun sourceAnnotationId(sourceAnnotationId: AnnotationId?): Builder = apply { this.sourceAnnotationId = sourceAnnotationId }

        @JvmExposeBoxed
        public fun sourceResourceId(sourceResourceId: ResourceId?): Builder = apply { this.sourceResourceId = sourceResourceId }

        public fun originatedFrom(originatedFrom: ResourceOrigin?): Builder = apply { this.originatedFrom = originatedFrom }
        public fun score(score: Double?): Builder = apply { this.score = score }
        public fun matchReason(matchReason: String?): Builder = apply { this.matchReason = matchReason }
        public fun rest(rest: JsonObject): Builder = apply { this.rest = rest }

        public fun build(): ScoredResource = ScoredResource(context = context, id = id, type = type, name = name, description = description, identifier = identifier, about = about, sameAs = sameAs, isPartOf = isPartOf, hasPart = hasPart, license = license, version = version, dateCreated = dateCreated, dateModified = dateModified, wasDerivedFrom = wasDerivedFrom, wasAttributedTo = wasAttributedTo, generator = generator, instrument = instrument, conformsTo = conformsTo, availableFormats = availableFormats, representations = representations, archived = archived, entityTypes = entityTypes, isDraft = isDraft, madeAs = madeAs, sourceAnnotationId = sourceAnnotationId, sourceResourceId = sourceResourceId, originatedFrom = originatedFrom, score = score, matchReason = matchReason, rest = rest)
    }

    public companion object {
        /** A builder of a `ScoredResource` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(context: ResourceDescriptorContext, id: ResourceId, name: String, representations: ResourceDescriptorRepresentations): Builder = Builder(context, id, name, representations)
    }

    internal object Serializer : OpenObjectSerializer<ScoredResource>(
        ScoredResource.generatedSerializer(),
        ScoredResource::rest,
        { named, rest -> named.copy(rest = rest) },
    )
}
