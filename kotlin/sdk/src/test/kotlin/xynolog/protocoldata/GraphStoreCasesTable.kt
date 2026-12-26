// Generated from the model of specs/src/graph/store-cases.json; do not edit.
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
import xynolog.types.WrapperSerializer

/** `resource_stored` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesResourceStored(
    public val write: String,
    public val resource: JsonElement,
    public val refused: String? = null,
) {
    init {
        require(write == "resourceStored") { "GraphStoreCasesResourceStored states write as \"resourceStored\"" }
    }
}

/** `resource_changed` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesResourceChanged(
    public val write: String,
    public val resourceId: String,
    public val archived: Boolean? = null,
    public val entityTypes: List<String>? = null,
    public val refused: String? = null,
) {
    init {
        require(write == "resourceChanged") { "GraphStoreCasesResourceChanged states write as \"resourceChanged\"" }
    }
}

/** `resource_deleted` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesResourceDeleted(
    public val write: String,
    public val resourceId: String,
) {
    init {
        require(write == "resourceDeleted") { "GraphStoreCasesResourceDeleted states write as \"resourceDeleted\"" }
    }
}

/** `annotation_stored` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesAnnotationStored(
    public val write: String,
    public val annotation: JsonElement,
    public val refused: String? = null,
) {
    init {
        require(write == "annotationStored") { "GraphStoreCasesAnnotationStored states write as \"annotationStored\"" }
    }
}

/** `graph_codec_cases_updates` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesGraphCodecCasesUpdates(
    public val body: List<JsonElement>? = null,
    public val modified: String? = null,
    @Serializable(with = StatedJsonSerializer::class)
    public val target: JsonElement? = null,
    public val id: String? = null,
)

/** `annotation_updated` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesAnnotationUpdated(
    public val write: String,
    public val annotationId: String,
    public val updates: GraphStoreCasesGraphCodecCasesUpdates,
    public val refused: String? = null,
) {
    init {
        require(write == "annotationUpdated") { "GraphStoreCasesAnnotationUpdated states write as \"annotationUpdated\"" }
    }
}

/** `annotation_deleted` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesAnnotationDeleted(
    public val write: String,
    public val annotationId: String,
) {
    init {
        require(write == "annotationDeleted") { "GraphStoreCasesAnnotationDeleted states write as \"annotationDeleted\"" }
    }
}

/** `turn_stored` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesTurnStored(
    public val write: String,
    public val conversationId: String,
    public val turnId: String,
    public val priorTurnId: String? = null,
    public val resourceId: String,
    public val created: String,
    public val refused: String? = null,
) {
    init {
        require(write == "turnStored") { "GraphStoreCasesTurnStored states write as \"turnStored\"" }
    }
}

/** `texts_given` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesTextsGiven(
    public val write: String,
    public val conversationId: String,
    public val resourceIds: List<String>,
    public val refused: String? = null,
) {
    init {
        require(write == "textsGiven") { "GraphStoreCasesTextsGiven states write as \"textsGiven\"" }
    }
}

/** `conversation_deleted` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesConversationDeleted(
    public val write: String,
    public val conversationId: String,
) {
    init {
        require(write == "conversationDeleted") { "GraphStoreCasesConversationDeleted states write as \"conversationDeleted\"" }
    }
}

/** `cleared` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesCleared(
    public val write: String,
) {
    init {
        require(write == "cleared") { "GraphStoreCasesCleared states write as \"cleared\"" }
    }
}

/** `writes_item` of the model of GraphStoreCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = GraphStoreCasesWritesItemSerializer::class)
public sealed interface GraphStoreCasesWritesItem {
    /** The case Resource_stored: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesWritesItem.ResourceStored.Serializer::class)
    public data class ResourceStored(public val value: GraphStoreCasesResourceStored) : GraphStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesWritesItem.ResourceStored, GraphStoreCasesResourceStored>(GraphStoreCasesWritesItem.ResourceStored::class, GraphStoreCasesResourceStored.serializer(), { GraphStoreCasesWritesItem.ResourceStored(it) }, GraphStoreCasesWritesItem.ResourceStored::value)
    }

    /** The case Resource_changed: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesWritesItem.ResourceChanged.Serializer::class)
    public data class ResourceChanged(public val value: GraphStoreCasesResourceChanged) : GraphStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesWritesItem.ResourceChanged, GraphStoreCasesResourceChanged>(GraphStoreCasesWritesItem.ResourceChanged::class, GraphStoreCasesResourceChanged.serializer(), { GraphStoreCasesWritesItem.ResourceChanged(it) }, GraphStoreCasesWritesItem.ResourceChanged::value)
    }

    /** The case Resource_deleted: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesWritesItem.ResourceDeleted.Serializer::class)
    public data class ResourceDeleted(public val value: GraphStoreCasesResourceDeleted) : GraphStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesWritesItem.ResourceDeleted, GraphStoreCasesResourceDeleted>(GraphStoreCasesWritesItem.ResourceDeleted::class, GraphStoreCasesResourceDeleted.serializer(), { GraphStoreCasesWritesItem.ResourceDeleted(it) }, GraphStoreCasesWritesItem.ResourceDeleted::value)
    }

    /** The case Annotation_stored: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesWritesItem.AnnotationStored.Serializer::class)
    public data class AnnotationStored(public val value: GraphStoreCasesAnnotationStored) : GraphStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesWritesItem.AnnotationStored, GraphStoreCasesAnnotationStored>(GraphStoreCasesWritesItem.AnnotationStored::class, GraphStoreCasesAnnotationStored.serializer(), { GraphStoreCasesWritesItem.AnnotationStored(it) }, GraphStoreCasesWritesItem.AnnotationStored::value)
    }

    /** The case Annotation_updated: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesWritesItem.AnnotationUpdated.Serializer::class)
    public data class AnnotationUpdated(public val value: GraphStoreCasesAnnotationUpdated) : GraphStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesWritesItem.AnnotationUpdated, GraphStoreCasesAnnotationUpdated>(GraphStoreCasesWritesItem.AnnotationUpdated::class, GraphStoreCasesAnnotationUpdated.serializer(), { GraphStoreCasesWritesItem.AnnotationUpdated(it) }, GraphStoreCasesWritesItem.AnnotationUpdated::value)
    }

    /** The case Annotation_deleted: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesWritesItem.AnnotationDeleted.Serializer::class)
    public data class AnnotationDeleted(public val value: GraphStoreCasesAnnotationDeleted) : GraphStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesWritesItem.AnnotationDeleted, GraphStoreCasesAnnotationDeleted>(GraphStoreCasesWritesItem.AnnotationDeleted::class, GraphStoreCasesAnnotationDeleted.serializer(), { GraphStoreCasesWritesItem.AnnotationDeleted(it) }, GraphStoreCasesWritesItem.AnnotationDeleted::value)
    }

    /** The case Turn_stored: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesWritesItem.TurnStored.Serializer::class)
    public data class TurnStored(public val value: GraphStoreCasesTurnStored) : GraphStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesWritesItem.TurnStored, GraphStoreCasesTurnStored>(GraphStoreCasesWritesItem.TurnStored::class, GraphStoreCasesTurnStored.serializer(), { GraphStoreCasesWritesItem.TurnStored(it) }, GraphStoreCasesWritesItem.TurnStored::value)
    }

    /** The case Texts_given: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesWritesItem.TextsGiven.Serializer::class)
    public data class TextsGiven(public val value: GraphStoreCasesTextsGiven) : GraphStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesWritesItem.TextsGiven, GraphStoreCasesTextsGiven>(GraphStoreCasesWritesItem.TextsGiven::class, GraphStoreCasesTextsGiven.serializer(), { GraphStoreCasesWritesItem.TextsGiven(it) }, GraphStoreCasesWritesItem.TextsGiven::value)
    }

    /** The case Conversation_deleted: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesWritesItem.ConversationDeleted.Serializer::class)
    public data class ConversationDeleted(public val value: GraphStoreCasesConversationDeleted) : GraphStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesWritesItem.ConversationDeleted, GraphStoreCasesConversationDeleted>(GraphStoreCasesWritesItem.ConversationDeleted::class, GraphStoreCasesConversationDeleted.serializer(), { GraphStoreCasesWritesItem.ConversationDeleted(it) }, GraphStoreCasesWritesItem.ConversationDeleted::value)
    }

    /** The case Cleared: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesWritesItem.Cleared.Serializer::class)
    public data class Cleared(public val value: GraphStoreCasesCleared) : GraphStoreCasesWritesItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesWritesItem.Cleared, GraphStoreCasesCleared>(GraphStoreCasesWritesItem.Cleared::class, GraphStoreCasesCleared.serializer(), { GraphStoreCasesWritesItem.Cleared(it) }, GraphStoreCasesWritesItem.Cleared::value)
    }
}

internal object GraphStoreCasesWritesItemSerializer : SignatureUnionSerializer<GraphStoreCasesWritesItem>(
    GraphStoreCasesWritesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "resource"),
                allowed = listOf("write", "resource", "refused"),
                fixed = listOf("write" to listOf(Literal.Text("resourceStored"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "resourceId"),
                allowed = listOf("write", "resourceId", "archived", "entityTypes", "refused"),
                fixed = listOf("write" to listOf(Literal.Text("resourceChanged"))),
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
                required = listOf("write", "annotation"),
                allowed = listOf("write", "annotation", "refused"),
                fixed = listOf("write" to listOf(Literal.Text("annotationStored"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "annotationId", "updates"),
                allowed = listOf("write", "annotationId", "updates", "refused"),
                fixed = listOf("write" to listOf(Literal.Text("annotationUpdated"))),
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
                required = listOf("write", "conversationId", "turnId", "resourceId", "created"),
                allowed = listOf("write", "conversationId", "turnId", "priorTurnId", "resourceId", "created", "refused"),
                fixed = listOf("write" to listOf(Literal.Text("turnStored"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "conversationId", "resourceIds"),
                allowed = listOf("write", "conversationId", "resourceIds", "refused"),
                fixed = listOf("write" to listOf(Literal.Text("textsGiven"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write", "conversationId"),
                allowed = listOf("write", "conversationId"),
                fixed = listOf("write" to listOf(Literal.Text("conversationDeleted"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("write"),
                allowed = listOf("write"),
                fixed = listOf("write" to listOf(Literal.Text("cleared"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            GraphStoreCasesWritesItem.ResourceStored.serializer(),
            GraphStoreCasesWritesItem.ResourceChanged.serializer(),
            GraphStoreCasesWritesItem.ResourceDeleted.serializer(),
            GraphStoreCasesWritesItem.AnnotationStored.serializer(),
            GraphStoreCasesWritesItem.AnnotationUpdated.serializer(),
            GraphStoreCasesWritesItem.AnnotationDeleted.serializer(),
            GraphStoreCasesWritesItem.TurnStored.serializer(),
            GraphStoreCasesWritesItem.TextsGiven.serializer(),
            GraphStoreCasesWritesItem.ConversationDeleted.serializer(),
            GraphStoreCasesWritesItem.Cleared.serializer(),
        )
    },
)

/** `resource_read` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesResourceRead(
    public val read: String,
    public val resourceId: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val answers: JsonElement? = null,
) {
    init {
        require(read == "resourceRead") { "GraphStoreCasesResourceRead states read as \"resourceRead\"" }
    }
}

/** `answers` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesAnswers(
    public val resources: List<String>,
    public val total: Long,
)

/** `resources_listed` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesResourcesListed(
    public val read: String,
    public val entityTypes: List<String>,
    public val search: String? = null,
    public val archived: Boolean? = null,
    public val offset: Long,
    public val limit: Long,
    public val answers: GraphStoreCasesAnswers,
) {
    init {
        require(read == "resourcesListed") { "GraphStoreCasesResourcesListed states read as \"resourcesListed\"" }
    }
}

/** `annotation_read` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesAnnotationRead(
    public val read: String,
    public val annotationId: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val answers: JsonElement? = null,
) {
    init {
        require(read == "annotationRead") { "GraphStoreCasesAnnotationRead states read as \"annotationRead\"" }
    }
}

/** `annotations_of_resource` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesAnnotationsOfResource(
    public val read: String,
    public val resourceId: String,
    public val answers: List<String>,
) {
    init {
        require(read == "annotationsOfResource") { "GraphStoreCasesAnnotationsOfResource states read as \"annotationsOfResource\"" }
    }
}

/** `motivation` of the model of GraphStoreCases. */
@Generated
@Serializable
public enum class GraphStoreCasesMotivation(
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

/** `kind` of the model of GraphStoreCases. */
@Generated
@Serializable
public enum class GraphStoreCasesKind(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("annotation")
    Annotation("annotation"),

    @SerialName("conversation")
    Conversation("conversation"),
}

/** `answers_item` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesAnswersItem(
    public val kind: GraphStoreCasesKind,
    public val id: String,
)

/** `referenced_by` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesReferencedBy(
    public val read: String,
    public val resourceId: String,
    public val motivation: GraphStoreCasesMotivation? = null,
    public val answers: List<GraphStoreCasesAnswersItem>,
) {
    init {
        require(read == "referencedBy") { "GraphStoreCasesReferencedBy states read as \"referencedBy\"" }
    }
}

/** `turns_item` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesTurnsItem(
    public val turnId: String,
    public val priorTurnId: String? = null,
    public val resourceId: String,
)

/** `conversation_read_answers` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesConversationReadAnswers(
    public val conversationId: String,
    public val created: String,
    public val turns: List<GraphStoreCasesTurnsItem>,
    public val given: List<String>,
)

/** `conversation_read` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesConversationRead(
    public val read: String,
    public val conversationId: String,
    public val answers: GraphStoreCasesConversationReadAnswers? = null,
) {
    init {
        require(read == "conversationRead") { "GraphStoreCasesConversationRead states read as \"conversationRead\"" }
    }
}

/** `answers_value` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesAnswersValue(
    public val annotations: List<String>,
    public val bidirectional: Boolean,
)

/** `connections` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesConnections(
    public val read: String,
    public val resourceId: String,
    public val answers: Map<String, GraphStoreCasesAnswersValue>,
) {
    init {
        require(read == "connections") { "GraphStoreCasesConnections states read as \"connections\"" }
    }
}

/** `entity_types_counted_answers_item` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesEntityTypesCountedAnswersItem(
    public val type: String,
    public val count: Long,
)

/** `entity_types_counted` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesEntityTypesCounted(
    public val read: String,
    public val answers: List<GraphStoreCasesEntityTypesCountedAnswersItem>,
) {
    init {
        require(read == "entityTypesCounted") { "GraphStoreCasesEntityTypesCounted states read as \"entityTypesCounted\"" }
    }
}

/** `reads_item` of the model of GraphStoreCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = GraphStoreCasesReadsItemSerializer::class)
public sealed interface GraphStoreCasesReadsItem {
    /** The case Resource_read: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesReadsItem.ResourceRead.Serializer::class)
    public data class ResourceRead(public val value: GraphStoreCasesResourceRead) : GraphStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesReadsItem.ResourceRead, GraphStoreCasesResourceRead>(GraphStoreCasesReadsItem.ResourceRead::class, GraphStoreCasesResourceRead.serializer(), { GraphStoreCasesReadsItem.ResourceRead(it) }, GraphStoreCasesReadsItem.ResourceRead::value)
    }

    /** The case Resources_listed: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesReadsItem.ResourcesListed.Serializer::class)
    public data class ResourcesListed(public val value: GraphStoreCasesResourcesListed) : GraphStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesReadsItem.ResourcesListed, GraphStoreCasesResourcesListed>(GraphStoreCasesReadsItem.ResourcesListed::class, GraphStoreCasesResourcesListed.serializer(), { GraphStoreCasesReadsItem.ResourcesListed(it) }, GraphStoreCasesReadsItem.ResourcesListed::value)
    }

    /** The case Annotation_read: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesReadsItem.AnnotationRead.Serializer::class)
    public data class AnnotationRead(public val value: GraphStoreCasesAnnotationRead) : GraphStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesReadsItem.AnnotationRead, GraphStoreCasesAnnotationRead>(GraphStoreCasesReadsItem.AnnotationRead::class, GraphStoreCasesAnnotationRead.serializer(), { GraphStoreCasesReadsItem.AnnotationRead(it) }, GraphStoreCasesReadsItem.AnnotationRead::value)
    }

    /** The case Annotations_of_resource: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesReadsItem.AnnotationsOfResource.Serializer::class)
    public data class AnnotationsOfResource(public val value: GraphStoreCasesAnnotationsOfResource) : GraphStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesReadsItem.AnnotationsOfResource, GraphStoreCasesAnnotationsOfResource>(GraphStoreCasesReadsItem.AnnotationsOfResource::class, GraphStoreCasesAnnotationsOfResource.serializer(), { GraphStoreCasesReadsItem.AnnotationsOfResource(it) }, GraphStoreCasesReadsItem.AnnotationsOfResource::value)
    }

    /** The case Referenced_by: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesReadsItem.ReferencedBy.Serializer::class)
    public data class ReferencedBy(public val value: GraphStoreCasesReferencedBy) : GraphStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesReadsItem.ReferencedBy, GraphStoreCasesReferencedBy>(GraphStoreCasesReadsItem.ReferencedBy::class, GraphStoreCasesReferencedBy.serializer(), { GraphStoreCasesReadsItem.ReferencedBy(it) }, GraphStoreCasesReadsItem.ReferencedBy::value)
    }

    /** The case Conversation_read: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesReadsItem.ConversationRead.Serializer::class)
    public data class ConversationRead(public val value: GraphStoreCasesConversationRead) : GraphStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesReadsItem.ConversationRead, GraphStoreCasesConversationRead>(GraphStoreCasesReadsItem.ConversationRead::class, GraphStoreCasesConversationRead.serializer(), { GraphStoreCasesReadsItem.ConversationRead(it) }, GraphStoreCasesReadsItem.ConversationRead::value)
    }

    /** The case Connections: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesReadsItem.Connections.Serializer::class)
    public data class Connections(public val value: GraphStoreCasesConnections) : GraphStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesReadsItem.Connections, GraphStoreCasesConnections>(GraphStoreCasesReadsItem.Connections::class, GraphStoreCasesConnections.serializer(), { GraphStoreCasesReadsItem.Connections(it) }, GraphStoreCasesReadsItem.Connections::value)
    }

    /** The case Entity_types_counted: its payload, as `value`. */
    @Serializable(with = GraphStoreCasesReadsItem.EntityTypesCounted.Serializer::class)
    public data class EntityTypesCounted(public val value: GraphStoreCasesEntityTypesCounted) : GraphStoreCasesReadsItem {
        internal object Serializer : WrapperSerializer<GraphStoreCasesReadsItem.EntityTypesCounted, GraphStoreCasesEntityTypesCounted>(GraphStoreCasesReadsItem.EntityTypesCounted::class, GraphStoreCasesEntityTypesCounted.serializer(), { GraphStoreCasesReadsItem.EntityTypesCounted(it) }, GraphStoreCasesReadsItem.EntityTypesCounted::value)
    }
}

internal object GraphStoreCasesReadsItemSerializer : SignatureUnionSerializer<GraphStoreCasesReadsItem>(
    GraphStoreCasesReadsItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "resourceId"),
                allowed = listOf("read", "resourceId", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("resourceRead"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "entityTypes", "offset", "limit", "answers"),
                allowed = listOf("read", "entityTypes", "search", "archived", "offset", "limit", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("resourcesListed"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "annotationId"),
                allowed = listOf("read", "annotationId", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("annotationRead"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "resourceId", "answers"),
                allowed = listOf("read", "resourceId", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("annotationsOfResource"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "resourceId", "answers"),
                allowed = listOf("read", "resourceId", "motivation", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("referencedBy"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "conversationId"),
                allowed = listOf("read", "conversationId", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("conversationRead"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "resourceId", "answers"),
                allowed = listOf("read", "resourceId", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("connections"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("read", "answers"),
                allowed = listOf("read", "answers"),
                fixed = listOf("read" to listOf(Literal.Text("entityTypesCounted"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            GraphStoreCasesReadsItem.ResourceRead.serializer(),
            GraphStoreCasesReadsItem.ResourcesListed.serializer(),
            GraphStoreCasesReadsItem.AnnotationRead.serializer(),
            GraphStoreCasesReadsItem.AnnotationsOfResource.serializer(),
            GraphStoreCasesReadsItem.ReferencedBy.serializer(),
            GraphStoreCasesReadsItem.ConversationRead.serializer(),
            GraphStoreCasesReadsItem.Connections.serializer(),
            GraphStoreCasesReadsItem.EntityTypesCounted.serializer(),
        )
    },
)

/** `cases_item` of the model of GraphStoreCases. */
@Generated
@Serializable
public data class GraphStoreCasesCasesItem(
    public val why: String,
    public val writes: List<GraphStoreCasesWritesItem>,
    public val reads: List<GraphStoreCasesReadsItem>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class GraphStoreCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<GraphStoreCasesCasesItem>,
)
