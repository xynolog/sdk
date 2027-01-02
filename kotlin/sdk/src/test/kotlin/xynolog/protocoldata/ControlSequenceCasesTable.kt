// Generated from the model of specs/src/control/sequence-cases.json; do not edit.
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

/** `line` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesLine(
    public val what: String,
    public val line: String,
) {
    init {
        require(what == "line") { "ControlSequenceCasesLine states what as \"line\"" }
    }
}

/** `close` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesClose(
    public val what: String,
) {
    init {
        require(what == "close") { "ControlSequenceCasesClose states what as \"close\"" }
    }
}

/** `tell` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesTell(
    public val what: String,
    public val operation: Long,
) {
    init {
        require(what == "tell") { "ControlSequenceCasesTell states what as \"tell\"" }
    }
}

/** `give_up_turn` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesGiveUpTurn(
    public val what: String,
    public val operation: Long,
) {
    init {
        require(what == "give-up-turn") { "ControlSequenceCasesGiveUpTurn states what as \"give-up-turn\"" }
    }
}

/** `finish` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesFinish(
    public val what: String,
    public val operation: Long,
) {
    init {
        require(what == "finish") { "ControlSequenceCasesFinish states what as \"finish\"" }
    }
}

/** `does` of the model of ControlSequenceCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ControlSequenceCasesDoesSerializer::class)
public sealed interface ControlSequenceCasesDoes {
    /** The case Line: its payload, as `value`. */
    @Serializable(with = ControlSequenceCasesDoes.Line.Serializer::class)
    public data class Line(public val value: ControlSequenceCasesLine) : ControlSequenceCasesDoes {
        internal object Serializer : WrapperSerializer<ControlSequenceCasesDoes.Line, ControlSequenceCasesLine>(ControlSequenceCasesDoes.Line::class, ControlSequenceCasesLine.serializer(), { ControlSequenceCasesDoes.Line(it) }, ControlSequenceCasesDoes.Line::value)
    }

    /** The case Close: its payload, as `value`. */
    @Serializable(with = ControlSequenceCasesDoes.Close.Serializer::class)
    public data class Close(public val value: ControlSequenceCasesClose) : ControlSequenceCasesDoes {
        internal object Serializer : WrapperSerializer<ControlSequenceCasesDoes.Close, ControlSequenceCasesClose>(ControlSequenceCasesDoes.Close::class, ControlSequenceCasesClose.serializer(), { ControlSequenceCasesDoes.Close(it) }, ControlSequenceCasesDoes.Close::value)
    }

    /** The case Tell: its payload, as `value`. */
    @Serializable(with = ControlSequenceCasesDoes.Tell.Serializer::class)
    public data class Tell(public val value: ControlSequenceCasesTell) : ControlSequenceCasesDoes {
        internal object Serializer : WrapperSerializer<ControlSequenceCasesDoes.Tell, ControlSequenceCasesTell>(ControlSequenceCasesDoes.Tell::class, ControlSequenceCasesTell.serializer(), { ControlSequenceCasesDoes.Tell(it) }, ControlSequenceCasesDoes.Tell::value)
    }

    /** The case Give_up_turn: its payload, as `value`. */
    @Serializable(with = ControlSequenceCasesDoes.GiveUpTurn.Serializer::class)
    public data class GiveUpTurn(public val value: ControlSequenceCasesGiveUpTurn) : ControlSequenceCasesDoes {
        internal object Serializer : WrapperSerializer<ControlSequenceCasesDoes.GiveUpTurn, ControlSequenceCasesGiveUpTurn>(ControlSequenceCasesDoes.GiveUpTurn::class, ControlSequenceCasesGiveUpTurn.serializer(), { ControlSequenceCasesDoes.GiveUpTurn(it) }, ControlSequenceCasesDoes.GiveUpTurn::value)
    }

    /** The case Finish: its payload, as `value`. */
    @Serializable(with = ControlSequenceCasesDoes.Finish.Serializer::class)
    public data class Finish(public val value: ControlSequenceCasesFinish) : ControlSequenceCasesDoes {
        internal object Serializer : WrapperSerializer<ControlSequenceCasesDoes.Finish, ControlSequenceCasesFinish>(ControlSequenceCasesDoes.Finish::class, ControlSequenceCasesFinish.serializer(), { ControlSequenceCasesDoes.Finish(it) }, ControlSequenceCasesDoes.Finish::value)
    }
}

internal object ControlSequenceCasesDoesSerializer : SignatureUnionSerializer<ControlSequenceCasesDoes>(
    ControlSequenceCasesDoes::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("what", "line"),
                allowed = listOf("what", "line"),
                fixed = listOf("what" to listOf(Literal.Text("line"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("what"),
                allowed = listOf("what"),
                fixed = listOf("what" to listOf(Literal.Text("close"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("what", "operation"),
                allowed = listOf("what", "operation"),
                fixed = listOf("what" to listOf(Literal.Text("tell"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("what", "operation"),
                allowed = listOf("what", "operation"),
                fixed = listOf("what" to listOf(Literal.Text("give-up-turn"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("what", "operation"),
                allowed = listOf("what", "operation"),
                fixed = listOf("what" to listOf(Literal.Text("finish"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ControlSequenceCasesDoes.Line.serializer(),
            ControlSequenceCasesDoes.Close.serializer(),
            ControlSequenceCasesDoes.Tell.serializer(),
            ControlSequenceCasesDoes.GiveUpTurn.serializer(),
            ControlSequenceCasesDoes.Finish.serializer(),
        )
    },
)

/** `begins` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesBegins(
    public val what: String,
    public val operation: Long,
) {
    init {
        require(what == "begins") { "ControlSequenceCasesBegins states what as \"begins\"" }
    }
}

/** `told` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesTold(
    public val what: String,
    public val id: JsonElement,
) {
    init {
        require(what == "told") { "ControlSequenceCasesTold states what as \"told\"" }
    }
}

/** `control_request_cases_answer` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesControlRequestCasesAnswer(
    public val id: JsonElement,
    public val result: Boolean,
) {
    init {
        require(result == true) { "ControlSequenceCasesControlRequestCasesAnswer states result as true" }
    }
}

/** `result` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesResult(
    public val what: String,
    public val answer: ControlSequenceCasesControlRequestCasesAnswer,
) {
    init {
        require(what == "result") { "ControlSequenceCasesResult states what as \"result\"" }
    }
}

/** `control_request_cases_data` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesControlRequestCasesData(
    public val code: String,
    public val retryable: Boolean,
    public val fields: List<String>? = null,
    public val supported: List<String>? = null,
    public val mayStillRun: Boolean? = null,
)

/** `control_request_cases_error` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesControlRequestCasesError(
    public val code: Long,
    public val data: ControlSequenceCasesControlRequestCasesData? = null,
)

/** `control_request_cases_item_answer` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesControlRequestCasesItemAnswer(
    public val id: JsonElement,
    public val error: ControlSequenceCasesControlRequestCasesError,
)

/** `error` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesError(
    public val what: String,
    public val answer: ControlSequenceCasesControlRequestCasesItemAnswer,
) {
    init {
        require(what == "error") { "ControlSequenceCasesError states what as \"error\"" }
    }
}

/** `exits` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesExits(
    public val what: String,
) {
    init {
        require(what == "exits") { "ControlSequenceCasesExits states what as \"exits\"" }
    }
}

/** `seen_item` of the model of ControlSequenceCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ControlSequenceCasesSeenItemSerializer::class)
public sealed interface ControlSequenceCasesSeenItem {
    /** The case Begins: its payload, as `value`. */
    @Serializable(with = ControlSequenceCasesSeenItem.Begins.Serializer::class)
    public data class Begins(public val value: ControlSequenceCasesBegins) : ControlSequenceCasesSeenItem {
        internal object Serializer : WrapperSerializer<ControlSequenceCasesSeenItem.Begins, ControlSequenceCasesBegins>(ControlSequenceCasesSeenItem.Begins::class, ControlSequenceCasesBegins.serializer(), { ControlSequenceCasesSeenItem.Begins(it) }, ControlSequenceCasesSeenItem.Begins::value)
    }

    /** The case Told: its payload, as `value`. */
    @Serializable(with = ControlSequenceCasesSeenItem.Told.Serializer::class)
    public data class Told(public val value: ControlSequenceCasesTold) : ControlSequenceCasesSeenItem {
        internal object Serializer : WrapperSerializer<ControlSequenceCasesSeenItem.Told, ControlSequenceCasesTold>(ControlSequenceCasesSeenItem.Told::class, ControlSequenceCasesTold.serializer(), { ControlSequenceCasesSeenItem.Told(it) }, ControlSequenceCasesSeenItem.Told::value)
    }

    /** The case Result: its payload, as `value`. */
    @Serializable(with = ControlSequenceCasesSeenItem.Result.Serializer::class)
    public data class Result(public val value: ControlSequenceCasesResult) : ControlSequenceCasesSeenItem {
        internal object Serializer : WrapperSerializer<ControlSequenceCasesSeenItem.Result, ControlSequenceCasesResult>(ControlSequenceCasesSeenItem.Result::class, ControlSequenceCasesResult.serializer(), { ControlSequenceCasesSeenItem.Result(it) }, ControlSequenceCasesSeenItem.Result::value)
    }

    /** The case Error: its payload, as `value`. */
    @Serializable(with = ControlSequenceCasesSeenItem.Error.Serializer::class)
    public data class Error(public val value: ControlSequenceCasesError) : ControlSequenceCasesSeenItem {
        internal object Serializer : WrapperSerializer<ControlSequenceCasesSeenItem.Error, ControlSequenceCasesError>(ControlSequenceCasesSeenItem.Error::class, ControlSequenceCasesError.serializer(), { ControlSequenceCasesSeenItem.Error(it) }, ControlSequenceCasesSeenItem.Error::value)
    }

    /** The case Exits: its payload, as `value`. */
    @Serializable(with = ControlSequenceCasesSeenItem.Exits.Serializer::class)
    public data class Exits(public val value: ControlSequenceCasesExits) : ControlSequenceCasesSeenItem {
        internal object Serializer : WrapperSerializer<ControlSequenceCasesSeenItem.Exits, ControlSequenceCasesExits>(ControlSequenceCasesSeenItem.Exits::class, ControlSequenceCasesExits.serializer(), { ControlSequenceCasesSeenItem.Exits(it) }, ControlSequenceCasesSeenItem.Exits::value)
    }
}

internal object ControlSequenceCasesSeenItemSerializer : SignatureUnionSerializer<ControlSequenceCasesSeenItem>(
    ControlSequenceCasesSeenItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("what", "operation"),
                allowed = listOf("what", "operation"),
                fixed = listOf("what" to listOf(Literal.Text("begins"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("what", "id"),
                allowed = listOf("what", "id"),
                fixed = listOf("what" to listOf(Literal.Text("told"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("what", "answer"),
                allowed = listOf("what", "answer"),
                fixed = listOf("what" to listOf(Literal.Text("result"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("what", "answer"),
                allowed = listOf("what", "answer"),
                fixed = listOf("what" to listOf(Literal.Text("error"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("what"),
                allowed = listOf("what"),
                fixed = listOf("what" to listOf(Literal.Text("exits"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ControlSequenceCasesSeenItem.Begins.serializer(),
            ControlSequenceCasesSeenItem.Told.serializer(),
            ControlSequenceCasesSeenItem.Result.serializer(),
            ControlSequenceCasesSeenItem.Error.serializer(),
            ControlSequenceCasesSeenItem.Exits.serializer(),
        )
    },
)

/** `steps_item` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesStepsItem(
    public val does: ControlSequenceCasesDoes,
    public val seen: List<ControlSequenceCasesSeenItem>,
)

/** `cases_item` of the model of ControlSequenceCases. */
@Generated
@Serializable
public data class ControlSequenceCasesCasesItem(
    public val why: String,
    public val steps: List<ControlSequenceCasesStepsItem>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ControlSequenceCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<ControlSequenceCasesCasesItem>,
)
