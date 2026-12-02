package xynolog.telemetry

import com.sun.net.httpserver.HttpServer
import io.opentelemetry.api.GlobalOpenTelemetry
import io.opentelemetry.api.common.AttributeKey
import io.opentelemetry.api.trace.SpanId
import io.opentelemetry.api.trace.SpanKind
import io.opentelemetry.api.trace.TraceId
import io.opentelemetry.api.trace.propagation.W3CTraceContextPropagator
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
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withContext
import kotlinx.serialization.json.JsonObject
import org.junit.jupiter.api.AfterEach
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertFalse
import org.junit.jupiter.api.Assertions.assertNotEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.BeforeEach
import org.junit.jupiter.api.Test
import xynolog.TransportTiming
import xynolog.channels.BRIDGED_CHANNELS
import xynolog.http.HttpTransport
import xynolog.identifiers.ResourceId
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
}
