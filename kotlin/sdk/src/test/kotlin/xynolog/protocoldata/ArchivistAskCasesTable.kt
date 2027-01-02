// Generated from the model of specs/src/archivist/ask-cases.json; do not edit.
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

/** `asked` of the model of ArchivistAskCases. */
@Generated
@Serializable
public data class ArchivistAskCasesAsked(
    public val operation: String,
    public val userId: String,
    public val payload: JsonElement,
)

/** `recorded_item` of the model of ArchivistAskCases. */
@Generated
@Serializable
public data class ArchivistAskCasesRecordedItem(
    public val type: String,
    public val userId: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val instrument: JsonElement? = null,
    public val payload: JsonElement,
)

/** `recorded` of the model of ArchivistAskCases. */
@Generated
@Serializable
public data class ArchivistAskCasesRecorded(
    public val recorded: List<ArchivistAskCasesRecordedItem>,
)

/** `refused` of the model of ArchivistAskCases. */
@Generated
@Serializable
public data class ArchivistAskCasesRefused(
    public val refusal: String,
    public val filled: Map<String, String>,
)

/** `comes_to` of the model of ArchivistAskCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ArchivistAskCasesComesToSerializer::class)
public sealed interface ArchivistAskCasesComesTo {
    /** The case Recorded: its payload, as `value`. */
    @Serializable(with = ArchivistAskCasesComesTo.Recorded.Serializer::class)
    public data class Recorded(public val value: ArchivistAskCasesRecorded) : ArchivistAskCasesComesTo {
        internal object Serializer : WrapperSerializer<ArchivistAskCasesComesTo.Recorded, ArchivistAskCasesRecorded>(ArchivistAskCasesComesTo.Recorded::class, ArchivistAskCasesRecorded.serializer(), { ArchivistAskCasesComesTo.Recorded(it) }, ArchivistAskCasesComesTo.Recorded::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = ArchivistAskCasesComesTo.Refused.Serializer::class)
    public data class Refused(public val value: ArchivistAskCasesRefused) : ArchivistAskCasesComesTo {
        internal object Serializer : WrapperSerializer<ArchivistAskCasesComesTo.Refused, ArchivistAskCasesRefused>(ArchivistAskCasesComesTo.Refused::class, ArchivistAskCasesRefused.serializer(), { ArchivistAskCasesComesTo.Refused(it) }, ArchivistAskCasesComesTo.Refused::value)
    }
}

internal object ArchivistAskCasesComesToSerializer : SignatureUnionSerializer<ArchivistAskCasesComesTo>(
    ArchivistAskCasesComesTo::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("recorded"),
                allowed = listOf("recorded"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("refusal", "filled"),
                allowed = listOf("refusal", "filled"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ArchivistAskCasesComesTo.Recorded.serializer(),
            ArchivistAskCasesComesTo.Refused.serializer(),
        )
    },
)

/** `cases_item` of the model of ArchivistAskCases. */
@Generated
@Serializable
public data class ArchivistAskCasesCasesItem(
    public val why: String,
    public val events: List<JsonElement>,
    public val asked: ArchivistAskCasesAsked,
    public val comesTo: ArchivistAskCasesComesTo,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ArchivistAskCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val resources: List<JsonElement>,
    public val cases: List<ArchivistAskCasesCasesItem>,
)
