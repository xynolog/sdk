// Generated from the model of specs/src/librarian/knowledge-graph-cases.json; do not edit.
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

/** `connections_item` of the model of LibrarianKnowledgeGraphCases. */
@Generated
@Serializable
public data class LibrarianKnowledgeGraphCasesConnectionsItem(
    public val resource: JsonElement,
    public val bidirectional: Boolean,
)

/** `further_value` of the model of LibrarianKnowledgeGraphCases. */
@Generated
@Serializable
public data class LibrarianKnowledgeGraphCasesFurtherValue(
    public val connections: List<LibrarianKnowledgeGraphCasesConnectionsItem>,
    public val referencedBy: List<JsonElement>,
)

/** `graph` of the model of LibrarianKnowledgeGraphCases. */
@Generated
@Serializable
public data class LibrarianKnowledgeGraphCasesGraph(
    public val resource: List<JsonElement>,
    public val connections: List<LibrarianKnowledgeGraphCasesConnectionsItem>,
    public val referencedBy: List<JsonElement>,
    public val annotations: List<JsonElement>,
    public val further: Map<String, LibrarianKnowledgeGraphCasesFurtherValue>? = null,
)

/** `resource_annotations` of the model of LibrarianKnowledgeGraphCases. */
@Generated
@Serializable
public data class LibrarianKnowledgeGraphCasesResourceAnnotations(
    public val resourceId: String,
    public val annotations: List<JsonElement>,
    public val version: Long,
    public val updatedAt: String,
)

/** `resource_view` of the model of LibrarianKnowledgeGraphCases. */
@Generated
@Serializable
public data class LibrarianKnowledgeGraphCasesResourceView(
    public val resource: JsonElement,
    public val annotations: LibrarianKnowledgeGraphCasesResourceAnnotations,
    public val lastSequence: Long,
)

/** `answers` of the model of LibrarianKnowledgeGraphCases. */
@Generated
@Serializable
public data class LibrarianKnowledgeGraphCasesAnswers(
    public val why: String,
    public val resource: String,
    public val depth: Long? = null,
    public val graph: LibrarianKnowledgeGraphCasesGraph,
    public val views: Map<String, LibrarianKnowledgeGraphCasesResourceView>,
    public val applied: Boolean,
    public val waited: Long,
    public val knowledgeGraph: JsonElement,
)

/** `fails_fails` of the model of LibrarianKnowledgeGraphCases. */
@Generated
@Serializable
public enum class LibrarianKnowledgeGraphCasesFailsFails(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("unknown")
    Unknown("unknown"),

    @SerialName("behind")
    Behind("behind"),
}

/** `fails` of the model of LibrarianKnowledgeGraphCases. */
@Generated
@Serializable
public data class LibrarianKnowledgeGraphCasesFails(
    public val why: String,
    public val resource: String,
    public val depth: Long? = null,
    public val graph: LibrarianKnowledgeGraphCasesGraph,
    public val views: Map<String, LibrarianKnowledgeGraphCasesResourceView>,
    public val applied: Boolean,
    public val waited: Long,
    public val fails: LibrarianKnowledgeGraphCasesFailsFails,
)

/** `cases_item` of the model of LibrarianKnowledgeGraphCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianKnowledgeGraphCasesCasesItemSerializer::class)
public sealed interface LibrarianKnowledgeGraphCasesCasesItem {
    /** The case Answers: its payload, as `value`. */
    @Serializable(with = LibrarianKnowledgeGraphCasesCasesItem.Answers.Serializer::class)
    public data class Answers(public val value: LibrarianKnowledgeGraphCasesAnswers) : LibrarianKnowledgeGraphCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianKnowledgeGraphCasesCasesItem.Answers, LibrarianKnowledgeGraphCasesAnswers>(LibrarianKnowledgeGraphCasesCasesItem.Answers::class, LibrarianKnowledgeGraphCasesAnswers.serializer(), { LibrarianKnowledgeGraphCasesCasesItem.Answers(it) }, LibrarianKnowledgeGraphCasesCasesItem.Answers::value)
    }

    /** The case Fails: its payload, as `value`. */
    @Serializable(with = LibrarianKnowledgeGraphCasesCasesItem.Fails.Serializer::class)
    public data class Fails(public val value: LibrarianKnowledgeGraphCasesFails) : LibrarianKnowledgeGraphCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianKnowledgeGraphCasesCasesItem.Fails, LibrarianKnowledgeGraphCasesFails>(LibrarianKnowledgeGraphCasesCasesItem.Fails::class, LibrarianKnowledgeGraphCasesFails.serializer(), { LibrarianKnowledgeGraphCasesCasesItem.Fails(it) }, LibrarianKnowledgeGraphCasesCasesItem.Fails::value)
    }
}

internal object LibrarianKnowledgeGraphCasesCasesItemSerializer : SignatureUnionSerializer<LibrarianKnowledgeGraphCasesCasesItem>(
    LibrarianKnowledgeGraphCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "resource", "graph", "views", "applied", "waited", "knowledgeGraph"),
                allowed = listOf("why", "resource", "depth", "graph", "views", "applied", "waited", "knowledgeGraph"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "resource", "graph", "views", "applied", "waited", "fails"),
                allowed = listOf("why", "resource", "depth", "graph", "views", "applied", "waited", "fails"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianKnowledgeGraphCasesCasesItem.Answers.serializer(),
            LibrarianKnowledgeGraphCasesCasesItem.Fails.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class LibrarianKnowledgeGraphCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<LibrarianKnowledgeGraphCasesCasesItem>,
)
