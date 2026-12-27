@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.jobs

import io.opentelemetry.api.GlobalOpenTelemetry
import io.opentelemetry.api.trace.Span
import io.opentelemetry.api.trace.SpanContext
import io.opentelemetry.api.trace.TraceFlags
import io.opentelemetry.api.trace.TraceState
import io.opentelemetry.sdk.OpenTelemetrySdk
import io.opentelemetry.sdk.common.CompletableResultCode
import io.opentelemetry.sdk.trace.SdkTracerProvider
import io.opentelemetry.sdk.trace.data.SpanData
import io.opentelemetry.sdk.trace.export.SimpleSpanProcessor
import io.opentelemetry.sdk.trace.export.SpanExporter
import io.opentelemetry.sdk.trace.samplers.Sampler
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Deferred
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
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.long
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
import xynolog.codeOf
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.errors.RequestFailureCode
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.errors.UNRECOGNIZED_FAILURE
import xynolog.errors.XynologError
import xynolog.errors.busRequestCodeOf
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
import xynolog.transport.Events
import xynolog.transport.Frame
import xynolog.types.AnchoredTextJobParams
import xynolog.types.Annotation
import xynolog.types.ClaimOptions
import xynolog.types.ClaimRefusal
import xynolog.types.CommandErrorCode
import xynolog.types.ConnectionState
import xynolog.types.Engine
import xynolog.types.FailureClass
import xynolog.types.GatheredContext
import xynolog.types.GenerationJobParams
import xynolog.types.HeldJobStall
import xynolog.types.HighlightingJobParams
import xynolog.types.InferenceLimits
import xynolog.types.InferenceProvider
import xynolog.types.Instrument
import xynolog.types.JobAttempt
import xynolog.types.JobCheckpoint
import xynolog.types.JobComplete
import xynolog.types.JobFailed
import xynolog.types.JobFailure
import xynolog.types.JobFilter
import xynolog.types.JobParams
import xynolog.types.JobPending
import xynolog.types.JobProgress
import xynolog.types.JobReached
import xynolog.types.JobReply
import xynolog.types.JobRunning
import xynolog.types.JobType
import xynolog.types.MarkJobDone
import xynolog.types.MarkJobParams
import xynolog.types.MarkJobResult
import xynolog.types.TraceCarrier
import xynolog.types.UnitCursor
import xynolog.types.WorkerActiveJob
import xynolog.types.WorkerVitals
import xynolog.types.YieldJobDone
import xynolog.types.YieldJobParams
import xynolog.types.YieldJobResult
import xynolog.types.wireJson
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.coroutines.CoroutineContext
import kotlin.coroutines.EmptyCoroutineContext
import kotlin.time.Duration.Companion.milliseconds
import kotlin.time.Duration.Companion.seconds
import kotlin.time.TestTimeSource
import kotlin.time.TimeSource

/** The jobs a worker takes that name `motivation`. */
private fun marking(motivation: String): JobFilter = wireJson.decodeFromJsonElement(serializer<JobFilter>(), obj("jobType" to "mark", "params" to obj("motivation" to motivation)))

/** Every job: a mark job of each motivation, and a yield job of each thing one yields. */
private val EVERYTHING: List<JobFilter> = listOf("highlighting", "commenting", "assessing", "linking", "tagging").map(::marking) +
    listOf(obj("yields" to "resource"), obj("yields" to "anchored-text", "mediaType" to "application/pdf"))
        .map { wireJson.decodeFromJsonElement(serializer<JobFilter>(), obj("jobType" to "yield", "params" to it)) }
private val TAGGING: List<JobFilter> = listOf(marking("tagging"))
private val HIGHLIGHTING: List<JobFilter> = listOf(marking("highlighting"))
private val RESOURCE = ResourceId("res-1")

/** How long a test may take: one that waits for what never comes fails, rather than waits for good. */
private val LIMIT = 10.seconds

/** What a worker's stream names: what claiming reads, and what a commit awaits. */
private val WORKER: List<String> = JOB_CLAIM_CHANNELS + JOB_COMMIT_CHANNELS

/** How long a worker waits before it says again what nobody answered. */
private val ASK_AGAIN = ClientTiming().jobAskAgainMs

/** How long each sending of a commit waits for its answer here: a commit has twice this in all. */
private const val QUICK = 200L

/** How long a commit waits here before it sends its batch again, after any failure but a timeout. */
private const val AGAIN = 50L

/** Claims whose commits are over soon. */
private val QUICK_COMMITS = ClaimOptions(markCommitTimeoutMs = QUICK, markCommitAgainMs = AGAIN)

/** Claims whose held job is soon stalled. */
private val QUICK_STALLS = ClaimOptions(heldJobStallMs = 400, heldJobStallCheckMs = 100)

/** Longer than the threshold of `QUICK_STALLS`, and its next look after it. */
private const val PAST_THE_STALL = 600L

/** What the gateway says of a request while nobody who answers it is connected. */
private val NOBODY_CONNECTED = obj("message" to "nobody answers", "code" to "peer-unavailable")

/** What a worker did something with, as a message carries it: a model, and what it read a PDF's text by. */
private val MODEL = JsonArray(listOf(obj("name" to "gemma3:27b", "provider" to "ollama", "settings" to obj("temperature" to 0.2))))
private val EXTRACTOR = JsonArray(listOf(obj("name" to "pdfium", "version" to "6.1")))

/** `carried`, as a worker gives it to a call. */
private fun instrument(carried: JsonArray): List<Instrument> = wireJson.decodeFromJsonElement(ListSerializer(Instrument.serializer()), carried)

/** A resource as a gathered context describes one. */
private val DESCRIBED = obj("@context" to "https://schema.org", "@id" to "res-1", "name" to "A resource", "representations" to emptyList<String>())

/** A context gathered for `focus`, as the answer to a claim of a yield job carries one. */
private fun gathered(focus: JsonObject): JsonObject = obj("focus" to focus, "graph" to obj("nodes" to emptyList<String>(), "edges" to emptyList<String>()), "metadata" to obj())

private fun made(id: String): Annotation = wireJson.decodeFromJsonElement(serializer<Annotation>(), annotation(id))

/** What a commit's batch of `ids` on `res-1` carries. */
private fun batch(vararg ids: String): List<Annotation> = ids.map(::made)

/**
 * A client over a desk, on the test's clock, its time read off `time`. Its
 * work is the test's background work, so a test that ends leaves none running.
 * `wire` says what befalls the reply to each request after the first list of
 * the client's workers.
 */
private class World(test: TestScope, wire: List<FaultAction> = emptyList(), channels: Collection<String> = WORKER, time: TimeSource = test.testScheduler.timeSource, list: FaultAction = Deliver) {
    val clock = StandardTestDispatcher(test.testScheduler)
    val desk = Desk(clock, channels, listOf(list) + wire)
    private val gateway = Recording()
    val client = XynologClient(desk.transport, gateway, gateway, ClientTiming(), null, clock + SupervisorJob(test.backgroundScope.coroutineContext.job), time)

    fun claims(accepts: List<JobFilter> = EVERYTHING, options: ClaimOptions? = null): Claims = client.job.claim(Worker(accepts), options)

    /** Each sending of a commit, in order. */
    fun commits(): List<Frame> = desk.requested("mark:commit")

    /** The trace id each frame sent on `channel` was sent in, in order: none for one sent in none. */
    fun madeIn(channel: String): List<String?> = desk.requested(channel).map { it.trace?.let(::traceIdOf) }
}

/** Reads `claims` for a job, as a worker's loop does. */
private fun TestScope.reading(claims: Claims): Deferred<HeldJob?> = backgroundScope.async { claims.next() }

/** Everything `told` tells from here on. */
private fun <T : Any> TestScope.gatheredFrom(told: Events<T>): List<T> = mutableListOf<T>().also { heard -> backgroundScope.launch { told.collect { heard += it } } }

private suspend fun held(claims: Claims): HeldJob = checkNotNull(claims.next()) { "the claims ended" }

private suspend fun marking(claims: Claims): HeldMarkJob = assertInstanceOf(HeldMarkJob::class.java, held(claims))

private suspend fun finish(job: HeldJob): JobReply = assertInstanceOf(HeldMarkJob::class.java, job).complete(MarkJobDone(found = 0))

/** The code `request` failed with: null when it did not fail. */
private suspend fun failureOf(request: suspend () -> Unit): String? = try {
    request()
    null
} catch (failed: XynologError) {
    codeOf(failed)
}

/** The end of a job that was given back. */
private fun givenBack(jobId: String): JsonObject = obj("jobId" to jobId, "attempt" to 1, "outcome" to "released")

/** How the queue says `job-1` stands now. */
private fun now(revision: Int, vararg more: Pair<String, Any?>): JsonObject = running("job-1", metadata = obj("revision" to revision)).with(*more)

/** That somebody asked for a stop. */
private val STOP_ASKED = "cancelRequested" to obj("by" to "did:web:kb.example:users:u", "at" to "2026-01-01T00:00:05.000Z")

/** A way an attempt comes to be over: `end`. */
private class Ending(val name: String, val end: suspend (Claims, HeldJob) -> Unit)

private val ENDINGS = listOf(
    Ending("a completion") { _, job -> finish(job) },
    Ending("a failure") { _, job -> job.fail("the model timed out") },
    Ending("a release") { _, job -> job.release() },
    Ending("letting go of the job") { _, job -> job.close() },
    Ending("a stop of the worker") { claims, _ -> claims.stop() },
)

/** The trace a reply arrives in, and its id. */
private const val REPLYS = "0af7651916cd43dd8448eb211c80319c"
private val REPLY_TRACE = TraceCarrier("00-$REPLYS-b7ad6b7169203331-01")

/** A context inside a span of the trace `digit` names, which is no job's: as a worker's code serving something else is. */
private fun inSpan(digit: Char): CoroutineContext = inside(digit.toString().repeat(32), digit.toString().repeat(16))

/** The id of the span a worker's code opened for a job. */
private val WORKERS_SPAN = "d".repeat(16)

/** A context inside the span a worker's code opened for `job`: one of the job's trace, and not the span its carrier states. */
private fun inTheJobsSpan(job: HeldJob): CoroutineContext = inside(traceIdOf(job.trace), WORKERS_SPAN)

private fun inside(traceId: String, spanId: String): CoroutineContext =
    Span.wrap(SpanContext.create(traceId, spanId, TraceFlags.getSampled(), TraceState.getDefault())).makeCurrent().use { callersTrace() }

/** The trace id `trace` states. */
private fun traceIdOf(trace: TraceCarrier): String = trace.traceparent.split('-')[1]

/** Everything a held job sends, up to its end. */
private val A_JOBS_SENDING = listOf("job:report-progress", "job:checkpoint", "mark:commit", "job:settle")

private suspend fun sendEverything(job: HeldJob) {
    job.progress(JobProgress(percentage = 40.0))
    job.checkpoint(JobCheckpoint(completedUnits = listOf("Person")))
    job.commit(RESOURCE, batch("ann-1"))
    finish(job)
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

/**
 * A worker's side of the queue (protocol/contract/WORKER-CONTRACT.md). The
 * worker conformance suite holds its rules on the wire. These are the same
 * rules over a transport the test answers by hand, where a moment between two
 * frames can be chosen, and those the suite leaves to an SDK's own tests: a
 * client of several workers, an error cut to its longest, and a commit under
 * way when its attempt ends.
 */
class ClaimsTest {
    // A client says which workers it runs, and each claims when it is idle (G1 to G4, C1 to C11).

    @Test
    fun saysNothingUntilItsClaimsAreRead() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.claims()
        runCurrent()
        assertEquals(emptyList<String>(), w.desk.order())
    }

    @Test
    fun aClientListsAWorkerAsItIsAndTheWorkerClaimsByItsId() = runTest(timeout = LIMIT) {
        val w = World(this)
        val cursor = obj("next" to 1200, "size" to 800, "found" to 4, "emitted" to 3, "errors" to 0)
        val metadata = obj("retryCount" to 1, "maxRetries" to 3, "completedUnits" to listOf("Person"), "unitCursors" to obj("Place" to cursor))
        w.desk.offer(running("job-1", metadata = metadata, params = HIGHLIGHTING_PARAMS.with("density" to 3)).with("attempt" to 4))
        val worker = Worker(HIGHLIGHTING, Engine(provider = InferenceProvider.Anthropic, model = "a-model"), InferenceLimits(contextTokens = 200_000, maxOutputTokens = 8_000))

        val job = held(w.client.job.claim(worker))

        val listed = w.desk.listed.single()
        val said = obj(
            "id" to worker.id.value,
            "accepts" to listOf(obj("jobType" to "mark", "params" to HIGHLIGHTING_PARAMS)),
            "engine" to obj("provider" to "anthropic", "model" to "a-model"),
            "limits" to obj("contextTokens" to 200_000, "maxOutputTokens" to 8_000),
        )
        assertTrue(listed.getValue("client").jsonPrimitive.isString)
        assertEquals(obj("client" to listed["client"], "number" to 1, "workers" to listOf(said)), listed)
        assertEquals(listOf(obj("worker" to worker.id.value)), w.desk.claimed)
        assertEquals(Triple(JobId("job-1"), JobType.Mark, RESOURCE), Triple(job.jobId, job.jobType, job.resourceId))
        assertEquals(HIGHLIGHTING_PARAMS.with("resourceId" to "res-1", "density" to 3), wireJson.encodeToJsonElement(JobParams.serializer(), job.params))
        assertEquals(Triple(1L, 3L, JobAttempt(4)), Triple(job.retryCount, job.maxRetries, job.attempt))
        assertEquals(listOf("Person"), job.completedUnits)
        assertEquals(mapOf("Place" to wireJson.decodeFromJsonElement(serializer<UnitCursor>(), cursor)), job.unitCursors)
        assertFalse(job.cancelled.value)
        assertFalse(job.settled)
    }

    /** A client has one list, of every worker it was given, and all of them wait for its answer. */
    @Test
    fun theWorkersOfAClientAreOneListAndNoneClaimsBeforeItIsAnswered() = runTest(timeout = LIMIT) {
        val w = World(this, listOf(DropReply), list = DropReply)
        val workers = listOf(Worker(EVERYTHING), Worker(TAGGING))
        val claims = workers.map { w.client.job.claim(it) }
        val refused = claims.map { gatheredFrom(it.refused()) }
        claims.forEach { reading(it) }
        runCurrent()
        // The list that was said as the first was read is unanswered, and the second worker is on the one after it.
        assertEquals(1, w.desk.listed.size)
        advanceTimeBy(2 * Timings.JOB_CLAIM_TIMEOUT_MS)
        assertEquals(emptyList<JsonObject>(), w.desk.claimed, "neither claims")
        fun ids(list: JsonObject) = list.getValue("workers").jsonArray.map { it.jsonObject["id"] }
        val (first, second) = w.desk.listed
        assertEquals(listOf(1L, 2L), listOf(first, second).map { it.getValue("number").jsonPrimitive.long })
        assertEquals(first["client"], second["client"])
        assertEquals(workers.map { JsonPrimitive(it.id.value) }, ids(second), "the last list is the whole of them")

        // The third is answered, and each claims for itself.
        advanceTimeBy(Timings.JOB_CLAIM_TIMEOUT_MS)
        runCurrent()
        assertEquals(ids(second).toSet(), w.desk.claimed.map { it["worker"] }.toSet())
        assertEquals(2, w.desk.claimed.size)
        for (each in refused) assertEquals(listOf(BusRequestErrorCode.Timeout, BusRequestErrorCode.Timeout), each.map { it.code })
    }

    @Test
    fun anEnginesLimitsAreSaidInAListWhenTheyBecomeKnownAndWhenTheyChange() = runTest(timeout = LIMIT) {
        val w = World(this)
        val worker = Worker(EVERYTHING)
        reading(w.client.job.claim(worker))
        runCurrent()
        fun limits(tokens: Long) = InferenceLimits(contextTokens = tokens, maxOutputTokens = 8_000)
        for (tokens in listOf(200_000L, 200_000L, 100_000L)) {
            worker.setLimits(limits(tokens))
            runCurrent()
        }
        assertEquals(
            listOf(null, limits(200_000), limits(100_000)),
            w.desk.listed.map { list -> list.getValue("workers").jsonArray.single().jsonObject["limits"]?.let { wireJson.decodeFromJsonElement(InferenceLimits.serializer(), it) } },
        )
        assertEquals(limits(100_000), worker.limits)
    }

    @Test
    fun whatAnEarlierRunOfTheProgramLeftIsEndedBeforeAnybodyClaims() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.hold(running("job-1").with("worker" to "6f1c1a52-6a2f-4a7e-9d1c-0d6c1f7c2b11"))
        w.desk.offer(running("job-2"))

        held(w.claims())

        assertEquals(listOf("job:register-workers", "job:settle", "job:claim"), w.desk.order())
        val error = "The program that was doing this job ended without saying how it went."
        assertEquals(listOf(obj("jobId" to "job-1", "attempt" to 1, "outcome" to "failed", "error" to error, "failureClass" to "transient")), w.desk.settled)
    }

    @Test
    fun waitsForTheStreamToOpenBeforeItSaysAnything() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.transport.setState(ConnectionState.Connecting)
        w.desk.offer(running("job-1"))
        val reading = reading(w.claims())
        runCurrent()
        assertEquals(emptyList<String>(), w.desk.order())
        w.desk.transport.setState(ConnectionState.Open)
        assertEquals(JobId("job-1"), reading.await()?.jobId)
        assertEquals(listOf("job:register-workers", "job:claim"), w.desk.order())
    }

    @Test
    fun claimsAgainAsSoonAsAnEndIsAnsweredHoweverItEnded() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"), running("job-2"), running("job-3"))
        val claims = w.claims()

        val completed = finish(held(claims))
        assertTrue(completed.accepted)
        assertInstanceOf(JobComplete::class.java, completed.job)
        val second = held(claims)
        assertEquals(JobId("job-2") to 2, second.jobId to w.desk.claimed.size)

        assertEquals("kaboom", assertInstanceOf(JobFailed::class.java, second.fail("kaboom").job).error.value)
        val third = held(claims)
        assertEquals(3, w.desk.claimed.size)

        assertNotNull(assertInstanceOf(JobPending::class.java, third.release().job).lastAttempt, "it waits for somebody again")
        runCurrent()
        assertEquals(4, w.desk.claimed.size, "the end asks, and is told nothing is pending")
    }

    /** An end that comes too late is answered all the same, and the worker goes on: it is no failure. */
    @Test
    fun anEndTheQueueDidNotTakeIsAnAnswerAndCountsAsNoCompletion() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        val claims = w.claims()
        val job = held(claims)
        w.desk.transport.queueReply("job:settle", listOf(obj("accepted" to false, "job" to now(5, "attempt" to 2))))

        val reply = finish(job)

        assertFalse(reply.accepted)
        assertEquals(JobAttempt(2), assertInstanceOf(JobRunning::class.java, reply.job).attempt)
        runCurrent()
        assertEquals(0L to 2, claims.vitals().jobsCompleted to w.desk.claimed.size)
    }

    @Test
    fun anAnnouncementOfAJobItTakesMakesAnIdleWorkerClaimAndNoOtherDoes() = runTest(timeout = LIMIT) {
        val w = World(this)
        val worker = Worker(TAGGING)
        val reading = reading(w.client.job.claim(worker))
        runCurrent()
        assertEquals(1, w.desk.claimed.size, "the first claim, answered with nothing pending")

        w.desk.announce(waiting("highlighting"))
        w.desk.announce(running("job-5", params = TAGGING_PARAMS))
        w.desk.announce(running("job-5", params = TAGGING_PARAMS).with("worker" to "somebody else's worker"))
        w.desk.relay(obj("jobId" to "job-5"))
        runCurrent()
        assertEquals(1, w.desk.claimed.size, "no round trip for a job this worker does not take, or that is somebody's")

        w.desk.announce(waiting("tagging"))
        runCurrent()
        assertEquals(2, w.desk.claimed.size)

        // It is said to hold a job it never heard of: the claim's answer was lost.
        w.desk.offer(running("job-1", params = TAGGING_PARAMS))
        w.desk.announce(running("job-1", params = TAGGING_PARAMS).with("worker" to worker.id.value))
        assertEquals(JobId("job-1"), reading.await()?.jobId)
        assertEquals(3, w.desk.claimed.size)
    }

    @Test
    fun anAnnouncementWhileAJobIsHeldCausesNoClaimAndTheEndDoes() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        val job = held(w.claims())
        w.desk.announce(waiting("highlighting"))
        runCurrent()
        assertEquals(1, w.desk.claimed.size, "no claim while holding a job")
        finish(job)
        runCurrent()
        assertEquals(2, w.desk.claimed.size)
    }

    @TestFactory
    fun whatIsHeardDuringAClaimInFlightEarnsExactlyOneMore(): List<DynamicTest> = listOf<Pair<String, (Desk) -> Unit>>(
        "announcements it takes" to { it.announce(waiting("highlighting")) },
        "refused announcements" to { it.relayRefused() },
    ).map { (heard, relay) ->
        DynamicTest.dynamicTest(heard) {
            runTest(timeout = LIMIT) {
                // The first claim's answer takes a while; every later one is prompt.
                val w = World(this, listOf(Delay(50)))
                reading(w.claims())
                runCurrent()
                assertEquals(1, w.desk.claimed.size)
                // Two land while it is in flight: they earn one claim, made once it is answered.
                repeat(2) { relay(w.desk) }
                runCurrent()
                assertEquals(1, w.desk.claimed.size, "one claim is in flight at a time")
                advanceTimeBy(51)
                assertEquals(2, w.desk.claimed.size, "exactly one more")
                advanceTimeBy(200)
                assertEquals(2, w.desk.claimed.size, "then nothing until the next idle moment")
            }
        }
    }

    @Test
    fun aRefusedAnnouncementIsStampedAsHeardAndWakesAnIdleWorkerAndMayHaveBeenOfTheJobHeld() = runTest(timeout = LIMIT) {
        val w = World(this)
        val claims = w.claims(TAGGING)
        val reading = reading(claims)
        runCurrent()
        assertEquals(1, w.desk.claimed.size, "the first claim, answered with nothing pending")
        assertNull(claims.vitals().lastQueuedEventAt)

        // No filter can be compared with what cannot be read.
        w.desk.offer(running("job-1", params = TAGGING_PARAMS))
        w.desk.relayRefused()
        assertEquals(JobId("job-1"), reading.await()?.jobId)
        assertEquals(2, w.desk.claimed.size)
        assertNotNull(claims.vitals().lastQueuedEventAt)

        w.desk.relayRefused()
        runCurrent()
        assertEquals(2, w.desk.claimed.size, "no claim while holding a job")
        assertEquals(listOf(obj("jobId" to "job-1")), w.desk.sent("job:status-requested"), "how the job held stands is asked")
    }

    @Test
    fun theListIsSaidAgainWhenTheStreamOpensAgain() = runTest(timeout = LIMIT) {
        val w = World(this)
        reading(w.claims())
        runCurrent()
        assertEquals(1 to 1, w.desk.listed.size to w.desk.claimed.size)
        w.desk.transport.setState(ConnectionState.Reconnecting)
        runCurrent()
        assertEquals(1 to 1, w.desk.listed.size to w.desk.claimed.size)
        w.desk.transport.setState(ConnectionState.Open)
        runCurrent()
        assertEquals(2 to 2, w.desk.listed.size to w.desk.claimed.size, "regaining it asks, once the list is answered")
    }

    @Test
    fun aRefusalIsToldWithItsCodeAndNothingPendingIsNotOne() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.refuse("job:claim", obj("message" to "the queue could not be read"))
        val claims = w.claims()
        val refused = gatheredFrom(claims.refused())
        val reading = reading(claims)
        runCurrent()
        assertEquals(listOf(ClaimRefusal(BusRequestErrorCode.Rejected, "the queue could not be read")), refused, "one that states no code is a rejection")
        assertEquals(1, w.desk.claimed.size, "it does not ask again by itself")

        // An empty queue is told to nobody.
        w.desk.announce(waiting("highlighting"))
        runCurrent()
        w.desk.offer(running("job-1"))
        w.desk.announce(waiting("highlighting"))
        assertEquals(JobId("job-1"), reading.await()?.jobId)
        assertEquals(3 to 1, w.desk.claimed.size to refused.size, "the second said nothing")
    }

    /** A queue that does not know the worker is told of it again. One that does not know it straight after that says why. */
    @Test
    fun aQueueThatDoesNotKnowTheWorkerIsToldAgainAndASecondTimeIsARefusal() = runTest(timeout = LIMIT) {
        val w = World(this)
        val unknown = obj("message" to "no such worker", "code" to "not-registered")
        w.desk.refuse("job:claim", unknown)
        w.desk.offer(running("job-1"))
        val claims = w.claims()
        val refused = gatheredFrom(claims.refused())
        val job = held(claims)
        assertEquals(2 to 2, w.desk.listed.size to w.desk.claimed.size)
        assertEquals(emptyList<ClaimRefusal>(), refused)

        w.desk.refuse("job:claim", unknown, unknown)
        finish(job)
        runCurrent()
        assertEquals(listOf(BusRequestErrorCode.NotRegistered), refused.map { it.code })
        assertEquals(3 to 4, w.desk.listed.size to w.desk.claimed.size)
    }

    @Test
    fun claimsNobodyHasReadKeepTheLatestRefusalsForTheirFirstReaderInOrder() = runTest(timeout = LIMIT) {
        val w = World(this)
        val beyond = 5
        val messages = List(Timings.ERRORS_KEPT_FOR_FIRST_READER_COUNT.toInt() + beyond) { "refusal $it" }
        messages.forEach { w.desk.refuse("job:claim", obj("message" to it)) }
        val claims = w.claims()
        reading(claims)
        runCurrent()
        // Each idle moment claims again, and the claim is refused: nobody reads the refusals.
        repeat(messages.size - 1) {
            w.desk.announce(waiting("tagging"))
            runCurrent()
        }
        assertEquals(messages.size, w.desk.claimed.size)
        val refused = gatheredFrom(claims.refused())
        runCurrent()
        assertEquals(messages.drop(beyond), refused.map { it.message })
    }

    /** A worker does not run what it cannot read, and does not stop claiming because of it. */
    @TestFactory
    fun aReplyThatNamesNoJobIsRefusedHereNeverHeldAndTheNextAnnouncementClaims(): List<DynamicTest> {
        val whole = running("job-1")
        val metadata = whole.getValue("metadata").jsonObject
        return mapOf(
            "a job of a status alone" to obj("status" to "running"),
            "no id" to whole.with("metadata" to metadata.without("id")),
            "no verb" to whole.with("metadata" to metadata.with("type" to "weave")),
            "no params" to whole.without("params"),
            "no attempt" to whole.without("attempt"),
        ).map { (lacking, job) ->
            DynamicTest.dynamicTest(lacking) {
                runTest(timeout = LIMIT) {
                    val w = World(this)
                    w.desk.offer(job)
                    val claims = w.claims()
                    val refused = gatheredFrom(claims.refused())
                    val reading = reading(claims)
                    runCurrent()
                    assertEquals(listOf<BusRequestErrorCode?>(null), refused.map { it.code }, "a failure of this worker's own, under no bus code")
                    w.desk.offer(whole)
                    w.desk.announce(waiting("highlighting"))
                    assertEquals(JobId("job-1"), reading.await()?.jobId)
                    assertEquals(2, w.desk.claimed.size, "the worker is not left with a claim in flight")
                }
            }
        }
    }

    @Test
    fun aClaimNobodyAnswersIsGivenUpAfterItsTimeoutToldAndMadeAgain() = runTest(timeout = LIMIT) {
        val w = World(this, listOf(DropReply))
        val claims = w.claims(options = ClaimOptions(jobClaimTimeoutMs = 20))
        val refused = gatheredFrom(claims.refused())
        val reading = reading(claims)
        advanceTimeBy(21)
        assertEquals(listOf(BusRequestErrorCode.Timeout), refused.map { it.code })
        w.desk.offer(running("job-1"))
        assertEquals(JobId("job-1"), reading.await()?.jobId)
        assertEquals(20 + ASK_AGAIN, currentTime, "after the wait before a client asks again")
    }

    @Test
    fun aStreamThatDoesNotNameWhatClaimingReadsCannotCarryAWorkersClaimsAndTheyEnd() = runTest(timeout = LIMIT) {
        val asked = listOf(Operations.JOB_REGISTER_WORKERS, Operations.JOB_CLAIM, Operations.JOB_SETTLE, Operations.JOB_STATUS_REQUESTED)
        assertEquals((asked.flatMap(::replyChannelsFor) + "job:announce").toSet(), JOB_CLAIM_CHANNELS.toSet(), "as the registry has them")
        // A worker on such a stream would never be answered, woken or told of a stop, with nothing to show for it.
        for (channel in JOB_CLAIM_CHANNELS) {
            val w = World(this, channels = WORKER - channel)
            val claims = w.claims()
            val readers = listOf(claims.refused(), claims.stalled()).map { told -> backgroundScope.launch { told.collect {} } }
            val refused = assertThrows<BusRequestError> { claims.next() }
            assertEquals(BusRequestErrorCode.Unsubscribed, refused.reason)
            assertTrue(refused.message.contains(channel), refused.message)
            runCurrent()
            assertTrue(readers.all { it.isCompleted }, "refusals and stalls end with the claims")
            assertNull(claims.next(), "and no job is handed out")
            assertEquals(emptyList<String>(), w.desk.order())
        }
    }

    // Reading the claims.

    /** The job is one reader's, and a reader that has gone leaves it to the next. */
    @Test
    fun aJobIsHandedToOneReaderAndOneWhoseReaderHasGoneToTheNext() = runTest(timeout = LIMIT) {
        val w = World(this, listOf(Delay(50)))
        w.desk.offer(running("job-1"), running("job-2"))
        val claims = w.claims()
        val gone = claims.nextFuture()
        runCurrent()
        gone.cancel(false)
        advanceTimeBy(51)
        val (first, second) = listOf(reading(claims), reading(claims))
        runCurrent()
        assertEquals(JobId("job-1"), first.await()?.jobId)
        assertFalse(second.isCompleted, "the worker holds one job at a time")
        finish(first.await()!!)
        assertEquals(JobId("job-2"), second.await()?.jobId)
    }

    // A job in hand (R1 to R3, L1 to L9).

    @Test
    fun aHeldJobSaysWhatItReachedAndItsEndByItsJobAndItsAttempt() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1", metadata = obj("retryCount" to 1)).with("attempt" to 2))
        val cursor = obj("next" to 1200, "size" to 800, "found" to 4, "emitted" to 3, "errors" to 0)
        val job = marking(w.claims())
        job.progress(JobProgress(percentage = 40.0))
        job.checkpoint(JobCheckpoint(completedUnits = listOf("Person"), unitCursors = mapOf("Place" to wireJson.decodeFromJsonElement(serializer<UnitCursor>(), cursor))))
        job.commit(RESOURCE, batch("ann-1"))
        job.complete(MarkJobDone(found = 9))
        assertTrue(job.settled)
        val named = obj("jobId" to "job-1", "attempt" to 2)
        assertEquals(
            listOf(
                "job:report-progress" to named.with("progress" to obj("percentage" to 40)),
                "job:checkpoint" to named.with("completedUnits" to listOf("Person"), "unitCursors" to obj("Place" to cursor)),
                "job:settle" to named.with("outcome" to "completed", "result" to obj("found" to 9)),
            ),
            w.desk.said(),
        )
    }

    @Test
    fun aJobThatWasEndedSaysNothingMore() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        val job = marking(w.claims())
        finish(job)
        job.close()
        val calls = mapOf<String, suspend () -> Unit>(
            "job:report-progress" to { job.progress(JobProgress(percentage = 1.0)) },
            "job:checkpoint" to { job.checkpoint(JobCheckpoint(completedUnits = emptyList())) },
            "job:settle" to { job.fail("too late") },
        )
        for ((saying, call) in calls) {
            val refused = assertThrows<IllegalStateException> { call() }
            assertTrue(refused.message!!.contains("already settled: it cannot say $saying"), refused.message)
        }
        runCurrent()
        assertEquals(listOf("job:settle"), w.desk.said().map { it.first }, "one end, and none after it")
    }

    /** What a `yield` job makes its resource from stands beside the job in the claim's answer, and is held with its params. */
    @Test
    fun aYieldJobIsHeldWithTheContextThatCameBesideIt() = runTest(timeout = LIMIT) {
        val w = World(this)
        val context = gathered(obj("kind" to "annotation", "annotation" to annotation("ann-7"), "sourceResource" to DESCRIBED))
        w.desk.offerReply(obj("job" to running("job-1", "yield", params = GENERATION_PARAMS), "context" to context))
        val job = assertInstanceOf(HeldYieldJob::class.java, held(w.claims()))
        assertEquals(context, job.params.rest["context"])
        val makes = assertInstanceOf(GenerationJobParams::class.java, job.description)
        assertEquals(context, wireJson.encodeToJsonElement(GatheredContext.serializer(), makes.context))
        job.complete(YieldJobDone(truncated = false, citations = 2, citationsDropped = 1))
        assertEquals(obj("truncated" to false, "citations" to 2, "citationsDropped" to 1), w.desk.settled.single()["result"])
    }

    @Test
    fun aJobWhoseParamsAreNotItsJobTypesIsFailedAtOnceAndNeverHandedOut() = runTest(timeout = LIMIT) {
        val w = World(this)
        val context = gathered(obj("kind" to "resource", "resource" to DESCRIBED))
        w.desk.offerReply(obj("job" to running("job-1", "yield", params = GENERATION_PARAMS.without("title")), "context" to context))
        w.desk.offer(
            running("job-2", params = HIGHLIGHTING_PARAMS.with("density" to "many")),
            // The queue gives what it is made from, or it cannot be made.
            running("job-3", "yield", params = GENERATION_PARAMS),
            running("job-4"),
        )
        assertEquals(JobId("job-4"), held(w.claims()).jobId)
        assertEquals(4, w.desk.claimed.size, "it goes on claiming after each")
        fun failed(jobId: String, error: String) = obj("jobId" to jobId, "attempt" to 1, "outcome" to "failed", "error" to error, "failureClass" to "deterministic")
        assertEquals(
            listOf(
                failed("job-1", "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`"),
                failed("job-2", "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed"),
                failed("job-3", "the params of a `yield` job are not `YieldJobParams`'s: it has no `context`"),
            ),
            w.desk.settled,
        )
    }

    @Test
    fun eachCallOfAHeldJobSaysTheInstrumentItWasGivenAndTheJobKeepsNone() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"), running("job-2"), running("job-3"), running("job-4"), running("job-5"), running("job-6"))
        val claims = w.claims()
        val job = held(claims)
        job.progress(JobProgress(percentage = 40.0))
        job.checkpoint(JobCheckpoint(completedUnits = listOf("Person")))
        // One that names nothing is the gateway's to refuse, in its own words.
        for (used in listOf(EXTRACTOR, null, JsonArray(emptyList()))) job.commit(RESOURCE, batch("ann-1"), used?.let(::instrument))
        finish(job)
        marking(claims).complete(MarkJobDone(found = 0), instrument(MODEL))
        held(claims).fail("the PDF has no text", instrument = instrument(EXTRACTOR))
        held(claims).release(instrument = instrument(MODEL))
        // An end that is not the worker's code's to say carries none.
        held(claims).also { it.commit(RESOURCE, batch("ann-2"), instrument(MODEL)) }.close()
        held(claims).commit(RESOURCE, batch("ann-3"), instrument(MODEL))
        claims.stop()
        assertEquals(
            listOf(
                "job:report-progress" to null, "job:checkpoint" to null,
                "mark:commit" to EXTRACTOR, "mark:commit" to null, "mark:commit" to JsonArray(emptyList()), "job:settle" to null,
                "job:settle" to MODEL, "job:settle" to EXTRACTOR, "job:settle" to MODEL,
                "mark:commit" to MODEL, "job:settle" to null, "mark:commit" to MODEL, "job:settle" to null,
            ),
            w.desk.transport.emitted.filter { it.channel in A_JOBS_SENDING }.map { it.channel to it.payload["instrument"] },
        )
    }

    @Test
    fun aFailureAndAReleaseSayWhatWasReached() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"), running("job-2"))
        val claims = w.claims()
        held(claims).fail("the answer was withheld", JobFailure(completedUnits = listOf("Person"), failureClass = FailureClass.Withheld))
        held(claims).release(JobReached(completedUnits = listOf("Person")))
        assertEquals(
            listOf(
                obj("jobId" to "job-1", "attempt" to 1, "outcome" to "failed", "error" to "the answer was withheld", "failureClass" to "withheld", "completedUnits" to listOf("Person")),
                givenBack("job-2").with("completedUnits" to listOf("Person")),
            ),
            w.desk.settled,
        )
    }

    /** An error is cut by whole characters: here, each one is two of a string's units. */
    @Test
    fun anErrorLongerThanItsSchemaAllowsIsCutToItsLongest() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        val longest = 2_000
        held(w.claims()).fail("\uD83E\uDEB6".repeat(longest + 1))
        assertEquals("\uD83E\uDEB6".repeat(longest), w.desk.settled.single().getValue("error").jsonPrimitive.content)
    }

    /** Work that is done is not lost because nobody could write that it is. */
    @Test
    fun anEndIsSaidUntilItIsAnsweredAndTheJobIsHeldUntilThen() = runTest(timeout = LIMIT) {
        val w = World(this, listOf(Deliver, Deliver, DropReply))
        w.desk.offer(running("job-1"))
        w.desk.refuse("job:settle", NOBODY_CONNECTED)
        val claims = w.claims()
        val job = held(claims)
        val began = currentTime
        val ending = async { finish(job) }
        runCurrent()
        w.desk.announce(waiting("highlighting"))
        advanceTimeBy(Timings.JOB_CLAIM_TIMEOUT_MS)
        assertEquals(1, w.desk.claimed.size, "it holds the job still")
        assertNotNull(claims.vitals().activeJob)
        assertTrue(ending.await().accepted)
        assertEquals(Timings.JOB_CLAIM_TIMEOUT_MS + 2 * ASK_AGAIN, currentTime - began)
        assertEquals(3, w.desk.settled.size)
        assertEquals(1, w.desk.settled.toSet().size, "each says the same")
        runCurrent()
        assertEquals(2, w.desk.claimed.size)
    }

    /** An end the queue refuses as it was said is said once more as a failure with an error alone, and its call is told of the refusal. */
    @Test
    fun anEndTheQueueRefusesIsSaidOnceMoreAsAFailure() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        w.desk.refuse("job:settle", obj("message" to "no such category"))
        val job = marking(w.claims())
        assertEquals(BusRequestErrorCode.Rejected.code, failureOf { job.complete(MarkJobDone(found = 9), instrument(MODEL)) })
        assertEquals(obj("jobId" to "job-1", "attempt" to 1, "outcome" to "failed", "error" to "no such category"), w.desk.settled[1])
        runCurrent()
        assertEquals(2 to 2, w.desk.settled.size to w.desk.claimed.size, "the attempt is over")
    }

    /** A caller that no longer waits for the answer has ended its job all the same: the worker says it. */
    @Test
    fun anEndWhoseCallerWaitsNoLongerIsSaidAllTheSame() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        w.desk.refuse("job:settle", NOBODY_CONNECTED)
        val job = held(w.claims())
        assertNull(withTimeoutOrNull(5) { finish(job) }, "nobody has answered")
        advanceTimeBy(2 * ASK_AGAIN)
        assertEquals(listOf("completed", "completed"), w.desk.settled.map { it.getValue("outcome").jsonPrimitive.content })
        assertEquals(2, w.desk.claimed.size)
    }

    /** A job let go of is one nobody will end. It is failed, of no class, and the job's budget says whether it is tried again. */
    @Test
    fun aHeldJobClosedWithoutAnEndIsFailedAndTheWorkerClaimsAgain() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        held(w.claims()).use { }
        runCurrent()
        assertEquals(listOf(obj("jobId" to "job-1", "attempt" to 1, "outcome" to "failed", "error" to "The worker let go of the job without settling it")), w.desk.settled)
        assertEquals(2, w.desk.claimed.size)
    }

    // A stop that is asked for, and an attempt that is over (X1 to X4).

    @TestFactory
    fun theWorkIsSignalledWhenAStopIsAskedForOrItsAttemptIsOver(): List<DynamicTest> = mapOf(
        "a stop asked for" to obj("jobId" to "job-1", "job" to now(4, STOP_ASKED)),
        "another attempt" to obj("jobId" to "job-1", "job" to now(4, "attempt" to 2)),
        "a job that ended" to obj("jobId" to "job-1", "job" to ended(now(4), obj("outcome" to "failed", "error" to "it took too long"))),
        "a job the queue let go of" to obj("jobId" to "job-1"),
    ).map { (name, said) ->
        DynamicTest.dynamicTest(name) {
            runTest(timeout = LIMIT) {
                val w = World(this)
                w.desk.offer(running("job-1"))
                val job = held(w.claims())
                // Another job's stop, a report of its own, and a copy no later than one that was heard already.
                w.desk.announce(running("job-7", metadata = obj("revision" to 4)).with(STOP_ASKED))
                w.desk.announce(now(3, "progress" to obj("percentage" to 5)))
                w.desk.announce(now(3, STOP_ASKED))
                runCurrent()
                assertFalse(job.cancelled.value)
                w.desk.relay(said)
                runCurrent()
                assertTrue(job.cancelled.value)
                assertFalse(job.settled, "the end is the work's to say")
                val signals = backgroundScope.async { job.cancelled.toList() }
                runCurrent()
                job.release()
                assertEquals(listOf(true), signals.await(), "it ends with the attempt")
            }
        }
    }

    @Test
    fun aJobHandedOverWithAStopAskedForIsSignalledAsItIsHeld() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1").with(STOP_ASKED))
        assertTrue(held(w.claims()).cancelled.value)
    }

    /** The stream carries an announcement right behind the reply that hands the job over, before anybody has read the reply. */
    @Test
    fun whatIsAnnouncedOfAJobAsItIsHandedOverIsHeard() = runTest(timeout = LIMIT) {
        val w = World(this, listOf(DropReply))
        val reading = reading(w.claims())
        runCurrent()
        w.desk.answerFirstClaim(running("job-1"), null)
        w.desk.announce(now(4, STOP_ASKED))
        assertTrue(checkNotNull(reading.await()).cancelled.value)
    }

    /** A worker that may have missed an announcement asks how its job stands. */
    @Test
    fun aWorkerWhoseStreamOpensAgainAsksHowTheJobItHoldsStands() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        val job = held(w.claims())
        w.desk.transport.setState(ConnectionState.Reconnecting)
        runCurrent()
        w.desk.hold(now(4, STOP_ASKED).with("worker" to w.desk.claimed.single().getValue("worker")))
        w.desk.transport.setState(ConnectionState.Open)
        runCurrent()
        assertEquals(listOf(obj("jobId" to "job-1")), w.desk.sent("job:status-requested"))
        assertTrue(job.cancelled.value)
    }

    @Test
    fun aStatusThatWasNotAnsweredIsAskedForAgainAndAJobTheQueueDoesNotHaveIsOver() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        val job = held(w.claims())
        w.desk.refuse("job:status-requested", NOBODY_CONNECTED, obj("message" to "no such job", "code" to "not-found"))
        w.desk.relayRefused()
        runCurrent()
        assertFalse(job.cancelled.value)
        advanceTimeBy(ASK_AGAIN + 1)
        assertEquals(2, w.desk.sent("job:status-requested").size)
        assertTrue(job.cancelled.value)
    }

    // A worker that stops, and one another client is given (Q1 to Q4).

    @Test
    fun aWorkerThatStopsIsListedAsTakingNoneAndGivesBackTheJobItHolds() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"), running("job-2"))
        val claims = w.claims(HIGHLIGHTING)
        val job = held(claims)

        claims.stop()

        val listed = w.desk.listed[1]
        val taking = listOf(obj("accepts" to listOf(obj("jobType" to "mark", "params" to HIGHLIGHTING_PARAMS))))
        assertEquals(obj("client" to listed["client"], "number" to 2, "workers" to taking), listed, "it is listed without the id it claims by")
        assertEquals(listOf(givenBack("job-1")), w.desk.settled)
        assertNull(claims.next(), "the claiming has ended")
        // The work went on, and learns the job is no longer its to end.
        assertTrue(job.settled)
        assertTrue(assertThrows<IllegalStateException> { job.fail("too late") }.message!!.contains("already settled"))
        claims.stop()
        runCurrent()
        assertEquals(1 to 1, w.desk.settled.size to w.desk.claimed.size)
    }

    @Test
    fun claimsThatNeverBeganStopWithNothingSaid() = runTest(timeout = LIMIT) {
        val w = World(this)
        val claims = w.claims()
        claims.stop()
        assertNull(claims.next())
        assertEquals(emptyList<String>(), w.desk.order())
    }

    @Test
    fun aWorkerThatStopsWhileItClaimsGivesBackWhatItWasGiven() = runTest(timeout = LIMIT) {
        val w = World(this, listOf(Delay(50)))
        w.desk.offer(running("job-1"))
        val claims = w.claims()
        val reading = reading(claims)
        advanceTimeBy(10)
        claims.stop()
        assertNull(reading.await())
        advanceTimeBy(100)
        assertEquals(listOf(givenBack("job-1")), w.desk.settled)
    }

    /** The list shows the job as held, and is answered once it is over. */
    @Test
    fun aJobThatEndsAsItsWorkerStopsIsNotGivenBackAfterIt() = runTest(timeout = LIMIT) {
        val w = World(this, listOf(Deliver, Delay(50)))
        w.desk.offer(running("job-1"))
        val claims = w.claims()
        val job = held(claims)
        val stopping = async { claims.stop() }
        advanceTimeBy(10)
        assertTrue(job.release().accepted)
        stopping.await()
        advanceTimeBy(100)
        assertEquals(listOf(givenBack("job-1")), w.desk.settled)
    }

    /** An end that is being said is waited for: the job is not given back beside it. */
    @Test
    fun aStopWaitsForTheEndThatIsBeingSaid() = runTest(timeout = LIMIT) {
        val w = World(this, listOf(Deliver, Delay(50)))
        w.desk.offer(running("job-1"))
        val claims = w.claims()
        val job = marking(claims)
        val ending = async { job.complete(MarkJobDone(found = 9)) }
        runCurrent()
        claims.stop()
        assertTrue(ending.await().accepted)
        assertEquals(50, currentTime)
        assertEquals(listOf(obj("jobId" to "job-1", "attempt" to 1, "outcome" to "completed", "result" to obj("found" to 9))), w.desk.settled)
    }

    @Test
    fun aJobNobodyReadIsGivenBackWhenItsWorkerStops() = runTest(timeout = LIMIT) {
        val w = World(this, listOf(Delay(50)))
        w.desk.offer(running("job-1"))
        val claims = w.claims()
        assertNull(withTimeoutOrNull(10) { claims.next() })
        advanceTimeBy(100)
        claims.stop()
        assertEquals(listOf(givenBack("job-1")), w.desk.settled)
        assertNull(claims.next())
    }

    /** A stop is not held up by a queue nobody answers for. */
    @Test
    fun aStopWhoseListNobodyAnswersWaitsAsLongAsAClaimDoes() = runTest(timeout = LIMIT) {
        val w = World(this, listOf(Deliver, DropReply))
        w.desk.offer(running("job-1"))
        val claims = w.claims(options = ClaimOptions(jobClaimTimeoutMs = 500))
        held(claims)
        claims.stop()
        assertEquals(500, currentTime)
        assertNull(claims.next())
    }

    /** The job in hand is its worker's, and not its client's. */
    @Test
    fun anEndAClosedClientCouldNotSayIsSaidByTheNextTheWorkerIsGivenTo() = runTest(timeout = LIMIT) {
        val first = World(this)
        first.desk.offer(running("job-1"))
        first.desk.refuse("job:settle", NOBODY_CONNECTED)
        val worker = Worker(EVERYTHING)
        val claims = first.client.job.claim(worker)
        val job = marking(claims)
        val ending = async { failureOf { job.complete(MarkJobDone(found = 9)) } }
        runCurrent()

        first.client.close()

        assertEquals(BusRequestErrorCode.Closed.code, ending.await())
        assertNull(claims.next())

        val second = World(this)
        second.desk.hold(running("job-1").with("worker" to worker.id.value))
        second.desk.offer(running("job-2"))
        assertEquals(JobId("job-2"), held(second.client.job.claim(worker)).jobId)
        assertEquals(listOf("job:register-workers", "job:settle", "job:claim"), second.desk.order())
        assertEquals(obj("found" to 9), second.desk.settled.single()["result"])
    }

    @Test
    fun aWorkerGivenToAnotherClientBringsTheJobItHoldsAndItsFirstClaimsEnd() = runTest(timeout = LIMIT) {
        val first = World(this)
        first.desk.offer(running("job-1"))
        val worker = Worker(EVERYTHING)
        val claims = first.client.job.claim(worker)
        val job = held(claims)

        val second = World(this)
        second.desk.hold(running("job-1").with("worker" to worker.id.value))
        val reading = reading(second.client.job.claim(worker))
        assertNull(claims.next())
        runCurrent()
        assertEquals(emptyList<JsonObject>(), second.desk.claimed, "no claim while holding a job")
        assertEquals(listOf(obj("jobId" to "job-1")), second.desk.sent("job:status-requested"), "what the first client missed of it is not known")

        assertTrue(finish(job).accepted)
        runCurrent()
        assertEquals(0 to 1, first.desk.settled.size to second.desk.settled.size, "its end is said by the client that has the worker")
        assertEquals(1, second.desk.claimed.size)
        assertFalse(reading.isCompleted)
    }

    @Test
    fun aJobOfAWorkerNoClientHasSaysOnlyHowItEnded() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        val job = held(w.claims())
        w.client.close()
        runCurrent()
        assertEquals(BusRequestErrorCode.Closed.code, failureOf { job.progress(JobProgress(percentage = 1.0)) })
        assertEquals(BusRequestErrorCode.Closed.code, failureOf { job.commit(RESOURCE, batch("ann-1")) })
        assertEquals(BusRequestErrorCode.Closed.code, failureOf { finish(job) })
        assertTrue(job.settled, "the end is the worker's to say at its next client")
    }

    // Commits (A1, A4, A5), and what ends one that waits (L9).

    /**
     * A worker holding `job-1`, whose commits wait `QUICK` for each answer, and
     * `AGAIN` after any failure but a timeout. Its claim is answered, `replies`
     * says what becomes of the reply to each request after it, and every later
     * reply comes.
     */
    private suspend fun TestScope.committing(vararg replies: FaultAction, test: suspend (World, Claims, HeldJob) -> Unit) {
        val w = World(this, listOf<FaultAction>(Deliver) + replies)
        w.desk.offer(running("job-1"))
        val claims = w.claims(options = QUICK_COMMITS)
        test(w, claims, held(claims))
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
            val commit = async { job.commit(ResourceId("res-new"), batch("ann-1", "ann-2")) }
            advanceTimeBy(AGAIN)
            assertEquals(listOf(obj("jobId" to "job-1", "attempt" to 1, "resourceId" to "res-new", "annotations" to listOf(annotation("ann-1"), annotation("ann-2")))), w.desk.sent("mark:commit"))
            assertFalse(commit.isCompleted, "the record has not answered")
            runCurrent()
            assertTrue(commit.isCompleted)
            commit.await()
            assertEquals(1, w.commits().size)
            assertEquals(emptyList<Pair<String, JsonObject>>(), w.desk.said(), "a commit says nothing of the job's own")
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
            w.desk.refuse("mark:commit", obj("message" to "the record could not append"))
            val began = currentTime
            val refused = assertThrows<BusRequestError> { job.commit(RESOURCE, batch("ann-1")) }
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
            job.commit(RESOURCE, batch("ann-1", "ann-2"), instrument(MODEL))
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
            assertEquals(BusRequestErrorCode.Timeout.code, failureOf { job.commit(RESOURCE, batch("ann-1")) })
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
                assertEquals(outcome, failureOf { job.commit(RESOURCE, batch("ann-1")) }, "$unread unread")
                assertEquals(AGAIN, currentTime - began, "$unread unread")
                assertEquals(2, w.commits().size, "$unread unread")
            }
        }
    }

    @Test
    fun aSecondAnswerThatCannotBeReadFailsTheCommitWhateverCameBetween() = runTest(timeout = LIMIT) {
        committing { w, _, job ->
            w.desk.refuse("mark:commit", null, NOBODY_CONNECTED)
            w.desk.transport.queueReply("mark:commit", listOf(null, null))
            assertEquals(TransportErrorCode.Error.code, failureOf { job.commit(RESOURCE, batch("ann-1")) })
            assertEquals(3, w.commits().size)
        }
    }

    @TestFactory
    fun aCommitIsSentAgainAfterAFailureTheFollowRuleNamesAndOnceAfterAnErrorAndAfterNoOther(): List<DynamicTest> {
        val answered = CommandErrorCode.entries.map { met(it.value, busRequestCodeOf(it)) { desk -> desk.refuse("mark:commit", obj("message" to "refused", "code" to it.value)) } }
        val unrecognized = listOf(
            met("a code from a later peer", UNRECOGNIZED_FAILURE) { desk -> desk.refuse("mark:commit", obj("message" to "refused", "code" to "not-a-code-yet")) },
            met("no code", UNRECOGNIZED_FAILURE) { desk -> desk.refuse("mark:commit", obj("message" to "refused")) },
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
                val failed = failureOf { job.commit(RESOURCE, batch("ann-1")) }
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
            repeat(20) { w.desk.refuse("mark:commit", NOBODY_CONNECTED) }
            val began = currentTime
            assertEquals(BusRequestErrorCode.PeerUnavailable.code, failureOf { job.commit(RESOURCE, batch("ann-1")) })
            // Sent every 50 of its 400 ms from its call: the ninth would begin at its end.
            assertEquals(8, w.commits().size)
            assertEquals(2 * QUICK - AGAIN, currentTime - began, "it does not wait for its end")
        }
    }

    @Test
    fun aSendingIsGivenOnlyWhatIsLeftOfItsCommitsTimeAndOneNobodyAnswersInThatIsTheLast() = runTest(timeout = LIMIT) {
        committing(*Array<FaultAction>(5) { Deliver }, DropReply) { w, _, job ->
            repeat(5) { w.desk.refuse("mark:commit", NOBODY_CONNECTED) }
            val began = currentTime
            assertEquals(BusRequestErrorCode.Timeout.code, failureOf { job.commit(RESOURCE, batch("ann-1")) })
            // The sixth is sent at 250 of its 400 ms.
            assertEquals(6, w.commits().size)
            assertEquals(2 * QUICK, currentTime - began)
        }
    }

    @Test
    fun aWaitThatRunsPastItsCommitsTimeIsFollowedByNoSending() = runTest(timeout = LIMIT) {
        // It moves when the test moves it: past the commit's end in one step, as on a machine that slept through the wait.
        val time = TestTimeSource()
        val w = World(this, time = time)
        w.desk.offer(running("job-1"))
        w.desk.refuse("mark:commit", NOBODY_CONNECTED)
        val job = held(w.claims(options = QUICK_COMMITS))
        val commit = async { failureOf { job.commit(RESOURCE, batch("ann-1")) } }
        runCurrent()
        time += (2 * QUICK).milliseconds
        assertEquals(BusRequestErrorCode.PeerUnavailable.code, commit.await(), "it fails as its last sending did")
        assertEquals(1, w.commits().size)
    }

    @Test
    fun aCommitsWaitsAreTheTimingTablesWhenItsClaimStatesNone() = runTest(timeout = LIMIT) {
        val w = World(this, listOf(Deliver, DropReply))
        w.desk.offer(running("job-1"))
        w.desk.refuse("mark:commit", null, NOBODY_CONNECTED)
        val job = held(w.claims())
        val began = currentTime
        job.commit(RESOURCE, batch("ann-1"))
        assertEquals(Timings.MARK_COMMIT_TIMEOUT_MS + Timings.MARK_COMMIT_AGAIN_MS, currentTime - began)
        assertEquals(3, w.commits().size)
    }

    @TestFactory
    fun whatEndsAnAttemptDoesNotWaitForItsCommitWhichFailsAsClosedAndIsNotSentAgain(): List<DynamicTest> = ENDINGS.flatMap { ending ->
        listOf("waits for an answer" to DropReply, "waits between two sendings" to Deliver).map { (waiting, reply) ->
            DynamicTest.dynamicTest("${ending.name} while a commit $waiting") {
                runTest(timeout = LIMIT) {
                    committing(reply) { w, claims, job ->
                        if (reply == Deliver) w.desk.refuse("mark:commit", NOBODY_CONNECTED)
                        val commit = async { failureOf { job.commit(RESOURCE, batch("ann-1")) } }
                        advanceTimeBy(AGAIN / 2)
                        assertEquals(1, w.commits().size)
                        assertEquals(if (reply == Deliver) 0 else 1, w.desk.transport.pendingReplies.size, "the commit $waiting")
                        assertFalse(commit.isCompleted)
                        val settled = currentTime
                        ending.end(claims, job)
                        runCurrent()
                        assertEquals(1, w.desk.settled.size)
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
    fun aStopAskedOfTheJobEndsNoCommit() = runTest(timeout = LIMIT) {
        committing(DropReply) { w, _, job ->
            val commit = async { job.commit(RESOURCE, batch("ann-1")) }
            advanceTimeBy(AGAIN)
            w.desk.announce(now(4, STOP_ASKED))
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
                if (reply == Deliver) w.desk.refuse("mark:commit", NOBODY_CONNECTED)
                // A timeout answers null for its own cancellation, and throws whatever else came.
                assertNull(withTimeoutOrNull(AGAIN / 2) { job.commit(RESOURCE, batch("ann-1")) })
                assertEquals(emptyList<String>(), w.desk.transport.pendingReplies)
                advanceTimeBy(3 * QUICK)
                runCurrent()
                assertEquals(1, w.commits().size)
                assertEquals(emptyList<Pair<String, JsonObject>>(), w.desk.said(), "the job is still held")
                job.commit(RESOURCE, batch("ann-2"))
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
                        job.commit(RESOURCE, batch("ann-1"))
                    } catch (thrown: Throwable) {
                        ended = thrown
                        throw thrown
                    }
                }
                runCurrent()
                // Undispatched: the attempt is ended as this begins, before anything is answered.
                fun settling() = launch(start = CoroutineStart.UNDISPATCHED) { job.fail("the model timed out") }
                if (settledFirst) settling()
                commit.cancel(CancellationException("the caller is done"))
                if (!settledFirst) settling()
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
                call(job, batch("ann-1", "ann-2").toMutableList(), instrument(MODEL).toMutableList())
                val batch = obj("jobId" to "job-1", "attempt" to 1, "resourceId" to "res-1", "annotations" to listOf(annotation("ann-1"), annotation("ann-2")), "instrument" to MODEL)
                assertEquals(listOf(batch, batch), w.desk.sent("mark:commit"))
            }
        }
    }

    @Test
    fun aCommitOnAStreamThatDoesNotNameItsRepliesFailsAndNothingIsSent() = runTest(timeout = LIMIT) {
        // A worker that never commits names nothing more than its claims read.
        val w = World(this, channels = JOB_CLAIM_CHANNELS)
        w.desk.offer(running("job-1"))
        val job = held(w.claims())
        assertEquals(BusRequestErrorCode.Unsubscribed.code, failureOf { job.commit(RESOURCE, batch("ann-1")) })
        assertEquals(emptyList<Frame>(), w.commits())
    }

    @Test
    fun aSettledJobCommitsNothing() = runTest(timeout = LIMIT) {
        committing { w, _, job ->
            finish(job)
            for (batch in listOf(batch("ann-9"), emptyList())) {
                val refused = assertThrows<IllegalStateException> { job.commit(RESOURCE, batch) }
                assertTrue(refused.message!!.contains("already settled: it cannot say mark:commit"), refused.message)
            }
            assertEquals(emptyList<Frame>(), w.commits())
        }
    }

    // Vitals and the stall rule (V1, V2).

    @Test
    fun vitalsSayWhatTheWorkerHeardHoldsAndHasDone() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        val claims = w.claims()
        assertEquals(WorkerVitals(null, null, null, null, null, 0), claims.vitals())

        val job = held(claims)
        val holding = claims.vitals()
        val claimedAt = checkNotNull(holding.lastClaimAt)
        assertEquals(WorkerVitals(null, claimedAt, null, claimedAt, WorkerActiveJob(jobId = JobId("job-1"), type = JobType.Mark, since = claimedAt), 0), holding)

        // Every announcement of a job that waits is stamped, and no other is.
        w.desk.announce(now(3))
        runCurrent()
        assertNull(claims.vitals().lastQueuedEventAt)
        w.desk.announce(waiting("highlighting"))
        runCurrent()
        assertNotNull(claims.vitals().lastQueuedEventAt)

        finish(job)
        val done = claims.vitals()
        assertEquals(null to 1L, done.activeJob to done.jobsCompleted)
        assertNotNull(done.lastFinishedAt)

        // A failure stamps the finish and counts no completion.
        w.desk.offer(running("job-2"))
        held(claims).fail("kaboom")
        assertEquals(1L, claims.vitals().jobsCompleted)
    }

    @TestFactory
    fun aHeldJobIsStalledWhenItShowsNoActivityAndNotWhileItShowsSome(): List<DynamicTest> = mapOf<String, suspend (HeldJob) -> Unit>(
        "reports" to { it.progress(JobProgress(percentage = 1.0)) },
        "checkpoints" to { it.checkpoint(JobCheckpoint(completedUnits = emptyList())) },
        "commits" to { it.commit(RESOURCE, batch("ann-1")) },
    ).map { (activity, show) ->
        DynamicTest.dynamicTest("one that $activity") {
            runTest(timeout = LIMIT) {
                val w = World(this)
                w.desk.offer(running("job-1"), running("job-2"))
                val claims = w.claims(options = QUICK_STALLS)
                val stalls = gatheredFrom(claims.stalled())
                val job = held(claims)
                repeat(10) {
                    advanceTimeBy(100)
                    show(job)
                }
                finish(job)
                assertEquals(emptyList<HeldJobStall>(), stalls, "however long it runs")
                held(claims)
                // Silent past the threshold at several looks, and said once.
                advanceTimeBy(2 * PAST_THE_STALL)
                val stall = stalls.single()
                assertEquals(Triple(JobId("job-2"), JobType.Mark, 400L), Triple(stall.jobId, stall.jobType, stall.thresholdMs))
                assertTrue(stall.silentForMs > 400, "silent for ${stall.silentForMs}")
            }
        }
    }

    @Test
    fun aJobWhoseEndWaitsForItsAnswerAndAnIdleWorkerAreNeverStalled() = runTest(timeout = LIMIT) {
        val w = World(this, listOf(Deliver, DropReply))
        w.desk.offer(running("job-1"))
        val claims = w.claims(options = QUICK_STALLS)
        val stalls = gatheredFrom(claims.stalled())
        finish(held(claims))
        assertTrue(currentTime > Timings.JOB_CLAIM_TIMEOUT_MS)
        advanceTimeBy(5_000)
        assertEquals(emptyList<HeldJobStall>(), stalls)
    }

    @Test
    fun aFirstReaderOfStallsHearsTheLatestBeforeItAndALaterOneOnlyWhatFollows() = runTest(timeout = LIMIT) {
        val w = World(this)
        val beyond = 5
        val jobs = List(Timings.ERRORS_KEPT_FOR_FIRST_READER_COUNT.toInt() + beyond + 1) { "job-$it" }
        jobs.forEach { w.desk.offer(running(it)) }
        val claims = w.claims(options = QUICK_STALLS)

        suspend fun holdSilent() {
            val job = held(claims)
            advanceTimeBy(PAST_THE_STALL)
            finish(job)
        }
        // Each is stalled while nobody reads the stalls.
        repeat(jobs.size - 1) { holdSilent() }
        val first = backgroundScope.async(start = CoroutineStart.UNDISPATCHED) { claims.stalled().toList() }
        val later = backgroundScope.async(start = CoroutineStart.UNDISPATCHED) { claims.stalled().toList() }
        holdSilent()
        claims.stop()
        assertEquals(jobs.drop(beyond), first.await().map { it.jobId.value })
        assertEquals(listOf(jobs.last()), later.await().map { it.jobId.value })
        assertEquals(emptyList<HeldJobStall>(), claims.stalled().toList(), "a reader after the end hears nothing")
    }

    @Test
    fun whatIsKeptForAFirstReaderIsDroppedWhenTheStreamEnds() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        val claims = w.claims(options = QUICK_STALLS)
        val job = held(claims)
        advanceTimeBy(PAST_THE_STALL)
        // The end claims, and the claim is refused: a stall and a refusal, kept for a first reader.
        w.desk.refuse("job:claim", obj("message" to "the queue could not be read"))
        finish(job)
        val reading = reading(claims)
        runCurrent()
        w.desk.transport.close()
        assertNull(reading.await(), "the claims end with the stream")
        assertEquals(emptyList<ClaimRefusal>(), claims.refused().toList())
        assertEquals(emptyList<HeldJobStall>(), claims.stalled().toList())
    }

    // Each job has a trace of its own (T1).

    @Test
    fun aClaimIsMadeInNoTraceWhateverSpanItIsReadInAndTheJobBeforeItWasEndedIn() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"), running("job-2"), running("job-3"))
        val claims = w.claims()
        val first = withContext(inSpan('9')) { held(claims) }
        withContext(inTheJobsSpan(first)) { finish(first) }
        val second = held(claims)
        withContext(inSpan('8')) { second.fail("kaboom") }
        val third = held(claims)
        withContext(inSpan('9')) { third.release() }
        runCurrent()
        w.desk.announce(waiting("highlighting"))
        runCurrent()
        assertEquals(List(5) { null }, w.madeIn("job:claim"), "the one an announcement woke among them")
        assertEquals(listOf<String?>(null), w.madeIn("job:register-workers"))
        // No OpenTelemetry is installed, so each reply arrived in no trace: the job has one of its own, unsampled.
        val traces = listOf(first, second, third).map { it.trace.traceparent }
        for (trace in traces) assertTrue(Regex("00-[0-9a-f]{32}-[0-9a-f]{16}-00").matches(trace), trace)
        val own = listOf(first, second, third).map { traceIdOf(it.trace) }
        assertEquals(3, (own - listOf('8', '9').map { it.toString().repeat(32) }.toSet()).toSet().size, "each job's own: $own")
        assertEquals(own, w.madeIn("job:settle"), "and each is ended in it")
    }

    @Test
    fun aJobStatesTheTraceItsReplyArrivedInAndIsGivenBackInItNotInTheStoppers() = runTest(timeout = LIMIT) {
        // The claim's own answer is lost on the wire, and the test answers it by hand.
        val w = World(this, listOf(DropReply))
        val claims = w.claims()
        val reading = reading(claims)
        runCurrent()
        val arrivedIn = REPLY_TRACE.copy(tracestate = "vendor=value")
        w.desk.answerFirstClaim(running("job-1"), arrivedIn)
        assertEquals(arrivedIn, reading.await()?.trace)
        withContext(inSpan('9')) { claims.stop() }
        assertEquals(listOf<String?>(REPLYS), w.madeIn("job:settle"))
        assertEquals(listOf<String?>(null, null), w.madeIn("job:register-workers"))
    }

    @Test
    fun aJobWhoseParamsAreNotItsJobTypesIsFailedInTheTraceItsReplyArrivedInOrInOneOfItsOwn() = runTest(timeout = LIMIT) {
        val w = World(this, listOf(DropReply))
        val reading = reading(w.claims())
        runCurrent()
        val wrong = HIGHLIGHTING_PARAMS.with("density" to "many")
        w.desk.offer(running("job-2", params = wrong), running("job-3"))
        w.desk.answerFirstClaim(running("job-1", params = wrong), REPLY_TRACE)
        val job = checkNotNull(reading.await())
        assertEquals(JobId("job-3"), job.jobId)
        val (first, second) = w.madeIn("job:settle")
        assertEquals(REPLYS, first)
        assertNotNull(second)
        assertEquals(3, setOf(first, second, traceIdOf(job.trace)).size, "three jobs, three traces")
        assertEquals(List(3) { null }, w.madeIn("job:claim"))
    }

    @Test
    fun aJobClosedWithoutAnEndIsFailedInItsOwnTrace() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        val job = held(w.claims())
        withContext(inSpan('9')) { job.close() }
        runCurrent()
        assertEquals(listOf<String?>(traceIdOf(job.trace)), w.madeIn("job:settle"))
    }

    @TestFactory
    fun whateverTraceItsCallerIsInAJobSendsInItsOwn(): List<DynamicTest> = mapOf<String, (HeldJob) -> CoroutineContext>(
        "none" to { EmptyCoroutineContext },
        "another's" to { inSpan('9') },
        "the job's, in a span of its own" to ::inTheJobsSpan,
    ).map { (name, code) ->
        DynamicTest.dynamicTest("from code in $name") {
            runTest(timeout = LIMIT) {
                val w = World(this)
                w.desk.offer(running("job-1"))
                val job = held(w.claims())
                withContext(code(job)) { sendEverything(job) }
                for (channel in A_JOBS_SENDING) {
                    assertEquals(listOf<String?>(traceIdOf(job.trace)), w.madeIn(channel), channel)
                    if (name.startsWith("the job's")) {
                        // The span stays the parent of what the job sends: the worker's own spans for the job still nest.
                        assertEquals("00-${traceIdOf(job.trace)}-$WORKERS_SPAN-01", w.desk.requested(channel).single().trace?.traceparent, channel)
                    }
                }
            }
        }
    }

    @Test
    fun aCommitSentAgainIsSentInTheJobsTraceEachTime() = runTest(timeout = LIMIT) {
        // Sent again at once, its first answer lost, and again after a wait, its second a refusal.
        committing(DropReply) { w, _, job ->
            w.desk.refuse("mark:commit", null, NOBODY_CONNECTED)
            withContext(inSpan('9')) { job.commit(RESOURCE, batch("ann-1")) }
            assertEquals(List(3) { traceIdOf(job.trace) }, w.madeIn("mark:commit"))
        }
    }

    /** What the SDK asks of the job itself is sent in the job's trace too. */
    @Test
    fun theQuestionHowAHeldJobStandsIsAskedInTheJobsTrace() = runTest(timeout = LIMIT) {
        val w = World(this)
        w.desk.offer(running("job-1"))
        val job = held(w.claims())
        w.desk.relayRefused()
        runCurrent()
        assertEquals(listOf<String?>(traceIdOf(job.trace)), w.madeIn("job:status-requested"))
    }

    @Test
    fun aJobWhoseReplyCameInNoTraceIsInItsArrivalsTraceWhenTheTracerRecordsItAndWhatIsDoneForItIsRecorded() = runTest(timeout = LIMIT) {
        // A deployment's sampler, which samples a root and follows a parent: the job's spans are recorded only if its trace is sampled.
        val kept = installed(Sampler.parentBased(Sampler.alwaysOn()))
        try {
            val w = World(this)
            w.desk.offer(running("job-1"))
            val job = held(w.claims())
            // What a worker does for the job, in the trace the job states.
            continuing(job.trace) { GlobalOpenTelemetry.getTracer("test").spanBuilder("the worker's").startSpan().end() }
            val arrival = kept.spans.filter { it.name == "bus.recv:job:claimed" }.also { assertEquals(1, it.size, "arrivals ${kept.spans}") }.single()
            assertFalse(arrival.parentSpanContext.isValid, "a reply that arrived in no trace continues another")
            assertTrue(arrival.spanContext.isSampled)
            assertEquals("00-${arrival.traceId}-${arrival.spanId}-${arrival.spanContext.traceFlags.asHex()}", job.trace.traceparent)
            val worked = kept.spans.single { it.name == "the worker's" }
            assertEquals(arrival.traceId to arrival.spanId, worked.parentSpanContext.traceId to worked.parentSpanContext.spanId, "what was done for the job is in its arrival's trace")
            assertEquals(emptyList<SpanData>(), kept.spans.filterNot { it.name.startsWith("bus.recv:") || it.name == "the worker's" }, "no span is begun for the job")
        } finally {
            GlobalOpenTelemetry.resetForTest()
        }
    }

    @Test
    fun aJobWhoseArrivalTheSamplerDroppedStatesAFreshUnsampledTrace() = runTest(timeout = LIMIT) {
        val kept = installed(Sampler.alwaysOff())
        try {
            val w = World(this)
            w.desk.offer(running("job-1"))
            val job = held(w.claims())
            assertEquals(emptyList<SpanData>(), kept.spans)
            assertTrue(Regex("00-[0-9a-f]{32}-[0-9a-f]{16}-00").matches(job.trace.traceparent), job.trace.traceparent)
        } finally {
            GlobalOpenTelemetry.resetForTest()
        }
    }

    // The worker suite's own cases.

    /**
     * The cases of the worker suite whose worker does a job of each kind to its
     * end: a `mark` job, and a `yield` job of a resource and of a text. Each is
     * read here and run as its worker driver runs it, over a desk that keeps
     * the answers: a held job is described by its params as its verb's schema
     * reads them, and says on the wire what the case states.
     */
    @TestFactory
    fun aJobOfEachKindIsDescribedAndDoneAsItsCaseStates(): List<DynamicTest> = mapOf(
        "lifecycle" to HighlightingJobParams::class.java,
        "resource-job" to GenerationJobParams::class.java,
        "text-job" to AnchoredTextJobParams::class.java,
    ).map { (name, kind) -> DynamicTest.dynamicTest(name) { runTest(timeout = LIMIT) { assertInstanceOf(kind, doneAsItsCaseStates(name)) } } }

    /** The description of the job of the case `name`, once it is done as the case has it. */
    private suspend fun TestScope.doneAsItsCaseStates(name: String): Any {
        val case = ProtocolData.workerSuite(PROTOCOL).single { it.name == name }
        // What the suite binds before a case begins, and the worker's id.
        val names = BOUND + ("worker" to JsonPrimitive("a worker"))
        fun read(stated: JsonElement?): JsonObject = checkNotNull(resolved(checkNotNull(stated), names)) { "$name states what only a run tells: $stated" }.jsonObject
        val w = World(this)
        lateinit var claims: Claims
        lateinit var job: HeldJob
        val expected = mutableListOf<Pair<String, JsonObject>>()
        for (step in case.json.jsonObject.getValue("steps").jsonArray.map { it.jsonObject }) {
            val with = step["with"] as? JsonObject
            when ((step["driver"] as? JsonPrimitive)?.content) {
                "claim" -> claims = w.claims(wireJson.decodeFromJsonElement(ListSerializer(serializer<JobFilter>()), checkNotNull(with).getValue("accepts")))
                "progress" -> job.progress(wireJson.decodeFromJsonElement(JobProgress.serializer(), read(with)))
                "checkpoint" -> job.checkpoint(wireJson.decodeFromJsonElement(JobCheckpoint.serializer(), read(with)))
                "complete" -> assertTrue(completed(job, checkNotNull(with)).accepted)
                "fail" -> {
                    val failure = checkNotNull(with)["failureClass"]?.let { JobFailure(failureClass = wireJson.decodeFromJsonElement(FailureClass.serializer(), it)) }
                    assertTrue(job.fail(with.getValue("error").jsonPrimitive.content, failure).accepted)
                }
            }
            if ((step["backend"] as? JsonPrimitive)?.content == "emit" && checkNotNull(with)["channel"] == JsonPrimitive("job:claimed")) {
                w.desk.offerReply(read(with.getValue("payload").jsonObject["response"]))
                job = held(claims)
            }
            (step["claimed"] as? JsonObject)?.let { assertEquals(read(it["description"]), described(job)) }
            // What the job says is its payload: the body's other members are bound as the wire carries them, which no job decides.
            val body = step["body"] as? JsonObject
            val channel = (body?.get("channel") as? JsonPrimitive)?.takeIf { it.isString }?.content
            if (channel in A_JOBS_SENDING) expected += checkNotNull(channel) to read(body["payload"])
        }
        assertTrue(expected.size > 1, "$name says how its job goes and ends")
        assertEquals(expected, w.desk.said())
        claims.stop()
        return when (val done = job) {
            is HeldMarkJob -> done.description
            is HeldYieldJob -> done.description
        }
    }

    private fun described(job: HeldJob): JsonElement = when (job) {
        is HeldMarkJob -> wireJson.encodeToJsonElement(MarkJobParams.serializer(), job.description)
        is HeldYieldJob -> wireJson.encodeToJsonElement(YieldJobParams.serializer(), job.description)
    }

    private suspend fun completed(job: HeldJob, with: JsonObject): JobReply {
        val used = with["instrument"]?.jsonArray?.let(::instrument)
        val result = with.getValue("result")
        return when (job) {
            is HeldMarkJob -> job.complete(wireJson.decodeFromJsonElement(MarkJobResult.serializer(), result), used)
            is HeldYieldJob -> job.complete(wireJson.decodeFromJsonElement(YieldJobResult.serializer(), result), used)
        }
    }
}
