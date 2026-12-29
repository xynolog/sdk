// Generated from the model of specs/src/archivist/accept-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Literal
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `representation_rel` of the model of ArchivistAcceptCases. */
@Generated
@Serializable
public enum class ArchivistAcceptCasesRepresentationRel(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("display")
    Display("display"),

    @SerialName("source")
    Source("source"),

    @SerialName("thumbnail")
    Thumbnail("thumbnail"),

    @SerialName("preview")
    Preview("preview"),

    @SerialName("optimized")
    Optimized("optimized"),

    @SerialName("anchored-text")
    AnchoredText("anchored-text"),

    @SerialName("other")
    Other("other"),
}

/** `representations_item` of the model of ArchivistAcceptCases. */
@Generated
@Serializable
public data class ArchivistAcceptCasesRepresentationsItem(
    public val name: String,
    public val rel: ArchivistAcceptCasesRepresentationRel,
    public val mediaType: String,
)

/** `given` of the model of ArchivistAcceptCases. */
@Generated
@Serializable
public data class ArchivistAcceptCasesGiven(
    public val given: String,
)

/** `described` of the model of ArchivistAcceptCases. */
@Generated
@Serializable
public data class ArchivistAcceptCasesDescribed(
    public val described: Boolean,
) {
    init {
        require(described == true) { "ArchivistAcceptCasesDescribed states described as true" }
    }
}

/** `representation_not_acceptable_code` of the model of ArchivistAcceptCases. */
@Generated
@Serializable
public enum class ArchivistAcceptCasesRepresentationNotAcceptableCode(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("not-yet")
    NotYet("not-yet"),

    @SerialName("no-such-type")
    NoSuchType("no-such-type"),
}

/** `refused` of the model of ArchivistAcceptCases. */
@Generated
@Serializable
public data class ArchivistAcceptCasesRefused(
    public val refused: ArchivistAcceptCasesRepresentationNotAcceptableCode,
)

/** `answer` of the model of ArchivistAcceptCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ArchivistAcceptCasesAnswerSerializer::class)
public sealed interface ArchivistAcceptCasesAnswer {
    /** The case Given: its payload, as `value`. */
    @Serializable(with = ArchivistAcceptCasesAnswer.Given.Serializer::class)
    public data class Given(public val value: ArchivistAcceptCasesGiven) : ArchivistAcceptCasesAnswer {
        internal object Serializer : WrapperSerializer<ArchivistAcceptCasesAnswer.Given, ArchivistAcceptCasesGiven>(ArchivistAcceptCasesAnswer.Given::class, ArchivistAcceptCasesGiven.serializer(), { ArchivistAcceptCasesAnswer.Given(it) }, ArchivistAcceptCasesAnswer.Given::value)
    }

    /** The case Described: its payload, as `value`. */
    @Serializable(with = ArchivistAcceptCasesAnswer.Described.Serializer::class)
    public data class Described(public val value: ArchivistAcceptCasesDescribed) : ArchivistAcceptCasesAnswer {
        internal object Serializer : WrapperSerializer<ArchivistAcceptCasesAnswer.Described, ArchivistAcceptCasesDescribed>(ArchivistAcceptCasesAnswer.Described::class, ArchivistAcceptCasesDescribed.serializer(), { ArchivistAcceptCasesAnswer.Described(it) }, ArchivistAcceptCasesAnswer.Described::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = ArchivistAcceptCasesAnswer.Refused.Serializer::class)
    public data class Refused(public val value: ArchivistAcceptCasesRefused) : ArchivistAcceptCasesAnswer {
        internal object Serializer : WrapperSerializer<ArchivistAcceptCasesAnswer.Refused, ArchivistAcceptCasesRefused>(ArchivistAcceptCasesAnswer.Refused::class, ArchivistAcceptCasesRefused.serializer(), { ArchivistAcceptCasesAnswer.Refused(it) }, ArchivistAcceptCasesAnswer.Refused::value)
    }
}

internal object ArchivistAcceptCasesAnswerSerializer : SignatureUnionSerializer<ArchivistAcceptCasesAnswer>(
    ArchivistAcceptCasesAnswer::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("given"),
                allowed = listOf("given"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("described"),
                allowed = listOf("described"),
                fixed = listOf("described" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("refused"),
                allowed = listOf("refused"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ArchivistAcceptCasesAnswer.Given.serializer(),
            ArchivistAcceptCasesAnswer.Described.serializer(),
            ArchivistAcceptCasesAnswer.Refused.serializer(),
        )
    },
)

/** `cases_item` of the model of ArchivistAcceptCases. */
@Generated
@Serializable
public data class ArchivistAcceptCasesCasesItem(
    public val why: String,
    public val representations: List<ArchivistAcceptCasesRepresentationsItem>,
    public val accept: List<String>,
    public val answer: ArchivistAcceptCasesAnswer,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ArchivistAcceptCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<ArchivistAcceptCasesCasesItem>,
)
