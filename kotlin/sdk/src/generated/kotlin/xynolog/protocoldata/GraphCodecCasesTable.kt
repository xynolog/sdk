// Generated from the model of specs/src/graph/codec-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonElement
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `motivation` of the model of GraphCodecCases. */
@Generated
@Serializable
public enum class GraphCodecCasesMotivation(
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

/** `properties` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesProperties(
    public val id: String,
    public val resourceId: String,
    public val type: String,
    public val motivation: GraphCodecCasesMotivation,
    public val created: String,
    public val modified: String? = null,
    public val exact: String? = null,
    public val source: String? = null,
)

/** `instrument` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesInstrument(
    public val name: String,
    public val provider: String? = null,
    public val version: String? = null,
    @Serializable(with = StatedJsonSerializer::class)
    public val settings: JsonElement? = null,
)

/** `json` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesJson(
    public val creator: JsonElement,
    @Serializable(with = StatedJsonSerializer::class)
    public val selector: JsonElement? = null,
    @Serializable(with = StatedJsonSerializer::class)
    public val generator: JsonElement? = null,
    public val instrument: List<GraphCodecCasesInstrument>? = null,
)

/** `annotation_stored` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesAnnotationStored(
    public val annotation: JsonElement,
    public val properties: GraphCodecCasesProperties,
    public val json: GraphCodecCasesJson,
    public val tags: List<String>,
    public val linksTo: String?,
    public val holds: JsonElement,
)

/** `read_properties` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesReadProperties(
    public val id: String? = null,
    public val resourceId: String? = null,
    public val type: String,
    public val motivation: GraphCodecCasesMotivation? = null,
    public val created: String? = null,
    public val modified: String? = null,
    public val source: String? = null,
    public val exact: String? = null,
    public val selector: String? = null,
    public val creator: String? = null,
    public val generator: String? = null,
    public val instrument: String? = null,
)

/** `read` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesRead(
    public val properties: GraphCodecCasesReadProperties,
    public val tags: List<String>,
    public val annotation: JsonElement,
)

/** `refused` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesRefused(
    public val properties: GraphCodecCasesReadProperties,
    public val tags: List<String>,
    public val refused: String,
)

/** `annotation_read` of the model of GraphCodecCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = GraphCodecCasesAnnotationReadSerializer::class)
public sealed interface GraphCodecCasesAnnotationRead {
    /** The case Read: its payload, as `value`. */
    @Serializable(with = GraphCodecCasesAnnotationRead.Read.Serializer::class)
    public data class Read(public val value: GraphCodecCasesRead) : GraphCodecCasesAnnotationRead {
        internal object Serializer : WrapperSerializer<GraphCodecCasesAnnotationRead.Read, GraphCodecCasesRead>(GraphCodecCasesAnnotationRead.Read::class, GraphCodecCasesRead.serializer(), { GraphCodecCasesAnnotationRead.Read(it) }, GraphCodecCasesAnnotationRead.Read::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = GraphCodecCasesAnnotationRead.Refused.Serializer::class)
    public data class Refused(public val value: GraphCodecCasesRefused) : GraphCodecCasesAnnotationRead {
        internal object Serializer : WrapperSerializer<GraphCodecCasesAnnotationRead.Refused, GraphCodecCasesRefused>(GraphCodecCasesAnnotationRead.Refused::class, GraphCodecCasesRefused.serializer(), { GraphCodecCasesAnnotationRead.Refused(it) }, GraphCodecCasesAnnotationRead.Refused::value)
    }
}

internal object GraphCodecCasesAnnotationReadSerializer : SignatureUnionSerializer<GraphCodecCasesAnnotationRead>(
    GraphCodecCasesAnnotationRead::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("properties", "tags", "annotation"),
                allowed = listOf("properties", "tags", "annotation"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("properties", "tags", "refused"),
                allowed = listOf("properties", "tags", "refused"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            GraphCodecCasesAnnotationRead.Read.serializer(),
            GraphCodecCasesAnnotationRead.Refused.serializer(),
        )
    },
)

/** `updates` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesUpdates(
    public val body: List<JsonElement>? = null,
    public val modified: String? = null,
    @Serializable(with = StatedJsonSerializer::class)
    public val target: JsonElement? = null,
    public val id: String? = null,
)

/** `updated` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesUpdated(
    public val current: JsonElement,
    public val updates: GraphCodecCasesUpdates,
    public val annotation: JsonElement,
)

/** `annotation_updated_refused` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesAnnotationUpdatedRefused(
    public val current: JsonElement,
    public val updates: GraphCodecCasesUpdates,
    public val refused: String,
)

/** `annotation_updated` of the model of GraphCodecCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = GraphCodecCasesAnnotationUpdatedSerializer::class)
public sealed interface GraphCodecCasesAnnotationUpdated {
    /** The case Updated: its payload, as `value`. */
    @Serializable(with = GraphCodecCasesAnnotationUpdated.Updated.Serializer::class)
    public data class Updated(public val value: GraphCodecCasesUpdated) : GraphCodecCasesAnnotationUpdated {
        internal object Serializer : WrapperSerializer<GraphCodecCasesAnnotationUpdated.Updated, GraphCodecCasesUpdated>(GraphCodecCasesAnnotationUpdated.Updated::class, GraphCodecCasesUpdated.serializer(), { GraphCodecCasesAnnotationUpdated.Updated(it) }, GraphCodecCasesAnnotationUpdated.Updated::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = GraphCodecCasesAnnotationUpdated.Refused.Serializer::class)
    public data class Refused(public val value: GraphCodecCasesAnnotationUpdatedRefused) : GraphCodecCasesAnnotationUpdated {
        internal object Serializer : WrapperSerializer<GraphCodecCasesAnnotationUpdated.Refused, GraphCodecCasesAnnotationUpdatedRefused>(GraphCodecCasesAnnotationUpdated.Refused::class, GraphCodecCasesAnnotationUpdatedRefused.serializer(), { GraphCodecCasesAnnotationUpdated.Refused(it) }, GraphCodecCasesAnnotationUpdated.Refused::value)
    }
}

internal object GraphCodecCasesAnnotationUpdatedSerializer : SignatureUnionSerializer<GraphCodecCasesAnnotationUpdated>(
    GraphCodecCasesAnnotationUpdated::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("current", "updates", "annotation"),
                allowed = listOf("current", "updates", "annotation"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("current", "updates", "refused"),
                allowed = listOf("current", "updates", "refused"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            GraphCodecCasesAnnotationUpdated.Updated.serializer(),
            GraphCodecCasesAnnotationUpdated.Refused.serializer(),
        )
    },
)

/** `made_as` of the model of GraphCodecCases. */
@Generated
@Serializable
public enum class GraphCodecCasesMadeAs(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("message")
    Message("message"),

    @SerialName("instructions")
    Instructions("instructions"),

    @SerialName("tool-definitions")
    ToolDefinitions("tool-definitions"),
}

/** `stored_properties` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesStoredProperties(
    public val id: String,
    public val name: String,
    public val entityTypes: List<String>,
    public val format: String,
    public val archived: Boolean,
    public val created: String,
    public val contentChecksum: String,
    public val storageUri: String? = null,
    public val madeAs: GraphCodecCasesMadeAs? = null,
)

/** `stored_json` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesStoredJson(
    public val creator: JsonElement,
)

/** `stored` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesStored(
    public val resource: JsonElement,
    public val properties: GraphCodecCasesStoredProperties,
    public val json: GraphCodecCasesStoredJson,
    public val holds: JsonElement,
)

/** `resource_stored_refused` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesResourceStoredRefused(
    public val resource: JsonElement,
    public val refused: String,
)

/** `resource_stored` of the model of GraphCodecCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = GraphCodecCasesResourceStoredSerializer::class)
public sealed interface GraphCodecCasesResourceStored {
    /** The case Stored: its payload, as `value`. */
    @Serializable(with = GraphCodecCasesResourceStored.Stored.Serializer::class)
    public data class Stored(public val value: GraphCodecCasesStored) : GraphCodecCasesResourceStored {
        internal object Serializer : WrapperSerializer<GraphCodecCasesResourceStored.Stored, GraphCodecCasesStored>(GraphCodecCasesResourceStored.Stored::class, GraphCodecCasesStored.serializer(), { GraphCodecCasesResourceStored.Stored(it) }, GraphCodecCasesResourceStored.Stored::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = GraphCodecCasesResourceStored.Refused.Serializer::class)
    public data class Refused(public val value: GraphCodecCasesResourceStoredRefused) : GraphCodecCasesResourceStored {
        internal object Serializer : WrapperSerializer<GraphCodecCasesResourceStored.Refused, GraphCodecCasesResourceStoredRefused>(GraphCodecCasesResourceStored.Refused::class, GraphCodecCasesResourceStoredRefused.serializer(), { GraphCodecCasesResourceStored.Refused(it) }, GraphCodecCasesResourceStored.Refused::value)
    }
}

internal object GraphCodecCasesResourceStoredSerializer : SignatureUnionSerializer<GraphCodecCasesResourceStored>(
    GraphCodecCasesResourceStored::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("resource", "properties", "json", "holds"),
                allowed = listOf("resource", "properties", "json", "holds"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("resource", "refused"),
                allowed = listOf("resource", "refused"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            GraphCodecCasesResourceStored.Stored.serializer(),
            GraphCodecCasesResourceStored.Refused.serializer(),
        )
    },
)

/** `resource_read_read_properties` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesResourceReadReadProperties(
    public val id: String? = null,
    public val name: String? = null,
    public val entityTypes: List<String>? = null,
    public val format: String? = null,
    public val archived: Boolean? = null,
    public val created: String? = null,
    public val contentChecksum: String? = null,
    public val storageUri: String,
    public val madeAs: GraphCodecCasesMadeAs? = null,
    public val creator: String? = null,
)

/** `resource_read_read` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesResourceReadRead(
    public val properties: GraphCodecCasesResourceReadReadProperties,
    public val resource: JsonElement,
)

/** `resource_read_refused` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesResourceReadRefused(
    public val properties: GraphCodecCasesResourceReadReadProperties,
    public val refused: String,
)

/** `resource_read` of the model of GraphCodecCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = GraphCodecCasesResourceReadSerializer::class)
public sealed interface GraphCodecCasesResourceRead {
    /** The case Read: its payload, as `value`. */
    @Serializable(with = GraphCodecCasesResourceRead.Read.Serializer::class)
    public data class Read(public val value: GraphCodecCasesResourceReadRead) : GraphCodecCasesResourceRead {
        internal object Serializer : WrapperSerializer<GraphCodecCasesResourceRead.Read, GraphCodecCasesResourceReadRead>(GraphCodecCasesResourceRead.Read::class, GraphCodecCasesResourceReadRead.serializer(), { GraphCodecCasesResourceRead.Read(it) }, GraphCodecCasesResourceRead.Read::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = GraphCodecCasesResourceRead.Refused.Serializer::class)
    public data class Refused(public val value: GraphCodecCasesResourceReadRefused) : GraphCodecCasesResourceRead {
        internal object Serializer : WrapperSerializer<GraphCodecCasesResourceRead.Refused, GraphCodecCasesResourceReadRefused>(GraphCodecCasesResourceRead.Refused::class, GraphCodecCasesResourceReadRefused.serializer(), { GraphCodecCasesResourceRead.Refused(it) }, GraphCodecCasesResourceRead.Refused::value)
    }
}

internal object GraphCodecCasesResourceReadSerializer : SignatureUnionSerializer<GraphCodecCasesResourceRead>(
    GraphCodecCasesResourceRead::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("properties", "resource"),
                allowed = listOf("properties", "resource"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("properties", "refused"),
                allowed = listOf("properties", "refused"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            GraphCodecCasesResourceRead.Read.serializer(),
            GraphCodecCasesResourceRead.Refused.serializer(),
        )
    },
)

/** `conversation_stored_properties` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesConversationStoredProperties(
    public val id: String,
    public val created: String,
)

/** `conversation_stored` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesConversationStored(
    public val conversationId: String,
    public val began: String,
    public val properties: GraphCodecCasesConversationStoredProperties,
)

/** `turn_stored_properties` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesTurnStoredProperties(
    public val id: String,
    public val conversationId: String,
    public val turnId: String,
)

/** `turn_stored` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesTurnStored(
    public val conversationId: String,
    public val turnId: String,
    public val properties: GraphCodecCasesTurnStoredProperties,
)

/** `cases_item` of the model of GraphCodecCases. */
@Generated
@Serializable
public data class GraphCodecCasesCasesItem(
    public val why: String,
    public val annotationStored: GraphCodecCasesAnnotationStored? = null,
    public val annotationRead: GraphCodecCasesAnnotationRead? = null,
    public val annotationUpdated: GraphCodecCasesAnnotationUpdated? = null,
    public val resourceStored: GraphCodecCasesResourceStored? = null,
    public val resourceRead: GraphCodecCasesResourceRead? = null,
    public val conversationStored: GraphCodecCasesConversationStored? = null,
    public val turnStored: GraphCodecCasesTurnStored? = null,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class GraphCodecCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<GraphCodecCasesCasesItem>,
)
