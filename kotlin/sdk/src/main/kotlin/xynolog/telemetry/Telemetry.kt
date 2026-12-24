package xynolog.telemetry

import io.opentelemetry.api.GlobalOpenTelemetry
import io.opentelemetry.api.OpenTelemetry
import io.opentelemetry.api.common.AttributeKey
import io.opentelemetry.api.common.Attributes
import io.opentelemetry.api.trace.Span
import io.opentelemetry.api.trace.SpanContext
import io.opentelemetry.api.trace.SpanId
import io.opentelemetry.api.trace.SpanKind
import io.opentelemetry.api.trace.StatusCode
import io.opentelemetry.api.trace.TraceFlags
import io.opentelemetry.api.trace.TraceId
import io.opentelemetry.api.trace.TraceState
import io.opentelemetry.api.trace.propagation.W3CTraceContextPropagator
import io.opentelemetry.context.Context
import io.opentelemetry.context.Scope
import io.opentelemetry.context.propagation.TextMapGetter
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.ThreadContextElement
import kotlinx.coroutines.future.future
import kotlinx.coroutines.withContext
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import xynolog.identifiers.ResourceId
import xynolog.types.TraceCarrier
import xynolog.types.wireJson
import java.util.UUID
import java.util.concurrent.CompletableFuture
import kotlin.coroutines.CoroutineContext

/** A span of the telemetry table: its name, which may hold `{channel}`, and its kind. */
internal class SpanRow(val name: String, val kind: SpanKind)

/** A counter of the telemetry table: its name, and what it counts. */
internal class MetricRow(val name: String, val meaning: String)

private const val SCOPE = "xynolog"
private const val CHANNEL = "{channel}"

private val BUS_CHANNEL = AttributeKey.stringKey(ATTR_BUS_CHANNEL)
private val BUS_SCOPE = AttributeKey.stringKey(ATTR_BUS_SCOPE)
private val CONTENT_FORMAT = AttributeKey.stringKey(ATTR_CONTENT_FORMAT)
private val CONTENT_SIZE_BYTES = AttributeKey.longKey(ATTR_CONTENT_SIZE_BYTES)
private val CONTENT_STREAM = AttributeKey.booleanKey(ATTR_CONTENT_STREAM)
private val RESOURCE_ID = AttributeKey.stringKey(ATTR_RESOURCE_ID)

/**
 * What this SDK's transports tell OpenTelemetry (protocol/specs/src/sdk-telemetry/telemetry.json).
 *
 * It takes OpenTelemetry's API and nothing more, so the tracer and the meter
 * are the application's: every call here does nothing until the process
 * installs its OpenTelemetry as the global one. The global one is asked for
 * each time it is used, and never installed here, so a process that installs
 * its own after this SDK has begun is still told. A trace is read and written
 * as the wire carries one, W3C trace context, whatever propagators the
 * process's OpenTelemetry names, or none.
 *
 * A request carries the trace it was made in: work launched on a caller's
 * behalf runs in the caller's trace, and a span current while a request is
 * sent puts its trace in the request's headers. A frame brings the trace it
 * was sent under, and the span that marks its arrival continues that trace.
 */
internal object Telemetry {
    /** The process's OpenTelemetry, asked for without installing one: a process that has none yet may install its own later. */
    private fun otel(): OpenTelemetry = GlobalOpenTelemetry.getOrNoop()

    /** Run `work` in a span of `row`, current while it runs, so what it sends carries the span's trace. */
    suspend fun <T> within(row: SpanRow, attributes: Attributes, channel: String = "", work: suspend () -> T): T {
        val span = otel().getTracer(SCOPE).spanBuilder(row.name.replace(CHANNEL, channel))
            .setSpanKind(row.kind)
            .setAllAttributes(attributes)
            .startSpan()
        try {
            return withContext(Context.current().with(span).inCoroutines()) { work() }
        } catch (error: Throwable) {
            span.setStatus(StatusCode.ERROR)
            throw error
        } finally {
            span.end()
        }
    }

    /** The headers that carry the trace the current work is in, as W3C trace context: none when it is in none. */
    fun headers(): Map<String, String> = carried(Context.current())

    /** The trace the current work is in, as the wire carries one: none when it is in none. */
    fun active(): TraceCarrier? = carrierOf(Context.current())

    /** The trace `context` is in, written as W3C trace context, whatever propagators the process names. */
    private fun carried(context: Context): Map<String, String> {
        val carrier = mutableMapOf<String, String>()
        W3CTraceContextPropagator.getInstance().inject(context, carrier) { into, key, value -> into?.put(key, value) }
        return carrier
    }

    /** The trace `context` is in, as the wire carries one: none when it is in none. */
    private fun carrierOf(context: Context): TraceCarrier? {
        val carried = carried(context)
        val traceparent = carried["traceparent"] ?: return null
        return TraceCarrier(traceparent, carried["tracestate"]?.takeIf { it.isNotEmpty() })
    }

    private fun onTheBus(channel: String, scope: ResourceId?): Attributes =
        if (scope == null) Attributes.of(BUS_CHANNEL, channel) else Attributes.of(BUS_CHANNEL, channel, BUS_SCOPE, scope.value)

    /** One emit: counted as sent, and run in its span. */
    suspend fun <T> emitting(channel: String, scope: ResourceId?, work: suspend () -> T): T {
        val attributes = onTheBus(channel, scope)
        val sent = TelemetryTable.XYNOLOG_BUS_SENT
        otel().getMeter(SCOPE).counterBuilder(sent.name).setDescription(sent.meaning).build().add(1, attributes)
        return within(TelemetryTable.BUS_EMIT, attributes, channel, work)
    }

    /**
     * Mark a frame's arrival with a span begun through the installed tracer:
     * a child of the trace the frame was sent under, read as the wire writes
     * one (W3C's), and of no parent, never the active span, when it was sent
     * under none, so the process's sampler decides whether that new trace is
     * sampled. Returns the trace the work done for the frame continues, written
     * as the wire carries one: the arrival's own span when the tracer recorded
     * it, and otherwise what the frame brought, which is none for a frame sent
     * under none.
     */
    fun received(channel: String, scope: ResourceId?, sentUnder: TraceCarrier?): TraceCarrier? {
        val row = TelemetryTable.BUS_RECV
        val span = otel().getTracer(SCOPE).spanBuilder(row.name.replace(CHANNEL, channel))
            .setParent(extracted(Context.root(), sentUnder))
            .setSpanKind(row.kind)
            .setAllAttributes(onTheBus(channel, scope))
            .startSpan()
        val recorded = span.isRecording
        span.end()
        return if (recorded) written(span.spanContext) else sentUnder
    }

    /** An upload, run in its span: its files' size together where each one's source states its own. */
    suspend fun <T> putting(mediaType: String, sizeBytes: Long?, work: suspend () -> T): T {
        val attributes = if (sizeBytes == null) Attributes.of(CONTENT_FORMAT, mediaType) else Attributes.of(CONTENT_FORMAT, mediaType, CONTENT_SIZE_BYTES, sizeBytes)
        return within(TelemetryTable.CONTENT_PUT, attributes, work = work)
    }

    /** A read of a resource's bytes, run in its span. */
    suspend fun <T> getting(resourceId: ResourceId, stream: Boolean, work: suspend () -> T): T {
        val attributes = if (stream) Attributes.of(RESOURCE_ID, resourceId.value, CONTENT_STREAM, true) else Attributes.of(RESOURCE_ID, resourceId.value)
        return within(TelemetryTable.CONTENT_GET, attributes, work = work)
    }

    /** A read of a resource's description, run in its span. */
    suspend fun <T> gettingGraph(resourceId: ResourceId, work: suspend () -> T): T =
        within(TelemetryTable.CONTENT_GET_GRAPH, Attributes.of(RESOURCE_ID, resourceId.value), work = work)

    /** A read of a resource's annotations, run in its span. */
    suspend fun <T> gettingAnnotations(resourceId: ResourceId, work: suspend () -> T): T =
        within(TelemetryTable.CONTENT_GET_ANNOTATIONS, Attributes.of(RESOURCE_ID, resourceId.value), work = work)

    /** A read of a resource's anchored text, run in its span. */
    suspend fun <T> gettingAnchoredText(resourceId: ResourceId, work: suspend () -> T): T =
        within(TelemetryTable.CONTENT_GET_ANCHORED_TEXT, Attributes.of(RESOURCE_ID, resourceId.value), work = work)
}

private object MapGetter : TextMapGetter<Map<String, String>> {
    override fun get(carrier: Map<String, String>?, key: String): String? = carrier?.get(key)
}

/** The trace the caller is in, as a coroutine's context: work launched on the caller's behalf runs in it. */
internal fun callersTrace(): CoroutineContext = Context.current().inCoroutines()

/** `onto` with the span `carried` states in place of its own, read as the wire writes one (W3C's): `onto` unchanged when it states none, or one W3C's does not read. */
private fun extracted(onto: Context, carried: TraceCarrier?): Context {
    val sent = carried ?: return onto
    val carrier = wireJson.encodeToJsonElement(TraceCarrier.serializer(), sent).jsonObject.mapValues { it.value.jsonPrimitive.content }
    return W3CTraceContextPropagator.getInstance().extract(onto, carrier, MapGetter)
}

/** The trace `context` is, written as the wire carries one (W3C's), whatever propagator the process has installed, or none. */
private fun written(context: SpanContext): TraceCarrier {
    val carrier = mutableMapOf<String, String>()
    W3CTraceContextPropagator.getInstance().inject(Span.wrap(context).storeInContext(Context.root()), carrier) { into, key, value -> into?.put(key, value) }
    return TraceCarrier(carrier.getValue("traceparent"), carrier["tracestate"]?.takeIf { it.isNotEmpty() })
}

/**
 * A trace begun here, of nothing else and in no span: for a job whose claim's
 * reply arrived in no trace the installed tracer recorded. Its ids are drawn
 * as the SDK's identifiers are, from a cryptographic source (a random UUID's
 * bits, never all zero, since each states its version), and it is written
 * unsampled: W3C's flag says only that the caller may have recorded it.
 */
internal fun freshTrace(): TraceCarrier {
    val trace = UUID.randomUUID()
    return written(SpanContext.create(TraceId.fromLongs(trace.mostSignificantBits, trace.leastSignificantBits), SpanId.fromLong(UUID.randomUUID().mostSignificantBits), TraceFlags.getDefault(), TraceState.getDefault()))
}

/**
 * The trace `carried` states, as a coroutine's context: a span started in a
 * coroutine run in it is a child of the carrier's span, and a request it sends
 * carries that trace, whichever thread it resumes on. `carried` is a trace the
 * SDK hands an application, a frame's (`Frame.trace`) or a held job's
 * (`HeldJob.trace`), read as W3C trace context, whatever propagators the
 * process's OpenTelemetry names, or none. The carried span takes the place of
 * the caller's in the caller's OpenTelemetry context, whose baggage and other
 * values what runs in it keeps; with no carrier (`null`), or one whose
 * `traceparent` is not W3C's, what runs in it runs in the caller's context
 * unchanged.
 */
public fun continuing(carried: TraceCarrier?): CoroutineContext = extracted(Context.current(), carried).inCoroutines()

/**
 * Run `work`, which does not suspend, in the trace `carried` states, as
 * [continuing]'s context runs a coroutine: for Java, and for code outside a
 * coroutine. The caller's OpenTelemetry context is current again once it
 * returns.
 */
public fun <T> continuing(carried: TraceCarrier?, work: () -> T): T = extracted(Context.current(), carried).makeCurrent().use { work() }

/**
 * Where a held job sends, as a coroutine's context: always in the job's
 * trace, `jobs` (WORKER-CONTRACT T1). A span current of that trace is kept,
 * so the worker's own spans for the job still nest what is sent; otherwise,
 * with a span of another trace current or none, what is sent continues the
 * job's carrier.
 */
internal fun inTheJobsTrace(jobs: TraceCarrier): CoroutineContext {
    val stated = Span.fromContext(extracted(Context.root(), jobs)).spanContext
    return if (Span.current().spanContext.traceId == stated.traceId) callersTrace() else continuing(jobs)
}

/** `work` as a future, for Java, run in the trace its caller is in. */
internal fun <T> CoroutineScope.futureOf(work: suspend () -> T): CompletableFuture<T> = future(callersTrace()) { work() }

/**
 * A trace made current for a coroutine: each time it resumes, its thread is
 * in the trace, and each time it suspends, the thread is put back as it was.
 * OpenTelemetry's context lives on a thread, and a coroutine moves between
 * threads.
 */
private class InTrace(private val trace: Context) : ThreadContextElement<Scope> {
    companion object Key : CoroutineContext.Key<InTrace>

    override val key: CoroutineContext.Key<InTrace> get() = Key

    override fun updateThreadContext(context: CoroutineContext): Scope = trace.makeCurrent()

    override fun restoreThreadContext(context: CoroutineContext, oldState: Scope): Unit = oldState.close()
}

/** This trace, as a coroutine's context: what runs in it runs in the trace, whichever thread it resumes on. */
private fun Context.inCoroutines(): CoroutineContext = InTrace(this)
