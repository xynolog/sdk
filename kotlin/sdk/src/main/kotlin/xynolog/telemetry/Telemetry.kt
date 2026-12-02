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
 * It takes OpenTelemetry's API and nothing more, so every OpenTelemetry choice
 * is the application's: every call here does nothing until the process
 * installs its OpenTelemetry as the global one, and a trace travels by the
 * propagators that one names. The global one is asked for each time it is
 * used, and never installed here, so a process that installs its own after
 * this SDK has begun is still told.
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

    /** The headers that carry the trace the current work is in: none when it is in none. */
    fun headers(): Map<String, String> = carried(Context.current())

    /** The trace the current work is in, as the wire carries one: none when it is in none. */
    fun active(): TraceCarrier? = carrierOf(Context.current())

    private fun carried(context: Context): Map<String, String> {
        val carrier = mutableMapOf<String, String>()
        otel().propagators.textMapPropagator.inject(context, carrier) { into, key, value -> into?.put(key, value) }
        return carrier
    }

    /** The trace `context` is in, as the wire carries one: none when its propagators carry none. */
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
     * Mark a frame's arrival, in the trace it was sent under; one sent under
     * none begins a trace of its own. Returns the trace the work done for the
     * frame continues: the arrival's own span when one was recorded, and what
     * the frame brought otherwise.
     */
    fun received(channel: String, scope: ResourceId?, sentUnder: TraceCarrier?): TraceCarrier? {
        val parent = extracted(sentUnder)
        val row = TelemetryTable.BUS_RECV
        val span = otel().getTracer(SCOPE).spanBuilder(row.name.replace(CHANNEL, channel))
            .setParent(parent)
            .setSpanKind(row.kind)
            .setAllAttributes(onTheBus(channel, scope))
            .startSpan()
        span.end()
        return carrierOf(parent.with(span)) ?: sentUnder
    }

    /**
     * A trace begun for a frame that arrived on `channel` in none that can be
     * carried on, of nothing else: a span of no parent begun through the
     * installed tracer marks the arrival, so the process's sampler decides
     * whether the trace is sampled. With no tracer installed none is begun,
     * and the trace's ids are drawn here, as the SDK's identifiers are (a
     * random UUID's bits, never all zero, since each states its version),
     * and it is written unsampled: W3C's flag says only that the caller may
     * have recorded it. It is written as the wire carries a trace, whatever
     * propagator the process has installed, or none.
     */
    fun freshTrace(channel: String): TraceCarrier {
        val row = TelemetryTable.BUS_RECV
        val span = otel().getTracer(SCOPE).spanBuilder(row.name.replace(CHANNEL, channel))
            .setNoParent()
            .setSpanKind(row.kind)
            .setAllAttributes(onTheBus(channel, null))
            .startSpan()
        span.end()
        val begun = span.spanContext.takeIf { it.isValid } ?: unsampled()
        val carrier = mutableMapOf<String, String>()
        W3CTraceContextPropagator.getInstance().inject(Span.wrap(begun).storeInContext(Context.root()), carrier) { into, key, value -> into?.put(key, value) }
        return TraceCarrier(carrier.getValue("traceparent"))
    }

    private fun unsampled(): SpanContext {
        val trace = UUID.randomUUID()
        return SpanContext.create(TraceId.fromLongs(trace.mostSignificantBits, trace.leastSignificantBits), SpanId.fromLong(UUID.randomUUID().mostSignificantBits), TraceFlags.getDefault(), TraceState.getDefault())
    }

    /** An upload, run in its span: its size where its source states one. */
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

/** The trace `carried` states, as OpenTelemetry's context: the root when it states none. */
private fun extracted(carried: TraceCarrier?): Context {
    val sent = carried ?: return Context.root()
    val carrier = wireJson.encodeToJsonElement(TraceCarrier.serializer(), sent).jsonObject.mapValues { it.value.jsonPrimitive.content }
    return GlobalOpenTelemetry.getOrNoop().propagators.textMapPropagator.extract(Context.root(), carrier, MapGetter)
}

/** The trace `carried` states, as a coroutine's context. */
internal fun continuing(carried: TraceCarrier): CoroutineContext = extracted(carried).inCoroutines()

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
