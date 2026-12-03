package xynolog.bus

import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import xynolog.identifiers.ResourceId
import xynolog.services.ServiceEnvironmentVariable
import xynolog.services.ServiceTables
import xynolog.types.NOT_FINITE_TEXTS
import xynolog.types.ServiceTelemetryLogLinesBusOpsItem
import xynolog.types.ServiceTelemetryLogLinesBusPartsItem
import xynolog.types.TraceCarrier
import xynolog.types.finite

/** What a line says in place of a credential. */
private const val WITHHELD = "[withheld]"

/** The bus log's lines, as protocol/specs/src/service-telemetry/log-lines.json states them. */
private val BUS = ServiceTables.SERVICE_TELEMETRY_LOG_LINES.bus

/** Each of the table's parts, beside the one placeholder its text holds. */
private val PARTS: List<Pair<ServiceTelemetryLogLinesBusPartsItem, BusPart>> =
    BUS.parts.map { row -> row to BusPart.entries.single { "{${it.text}}" in row.text } }

/**
 * The bus log: with `XYNOLOG_BUS_LOG` set to anything but nothing, a line on
 * standard error for each frame a transport sends or receives, each read
 * and each upload.
 *
 *     [bus EMIT] mark:create-request scope=res-1 cid=a89a670a trace=8f3ca4ed {"resourceId":"res-1"}
 *
 * Every Xynolog SDK writes it in one form, so that the lines of several
 * processes read as one timeline (protocol/contract/EVENT-BUS.md, Wire format).
 * A line is written when what it says is done: the frame's channel, or
 * `content` for a read or an upload; each of the table's parts there is one
 * of (the resource's scope, the correlation id, the id of the trace what it
 * says travels in), as many of its characters as the table shows; and the
 * payload, as JSON, every credential's value withheld. The variable is read once, when
 * the first line would be written: it is the one environment variable this
 * SDK reads.
 */
internal object BusLog {
    private val enabled: Boolean by lazy { !System.getenv(ServiceEnvironmentVariable.XYNOLOG_BUS_LOG).isNullOrEmpty() }

    /**
     * Write the line of one frame sent or received, or of one read or upload of content, that travels in `trace`: for
     * what is sent, the trace it is sent with; for a frame received, the trace it is delivered in.
     */
    fun line(op: ServiceTelemetryLogLinesBusOpsItem, channel: String, payload: JsonObject, scope: ResourceId?, correlationId: String?, trace: TraceCarrier?) {
        if (enabled) say(busLine(op, channel, payload, scope, correlationId, trace?.traceparent))
    }

    /** Write the line of a frame received on a connection a handoff retired, after its own: the channel, and the table's note. */
    fun linger(channel: String) {
        if (enabled) say(lingerLine(channel))
    }

    private fun say(line: String) {
        synchronized(System.err) {
            System.err.println(line)
            System.err.flush()
        }
    }
}

/** What every line begins with: its op and its channel. */
private fun headed(op: ServiceTelemetryLogLinesBusOpsItem, channel: String): String = BUS.line.replace("{op}", op.value).replace("{channel}", channel)

/** The line of a frame received on a connection a handoff retired. */
internal fun lingerLine(channel: String): String = "${headed(ServiceTelemetryLogLinesBusOpsItem.LINGER, channel)} ${BUS.lingerNote}"

/** The line of one frame or content operation, written in the trace `traceparent` names. */
internal fun busLine(op: ServiceTelemetryLogLinesBusOpsItem, channel: String, payload: JsonObject, scope: ResourceId?, correlationId: String?, traceparent: String?): String =
    buildString {
        append(headed(op, channel))
        for ((row, part) in PARTS) {
            val value = when (part) {
                BusPart.Scope -> scope?.value
                BusPart.CorrelationId -> correlationId
                // A trace context's second field is the trace's id.
                BusPart.TraceId -> traceparent?.split('-')?.getOrNull(1)
            }
            if (value.isNullOrEmpty()) continue
            val shownOfIt = row.characters?.let { value.take(it.toInt()) } ?: value
            append(row.text.replace("{${part.text}}", shownOfIt))
        }
        append(' ')
        append(shown(payload))
    }

/**
 * A payload as a line shows it: as it is, less the value of each credential, wherever in it the credential is. A
 * number made from a double that is not finite is refused, as the wire's writer refuses it, since JSON has no text for it.
 */
internal fun shown(value: JsonElement): JsonElement = when (value) {
    is JsonObject -> JsonObject(value.mapValues { (name, member) -> if (name in CREDENTIAL_NAMES) JsonPrimitive(WITHHELD) else shown(member) })
    is JsonArray -> JsonArray(value.map(::shown))
    is JsonPrimitive -> value.also { if (!it.isString && it.content in NOT_FINITE_TEXTS) finite(it.content.toDouble()) }
}
