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
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.job
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.currentTime
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.withTimeoutOrNull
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
import org.junit.jupiter.api.Assertions.assertNotEquals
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
import xynolog.bus.Operations
import xynolog.bus.replyChannelsFor
import xynolog.channels.Channels
import xynolog.codeOf
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.errors.RequestFailureCode
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.errors.UNRECOGNIZED_FAILURE
import xynolog.errors.XynologError
import xynolog.errors.busRequestCodeOf
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.protocoldata.ProtocolData
import xynolog.resolved
import xynolog.retry.FOLLOW
import xynolog.retry.RetryFacts
import xynolog.telemetry.callersTrace
import xynolog.telemetry.continuing
import xynolog.testing.Delay
import xynolog.testing.Deliver
import xynolog.testing.DropReply
import xynolog.testing.FaultAction
import xynolog.transport.Frame
import xynolog.types.AnchoredTextJobParams
import xynolog.types.Annotation
import xynolog.types.ClaimOptions
import xynolog.types.ClaimRefusal
import xynolog.types.CommandErrorCode
import xynolog.types.ConnectionState
import xynolog.types.DerivedTextMediaType
import xynolog.types.Engine
import xynolog.types.FailureClass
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
import xynolog.types.YieldJobParams
import xynolog.types.YieldJobResult
import xynolog.types.wireJson
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.time.Duration.Companion.milliseconds
import kotlin.time.Duration.Companion.seconds
import kotlin.time.TestTimeSource
import kotlin.time.TimeSource

/** Every job: a mark job of each motivation, and a yield job of each thing one yields. */
private val EVERY_FILTER = JsonArray(
    listOf("highlighting", "commenting", "assessing", "linking", "tagging").map { obj("jobType" to "mark", "params" to obj("motivation" to it)) } +
        obj("jobType" to "yield", "params" to obj("yields" to "resource")) +
        obj("jobType" to "yield", "params" to obj("yields" to "anchored-text", "mediaType" to "application/pdf")),
)
private val EVERYTHING: List<JobFilter> = wireJson.decodeFromJsonElement(ListSerializer(serializer<JobFilter>()), EVERY_FILTER)
private val TAGGING: List<JobFilter> = wireJson.decodeFromJsonElement(
    ListSerializer(serializer<JobFilter>()),
    JsonArray(listOf(obj("jobType" to "mark", "params" to obj("motivation" to "tagging")))),
)
private val RESOURCE = ResourceId("res-1")

/** How long a test may take: one that waits for what never comes fails, rather than waits for good. */
private val LIMIT = 10.seconds

/** What a worker's stream names: what claiming reads, and what a commit awaits. */
private val WORKER: List<String> = JOB_CLAIM_CHANNELS + JOB_COMMIT_CHANNELS

/** How long each sending of a commit waits for its answer here: a commit has twice this in all. */
private const val QUICK = 200L

/** How long a commit waits here before it sends its batch again, after any failure but a timeout. */
private const val AGAIN = 50L

/** What the gateway says of a commit while nobody who records annotations is connected. */
private val NOBODY_CONNECTED = obj("message" to "nobody answers mark:commit", "code" to "peer-unavailable")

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
private fun generation(context: JsonObject): JsonObject = obj("yields" to "resource", "title" to "A summary", "storageUri" to "file://summary.md", "context" to context)

private fun made(id: String): Annotation = wireJson.decodeFromJsonElement(serializer<Annotation>(), annotation(id))

/**
 * A client over a desk, on the test's clock, its time read off `time`. Its
 * work is the test's background work, so a test that fails before it stops
 * its claims leaves no timer running for good.
 */
private class World(test: TestScope, channels: Collection<String>, wire: List<FaultAction> = emptyList(), time: TimeSource = test.testScheduler.timeSource) {
    val clock = StandardTestDispatcher(test.testScheduler)
    val desk = Desk(clock, channels, wire)
    private val gateway = Recording()
    val client = XynologClient(desk.transport, gateway, gateway, ClientTiming(), null, clock + SupervisorJob(test.backgroundScope.coroutineContext.job), time)

    /** Each sending of a commit, in order. */
    fun commits(): List<Frame> = desk.transport.emitted.filter { it.channel == "mark:commit" }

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

/** The code `commit` failed with: null when it was established. */
private suspend fun failureOf(commit: suspend () -> Unit): String? = try {
    commit()
    null
} catch (failed: XynologError) {
    codeOf(failed)
}

/** A way a held job comes to be settled: `end`, which says `says`. */
private class Ending(val name: String, val says: String, val end: suspend (Claims, HeldJob) -> Unit)

private val ENDINGS = listOf(
    Ending("a completion", "job:complete") { _, job -> finish(job) },
    Ending("a failure", "job:fail") { _, job -> job.fail("the model timed out") },
    Ending("a cancel", "job:cancel") { _, job -> job.cancel() },
    Ending("letting go of the job", "job:fail") { _, job -> job.close() },
    Ending("a stop of the worker", "job:fail") { claims, _ -> claims.stop() },
)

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
                "job:complete" to JsonObject(identity + obj("result" to obj("found" to 9, "persisted" to 7))),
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
        // What it yields is said once, as it starts.
        assertSaid(listOf("job:start" to JsonObject(identity + obj("yields" to "resource"))), said.take(1))
        assertEquals(obj("percentage" to 5, "annotationId" to "ann-7"), said[1].second.getValue("progress"), "progress ${said[1].second}")
        assertSaid(listOf("job:complete" to JsonObject(identity + obj("result" to obj("resourceId" to "res-1", "resourceName" to "Ouranos", "truncated" to false, "citations" to 0, "citationsDropped" to 0)))), said.drop(2))
        claims.stop()
        w.over()
    }

    @Test
    fun aJobForATextIsAYieldJobThatSaysWhatItYields() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER)
        w.desk.offered += running("job-1", "yield", metadata = obj("maxRetries" to 0), params = obj("yields" to "anchored-text", "mediaType" to "application/pdf"))
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val job = assertInstanceOf(HeldYieldJob::class.java, held(claims))
        assertEquals(AnchoredTextJobParams(mediaType = DerivedTextMediaType.ApplicationPdf), job.description)
        assertNull(job.annotationId)
        job.start()
        val result = obj("anchoredText" to "added", "contentChecksum" to "9f".repeat(32))
        job.complete(wireJson.decodeFromJsonElement(YieldJobResult.serializer(), result))
        val identity = obj("resourceId" to "res-1", "jobId" to "job-1", "jobType" to "yield", "attempt" to 1)
        assertSaid(
            listOf("job:start" to JsonObject(identity + obj("yields" to "anchored-text")), "job:complete" to JsonObject(identity + obj("result" to result))),
            w.desk.said(),
        )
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
                is HeldYieldJob -> wireJson.encodeToJsonElement(YieldJobParams.serializer(), job.description)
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
                failed("job-1", "yield", 1, "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`"),
                failed("job-2", "mark", 2, "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed"),
                failed("job-3", "yield", 1, "the params of a `yield` job are not `YieldJobParams`'s: its `context.semanticContext` is malformed"),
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

    // Commits (A1, A4, A5), and what ends one that waits (L10).

    /**
     * A worker holding `job-1`, whose commits wait `QUICK` for each answer, and
     * `AGAIN` after any failure but a timeout. Its claim is answered, `replies`
     * says what becomes of the reply to each request after it, and every later
     * reply comes.
     */
    private suspend fun TestScope.committing(vararg replies: FaultAction, test: suspend (World, Claims, HeldJob) -> Unit) {
        // A schedule begins again at its end, so this one is longer than what a test sends.
        val w = World(this, WORKER, wire = listOf<FaultAction>(Deliver) + replies + List(20) { Deliver })
        w.desk.offered += running("job-1")
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, markCommitTimeoutMs = QUICK, markCommitAgainMs = AGAIN))
        test(w, claims, held(claims))
        claims.stop()
        w.over()
    }

    @Test
    fun whatAStreamNamesForAWorkersCommitsIsTheRepliesOfACommit() {
        assertEquals(listOf("mark:commit-ok", "mark:commit-failed"), JOB_COMMIT_CHANNELS)
        assertEquals(replyChannelsFor(Operations.MARK_COMMIT), JOB_COMMIT_CHANNELS, "as the registry has them")
    }

    @Test
    fun aCommitCitesTheJobAndIsEstablishedWhenTheRecordAcknowledgesItAndNotBefore() = runTest(timeout = LIMIT) {
        committing(Delay(AGAIN)) { w, _, job ->
            // A job commits on more than one resource: here, on one that is not its own.
            val commit = async { job.commit(ResourceId("res-new"), listOf(made("ann-1"), made("ann-2"))) }
            advanceTimeBy(AGAIN)
            assertSent(listOf(obj("jobId" to "job-1", "resourceId" to "res-new", "annotations" to JsonArray(listOf(annotation("ann-1"), annotation("ann-2"))))), w.desk.sent("mark:commit"))
            assertFalse(commit.isCompleted, "the record has not answered")
            runCurrent()
            assertTrue(commit.isCompleted)
            commit.await()
            assertEquals(1, w.commits().size)
            assertEquals(emptyList<Pair<String, JsonObject>>(), w.desk.said(), "a commit is no lifecycle message")
        }
    }

    @Test
    fun aBatchOfNoAnnotationsIsNoCommit() = runTest(timeout = LIMIT) {
        committing { w, _, job ->
            job.commit(RESOURCE, emptyList())
            assertEquals(emptyList<Frame>(), w.commits())
        }
    }

    @Test
    fun aCommitTheRecordRefusesFailsAtOnceWithItsReasonAndIsNotSentAgain() = runTest(timeout = LIMIT) {
        committing { w, _, job ->
            w.desk.commitRefusals += obj("message" to "the record could not append")
            val began = currentTime
            val refused = assertThrows<BusRequestError> { job.commit(RESOURCE, listOf(made("ann-1"))) }
            assertEquals(BusRequestErrorCode.Rejected to "the record could not append", refused.reason to refused.message)
            assertEquals(began, currentTime)
            advanceTimeBy(3 * QUICK)
            runCurrent()
            assertEquals(1, w.commits().size)
        }
    }

    @Test
    fun aCommitNobodyAnswersIsSentAgainAtOnceAsARequestOfItsOwn() = runTest(timeout = LIMIT) {
        committing(DropReply) { w, _, job ->
            val began = currentTime
            job.commit(RESOURCE, listOf(made("ann-1"), made("ann-2")), instrument(MODEL))
            assertEquals(QUICK, currentTime - began)
            assertEquals(2, w.commits().size)
            val (first, second) = w.commits()
            assertEquals(first.payload, second.payload)
            assertNotNull(first.correlationId)
            assertNotNull(second.correlationId)
            assertNotEquals(first.correlationId, second.correlationId)
        }
    }

    @Test
    fun aCommitNobodyEverAnswersFailsAsItsSecondSendingDid() = runTest(timeout = LIMIT) {
        committing(DropReply, DropReply) { w, _, job ->
            val began = currentTime
            assertEquals(BusRequestErrorCode.Timeout.code, failureOf { job.commit(RESOURCE, listOf(made("ann-1"))) })
            assertEquals(2 * QUICK, currentTime - began)
            advanceTimeBy(3 * QUICK)
            runCurrent()
            assertEquals(2, w.commits().size)
        }
    }

    @Test
    fun anAnswerThatCannotBeReadIsNoYesAndTheBatchIsSentAgainOnce() = runTest(timeout = LIMIT) {
        for ((unread, outcome) in listOf(1 to null, 2 to TransportErrorCode.Error.code)) {
            committing { w, _, job ->
                // Each a `mark:commit-ok` that says nothing of what was persisted.
                w.desk.transport.queueReply("mark:commit", List(unread) { null })
                val began = currentTime
                assertEquals(outcome, failureOf { job.commit(RESOURCE, listOf(made("ann-1"))) }, "$unread unread")
                assertEquals(AGAIN, currentTime - began, "$unread unread")
                assertEquals(2, w.commits().size, "$unread unread")
            }
        }
    }

    @Test
    fun aSecondAnswerThatCannotBeReadFailsTheCommitWhateverCameBetween() = runTest(timeout = LIMIT) {
        committing { w, _, job ->
            w.desk.commitRefusals += listOf(null, NOBODY_CONNECTED)
            w.desk.transport.queueReply("mark:commit", listOf(null, null))
            assertEquals(TransportErrorCode.Error.code, failureOf { job.commit(RESOURCE, listOf(made("ann-1"))) })
            assertEquals(3, w.commits().size)
        }
    }

    @TestFactory
    fun aCommitIsSentAgainAfterAFailureTheFollowRuleNamesAndOnceAfterAnErrorAndAfterNoOther(): List<DynamicTest> {
        val answered = CommandErrorCode.entries.map { met(it.value, busRequestCodeOf(it)) { desk -> desk.commitRefusals += obj("message" to "refused", "code" to it.value) } }
        val unrecognized = listOf(
            met("a code from a later peer", UNRECOGNIZED_FAILURE) { desk -> desk.commitRefusals += obj("message" to "refused", "code" to "not-a-code-yet") },
            met("no code", UNRECOGNIZED_FAILURE) { desk -> desk.commitRefusals += obj("message" to "refused") },
        )
        val unsent = TransportErrorCode.entries.map { met("the transport's ${it.code}", it) { desk -> desk.commitEmitFailures += TransportError(it, "refused") } }
        return answered + unrecognized + unsent
    }

    /** What a commit does whose first sending meets the failure `failing` gives the desk, which is the client's `code`, and whose next is answered. */
    private fun met(stated: String, code: RequestFailureCode, failing: (Desk) -> Unit): DynamicTest = DynamicTest.dynamicTest("under $stated") {
        runTest(timeout = LIMIT) {
            committing { w, _, job ->
                failing(w.desk)
                val began = currentTime
                val failed = failureOf { job.commit(RESOURCE, listOf(made("ann-1"))) }
                val again = FOLLOW.retryable(RetryFacts(keyed = false, code = code)) || code == TransportErrorCode.Error
                assertEquals(if (again) null else code.code, failed)
                assertEquals(if (again) 2 else 1, w.commits().size)
                assertEquals(if (again) AGAIN else 0L, currentTime - began)
            }
        }
    }

    @Test
    fun aCommitIsOverAtOnceWhenItsNextSendingWouldBeginAtTheEndOfItsTime() = runTest(timeout = LIMIT) {
        committing { w, _, job ->
            w.desk.commitRefusals += List(20) { NOBODY_CONNECTED }
            val began = currentTime
            assertEquals(BusRequestErrorCode.PeerUnavailable.code, failureOf { job.commit(RESOURCE, listOf(made("ann-1"))) })
            // Sent every 50 of its 400 ms from its call: the ninth would begin at its end.
            assertEquals(8, w.commits().size)
            assertEquals(2 * QUICK - AGAIN, currentTime - began, "it does not wait for its end")
        }
    }

    @Test
    fun aSendingIsGivenOnlyWhatIsLeftOfItsCommitsTimeAndOneNobodyAnswersInThatIsTheLast() = runTest(timeout = LIMIT) {
        committing(*Array<FaultAction>(5) { Deliver }, DropReply) { w, _, job ->
            w.desk.commitRefusals += List(5) { NOBODY_CONNECTED }
            val began = currentTime
            assertEquals(BusRequestErrorCode.Timeout.code, failureOf { job.commit(RESOURCE, listOf(made("ann-1"))) })
            // The sixth is sent at 250 of its 400 ms.
            assertEquals(6, w.commits().size)
            assertEquals(2 * QUICK, currentTime - began)
        }
    }

    @Test
    fun aWaitThatRunsPastItsCommitsTimeIsFollowedByNoSending() = runTest(timeout = LIMIT) {
        // It moves when the test moves it: past the commit's end in one step, as on a machine that slept through the wait.
        val time = TestTimeSource()
        val w = World(this, WORKER, time = time)
        w.desk.offered += running("job-1")
        w.desk.commitRefusals += NOBODY_CONNECTED
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, markCommitTimeoutMs = QUICK, markCommitAgainMs = AGAIN))
        val job = held(claims)
        val commit = async { failureOf { job.commit(RESOURCE, listOf(made("ann-1"))) } }
        runCurrent()
        time += (2 * QUICK).milliseconds
        assertEquals(BusRequestErrorCode.PeerUnavailable.code, commit.await(), "it fails as its last sending did")
        assertEquals(1, w.commits().size)
        claims.stop()
        w.over()
    }

    @Test
    fun aCommitsWaitsAreTheTimingTablesWhenItsClaimStatesNone() = runTest(timeout = LIMIT) {
        val w = World(this, WORKER, wire = listOf<FaultAction>(Deliver, DropReply) + List(5) { Deliver })
        w.desk.offered += running("job-1")
        w.desk.commitRefusals += listOf(null, NOBODY_CONNECTED)
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val job = held(claims)
        val began = currentTime
        job.commit(RESOURCE, listOf(made("ann-1")))
        assertEquals(Timings.MARK_COMMIT_TIMEOUT_MS + Timings.MARK_COMMIT_AGAIN_MS, currentTime - began)
        assertEquals(3, w.commits().size)
        claims.stop()
        w.over()
    }

    @TestFactory
    fun whatSettlesAJobDoesNotWaitForItsCommitWhichFailsAsClosedAndIsNotSentAgain(): List<DynamicTest> = ENDINGS.flatMap { ending ->
        listOf("waits for an answer" to DropReply, "waits between two sendings" to Deliver).map { (waiting, reply) ->
            DynamicTest.dynamicTest("${ending.name} while a commit $waiting") {
                runTest(timeout = LIMIT) {
                    committing(reply) { w, claims, job ->
                        if (reply == Deliver) w.desk.commitRefusals += NOBODY_CONNECTED
                        val commit = async { failureOf { job.commit(RESOURCE, listOf(made("ann-1"))) } }
                        advanceTimeBy(AGAIN / 2)
                        assertEquals(1, w.commits().size)
                        assertEquals(if (reply == Deliver) 0 else 1, w.desk.transport.pendingReplies.size, "the commit $waiting")
                        assertFalse(commit.isCompleted)
                        val settled = currentTime
                        ending.end(claims, job)
                        runCurrent()
                        assertEquals(1, w.desk.sent(ending.says).size)
                        assertTrue(commit.isCompleted)
                        assertEquals(settled, currentTime)
                        assertEquals(BusRequestErrorCode.Closed.code, commit.await())
                        assertEquals(emptyList<String>(), w.desk.transport.pendingReplies)
                        advanceTimeBy(3 * QUICK)
                        runCurrent()
                        assertEquals(1, w.commits().size)
                    }
                }
            }
        }
    }

    @Test
    fun aCancellationAskedOfTheJobEndsNoCommit() = runTest(timeout = LIMIT) {
        committing(DropReply) { w, _, job ->
            val commit = async { job.commit(RESOURCE, listOf(made("ann-1"))) }
            advanceTimeBy(AGAIN)
            w.desk.relay("job:cancel-requested", obj("jobId" to "job-1"))
            runCurrent()
            assertTrue(job.cancelled.value)
            assertFalse(commit.isCompleted)
            commit.await()
            assertEquals(2, w.commits().size, "it is sent again all the same")
        }
    }

    @Test
    fun aCallerThatAbandonsItsCommitMeetsItsOwnCancellationAndNothingMoreIsSent() = runTest(timeout = LIMIT) {
        for (reply in listOf(DropReply, Deliver)) {
            committing(reply) { w, _, job ->
                // Refused at once, the commit is abandoned between two sendings, and otherwise as it waits for its answer.
                if (reply == Deliver) w.desk.commitRefusals += NOBODY_CONNECTED
                // A timeout answers null for its own cancellation, and throws whatever else came.
                assertNull(withTimeoutOrNull(AGAIN / 2) { job.commit(RESOURCE, listOf(made("ann-1"))) })
                assertEquals(emptyList<String>(), w.desk.transport.pendingReplies)
                advanceTimeBy(3 * QUICK)
                runCurrent()
                assertEquals(1, w.commits().size)
                assertEquals(emptyList<Pair<String, JsonObject>>(), w.desk.said(), "the job is still held")
                job.commit(RESOURCE, listOf(made("ann-2")))
                assertEquals(2, w.commits().size, "and commits again")
            }
        }
    }

    @Test
    fun aCallerCancelledAsItsJobIsSettledMeetsItsOwnCancellationWhicheverCameFirst() = runTest(timeout = LIMIT) {
        for (settledFirst in listOf(false, true)) {
            committing(DropReply) { _, _, job ->
                var ended: Throwable? = null
                val commit = launch {
                    try {
                        job.commit(RESOURCE, listOf(made("ann-1")))
                    } catch (thrown: Throwable) {
                        ended = thrown
                        throw thrown
                    }
                }
                runCurrent()
                if (settledFirst) job.fail("the model timed out")
                commit.cancel(CancellationException("the caller is done"))
                if (!settledFirst) job.fail("the model timed out")
                runCurrent()
                assertTrue(commit.isCancelled)
                assertEquals("the caller is done", assertInstanceOf(CancellationException::class.java, ended).message)
            }
        }
    }

    @Test
    fun aCommitSendsTheBatchItWasCalledWithWhateverItsCallerDoesWithItsListsSince() = runTest(timeout = LIMIT) {
        val calls = listOf<suspend TestScope.(HeldJob, MutableList<Annotation>, MutableList<Instrument>) -> Unit>(
            { job, annotations, instrument ->
                val commit = async { job.commit(RESOURCE, annotations, instrument) }
                runCurrent()
                annotations.clear()
                instrument.clear()
                commit.await()
            },
            // Java's call returns before anything is sent.
            { job, annotations, instrument ->
                val commit = job.commitFuture(RESOURCE, annotations, instrument)
                annotations.clear()
                instrument.clear()
                advanceTimeBy(QUICK)
                runCurrent()
                assertTrue(commit.isDone)
                commit.join()
            },
        )
        for (call in calls) {
            committing(DropReply) { w, _, job ->
                call(job, mutableListOf(made("ann-1"), made("ann-2")), instrument(MODEL).toMutableList())
                val batch = obj("jobId" to "job-1", "resourceId" to "res-1", "annotations" to JsonArray(listOf(annotation("ann-1"), annotation("ann-2"))), "instrument" to MODEL)
                assertSent(listOf(batch, batch), w.desk.sent("mark:commit"))
            }
        }
    }

    @Test
    fun aCommitOnAStreamThatDoesNotNameItsRepliesFailsAndNothingIsSent() = runTest(timeout = LIMIT) {
        // A worker that never commits names nothing more than its claims read.
        val w = World(this, JOB_CLAIM_CHANNELS)
        w.desk.offered += running("job-1")
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING))
        val job = held(claims)
        assertEquals(BusRequestErrorCode.Unsubscribed.code, failureOf { job.commit(RESOURCE, listOf(made("ann-1"))) })
        assertEquals(emptyList<Frame>(), w.commits())
        claims.stop()
        w.over()
    }

    @Test
    fun aSettledJobCommitsNothing() = runTest(timeout = LIMIT) {
        committing { w, _, job ->
            finish(job)
            for (batch in listOf(listOf(made("ann-9")), emptyList())) {
                val refused = assertThrows<IllegalStateException> { job.commit(RESOURCE, batch) }
                assertTrue(refused.message!!.contains("already settled: it cannot say mark:commit"), refused.message)
            }
            assertEquals(emptyList<Frame>(), w.commits())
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
        // One that reads files for their text has no engine to name.
        assertEquals(WorkerEngineHealth(null, EVERYTHING, null, null, null, null, null, 0L), claims.health(null))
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
        // The commit is sent again at once, its first answer lost, and again after a wait, its second a refusal; every other reply comes.
        val w = World(this, WORKER, wire = listOf<FaultAction>(Deliver, DropReply) + List(10) { Deliver })
        w.desk.offered += listOf(running("job-1"), running("job-2"), running("job-3"))
        w.desk.commitRefusals += listOf(null, NOBODY_CONNECTED)
        val claims = w.client.job.claim(ClaimOptions(EVERYTHING, markCommitTimeoutMs = QUICK, markCommitAgainMs = AGAIN))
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
            listOf("job:start", "job:report-progress", "job:checkpoint", "mark:commit", "mark:commit", "mark:commit", "job:complete").map { it to completedIn },
            sentFor(w, completed),
        )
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
