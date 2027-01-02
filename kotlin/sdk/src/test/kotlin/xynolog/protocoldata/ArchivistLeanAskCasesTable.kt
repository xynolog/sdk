// Generated from the model of specs/src/archivist/lean-ask-cases.json; do not edit.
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

/** `archivist_ask_cases_asked` of the model of ArchivistLeanAskCases. */
@Generated
@Serializable
public data class ArchivistLeanAskCasesArchivistAskCasesAsked(
    public val operation: String,
    public val userId: String,
    public val payload: JsonElement,
)

/** `archivist_ask_cases_recorded_item` of the model of ArchivistLeanAskCases. */
@Generated
@Serializable
public data class ArchivistLeanAskCasesArchivistAskCasesRecordedItem(
    public val type: String,
    public val userId: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val instrument: JsonElement? = null,
    public val payload: JsonElement,
)

/** `recorded` of the model of ArchivistLeanAskCases. */
@Generated
@Serializable
public data class ArchivistLeanAskCasesRecorded(
    public val recorded: List<ArchivistLeanAskCasesArchivistAskCasesRecordedItem>,
)

/** `refused` of the model of ArchivistLeanAskCases. */
@Generated
@Serializable
public data class ArchivistLeanAskCasesRefused(
    public val refusal: String,
    public val filled: Map<String, String>,
)

/** `archivist_ask_cases_comes_to` of the model of ArchivistLeanAskCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ArchivistLeanAskCasesArchivistAskCasesComesToSerializer::class)
public sealed interface ArchivistLeanAskCasesArchivistAskCasesComesTo {
    /** The case Recorded: its payload, as `value`. */
    @Serializable(with = ArchivistLeanAskCasesArchivistAskCasesComesTo.Recorded.Serializer::class)
    public data class Recorded(public val value: ArchivistLeanAskCasesRecorded) : ArchivistLeanAskCasesArchivistAskCasesComesTo {
        internal object Serializer : WrapperSerializer<ArchivistLeanAskCasesArchivistAskCasesComesTo.Recorded, ArchivistLeanAskCasesRecorded>(ArchivistLeanAskCasesArchivistAskCasesComesTo.Recorded::class, ArchivistLeanAskCasesRecorded.serializer(), { ArchivistLeanAskCasesArchivistAskCasesComesTo.Recorded(it) }, ArchivistLeanAskCasesArchivistAskCasesComesTo.Recorded::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = ArchivistLeanAskCasesArchivistAskCasesComesTo.Refused.Serializer::class)
    public data class Refused(public val value: ArchivistLeanAskCasesRefused) : ArchivistLeanAskCasesArchivistAskCasesComesTo {
        internal object Serializer : WrapperSerializer<ArchivistLeanAskCasesArchivistAskCasesComesTo.Refused, ArchivistLeanAskCasesRefused>(ArchivistLeanAskCasesArchivistAskCasesComesTo.Refused::class, ArchivistLeanAskCasesRefused.serializer(), { ArchivistLeanAskCasesArchivistAskCasesComesTo.Refused(it) }, ArchivistLeanAskCasesArchivistAskCasesComesTo.Refused::value)
    }
}

internal object ArchivistLeanAskCasesArchivistAskCasesComesToSerializer : SignatureUnionSerializer<ArchivistLeanAskCasesArchivistAskCasesComesTo>(
    ArchivistLeanAskCasesArchivistAskCasesComesTo::class,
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
            ArchivistLeanAskCasesArchivistAskCasesComesTo.Recorded.serializer(),
            ArchivistLeanAskCasesArchivistAskCasesComesTo.Refused.serializer(),
        )
    },
)

/** `cases_item` of the model of ArchivistLeanAskCases. */
@Generated
@Serializable
public data class ArchivistLeanAskCasesCasesItem(
    public val why: String,
    public val axioms: List<String>,
    public val events: List<JsonElement>,
    public val asked: ArchivistLeanAskCasesArchivistAskCasesAsked,
    public val comesTo: ArchivistLeanAskCasesArchivistAskCasesComesTo,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ArchivistLeanAskCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<ArchivistLeanAskCasesCasesItem>,
)
