// Generated from the model of specs/src/steward/look-cases.json; do not edit.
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

/** `resource` of the model of StewardLookCases. */
@Generated
@Serializable
public data class StewardLookCasesResource(
    public val textSource: String,
    public val archived: Boolean,
    public val text: Boolean,
)

/** `status` of the model of StewardLookCases. */
@Generated
@Serializable
public enum class StewardLookCasesStatus(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("pending")
    Pending("pending"),

    @SerialName("running")
    Running("running"),

    @SerialName("complete")
    Complete("complete"),

    @SerialName("failed")
    Failed("failed"),

    @SerialName("cancelled")
    Cancelled("cancelled"),
}

/** `failure_class` of the model of StewardLookCases. */
@Generated
@Serializable
public enum class StewardLookCasesFailureClass(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("transient")
    Transient("transient"),

    @SerialName("deterministic")
    Deterministic("deterministic"),

    @SerialName("withheld")
    Withheld("withheld"),
}

/** `about` of the model of StewardLookCases. */
@Generated
@Serializable
public enum class StewardLookCasesAbout(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("these")
    These("these"),

    @SerialName("others")
    Others("others"),
}

/** `queue_item` of the model of StewardLookCases. */
@Generated
@Serializable
public data class StewardLookCasesQueueItem(
    public val job: String,
    public val status: StewardLookCasesStatus,
    public val byName: Boolean? = null,
    public val byHand: Boolean? = null,
    public val stopAsked: Boolean? = null,
    public val completedAt: String? = null,
    public val failureClass: StewardLookCasesFailureClass? = null,
    public val about: StewardLookCasesAbout? = null,
) {
    init {
        require(byName == null || byName == true) { "StewardLookCasesQueueItem states byName as true" }
        require(byHand == null || byHand == true) { "StewardLookCasesQueueItem states byHand as true" }
        require(stopAsked == null || stopAsked == true) { "StewardLookCasesQueueItem states stopAsked as true" }
    }
}

/** `event` of the model of StewardLookCases. */
@Generated
@Serializable
public enum class StewardLookCasesEvent(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("job:assigned")
    JobAssigned("job:assigned"),

    @SerialName("job:released")
    JobReleased("job:released"),

    @SerialName("job:completed")
    JobCompleted("job:completed"),

    @SerialName("job:failed")
    JobFailed("job:failed"),

    @SerialName("job:cancelled")
    JobCancelled("job:cancelled"),
}

/** `log_item` of the model of StewardLookCases. */
@Generated
@Serializable
public data class StewardLookCasesLogItem(
    public val job: String,
    public val event: StewardLookCasesEvent,
    public val at: String,
    public val failureClass: StewardLookCasesFailureClass? = null,
    public val willRetry: Boolean? = null,
    public val about: StewardLookCasesAbout? = null,
)

/** `nothing` of the model of StewardLookCases. */
@Generated
@Serializable
public data class StewardLookCasesNothing(
    public val nothing: Boolean,
) {
    init {
        require(nothing == true) { "StewardLookCasesNothing states nothing as true" }
    }
}

/** `waits` of the model of StewardLookCases. */
@Generated
@Serializable
public data class StewardLookCasesWaits(
    public val waits: String,
)

/** `asks` of the model of StewardLookCases. */
@Generated
@Serializable
public data class StewardLookCasesAsks(
    public val asks: String,
)

/** `later` of the model of StewardLookCases. */
@Generated
@Serializable
public data class StewardLookCasesLater(
    public val later: String,
)

/** `gives_up` of the model of StewardLookCases. */
@Generated
@Serializable
public data class StewardLookCasesGivesUp(
    public val givesUp: String,
)

/** `does` of the model of StewardLookCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = StewardLookCasesDoesSerializer::class)
public sealed interface StewardLookCasesDoes {
    /** The case Nothing: its payload, as `value`. */
    @Serializable(with = StewardLookCasesDoes.Nothing.Serializer::class)
    public data class Nothing(public val value: StewardLookCasesNothing) : StewardLookCasesDoes {
        internal object Serializer : WrapperSerializer<StewardLookCasesDoes.Nothing, StewardLookCasesNothing>(StewardLookCasesDoes.Nothing::class, StewardLookCasesNothing.serializer(), { StewardLookCasesDoes.Nothing(it) }, StewardLookCasesDoes.Nothing::value)
    }

    /** The case Waits: its payload, as `value`. */
    @Serializable(with = StewardLookCasesDoes.Waits.Serializer::class)
    public data class Waits(public val value: StewardLookCasesWaits) : StewardLookCasesDoes {
        internal object Serializer : WrapperSerializer<StewardLookCasesDoes.Waits, StewardLookCasesWaits>(StewardLookCasesDoes.Waits::class, StewardLookCasesWaits.serializer(), { StewardLookCasesDoes.Waits(it) }, StewardLookCasesDoes.Waits::value)
    }

    /** The case Asks: its payload, as `value`. */
    @Serializable(with = StewardLookCasesDoes.Asks.Serializer::class)
    public data class Asks(public val value: StewardLookCasesAsks) : StewardLookCasesDoes {
        internal object Serializer : WrapperSerializer<StewardLookCasesDoes.Asks, StewardLookCasesAsks>(StewardLookCasesDoes.Asks::class, StewardLookCasesAsks.serializer(), { StewardLookCasesDoes.Asks(it) }, StewardLookCasesDoes.Asks::value)
    }

    /** The case Later: its payload, as `value`. */
    @Serializable(with = StewardLookCasesDoes.Later.Serializer::class)
    public data class Later(public val value: StewardLookCasesLater) : StewardLookCasesDoes {
        internal object Serializer : WrapperSerializer<StewardLookCasesDoes.Later, StewardLookCasesLater>(StewardLookCasesDoes.Later::class, StewardLookCasesLater.serializer(), { StewardLookCasesDoes.Later(it) }, StewardLookCasesDoes.Later::value)
    }

    /** The case Gives_up: its payload, as `value`. */
    @Serializable(with = StewardLookCasesDoes.GivesUp.Serializer::class)
    public data class GivesUp(public val value: StewardLookCasesGivesUp) : StewardLookCasesDoes {
        internal object Serializer : WrapperSerializer<StewardLookCasesDoes.GivesUp, StewardLookCasesGivesUp>(StewardLookCasesDoes.GivesUp::class, StewardLookCasesGivesUp.serializer(), { StewardLookCasesDoes.GivesUp(it) }, StewardLookCasesDoes.GivesUp::value)
    }
}

internal object StewardLookCasesDoesSerializer : SignatureUnionSerializer<StewardLookCasesDoes>(
    StewardLookCasesDoes::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("nothing"),
                allowed = listOf("nothing"),
                fixed = listOf("nothing" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("waits"),
                allowed = listOf("waits"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("asks"),
                allowed = listOf("asks"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("later"),
                allowed = listOf("later"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("givesUp"),
                allowed = listOf("givesUp"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            StewardLookCasesDoes.Nothing.serializer(),
            StewardLookCasesDoes.Waits.serializer(),
            StewardLookCasesDoes.Asks.serializer(),
            StewardLookCasesDoes.Later.serializer(),
            StewardLookCasesDoes.GivesUp.serializer(),
        )
    },
)

/** `cases_item` of the model of StewardLookCases. */
@Generated
@Serializable
public data class StewardLookCasesCasesItem(
    public val why: String,
    public val rule: String,
    public val resource: StewardLookCasesResource? = null,
    public val queue: List<StewardLookCasesQueueItem>,
    public val log: List<StewardLookCasesLogItem>,
    public val does: StewardLookCasesDoes,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class StewardLookCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val now: String,
    public val cases: List<StewardLookCasesCasesItem>,
)
