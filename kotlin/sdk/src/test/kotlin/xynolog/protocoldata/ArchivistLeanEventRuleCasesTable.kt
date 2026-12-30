// Generated from the model of specs/src/archivist/lean-event-rule-cases.json; do not edit.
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

/** `view` of the model of ArchivistLeanEventRuleCases. */
@Generated
@Serializable
public data class ArchivistLeanEventRuleCasesView(
    public val view: JsonElement,
)

/** `vocabulary` of the model of ArchivistLeanEventRuleCases. */
@Generated
@Serializable
public data class ArchivistLeanEventRuleCasesVocabulary(
    public val entityTypes: JsonElement,
    public val tagSchemas: JsonElement,
)

/** `conversation` of the model of ArchivistLeanEventRuleCases. */
@Generated
@Serializable
public data class ArchivistLeanEventRuleCasesConversation(
    public val conversation: JsonElement,
    public val runs: List<JsonElement>,
)

/** `misfit` of the model of ArchivistLeanEventRuleCases. */
@Generated
@Serializable
public data class ArchivistLeanEventRuleCasesMisfit(
    public val doesNotFit: Boolean,
) {
    init {
        require(doesNotFit == true) { "ArchivistLeanEventRuleCasesMisfit states doesNotFit as true" }
    }
}

/** `archivist_event_rule_cases_comes_to` of the model of ArchivistLeanEventRuleCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesToSerializer::class)
public sealed interface ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo {
    /** The case View: its payload, as `value`. */
    @Serializable(with = ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.View.Serializer::class)
    public data class View(public val value: ArchivistLeanEventRuleCasesView) : ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo {
        internal object Serializer : WrapperSerializer<ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.View, ArchivistLeanEventRuleCasesView>(ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.View::class, ArchivistLeanEventRuleCasesView.serializer(), { ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.View(it) }, ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.View::value)
    }

    /** The case Vocabulary: its payload, as `value`. */
    @Serializable(with = ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Vocabulary.Serializer::class)
    public data class Vocabulary(public val value: ArchivistLeanEventRuleCasesVocabulary) : ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo {
        internal object Serializer : WrapperSerializer<ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Vocabulary, ArchivistLeanEventRuleCasesVocabulary>(ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Vocabulary::class, ArchivistLeanEventRuleCasesVocabulary.serializer(), { ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Vocabulary(it) }, ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Vocabulary::value)
    }

    /** The case Conversation: its payload, as `value`. */
    @Serializable(with = ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Conversation.Serializer::class)
    public data class Conversation(public val value: ArchivistLeanEventRuleCasesConversation) : ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo {
        internal object Serializer : WrapperSerializer<ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Conversation, ArchivistLeanEventRuleCasesConversation>(ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Conversation::class, ArchivistLeanEventRuleCasesConversation.serializer(), { ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Conversation(it) }, ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Conversation::value)
    }

    /** The case Misfit: its payload, as `value`. */
    @Serializable(with = ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Misfit.Serializer::class)
    public data class Misfit(public val value: ArchivistLeanEventRuleCasesMisfit) : ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo {
        internal object Serializer : WrapperSerializer<ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Misfit, ArchivistLeanEventRuleCasesMisfit>(ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Misfit::class, ArchivistLeanEventRuleCasesMisfit.serializer(), { ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Misfit(it) }, ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Misfit::value)
    }
}

internal object ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesToSerializer : SignatureUnionSerializer<ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo>(
    ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo::class,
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
            ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.View.serializer(),
            ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Vocabulary.serializer(),
            ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Conversation.serializer(),
            ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo.Misfit.serializer(),
        )
    },
)

/** `cases_item` of the model of ArchivistLeanEventRuleCases. */
@Generated
@Serializable
public data class ArchivistLeanEventRuleCasesCasesItem(
    public val why: String,
    public val axioms: List<String>,
    public val events: List<JsonElement>,
    public val comesTo: ArchivistLeanEventRuleCasesArchivistEventRuleCasesComesTo,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ArchivistLeanEventRuleCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<ArchivistLeanEventRuleCasesCasesItem>,
)
