// Generated from the model of specs/src/librarian/window-cases.json; do not edit.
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

/** `window` of the model of LibrarianWindowCases. */
@Generated
@Serializable
public data class LibrarianWindowCasesWindow(
    public val before: Long,
    public val after: Long,
)

/** `context_context` of the model of LibrarianWindowCases. */
@Generated
@Serializable
public data class LibrarianWindowCasesContextContext(
    public val before: String,
    public val selected: String,
    public val after: String,
)

/** `context` of the model of LibrarianWindowCases. */
@Generated
@Serializable
public data class LibrarianWindowCasesContext(
    public val text: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val selector: JsonElement? = null,
    public val window: LibrarianWindowCasesWindow,
    public val context: LibrarianWindowCasesContextContext,
)

/** `refused` of the model of LibrarianWindowCases. */
@Generated
@Serializable
public data class LibrarianWindowCasesRefused(
    public val text: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val selector: JsonElement? = null,
    public val window: LibrarianWindowCasesWindow,
    public val refused: Boolean,
) {
    init {
        require(refused == true) { "LibrarianWindowCasesRefused states refused as true" }
    }
}

/** `around_around` of the model of LibrarianWindowCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianWindowCasesAroundAroundSerializer::class)
public sealed interface LibrarianWindowCasesAroundAround {
    /** The case Context: its payload, as `value`. */
    @Serializable(with = LibrarianWindowCasesAroundAround.Context.Serializer::class)
    public data class Context(public val value: LibrarianWindowCasesContext) : LibrarianWindowCasesAroundAround {
        internal object Serializer : WrapperSerializer<LibrarianWindowCasesAroundAround.Context, LibrarianWindowCasesContext>(LibrarianWindowCasesAroundAround.Context::class, LibrarianWindowCasesContext.serializer(), { LibrarianWindowCasesAroundAround.Context(it) }, LibrarianWindowCasesAroundAround.Context::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = LibrarianWindowCasesAroundAround.Refused.Serializer::class)
    public data class Refused(public val value: LibrarianWindowCasesRefused) : LibrarianWindowCasesAroundAround {
        internal object Serializer : WrapperSerializer<LibrarianWindowCasesAroundAround.Refused, LibrarianWindowCasesRefused>(LibrarianWindowCasesAroundAround.Refused::class, LibrarianWindowCasesRefused.serializer(), { LibrarianWindowCasesAroundAround.Refused(it) }, LibrarianWindowCasesAroundAround.Refused::value)
    }
}

internal object LibrarianWindowCasesAroundAroundSerializer : SignatureUnionSerializer<LibrarianWindowCasesAroundAround>(
    LibrarianWindowCasesAroundAround::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("text", "window", "context"),
                allowed = listOf("text", "selector", "window", "context"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("text", "window", "refused"),
                allowed = listOf("text", "selector", "window", "refused"),
                fixed = listOf("refused" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianWindowCasesAroundAround.Context.serializer(),
            LibrarianWindowCasesAroundAround.Refused.serializer(),
        )
    },
)

/** `around` of the model of LibrarianWindowCases. */
@Generated
@Serializable
public data class LibrarianWindowCasesAround(
    public val why: String,
    public val around: LibrarianWindowCasesAroundAround,
)

/** `gathered_gathered_context` of the model of LibrarianWindowCases. */
@Generated
@Serializable
public data class LibrarianWindowCasesGatheredGatheredContext(
    public val text: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val selector: JsonElement? = null,
    public val window: Long,
    public val context: LibrarianWindowCasesContextContext?,
)

/** `gathered_gathered_refused` of the model of LibrarianWindowCases. */
@Generated
@Serializable
public data class LibrarianWindowCasesGatheredGatheredRefused(
    public val text: String,
    @Serializable(with = StatedJsonSerializer::class)
    public val selector: JsonElement? = null,
    public val window: Long,
    public val refused: Boolean,
) {
    init {
        require(refused == true) { "LibrarianWindowCasesGatheredGatheredRefused states refused as true" }
    }
}

/** `gathered_gathered` of the model of LibrarianWindowCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianWindowCasesGatheredGatheredSerializer::class)
public sealed interface LibrarianWindowCasesGatheredGathered {
    /** The case Context: its payload, as `value`. */
    @Serializable(with = LibrarianWindowCasesGatheredGathered.Context.Serializer::class)
    public data class Context(public val value: LibrarianWindowCasesGatheredGatheredContext) : LibrarianWindowCasesGatheredGathered {
        internal object Serializer : WrapperSerializer<LibrarianWindowCasesGatheredGathered.Context, LibrarianWindowCasesGatheredGatheredContext>(LibrarianWindowCasesGatheredGathered.Context::class, LibrarianWindowCasesGatheredGatheredContext.serializer(), { LibrarianWindowCasesGatheredGathered.Context(it) }, LibrarianWindowCasesGatheredGathered.Context::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = LibrarianWindowCasesGatheredGathered.Refused.Serializer::class)
    public data class Refused(public val value: LibrarianWindowCasesGatheredGatheredRefused) : LibrarianWindowCasesGatheredGathered {
        internal object Serializer : WrapperSerializer<LibrarianWindowCasesGatheredGathered.Refused, LibrarianWindowCasesGatheredGatheredRefused>(LibrarianWindowCasesGatheredGathered.Refused::class, LibrarianWindowCasesGatheredGatheredRefused.serializer(), { LibrarianWindowCasesGatheredGathered.Refused(it) }, LibrarianWindowCasesGatheredGathered.Refused::value)
    }
}

internal object LibrarianWindowCasesGatheredGatheredSerializer : SignatureUnionSerializer<LibrarianWindowCasesGatheredGathered>(
    LibrarianWindowCasesGatheredGathered::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("text", "window", "context"),
                allowed = listOf("text", "selector", "window", "context"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("text", "window", "refused"),
                allowed = listOf("text", "selector", "window", "refused"),
                fixed = listOf("refused" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianWindowCasesGatheredGathered.Context.serializer(),
            LibrarianWindowCasesGatheredGathered.Refused.serializer(),
        )
    },
)

/** `gathered` of the model of LibrarianWindowCases. */
@Generated
@Serializable
public data class LibrarianWindowCasesGathered(
    public val why: String,
    public val gathered: LibrarianWindowCasesGatheredGathered,
)

/** `cases_item` of the model of LibrarianWindowCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = LibrarianWindowCasesCasesItemSerializer::class)
public sealed interface LibrarianWindowCasesCasesItem {
    /** The case Around: its payload, as `value`. */
    @Serializable(with = LibrarianWindowCasesCasesItem.Around.Serializer::class)
    public data class Around(public val value: LibrarianWindowCasesAround) : LibrarianWindowCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianWindowCasesCasesItem.Around, LibrarianWindowCasesAround>(LibrarianWindowCasesCasesItem.Around::class, LibrarianWindowCasesAround.serializer(), { LibrarianWindowCasesCasesItem.Around(it) }, LibrarianWindowCasesCasesItem.Around::value)
    }

    /** The case Gathered: its payload, as `value`. */
    @Serializable(with = LibrarianWindowCasesCasesItem.Gathered.Serializer::class)
    public data class Gathered(public val value: LibrarianWindowCasesGathered) : LibrarianWindowCasesCasesItem {
        internal object Serializer : WrapperSerializer<LibrarianWindowCasesCasesItem.Gathered, LibrarianWindowCasesGathered>(LibrarianWindowCasesCasesItem.Gathered::class, LibrarianWindowCasesGathered.serializer(), { LibrarianWindowCasesCasesItem.Gathered(it) }, LibrarianWindowCasesCasesItem.Gathered::value)
    }
}

internal object LibrarianWindowCasesCasesItemSerializer : SignatureUnionSerializer<LibrarianWindowCasesCasesItem>(
    LibrarianWindowCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "around"),
                allowed = listOf("why", "around"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "gathered"),
                allowed = listOf("why", "gathered"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            LibrarianWindowCasesCasesItem.Around.serializer(),
            LibrarianWindowCasesCasesItem.Gathered.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class LibrarianWindowCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<LibrarianWindowCasesCasesItem>,
)
