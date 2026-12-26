// Generated from the model of specs/src/client/state-units.json; do not edit.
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

/** `fixtures` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsFixtures(
    public val context: JsonElement,
    public val generation: JsonElement,
)

/** `answers` of the model of ClientStateUnits. */
@Generated
@Serializable
public enum class ClientStateUnitsAnswers(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("refuses")
    Refuses("refuses"),

    @SerialName("never")
    Never("never"),

    @SerialName("jobs")
    Jobs("jobs"),
}

/** `transport` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsTransport(
    public val answers: ClientStateUnitsAnswers,
    public val replies: Map<String, List<JsonElement>>? = null,
    public val delayMs: Long? = null,
)

/** `object_` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsObject(
    public val timing: String,
    public val times: WireNumber? = null,
    public val plusMs: Long? = null,
)

/** `pass` of the model of ClientStateUnits: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientStateUnitsPassSerializer::class)
public sealed interface ClientStateUnitsPass {
    /** The case Integer: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsPass.Integer.Serializer::class)
    public data class Integer(public val value: Long) : ClientStateUnitsPass {
        internal object Serializer : WrapperSerializer<ClientStateUnitsPass.Integer, Long>(ClientStateUnitsPass.Integer::class, Long.serializer(), { ClientStateUnitsPass.Integer(it) }, ClientStateUnitsPass.Integer::value)
    }

    /** The case Object: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsPass.Object.Serializer::class)
    public data class Object(public val value: ClientStateUnitsObject) : ClientStateUnitsPass {
        internal object Serializer : WrapperSerializer<ClientStateUnitsPass.Object, ClientStateUnitsObject>(ClientStateUnitsPass.Object::class, ClientStateUnitsObject.serializer(), { ClientStateUnitsPass.Object(it) }, ClientStateUnitsPass.Object::value)
    }
}

internal object ClientStateUnitsPassSerializer : SignatureUnionSerializer<ClientStateUnitsPass>(
    ClientStateUnitsPass::class,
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
            ClientStateUnitsPass.Integer.serializer(),
            ClientStateUnitsPass.Object.serializer(),
        )
    },
)

/** `made_value` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsMadeValue(
    public val resourceId: String? = null,
    public val locale: String? = null,
    public val delayMs: ClientStateUnitsPass? = null,
    public val debounceMs: Long? = null,
    public val initialQuery: String? = null,
)

/** `say` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsSay(
    public val say: String,
    public val correlationId: String? = null,
    public val payload: JsonElement,
)

/** `deliver` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsDeliver(
    public val deliver: String,
    public val correlationId: String? = null,
    public val payload: JsonElement,
)

/** `answer` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsAnswer(
    public val answer: String,
    public val nth: Long,
    public val reply: String,
    public val payload: JsonElement,
)

/** `queue_reply` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsQueueReply(
    public val queueReply: String,
    public val response: JsonElement,
)

/** `invoke` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsInvoke(
    public val invoke: String,
    public val of: String,
    public val args: Map<String, JsonElement>,
)

/** `steps_item_pass` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsStepsItemPass(
    public val pass: ClientStateUnitsPass,
)

/** `dispose` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsDispose(
    public val dispose: String,
)

/** `answer_search` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsAnswerSearch(
    public val answerSearch: Long,
    public val results: List<String>?,
)

/** `expect` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsExpect(
    public val expect: Map<String, Map<String, JsonElement>>,
)

/** `sent_payloads` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsSentPayloads(
    public val sent: String,
    public val payloads: List<JsonElement>,
)

/** `sent_count` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsSentCount(
    public val sent: String,
    public val count: Long,
)

/** `nothing_sent` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsNothingSent(
    public val nothingSent: Boolean,
) {
    init {
        require(nothingSent == true) { "ClientStateUnitsNothingSent states nothingSent as true" }
    }
}

/** `correlation_id_object` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsCorrelationIdObject(
    public val sent: String,
    public val nth: Long,
)

/** `correlation_id` of the model of ClientStateUnits: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientStateUnitsCorrelationIdSerializer::class)
public sealed interface ClientStateUnitsCorrelationId {
    /** The case String: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsCorrelationId.String.Serializer::class)
    public data class String(public val value: kotlin.String) : ClientStateUnitsCorrelationId {
        internal object Serializer : WrapperSerializer<ClientStateUnitsCorrelationId.String, kotlin.String>(ClientStateUnitsCorrelationId.String::class, kotlin.String.serializer(), { ClientStateUnitsCorrelationId.String(it) }, ClientStateUnitsCorrelationId.String::value)
    }

    /** The case Object: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsCorrelationId.Object.Serializer::class)
    public data class Object(public val value: ClientStateUnitsCorrelationIdObject) : ClientStateUnitsCorrelationId {
        internal object Serializer : WrapperSerializer<ClientStateUnitsCorrelationId.Object, ClientStateUnitsCorrelationIdObject>(ClientStateUnitsCorrelationId.Object::class, ClientStateUnitsCorrelationIdObject.serializer(), { ClientStateUnitsCorrelationId.Object(it) }, ClientStateUnitsCorrelationId.Object::value)
    }
}

internal object ClientStateUnitsCorrelationIdSerializer : SignatureUnionSerializer<ClientStateUnitsCorrelationId>(
    ClientStateUnitsCorrelationId::class,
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
                required = listOf("sent", "nth"),
                allowed = listOf("sent", "nth"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientStateUnitsCorrelationId.String.serializer(),
            ClientStateUnitsCorrelationId.Object.serializer(),
        )
    },
)

/** `heard_item` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsHeardItem(
    public val channel: String,
    public val correlationId: ClientStateUnitsCorrelationId? = null,
    public val payload: JsonElement,
)

/** `heard` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsHeard(
    public val heard: List<ClientStateUnitsHeardItem>,
)

/** `ended` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsEnded(
    public val ended: Map<String, List<String>>,
)

/** `bus_destroyed` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsBusDestroyed(
    public val busDestroyed: Boolean,
)

/** `searched` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsSearched(
    public val searched: List<String>,
)

/** `reopen` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsReopen(
    public val reopen: Boolean,
) {
    init {
        require(reopen == true) { "ClientStateUnitsReopen states reopen as true" }
    }
}

/** `steps_item` of the model of ClientStateUnits: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientStateUnitsStepsItemSerializer::class)
public sealed interface ClientStateUnitsStepsItem {
    /** The case String: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.String.Serializer::class)
    public data class String(public val value: kotlin.String) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.String, kotlin.String>(ClientStateUnitsStepsItem.String::class, kotlin.String.serializer(), { ClientStateUnitsStepsItem.String(it) }, ClientStateUnitsStepsItem.String::value)
    }

    /** The case Say: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.Say.Serializer::class)
    public data class Say(public val value: ClientStateUnitsSay) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.Say, ClientStateUnitsSay>(ClientStateUnitsStepsItem.Say::class, ClientStateUnitsSay.serializer(), { ClientStateUnitsStepsItem.Say(it) }, ClientStateUnitsStepsItem.Say::value)
    }

    /** The case Deliver: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.Deliver.Serializer::class)
    public data class Deliver(public val value: ClientStateUnitsDeliver) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.Deliver, ClientStateUnitsDeliver>(ClientStateUnitsStepsItem.Deliver::class, ClientStateUnitsDeliver.serializer(), { ClientStateUnitsStepsItem.Deliver(it) }, ClientStateUnitsStepsItem.Deliver::value)
    }

    /** The case Answer: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.Answer.Serializer::class)
    public data class Answer(public val value: ClientStateUnitsAnswer) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.Answer, ClientStateUnitsAnswer>(ClientStateUnitsStepsItem.Answer::class, ClientStateUnitsAnswer.serializer(), { ClientStateUnitsStepsItem.Answer(it) }, ClientStateUnitsStepsItem.Answer::value)
    }

    /** The case Queue_reply: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.QueueReply.Serializer::class)
    public data class QueueReply(public val value: ClientStateUnitsQueueReply) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.QueueReply, ClientStateUnitsQueueReply>(ClientStateUnitsStepsItem.QueueReply::class, ClientStateUnitsQueueReply.serializer(), { ClientStateUnitsStepsItem.QueueReply(it) }, ClientStateUnitsStepsItem.QueueReply::value)
    }

    /** The case Invoke: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.Invoke.Serializer::class)
    public data class Invoke(public val value: ClientStateUnitsInvoke) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.Invoke, ClientStateUnitsInvoke>(ClientStateUnitsStepsItem.Invoke::class, ClientStateUnitsInvoke.serializer(), { ClientStateUnitsStepsItem.Invoke(it) }, ClientStateUnitsStepsItem.Invoke::value)
    }

    /** The case Pass: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.Pass.Serializer::class)
    public data class Pass(public val value: ClientStateUnitsStepsItemPass) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.Pass, ClientStateUnitsStepsItemPass>(ClientStateUnitsStepsItem.Pass::class, ClientStateUnitsStepsItemPass.serializer(), { ClientStateUnitsStepsItem.Pass(it) }, ClientStateUnitsStepsItem.Pass::value)
    }

    /** The case Dispose: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.Dispose.Serializer::class)
    public data class Dispose(public val value: ClientStateUnitsDispose) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.Dispose, ClientStateUnitsDispose>(ClientStateUnitsStepsItem.Dispose::class, ClientStateUnitsDispose.serializer(), { ClientStateUnitsStepsItem.Dispose(it) }, ClientStateUnitsStepsItem.Dispose::value)
    }

    /** The case Answer_search: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.AnswerSearch.Serializer::class)
    public data class AnswerSearch(public val value: ClientStateUnitsAnswerSearch) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.AnswerSearch, ClientStateUnitsAnswerSearch>(ClientStateUnitsStepsItem.AnswerSearch::class, ClientStateUnitsAnswerSearch.serializer(), { ClientStateUnitsStepsItem.AnswerSearch(it) }, ClientStateUnitsStepsItem.AnswerSearch::value)
    }

    /** The case Expect: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.Expect.Serializer::class)
    public data class Expect(public val value: ClientStateUnitsExpect) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.Expect, ClientStateUnitsExpect>(ClientStateUnitsStepsItem.Expect::class, ClientStateUnitsExpect.serializer(), { ClientStateUnitsStepsItem.Expect(it) }, ClientStateUnitsStepsItem.Expect::value)
    }

    /** The case Sent_payloads: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.SentPayloads.Serializer::class)
    public data class SentPayloads(public val value: ClientStateUnitsSentPayloads) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.SentPayloads, ClientStateUnitsSentPayloads>(ClientStateUnitsStepsItem.SentPayloads::class, ClientStateUnitsSentPayloads.serializer(), { ClientStateUnitsStepsItem.SentPayloads(it) }, ClientStateUnitsStepsItem.SentPayloads::value)
    }

    /** The case Sent_count: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.SentCount.Serializer::class)
    public data class SentCount(public val value: ClientStateUnitsSentCount) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.SentCount, ClientStateUnitsSentCount>(ClientStateUnitsStepsItem.SentCount::class, ClientStateUnitsSentCount.serializer(), { ClientStateUnitsStepsItem.SentCount(it) }, ClientStateUnitsStepsItem.SentCount::value)
    }

    /** The case Nothing_sent: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.NothingSent.Serializer::class)
    public data class NothingSent(public val value: ClientStateUnitsNothingSent) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.NothingSent, ClientStateUnitsNothingSent>(ClientStateUnitsStepsItem.NothingSent::class, ClientStateUnitsNothingSent.serializer(), { ClientStateUnitsStepsItem.NothingSent(it) }, ClientStateUnitsStepsItem.NothingSent::value)
    }

    /** The case Heard: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.Heard.Serializer::class)
    public data class Heard(public val value: ClientStateUnitsHeard) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.Heard, ClientStateUnitsHeard>(ClientStateUnitsStepsItem.Heard::class, ClientStateUnitsHeard.serializer(), { ClientStateUnitsStepsItem.Heard(it) }, ClientStateUnitsStepsItem.Heard::value)
    }

    /** The case Ended: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.Ended.Serializer::class)
    public data class Ended(public val value: ClientStateUnitsEnded) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.Ended, ClientStateUnitsEnded>(ClientStateUnitsStepsItem.Ended::class, ClientStateUnitsEnded.serializer(), { ClientStateUnitsStepsItem.Ended(it) }, ClientStateUnitsStepsItem.Ended::value)
    }

    /** The case Bus_destroyed: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.BusDestroyed.Serializer::class)
    public data class BusDestroyed(public val value: ClientStateUnitsBusDestroyed) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.BusDestroyed, ClientStateUnitsBusDestroyed>(ClientStateUnitsStepsItem.BusDestroyed::class, ClientStateUnitsBusDestroyed.serializer(), { ClientStateUnitsStepsItem.BusDestroyed(it) }, ClientStateUnitsStepsItem.BusDestroyed::value)
    }

    /** The case Searched: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.Searched.Serializer::class)
    public data class Searched(public val value: ClientStateUnitsSearched) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.Searched, ClientStateUnitsSearched>(ClientStateUnitsStepsItem.Searched::class, ClientStateUnitsSearched.serializer(), { ClientStateUnitsStepsItem.Searched(it) }, ClientStateUnitsStepsItem.Searched::value)
    }

    /** The case Reopen: its payload, as `value`. */
    @Serializable(with = ClientStateUnitsStepsItem.Reopen.Serializer::class)
    public data class Reopen(public val value: ClientStateUnitsReopen) : ClientStateUnitsStepsItem {
        internal object Serializer : WrapperSerializer<ClientStateUnitsStepsItem.Reopen, ClientStateUnitsReopen>(ClientStateUnitsStepsItem.Reopen::class, ClientStateUnitsReopen.serializer(), { ClientStateUnitsStepsItem.Reopen(it) }, ClientStateUnitsStepsItem.Reopen::value)
    }
}

internal object ClientStateUnitsStepsItemSerializer : SignatureUnionSerializer<ClientStateUnitsStepsItem>(
    ClientStateUnitsStepsItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.TEXT,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = listOf(Literal.Text("settle")),
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("say", "payload"),
                allowed = listOf("say", "correlationId", "payload"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("deliver", "payload"),
                allowed = listOf("deliver", "correlationId", "payload"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("answer", "nth", "reply", "payload"),
                allowed = listOf("answer", "nth", "reply", "payload"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("queueReply", "response"),
                allowed = listOf("queueReply", "response"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("invoke", "of", "args"),
                allowed = listOf("invoke", "of", "args"),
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
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("dispose"),
                allowed = listOf("dispose"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("answerSearch", "results"),
                allowed = listOf("answerSearch", "results"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("expect"),
                allowed = listOf("expect"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("sent", "payloads"),
                allowed = listOf("sent", "payloads"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("sent", "count"),
                allowed = listOf("sent", "count"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("nothingSent"),
                allowed = listOf("nothingSent"),
                fixed = listOf("nothingSent" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("heard"),
                allowed = listOf("heard"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("ended"),
                allowed = listOf("ended"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("busDestroyed"),
                allowed = listOf("busDestroyed"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("searched"),
                allowed = listOf("searched"),
                fixed = emptyList(),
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
            ClientStateUnitsStepsItem.String.serializer(),
            ClientStateUnitsStepsItem.Say.serializer(),
            ClientStateUnitsStepsItem.Deliver.serializer(),
            ClientStateUnitsStepsItem.Answer.serializer(),
            ClientStateUnitsStepsItem.QueueReply.serializer(),
            ClientStateUnitsStepsItem.Invoke.serializer(),
            ClientStateUnitsStepsItem.Pass.serializer(),
            ClientStateUnitsStepsItem.Dispose.serializer(),
            ClientStateUnitsStepsItem.AnswerSearch.serializer(),
            ClientStateUnitsStepsItem.Expect.serializer(),
            ClientStateUnitsStepsItem.SentPayloads.serializer(),
            ClientStateUnitsStepsItem.SentCount.serializer(),
            ClientStateUnitsStepsItem.NothingSent.serializer(),
            ClientStateUnitsStepsItem.Heard.serializer(),
            ClientStateUnitsStepsItem.Ended.serializer(),
            ClientStateUnitsStepsItem.BusDestroyed.serializer(),
            ClientStateUnitsStepsItem.Searched.serializer(),
            ClientStateUnitsStepsItem.Reopen.serializer(),
        )
    },
)

/** `cases_item` of the model of ClientStateUnits. */
@Generated
@Serializable
public data class ClientStateUnitsCasesItem(
    public val unit: String,
    public val case: String,
    public val transport: ClientStateUnitsTransport,
    public val made: Map<String, ClientStateUnitsMadeValue>,
    public val listen: List<String>? = null,
    public val steps: List<ClientStateUnitsStepsItem>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ClientStateUnitsTable(
    @SerialName("\$comment")
    public val comment: String,
    public val fixtures: ClientStateUnitsFixtures,
    public val cases: List<ClientStateUnitsCasesItem>,
)
