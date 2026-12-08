// Generated from the model of specs/src/librarian/score-cases.json; do not edit.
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

/** `object_` of the model of LibrarianScoreCases. */
@Generated
@Serializable
public data class LibrarianScoreCasesObject(
    public val fails: String,
)

/** `by_name` of the model of LibrarianScoreCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianScoreCasesByNameSerializer::class)
public sealed interface LibrarianScoreCasesByName {
    /** The case Array: its payload, as `value`. */
    @Serializable(with = LibrarianScoreCasesByName.Array.Serializer::class)
    public data class Array(public val value: List<String>) : LibrarianScoreCasesByName {
        internal object Serializer : WrapperSerializer<LibrarianScoreCasesByName.Array, List<String>>(LibrarianScoreCasesByName.Array::class, ListSerializer(String.serializer()), { LibrarianScoreCasesByName.Array(it) }, LibrarianScoreCasesByName.Array::value)
    }

    /** The case Object: its payload, as `value`. */
    @Serializable(with = LibrarianScoreCasesByName.Object.Serializer::class)
    public data class Object(public val value: LibrarianScoreCasesObject) : LibrarianScoreCasesByName {
        internal object Serializer : WrapperSerializer<LibrarianScoreCasesByName.Object, LibrarianScoreCasesObject>(LibrarianScoreCasesByName.Object::class, LibrarianScoreCasesObject.serializer(), { LibrarianScoreCasesByName.Object(it) }, LibrarianScoreCasesByName.Object::value)
    }
}

internal object LibrarianScoreCasesByNameSerializer : SignatureUnionSerializer<LibrarianScoreCasesByName>(
    LibrarianScoreCasesByName::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.LIST,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("fails"),
                allowed = listOf("fails"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianScoreCasesByName.Array.serializer(),
            LibrarianScoreCasesByName.Object.serializer(),
        )
    },
)

/** `by_id_value` of the model of LibrarianScoreCases. */
@Generated
@Serializable
public enum class LibrarianScoreCasesByIdValue(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("held")
    Held("held"),

    @SerialName("absent")
    Absent("absent"),

    @SerialName("fails")
    Fails("fails"),
}

/** `graph` of the model of LibrarianScoreCases. */
@Generated
@Serializable
public data class LibrarianScoreCasesGraph(
    public val byName: LibrarianScoreCasesByName? = null,
    public val byEntityType: List<String>? = null,
    public val byId: Map<String, LibrarianScoreCasesByIdValue>? = null,
)

/** `hits_item` of the model of LibrarianScoreCases. */
@Generated
@Serializable
public data class LibrarianScoreCasesHitsItem(
    public val resourceId: String,
    public val score: WireNumber,
)

/** `hits` of the model of LibrarianScoreCases. */
@Generated
@Serializable
public data class LibrarianScoreCasesHits(
    public val hits: List<LibrarianScoreCasesHitsItem>,
)

/** `fails` of the model of LibrarianScoreCases. */
@Generated
@Serializable
public data class LibrarianScoreCasesFails(
    public val fails: Boolean,
) {
    init {
        require(fails == true) { "LibrarianScoreCasesFails states fails as true" }
    }
}

/** `vectors` of the model of LibrarianScoreCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianScoreCasesVectorsSerializer::class)
public sealed interface LibrarianScoreCasesVectors {
    /** The case Hits: its payload, as `value`. */
    @Serializable(with = LibrarianScoreCasesVectors.Hits.Serializer::class)
    public data class Hits(public val value: LibrarianScoreCasesHits) : LibrarianScoreCasesVectors {
        internal object Serializer : WrapperSerializer<LibrarianScoreCasesVectors.Hits, LibrarianScoreCasesHits>(LibrarianScoreCasesVectors.Hits::class, LibrarianScoreCasesHits.serializer(), { LibrarianScoreCasesVectors.Hits(it) }, LibrarianScoreCasesVectors.Hits::value)
    }

    /** The case Fails: its payload, as `value`. */
    @Serializable(with = LibrarianScoreCasesVectors.Fails.Serializer::class)
    public data class Fails(public val value: LibrarianScoreCasesFails) : LibrarianScoreCasesVectors {
        internal object Serializer : WrapperSerializer<LibrarianScoreCasesVectors.Fails, LibrarianScoreCasesFails>(LibrarianScoreCasesVectors.Fails::class, LibrarianScoreCasesFails.serializer(), { LibrarianScoreCasesVectors.Fails(it) }, LibrarianScoreCasesVectors.Fails::value)
    }
}

internal object LibrarianScoreCasesVectorsSerializer : SignatureUnionSerializer<LibrarianScoreCasesVectors>(
    LibrarianScoreCasesVectors::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("hits"),
                allowed = listOf("hits"),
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
            LibrarianScoreCasesVectors.Hits.serializer(),
            LibrarianScoreCasesVectors.Fails.serializer(),
        )
    },
)

/** `views_value` of the model of LibrarianScoreCases. */
@Generated
@Serializable
public enum class LibrarianScoreCasesViewsValue(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("held")
    Held("held"),

    @SerialName("absent")
    Absent("absent"),
}

/** `librarian_prompt_score` of the model of LibrarianScoreCases. */
@Generated
@Serializable
public data class LibrarianScoreCasesLibrarianPromptScore(
    public val candidate: WireNumber,
    public val score: WireNumber,
)

/** `answers` of the model of LibrarianScoreCases. */
@Generated
@Serializable
public data class LibrarianScoreCasesAnswers(
    public val shown: List<String>,
    public val answers: List<LibrarianScoreCasesLibrarianPromptScore>,
)

/** `model_fails` of the model of LibrarianScoreCases. */
@Generated
@Serializable
public data class LibrarianScoreCasesModelFails(
    public val shown: List<String>,
    public val fails: Boolean,
) {
    init {
        require(fails == true) { "LibrarianScoreCasesModelFails states fails as true" }
    }
}

/** `model` of the model of LibrarianScoreCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianScoreCasesModelSerializer::class)
public sealed interface LibrarianScoreCasesModel {
    /** The case Answers: its payload, as `value`. */
    @Serializable(with = LibrarianScoreCasesModel.Answers.Serializer::class)
    public data class Answers(public val value: LibrarianScoreCasesAnswers) : LibrarianScoreCasesModel {
        internal object Serializer : WrapperSerializer<LibrarianScoreCasesModel.Answers, LibrarianScoreCasesAnswers>(LibrarianScoreCasesModel.Answers::class, LibrarianScoreCasesAnswers.serializer(), { LibrarianScoreCasesModel.Answers(it) }, LibrarianScoreCasesModel.Answers::value)
    }

    /** The case Fails: its payload, as `value`. */
    @Serializable(with = LibrarianScoreCasesModel.Fails.Serializer::class)
    public data class Fails(public val value: LibrarianScoreCasesModelFails) : LibrarianScoreCasesModel {
        internal object Serializer : WrapperSerializer<LibrarianScoreCasesModel.Fails, LibrarianScoreCasesModelFails>(LibrarianScoreCasesModel.Fails::class, LibrarianScoreCasesModelFails.serializer(), { LibrarianScoreCasesModel.Fails(it) }, LibrarianScoreCasesModel.Fails::value)
    }
}

internal object LibrarianScoreCasesModelSerializer : SignatureUnionSerializer<LibrarianScoreCasesModel>(
    LibrarianScoreCasesModel::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("shown", "answers"),
                allowed = listOf("shown", "answers"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("shown", "fails"),
                allowed = listOf("shown", "fails"),
                fixed = listOf("fails" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianScoreCasesModel.Answers.serializer(),
            LibrarianScoreCasesModel.Fails.serializer(),
        )
    },
)

/** `results_item` of the model of LibrarianScoreCases. */
@Generated
@Serializable
public data class LibrarianScoreCasesResultsItem(
    public val id: String,
    public val score: WireNumber,
    public val matchReason: String,
)

/** `results` of the model of LibrarianScoreCases. */
@Generated
@Serializable
public data class LibrarianScoreCasesResults(
    public val why: String,
    public val now: String,
    public val request: JsonElement,
    public val resources: List<JsonElement>,
    public val graph: LibrarianScoreCasesGraph,
    public val vectors: LibrarianScoreCasesVectors? = null,
    public val term: String,
    public val views: Map<String, LibrarianScoreCasesViewsValue>? = null,
    public val model: LibrarianScoreCasesModel? = null,
    public val results: List<LibrarianScoreCasesResultsItem>,
)

/** `failed` of the model of LibrarianScoreCases. */
@Generated
@Serializable
public data class LibrarianScoreCasesFailed(
    public val why: String,
    public val now: String,
    public val request: JsonElement,
    public val resources: List<JsonElement>,
    public val graph: LibrarianScoreCasesGraph,
    public val vectors: LibrarianScoreCasesVectors? = null,
    public val failed: String,
)

/** `cases_item` of the model of LibrarianScoreCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianScoreCasesCasesItemSerializer::class)
public sealed interface LibrarianScoreCasesCasesItem {
    /** The case Results: its payload, as `value`. */
    @Serializable(with = LibrarianScoreCasesCasesItem.Results.Serializer::class)
    public data class Results(public val value: LibrarianScoreCasesResults) : LibrarianScoreCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianScoreCasesCasesItem.Results, LibrarianScoreCasesResults>(LibrarianScoreCasesCasesItem.Results::class, LibrarianScoreCasesResults.serializer(), { LibrarianScoreCasesCasesItem.Results(it) }, LibrarianScoreCasesCasesItem.Results::value)
    }

    /** The case Failed: its payload, as `value`. */
    @Serializable(with = LibrarianScoreCasesCasesItem.Failed.Serializer::class)
    public data class Failed(public val value: LibrarianScoreCasesFailed) : LibrarianScoreCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianScoreCasesCasesItem.Failed, LibrarianScoreCasesFailed>(LibrarianScoreCasesCasesItem.Failed::class, LibrarianScoreCasesFailed.serializer(), { LibrarianScoreCasesCasesItem.Failed(it) }, LibrarianScoreCasesCasesItem.Failed::value)
    }
}

internal object LibrarianScoreCasesCasesItemSerializer : SignatureUnionSerializer<LibrarianScoreCasesCasesItem>(
    LibrarianScoreCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "now", "request", "resources", "graph", "term", "results"),
                allowed = listOf("why", "now", "request", "resources", "graph", "vectors", "term", "views", "model", "results"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "now", "request", "resources", "graph", "failed"),
                allowed = listOf("why", "now", "request", "resources", "graph", "vectors", "failed"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianScoreCasesCasesItem.Results.serializer(),
            LibrarianScoreCasesCasesItem.Failed.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class LibrarianScoreCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<LibrarianScoreCasesCasesItem>,
)
