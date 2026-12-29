// Generated from the model of specs/src/vectors/payload-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WireNumber
import xynolog.types.WrapperSerializer

/** `resources` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesResources(
    public val distance: String,
    public val indexes: Map<String, String>,
) {
    init {
        require(distance == "Cosine") { "VectorsPayloadCasesResources states distance as \"Cosine\"" }
    }
}

/** `declined` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesDeclined(
    public val distance: String,
    public val size: Long,
    public val indexes: Map<String, String>,
) {
    init {
        require(distance == "Dot") { "VectorsPayloadCasesDeclined states distance as \"Dot\"" }
        require(size == 1L) { "VectorsPayloadCasesDeclined states size as 1" }
    }
}

/** `collections` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesCollections(
    public val resources: VectorsPayloadCasesResources,
    public val annotations: VectorsPayloadCasesResources,
    public val declined: VectorsPayloadCasesDeclined,
)

/** `chunks_item` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesChunksItem(
    public val index: Long,
    public val text: String,
    public val embedding: List<WireNumber>,
)

/** `payload` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesPayload(
    public val resourceId: String,
    public val chunkIndex: Long,
    public val text: String,
    public val contentChecksum: String,
    public val anchoredTextChecksum: String? = null,
    public val mediaType: String,
    public val entityTypes: List<String>,
    public val machineRead: Boolean? = null,
) {
    init {
        require(machineRead == null || machineRead == true) { "VectorsPayloadCasesPayload states machineRead as true" }
    }
}

/** `result` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesResult(
    public val score: WireNumber,
    public val resourceId: String,
    public val text: String,
    public val entityTypes: List<String>,
    public val machineRead: Boolean? = null,
) {
    init {
        require(machineRead == null || machineRead == true) { "VectorsPayloadCasesResult states machineRead as true" }
    }
}

/** `points_item` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesPointsItem(
    public val qdrantId: String,
    public val payload: VectorsPayloadCasesPayload,
    public val result: VectorsPayloadCasesResult,
)

/** `stamp_` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesStamp(
    public val contentChecksum: String,
    public val anchoredTextChecksum: String? = null,
    public val mediaType: String,
    public val entityTypes: List<String>,
    public val machineRead: Boolean? = null,
) {
    init {
        require(machineRead == null || machineRead == true) { "VectorsPayloadCasesStamp states machineRead as true" }
    }
}

/** `resource_stored_resource_stored` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesResourceStoredResourceStored(
    public val resourceId: String,
    public val chunks: List<VectorsPayloadCasesChunksItem>,
    public val contentChecksum: String,
    public val anchoredTextChecksum: String? = null,
    public val mediaType: String,
    public val entityTypes: List<String>,
    public val machineRead: Boolean? = null,
    public val points: List<VectorsPayloadCasesPointsItem>,
    public val stamp: VectorsPayloadCasesStamp,
)

/** `resource_stored` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesResourceStored(
    public val why: String,
    public val resourceStored: VectorsPayloadCasesResourceStoredResourceStored,
)

/** `motivation` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public enum class VectorsPayloadCasesMotivation(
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

/** `point_payload` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesPointPayload(
    public val annotationId: String,
    public val resourceId: String,
    public val motivation: VectorsPayloadCasesMotivation,
    public val entityTypes: List<String>,
    public val text: String,
    public val machineRead: Boolean? = null,
) {
    init {
        require(machineRead == null || machineRead == true) { "VectorsPayloadCasesPointPayload states machineRead as true" }
    }
}

/** `point_result` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesPointResult(
    public val score: WireNumber,
    public val resourceId: String,
    public val annotationId: String,
    public val text: String,
    public val entityTypes: List<String>,
    public val machineRead: Boolean? = null,
) {
    init {
        require(machineRead == null || machineRead == true) { "VectorsPayloadCasesPointResult states machineRead as true" }
    }
}

/** `point` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesPoint(
    public val qdrantId: String,
    public val payload: VectorsPayloadCasesPointPayload,
    public val result: VectorsPayloadCasesPointResult,
)

/** `annotation_stored_annotation_stored` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesAnnotationStoredAnnotationStored(
    public val annotationId: String,
    public val resourceId: String,
    public val motivation: VectorsPayloadCasesMotivation,
    public val entityTypes: List<String>,
    public val text: String,
    public val embedding: List<WireNumber>,
    public val machineRead: Boolean? = null,
    public val point: VectorsPayloadCasesPoint,
)

/** `annotation_stored` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesAnnotationStored(
    public val why: String,
    public val annotationStored: VectorsPayloadCasesAnnotationStoredAnnotationStored,
)

/** `decline_stored_point_payload` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesDeclineStoredPointPayload(
    public val resourceId: String,
    public val contentChecksum: String,
    public val anchoredTextChecksum: String? = null,
    public val mediaType: String,
    public val reason: String,
)

/** `decline_stored_point` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesDeclineStoredPoint(
    public val qdrantId: String,
    public val payload: VectorsPayloadCasesDeclineStoredPointPayload,
)

/** `decline_stored_decline_stored` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesDeclineStoredDeclineStored(
    public val resourceId: String,
    public val contentChecksum: String,
    public val anchoredTextChecksum: String? = null,
    public val mediaType: String,
    public val reason: String,
    public val point: VectorsPayloadCasesDeclineStoredPoint,
)

/** `decline_stored` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesDeclineStored(
    public val why: String,
    public val declineStored: VectorsPayloadCasesDeclineStoredDeclineStored,
)

/** `stamp_read_payload` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesStampReadPayload(
    public val resourceId: String? = null,
    public val chunkIndex: Long,
    public val text: String,
    public val contentChecksum: String? = null,
    public val anchoredTextChecksum: String? = null,
    public val mediaType: String? = null,
    public val entityTypes: List<String>? = null,
    public val machineRead: Boolean? = null,
) {
    init {
        require(machineRead == null || machineRead == true) { "VectorsPayloadCasesStampReadPayload states machineRead as true" }
    }
}

/** `stamp_read_stamp` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesStampReadStamp(
    public val contentChecksum: String? = null,
    public val anchoredTextChecksum: String? = null,
    public val mediaType: String? = null,
    public val entityTypes: List<String>,
    public val machineRead: Boolean? = null,
) {
    init {
        require(machineRead == null || machineRead == true) { "VectorsPayloadCasesStampReadStamp states machineRead as true" }
    }
}

/** `stamp_read_stamp_read` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesStampReadStampRead(
    public val payload: VectorsPayloadCasesStampReadPayload,
    public val stamp: VectorsPayloadCasesStampReadStamp? = null,
)

/** `stamp_read` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesStampRead(
    public val why: String,
    public val stampRead: VectorsPayloadCasesStampReadStampRead,
)

/** `annotation_stamp_read_payload` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesAnnotationStampReadPayload(
    public val annotationId: String? = null,
    public val resourceId: String? = null,
    public val motivation: VectorsPayloadCasesMotivation,
    public val entityTypes: List<String>? = null,
    public val text: String,
    public val machineRead: Boolean? = null,
) {
    init {
        require(machineRead == null || machineRead == true) { "VectorsPayloadCasesAnnotationStampReadPayload states machineRead as true" }
    }
}

/** `annotation_stamp_read_stamp` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesAnnotationStampReadStamp(
    public val resourceId: String? = null,
    public val entityTypes: List<String>,
)

/** `annotation_stamp_read_annotation_stamp_read` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesAnnotationStampReadAnnotationStampRead(
    public val payload: VectorsPayloadCasesAnnotationStampReadPayload,
    public val stamp: VectorsPayloadCasesAnnotationStampReadStamp? = null,
)

/** `annotation_stamp_read` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesAnnotationStampRead(
    public val why: String,
    public val annotationStampRead: VectorsPayloadCasesAnnotationStampReadAnnotationStampRead,
)

/** `collection` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public enum class VectorsPayloadCasesCollection(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("resources")
    Resources("resources"),

    @SerialName("annotations")
    Annotations("annotations"),
}

/** `result_read_payload` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesResultReadPayload(
    public val resourceId: String,
    public val chunkIndex: Long? = null,
    public val text: String,
    public val contentChecksum: String? = null,
    public val anchoredTextChecksum: String? = null,
    public val mediaType: String? = null,
    public val entityTypes: List<String>,
    public val annotationId: String? = null,
    public val motivation: VectorsPayloadCasesMotivation? = null,
    public val machineRead: Boolean? = null,
) {
    init {
        require(machineRead == null || machineRead == true) { "VectorsPayloadCasesResultReadPayload states machineRead as true" }
    }
}

/** `result_read_result` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesResultReadResult(
    public val score: WireNumber,
    public val resourceId: String,
    public val text: String,
    public val entityTypes: List<String>,
    public val annotationId: String? = null,
    public val machineRead: Boolean? = null,
) {
    init {
        require(machineRead == null || machineRead == true) { "VectorsPayloadCasesResultReadResult states machineRead as true" }
    }
}

/** `result_read_result_read` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesResultReadResultRead(
    public val collection: VectorsPayloadCasesCollection,
    public val payload: VectorsPayloadCasesResultReadPayload,
    public val score: WireNumber,
    public val result: VectorsPayloadCasesResultReadResult,
)

/** `result_read` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesResultRead(
    public val why: String,
    public val resultRead: VectorsPayloadCasesResultReadResultRead,
)

/** `names` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesNames(
    public val resources: String,
    public val annotations: String,
    public val declined: String,
)

/** `collections_named_collections_named` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesCollectionsNamedCollectionsNamed(
    public val kb: String,
    public val names: VectorsPayloadCasesNames,
)

/** `collections_named` of the model of VectorsPayloadCases. */
@Generated
@Serializable
public data class VectorsPayloadCasesCollectionsNamed(
    public val why: String,
    public val collectionsNamed: VectorsPayloadCasesCollectionsNamedCollectionsNamed,
)

/** `cases_item` of the model of VectorsPayloadCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = VectorsPayloadCasesCasesItemSerializer::class)
public sealed interface VectorsPayloadCasesCasesItem {
    /** The case Resource_stored: its payload, as `value`. */
    @Serializable(with = VectorsPayloadCasesCasesItem.ResourceStored.Serializer::class)
    public data class ResourceStored(public val value: VectorsPayloadCasesResourceStored) : VectorsPayloadCasesCasesItem {
        internal object Serializer : WrapperSerializer<VectorsPayloadCasesCasesItem.ResourceStored, VectorsPayloadCasesResourceStored>(VectorsPayloadCasesCasesItem.ResourceStored::class, VectorsPayloadCasesResourceStored.serializer(), { VectorsPayloadCasesCasesItem.ResourceStored(it) }, VectorsPayloadCasesCasesItem.ResourceStored::value)
    }

    /** The case Annotation_stored: its payload, as `value`. */
    @Serializable(with = VectorsPayloadCasesCasesItem.AnnotationStored.Serializer::class)
    public data class AnnotationStored(public val value: VectorsPayloadCasesAnnotationStored) : VectorsPayloadCasesCasesItem {
        internal object Serializer : WrapperSerializer<VectorsPayloadCasesCasesItem.AnnotationStored, VectorsPayloadCasesAnnotationStored>(VectorsPayloadCasesCasesItem.AnnotationStored::class, VectorsPayloadCasesAnnotationStored.serializer(), { VectorsPayloadCasesCasesItem.AnnotationStored(it) }, VectorsPayloadCasesCasesItem.AnnotationStored::value)
    }

    /** The case Decline_stored: its payload, as `value`. */
    @Serializable(with = VectorsPayloadCasesCasesItem.DeclineStored.Serializer::class)
    public data class DeclineStored(public val value: VectorsPayloadCasesDeclineStored) : VectorsPayloadCasesCasesItem {
        internal object Serializer : WrapperSerializer<VectorsPayloadCasesCasesItem.DeclineStored, VectorsPayloadCasesDeclineStored>(VectorsPayloadCasesCasesItem.DeclineStored::class, VectorsPayloadCasesDeclineStored.serializer(), { VectorsPayloadCasesCasesItem.DeclineStored(it) }, VectorsPayloadCasesCasesItem.DeclineStored::value)
    }

    /** The case Stamp_read: its payload, as `value`. */
    @Serializable(with = VectorsPayloadCasesCasesItem.StampRead.Serializer::class)
    public data class StampRead(public val value: VectorsPayloadCasesStampRead) : VectorsPayloadCasesCasesItem {
        internal object Serializer : WrapperSerializer<VectorsPayloadCasesCasesItem.StampRead, VectorsPayloadCasesStampRead>(VectorsPayloadCasesCasesItem.StampRead::class, VectorsPayloadCasesStampRead.serializer(), { VectorsPayloadCasesCasesItem.StampRead(it) }, VectorsPayloadCasesCasesItem.StampRead::value)
    }

    /** The case Annotation_stamp_read: its payload, as `value`. */
    @Serializable(with = VectorsPayloadCasesCasesItem.AnnotationStampRead.Serializer::class)
    public data class AnnotationStampRead(public val value: VectorsPayloadCasesAnnotationStampRead) : VectorsPayloadCasesCasesItem {
        internal object Serializer : WrapperSerializer<VectorsPayloadCasesCasesItem.AnnotationStampRead, VectorsPayloadCasesAnnotationStampRead>(VectorsPayloadCasesCasesItem.AnnotationStampRead::class, VectorsPayloadCasesAnnotationStampRead.serializer(), { VectorsPayloadCasesCasesItem.AnnotationStampRead(it) }, VectorsPayloadCasesCasesItem.AnnotationStampRead::value)
    }

    /** The case Result_read: its payload, as `value`. */
    @Serializable(with = VectorsPayloadCasesCasesItem.ResultRead.Serializer::class)
    public data class ResultRead(public val value: VectorsPayloadCasesResultRead) : VectorsPayloadCasesCasesItem {
        internal object Serializer : WrapperSerializer<VectorsPayloadCasesCasesItem.ResultRead, VectorsPayloadCasesResultRead>(VectorsPayloadCasesCasesItem.ResultRead::class, VectorsPayloadCasesResultRead.serializer(), { VectorsPayloadCasesCasesItem.ResultRead(it) }, VectorsPayloadCasesCasesItem.ResultRead::value)
    }

    /** The case Collections_named: its payload, as `value`. */
    @Serializable(with = VectorsPayloadCasesCasesItem.CollectionsNamed.Serializer::class)
    public data class CollectionsNamed(public val value: VectorsPayloadCasesCollectionsNamed) : VectorsPayloadCasesCasesItem {
        internal object Serializer : WrapperSerializer<VectorsPayloadCasesCasesItem.CollectionsNamed, VectorsPayloadCasesCollectionsNamed>(VectorsPayloadCasesCasesItem.CollectionsNamed::class, VectorsPayloadCasesCollectionsNamed.serializer(), { VectorsPayloadCasesCasesItem.CollectionsNamed(it) }, VectorsPayloadCasesCasesItem.CollectionsNamed::value)
    }
}

internal object VectorsPayloadCasesCasesItemSerializer : SignatureUnionSerializer<VectorsPayloadCasesCasesItem>(
    VectorsPayloadCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "resourceStored"),
                allowed = listOf("why", "resourceStored"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "annotationStored"),
                allowed = listOf("why", "annotationStored"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "declineStored"),
                allowed = listOf("why", "declineStored"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "stampRead"),
                allowed = listOf("why", "stampRead"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "annotationStampRead"),
                allowed = listOf("why", "annotationStampRead"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "resultRead"),
                allowed = listOf("why", "resultRead"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "collectionsNamed"),
                allowed = listOf("why", "collectionsNamed"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            VectorsPayloadCasesCasesItem.ResourceStored.serializer(),
            VectorsPayloadCasesCasesItem.AnnotationStored.serializer(),
            VectorsPayloadCasesCasesItem.DeclineStored.serializer(),
            VectorsPayloadCasesCasesItem.StampRead.serializer(),
            VectorsPayloadCasesCasesItem.AnnotationStampRead.serializer(),
            VectorsPayloadCasesCasesItem.ResultRead.serializer(),
            VectorsPayloadCasesCasesItem.CollectionsNamed.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class VectorsPayloadCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val collections: VectorsPayloadCasesCollections,
    public val cases: List<VectorsPayloadCasesCasesItem>,
)
