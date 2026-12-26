// Generated from the model of specs/src/resources/reader-cases.json; do not edit.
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

/** `read` of the model of ResourcesReaderCases. */
@Generated
@Serializable
public data class ResourcesReaderCasesRead(
    public val why: String,
    public val resource: JsonElement,
    @Serializable(with = StatedJsonSerializer::class)
    public val primaryRepresentation: JsonElement? = null,
    public val primaryMediaType: String? = null,
    public val entityTypes: List<String>,
)

/** `reason` of the model of ResourcesReaderCases. */
@Generated
@Serializable
public enum class ResourcesReaderCasesReason(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("lacks")
    Lacks("lacks"),

    @SerialName("malformed")
    Malformed("malformed"),
}

/** `refused` of the model of ResourcesReaderCases. */
@Generated
@Serializable
public data class ResourcesReaderCasesRefused(
    public val why: String,
    public val resource: JsonElement,
    public val refused: Boolean,
    public val member: String,
    public val reason: ResourcesReaderCasesReason,
) {
    init {
        require(refused == true) { "ResourcesReaderCasesRefused states refused as true" }
    }
}

/** `cases_item` of the model of ResourcesReaderCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ResourcesReaderCasesCasesItemSerializer::class)
public sealed interface ResourcesReaderCasesCasesItem {
    /** The case Read: its payload, as `value`. */
    @Serializable(with = ResourcesReaderCasesCasesItem.Read.Serializer::class)
    public data class Read(public val value: ResourcesReaderCasesRead) : ResourcesReaderCasesCasesItem {
        internal object Serializer : WrapperSerializer<ResourcesReaderCasesCasesItem.Read, ResourcesReaderCasesRead>(ResourcesReaderCasesCasesItem.Read::class, ResourcesReaderCasesRead.serializer(), { ResourcesReaderCasesCasesItem.Read(it) }, ResourcesReaderCasesCasesItem.Read::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = ResourcesReaderCasesCasesItem.Refused.Serializer::class)
    public data class Refused(public val value: ResourcesReaderCasesRefused) : ResourcesReaderCasesCasesItem {
        internal object Serializer : WrapperSerializer<ResourcesReaderCasesCasesItem.Refused, ResourcesReaderCasesRefused>(ResourcesReaderCasesCasesItem.Refused::class, ResourcesReaderCasesRefused.serializer(), { ResourcesReaderCasesCasesItem.Refused(it) }, ResourcesReaderCasesCasesItem.Refused::value)
    }
}

internal object ResourcesReaderCasesCasesItemSerializer : SignatureUnionSerializer<ResourcesReaderCasesCasesItem>(
    ResourcesReaderCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "resource", "entityTypes"),
                allowed = listOf("why", "resource", "primaryRepresentation", "primaryMediaType", "entityTypes"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "resource", "refused", "member", "reason"),
                allowed = listOf("why", "resource", "refused", "member", "reason"),
                fixed = listOf("refused" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ResourcesReaderCasesCasesItem.Read.serializer(),
            ResourcesReaderCasesCasesItem.Refused.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ResourcesReaderCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<ResourcesReaderCasesCasesItem>,
)
