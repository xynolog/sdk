// Generated from the model of specs/src/vectors/store-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonElement
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Literal
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WireNumber
import xynolog.types.WrapperSerializer

/** `chunks_item` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesChunksItem(
    public val index: Long,
    public val text: String,
    public val embedding: List<WireNumber>,
)

/** `resource_put` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesResourcePut(
    public val write: String,
    public val resourceId: String,
    public val chunks: List<VectorsStoreCasesChunksItem>,
    public val contentChecksum: String,
    public val anchoredTextChecksum: String? = null,
    public val mediaType: String,
    public val entityTypes: List<String>,
    public val machineRead: Boolean? = null,
) {
    init {
        require(write == "resourcePut") { "VectorsStoreCasesResourcePut states write as \"resourcePut\"" }
        require(machineRead == null || machineRead == true) { "VectorsStoreCasesResourcePut states machineRead as true" }
    }
}

/** `motivation` of the model of VectorsStoreCases. */
@Generated
@Serializable
public enum class VectorsStoreCasesMotivation(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("assessing")
    Assessing("assessing"),

    @SerialName("commenting")
    Commenting("commenting"),

    @SerialName("highlighting")
    Highlighting("highlighting"),

    @SerialName("linking")
    Linking("linking"),

    @SerialName("tagging")
    Tagging("tagging"),
}

/** `annotation_put` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesAnnotationPut(
    public val write: String,
    public val annotationId: String,
    public val resourceId: String,
    public val motivation: VectorsStoreCasesMotivation,
    public val entityTypes: List<String>,
    public val text: String,
    public val embedding: List<WireNumber>,
    public val machineRead: Boolean? = null,
) {
    init {
        require(write == "annotationPut") { "VectorsStoreCasesAnnotationPut states write as \"annotationPut\"" }
        require(machineRead == null || machineRead == true) { "VectorsStoreCasesAnnotationPut states machineRead as true" }
    }
}

/** `entity_types_rewritten` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesEntityTypesRewritten(
    public val write: String,
    public val resourceId: String,
    public val entityTypes: List<String>,
) {
    init {
        require(write == "entityTypesRewritten") { "VectorsStoreCasesEntityTypesRewritten states write as \"entityTypesRewritten\"" }
    }
}

/** `annotation_entity_types_rewritten` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesAnnotationEntityTypesRewritten(
    public val write: String,
    public val annotationId: String,
    public val entityTypes: List<String>,
) {
    init {
        require(write == "annotationEntityTypesRewritten") { "VectorsStoreCasesAnnotationEntityTypesRewritten states write as \"annotationEntityTypesRewritten\"" }
    }
}

/** `resource_deleted` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesResourceDeleted(
    public val write: String,
    public val resourceId: String,
) {
    init {
        require(write == "resourceDeleted") { "VectorsStoreCasesResourceDeleted states write as \"resourceDeleted\"" }
    }
}

/** `annotation_deleted` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesAnnotationDeleted(
    public val write: String,
    public val annotationId: String,
) {
    init {
        require(write == "annotationDeleted") { "VectorsStoreCasesAnnotationDeleted states write as \"annotationDeleted\"" }
    }
}

/** `annotations_of_resource_deleted` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesAnnotationsOfResourceDeleted(
    public val write: String,
    public val resourceId: String,
) {
    init {
        require(write == "annotationsOfResourceDeleted") { "VectorsStoreCasesAnnotationsOfResourceDeleted states write as \"annotationsOfResourceDeleted\"" }
    }
}

/** `resource_declined` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesResourceDeclined(
    public val write: String,
    public val resourceId: String,
    public val contentChecksum: String,
    public val anchoredTextChecksum: String? = null,
    public val mediaType: String,
    public val reason: String,
) {
    init {
        require(write == "resourceDeclined") { "VectorsStoreCasesResourceDeclined states write as \"resourceDeclined\"" }
    }
}

/** `made_anew` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesMadeAnew(
    public val write: String,
    public val stamp: Map<String, JsonElement>,
) {
    init {
        require(write == "madeAnew") { "VectorsStoreCasesMadeAnew states write as \"madeAnew\"" }
    }
}

/** `writes_item` of the model of VectorsStoreCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = VectorsStoreCasesWritesItemSerializer::class)
public sealed interface VectorsStoreCasesWritesItem {
    /** The case Resource_put: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesWritesItem.ResourcePut.Serializer::class)
    public data class ResourcePut(public val value: VectorsStoreCasesResourcePut) : VectorsStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesWritesItem.ResourcePut, VectorsStoreCasesResourcePut>(VectorsStoreCasesWritesItem.ResourcePut::class, VectorsStoreCasesResourcePut.serializer(), { VectorsStoreCasesWritesItem.ResourcePut(it) }, VectorsStoreCasesWritesItem.ResourcePut::value)
    }

    /** The case Annotation_put: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesWritesItem.AnnotationPut.Serializer::class)
    public data class AnnotationPut(public val value: VectorsStoreCasesAnnotationPut) : VectorsStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesWritesItem.AnnotationPut, VectorsStoreCasesAnnotationPut>(VectorsStoreCasesWritesItem.AnnotationPut::class, VectorsStoreCasesAnnotationPut.serializer(), { VectorsStoreCasesWritesItem.AnnotationPut(it) }, VectorsStoreCasesWritesItem.AnnotationPut::value)
    }

    /** The case Entity_types_rewritten: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesWritesItem.EntityTypesRewritten.Serializer::class)
    public data class EntityTypesRewritten(public val value: VectorsStoreCasesEntityTypesRewritten) : VectorsStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesWritesItem.EntityTypesRewritten, VectorsStoreCasesEntityTypesRewritten>(VectorsStoreCasesWritesItem.EntityTypesRewritten::class, VectorsStoreCasesEntityTypesRewritten.serializer(), { VectorsStoreCasesWritesItem.EntityTypesRewritten(it) }, VectorsStoreCasesWritesItem.EntityTypesRewritten::value)
    }

    /** The case Annotation_entity_types_rewritten: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesWritesItem.AnnotationEntityTypesRewritten.Serializer::class)
    public data class AnnotationEntityTypesRewritten(public val value: VectorsStoreCasesAnnotationEntityTypesRewritten) : VectorsStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesWritesItem.AnnotationEntityTypesRewritten, VectorsStoreCasesAnnotationEntityTypesRewritten>(VectorsStoreCasesWritesItem.AnnotationEntityTypesRewritten::class, VectorsStoreCasesAnnotationEntityTypesRewritten.serializer(), { VectorsStoreCasesWritesItem.AnnotationEntityTypesRewritten(it) }, VectorsStoreCasesWritesItem.AnnotationEntityTypesRewritten::value)
    }

    /** The case Resource_deleted: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesWritesItem.ResourceDeleted.Serializer::class)
    public data class ResourceDeleted(public val value: VectorsStoreCasesResourceDeleted) : VectorsStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesWritesItem.ResourceDeleted, VectorsStoreCasesResourceDeleted>(VectorsStoreCasesWritesItem.ResourceDeleted::class, VectorsStoreCasesResourceDeleted.serializer(), { VectorsStoreCasesWritesItem.ResourceDeleted(it) }, VectorsStoreCasesWritesItem.ResourceDeleted::value)
    }

    /** The case Annotation_deleted: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesWritesItem.AnnotationDeleted.Serializer::class)
    public data class AnnotationDeleted(public val value: VectorsStoreCasesAnnotationDeleted) : VectorsStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesWritesItem.AnnotationDeleted, VectorsStoreCasesAnnotationDeleted>(VectorsStoreCasesWritesItem.AnnotationDeleted::class, VectorsStoreCasesAnnotationDeleted.serializer(), { VectorsStoreCasesWritesItem.AnnotationDeleted(it) }, VectorsStoreCasesWritesItem.AnnotationDeleted::value)
    }

    /** The case Annotations_of_resource_deleted: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesWritesItem.AnnotationsOfResourceDeleted.Serializer::class)
    public data class AnnotationsOfResourceDeleted(public val value: VectorsStoreCasesAnnotationsOfResourceDeleted) : VectorsStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesWritesItem.AnnotationsOfResourceDeleted, VectorsStoreCasesAnnotationsOfResourceDeleted>(VectorsStoreCasesWritesItem.AnnotationsOfResourceDeleted::class, VectorsStoreCasesAnnotationsOfResourceDeleted.serializer(), { VectorsStoreCasesWritesItem.AnnotationsOfResourceDeleted(it) }, VectorsStoreCasesWritesItem.AnnotationsOfResourceDeleted::value)
    }

    /** The case Resource_declined: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesWritesItem.ResourceDeclined.Serializer::class)
    public data class ResourceDeclined(public val value: VectorsStoreCasesResourceDeclined) : VectorsStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesWritesItem.ResourceDeclined, VectorsStoreCasesResourceDeclined>(VectorsStoreCasesWritesItem.ResourceDeclined::class, VectorsStoreCasesResourceDeclined.serializer(), { VectorsStoreCasesWritesItem.ResourceDeclined(it) }, VectorsStoreCasesWritesItem.ResourceDeclined::value)
    }

    /** The case Made_anew: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesWritesItem.MadeAnew.Serializer::class)
    public data class MadeAnew(public val value: VectorsStoreCasesMadeAnew) : VectorsStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesWritesItem.MadeAnew, VectorsStoreCasesMadeAnew>(VectorsStoreCasesWritesItem.MadeAnew::class, VectorsStoreCasesMadeAnew.serializer(), { VectorsStoreCasesWritesItem.MadeAnew(it) }, VectorsStoreCasesWritesItem.MadeAnew::value)
    }
}

internal object VectorsStoreCasesWritesItemSerializer : SignatureUnionSerializer<VectorsStoreCasesWritesItem>(
    VectorsStoreCasesWritesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "resourceId", "chunks", "contentChecksum", "mediaType", "entityTypes"),
                allowed = listOf("write", "resourceId", "chunks", "contentChecksum", "anchoredTextChecksum", "mediaType", "entityTypes", "machineRead"),
                fixed = listOf("write" to listOf(Literal.Text("resourcePut")), "machineRead" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "annotationId", "resourceId", "motivation", "entityTypes", "text", "embedding"),
                allowed = listOf("write", "annotationId", "resourceId", "motivation", "entityTypes", "text", "embedding", "machineRead"),
                fixed = listOf("write" to listOf(Literal.Text("annotationPut")), "machineRead" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "resourceId", "entityTypes"),
                allowed = listOf("write", "resourceId", "entityTypes"),
                fixed = listOf("write" to listOf(Literal.Text("entityTypesRewritten"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "annotationId", "entityTypes"),
                allowed = listOf("write", "annotationId", "entityTypes"),
                fixed = listOf("write" to listOf(Literal.Text("annotationEntityTypesRewritten"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "resourceId"),
                allowed = listOf("write", "resourceId"),
                fixed = listOf("write" to listOf(Literal.Text("resourceDeleted"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "annotationId"),
                allowed = listOf("write", "annotationId"),
                fixed = listOf("write" to listOf(Literal.Text("annotationDeleted"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "resourceId"),
                allowed = listOf("write", "resourceId"),
                fixed = listOf("write" to listOf(Literal.Text("annotationsOfResourceDeleted"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "resourceId", "contentChecksum", "mediaType", "reason"),
                allowed = listOf("write", "resourceId", "contentChecksum", "anchoredTextChecksum", "mediaType", "reason"),
                fixed = listOf("write" to listOf(Literal.Text("resourceDeclined"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "stamp"),
                allowed = listOf("write", "stamp"),
                fixed = listOf("write" to listOf(Literal.Text("madeAnew"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            VectorsStoreCasesWritesItem.ResourcePut.serializer(),
            VectorsStoreCasesWritesItem.AnnotationPut.serializer(),
            VectorsStoreCasesWritesItem.EntityTypesRewritten.serializer(),
            VectorsStoreCasesWritesItem.AnnotationEntityTypesRewritten.serializer(),
            VectorsStoreCasesWritesItem.ResourceDeleted.serializer(),
            VectorsStoreCasesWritesItem.AnnotationDeleted.serializer(),
            VectorsStoreCasesWritesItem.AnnotationsOfResourceDeleted.serializer(),
            VectorsStoreCasesWritesItem.ResourceDeclined.serializer(),
            VectorsStoreCasesWritesItem.MadeAnew.serializer(),
        )
    },
)

/** `filter` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesFilter(
    public val entityTypes: List<String>? = null,
    public val excludeEntityTypes: List<String>? = null,
    public val resourceId: String? = null,
    public val excludeResourceId: String? = null,
)

/** `answers_item` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesAnswersItem(
    public val score: WireNumber,
    public val resourceId: String,
    public val text: String,
    public val entityTypes: List<String>,
    public val machineRead: Boolean? = null,
) {
    init {
        require(machineRead == null || machineRead == true) { "VectorsStoreCasesAnswersItem states machineRead as true" }
    }
}

/** `resources_searched` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesResourcesSearched(
    public val read: String,
    public val embedding: List<WireNumber>,
    public val limit: Long,
    public val scoreThreshold: WireNumber? = null,
    public val filter: VectorsStoreCasesFilter? = null,
    public val answers: List<VectorsStoreCasesAnswersItem>,
) {
    init {
        require(read == "resourcesSearched") { "VectorsStoreCasesResourcesSearched states read as \"resourcesSearched\"" }
    }
}

/** `annotations_searched_filter` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesAnnotationsSearchedFilter(
    public val motivation: VectorsStoreCasesMotivation? = null,
    public val entityTypes: List<String>? = null,
    public val excludeEntityTypes: List<String>? = null,
    public val resourceId: String? = null,
    public val excludeResourceId: String? = null,
)

/** `annotations_searched_answers_item` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesAnnotationsSearchedAnswersItem(
    public val score: WireNumber,
    public val resourceId: String,
    public val annotationId: String,
    public val text: String,
    public val entityTypes: List<String>,
    public val machineRead: Boolean? = null,
) {
    init {
        require(machineRead == null || machineRead == true) { "VectorsStoreCasesAnnotationsSearchedAnswersItem states machineRead as true" }
    }
}

/** `annotations_searched` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesAnnotationsSearched(
    public val read: String,
    public val embedding: List<WireNumber>,
    public val limit: Long,
    public val scoreThreshold: WireNumber? = null,
    public val filter: VectorsStoreCasesAnnotationsSearchedFilter? = null,
    public val answers: List<VectorsStoreCasesAnnotationsSearchedAnswersItem>,
) {
    init {
        require(read == "annotationsSearched") { "VectorsStoreCasesAnnotationsSearched states read as \"annotationsSearched\"" }
    }
}

/** `searched_by_resource` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesSearchedByResource(
    public val read: String,
    public val resourceId: String,
    public val limit: Long,
    public val scoreThreshold: WireNumber? = null,
    public val filter: VectorsStoreCasesFilter? = null,
    public val answers: List<VectorsStoreCasesAnswersItem>,
) {
    init {
        require(read == "searchedByResource") { "VectorsStoreCasesSearchedByResource states read as \"searchedByResource\"" }
    }
}

/** `counted` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesCounted(
    public val read: String,
    public val answers: Long,
) {
    init {
        require(read == "counted") { "VectorsStoreCasesCounted states read as \"counted\"" }
    }
}

/** `answers_value` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesAnswersValue(
    public val contentChecksum: String,
    public val anchoredTextChecksum: String? = null,
    public val mediaType: String,
    public val entityTypes: List<String>,
    public val machineRead: Boolean? = null,
) {
    init {
        require(machineRead == null || machineRead == true) { "VectorsStoreCasesAnswersValue states machineRead as true" }
    }
}

/** `stamps_listed` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesStampsListed(
    public val read: String,
    public val answers: Map<String, VectorsStoreCasesAnswersValue>,
) {
    init {
        require(read == "stampsListed") { "VectorsStoreCasesStampsListed states read as \"stampsListed\"" }
    }
}

/** `stamp_read` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesStampRead(
    public val read: String,
    public val resourceId: String,
    public val answers: VectorsStoreCasesAnswersValue? = null,
) {
    init {
        require(read == "stampRead") { "VectorsStoreCasesStampRead states read as \"stampRead\"" }
    }
}

/** `annotation_stamps_listed_answers_value` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesAnnotationStampsListedAnswersValue(
    public val resourceId: String,
    public val entityTypes: List<String>,
)

/** `annotation_stamps_listed` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesAnnotationStampsListed(
    public val read: String,
    public val answers: Map<String, VectorsStoreCasesAnnotationStampsListedAnswersValue>,
) {
    init {
        require(read == "annotationStampsListed") { "VectorsStoreCasesAnnotationStampsListed states read as \"annotationStampsListed\"" }
    }
}

/** `declined_listed_answers_value` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesDeclinedListedAnswersValue(
    public val contentChecksum: String,
    public val anchoredTextChecksum: String? = null,
    public val mediaType: String,
    public val reason: String,
)

/** `declined_listed` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesDeclinedListed(
    public val read: String,
    public val answers: Map<String, VectorsStoreCasesDeclinedListedAnswersValue>,
) {
    init {
        require(read == "declinedListed") { "VectorsStoreCasesDeclinedListed states read as \"declinedListed\"" }
    }
}

/** `index_stamp_read` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesIndexStampRead(
    public val read: String,
    public val answers: Map<String, JsonElement>? = null,
) {
    init {
        require(read == "indexStampRead") { "VectorsStoreCasesIndexStampRead states read as \"indexStampRead\"" }
    }
}

/** `reads_item` of the model of VectorsStoreCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = VectorsStoreCasesReadsItemSerializer::class)
public sealed interface VectorsStoreCasesReadsItem {
    /** The case Resources_searched: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesReadsItem.ResourcesSearched.Serializer::class)
    public data class ResourcesSearched(public val value: VectorsStoreCasesResourcesSearched) : VectorsStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesReadsItem.ResourcesSearched, VectorsStoreCasesResourcesSearched>(VectorsStoreCasesReadsItem.ResourcesSearched::class, VectorsStoreCasesResourcesSearched.serializer(), { VectorsStoreCasesReadsItem.ResourcesSearched(it) }, VectorsStoreCasesReadsItem.ResourcesSearched::value)
    }

    /** The case Annotations_searched: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesReadsItem.AnnotationsSearched.Serializer::class)
    public data class AnnotationsSearched(public val value: VectorsStoreCasesAnnotationsSearched) : VectorsStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesReadsItem.AnnotationsSearched, VectorsStoreCasesAnnotationsSearched>(VectorsStoreCasesReadsItem.AnnotationsSearched::class, VectorsStoreCasesAnnotationsSearched.serializer(), { VectorsStoreCasesReadsItem.AnnotationsSearched(it) }, VectorsStoreCasesReadsItem.AnnotationsSearched::value)
    }

    /** The case Searched_by_resource: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesReadsItem.SearchedByResource.Serializer::class)
    public data class SearchedByResource(public val value: VectorsStoreCasesSearchedByResource) : VectorsStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesReadsItem.SearchedByResource, VectorsStoreCasesSearchedByResource>(VectorsStoreCasesReadsItem.SearchedByResource::class, VectorsStoreCasesSearchedByResource.serializer(), { VectorsStoreCasesReadsItem.SearchedByResource(it) }, VectorsStoreCasesReadsItem.SearchedByResource::value)
    }

    /** The case Counted: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesReadsItem.Counted.Serializer::class)
    public data class Counted(public val value: VectorsStoreCasesCounted) : VectorsStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesReadsItem.Counted, VectorsStoreCasesCounted>(VectorsStoreCasesReadsItem.Counted::class, VectorsStoreCasesCounted.serializer(), { VectorsStoreCasesReadsItem.Counted(it) }, VectorsStoreCasesReadsItem.Counted::value)
    }

    /** The case Stamps_listed: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesReadsItem.StampsListed.Serializer::class)
    public data class StampsListed(public val value: VectorsStoreCasesStampsListed) : VectorsStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesReadsItem.StampsListed, VectorsStoreCasesStampsListed>(VectorsStoreCasesReadsItem.StampsListed::class, VectorsStoreCasesStampsListed.serializer(), { VectorsStoreCasesReadsItem.StampsListed(it) }, VectorsStoreCasesReadsItem.StampsListed::value)
    }

    /** The case Stamp_read: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesReadsItem.StampRead.Serializer::class)
    public data class StampRead(public val value: VectorsStoreCasesStampRead) : VectorsStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesReadsItem.StampRead, VectorsStoreCasesStampRead>(VectorsStoreCasesReadsItem.StampRead::class, VectorsStoreCasesStampRead.serializer(), { VectorsStoreCasesReadsItem.StampRead(it) }, VectorsStoreCasesReadsItem.StampRead::value)
    }

    /** The case Annotation_stamps_listed: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesReadsItem.AnnotationStampsListed.Serializer::class)
    public data class AnnotationStampsListed(public val value: VectorsStoreCasesAnnotationStampsListed) : VectorsStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesReadsItem.AnnotationStampsListed, VectorsStoreCasesAnnotationStampsListed>(VectorsStoreCasesReadsItem.AnnotationStampsListed::class, VectorsStoreCasesAnnotationStampsListed.serializer(), { VectorsStoreCasesReadsItem.AnnotationStampsListed(it) }, VectorsStoreCasesReadsItem.AnnotationStampsListed::value)
    }

    /** The case Declined_listed: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesReadsItem.DeclinedListed.Serializer::class)
    public data class DeclinedListed(public val value: VectorsStoreCasesDeclinedListed) : VectorsStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesReadsItem.DeclinedListed, VectorsStoreCasesDeclinedListed>(VectorsStoreCasesReadsItem.DeclinedListed::class, VectorsStoreCasesDeclinedListed.serializer(), { VectorsStoreCasesReadsItem.DeclinedListed(it) }, VectorsStoreCasesReadsItem.DeclinedListed::value)
    }

    /** The case Index_stamp_read: its payload, as `value`. */
    @Serializable(with = VectorsStoreCasesReadsItem.IndexStampRead.Serializer::class)
    public data class IndexStampRead(public val value: VectorsStoreCasesIndexStampRead) : VectorsStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<VectorsStoreCasesReadsItem.IndexStampRead, VectorsStoreCasesIndexStampRead>(VectorsStoreCasesReadsItem.IndexStampRead::class, VectorsStoreCasesIndexStampRead.serializer(), { VectorsStoreCasesReadsItem.IndexStampRead(it) }, VectorsStoreCasesReadsItem.IndexStampRead::value)
    }
}

internal object VectorsStoreCasesReadsItemSerializer : SignatureUnionSerializer<VectorsStoreCasesReadsItem>(
    VectorsStoreCasesReadsItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "embedding", "limit", "answers"),
                allowed = listOf("read", "embedding", "limit", "scoreThreshold", "filter", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("resourcesSearched"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "embedding", "limit", "answers"),
                allowed = listOf("read", "embedding", "limit", "scoreThreshold", "filter", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("annotationsSearched"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "resourceId", "limit", "answers"),
                allowed = listOf("read", "resourceId", "limit", "scoreThreshold", "filter", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("searchedByResource"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "answers"),
                allowed = listOf("read", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("counted"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "answers"),
                allowed = listOf("read", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("stampsListed"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "resourceId"),
                allowed = listOf("read", "resourceId", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("stampRead"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "answers"),
                allowed = listOf("read", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("annotationStampsListed"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "answers"),
                allowed = listOf("read", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("declinedListed"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read"),
                allowed = listOf("read", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("indexStampRead"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            VectorsStoreCasesReadsItem.ResourcesSearched.serializer(),
            VectorsStoreCasesReadsItem.AnnotationsSearched.serializer(),
            VectorsStoreCasesReadsItem.SearchedByResource.serializer(),
            VectorsStoreCasesReadsItem.Counted.serializer(),
            VectorsStoreCasesReadsItem.StampsListed.serializer(),
            VectorsStoreCasesReadsItem.StampRead.serializer(),
            VectorsStoreCasesReadsItem.AnnotationStampsListed.serializer(),
            VectorsStoreCasesReadsItem.DeclinedListed.serializer(),
            VectorsStoreCasesReadsItem.IndexStampRead.serializer(),
        )
    },
)

/** `cases_item` of the model of VectorsStoreCases. */
@Generated
@Serializable
public data class VectorsStoreCasesCasesItem(
    public val why: String,
    public val writes: List<VectorsStoreCasesWritesItem>,
    public val reads: List<VectorsStoreCasesReadsItem>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class VectorsStoreCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<VectorsStoreCasesCasesItem>,
)
