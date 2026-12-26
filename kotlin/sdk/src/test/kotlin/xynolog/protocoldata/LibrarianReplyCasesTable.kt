// Generated from the model of specs/src/librarian/reply-cases.json; do not edit.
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
import xynolog.types.WireNumber
import xynolog.types.WrapperSerializer

/** `scores_item` of the model of LibrarianReplyCases. */
@Generated
@Serializable
public data class LibrarianReplyCasesScoresItem(
    public val candidate: Long,
    public val score: WireNumber,
)

/** `scores` of the model of LibrarianReplyCases. */
@Generated
@Serializable
public data class LibrarianReplyCasesScores(
    public val why: String,
    public val reader: String,
    public val elements: List<JsonElement>,
    public val candidates: Long,
    public val scores: List<LibrarianReplyCasesScoresItem>,
) {
    init {
        require(reader == "scores") { "LibrarianReplyCasesScores states reader as \"scores\"" }
    }
}

/** `suggestions` of the model of LibrarianReplyCases. */
@Generated
@Serializable
public data class LibrarianReplyCasesSuggestions(
    public val why: String,
    public val reader: String,
    public val elements: List<JsonElement>,
    public val suggestions: List<String>?,
) {
    init {
        require(reader == "suggestions") { "LibrarianReplyCasesSuggestions states reader as \"suggestions\"" }
    }
}

/** `cases_item` of the model of LibrarianReplyCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianReplyCasesCasesItemSerializer::class)
public sealed interface LibrarianReplyCasesCasesItem {
    /** The case Scores: its payload, as `value`. */
    @Serializable(with = LibrarianReplyCasesCasesItem.Scores.Serializer::class)
    public data class Scores(public val value: LibrarianReplyCasesScores) : LibrarianReplyCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianReplyCasesCasesItem.Scores, LibrarianReplyCasesScores>(LibrarianReplyCasesCasesItem.Scores::class, LibrarianReplyCasesScores.serializer(), { LibrarianReplyCasesCasesItem.Scores(it) }, LibrarianReplyCasesCasesItem.Scores::value)
    }

    /** The case Suggestions: its payload, as `value`. */
    @Serializable(with = LibrarianReplyCasesCasesItem.Suggestions.Serializer::class)
    public data class Suggestions(public val value: LibrarianReplyCasesSuggestions) : LibrarianReplyCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianReplyCasesCasesItem.Suggestions, LibrarianReplyCasesSuggestions>(LibrarianReplyCasesCasesItem.Suggestions::class, LibrarianReplyCasesSuggestions.serializer(), { LibrarianReplyCasesCasesItem.Suggestions(it) }, LibrarianReplyCasesCasesItem.Suggestions::value)
    }
}

internal object LibrarianReplyCasesCasesItemSerializer : SignatureUnionSerializer<LibrarianReplyCasesCasesItem>(
    LibrarianReplyCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "reader", "elements", "candidates", "scores"),
                allowed = listOf("why", "reader", "elements", "candidates", "scores"),
                fixed = listOf("reader" to listOf(Literal.Text("scores"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "reader", "elements", "suggestions"),
                allowed = listOf("why", "reader", "elements", "suggestions"),
                fixed = listOf("reader" to listOf(Literal.Text("suggestions"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianReplyCasesCasesItem.Scores.serializer(),
            LibrarianReplyCasesCasesItem.Suggestions.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class LibrarianReplyCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<LibrarianReplyCasesCasesItem>,
)
