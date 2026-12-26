// Generated from the model of specs/src/identifiers/link-cases.json; do not edit.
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

/** `knowledge_base` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public data class IdentifiersLinkCasesKnowledgeBase(
    public val kind: String,
) {
    init {
        require(kind == "knowledge-base") { "IdentifiersLinkCasesKnowledgeBase states kind as \"knowledge-base\"" }
    }
}

/** `resource` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public data class IdentifiersLinkCasesResource(
    public val kind: String,
    public val resourceId: String,
) {
    init {
        require(kind == "resource") { "IdentifiersLinkCasesResource states kind as \"resource\"" }
    }
}

/** `annotation` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public data class IdentifiersLinkCasesAnnotation(
    public val kind: String,
    public val resourceId: String,
    public val annotationId: String,
) {
    init {
        require(kind == "annotation") { "IdentifiersLinkCasesAnnotation states kind as \"annotation\"" }
    }
}

/** `vocabulary` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public data class IdentifiersLinkCasesVocabulary(
    public val kind: String,
) {
    init {
        require(kind == "vocabulary") { "IdentifiersLinkCasesVocabulary states kind as \"vocabulary\"" }
    }
}

/** `principal` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public data class IdentifiersLinkCasesPrincipal(
    public val kind: String,
    public val principalDid: String,
) {
    init {
        require(kind == "principal") { "IdentifiersLinkCasesPrincipal states kind as \"principal\"" }
    }
}

/** `conversation` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public data class IdentifiersLinkCasesConversation(
    public val kind: String,
    public val conversationId: String,
) {
    init {
        require(kind == "conversation") { "IdentifiersLinkCasesConversation states kind as \"conversation\"" }
    }
}

/** `names` of the model of IdentifiersLinkCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = IdentifiersLinkCasesNamesSerializer::class)
public sealed interface IdentifiersLinkCasesNames {
    /** The case Knowledge_base: its payload, as `value`. */
    @Serializable(with = IdentifiersLinkCasesNames.KnowledgeBase.Serializer::class)
    public data class KnowledgeBase(public val value: IdentifiersLinkCasesKnowledgeBase) : IdentifiersLinkCasesNames {
        internal object Serializer : WrapperSerializer<IdentifiersLinkCasesNames.KnowledgeBase, IdentifiersLinkCasesKnowledgeBase>(IdentifiersLinkCasesNames.KnowledgeBase::class, IdentifiersLinkCasesKnowledgeBase.serializer(), { IdentifiersLinkCasesNames.KnowledgeBase(it) }, IdentifiersLinkCasesNames.KnowledgeBase::value)
    }

    /** The case Resource: its payload, as `value`. */
    @Serializable(with = IdentifiersLinkCasesNames.Resource.Serializer::class)
    public data class Resource(public val value: IdentifiersLinkCasesResource) : IdentifiersLinkCasesNames {
        internal object Serializer : WrapperSerializer<IdentifiersLinkCasesNames.Resource, IdentifiersLinkCasesResource>(IdentifiersLinkCasesNames.Resource::class, IdentifiersLinkCasesResource.serializer(), { IdentifiersLinkCasesNames.Resource(it) }, IdentifiersLinkCasesNames.Resource::value)
    }

    /** The case Annotation: its payload, as `value`. */
    @Serializable(with = IdentifiersLinkCasesNames.Annotation.Serializer::class)
    public data class Annotation(public val value: IdentifiersLinkCasesAnnotation) : IdentifiersLinkCasesNames {
        internal object Serializer : WrapperSerializer<IdentifiersLinkCasesNames.Annotation, IdentifiersLinkCasesAnnotation>(IdentifiersLinkCasesNames.Annotation::class, IdentifiersLinkCasesAnnotation.serializer(), { IdentifiersLinkCasesNames.Annotation(it) }, IdentifiersLinkCasesNames.Annotation::value)
    }

    /** The case Vocabulary: its payload, as `value`. */
    @Serializable(with = IdentifiersLinkCasesNames.Vocabulary.Serializer::class)
    public data class Vocabulary(public val value: IdentifiersLinkCasesVocabulary) : IdentifiersLinkCasesNames {
        internal object Serializer : WrapperSerializer<IdentifiersLinkCasesNames.Vocabulary, IdentifiersLinkCasesVocabulary>(IdentifiersLinkCasesNames.Vocabulary::class, IdentifiersLinkCasesVocabulary.serializer(), { IdentifiersLinkCasesNames.Vocabulary(it) }, IdentifiersLinkCasesNames.Vocabulary::value)
    }

    /** The case Principal: its payload, as `value`. */
    @Serializable(with = IdentifiersLinkCasesNames.Principal.Serializer::class)
    public data class Principal(public val value: IdentifiersLinkCasesPrincipal) : IdentifiersLinkCasesNames {
        internal object Serializer : WrapperSerializer<IdentifiersLinkCasesNames.Principal, IdentifiersLinkCasesPrincipal>(IdentifiersLinkCasesNames.Principal::class, IdentifiersLinkCasesPrincipal.serializer(), { IdentifiersLinkCasesNames.Principal(it) }, IdentifiersLinkCasesNames.Principal::value)
    }

    /** The case Conversation: its payload, as `value`. */
    @Serializable(with = IdentifiersLinkCasesNames.Conversation.Serializer::class)
    public data class Conversation(public val value: IdentifiersLinkCasesConversation) : IdentifiersLinkCasesNames {
        internal object Serializer : WrapperSerializer<IdentifiersLinkCasesNames.Conversation, IdentifiersLinkCasesConversation>(IdentifiersLinkCasesNames.Conversation::class, IdentifiersLinkCasesConversation.serializer(), { IdentifiersLinkCasesNames.Conversation(it) }, IdentifiersLinkCasesNames.Conversation::value)
    }
}

internal object IdentifiersLinkCasesNamesSerializer : SignatureUnionSerializer<IdentifiersLinkCasesNames>(
    IdentifiersLinkCasesNames::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind"),
                allowed = listOf("kind"),
                fixed = listOf("kind" to listOf(Literal.Text("knowledge-base"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "resourceId"),
                allowed = listOf("kind", "resourceId"),
                fixed = listOf("kind" to listOf(Literal.Text("resource"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "resourceId", "annotationId"),
                allowed = listOf("kind", "resourceId", "annotationId"),
                fixed = listOf("kind" to listOf(Literal.Text("annotation"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind"),
                allowed = listOf("kind"),
                fixed = listOf("kind" to listOf(Literal.Text("vocabulary"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "principalDid"),
                allowed = listOf("kind", "principalDid"),
                fixed = listOf("kind" to listOf(Literal.Text("principal"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "conversationId"),
                allowed = listOf("kind", "conversationId"),
                fixed = listOf("kind" to listOf(Literal.Text("conversation"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            IdentifiersLinkCasesNames.KnowledgeBase.serializer(),
            IdentifiersLinkCasesNames.Resource.serializer(),
            IdentifiersLinkCasesNames.Annotation.serializer(),
            IdentifiersLinkCasesNames.Vocabulary.serializer(),
            IdentifiersLinkCasesNames.Principal.serializer(),
            IdentifiersLinkCasesNames.Conversation.serializer(),
        )
    },
)

/** `links_item` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public data class IdentifiersLinkCasesLinksItem(
    public val why: String,
    public val link: String,
    public val knowledgeBase: String,
    public val names: IdentifiersLinkCasesNames,
)

/** `spellings_item` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public data class IdentifiersLinkCasesSpellingsItem(
    public val why: String,
    public val spelling: String,
    public val knowledgeBase: String,
    public val names: IdentifiersLinkCasesNames,
)

/** `refused_item` of the model of IdentifiersLinkCases. */
@Generated
@Serializable
public data class IdentifiersLinkCasesRefusedItem(
    public val why: String,
    public val link: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class IdentifiersLinkCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val links: List<IdentifiersLinkCasesLinksItem>,
    public val spellings: List<IdentifiersLinkCasesSpellingsItem>,
    public val refused: List<IdentifiersLinkCasesRefusedItem>,
)
