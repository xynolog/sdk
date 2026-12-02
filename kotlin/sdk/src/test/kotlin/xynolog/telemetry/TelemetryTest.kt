package xynolog.telemetry

import com.sun.net.httpserver.HttpServer
import io.opentelemetry.api.GlobalOpenTelemetry
import io.opentelemetry.api.baggage.Baggage
import io.opentelemetry.api.baggage.propagation.W3CBaggagePropagator
import io.opentelemetry.api.common.AttributeKey
import io.opentelemetry.api.trace.Span
import io.opentelemetry.api.trace.SpanId
import io.opentelemetry.api.trace.SpanKind
import io.opentelemetry.api.trace.TraceId
import io.opentelemetry.api.trace.propagation.W3CTraceContextPropagator
import io.opentelemetry.context.Context
import io.opentelemetry.context.propagation.ContextPropagators
import io.opentelemetry.sdk.OpenTelemetrySdk
import io.opentelemetry.sdk.common.CompletableResultCode
import io.opentelemetry.sdk.trace.SdkTracerProvider
import io.opentelemetry.sdk.trace.data.SpanData
import io.opentelemetry.sdk.trace.export.SimpleSpanProcessor
import io.opentelemetry.sdk.trace.export.SpanExporter
import io.opentelemetry.sdk.trace.samplers.Sampler
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertFalse
import org.junit.jupiter.api.Assertions.assertNotEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import xynolog.Spec
import xynolog.TransportTiming
import xynolog.bus.EventBus
import xynolog.channels.BRIDGED_CHANNELS
import xynolog.channels.Channels
import xynolog.channels.TRACE_FIELD
import xynolog.frame
import xynolog.http.HttpTransport
import xynolog.http.StreamGateway
import xynolog.http.firstOf
import xynolog.identifiers.ResourceId
import xynolog.transport.Heard
import xynolog.transport.Refused
import xynolog.types.TraceCarrier
import java.net.InetAddress
import java.net.InetSocketAddress
import java.util.concurrent.CompletableFuture
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.TimeUnit

/** Each span a test's work ended. */
private class Kept : SpanExporter {
    val spans = CopyOnWriteArrayList<SpanData>()

    override fun export(spans: Collection<SpanData>): CompletableResultCode {
        this.spans += spans
        return CompletableResultCode.ofSuccess()
    }

    override fun flush(): CompletableResultCode = CompletableResultCode.ofSuccess()

    override fun shutdown(): CompletableResultCode = CompletableResultCode.ofSuccess()
}

private const val SENT_UNDER = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01"
private const val TRACESTATE = "congo=t61rcWkgMzE"

/** What a process's OpenTelemetry may name that writes no W3C trace context: no propagator, and one of baggage alone. */
private val NOT_W3C = listOf(ContextPropagators.noop(), ContextPropagators.create(W3CBaggagePropagator.getInstance()))

/** The frames protocol/specs/src/bus/frame-cases.json delivers that were sent under no trace, each as the wire states it. */
private val SENT_UNDER_NONE: List<JsonObject> = Spec.read("bus/frame-cases.json").jsonObject.getValue("cases").jsonArray
    .map { it.jsonObject }
    .filter { it["refused"]?.jsonPrimitive?.boolean != true }
    .map { it.getValue("frame").jsonObject }
    .filter { TRACE_FIELD !in it.getValue("payload").jsonObject }

private fun JsonObject.channel(): String = getValue("channel").jsonPrimitive.content

class TelemetryTest {
    private val kept = Kept()

    @BeforeEach
    fun install() {
        GlobalOpenTelemetry.resetForTest()
        OpenTelemetrySdk.builder()
            .setTracerProvider(SdkTracerProvider.builder().addSpanProcessor(SimpleSpanProcessor.create(kept)).build())
            .setPropagators(ContextPropagators.create(W3CTraceContextPropagator.getInstance()))
            .buildAndRegisterGlobal()
    }

    @AfterEach
    fun uninstall() {
        GlobalOpenTelemetry.resetForTest()
    }

    /** Install, as the process's, an OpenTelemetry whose tracer keeps what it ends, naming `propagators`. */
    private fun installed(propagators: ContextPropagators) {
        GlobalOpenTelemetry.resetForTest()
        kept.spans.clear()
        OpenTelemetrySdk.builder()
            .setTracerProvider(SdkTracerProvider.builder().addSpanProcessor(SimpleSpanProcessor.create(kept)).build())
            .setPropagators(propagators)
            .buildAndRegisterGlobal()
    }

    @Test
    fun aSpanStartedContinuingACarriedTraceIsItsChildAndCarriesItWhateverPropagatorIsInstalled() = runBlocking {
        for (propagators in NOT_W3C) {
            installed(propagators)
            val carried = withContext(continuing(TraceCarrier(SENT_UNDER, TRACESTATE))) {
                val work = GlobalOpenTelemetry.getOrNoop().getTracer("a worker").spanBuilder("work").startSpan()
                try {
                    work.makeCurrent().use { Telemetry.headers() to Telemetry.active() }
                } finally {
                    work.end()
                }
            }
            val work = kept.spans.single { it.name == "work" }
            assertEquals("0af7651916cd43dd8448eb211c80319c", work.traceId, "$propagators")
            assertEquals("b7ad6b7169203331", work.parentSpanId, "a span started continuing a carried trace is its child, with $propagators")
            val written = "00-${work.traceId}-${work.spanId}-01"
            assertEquals(mapOf("traceparent" to written, "tracestate" to TRACESTATE), carried.first, "$propagators")
            assertEquals(TraceCarrier(written, TRACESTATE), carried.second, "$propagators")
        }
    }

    @Test
    fun aSpanStartedInWorkContinuingACarriedTraceIsItsChildAndTheCallersSpanIsCurrentAfterWhateverPropagatorIsInstalled() {
        for (propagators in NOT_W3C) {
            installed(propagators)
            val tracer = GlobalOpenTelemetry.getOrNoop().getTracer("a worker")
            val caller = tracer.spanBuilder("caller").startSpan()
            caller.makeCurrent().use {
                continuing(TraceCarrier(SENT_UNDER, TRACESTATE)) { tracer.spanBuilder("work").startSpan() }.end()
                assertEquals(caller.spanContext, Span.current().spanContext, "the caller's span is current again, with $propagators")
            }
            caller.end()
            val work = kept.spans.single { it.name == "work" }
            assertEquals("0af7651916cd43dd8448eb211c80319c", work.traceId, "$propagators")
            assertEquals("b7ad6b7169203331", work.parentSpanId, "a span started in work continuing a carried trace is its child, with $propagators")
            assertEquals("t61rcWkgMzE", work.spanContext.traceState.get("congo"), "$propagators")
        }
    }

    @Test
    fun workContinuingACarrierKeepsTheCallersBaggageAndWorkContinuingNoneOrAnUnreadableOneStaysInTheCallersSpan() = runBlocking {
        for (propagators in NOT_W3C) {
            installed(propagators)
            val caller = GlobalOpenTelemetry.getOrNoop().getTracer("a worker").spanBuilder("caller").startSpan()
            Baggage.builder().put("tenant", "acme").build().storeInContext(Context.current().with(caller)).makeCurrent().use {
                val carried = TraceCarrier(SENT_UNDER, TRACESTATE)
                assertEquals("b7ad6b7169203331" to "acme", continuing(carried) { Span.current().spanContext.spanId to Baggage.current().getEntryValue("tenant") }, "$propagators")
                assertEquals("b7ad6b7169203331" to "acme", withContext(continuing(carried)) { Span.current().spanContext.spanId to Baggage.current().getEntryValue("tenant") }, "$propagators")
                for (unread in listOf(null, TraceCarrier("00-not-a-trace", null))) {
                    val callers = caller.spanContext.spanId to "acme"
                    assertEquals(callers, continuing(unread) { Span.current().spanContext.spanId to Baggage.current().getEntryValue("tenant") }, "$unread, with $propagators")
                    assertEquals(callers, withContext(continuing(unread)) { Span.current().spanContext.spanId to Baggage.current().getEntryValue("tenant") }, "$unread, with $propagators")
                }
                assertEquals(caller.spanContext, Span.current().spanContext, "the caller's span is current again, with $propagators")
            }
            caller.end()
        }
    }

    @Test
    fun anEmitFromInsideASpanCarriesItsTraceToTheGatewayWhateverPropagatorIsInstalled() {
        for (propagators in NOT_W3C) {
            installed(propagators)
            val heard = CompletableFuture<Pair<String?, String?>>()
            val gateway = HttpServer.create(InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0)
            gateway.createContext("/bus/emit") { exchange ->
                heard.complete(exchange.requestHeaders.getFirst("traceparent") to exchange.requestHeaders.getFirst("tracestate"))
                exchange.requestBody.readAllBytes()
                exchange.sendResponseHeaders(202, -1)
                exchange.close()
            }
            gateway.start()
            try {
                HttpTransport("http://127.0.0.1:${gateway.address.port}", MutableStateFlow<String?>(null), BRIDGED_CHANNELS, TransportTiming()).use { transport ->
                    runBlocking {
                        withContext(continuing(TraceCarrier(SENT_UNDER, TRACESTATE))) { transport.emit("beckon:sparkle", JsonObject(emptyMap())) }
                    }
                }
                val span = kept.spans.single { it.name == "bus.emit:beckon:sparkle" }
                assertEquals("b7ad6b7169203331", span.parentSpanId, "an emit made in a span is its child, with $propagators")
                assertEquals("00-${span.traceId}-${span.spanId}-01" to TRACESTATE, heard.get(5, TimeUnit.SECONDS), "$propagators")
            } finally {
                gateway.stop(0)
            }
        }
    }

    @Test
    fun anEmitSendsTheTraceOfItsOwnSpanWhereverItsWorkRuns() = runBlocking {
        val scope = ResourceId.parse("res-one")!!
        // The work resumes on another thread, and its span is still the current one there.
        val sent = Telemetry.emitting("beckon:focus", scope) { withContext(Dispatchers.IO) { Telemetry.headers() } }
        val span = kept.spans.single()
        assertEquals("bus.emit:beckon:focus", span.name)
        assertEquals(SpanKind.PRODUCER, span.kind)
        assertEquals("beckon:focus", span.attributes.get(AttributeKey.stringKey("bus.channel")))
        assertEquals("res-one", span.attributes.get(AttributeKey.stringKey("bus.scope")))
        assertEquals("00-${span.traceId}-${span.spanId}", sent["traceparent"]?.substringBeforeLast('-'))
    }

    @Test
    fun aFrameIsReceivedInTheTraceItWasSentUnder() {
        val continued = Telemetry.received("beckon:focus", null, TraceCarrier(SENT_UNDER))
        val span = kept.spans.single()
        assertEquals("bus.recv:beckon:focus", span.name)
        assertEquals(SpanKind.CONSUMER, span.kind)
        assertEquals("0af7651916cd43dd8448eb211c80319c", span.traceId)
        assertEquals("b7ad6b7169203331", span.parentSpanId)
        assertEquals(null, span.attributes.get(AttributeKey.stringKey("bus.scope")))
        // The work done for the frame continues the arrival's own span.
        assertEquals("00-${span.traceId}-${span.spanId}", continued?.traceparent?.substringBeforeLast('-'))
    }

    @Test
    fun aFrameSentUnderNoTraceBeginsOneOfItsOwn() {
        val continued = Telemetry.received("beckon:focus", null, null)
        val span = kept.spans.single()
        assertFalse(span.parentSpanContext.isValid)
        assertEquals("00-${span.traceId}-${span.spanId}", continued?.traceparent?.substringBeforeLast('-'))
    }

    @Test
    fun aClaimsReplySentUnderNoTraceIsMarkedByOneSpanOfNoParentWhoseTraceTheJobTakes() {
        // The reply is read while another span is active, as a worker's code may be in one: the arrival is no child of it.
        val caller = GlobalOpenTelemetry.getOrNoop().getTracer("a caller").spanBuilder("the caller's work").startSpan()
        val trace = caller.makeCurrent().use { Telemetry.received("job:claimed", null, null) ?: freshTrace() }
        caller.end()
        val span = kept.spans.single { it.name == "bus.recv:job:claimed" }
        assertEquals(SpanKind.CONSUMER, span.kind)
        assertEquals("job:claimed", span.attributes.get(AttributeKey.stringKey("bus.channel")))
        assertFalse(span.parentSpanContext.isValid)
        // The flags are the tracer's: sampled, as its sampler said, and whatever else it states of the trace (W3C's random flag).
        assertTrue(span.spanContext.isSampled)
        assertEquals("00-${span.traceId}-${span.spanId}-${span.spanContext.traceFlags.asHex()}", trace.traceparent)
        assertEquals(listOf("bus.recv:job:claimed", "the caller's work"), kept.spans.map { it.name })
    }

    @Test
    fun aFrameIsReadAndItsArrivalWrittenAsTheWireCarriesATraceWithNoPropagatorInstalled() {
        GlobalOpenTelemetry.resetForTest()
        OpenTelemetrySdk.builder().setTracerProvider(SdkTracerProvider.builder().addSpanProcessor(SimpleSpanProcessor.create(kept)).build()).buildAndRegisterGlobal()
        val continued = Telemetry.received("beckon:focus", null, TraceCarrier(SENT_UNDER))
        val span = kept.spans.single()
        assertEquals("0af7651916cd43dd8448eb211c80319c", span.traceId)
        assertEquals("b7ad6b7169203331", span.parentSpanId)
        assertEquals("00-${span.traceId}-${span.spanId}-${span.spanContext.traceFlags.asHex()}", continued?.traceparent)
    }

    @Test
    fun aClaimsReplyWhoseArrivalTheInstalledSamplerDropsGivesTheJobAFreshUnsampledTrace() {
        GlobalOpenTelemetry.resetForTest()
        OpenTelemetrySdk.builder()
            .setTracerProvider(SdkTracerProvider.builder().setSampler(Sampler.alwaysOff()).addSpanProcessor(SimpleSpanProcessor.create(kept)).build())
            .buildAndRegisterGlobal()
        assertEquals(null, Telemetry.received("job:claimed", null, null))
        assertEquals(emptyList<SpanData>(), kept.spans)
        assertUnsampledAndFresh(freshTrace(), freshTrace())
    }

    @Test
    fun withNoTracerInstalledAClaimsReplyGivesTheJobAFreshUnsampledTrace() {
        GlobalOpenTelemetry.resetForTest()
        assertEquals(null, Telemetry.received("job:claimed", null, null))
        assertUnsampledAndFresh(freshTrace(), freshTrace())
    }

    /** Each of two fresh traces is written unsampled with valid ids, and neither's ids are the other's. */
    private fun assertUnsampledAndFresh(one: TraceCarrier, other: TraceCarrier) {
        val first = one.traceparent.split('-')
        val second = other.traceparent.split('-')
        for (fresh in listOf(first, second)) {
            assertEquals(4, fresh.size)
            assertEquals("00", fresh[0])
            assertTrue(TraceId.isValid(fresh[1]) && SpanId.isValid(fresh[2]), fresh.joinToString("-"))
            assertEquals("00", fresh[3])
        }
        assertNotEquals(first[1], second[1])
        assertNotEquals(first[2], second[2])
    }

    @Test
    fun withNoOpenTelemetryInstalledAFrameKeepsTheTraceItBrought() {
        GlobalOpenTelemetry.resetForTest()
        assertEquals(TraceCarrier(SENT_UNDER), Telemetry.received("beckon:focus", null, TraceCarrier(SENT_UNDER)))
        assertEquals(null, Telemetry.received("beckon:focus", null, null))
    }

    @Test
    fun anApplicationInstallsItsOwnOpenTelemetryAfterTheSdkHasBegun() {
        GlobalOpenTelemetry.resetForTest()
        Telemetry.received("beckon:focus", null, TraceCarrier(SENT_UNDER))
        // The SDK asked for one and installed none, so the application's is taken.
        OpenTelemetrySdk.builder().buildAndRegisterGlobal()
    }

    @Test
    fun aFutureRunsInTheTraceItsCallerIsIn() {
        val tracer = GlobalOpenTelemetry.getOrNoop().getTracer("a caller")
        val caller = tracer.spanBuilder("the caller's work").startSpan()
        val sent = caller.makeCurrent().use { CoroutineScope(Dispatchers.Default).futureOf { Telemetry.headers() }.get() }
        caller.end()
        assertEquals("00-${caller.spanContext.traceId}-${caller.spanContext.spanId}", sent["traceparent"]?.substringBeforeLast('-'))
    }

    @Test
    fun anEmitCarriesTheTraceOfItsSpanToTheGateway() {
        val heard = CompletableFuture<String?>()
        val gateway = HttpServer.create(InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0)
        gateway.createContext("/bus/emit") { exchange ->
            heard.complete(exchange.requestHeaders.getFirst("traceparent"))
            exchange.requestBody.readAllBytes()
            exchange.sendResponseHeaders(202, -1)
            exchange.close()
        }
        gateway.start()
        try {
            HttpTransport("http://127.0.0.1:${gateway.address.port}", MutableStateFlow<String?>(null), BRIDGED_CHANNELS, TransportTiming()).use { transport ->
                runBlocking { transport.emit("beckon:sparkle", JsonObject(emptyMap())) }
            }
            val span = kept.spans.single { it.name == "bus.emit:beckon:sparkle" }
            assertEquals("00-${span.traceId}-${span.spanId}", heard.get(5, TimeUnit.SECONDS)?.substringBeforeLast('-'))
        } finally {
            gateway.stop(0)
        }
    }

    @Test
    fun aFrameSentUnderNoTraceIsDeliveredInTheTraceOfItsArrivalWhenTheInstalledTracerRecordsIt() {
        val delivered = deliveredTracesOfFramesSentUnderNone()
        val arrivals = kept.spans.filter { it.name.startsWith("bus.recv:") }
        assertEquals(SENT_UNDER_NONE.map { "bus.recv:${it.channel()}" }, arrivals.map { it.name })
        arrivals.zip(delivered).forEach { (arrival, trace) ->
            assertFalse(arrival.parentSpanContext.isValid, "${arrival.name} is the root of a trace of its own")
            assertTrue(arrival.spanContext.isSampled)
            assertEquals(TraceCarrier("00-${arrival.traceId}-${arrival.spanId}-${arrival.spanContext.traceFlags.asHex()}"), trace)
        }
    }

    @Test
    fun aFrameSentUnderNoTraceWhoseArrivalTheInstalledSamplerDropsIsDeliveredInNone() {
        GlobalOpenTelemetry.resetForTest()
        OpenTelemetrySdk.builder()
            .setTracerProvider(SdkTracerProvider.builder().setSampler(Sampler.alwaysOff()).addSpanProcessor(SimpleSpanProcessor.create(kept)).build())
            .setPropagators(ContextPropagators.create(W3CTraceContextPropagator.getInstance()))
            .buildAndRegisterGlobal()
        assertEquals(List<TraceCarrier?>(SENT_UNDER_NONE.size) { null }, deliveredTracesOfFramesSentUnderNone())
        assertEquals(emptyList<SpanData>(), kept.spans.filter { it.name.startsWith("bus.recv:") })
    }

    @Test
    fun withNoTracerInstalledAFrameSentUnderNoTraceIsDeliveredInNone() {
        GlobalOpenTelemetry.resetForTest()
        assertEquals(List<TraceCarrier?>(SENT_UNDER_NONE.size) { null }, deliveredTracesOfFramesSentUnderNone())
    }

    /**
     * The trace each of `SENT_UNDER_NONE` is delivered with, carried in turn on
     * a stand-in gateway's stream: as its channel's readers are given it. The
     * client's bus the transport is bridged into is given the same trace, and
     * so is a typed read of `beckon:focus` there, as `Delivered.trace`.
     */
    private fun deliveredTracesOfFramesSentUnderNone(): List<TraceCarrier?> = runBlocking {
        assertTrue(SENT_UNDER_NONE.any { it.channel() == Channels.BECKON_FOCUS.name }, "the table delivers a frame of beckon:focus sent under no trace")
        assertTrue(SENT_UNDER_NONE.any { "scope" in it }, "the table delivers a scoped frame sent under no trace")
        StreamGateway().use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("t"), SENT_UNDER_NONE.map { it.channel() }.distinct(), TransportTiming()).use { transport ->
                val bus = EventBus()
                try {
                    transport.bridgeInto(bus)
                    withTimeout(5_000) { while (gateway.subscriptions.isEmpty()) delay(5) }
                    SENT_UNDER_NONE.mapIndexed { index, stated ->
                        val read = transport.frames(stated.channel())
                        val bridged = bus.framesOn(stated.channel(), null)
                        val typed = if (stated.channel() == Channels.BECKON_FOCUS.name) bus.frames(Channels.BECKON_FOCUS, null) else null
                        gateway.send("e-$index", stated.toString())
                        val delivered = withTimeout(5_000) { read.firstOf(1) }.single().frame()
                        assertEquals(delivered.trace, withTimeout(5_000) { bridged.firstOf(1) }.single().frame().trace, "the client's bus is given the frame's trace")
                        if (typed != null) {
                            when (val heard = withTimeout(5_000) { typed.first() }) {
                                is Heard.Delivered -> assertEquals(delivered.trace, heard.frame.trace)
                                is Refused -> throw AssertionError("its typed reader refused it: $heard")
                            }
                        }
                        delivered.trace
                    }
                } finally {
                    bus.destroy()
                }
            }
        }
    }
}
