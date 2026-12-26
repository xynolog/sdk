// Generated from the model of specs/src/librarian/search-cases.json; do not edit.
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

/** `match_resources_response_match_kind` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public enum class LibrarianSearchCasesMatchResourcesResponseMatchKind(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("lexical")
    Lexical("lexical"),

    @SerialName("semantic")
    Semantic("semantic"),
}

/** `page_page` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesPagePage(
    public val resources: List<JsonElement>,
    public val total: Long,
    public val matchKind: LibrarianSearchCasesMatchResourcesResponseMatchKind,
)

/** `asked` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesAsked(
    public val search: String,
    public val offset: Long,
    public val limit: Long,
    public val archived: Boolean? = null,
    public val entityTypes: List<String>? = null,
)

/** `answers_answers` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesAnswersAnswers(
    public val resources: List<JsonElement>,
    public val total: Long,
)

/** `answers` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesAnswers(
    public val asked: LibrarianSearchCasesAsked,
    public val answers: LibrarianSearchCasesAnswersAnswers,
)

/** `fails` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesFails(
    public val asked: LibrarianSearchCasesAsked,
    public val fails: Boolean,
) {
    init {
        require(fails == true) { "LibrarianSearchCasesFails states fails as true" }
    }
}

/** `graph` of the model of LibrarianSearchCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianSearchCasesGraphSerializer::class)
public sealed interface LibrarianSearchCasesGraph {
    /** The case Answers: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesGraph.Answers.Serializer::class)
    public data class Answers(public val value: LibrarianSearchCasesAnswers) : LibrarianSearchCasesGraph {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesGraph.Answers, LibrarianSearchCasesAnswers>(LibrarianSearchCasesGraph.Answers::class, LibrarianSearchCasesAnswers.serializer(), { LibrarianSearchCasesGraph.Answers(it) }, LibrarianSearchCasesGraph.Answers::value)
    }

    /** The case Fails: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesGraph.Fails.Serializer::class)
    public data class Fails(public val value: LibrarianSearchCasesFails) : LibrarianSearchCasesGraph {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesGraph.Fails, LibrarianSearchCasesFails>(LibrarianSearchCasesGraph.Fails::class, LibrarianSearchCasesFails.serializer(), { LibrarianSearchCasesGraph.Fails(it) }, LibrarianSearchCasesGraph.Fails::value)
    }
}

internal object LibrarianSearchCasesGraphSerializer : SignatureUnionSerializer<LibrarianSearchCasesGraph>(
    LibrarianSearchCasesGraph::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("asked", "answers"),
                allowed = listOf("asked", "answers"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("asked", "fails"),
                allowed = listOf("asked", "fails"),
                fixed = listOf("fails" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianSearchCasesGraph.Answers.serializer(),
            LibrarianSearchCasesGraph.Fails.serializer(),
        )
    },
)

/** `embedding_answers` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesEmbeddingAnswers(
    public val asked: String,
    public val answers: List<WireNumber>,
)

/** `embedding_fails` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesEmbeddingFails(
    public val asked: String,
    public val fails: Boolean,
) {
    init {
        require(fails == true) { "LibrarianSearchCasesEmbeddingFails states fails as true" }
    }
}

/** `embedding` of the model of LibrarianSearchCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianSearchCasesEmbeddingSerializer::class)
public sealed interface LibrarianSearchCasesEmbedding {
    /** The case Answers: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesEmbedding.Answers.Serializer::class)
    public data class Answers(public val value: LibrarianSearchCasesEmbeddingAnswers) : LibrarianSearchCasesEmbedding {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesEmbedding.Answers, LibrarianSearchCasesEmbeddingAnswers>(LibrarianSearchCasesEmbedding.Answers::class, LibrarianSearchCasesEmbeddingAnswers.serializer(), { LibrarianSearchCasesEmbedding.Answers(it) }, LibrarianSearchCasesEmbedding.Answers::value)
    }

    /** The case Fails: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesEmbedding.Fails.Serializer::class)
    public data class Fails(public val value: LibrarianSearchCasesEmbeddingFails) : LibrarianSearchCasesEmbedding {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesEmbedding.Fails, LibrarianSearchCasesEmbeddingFails>(LibrarianSearchCasesEmbedding.Fails::class, LibrarianSearchCasesEmbeddingFails.serializer(), { LibrarianSearchCasesEmbedding.Fails(it) }, LibrarianSearchCasesEmbedding.Fails::value)
    }
}

internal object LibrarianSearchCasesEmbeddingSerializer : SignatureUnionSerializer<LibrarianSearchCasesEmbedding>(
    LibrarianSearchCasesEmbedding::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("asked", "answers"),
                allowed = listOf("asked", "answers"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("asked", "fails"),
                allowed = listOf("asked", "fails"),
                fixed = listOf("fails" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianSearchCasesEmbedding.Answers.serializer(),
            LibrarianSearchCasesEmbedding.Fails.serializer(),
        )
    },
)

/** `index_answers_asked` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesIndexAnswersAsked(
    public val embedding: List<WireNumber>,
    public val limit: Long,
    public val entityTypes: List<String>? = null,
)

/** `answers_item` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesAnswersItem(
    public val id: String,
    public val resourceId: String,
    public val score: WireNumber,
    public val text: String,
)

/** `index_answers` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesIndexAnswers(
    public val asked: LibrarianSearchCasesIndexAnswersAsked,
    public val answers: List<LibrarianSearchCasesAnswersItem>,
)

/** `index_fails` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesIndexFails(
    public val asked: LibrarianSearchCasesIndexAnswersAsked,
    public val fails: Boolean,
) {
    init {
        require(fails == true) { "LibrarianSearchCasesIndexFails states fails as true" }
    }
}

/** `index` of the model of LibrarianSearchCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianSearchCasesIndexSerializer::class)
public sealed interface LibrarianSearchCasesIndex {
    /** The case Answers: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesIndex.Answers.Serializer::class)
    public data class Answers(public val value: LibrarianSearchCasesIndexAnswers) : LibrarianSearchCasesIndex {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesIndex.Answers, LibrarianSearchCasesIndexAnswers>(LibrarianSearchCasesIndex.Answers::class, LibrarianSearchCasesIndexAnswers.serializer(), { LibrarianSearchCasesIndex.Answers(it) }, LibrarianSearchCasesIndex.Answers::value)
    }

    /** The case Fails: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesIndex.Fails.Serializer::class)
    public data class Fails(public val value: LibrarianSearchCasesIndexFails) : LibrarianSearchCasesIndex {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesIndex.Fails, LibrarianSearchCasesIndexFails>(LibrarianSearchCasesIndex.Fails::class, LibrarianSearchCasesIndexFails.serializer(), { LibrarianSearchCasesIndex.Fails(it) }, LibrarianSearchCasesIndex.Fails::value)
    }
}

internal object LibrarianSearchCasesIndexSerializer : SignatureUnionSerializer<LibrarianSearchCasesIndex>(
    LibrarianSearchCasesIndex::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("asked", "answers"),
                allowed = listOf("asked", "answers"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("asked", "fails"),
                allowed = listOf("asked", "fails"),
                fixed = listOf("fails" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianSearchCasesIndex.Answers.serializer(),
            LibrarianSearchCasesIndex.Fails.serializer(),
        )
    },
)

/** `item_graph_answers` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesItemGraphAnswers(
    public val answers: JsonElement,
)

/** `item_graph_fails` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesItemGraphFails(
    public val fails: Boolean,
) {
    init {
        require(fails == true) { "LibrarianSearchCasesItemGraphFails states fails as true" }
    }
}

/** `item_graph` of the model of LibrarianSearchCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianSearchCasesItemGraphSerializer::class)
public sealed interface LibrarianSearchCasesItemGraph {
    /** The case Answers: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesItemGraph.Answers.Serializer::class)
    public data class Answers(public val value: LibrarianSearchCasesItemGraphAnswers) : LibrarianSearchCasesItemGraph {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesItemGraph.Answers, LibrarianSearchCasesItemGraphAnswers>(LibrarianSearchCasesItemGraph.Answers::class, LibrarianSearchCasesItemGraphAnswers.serializer(), { LibrarianSearchCasesItemGraph.Answers(it) }, LibrarianSearchCasesItemGraph.Answers::value)
    }

    /** The case Fails: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesItemGraph.Fails.Serializer::class)
    public data class Fails(public val value: LibrarianSearchCasesItemGraphFails) : LibrarianSearchCasesItemGraph {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesItemGraph.Fails, LibrarianSearchCasesItemGraphFails>(LibrarianSearchCasesItemGraph.Fails::class, LibrarianSearchCasesItemGraphFails.serializer(), { LibrarianSearchCasesItemGraph.Fails(it) }, LibrarianSearchCasesItemGraph.Fails::value)
    }
}

internal object LibrarianSearchCasesItemGraphSerializer : SignatureUnionSerializer<LibrarianSearchCasesItemGraph>(
    LibrarianSearchCasesItemGraph::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("answers"),
                allowed = listOf("answers"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("fails"),
                allowed = listOf("fails"),
                fixed = listOf("fails" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianSearchCasesItemGraph.Answers.serializer(),
            LibrarianSearchCasesItemGraph.Fails.serializer(),
        )
    },
)

/** `resource_annotations` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesResourceAnnotations(
    public val resourceId: String,
    public val annotations: List<JsonElement>,
    public val version: Long,
    public val updatedAt: String,
)

/** `resource_view` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesResourceView(
    public val resource: JsonElement,
    public val annotations: LibrarianSearchCasesResourceAnnotations,
    public val lastSequence: Long,
)

/** `view_answers` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesViewAnswers(
    public val answers: LibrarianSearchCasesResourceView?,
)

/** `view_fails` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesViewFails(
    public val fails: Boolean,
) {
    init {
        require(fails == true) { "LibrarianSearchCasesViewFails states fails as true" }
    }
}

/** `view` of the model of LibrarianSearchCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianSearchCasesViewSerializer::class)
public sealed interface LibrarianSearchCasesView {
    /** The case Answers: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesView.Answers.Serializer::class)
    public data class Answers(public val value: LibrarianSearchCasesViewAnswers) : LibrarianSearchCasesView {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesView.Answers, LibrarianSearchCasesViewAnswers>(LibrarianSearchCasesView.Answers::class, LibrarianSearchCasesViewAnswers.serializer(), { LibrarianSearchCasesView.Answers(it) }, LibrarianSearchCasesView.Answers::value)
    }

    /** The case Fails: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesView.Fails.Serializer::class)
    public data class Fails(public val value: LibrarianSearchCasesViewFails) : LibrarianSearchCasesView {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesView.Fails, LibrarianSearchCasesViewFails>(LibrarianSearchCasesView.Fails::class, LibrarianSearchCasesViewFails.serializer(), { LibrarianSearchCasesView.Fails(it) }, LibrarianSearchCasesView.Fails::value)
    }
}

internal object LibrarianSearchCasesViewSerializer : SignatureUnionSerializer<LibrarianSearchCasesView>(
    LibrarianSearchCasesView::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("answers"),
                allowed = listOf("answers"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("fails"),
                allowed = listOf("fails"),
                fixed = listOf("fails" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianSearchCasesView.Answers.serializer(),
            LibrarianSearchCasesView.Fails.serializer(),
        )
    },
)

/** `hydrated_item` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesHydratedItem(
    public val resource: String,
    public val graph: LibrarianSearchCasesItemGraph,
    public val view: LibrarianSearchCasesView? = null,
)

/** `page` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesPage(
    public val filters: JsonElement,
    public val semanticFloor: WireNumber,
    public val page: LibrarianSearchCasesPagePage,
    public val graph: LibrarianSearchCasesGraph? = null,
    public val embedding: LibrarianSearchCasesEmbedding? = null,
    public val index: LibrarianSearchCasesIndex? = null,
    public val hydrated: List<LibrarianSearchCasesHydratedItem>? = null,
)

/** `search_search_fails` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesSearchSearchFails(
    public val filters: JsonElement,
    public val semanticFloor: WireNumber,
    public val graph: LibrarianSearchCasesGraph? = null,
    public val embedding: LibrarianSearchCasesEmbedding? = null,
    public val index: LibrarianSearchCasesIndex? = null,
    public val hydrated: List<LibrarianSearchCasesHydratedItem>? = null,
    public val fails: Boolean,
) {
    init {
        require(fails == true) { "LibrarianSearchCasesSearchSearchFails states fails as true" }
    }
}

/** `search_search` of the model of LibrarianSearchCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianSearchCasesSearchSearchSerializer::class)
public sealed interface LibrarianSearchCasesSearchSearch {
    /** The case Page: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesSearchSearch.Page.Serializer::class)
    public data class Page(public val value: LibrarianSearchCasesPage) : LibrarianSearchCasesSearchSearch {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesSearchSearch.Page, LibrarianSearchCasesPage>(LibrarianSearchCasesSearchSearch.Page::class, LibrarianSearchCasesPage.serializer(), { LibrarianSearchCasesSearchSearch.Page(it) }, LibrarianSearchCasesSearchSearch.Page::value)
    }

    /** The case Fails: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesSearchSearch.Fails.Serializer::class)
    public data class Fails(public val value: LibrarianSearchCasesSearchSearchFails) : LibrarianSearchCasesSearchSearch {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesSearchSearch.Fails, LibrarianSearchCasesSearchSearchFails>(LibrarianSearchCasesSearchSearch.Fails::class, LibrarianSearchCasesSearchSearchFails.serializer(), { LibrarianSearchCasesSearchSearch.Fails(it) }, LibrarianSearchCasesSearchSearch.Fails::value)
    }
}

internal object LibrarianSearchCasesSearchSearchSerializer : SignatureUnionSerializer<LibrarianSearchCasesSearchSearch>(
    LibrarianSearchCasesSearchSearch::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("filters", "semanticFloor", "page"),
                allowed = listOf("filters", "semanticFloor", "page", "graph", "embedding", "index", "hydrated"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("filters", "semanticFloor", "fails"),
                allowed = listOf("filters", "semanticFloor", "graph", "embedding", "index", "hydrated", "fails"),
                fixed = listOf("fails" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianSearchCasesSearchSearch.Page.serializer(),
            LibrarianSearchCasesSearchSearch.Fails.serializer(),
        )
    },
)

/** `search` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesSearch(
    public val why: String,
    public val search: LibrarianSearchCasesSearchSearch,
)

/** `served_value_answers` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesServedValueAnswers(
    public val text: String,
    public val contentType: String,
)

/** `served_value_fails` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesServedValueFails(
    public val fails: Boolean,
) {
    init {
        require(fails == true) { "LibrarianSearchCasesServedValueFails states fails as true" }
    }
}

/** `served_value` of the model of LibrarianSearchCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianSearchCasesServedValueSerializer::class)
public sealed interface LibrarianSearchCasesServedValue {
    /** The case Answers: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesServedValue.Answers.Serializer::class)
    public data class Answers(public val value: LibrarianSearchCasesServedValueAnswers) : LibrarianSearchCasesServedValue {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesServedValue.Answers, LibrarianSearchCasesServedValueAnswers>(LibrarianSearchCasesServedValue.Answers::class, LibrarianSearchCasesServedValueAnswers.serializer(), { LibrarianSearchCasesServedValue.Answers(it) }, LibrarianSearchCasesServedValue.Answers::value)
    }

    /** The case Fails: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesServedValue.Fails.Serializer::class)
    public data class Fails(public val value: LibrarianSearchCasesServedValueFails) : LibrarianSearchCasesServedValue {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesServedValue.Fails, LibrarianSearchCasesServedValueFails>(LibrarianSearchCasesServedValue.Fails::class, LibrarianSearchCasesServedValueFails.serializer(), { LibrarianSearchCasesServedValue.Fails(it) }, LibrarianSearchCasesServedValue.Fails::value)
    }
}

internal object LibrarianSearchCasesServedValueSerializer : SignatureUnionSerializer<LibrarianSearchCasesServedValue>(
    LibrarianSearchCasesServedValue::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("text", "contentType"),
                allowed = listOf("text", "contentType"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("fails"),
                allowed = listOf("fails"),
                fixed = listOf("fails" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianSearchCasesServedValue.Answers.serializer(),
            LibrarianSearchCasesServedValue.Fails.serializer(),
        )
    },
)

/** `preview_preview` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesPreviewPreview(
    public val resources: List<JsonElement>,
    public val served: Map<String, LibrarianSearchCasesServedValue>,
    public val previews: List<String?>,
)

/** `preview` of the model of LibrarianSearchCases. */
@Generated
@Serializable
public data class LibrarianSearchCasesPreview(
    public val why: String,
    public val preview: LibrarianSearchCasesPreviewPreview,
)

/** `cases_item` of the model of LibrarianSearchCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianSearchCasesCasesItemSerializer::class)
public sealed interface LibrarianSearchCasesCasesItem {
    /** The case Search: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesCasesItem.Search.Serializer::class)
    public data class Search(public val value: LibrarianSearchCasesSearch) : LibrarianSearchCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesCasesItem.Search, LibrarianSearchCasesSearch>(LibrarianSearchCasesCasesItem.Search::class, LibrarianSearchCasesSearch.serializer(), { LibrarianSearchCasesCasesItem.Search(it) }, LibrarianSearchCasesCasesItem.Search::value)
    }

    /** The case Preview: its payload, as `value`. */
    @Serializable(with = LibrarianSearchCasesCasesItem.Preview.Serializer::class)
    public data class Preview(public val value: LibrarianSearchCasesPreview) : LibrarianSearchCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianSearchCasesCasesItem.Preview, LibrarianSearchCasesPreview>(LibrarianSearchCasesCasesItem.Preview::class, LibrarianSearchCasesPreview.serializer(), { LibrarianSearchCasesCasesItem.Preview(it) }, LibrarianSearchCasesCasesItem.Preview::value)
    }
}

internal object LibrarianSearchCasesCasesItemSerializer : SignatureUnionSerializer<LibrarianSearchCasesCasesItem>(
    LibrarianSearchCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "search"),
                allowed = listOf("why", "search"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "preview"),
                allowed = listOf("why", "preview"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianSearchCasesCasesItem.Search.serializer(),
            LibrarianSearchCasesCasesItem.Preview.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class LibrarianSearchCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<LibrarianSearchCasesCasesItem>,
)
