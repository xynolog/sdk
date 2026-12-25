@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.jobs

import io.opentelemetry.api.GlobalOpenTelemetry
import io.opentelemetry.api.trace.Span
import io.opentelemetry.api.trace.SpanContext
import io.opentelemetry.api.trace.TraceFlags
import io.opentelemetry.api.trace.TraceId
import io.opentelemetry.api.trace.TraceState
import io.opentelemetry.sdk.OpenTelemetrySdk
import io.opentelemetry.sdk.common.CompletableResultCode
import io.opentelemetry.sdk.trace.SdkTracerProvider
import io.opentelemetry.sdk.trace.data.SpanData
import io.opentelemetry.sdk.trace.export.SimpleSpanProcessor
import io.opentelemetry.sdk.trace.export.SpanExporter
import io.opentelemetry.sdk.trace.samplers.Sampler
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.job
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.descriptors.elementNames
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.serializer
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertFalse
import org.junit.jupiter.api.Assertions.assertInstanceOf
import org.junit.jupiter.api.Assertions.assertNotNull
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import org.junit.jupiter.api.assertThrows
import xynolog.BOUND
import xynolog.ClientTiming
import xynolog.PROTOCOL
import xynolog.Recording
import xynolog.Timings
import xynolog.XynologClient
import xynolog.channels.Channels
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.protocoldata.ProtocolData
import xynolog.resolved
import xynolog.telemetry.callersTrace
import xynolog.telemetry.continuing
import xynolog.testing.Deliver
import xynolog.testing.DropReply
import xynolog.testing.FaultAction
import xynolog.transport.Frame
import xynolog.types.Annotation
import xynolog.types.ClaimOptions
import xynolog.types.ClaimRefusal
import xynolog.types.CommandErrorCode
import xynolog.types.ConnectionState
import xynolog.types.DurabilityEvidence
import xynolog.types.Engine
import xynolog.types.FailureClass
import xynolog.types.GenerationJobParams
import xynolog.types.HeldJobStall
import xynolog.types.InferenceProvider
import xynolog.types.Instrument
import xynolog.types.JobCheckpoint
import xynolog.types.JobFailure
import xynolog.types.JobFilter
import xynolog.types.JobParams
import xynolog.types.JobProgress
import xynolog.types.JobReached
import xynolog.types.JobType
import xynolog.types.MarkJobDone
import xynolog.types.MarkJobParams
import xynolog.types.TraceCarrier
import xynolog.types.UnitCursor
import xynolog.types.WorkerEngineHealth
import xynolog.types.YieldJobDone
import xynolog.types.wireJson
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.time.Duration.Companion.seconds

/** Every job: a mark job of each motivation, and a yield job. */
private val EVERY_FILTER = JsonArray(
    listOf("highlighting", "commenting", "assessing", "linking", "tagging").map { obj("jobType" to "mark", "params" to obj("motivation" to it)) } + obj("jobType" to "yield"),
)
private val EVERYTHING: List<JobFilter> = wireJson.decodeFromJsonElement(ListSerializer(serializer<JobFilter>()), EVERY_FILTER)
private val TAGGING: List<JobFilter> = wireJson.decodeFromJsonElement(
    ListSerializer(serializer<JobFilter>()),
    JsonArray(listOf(obj("jobType" to "mark", "params" to obj("motivation" to "tagging")))),
)
private val RESOURCE = ResourceId("res-1")
private val NOT_THERE = obj("message" to "Annotation not found", "code" to "not-found")

/** How long a test may take: one that waits for what never comes fails, rather than waits for good. */
private val LIMIT = 10.seconds

/** What a worker's stream names: what claiming reads, and what a commit awaits. */
private val WORKER: List<String> = JOB_CLAIM_CHANNELS + JOB_COMMIT_CHANNELS

/** How long a commit's requests wait here. */
private const val QUICK = 200L

/** What a worker did something with, as a message carries it: a model, and what it read a PDF's text by. */
private val MODEL = JsonArray(listOf(obj("name" to "gemma3:27b", "provider" to "ollama", "settings" to obj("temperature" to 0.2))))
private val EXTRACTOR = JsonArray(listOf(obj("name" to "pdfium", "version" to "6.1")))

/** `carried`, as a worker gives it to a call. */
private fun instrument(carried: JsonArray): List<Instrument> = wireJson.decodeFromJsonElement(ListSerializer(Instrument.serializer()), carried)

/** A resource as a gathered context describes one. */
private val DESCRIBED = obj("@context" to "https://schema.org", "@id" to "res-1", "name" to "A resource", "representations" to JsonArray(emptyList()))

/** A gathered context focused on `focus`. */
private fun gathered(focus: JsonObject): JsonObject = obj("focus" to focus, "graph" to obj("nodes" to JsonArray(emptyList()), "edges" to JsonArray(emptyList())), "metadata" to obj())

/** A gathered context focused on the annotation `id`, on res-1. */
private fun onAnnotation(id: String): JsonObject = gathered(obj("kind" to "annotation", "annotation" to annotation(id), "sourceResource" to DESCRIBED))

/** A yield job's params: what it makes, and from `context`. */
private fun generation(context: JsonObject): JsonObject = obj("title" to "A summary", "storageUri" to "file://summary.md", "context" to context)

private fun made(id: String): Annotation = wireJson.decodeFromJsonElement(serializer<Annotation>(), annotation(id))

/**
 * A client over a desk, on the test's clock. Its work is the test's
 * background work, so a test that fails before it stops its claims leaves no
 * timer running for good.
 */
private class World(test: TestScope, channels: Collection<String>, wire: List<FaultAction> = emptyList()) {
    val clock = StandardTestDispatcher(test.testScheduler)
    val desk = Desk(clock, channels, wire)
    private val gateway = Recording()
    val client = XynologClient(desk.transport, gateway, gateway, ClientTiming(), null, clock + SupervisorJob(test.backgroundScope.coroutineContext.job), test.testScheduler.timeSource)

    fun over() {
        client.close()
        desk.transport.close()
    }
}

/** Whether `said` is `expected`, numbers by what they are. */
private fun assertSaid(expected: List<Pair<String, JsonObject>>, said: List<Pair<String, JsonObject>>) {
    assertEquals(expected.map { it.first }, said.map { it.first }, "said $said")
    for ((one, other) in expected.zip(said)) assertEquals(one.second, other.second, "said ${other.second}, not ${one.second}")
}

private fun assertSent(expected: List<JsonObject>, sent: List<JsonObject>) {
    assertEquals(expected.size, sent.size, "sent $sent")
    for ((one, other) in expected.zip(sent)) assertEquals(one, other, "sent $other, not $one")
}

/** Each job a worker case hands over, as its `claimed` step states it with the names bound before it: the case's file, the job's type and its params. */
private fun claimedInWorkerCases(): List<Triple<String, String, JsonObject>> =
    ProtocolData.workerSuite(PROTOCOL).flatMap { case ->
        val names = BOUND.toMutableMap()
        case.json.jsonObject.getValue("steps").jsonArray.mapNotNull { step ->
            val stated = step.jsonObject
            (stated["let"] as? JsonObject)?.forEach { (name, bound) -> resolved(bound, names)?.let { names[name] = it } }
            val claimed = (stated["claimed"] as? JsonObject)?.let { resolved(it, names) as? JsonObject } ?: return@mapNotNull null
            Triple("${case.name}.json", claimed.getValue("jobType").jsonPrimitive.content, claimed.getValue("params").jsonObject)
        }
    }

/** Each span ended while the OpenTelemetry it was given to is installed. */
private class KeptSpans : SpanExporter {
    val spans = CopyOnWriteArrayList<SpanData>()

    override fun export(spans: Collection<SpanData>): CompletableResultCode {
        this.spans += spans
        return CompletableResultCode.ofSuccess()
    }

    override fun flush(): CompletableResultCode = CompletableResultCode.ofSuccess()

    override fun shutdown(): CompletableResultCode = CompletableResultCode.ofSuccess()
}

/** An OpenTelemetry whose tracer samples as `sampler` says, installed as the process's: what it ends is kept. */
private fun installed(sampler: Sampler): KeptSpans {
    GlobalOpenTelemetry.resetForTest()
    val kept = KeptSpans()
    OpenTelemetrySdk.builder()
        .setTracerProvider(SdkTracerProvider.builder().setSampler(sampler).addSpanProcessor(SimpleSpanProcessor.create(kept)).build())
        .buildAndRegisterGlobal()
    return kept
}

private suspend fun held(claims: Claims): HeldJob = checkNotNull(claims.next()) { "the claims ended" }

private suspend fun finish(job: HeldJob) = assertInstanceOf(HeldMarkJob::class.java, job).complete(MarkJobDone(found = 0, persisted = 0))

/** A span of the trace `digit` names, made current: as a worker's code is inside the span it opened for a job. */
private fun <T> inSpan(digit: Char, work: () -> T): T {
    val context = SpanContext.create(digit.toString().repeat(32), digit.toString().repeat(16), TraceFlags.getSampled(), TraceState.getDefault())
    return Span.wrap(context).makeCurrent().use { work() }
}

/** The id of the span a worker's code opened for a job. */
private val WORKERS_SPAN = "d".repeat(16)

/** The span a worker's code opened for a job, made current: one of the job's trace, and not the span its carrier states. */
private fun <T> inTheJobsSpan(trace: TraceCarrier, work: () -> T): T {
    val context = SpanContext.create(traceIdOf(trace), WORKERS_SPAN, TraceFlags.getSampled(), TraceState.getDefault())
    return Span.wrap(context).makeCurrent().use { work() }
}

/** The trace id `trace` states. */
private fun traceIdOf(trace: TraceCarrier): String = trace.traceparent.split('-')[1]

/** What was sent citing `job`, each with the trace id it was sent in. */
private fun sentFor(w: World, job: HeldJob): List<Pair<String, String?>> =
    w.desk.transport.emitted.filter { it.payload["jobId"] == JsonPrimitive(job.jobId.value) }.map { it.channel to it.trace?.let(::traceIdOf) }

/**
 * A worker's side of the queue (protocol/contract/WORKER-CONTRACT.md) beyond what
 * the worker conformance suite holds on the wire: what a host is handed and
 * reads, and how each settle and commit is said.
 */
class ClaimsTest {
    // Claiming (C1 to C10).

    @Test
    fun claimsNothingUntilReadThenClaimsAndHoldsTheJobAsTheRecordStatesIt() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        val cursor = obj("next" to 1200, "size" to 800, "found" to 4, "emitted" to 3, "errors" to 0)
        w.desk.offered += running("job-1", metadata = obj("retryCount" to 1, "maxRetries" to 3, "completedUnits" to JsonArray(listOf(JsonPrimitive("Person"))), "unitCursors" to obj("Place" to cursor)))
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        runCurrent()
        assertEquals(emptyList<JsonObject>(), w.desk.sent("job:claim"), "nothing is claimed until the claims are read")
        val job = held(claims)
        assertSent(listOf(obj("accepts" to EVERY_FILTER)), w.desk.sent("job:claim"))
        assertEquals(JobId("job-1"), job.jobId)
        assertEquals(JobType.Mark, job.jobType)
        assertEquals(RESOURCE, job.resourceId)
        assertEquals(listOf("Person"), job.completedUnits)
        assertEquals(mapOf("Place" to wireJson.decodeFromJsonElement(serializer<UnitCursor>(), cursor)), job.unitCursors)
        assertEquals(1L to 3L, job.retryCount to job.maxRetries)
        assertEquals(2L, job.attempt)
        assertNull(job.annotationId)
        assertFalse(job.settled)
        claims.stop()
        w.over()
    }

    @Test
    fun claimsAgainWhenAJobIsSettledAndAnAnnouncementWhileOneIsHeldIsIgnored() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += running("job-1")
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val job = held(claims)
        w.desk.relay("job:queued", queued("highlighting"))
        runCurrent()
        assertEquals(1, w.desk.sent("job:claim").size, "the settle claims")
        finish(job)
        runCurrent()
        assertEquals(2, w.desk.sent("job:claim").size)
        claims.stop()
        w.over()
    }

    @Test
    fun aMatchingAnnouncementClaimsAndOneThatMatchesNoFilterDoesNot() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        val claims = w.client.job.claim(ClaimOptions(TAGGING))
        val reading = async { claims.next() }
        runCurrent()
        assertEquals(1, w.desk.sent("job:claim").size, "nothing was pending")
        w.desk.relay("job:queued", queued("highlighting"))
        runCurrent()
        assertEquals(1, w.desk.sent("job:claim").size, "an announcement no filter takes wakes nothing")
        w.desk.offered += running("job-1", params = TAGGING_PARAMS)
        w.desk.relay("job:queued", queued("tagging"))
        runCurrent()
        assertEquals(2, w.desk.sent("job:claim").size)
        assertEquals(JobId("job-1"), reading.await()?.jobId)
        claims.stop()
        w.over()
    }

    @Test
    fun anAnnouncementWhileAClaimIsInFlightEarnsExactlyOneMoreClaim() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER, wire = listOf(DropReply, Deliver))
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, jobClaimTimeoutMs = 1_000))
        val reading = async { claims.next() }
        runCurrent()
        assertEquals(1, w.desk.sent("job:claim").size)
        // Two wake-ups during the claim in flight earn one claim, made once it is answered.
        w.desk.relay("job:queued", queued("tagging"))
        w.desk.relay("job:queued", queued("tagging"))
        runCurrent()
        assertEquals(1, w.desk.sent("job:claim").size, "one claim is in flight at a time")
        advanceTimeBy(1_001)
        runCurrent()
        assertEquals(2, w.desk.sent("job:claim").size)
        runCurrent()
        assertEquals(2, w.desk.sent("job:claim").size, "and exactly one")
        reading.cancel()
        claims.stop()
        w.over()
    }

    @Test
    fun aRefusedAnnouncementIsHeardAndClaimsAsAMatchingOneDoes() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        val claims = w.client.job.claim(ClaimOptions(TAGGING))
        val reading = async { claims.next() }
        runCurrent()
        assertEquals(1, w.desk.sent("job:claim").size, "nothing was pending")
        assertNull(claims.vitals().lastQueuedEventAt)
        w.desk.offered += running("job-8", params = TAGGING_PARAMS)
        // No filter can be compared with what cannot be read.
        w.desk.relayRefused("job:queued", JsonPrimitive("job-8"))
        runCurrent()
        assertNotNull(claims.vitals().lastQueuedEventAt)
        assertEquals(2, w.desk.sent("job:claim").size)
        assertEquals(JobId("job-8"), reading.await()?.jobId)
        claims.stop()
        w.over()
    }

    @Test
    fun aRefusedAnnouncementWhileAClaimIsInFlightEarnsOneMoreClaim() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER, wire = listOf(DropReply, Deliver))
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, jobClaimTimeoutMs = 1_000))
        val reading = async { claims.next() }
        runCurrent()
        assertEquals(1, w.desk.sent("job:claim").size)
        w.desk.relayRefused("job:queued", JsonPrimitive("job-9"))
        runCurrent()
        assertEquals(1, w.desk.sent("job:claim").size, "one claim is in flight at a time")
        advanceTimeBy(1_001)
        runCurrent()
        assertEquals(2, w.desk.sent("job:claim").size)
        reading.cancel()
        claims.stop()
        w.over()
    }

    @Test
    fun aRefusedAnnouncementWhileAJobIsHeldIsHeardAndIgnored() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += running("job-1")
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val job = held(claims)
        w.desk.relayRefused("job:queued", JsonPrimitive("job-8"))
        runCurrent()
        assertNotNull(claims.vitals().lastQueuedEventAt)
        assertEquals(1, w.desk.sent("job:claim").size)
        finish(job)
        runCurrent()
        assertEquals(2, w.desk.sent("job:claim").size, "the settle claims, and nothing was owed")
        claims.stop()
        w.over()
    }

    @Test
    fun claimsWhenTheStreamOpensAndWhenItOpensAgain() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.transport.setState(ConnectionState.Connecting)
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val reading = async { claims.next() }
        runCurrent()
        assertEquals(0, w.desk.sent("job:claim").size, "a claim on a stream not yet open would only be refused")
        w.desk.transport.setState(ConnectionState.Open)
        runCurrent()
        assertEquals(1, w.desk.sent("job:claim").size)
        w.desk.transport.setState(ConnectionState.Reconnecting)
        runCurrent()
        w.desk.transport.setState(ConnectionState.Open)
        runCurrent()
        assertEquals(2, w.desk.sent("job:claim").size)
        reading.cancel()
        claims.stop()
        w.over()
    }

    @Test
    fun aRefusalIsHandedOutWithItsCodeAndAReplyThatNamesNoJobIsRefusedHere() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.refusals += obj("message" to "no worker role", "code" to "unauthorized")
        w.desk.offered += obj("status" to "running")
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val refused = mutableListOf<ClaimRefusal>()
        backgroundScope.launch { claims.refused().collect { refused += it } }
        val reading = async { claims.next() }
        runCurrent()
        assertEquals(listOf(BusRequestErrorCode.Unauthorized to "no worker role"), refused.map { it.code to it.message })
        // Its next idle moment: the reply that names no job is refused here, and never run.
        w.desk.relay("job:queued", queued("tagging"))
        runCurrent()
        assertEquals(2, refused.size)
        assertNull(refused[1].code)
        // And nothing pending is no refusal.
        w.desk.relay("job:queued", queued("tagging"))
        runCurrent()
        assertEquals(3, w.desk.sent("job:claim").size)
        assertEquals(2, refused.size)
        assertFalse(reading.isCompleted)
        reading.cancel()
        claims.stop()
        w.over()
    }

    @Test
    fun claimsNobodyHasReadKeepTheLatestRefusalsForTheirFirstReaderInOrder() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        val beyond = 5
        val messages = List(Timings.ERRORS_KEPT_FOR_FIRST_READER_COUNT.toInt() + beyond) { "refusal $it" }
        messages.forEach { w.desk.refusals += obj("message" to it, "code" to "unauthorized") }
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val reading = async { claims.next() }
        runCurrent()
        // Each idle moment claims again, and the claim is refused: nobody reads the refusals.
        repeat(messages.size - 1) {
            w.desk.relay("job:queued", queued("tagging"))
            runCurrent()
        }
        assertEquals(messages.size, w.desk.sent("job:claim").size)
        val refused = mutableListOf<ClaimRefusal>()
        val first = claims.refused()
        backgroundScope.launch { first.collect { refused += it } }
        runCurrent()
        assertEquals(messages.drop(beyond), refused.map { it.message })
        reading.cancel()
        claims.stop()
        w.over()
    }

    @Test
    fun aClaimNotAnsweredInTimeIsReportedAsARefusal() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER, wire = listOf(DropReply))
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, jobClaimTimeoutMs = 500))
        val refused = claims.refused()
        val reading = async { claims.next() }
        advanceTimeBy(501)
        runCurrent()
        assertEquals(BusRequestErrorCode.Timeout, refused.first().code)
        reading.cancel()
        claims.stop()
        w.over()
    }

    @Test
    fun aStreamThatDoesNotNameWhatClaimingReadsCannotCarryAWorkersClaimsAndTheyEnd() = runTest(timeout = LIMIT) {
        // The stream names both broadcasts and none of the claim's replies: only the claims can say it cannot carry them.
        val w = World(this, listOf(Channels.JOB_QUEUED.name, Channels.JOB_CANCEL_REQUESTED.name))
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val refusals = claims.refused()
        val stalls = claims.stalled()
        val readers = listOf(backgroundScope.launch { refusals.collect {} }, backgroundScope.launch { stalls.collect {} })
        val refused = assertThrows<BusRequestError> { claims.next() }
        assertEquals(BusRequestErrorCode.Unsubscribed, refused.reason)
        assertTrue(refused.message.contains(Channels.JOB_CLAIMED.name), refused.message)
        assertEquals(emptyList<JsonObject>(), w.desk.sent("job:claim"))
        runCurrent()
        assertTrue(readers.all { it.isCompleted }, "refusals and stalls end with the claims")
        assertNull(claims.next(), "and no job is handed out")
        w.over()
    }

    // The lifecycle (L1 to L9).

    @Test
    fun aHeldJobSaysItsWholeLifecycleItself() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += running("job-1", metadata = obj("retryCount" to 1))
        val cursor = obj("next" to 1200, "size" to 800, "found" to 4, "emitted" to 3, "errors" to 0)
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, markCommitTimeoutMs = QUICK))
        val job = assertInstanceOf(HeldMarkJob::class.java, held(claims))
        job.start()
        job.progress(JobProgress(percentage = 40.0))
        job.checkpoint(JobCheckpoint(completedUnits = listOf("Person"), unitCursors = mapOf("Place" to wireJson.decodeFromJsonElement(serializer<UnitCursor>(), cursor))))
        job.commit(RESOURCE, listOf(made("ann-1")))
        job.complete(MarkJobDone(found = 9, persisted = 7))
        assertTrue(job.settled)
        val again = assertThrows<IllegalStateException> { job.fail("too late") }
        assertTrue(again.message!!.contains("already settled"), again.message)
        val identity = obj("resourceId" to "res-1", "jobId" to "job-1", "jobType" to "mark", "attempt" to 2)
        assertSaid(
            listOf(
                "job:start" to identity,
                "job:report-progress" to JsonObject(identity + obj("percentage" to 40, "progress" to obj("percentage" to 40))),
                "job:checkpoint" to obj("jobId" to "job-1", "completedUnits" to JsonArray(listOf(JsonPrimitive("Person"))), "unitCursors" to obj("Place" to cursor)),
                "job:complete" to JsonObject(identity + obj("result" to obj("found" to 9, "persisted" to 7), "durability" to "acknowledged")),
            ),
            w.desk.said(),
        )
        claims.stop()
        w.over()
    }

    @Test
    fun aYieldJobFocusedOnAnAnnotationIsAnchoredToItAndSaysSo() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += running("job-1", "yield", metadata = obj("maxRetries" to 0), params = generation(onAnnotation("ann-7")))
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val job = assertInstanceOf(HeldYieldJob::class.java, held(claims))
        assertEquals(AnnotationId("ann-7"), job.annotationId)
        job.start()
        val twice = assertThrows<IllegalStateException> { job.start() }
        assertTrue(twice.message!!.contains("first message"), twice.message)
        job.progress(JobProgress(percentage = 5.0))
        job.complete(YieldJobDone(resourceId = job.resourceId, resourceName = "Ouranos", truncated = false, citations = 0, citationsDropped = 0))
        val identity = obj("resourceId" to "res-1", "jobId" to "job-1", "jobType" to "yield", "attempt" to 1, "annotationId" to "ann-7")
        val said = w.desk.said()
        assertSaid(listOf("job:start" to identity), said.take(1))
        assertEquals(obj("percentage" to 5, "annotationId" to "ann-7"), said[1].second.getValue("progress"), "progress ${said[1].second}")
        assertSaid(listOf("job:complete" to JsonObject(identity + obj("result" to obj("resourceId" to "res-1", "resourceName" to "Ouranos", "truncated" to false, "citations" to 0, "citationsDropped" to 0)))), said.drop(2))
        claims.stop()
        w.over()
    }

    @Test
    fun eachCallSendsTheInstrumentItIsGivenAndTheJobKeepsNoneForTheNext() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += listOf(running("job-1"), running("job-2", "yield", params = generation(onAnnotation("ann-7"))), running("job-3"), running("job-4"), running("job-5"))
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))

        /** What was sent citing `job`, each with the `instrument` it carried. */
        fun sentWith(job: HeldJob) = w.desk.transport.emitted.filter { it.payload["jobId"] == JsonPrimitive(job.jobId.value) }.map { it.channel to it.payload["instrument"] }

        val marking = assertInstanceOf(HeldMarkJob::class.java, held(claims))
        marking.start(instrument(MODEL))
        marking.progress(JobProgress(percentage = 40.0))
        marking.checkpoint(JobCheckpoint(completedUnits = listOf("Person")))
        marking.commit(RESOURCE, listOf(made("ann-1")), instrument(EXTRACTOR))
        marking.commit(RESOURCE, listOf(made("ann-2")))
        marking.complete(MarkJobDone(found = 2, persisted = 2), instrument(MODEL))
        assertEquals(
            listOf("job:start" to MODEL, "job:report-progress" to null, "job:checkpoint" to null, "mark:commit" to EXTRACTOR, "mark:commit" to null, "job:complete" to MODEL),
            sentWith(marking),
        )

        val yielding = assertInstanceOf(HeldYieldJob::class.java, held(claims))
        yielding.start()
        yielding.complete(YieldJobDone(resourceId = RESOURCE, resourceName = "Ouranos", truncated = false, citations = 0, citationsDropped = 0), instrument(MODEL))
        assertEquals(listOf("job:start" to null, "job:complete" to MODEL), sentWith(yielding))

        val failing = held(claims)
        failing.start(instrument(MODEL))
        failing.fail("the PDF has no text", instrument = instrument(EXTRACTOR))
        assertEquals(listOf("job:start" to MODEL, "job:fail" to EXTRACTOR), sentWith(failing))

        val failingWithNone = held(claims)
        failingWithNone.start(instrument(MODEL))
        failingWithNone.fail("the disk is full")
        assertEquals(listOf("job:start" to MODEL, "job:fail" to null), sentWith(failingWithNone))

        // One that names nothing is the gateway's to refuse, in its own words.
        val namingNothing = held(claims)
        namingNothing.start(emptyList())
        finish(namingNothing)
        assertEquals(listOf("job:start" to JsonArray(emptyList()), "job:complete" to null), sentWith(namingNothing))
        claims.stop()
        w.over()
    }

    @Test
    fun aFailureThatIsNotTheWorkersToSayCarriesNoInstrument() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += listOf(running("job-1", params = obj("motivation" to "highlighting", "density" to "many")), running("job-2"), running("job-3"))
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        // The first job's params are not its job type's, the second is let go of unsettled, and the worker is stopped holding the third.
        held(claims).use { it.start(instrument(MODEL)) }
        runCurrent()
        held(claims).start(instrument(MODEL))
        claims.stop()
        assertEquals(listOf("job-1" to null, "job-2" to null, "job-3" to null), w.desk.sent("job:fail").map { it.getValue("jobId").jsonPrimitive.content to it["instrument"] })
        w.over()
    }

    @Test
    fun aHeldJobDescribesItsParamsAsItsVerbReadsThemWithoutWhatTheDispatcherAdds() = runTest(timeout = LIMIT) {
        val dispatcherAdds = JobParams.serializer().descriptor.elementNames.toSet()
        val stated = claimedInWorkerCases()
        assertEquals(setOf("mark", "yield"), stated.map { it.second }.toSet(), "the worker cases hand over a job of each verb")
        for ((file, jobType, params) in stated) {
            val w = World(this, WORKER)
            w.desk.offered += running("job-1", jobType, params = params)
            val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
            val job = held(claims)
            assertEquals(jobType, job.jobType.value, file)
            val described = when (job) {
                is HeldMarkJob -> wireJson.encodeToJsonElement(MarkJobParams.serializer(), job.description)
                is HeldYieldJob -> wireJson.encodeToJsonElement(GenerationJobParams.serializer(), job.description)
            }
            assertEquals(JsonObject(params - dispatcherAdds), described, "$file: $params is described as $described")
            claims.stop()
            w.over()
        }
    }

    // As conformance/worker/anchored-job settles one, which only the harness runs against the driver; and as a stop does.
    @Test
    fun anAnchoredJobNamesItsAnnotationOnItsFailureAndOnTheFailureAStopSays() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += listOf(
            running("job-1", "yield", params = generation(onAnnotation("ann-7"))),
            running("job-2", "yield", params = generation(onAnnotation("ann-8"))),
        )
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val failing = held(claims)
        failing.start()
        failing.fail("the model timed out", JobFailure(failureClass = FailureClass.Transient))
        held(claims).start()
        claims.stop()
        assertEquals(
            listOf("job-1" to "ann-7", "job-2" to "ann-8"),
            w.desk.sent("job:fail").map { (it.getValue("jobId") as JsonPrimitive).content to (it.getValue("annotationId") as JsonPrimitive).content },
        )
        w.over()
    }

    @Test
    fun aJobWhoseParamsAreNotItsJobTypesIsFailedAtOnceAndNeverHandedOut() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        val untitled = JsonObject(generation(gathered(obj("kind" to "resource", "resource" to DESCRIBED))) - "title")
        // A null where the context allows none is a fault, not an absence.
        val unsaid = JsonObject(onAnnotation("ann-7") + obj("semanticContext" to null))
        w.desk.offered += listOf(
            running("job-1", "yield", metadata = obj("maxRetries" to 3), params = untitled),
            running("job-2", metadata = obj("retryCount" to 1, "maxRetries" to 3), params = obj("motivation" to "highlighting", "density" to "many")),
            running("job-3", "yield", params = generation(unsaid)),
            running("job-4"),
        )
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val job = held(claims)
        assertEquals(JobId("job-4"), job.jobId)
        assertEquals(4, w.desk.sent("job:claim").size, "it goes on claiming after each")
        fun failed(jobId: String, jobType: String, attempt: Int, error: String) =
            "job:fail" to obj("resourceId" to "res-1", "jobId" to jobId, "jobType" to jobType, "attempt" to attempt, "error" to error, "failureClass" to "deterministic", "willRetry" to false)
        // No job:start for any.
        assertSaid(
            listOf(
                failed("job-1", "yield", 1, "the params of a `yield` job are not `GenerationJobParams`'s: it has no `title`"),
                failed("job-2", "mark", 2, "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed"),
                failed("job-3", "yield", 1, "the params of a `yield` job are not `GenerationJobParams`'s: its `context.semanticContext` is malformed"),
            ),
            w.desk.said(),
        )
        finish(job)
        claims.stop()
        w.over()
    }

    @Test
    fun aJobWhoseParamsAreNotItsJobTypesIsFailedInTheTraceItsReplyArrivedIn() = runTest(timeout = LIMIT) {
        // A worker's OpenTelemetry, which names no propagator: a trace travels as W3C trace context all the same.
        GlobalOpenTelemetry.resetForTest()
        OpenTelemetrySdk.builder().buildAndRegisterGlobal()
        try {
            // The first claim's own answer is lost on the wire, and the test answers it by hand.
            val w = World(this, WORKER, listOf(DropReply, Deliver, Deliver))
            val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
            val reading = async { claims.next() }
            runCurrent()
            val claim = w.desk.transport.requestLog.single()
            w.desk.offered += running("job-2")
            val arrivedIn = TraceCarrier("00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01")
            val malformed = running("job-1", params = obj("motivation" to "highlighting", "density" to "many"))
            w.desk.transport.deliver(Frame("job:claimed", obj("response" to malformed), claim.correlationId, trace = arrivedIn))
            val job = checkNotNull(reading.await()) { "the claims ended" }
            assertEquals(JobId("job-2"), job.jobId)
            val failed = w.desk.transport.emitted.filter { it.channel == "job:fail" }
            assertEquals(listOf("job-1"), failed.map { it.payload.getValue("jobId").jsonPrimitive.content })
            assertEquals("0af7651916cd43dd8448eb211c80319c", failed.single().trace?.traceparent?.split('-')?.get(1), "the failure continues the trace its reply arrived in")
            finish(job)
            claims.stop()
            w.over()
        } finally {
            GlobalOpenTelemetry.resetForTest()
        }
    }

    @Test
    fun aFailureSaysWhetherItWillBeRetriedAndACancelSaysOnlyWhatItsCommandNames() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += listOf(running("job-1", metadata = obj("retryCount" to 0, "maxRetries" to 1)), running("job-2", metadata = obj("retryCount" to 1, "maxRetries" to 1)), running("job-3"))
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        held(claims).fail("the model timed out", JobFailure(completedUnits = listOf("Person")))
        held(claims).fail("the model timed out")
        held(claims).cancel(JobReached(completedUnits = listOf("Person")))
        val base = obj("resourceId" to "res-1", "jobType" to "mark")
        assertSent(
            listOf(
                // A class the worker does not know is not stated.
                JsonObject(base + obj("jobId" to "job-1", "attempt" to 1, "error" to "the model timed out", "completedUnits" to JsonArray(listOf(JsonPrimitive("Person"))), "willRetry" to true)),
                JsonObject(base + obj("jobId" to "job-2", "attempt" to 2, "error" to "the model timed out", "willRetry" to false)),
            ),
            w.desk.sent("job:fail"),
        )
        assertSent(listOf(JsonObject(base + obj("jobId" to "job-3", "completedUnits" to JsonArray(listOf(JsonPrimitive("Person")))))), w.desk.sent("job:cancel"))
        claims.stop()
        w.over()
    }

    @Test
    fun aCancellationThatNamesTheHeldJobIsSignalledAndAnyOtherIsNot() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += running("job-1")
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val job = held(claims)
        w.desk.relay("job:cancel-requested", obj("jobId" to "job-7"))
        runCurrent()
        assertFalse(job.cancelled.value)
        w.desk.relay("job:cancel-requested", obj("jobId" to "job-1"))
        runCurrent()
        assertTrue(job.cancelled.value)
        job.cancel()
        // Settled, it is told no more, and its readers end.
        assertEquals(
            listOf(true),
            launch { job.cancelled.collect {} }.let {
                runCurrent()
                assertTrue(it.isCompleted)
                listOf(job.cancelled.value)
            },
        )
        claims.stop()
        w.over()
    }

    @Test
    fun aWorkerThatStopsFailsTheJobItHoldsAndAJobLetGoUnsettledIsFailed() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += listOf(running("job-1"), running("job-2"))
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        held(claims).use { }
        runCurrent()
        assertEquals(listOf("The worker let go of the job without settling it"), w.desk.sent("job:fail").map { (it.getValue("error") as JsonPrimitive).content })
        val stoppedWith = held(claims)
        claims.stop()
        assertSent(
            listOf(obj("resourceId" to "res-1", "jobId" to "job-2", "jobType" to "mark", "attempt" to 1, "error" to "The worker stopped while it held the job", "willRetry" to true)),
            w.desk.sent("job:fail").drop(1),
        )
        assertTrue(stoppedWith.settled)
        assertNull(claims.next())
        assertEquals(2, w.desk.sent("job:claim").size, "and it claims nothing more")
        w.over()
    }

    // Commits (A1, A4, A5, A6).

    /** A worker holding `job-1` on a wire where each commit observes as `observed` says, in order; and what each commit did. */
    private suspend fun TestScope.committing(vararg observed: DurabilityEvidence, then: suspend (World, HeldJob, List<BusRequestError?>) -> Unit) {
        val wire = mutableListOf<FaultAction>(Deliver)
        for (how in observed) {
            when (how) {
                DurabilityEvidence.Acknowledged -> wire += Deliver
                DurabilityEvidence.ProbeConfirmed, DurabilityEvidence.ProbeRefused -> wire += listOf(DropReply, Deliver)
                DurabilityEvidence.ProbeUnreachable -> wire += listOf(DropReply, DropReply)
            }
        }
        // The claim the settle makes.
        wire += Deliver
        val w = World(this, WORKER, wire = wire)
        w.desk.offered += running("job-1")
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, markCommitTimeoutMs = QUICK))
        val job = held(claims)
        val did = observed.mapIndexed { at, how ->
            if (how == DurabilityEvidence.ProbeRefused) w.desk.askedOf["ann-$at"] = NOT_THERE
            try {
                job.commit(RESOURCE, listOf(made("ann-$at")))
                null
            } catch (failed: BusRequestError) {
                failed
            }
        }
        then(w, job, did)
        claims.stop()
        w.over()
    }

    @Test
    fun aCommitCitesTheJobAndIsEstablishedWhenTheRecordAcknowledgesIt() = runTest(timeout = LIMIT) {
        committing(DurabilityEvidence.Acknowledged) { w, job, did ->
            assertEquals(listOf(null), did)
            assertSent(listOf(obj("jobId" to "job-1", "resourceId" to "res-1", "annotations" to JsonArray(listOf(annotation("ann-0"))))), w.desk.sent("mark:commit"))
            assertEquals(emptyList<JsonObject>(), w.desk.sent("browse:annotation-requested"), "nothing is asked")
            finish(job)
            assertEquals(JsonPrimitive("acknowledged"), w.desk.sent("job:complete").single()["durability"])
        }
    }

    @Test
    fun aBatchOfNoAnnotationsIsNoCommitAndAJobThatCommittedNothingStatesNothing() = runTest(timeout = LIMIT) {
        committing { w, job, _ ->
            job.commit(RESOURCE, emptyList())
            assertEquals(emptyList<JsonObject>(), w.desk.sent("mark:commit"))
            finish(job)
            assertNull(w.desk.sent("job:complete").single()["durability"])
        }
    }

    @Test
    fun aCommitTheRecordRefusesRaisesItsReasonAndNothingIsAskedOrObserved() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += running("job-1")
        w.desk.refusingCommits = true
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, markCommitTimeoutMs = QUICK))
        val job = held(claims)
        val refused = assertThrows<BusRequestError> { job.commit(RESOURCE, listOf(made("ann-1"))) }
        assertEquals("the record could not append", refused.message)
        assertEquals(emptyList<JsonObject>(), w.desk.sent("browse:annotation-requested"))
        job.fail("the record refused")
        assertNull(w.desk.sent("job:fail").single()["durability"])
        claims.stop()
        w.over()
    }

    @Test
    fun aCommitNobodyAcknowledgesAsksAboutTheBatchsLastAnnotationAndIsEstablishedWhenItIsThere() = runTest(timeout = LIMIT) {
        committing(DurabilityEvidence.ProbeConfirmed) { w, job, did ->
            assertEquals(listOf(null), did)
            assertEquals(listOf("ann-0"), w.desk.sent("browse:annotation-requested").map { (it.getValue("annotationId") as JsonPrimitive).content })
            finish(job)
            assertEquals(JsonPrimitive("probe-confirmed"), w.desk.sent("job:complete").single()["durability"])
        }
    }

    @Test
    fun theQuestionIsAskedOfTheBatchsLastAnnotationAndSaysNothingOfWhatTheBatchWasMadeWith() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER, wire = listOf(Deliver, DropReply, Deliver, Deliver))
        w.desk.offered += running("job-1")
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, markCommitTimeoutMs = QUICK))
        val job = held(claims)
        job.commit(RESOURCE, listOf(made("ann-first"), made("ann-last")), instrument(MODEL))
        assertSent(listOf(obj("resourceId" to "res-1", "annotationId" to "ann-last")), w.desk.sent("browse:annotation-requested"))
        claims.stop()
        w.over()
    }

    @TestFactory
    fun answeredWithAFailureTheCommitRaisesWhatItsRequestDidAndTheFailureSaysWhetherAServiceAnswered(): List<DynamicTest> = (
        CommandErrorCode.entries.map { it.value to obj("message" to "refused", "code" to it.value) } +
            ("a code from a later peer" to obj("message" to "a code from a later peer", "code" to "not-a-code-yet")) +
            ("no code" to obj("message" to "the view is unreadable"))
        ).map { (stated, failure) ->
        DynamicTest.dynamicTest("under $stated") {
            runTest(timeout = LIMIT) {
                val w = World(this, WORKER, wire = listOf(Deliver, DropReply, Deliver, Deliver))
                w.desk.offered += running("job-1")
                w.desk.askedOf["ann-1"] = failure
                val claims = w.client.job.claim(ClaimOptions(EVERYTHING, markCommitTimeoutMs = QUICK))
                val job = held(claims)
                val unacknowledged = assertThrows<BusRequestError> { job.commit(RESOURCE, listOf(made("ann-1"))) }
                assertEquals(BusRequestErrorCode.Timeout, unacknowledged.reason)
                job.fail("the batch did not land", JobFailure(failureClass = FailureClass.Deterministic))
                val failed = w.desk.sent("job:fail").single()
                val observed = if (stated == CommandErrorCode.PeerUnavailable.value) "probe-unreachable" else "probe-refused"
                assertEquals(JsonPrimitive(observed), failed["durability"])
                assertEquals(JsonPrimitive(false), failed["willRetry"])
                claims.stop()
                w.over()
            }
        }
    }

    @Test
    fun notAnsweredTheCommitRaisesTheSameAndTheFailureSaysNobodyAnswered() = runTest(timeout = LIMIT) {
        committing(DurabilityEvidence.ProbeUnreachable) { w, job, did ->
            assertEquals(BusRequestErrorCode.Timeout, did.single()?.reason)
            job.fail("the batch may not have landed")
            assertEquals(JsonPrimitive("probe-unreachable"), w.desk.sent("job:fail").single()["durability"])
        }
    }

    @Test
    fun aCompletionSaysTheWeakestOfWhatTheJobsCommitsObservedAndAFailureNothingWhenAllWereEstablished() = runTest(timeout = LIMIT) {
        committing(DurabilityEvidence.Acknowledged, DurabilityEvidence.ProbeConfirmed, DurabilityEvidence.Acknowledged) { w, job, _ ->
            finish(job)
            assertEquals(JsonPrimitive("probe-confirmed"), w.desk.sent("job:complete").single()["durability"])
        }
        committing(DurabilityEvidence.ProbeConfirmed) { w, job, _ ->
            job.fail("the model refused")
            assertNull(w.desk.sent("job:fail").single()["durability"])
        }
        committing(DurabilityEvidence.ProbeUnreachable, DurabilityEvidence.ProbeRefused) { w, job, _ ->
            job.fail("the batches may not have landed")
            assertEquals(JsonPrimitive("probe-unreachable"), w.desk.sent("job:fail").single()["durability"], "of two equally weak, the first seen")
        }
    }

    @Test
    fun aSettledJobCommitsNothing() = runTest(timeout = LIMIT) {
        committing { w, job, _ ->
            finish(job)
            assertThrows<IllegalStateException> { job.commit(RESOURCE, listOf(made("ann-9"))) }
            assertEquals(emptyList<JsonObject>(), w.desk.sent("mark:commit"))
        }
    }

    // Liveness (V1, V2).

    @Test
    fun vitalsSayWhatTheWorkerHoldsAndHasDoneAndASilentHeldJobIsStalled() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += running("job-1")
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, heldJobStallMs = 400, heldJobStallCheckMs = 100))
        val empty = claims.vitals()
        assertEquals(Triple(null, null, 0L), Triple(empty.lastClaimAt, empty.activeJob, empty.jobsCompleted))
        val engine = Engine(provider = InferenceProvider.Ollama, model = "a-model")
        assertEquals(WorkerEngineHealth(engine, EVERYTHING, null, null, null, null, null, 0L), claims.health(engine))
        val job = held(claims)
        val holding = claims.vitals()
        assertEquals(JobId("job-1"), holding.activeJob?.jobId)
        assertEquals(holding.lastClaimAt, holding.activeJob?.since)
        w.desk.relay("job:queued", queued("highlighting"))
        runCurrent()
        assertNotNull(claims.vitals().lastQueuedEventAt)
        // It reports for a second, well past the threshold, and is never stalled.
        val stalls = mutableListOf<HeldJobStall>()
        backgroundScope.launch { claims.stalled().collect { stalls += it } }
        repeat(10) { step ->
            advanceTimeBy(100)
            job.progress(JobProgress(percentage = step.toDouble()))
        }
        runCurrent()
        assertEquals(emptyList<HeldJobStall>(), stalls, "however long it runs")
        advanceTimeBy(600)
        runCurrent()
        // Silent past the threshold at several checks, and said once.
        val stall = stalls.single()
        assertEquals(JobId("job-1") to 400L, stall.jobId to stall.thresholdMs)
        assertTrue(stall.silentForMs > 400, "silent for ${stall.silentForMs}")
        finish(job)
        val done = claims.vitals()
        assertEquals(null to 1L, done.activeJob to done.jobsCompleted)
        assertNotNull(done.lastFinishedAt)
        claims.stop()
        w.over()
    }

    @Test
    fun claimsNobodyHasReadKeepTheLatestStallsForTheirFirstReaderInOrderAndALaterReaderHearsWhatComesAfter() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        val beyond = 5
        val jobs = List(Timings.ERRORS_KEPT_FOR_FIRST_READER_COUNT.toInt() + beyond + 1) { "job-$it" }
        jobs.forEach { w.desk.offered += running(it) }
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, heldJobStallMs = 400, heldJobStallCheckMs = 100))

        // Each job is held, stalls and is settled, and nobody reads the stalls.
        suspend fun stallsAndIsSettled() {
            val job = held(claims)
            advanceTimeBy(600)
            runCurrent()
            finish(job)
        }
        repeat(jobs.size - 1) { stallsAndIsSettled() }
        val first = mutableListOf<String>()
        val firstReading = claims.stalled()
        val firstReader = backgroundScope.launch { firstReading.collect { first += it.jobId.value } }
        runCurrent()
        assertEquals(jobs.dropLast(1).drop(beyond), first)
        val later = mutableListOf<String>()
        val laterReading = claims.stalled()
        val laterReader = backgroundScope.launch { laterReading.collect { later += it.jobId.value } }
        stallsAndIsSettled()
        assertEquals(listOf(jobs.last()), later)
        assertEquals(jobs.drop(beyond), first)
        claims.stop()
        runCurrent()
        assertTrue(firstReader.isCompleted && laterReader.isCompleted, "every reader ends when the claims end")
        assertEquals(emptyList<HeldJobStall>(), claims.stalled().toList(), "a reader after the end hears nothing")
        w.over()
    }

    @Test
    fun stallsKeptForAFirstReaderAreDroppedWhenTheClaimsEnd() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += running("job-1")
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, heldJobStallMs = 400, heldJobStallCheckMs = 100))
        held(claims)
        advanceTimeBy(600)
        runCurrent()
        // Stalled, and kept for a first reader who comes only after the end.
        claims.stop()
        assertEquals(emptyList<HeldJobStall>(), claims.stalled().toList())
        w.over()
    }

    @Test
    fun refusalsAndStallsEndWhenTheStreamEndsAndWhatTheyKeptIsDropped() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += running("job-1")
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, heldJobStallMs = 400, heldJobStallCheckMs = 100))
        val job = held(claims)
        advanceTimeBy(600)
        runCurrent()
        // The settle claims, and the claim is refused: a stall and a refusal, kept for a first reader.
        w.desk.refusals += obj("message" to "no worker role", "code" to "unauthorized")
        finish(job)
        runCurrent()
        assertEquals(2, w.desk.sent("job:claim").size)
        val reading = async { claims.next() }
        runCurrent()
        w.desk.transport.close()
        runCurrent()
        assertTrue(reading.isCompleted, "the claims end with the stream")
        assertNull(reading.await())
        val refused = mutableListOf<ClaimRefusal>()
        val stalls = mutableListOf<HeldJobStall>()
        val readers = listOf(backgroundScope.launch { claims.refused().collect { refused += it } }, backgroundScope.launch { claims.stalled().collect { stalls += it } })
        runCurrent()
        assertTrue(readers.all { it.isCompleted }, "refusals and stalls end with the stream")
        assertEquals(emptyList<ClaimRefusal>() to emptyList<HeldJobStall>(), refused to stalls, "what was kept for a first reader is dropped")
        w.over()
    }

    // Traces (T1).

    @Test
    fun aClaimIsMadeInNoTraceAndAJobWhoseReplyArrivedInNoneStatesAFreshTraceOfItsOwn() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += running("job-1")
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        // The claims are read in a span, as a worker's code may read them.
        val job = inSpan('a') { async(callersTrace()) { claims.next() } }.await()!!
        assertEquals(listOf<String?>(null), w.desk.claimedIn, "the first claim is made in no trace, whatever span the claims are read in")
        // No OpenTelemetry is installed, so the reply arrived in no trace: the job's is begun for it, not the reader's span's, and no tracer samples it.
        val first = job.trace.traceparent.split('-')
        assertTrue(first.size == 4 && TraceId.isValid(first[1]) && first[1] != "a".repeat(32) && first[3] == "00", "a fresh trace: ${job.trace}")
        w.desk.offered += running("job-2")
        // The settle runs inside the job's span, as a worker's does; the claim it makes is in no trace.
        inSpan('b') { launch(callersTrace()) { finish(job) } }
        runCurrent()
        assertEquals(listOf<String?>(null, null), w.desk.claimedIn)
        val second = held(claims)
        assertTrue(second.trace.traceparent.split('-')[1] != first[1], "each job's trace is its own: ${second.trace}")
        finish(second)
        claims.stop()
        w.over()
    }

    @Test
    fun aStopFailsTheJobItHoldsInTheJobsTraceNotInTheTraceOfWhoeverStopped() = runTest(timeout = LIMIT) {
        GlobalOpenTelemetry.resetForTest()
        OpenTelemetrySdk.builder().buildAndRegisterGlobal()
        try {
            // The claim's own answer is lost on the wire, and the test answers it by hand, in a trace.
            val w = World(this, WORKER, listOf(DropReply))
            val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
            val reading = async { claims.next() }
            runCurrent()
            val claim = w.desk.transport.requestLog.single()
            val arrivedIn = TraceCarrier("00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01")
            w.desk.transport.deliver(Frame("job:claimed", obj("response" to running("job-1")), claim.correlationId, trace = arrivedIn))
            // The installed tracer records the reply's arrival, a child of the trace it was sent under: the job is in that trace.
            assertEquals("0af7651916cd43dd8448eb211c80319c", checkNotNull(reading.await()) { "the claims ended" }.trace.traceparent.split('-')[1])
            // Stopped from inside a span of another trace, as a host's shutdown may be.
            inSpan('c') { async(callersTrace()) { claims.stop() } }.await()
            val failed = w.desk.transport.emitted.filter { it.channel == "job:fail" }
            assertEquals(listOf("The worker stopped while it held the job"), failed.map { it.payload.getValue("error").jsonPrimitive.content })
            assertEquals("0af7651916cd43dd8448eb211c80319c", failed.single().trace?.traceparent?.split('-')?.get(1), "the stop's failure continues the job's trace")
            w.over()
        } finally {
            GlobalOpenTelemetry.resetForTest()
        }
    }

    @Test
    fun whatAHeldJobSaysFromASpanOfAnotherTraceIsSaidInTheJobsTrace() = runTest(timeout = LIMIT) {
        // The commit's acknowledgement is lost, so it asks whether its batch is recorded; every other reply comes.
        val w = World(this, WORKER, wire = listOf(Deliver, DropReply) + List(5) { Deliver })
        w.desk.offered += listOf(running("job-1"), running("job-2"), running("job-3"))
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, markCommitTimeoutMs = QUICK))
        // Each is said by code serving something else, in a span of another trace.
        val completed = held(claims)
        inSpan('c') {
            async(callersTrace()) {
                completed.start()
                completed.progress(JobProgress(percentage = 40.0))
                completed.checkpoint(JobCheckpoint(completedUnits = listOf("Person")))
                completed.commit(RESOURCE, listOf(made("ann-0")))
                finish(completed)
            }
        }.await()
        val failed = held(claims)
        inSpan('c') { async(callersTrace()) { failed.fail("the model timed out") } }.await()
        val cancelled = held(claims)
        inSpan('c') { async(callersTrace()) { cancelled.cancel() } }.await()
        val completedIn = traceIdOf(completed.trace)
        assertEquals(
            listOf("job:start", "job:report-progress", "job:checkpoint", "mark:commit", "job:complete").map { it to completedIn },
            sentFor(w, completed),
        )
        val asked = w.desk.transport.emitted.filter { it.channel == "browse:annotation-requested" }
        assertEquals(listOf(completedIn), asked.map { it.trace?.let(::traceIdOf) }, "the question of an unacknowledged commit is the job's")
        assertEquals(listOf("job:fail" to traceIdOf(failed.trace)), sentFor(w, failed))
        assertEquals(listOf("job:cancel" to traceIdOf(cancelled.trace)), sentFor(w, cancelled))
        claims.stop()
        w.over()
    }

    @Test
    fun whatAHeldJobSaysFromASpanOfItsOwnTraceIsSaidInThatSpan() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += running("job-1")
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val job = held(claims)
        // The worker's own span for the job: its start, and the failure a stop says, are sent in it.
        inTheJobsSpan(job.trace) {
            async(callersTrace()) {
                job.start()
                claims.stop()
            }
        }.await()
        val sent = w.desk.transport.emitted.filter { it.payload["jobId"] == JsonPrimitive("job-1") }
        assertEquals(listOf("job:start", "job:fail"), sent.map { it.channel })
        for (each in sent) assertEquals("00-${traceIdOf(job.trace)}-$WORKERS_SPAN-01", each.trace?.traceparent, "${each.channel} is sent in the worker's span")
        w.over()
    }

    @Test
    fun aJobHeldOverTheTestTransportIsInItsReplysArrivalsTraceAndWhatIsDoneForItIsRecorded() = runTest(timeout = LIMIT) {
        // A deployment's sampler, which samples a root and follows a parent: the job's spans are recorded only if its trace is sampled.
        val kept = installed(Sampler.parentBased(Sampler.alwaysOn()))
        try {
            val w = World(this, WORKER)
            w.desk.offered += running("job-1")
            val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
            val job = held(claims)
            // What a worker does for the job, in the trace the job states.
            continuing(job.trace) { GlobalOpenTelemetry.getTracer("test").spanBuilder("the worker's").startSpan().end() }
            val arrival = kept.spans.filter { it.name == "bus.recv:job:claimed" }.also { assertEquals(1, it.size, "arrivals ${kept.spans}") }.single()
            assertFalse(arrival.parentSpanContext.isValid, "a reply that arrived in no trace continues another")
            assertTrue(arrival.spanContext.isSampled)
            assertEquals("00-${arrival.traceId}-${arrival.spanId}-${arrival.spanContext.traceFlags.asHex()}", job.trace.traceparent)
            val worked = kept.spans.single { it.name == "the worker's" }
            assertEquals(arrival.traceId to arrival.spanId, worked.parentSpanContext.traceId to worked.parentSpanContext.spanId, "what was done for the job is in its arrival's trace")
            finish(job)
            claims.stop()
            w.over()
        } finally {
            GlobalOpenTelemetry.resetForTest()
        }
    }

    @Test
    fun aJobHeldOverTheTestTransportWhoseArrivalTheSamplerDroppedStatesAFreshUnsampledTrace() = runTest(timeout = LIMIT) {
        val kept = installed(Sampler.alwaysOff())
        try {
            val w = World(this, WORKER)
            w.desk.offered += running("job-1")
            val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
            val job = held(claims)
            assertEquals(emptyList<SpanData>(), kept.spans)
            assertTrue(Regex("00-[0-9a-f]{32}-[0-9a-f]{16}-00").matches(job.trace.traceparent), job.trace.traceparent)
            finish(job)
            claims.stop()
            w.over()
        } finally {
            GlobalOpenTelemetry.resetForTest()
        }
    }
}
