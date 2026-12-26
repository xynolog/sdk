// Generated from the model of specs/src/follower/follow-cases.json; do not edit.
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

/** `refuses_item` of the model of FollowerFollowCases. */
@Generated
@Serializable
public data class FollowerFollowCasesRefusesItem(
    public val log: String,
    public val sequence: Long,
)

/** `fails_item` of the model of FollowerFollowCases. */
@Generated
@Serializable
public data class FollowerFollowCasesFailsItem(
    public val log: String,
    public val sequence: Long,
    public val times: Long,
)

/** `fold` of the model of FollowerFollowCases. */
@Generated
@Serializable
public data class FollowerFollowCasesFold(
    public val uses: List<String>,
    public val refuses: List<FollowerFollowCasesRefusesItem>,
    public val fails: List<FollowerFollowCasesFailsItem>,
)

/** `bus_registry_kind` of the model of FollowerFollowCases. */
@Generated
@Serializable
public enum class FollowerFollowCasesBusRegistryKind(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("resource")
    Resource("resource"),

    @SerialName("vocabulary")
    Vocabulary("vocabulary"),

    @SerialName("principal")
    Principal("principal"),

    @SerialName("conversation")
    Conversation("conversation"),
}

/** `with_no_cursor` of the model of FollowerFollowCases. */
@Generated
@Serializable
public enum class FollowerFollowCasesWithNoCursor(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("from-the-first")
    FromTheFirst("from-the-first"),

    @SerialName("own-start")
    OwnStart("own-start"),
}

/** `start` of the model of FollowerFollowCases. */
@Generated
@Serializable
public data class FollowerFollowCasesStart(
    public val start: Boolean,
) {
    init {
        require(start == true) { "FollowerFollowCasesStart states start as true" }
    }
}

/** `record_record` of the model of FollowerFollowCases. */
@Generated
@Serializable
public data class FollowerFollowCasesRecordRecord(
    public val log: String,
    public val type: String,
)

/** `record` of the model of FollowerFollowCases. */
@Generated
@Serializable
public data class FollowerFollowCasesRecord(
    public val record: FollowerFollowCasesRecordRecord,
)

/** `deliver` of the model of FollowerFollowCases. */
@Generated
@Serializable
public data class FollowerFollowCasesDeliver(
    public val deliver: FollowerFollowCasesRefusesItem,
)

/** `drop` of the model of FollowerFollowCases. */
@Generated
@Serializable
public data class FollowerFollowCasesDrop(
    public val drop: Boolean,
) {
    init {
        require(drop == true) { "FollowerFollowCasesDrop states drop as true" }
    }
}

/** `reopen` of the model of FollowerFollowCases. */
@Generated
@Serializable
public data class FollowerFollowCasesReopen(
    public val reopen: Boolean,
) {
    init {
        require(reopen == true) { "FollowerFollowCasesReopen states reopen as true" }
    }
}

/** `steps_item` of the model of FollowerFollowCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = FollowerFollowCasesStepsItemSerializer::class)
public sealed interface FollowerFollowCasesStepsItem {
    /** The case Start: its payload, as `value`. */
    @Serializable(with = FollowerFollowCasesStepsItem.Start.Serializer::class)
    public data class Start(public val value: FollowerFollowCasesStart) : FollowerFollowCasesStepsItem {
        internal object Serializer : WrapperSerializer<FollowerFollowCasesStepsItem.Start, FollowerFollowCasesStart>(FollowerFollowCasesStepsItem.Start::class, FollowerFollowCasesStart.serializer(), { FollowerFollowCasesStepsItem.Start(it) }, FollowerFollowCasesStepsItem.Start::value)
    }

    /** The case Record: its payload, as `value`. */
    @Serializable(with = FollowerFollowCasesStepsItem.Record.Serializer::class)
    public data class Record(public val value: FollowerFollowCasesRecord) : FollowerFollowCasesStepsItem {
        internal object Serializer : WrapperSerializer<FollowerFollowCasesStepsItem.Record, FollowerFollowCasesRecord>(FollowerFollowCasesStepsItem.Record::class, FollowerFollowCasesRecord.serializer(), { FollowerFollowCasesStepsItem.Record(it) }, FollowerFollowCasesStepsItem.Record::value)
    }

    /** The case Deliver: its payload, as `value`. */
    @Serializable(with = FollowerFollowCasesStepsItem.Deliver.Serializer::class)
    public data class Deliver(public val value: FollowerFollowCasesDeliver) : FollowerFollowCasesStepsItem {
        internal object Serializer : WrapperSerializer<FollowerFollowCasesStepsItem.Deliver, FollowerFollowCasesDeliver>(FollowerFollowCasesStepsItem.Deliver::class, FollowerFollowCasesDeliver.serializer(), { FollowerFollowCasesStepsItem.Deliver(it) }, FollowerFollowCasesStepsItem.Deliver::value)
    }

    /** The case Drop: its payload, as `value`. */
    @Serializable(with = FollowerFollowCasesStepsItem.Drop.Serializer::class)
    public data class Drop(public val value: FollowerFollowCasesDrop) : FollowerFollowCasesStepsItem {
        internal object Serializer : WrapperSerializer<FollowerFollowCasesStepsItem.Drop, FollowerFollowCasesDrop>(FollowerFollowCasesStepsItem.Drop::class, FollowerFollowCasesDrop.serializer(), { FollowerFollowCasesStepsItem.Drop(it) }, FollowerFollowCasesStepsItem.Drop::value)
    }

    /** The case Reopen: its payload, as `value`. */
    @Serializable(with = FollowerFollowCasesStepsItem.Reopen.Serializer::class)
    public data class Reopen(public val value: FollowerFollowCasesReopen) : FollowerFollowCasesStepsItem {
        internal object Serializer : WrapperSerializer<FollowerFollowCasesStepsItem.Reopen, FollowerFollowCasesReopen>(FollowerFollowCasesStepsItem.Reopen::class, FollowerFollowCasesReopen.serializer(), { FollowerFollowCasesStepsItem.Reopen(it) }, FollowerFollowCasesStepsItem.Reopen::value)
    }
}

internal object FollowerFollowCasesStepsItemSerializer : SignatureUnionSerializer<FollowerFollowCasesStepsItem>(
    FollowerFollowCasesStepsItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("start"),
                allowed = listOf("start"),
                fixed = listOf("start" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("record"),
                allowed = listOf("record"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("deliver"),
                allowed = listOf("deliver"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("drop"),
                allowed = listOf("drop"),
                fixed = listOf("drop" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("reopen"),
                allowed = listOf("reopen"),
                fixed = listOf("reopen" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            FollowerFollowCasesStepsItem.Start.serializer(),
            FollowerFollowCasesStepsItem.Record.serializer(),
            FollowerFollowCasesStepsItem.Deliver.serializer(),
            FollowerFollowCasesStepsItem.Drop.serializer(),
            FollowerFollowCasesStepsItem.Reopen.serializer(),
        )
    },
)

/** `how` of the model of FollowerFollowCases. */
@Generated
@Serializable
public enum class FollowerFollowCasesHow(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("applied")
    Applied("applied"),

    @SerialName("nothing")
    Nothing("nothing"),

    @SerialName("refused")
    Refused("refused"),
}

/** `value_item` of the model of FollowerFollowCases. */
@Generated
@Serializable
public data class FollowerFollowCasesValueItem(
    public val sequence: Long,
    public val how: FollowerFollowCasesHow,
)

/** `cases_item` of the model of FollowerFollowCases. */
@Generated
@Serializable
public data class FollowerFollowCasesCasesItem(
    public val why: String,
    public val record: Map<String, List<String>>,
    public val fold: FollowerFollowCasesFold,
    public val follows: List<FollowerFollowCasesBusRegistryKind>,
    public val cursors: Map<String, Long>,
    public val withNoCursor: FollowerFollowCasesWithNoCursor,
    public val steps: List<FollowerFollowCasesStepsItem>,
    public val taken: Map<String, List<FollowerFollowCasesValueItem>>,
    public val cursorsAfter: Map<String, Long>,
    public val stopped: List<String>,
    public val startedOwnWay: List<String>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class FollowerFollowCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<FollowerFollowCasesCasesItem>,
)
