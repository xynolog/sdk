// Generated from the model of specs/src/librarian/prompt-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonElement
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Literal
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WireNumber
import xynolog.types.WrapperSerializer

/** `elements` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public data class LibrarianPromptCasesElements(
    public val score: JsonElement,
    @SerialName("reference-suggestions")
    public val referenceSuggestions: JsonElement,
)

/** `motivation` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public enum class LibrarianPromptCasesMotivation(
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

/** `candidates_item` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public data class LibrarianPromptCasesCandidatesItem(
    public val id: String,
    public val name: String,
    public val entityTypes: List<String>,
)

/** `from` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public data class LibrarianPromptCasesFrom(
    public val selected: String? = null,
    public val hint: String? = null,
    public val motivation: LibrarianPromptCasesMotivation,
    public val source: String,
    public val body: String? = null,
    public val entityTypes: List<String>,
    public val connected: List<String>,
    public val relationship: String? = null,
    public val candidates: List<LibrarianPromptCasesCandidatesItem>,
)

/** `object_` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public data class LibrarianPromptCasesObject(
    public val repeat: String,
    public val times: Long,
)

/** `text_item` of the model of LibrarianPromptCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianPromptCasesTextItemSerializer::class)
public sealed interface LibrarianPromptCasesTextItem {
    /** The case String: its payload, as `value`. */
    @Serializable(with = LibrarianPromptCasesTextItem.String.Serializer::class)
    public data class String(public val value: kotlin.String) : LibrarianPromptCasesTextItem {
        internal object Serializer : WrapperSerializer<LibrarianPromptCasesTextItem.String, kotlin.String>(LibrarianPromptCasesTextItem.String::class, kotlin.String.serializer(), { LibrarianPromptCasesTextItem.String(it) }, LibrarianPromptCasesTextItem.String::value)
    }

    /** The case Object: its payload, as `value`. */
    @Serializable(with = LibrarianPromptCasesTextItem.Object.Serializer::class)
    public data class Object(public val value: LibrarianPromptCasesObject) : LibrarianPromptCasesTextItem {
        internal object Serializer : WrapperSerializer<LibrarianPromptCasesTextItem.Object, LibrarianPromptCasesObject>(LibrarianPromptCasesTextItem.Object::class, LibrarianPromptCasesObject.serializer(), { LibrarianPromptCasesTextItem.Object(it) }, LibrarianPromptCasesTextItem.Object::value)
    }
}

internal object LibrarianPromptCasesTextItemSerializer : SignatureUnionSerializer<LibrarianPromptCasesTextItem>(
    LibrarianPromptCasesTextItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.TEXT,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("repeat", "times"),
                allowed = listOf("repeat", "times"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianPromptCasesTextItem.String.serializer(),
            LibrarianPromptCasesTextItem.Object.serializer(),
        )
    },
)

/** `text` of the model of LibrarianPromptCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianPromptCasesTextSerializer::class)
public sealed interface LibrarianPromptCasesText {
    /** The case String: its payload, as `value`. */
    @Serializable(with = LibrarianPromptCasesText.String.Serializer::class)
    public data class String(public val value: kotlin.String) : LibrarianPromptCasesText {
        internal object Serializer : WrapperSerializer<LibrarianPromptCasesText.String, kotlin.String>(LibrarianPromptCasesText.String::class, kotlin.String.serializer(), { LibrarianPromptCasesText.String(it) }, LibrarianPromptCasesText.String::value)
    }

    /** The case Array: its payload, as `value`. */
    @Serializable(with = LibrarianPromptCasesText.Array.Serializer::class)
    public data class Array(public val value: List<LibrarianPromptCasesTextItem>) : LibrarianPromptCasesText {
        internal object Serializer : WrapperSerializer<LibrarianPromptCasesText.Array, List<LibrarianPromptCasesTextItem>>(LibrarianPromptCasesText.Array::class, ListSerializer(LibrarianPromptCasesTextItem.serializer()), { LibrarianPromptCasesText.Array(it) }, LibrarianPromptCasesText.Array::value)
    }
}

internal object LibrarianPromptCasesTextSerializer : SignatureUnionSerializer<LibrarianPromptCasesText>(
    LibrarianPromptCasesText::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.TEXT,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.LIST,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianPromptCasesText.String.serializer(),
            LibrarianPromptCasesText.Array.serializer(),
        )
    },
)

/** `score` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public data class LibrarianPromptCasesScore(
    public val why: String,
    public val prompt: String,
    public val from: LibrarianPromptCasesFrom,
    public val text: LibrarianPromptCasesText,
    public val maxTokens: Long,
    public val temperature: WireNumber,
) {
    init {
        require(prompt == "score") { "LibrarianPromptCasesScore states prompt as \"score\"" }
    }
}

/** `relationship_from` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public data class LibrarianPromptCasesRelationshipFrom(
    public val passage: String,
    public val connected: List<String>,
    public val citedBy: List<String>,
    public val siblingEntityTypes: List<String>,
    public val entityTypes: List<String>,
)

/** `relationship` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public data class LibrarianPromptCasesRelationship(
    public val why: String,
    public val prompt: String,
    public val from: LibrarianPromptCasesRelationshipFrom,
    public val text: LibrarianPromptCasesText,
    public val maxTokens: Long,
    public val temperature: WireNumber,
) {
    init {
        require(prompt == "relationship") { "LibrarianPromptCasesRelationship states prompt as \"relationship\"" }
    }
}

/** `resource_summary_from` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public data class LibrarianPromptCasesResourceSummaryFrom(
    public val name: String,
    public val content: LibrarianPromptCasesText,
    public val entityTypes: List<String>,
)

/** `resource_summary` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public data class LibrarianPromptCasesResourceSummary(
    public val why: String,
    public val prompt: String,
    public val from: LibrarianPromptCasesResourceSummaryFrom,
    public val text: LibrarianPromptCasesText,
    public val maxTokens: Long,
    public val temperature: WireNumber,
) {
    init {
        require(prompt == "resource-summary") { "LibrarianPromptCasesResourceSummary states prompt as \"resource-summary\"" }
    }
}

/** `reference_suggestions_from` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public data class LibrarianPromptCasesReferenceSuggestionsFrom(
    public val title: String,
    public val entityType: String? = null,
    public val stub: LibrarianPromptCasesText? = null,
)

/** `reference_suggestions` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public data class LibrarianPromptCasesReferenceSuggestions(
    public val why: String,
    public val prompt: String,
    public val from: LibrarianPromptCasesReferenceSuggestionsFrom,
    public val text: LibrarianPromptCasesText,
    public val maxTokens: Long,
    public val temperature: WireNumber,
) {
    init {
        require(prompt == "reference-suggestions") { "LibrarianPromptCasesReferenceSuggestions states prompt as \"reference-suggestions\"" }
    }
}

/** `annotation_summary_from` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public data class LibrarianPromptCasesAnnotationSummaryFrom(
    public val resource: String,
    public val before: LibrarianPromptCasesText,
    public val selected: String,
    public val after: LibrarianPromptCasesText,
    public val entityTypes: List<String>,
)

/** `annotation_summary` of the model of LibrarianPromptCases. */
@Generated
@Serializable
public data class LibrarianPromptCasesAnnotationSummary(
    public val why: String,
    public val prompt: String,
    public val from: LibrarianPromptCasesAnnotationSummaryFrom,
    public val text: LibrarianPromptCasesText,
    public val maxTokens: Long,
    public val temperature: WireNumber,
) {
    init {
        require(prompt == "annotation-summary") { "LibrarianPromptCasesAnnotationSummary states prompt as \"annotation-summary\"" }
    }
}

/** `cases_item` of the model of LibrarianPromptCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianPromptCasesCasesItemSerializer::class)
public sealed interface LibrarianPromptCasesCasesItem {
    /** The case Score: its payload, as `value`. */
    @Serializable(with = LibrarianPromptCasesCasesItem.Score.Serializer::class)
    public data class Score(public val value: LibrarianPromptCasesScore) : LibrarianPromptCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianPromptCasesCasesItem.Score, LibrarianPromptCasesScore>(LibrarianPromptCasesCasesItem.Score::class, LibrarianPromptCasesScore.serializer(), { LibrarianPromptCasesCasesItem.Score(it) }, LibrarianPromptCasesCasesItem.Score::value)
    }

    /** The case Relationship: its payload, as `value`. */
    @Serializable(with = LibrarianPromptCasesCasesItem.Relationship.Serializer::class)
    public data class Relationship(public val value: LibrarianPromptCasesRelationship) : LibrarianPromptCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianPromptCasesCasesItem.Relationship, LibrarianPromptCasesRelationship>(LibrarianPromptCasesCasesItem.Relationship::class, LibrarianPromptCasesRelationship.serializer(), { LibrarianPromptCasesCasesItem.Relationship(it) }, LibrarianPromptCasesCasesItem.Relationship::value)
    }

    /** The case Resource_summary: its payload, as `value`. */
    @Serializable(with = LibrarianPromptCasesCasesItem.ResourceSummary.Serializer::class)
    public data class ResourceSummary(public val value: LibrarianPromptCasesResourceSummary) : LibrarianPromptCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianPromptCasesCasesItem.ResourceSummary, LibrarianPromptCasesResourceSummary>(LibrarianPromptCasesCasesItem.ResourceSummary::class, LibrarianPromptCasesResourceSummary.serializer(), { LibrarianPromptCasesCasesItem.ResourceSummary(it) }, LibrarianPromptCasesCasesItem.ResourceSummary::value)
    }

    /** The case Reference_suggestions: its payload, as `value`. */
    @Serializable(with = LibrarianPromptCasesCasesItem.ReferenceSuggestions.Serializer::class)
    public data class ReferenceSuggestions(public val value: LibrarianPromptCasesReferenceSuggestions) : LibrarianPromptCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianPromptCasesCasesItem.ReferenceSuggestions, LibrarianPromptCasesReferenceSuggestions>(LibrarianPromptCasesCasesItem.ReferenceSuggestions::class, LibrarianPromptCasesReferenceSuggestions.serializer(), { LibrarianPromptCasesCasesItem.ReferenceSuggestions(it) }, LibrarianPromptCasesCasesItem.ReferenceSuggestions::value)
    }

    /** The case Annotation_summary: its payload, as `value`. */
    @Serializable(with = LibrarianPromptCasesCasesItem.AnnotationSummary.Serializer::class)
    public data class AnnotationSummary(public val value: LibrarianPromptCasesAnnotationSummary) : LibrarianPromptCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianPromptCasesCasesItem.AnnotationSummary, LibrarianPromptCasesAnnotationSummary>(LibrarianPromptCasesCasesItem.AnnotationSummary::class, LibrarianPromptCasesAnnotationSummary.serializer(), { LibrarianPromptCasesCasesItem.AnnotationSummary(it) }, LibrarianPromptCasesCasesItem.AnnotationSummary::value)
    }
}

internal object LibrarianPromptCasesCasesItemSerializer : SignatureUnionSerializer<LibrarianPromptCasesCasesItem>(
    LibrarianPromptCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "prompt", "from", "text", "maxTokens", "temperature"),
                allowed = listOf("why", "prompt", "from", "text", "maxTokens", "temperature"),
                fixed = listOf("prompt" to listOf(Literal.Text("score"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "prompt", "from", "text", "maxTokens", "temperature"),
                allowed = listOf("why", "prompt", "from", "text", "maxTokens", "temperature"),
                fixed = listOf("prompt" to listOf(Literal.Text("relationship"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "prompt", "from", "text", "maxTokens", "temperature"),
                allowed = listOf("why", "prompt", "from", "text", "maxTokens", "temperature"),
                fixed = listOf("prompt" to listOf(Literal.Text("resource-summary"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "prompt", "from", "text", "maxTokens", "temperature"),
                allowed = listOf("why", "prompt", "from", "text", "maxTokens", "temperature"),
                fixed = listOf("prompt" to listOf(Literal.Text("reference-suggestions"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "prompt", "from", "text", "maxTokens", "temperature"),
                allowed = listOf("why", "prompt", "from", "text", "maxTokens", "temperature"),
                fixed = listOf("prompt" to listOf(Literal.Text("annotation-summary"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianPromptCasesCasesItem.Score.serializer(),
            LibrarianPromptCasesCasesItem.Relationship.serializer(),
            LibrarianPromptCasesCasesItem.ResourceSummary.serializer(),
            LibrarianPromptCasesCasesItem.ReferenceSuggestions.serializer(),
            LibrarianPromptCasesCasesItem.AnnotationSummary.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class LibrarianPromptCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val elements: LibrarianPromptCasesElements,
    public val cases: List<LibrarianPromptCasesCasesItem>,
)
