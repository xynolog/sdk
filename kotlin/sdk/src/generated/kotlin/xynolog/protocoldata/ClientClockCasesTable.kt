// Generated from the model of specs/src/client/clock-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WireNumber
import xynolog.types.WrapperSerializer

/** `subject` of the model of ClientClockCases. */
@Generated
@Serializable
public enum class ClientClockCasesSubject(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("degradedStream")
    DegradedStream("degradedStream"),

    @SerialName("deviceGrant")
    DeviceGrant("deviceGrant"),

    @SerialName("discovery")
    Discovery("discovery"),

    @SerialName("handoffLinger")
    HandoffLinger("handoffLinger"),

    @SerialName("heldJobStall")
    HeldJobStall("heldJobStall"),

    @SerialName("invalidationWindow")
    InvalidationWindow("invalidationWindow"),

    @SerialName("jobFollower")
    JobFollower("jobFollower"),

    @SerialName("jobPoll")
    JobPoll("jobPoll"),

    @SerialName("jobPollTimeout")
    JobPollTimeout("jobPollTimeout"),

    @SerialName("refusedAccountToken")
    RefusedAccountToken("refusedAccountToken"),

    @SerialName("refusedAgentGrant")
    RefusedAgentGrant("refusedAgentGrant"),

    @SerialName("refusedAgentSignIn")
    RefusedAgentSignIn("refusedAgentSignIn"),

    @SerialName("refusedBusRequest")
    RefusedBusRequest("refusedBusRequest"),

    @SerialName("refusedStream")
    RefusedStream("refusedStream"),

    @SerialName("renewal")
    Renewal("renewal"),

    @SerialName("saveDebounce")
    SaveDebounce("saveDebounce"),

    @SerialName("scopeLetGo")
    ScopeLetGo("scopeLetGo"),

    @SerialName("scopeTaken")
    ScopeTaken("scopeTaken"),

    @SerialName("sharedAccountToken")
    SharedAccountToken("sharedAccountToken"),

    @SerialName("timedOutBusRequest")
    TimedOutBusRequest("timedOutBusRequest"),

    @SerialName("unansweredEmit")
    UnansweredEmit("unansweredEmit"),

    @SerialName("unansweredRequest")
    UnansweredRequest("unansweredRequest"),

    @SerialName("unansweredStream")
    UnansweredStream("unansweredStream"),

    @SerialName("unreachableAgentSignIn")
    UnreachableAgentSignIn("unreachableAgentSignIn"),
}

/** `counted` of the model of ClientClockCases. */
@Generated
@Serializable
public data class ClientClockCasesCounted(
    public val counted: Long,
)

/** `object_` of the model of ClientClockCases. */
@Generated
@Serializable
public data class ClientClockCasesObject(
    public val timing: String,
    public val times: WireNumber? = null,
    public val plusMs: Long? = null,
)

/** `pass_pass` of the model of ClientClockCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientClockCasesPassPassSerializer::class)
public sealed interface ClientClockCasesPassPass {
    /** The case Integer: its payload, as `value`. */
    @Serializable(with = ClientClockCasesPassPass.Integer.Serializer::class)
    public data class Integer(public val value: Long) : ClientClockCasesPassPass {
        internal object Serializer : WrapperSerializer<ClientClockCasesPassPass.Integer, Long>(ClientClockCasesPassPass.Integer::class, Long.serializer(), { ClientClockCasesPassPass.Integer(it) }, ClientClockCasesPassPass.Integer::value)
    }

    /** The case Object: its payload, as `value`. */
    @Serializable(with = ClientClockCasesPassPass.Object.Serializer::class)
    public data class Object(public val value: ClientClockCasesObject) : ClientClockCasesPassPass {
        internal object Serializer : WrapperSerializer<ClientClockCasesPassPass.Object, ClientClockCasesObject>(ClientClockCasesPassPass.Object::class, ClientClockCasesObject.serializer(), { ClientClockCasesPassPass.Object(it) }, ClientClockCasesPassPass.Object::value)
    }
}

internal object ClientClockCasesPassPassSerializer : SignatureUnionSerializer<ClientClockCasesPassPass>(
    ClientClockCasesPassPass::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.INTEGER,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("timing"),
                allowed = listOf("timing", "times", "plusMs"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientClockCasesPassPass.Integer.serializer(),
            ClientClockCasesPassPass.Object.serializer(),
        )
    },
)

/** `pass` of the model of ClientClockCases. */
@Generated
@Serializable
public data class ClientClockCasesPass(
    public val pass: ClientClockCasesPassPass,
)

/** `item_steps_item` of the model of ClientClockCases. */
@Generated
@Serializable
public enum class ClientClockCasesItemStepsItem(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("settle")
    Settle("settle"),

    @SerialName("act")
    Act("act"),
}

/** `steps_item` of the model of ClientClockCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientClockCasesStepsItemSerializer::class)
public sealed interface ClientClockCasesStepsItem {
    /** The case String: its payload, as `value`. */
    @Serializable(with = ClientClockCasesStepsItem.String.Serializer::class)
    public data class String(public val value: ClientClockCasesItemStepsItem) : ClientClockCasesStepsItem {
        internal object Serializer : WrapperSerializer<ClientClockCasesStepsItem.String, ClientClockCasesItemStepsItem>(ClientClockCasesStepsItem.String::class, ClientClockCasesItemStepsItem.serializer(), { ClientClockCasesStepsItem.String(it) }, ClientClockCasesStepsItem.String::value)
    }

    /** The case Counted: its payload, as `value`. */
    @Serializable(with = ClientClockCasesStepsItem.Counted.Serializer::class)
    public data class Counted(public val value: ClientClockCasesCounted) : ClientClockCasesStepsItem {
        internal object Serializer : WrapperSerializer<ClientClockCasesStepsItem.Counted, ClientClockCasesCounted>(ClientClockCasesStepsItem.Counted::class, ClientClockCasesCounted.serializer(), { ClientClockCasesStepsItem.Counted(it) }, ClientClockCasesStepsItem.Counted::value)
    }

    /** The case Pass: its payload, as `value`. */
    @Serializable(with = ClientClockCasesStepsItem.Pass.Serializer::class)
    public data class Pass(public val value: ClientClockCasesPass) : ClientClockCasesStepsItem {
        internal object Serializer : WrapperSerializer<ClientClockCasesStepsItem.Pass, ClientClockCasesPass>(ClientClockCasesStepsItem.Pass::class, ClientClockCasesPass.serializer(), { ClientClockCasesStepsItem.Pass(it) }, ClientClockCasesStepsItem.Pass::value)
    }
}

internal object ClientClockCasesStepsItemSerializer : SignatureUnionSerializer<ClientClockCasesStepsItem>(
    ClientClockCasesStepsItem::class,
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
                required = listOf("counted"),
                allowed = listOf("counted"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("pass"),
                allowed = listOf("pass"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientClockCasesStepsItem.String.serializer(),
            ClientClockCasesStepsItem.Counted.serializer(),
            ClientClockCasesStepsItem.Pass.serializer(),
        )
    },
)

/** `given` of the model of ClientClockCases. */
@Generated
@Serializable
public data class ClientClockCasesGiven(
    public val retryAfterSeconds: Long? = null,
    public val lifetimeSeconds: Long? = null,
    public val intervalSeconds: Long? = null,
    public val answers: List<String>? = null,
    public val status: Long? = null,
)

/** `cases_item` of the model of ClientClockCases. */
@Generated
@Serializable
public data class ClientClockCasesCasesItem(
    public val subject: ClientClockCasesSubject,
    public val case: String,
    public val steps: List<ClientClockCasesStepsItem>,
    public val given: ClientClockCasesGiven? = null,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ClientClockCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<ClientClockCasesCasesItem>,
)
