// Generated from the model of specs/src/control/lean-sequence-cases.json; do not edit.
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

/** `line` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesLine(
    public val what: String,
    public val line: String,
) {
    init {
        require(what == "line") { "ControlLeanSequenceCasesLine states what as \"line\"" }
    }
}

/** `close` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesClose(
    public val what: String,
) {
    init {
        require(what == "close") { "ControlLeanSequenceCasesClose states what as \"close\"" }
    }
}

/** `tell` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesTell(
    public val what: String,
    public val operation: Long,
) {
    init {
        require(what == "tell") { "ControlLeanSequenceCasesTell states what as \"tell\"" }
    }
}

/** `give_up_turn` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesGiveUpTurn(
    public val what: String,
    public val operation: Long,
) {
    init {
        require(what == "give-up-turn") { "ControlLeanSequenceCasesGiveUpTurn states what as \"give-up-turn\"" }
    }
}

/** `finish` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesFinish(
    public val what: String,
    public val operation: Long,
) {
    init {
        require(what == "finish") { "ControlLeanSequenceCasesFinish states what as \"finish\"" }
    }
}

/** `control_sequence_cases_does` of the model of ControlLeanSequenceCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ControlLeanSequenceCasesControlSequenceCasesDoesSerializer::class)
public sealed interface ControlLeanSequenceCasesControlSequenceCasesDoes {
    /** The case Line: its payload, as `value`. */
    @Serializable(with = ControlLeanSequenceCasesControlSequenceCasesDoes.Line.Serializer::class)
    public data class Line(public val value: ControlLeanSequenceCasesLine) : ControlLeanSequenceCasesControlSequenceCasesDoes {
        internal object Serializer : WrapperSerializer<ControlLeanSequenceCasesControlSequenceCasesDoes.Line, ControlLeanSequenceCasesLine>(ControlLeanSequenceCasesControlSequenceCasesDoes.Line::class, ControlLeanSequenceCasesLine.serializer(), { ControlLeanSequenceCasesControlSequenceCasesDoes.Line(it) }, ControlLeanSequenceCasesControlSequenceCasesDoes.Line::value)
    }

    /** The case Close: its payload, as `value`. */
    @Serializable(with = ControlLeanSequenceCasesControlSequenceCasesDoes.Close.Serializer::class)
    public data class Close(public val value: ControlLeanSequenceCasesClose) : ControlLeanSequenceCasesControlSequenceCasesDoes {
        internal object Serializer : WrapperSerializer<ControlLeanSequenceCasesControlSequenceCasesDoes.Close, ControlLeanSequenceCasesClose>(ControlLeanSequenceCasesControlSequenceCasesDoes.Close::class, ControlLeanSequenceCasesClose.serializer(), { ControlLeanSequenceCasesControlSequenceCasesDoes.Close(it) }, ControlLeanSequenceCasesControlSequenceCasesDoes.Close::value)
    }

    /** The case Tell: its payload, as `value`. */
    @Serializable(with = ControlLeanSequenceCasesControlSequenceCasesDoes.Tell.Serializer::class)
    public data class Tell(public val value: ControlLeanSequenceCasesTell) : ControlLeanSequenceCasesControlSequenceCasesDoes {
        internal object Serializer : WrapperSerializer<ControlLeanSequenceCasesControlSequenceCasesDoes.Tell, ControlLeanSequenceCasesTell>(ControlLeanSequenceCasesControlSequenceCasesDoes.Tell::class, ControlLeanSequenceCasesTell.serializer(), { ControlLeanSequenceCasesControlSequenceCasesDoes.Tell(it) }, ControlLeanSequenceCasesControlSequenceCasesDoes.Tell::value)
    }

    /** The case Give_up_turn: its payload, as `value`. */
    @Serializable(with = ControlLeanSequenceCasesControlSequenceCasesDoes.GiveUpTurn.Serializer::class)
    public data class GiveUpTurn(public val value: ControlLeanSequenceCasesGiveUpTurn) : ControlLeanSequenceCasesControlSequenceCasesDoes {
        internal object Serializer : WrapperSerializer<ControlLeanSequenceCasesControlSequenceCasesDoes.GiveUpTurn, ControlLeanSequenceCasesGiveUpTurn>(ControlLeanSequenceCasesControlSequenceCasesDoes.GiveUpTurn::class, ControlLeanSequenceCasesGiveUpTurn.serializer(), { ControlLeanSequenceCasesControlSequenceCasesDoes.GiveUpTurn(it) }, ControlLeanSequenceCasesControlSequenceCasesDoes.GiveUpTurn::value)
    }

    /** The case Finish: its payload, as `value`. */
    @Serializable(with = ControlLeanSequenceCasesControlSequenceCasesDoes.Finish.Serializer::class)
    public data class Finish(public val value: ControlLeanSequenceCasesFinish) : ControlLeanSequenceCasesControlSequenceCasesDoes {
        internal object Serializer : WrapperSerializer<ControlLeanSequenceCasesControlSequenceCasesDoes.Finish, ControlLeanSequenceCasesFinish>(ControlLeanSequenceCasesControlSequenceCasesDoes.Finish::class, ControlLeanSequenceCasesFinish.serializer(), { ControlLeanSequenceCasesControlSequenceCasesDoes.Finish(it) }, ControlLeanSequenceCasesControlSequenceCasesDoes.Finish::value)
    }
}

internal object ControlLeanSequenceCasesControlSequenceCasesDoesSerializer : SignatureUnionSerializer<ControlLeanSequenceCasesControlSequenceCasesDoes>(
    ControlLeanSequenceCasesControlSequenceCasesDoes::class,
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
            ControlLeanSequenceCasesControlSequenceCasesDoes.Line.serializer(),
            ControlLeanSequenceCasesControlSequenceCasesDoes.Close.serializer(),
            ControlLeanSequenceCasesControlSequenceCasesDoes.Tell.serializer(),
            ControlLeanSequenceCasesControlSequenceCasesDoes.GiveUpTurn.serializer(),
            ControlLeanSequenceCasesControlSequenceCasesDoes.Finish.serializer(),
        )
    },
)

/** `begins` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesBegins(
    public val what: String,
    public val operation: Long,
) {
    init {
        require(what == "begins") { "ControlLeanSequenceCasesBegins states what as \"begins\"" }
    }
}

/** `told` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesTold(
    public val what: String,
    public val id: JsonElement,
) {
    init {
        require(what == "told") { "ControlLeanSequenceCasesTold states what as \"told\"" }
    }
}

/** `control_request_cases_answer` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesControlRequestCasesAnswer(
    public val id: JsonElement,
    public val result: Boolean,
) {
    init {
        require(result == true) { "ControlLeanSequenceCasesControlRequestCasesAnswer states result as true" }
    }
}

/** `result` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesResult(
    public val what: String,
    public val answer: ControlLeanSequenceCasesControlRequestCasesAnswer,
) {
    init {
        require(what == "result") { "ControlLeanSequenceCasesResult states what as \"result\"" }
    }
}

/** `control_request_cases_data` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesControlRequestCasesData(
    public val code: String,
    public val retryable: Boolean,
    public val fields: List<String>? = null,
    public val supported: List<String>? = null,
    public val mayStillRun: Boolean? = null,
)

/** `control_request_cases_error` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesControlRequestCasesError(
    public val code: Long,
    public val data: ControlLeanSequenceCasesControlRequestCasesData? = null,
)

/** `control_request_cases_item_answer` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesControlRequestCasesItemAnswer(
    public val id: JsonElement,
    public val error: ControlLeanSequenceCasesControlRequestCasesError,
)

/** `error` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesError(
    public val what: String,
    public val answer: ControlLeanSequenceCasesControlRequestCasesItemAnswer,
) {
    init {
        require(what == "error") { "ControlLeanSequenceCasesError states what as \"error\"" }
    }
}

/** `exits` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesExits(
    public val what: String,
) {
    init {
        require(what == "exits") { "ControlLeanSequenceCasesExits states what as \"exits\"" }
    }
}

/** `control_sequence_cases_seen_item` of the model of ControlLeanSequenceCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ControlLeanSequenceCasesControlSequenceCasesSeenItemSerializer::class)
public sealed interface ControlLeanSequenceCasesControlSequenceCasesSeenItem {
    /** The case Begins: its payload, as `value`. */
    @Serializable(with = ControlLeanSequenceCasesControlSequenceCasesSeenItem.Begins.Serializer::class)
    public data class Begins(public val value: ControlLeanSequenceCasesBegins) : ControlLeanSequenceCasesControlSequenceCasesSeenItem {
        internal object Serializer : WrapperSerializer<ControlLeanSequenceCasesControlSequenceCasesSeenItem.Begins, ControlLeanSequenceCasesBegins>(ControlLeanSequenceCasesControlSequenceCasesSeenItem.Begins::class, ControlLeanSequenceCasesBegins.serializer(), { ControlLeanSequenceCasesControlSequenceCasesSeenItem.Begins(it) }, ControlLeanSequenceCasesControlSequenceCasesSeenItem.Begins::value)
    }

    /** The case Told: its payload, as `value`. */
    @Serializable(with = ControlLeanSequenceCasesControlSequenceCasesSeenItem.Told.Serializer::class)
    public data class Told(public val value: ControlLeanSequenceCasesTold) : ControlLeanSequenceCasesControlSequenceCasesSeenItem {
        internal object Serializer : WrapperSerializer<ControlLeanSequenceCasesControlSequenceCasesSeenItem.Told, ControlLeanSequenceCasesTold>(ControlLeanSequenceCasesControlSequenceCasesSeenItem.Told::class, ControlLeanSequenceCasesTold.serializer(), { ControlLeanSequenceCasesControlSequenceCasesSeenItem.Told(it) }, ControlLeanSequenceCasesControlSequenceCasesSeenItem.Told::value)
    }

    /** The case Result: its payload, as `value`. */
    @Serializable(with = ControlLeanSequenceCasesControlSequenceCasesSeenItem.Result.Serializer::class)
    public data class Result(public val value: ControlLeanSequenceCasesResult) : ControlLeanSequenceCasesControlSequenceCasesSeenItem {
        internal object Serializer : WrapperSerializer<ControlLeanSequenceCasesControlSequenceCasesSeenItem.Result, ControlLeanSequenceCasesResult>(ControlLeanSequenceCasesControlSequenceCasesSeenItem.Result::class, ControlLeanSequenceCasesResult.serializer(), { ControlLeanSequenceCasesControlSequenceCasesSeenItem.Result(it) }, ControlLeanSequenceCasesControlSequenceCasesSeenItem.Result::value)
    }

    /** The case Error: its payload, as `value`. */
    @Serializable(with = ControlLeanSequenceCasesControlSequenceCasesSeenItem.Error.Serializer::class)
    public data class Error(public val value: ControlLeanSequenceCasesError) : ControlLeanSequenceCasesControlSequenceCasesSeenItem {
        internal object Serializer : WrapperSerializer<ControlLeanSequenceCasesControlSequenceCasesSeenItem.Error, ControlLeanSequenceCasesError>(ControlLeanSequenceCasesControlSequenceCasesSeenItem.Error::class, ControlLeanSequenceCasesError.serializer(), { ControlLeanSequenceCasesControlSequenceCasesSeenItem.Error(it) }, ControlLeanSequenceCasesControlSequenceCasesSeenItem.Error::value)
    }

    /** The case Exits: its payload, as `value`. */
    @Serializable(with = ControlLeanSequenceCasesControlSequenceCasesSeenItem.Exits.Serializer::class)
    public data class Exits(public val value: ControlLeanSequenceCasesExits) : ControlLeanSequenceCasesControlSequenceCasesSeenItem {
        internal object Serializer : WrapperSerializer<ControlLeanSequenceCasesControlSequenceCasesSeenItem.Exits, ControlLeanSequenceCasesExits>(ControlLeanSequenceCasesControlSequenceCasesSeenItem.Exits::class, ControlLeanSequenceCasesExits.serializer(), { ControlLeanSequenceCasesControlSequenceCasesSeenItem.Exits(it) }, ControlLeanSequenceCasesControlSequenceCasesSeenItem.Exits::value)
    }
}

internal object ControlLeanSequenceCasesControlSequenceCasesSeenItemSerializer : SignatureUnionSerializer<ControlLeanSequenceCasesControlSequenceCasesSeenItem>(
    ControlLeanSequenceCasesControlSequenceCasesSeenItem::class,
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
            ControlLeanSequenceCasesControlSequenceCasesSeenItem.Begins.serializer(),
            ControlLeanSequenceCasesControlSequenceCasesSeenItem.Told.serializer(),
            ControlLeanSequenceCasesControlSequenceCasesSeenItem.Result.serializer(),
            ControlLeanSequenceCasesControlSequenceCasesSeenItem.Error.serializer(),
            ControlLeanSequenceCasesControlSequenceCasesSeenItem.Exits.serializer(),
        )
    },
)

/** `control_sequence_cases_steps_item` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesControlSequenceCasesStepsItem(
    public val does: ControlLeanSequenceCasesControlSequenceCasesDoes,
    public val seen: List<ControlLeanSequenceCasesControlSequenceCasesSeenItem>,
)

/** `cases_item` of the model of ControlLeanSequenceCases. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesCasesItem(
    public val why: String,
    public val axioms: List<String>,
    public val steps: List<ControlLeanSequenceCasesControlSequenceCasesStepsItem>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ControlLeanSequenceCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<ControlLeanSequenceCasesCasesItem>,
)
