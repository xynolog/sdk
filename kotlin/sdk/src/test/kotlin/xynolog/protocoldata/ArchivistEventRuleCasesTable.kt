// Generated from the model of specs/src/archivist/event-rule-cases.json; do not edit.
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

/** `view` of the model of ArchivistEventRuleCases. */
@Generated
@Serializable
public data class ArchivistEventRuleCasesView(
    public val view: JsonElement,
)

/** `vocabulary` of the model of ArchivistEventRuleCases. */
@Generated
@Serializable
public data class ArchivistEventRuleCasesVocabulary(
    public val entityTypes: JsonElement,
    public val tagSchemas: JsonElement,
)

/** `conversation` of the model of ArchivistEventRuleCases. */
@Generated
@Serializable
public data class ArchivistEventRuleCasesConversation(
    public val conversation: JsonElement,
    public val runs: List<JsonElement>,
)

/** `misfit` of the model of ArchivistEventRuleCases. */
@Generated
@Serializable
public data class ArchivistEventRuleCasesMisfit(
    public val doesNotFit: Boolean,
) {
    init {
        require(doesNotFit == true) { "ArchivistEventRuleCasesMisfit states doesNotFit as true" }
    }
}

/** `comes_to` of the model of ArchivistEventRuleCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ArchivistEventRuleCasesComesToSerializer::class)
public sealed interface ArchivistEventRuleCasesComesTo {
    /** The case View: its payload, as `value`. */
    @Serializable(with = ArchivistEventRuleCasesComesTo.View.Serializer::class)
    public data class View(public val value: ArchivistEventRuleCasesView) : ArchivistEventRuleCasesComesTo {
        internal object Serializer : WrapperSerializer<ArchivistEventRuleCasesComesTo.View, ArchivistEventRuleCasesView>(ArchivistEventRuleCasesComesTo.View::class, ArchivistEventRuleCasesView.serializer(), { ArchivistEventRuleCasesComesTo.View(it) }, ArchivistEventRuleCasesComesTo.View::value)
    }

    /** The case Vocabulary: its payload, as `value`. */
    @Serializable(with = ArchivistEventRuleCasesComesTo.Vocabulary.Serializer::class)
    public data class Vocabulary(public val value: ArchivistEventRuleCasesVocabulary) : ArchivistEventRuleCasesComesTo {
        internal object Serializer : WrapperSerializer<ArchivistEventRuleCasesComesTo.Vocabulary, ArchivistEventRuleCasesVocabulary>(ArchivistEventRuleCasesComesTo.Vocabulary::class, ArchivistEventRuleCasesVocabulary.serializer(), { ArchivistEventRuleCasesComesTo.Vocabulary(it) }, ArchivistEventRuleCasesComesTo.Vocabulary::value)
    }

    /** The case Conversation: its payload, as `value`. */
    @Serializable(with = ArchivistEventRuleCasesComesTo.Conversation.Serializer::class)
    public data class Conversation(public val value: ArchivistEventRuleCasesConversation) : ArchivistEventRuleCasesComesTo {
        internal object Serializer : WrapperSerializer<ArchivistEventRuleCasesComesTo.Conversation, ArchivistEventRuleCasesConversation>(ArchivistEventRuleCasesComesTo.Conversation::class, ArchivistEventRuleCasesConversation.serializer(), { ArchivistEventRuleCasesComesTo.Conversation(it) }, ArchivistEventRuleCasesComesTo.Conversation::value)
    }

    /** The case Misfit: its payload, as `value`. */
    @Serializable(with = ArchivistEventRuleCasesComesTo.Misfit.Serializer::class)
    public data class Misfit(public val value: ArchivistEventRuleCasesMisfit) : ArchivistEventRuleCasesComesTo {
        internal object Serializer : WrapperSerializer<ArchivistEventRuleCasesComesTo.Misfit, ArchivistEventRuleCasesMisfit>(ArchivistEventRuleCasesComesTo.Misfit::class, ArchivistEventRuleCasesMisfit.serializer(), { ArchivistEventRuleCasesComesTo.Misfit(it) }, ArchivistEventRuleCasesComesTo.Misfit::value)
    }
}

internal object ArchivistEventRuleCasesComesToSerializer : SignatureUnionSerializer<ArchivistEventRuleCasesComesTo>(
    ArchivistEventRuleCasesComesTo::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("view"),
                allowed = listOf("view"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("entityTypes", "tagSchemas"),
                allowed = listOf("entityTypes", "tagSchemas"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("conversation", "runs"),
                allowed = listOf("conversation", "runs"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("doesNotFit"),
                allowed = listOf("doesNotFit"),
                fixed = listOf("doesNotFit" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ArchivistEventRuleCasesComesTo.View.serializer(),
            ArchivistEventRuleCasesComesTo.Vocabulary.serializer(),
            ArchivistEventRuleCasesComesTo.Conversation.serializer(),
            ArchivistEventRuleCasesComesTo.Misfit.serializer(),
        )
    },
)

/** `cases_item` of the model of ArchivistEventRuleCases. */
@Generated
@Serializable
public data class ArchivistEventRuleCasesCasesItem(
    public val why: String,
    public val events: List<JsonElement>,
    public val comesTo: ArchivistEventRuleCasesComesTo,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ArchivistEventRuleCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<ArchivistEventRuleCasesCasesItem>,
)
