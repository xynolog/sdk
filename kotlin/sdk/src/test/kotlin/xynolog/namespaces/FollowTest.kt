@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.namespaces

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.job
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestCoroutineScheduler
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertFalse
import org.junit.jupiter.api.Assertions.assertInstanceOf
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.ClientTiming
import xynolog.Delegation
import xynolog.Recording
import xynolog.Running
import xynolog.Timings
import xynolog.XynologClient
import xynolog.codeOf
import xynolog.errors.BusRequestError
import xynolog.errors.JobError
import xynolog.errors.TransportError
import xynolog.errors.XynologError
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.UserId
import xynolog.kind
import xynolog.transport.Broadcast
import xynolog.transport.Carried
import xynolog.transport.Events
import xynolog.transport.Frame
import xynolog.transport.FrameSink
import xynolog.transport.PendingReply
import xynolog.transport.Refused
import xynolog.transport.ReplyRouter
import xynolog.transport.ResourceHold
import xynolog.transport.Transport
import xynolog.transport.Variable
import xynolog.transport.Watched
import xynolog.types.AnchoredTextJobParams
import xynolog.types.CommentingJobParams
import xynolog.types.ConnectionState
import xynolog.types.DerivedTextMediaType
import xynolog.types.FailureClass
import xynolog.types.FrameRefusal
import xynolog.types.FrameRefusalReason
import xynolog.types.GenerationJobParams
import xynolog.types.HighlightingJobParams
import xynolog.types.JobCompleteCommand
import xynolog.types.JobDeclined
import xynolog.types.JobEvent
import xynolog.types.JobEventKind
import xynolog.types.JobFailCommand
import xynolog.types.JobProgress
import xynolog.types.JobType
import xynolog.types.MarkJobCompleteCommand
import xynolog.types.MarkJobDone
import xynolog.types.YieldJobCompleteCommand
import xynolog.types.YieldJobDone
import xynolog.types.YieldJobResult
import xynolog.types.wireJson
import java.util.concurrent.CompletableFuture
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.coroutines.CoroutineContext

private fun json(text: String): JsonObject = Json.parseToJsonElement(text).jsonObject

private val RESOURCE = ResourceId("res-1")

private val CONTEXT = json(
    """{"focus":{"kind":"resource","resource":{"@context":"https://schema.org","@id":"res-1","name":"A resource","representations":[]}},"graph":{"nodes":[],"edges":[]},"metadata":{}}""",
)

private val GENERATED = json("""{"resourceId":"res-summary","resourceName":"A summary","truncated":false,"citations":0,"citationsDropped":0}""")

/** What reached the queue: on which channel, with what, and when, in milliseconds of the test's clock. */
private data class Asked(val channel: String, val payload: JsonObject, val correlationId: String?, val atMs: Long)

/**
 * A knowledge base's queue as a follower meets it. It answers a job's
 * creation with the job ids it is given, one each, and with nothing once they
 * are spent; and a status request with the statuses it is given, one each,
 * and with a refusal once they are spent, under `statusRefusal`, the wire's
 * code, or under none when it is null, or never while `isMute`. It keeps what
 * was asked of it, and when, by `scheduler`'s clock.
 */
private class Queue(createdIds: List<String>, private val scheduler: TestCoroutineScheduler) : Transport {
    private val log = MutableStateFlow<List<Asked>>(emptyList())
    val asked: List<Asked> get() = log.value
    private val created = ArrayDeque(createdIds)
    private val statuses = ArrayDeque<JsonObject>()
    var refusesCreation = false

    /** The wire's code a status request is refused under once the statuses are spent: by default one the follow rule asks again at. */
    var statusRefusal: String? = "peer-unavailable"

    /** Whether a status request goes unanswered. */
    var isMute = false
    private val router = ReplyRouter(Dispatchers.Unconfined)
    private val now = Variable(ConnectionState.Open)

    /** The requests whose replies are still awaited. */
    val awaited: List<String> get() = router.awaited()

    fun become(state: ConnectionState): Unit = now.set(state)

    /** The stream drops and is open again, with nothing run between. */
    fun reopen() {
        become(ConnectionState.Reconnecting)
        become(ConnectionState.Open)
    }

    fun statuses(vararg answers: JsonObject) = synchronized(statuses) { statuses.addAll(answers) }

    fun asked(channel: String): List<Asked> = asked.filter { it.channel == channel }

    /** Wait until it has been asked on `channel` `times` times: the test's clock moves only as far as that. */
    suspend fun until(channel: String, times: Int = 1) {
        withTimeout(5_000) { log.first { kept -> kept.count { it.channel == channel } >= times } }
    }

    fun reply(channel: String, payload: JsonObject, correlationId: String?) = router.route(Frame(channel, payload, correlationId))

    override val baseUrl: String = "http://kb.test"
    override val state: Watched<ConnectionState> = now.reading()

    override suspend fun emit(channel: String, payload: JsonObject, scope: ResourceId?, correlationId: String?): Long? {
        log.update { it + Asked(channel, payload, correlationId, scheduler.currentTime) }
        when (channel) {
            "job:create" -> when {
                refusesCreation -> reply("job:create-failed", json("""{"message":"the queue is full"}"""), correlationId)
                else -> synchronized(created) { created.removeFirstOrNull() }?.let { reply("job:created", json("""{"response":{"jobId":"$it"}}"""), correlationId) }
            }
            "job:status-requested" -> if (!isMute) {
                val status = synchronized(statuses) { statuses.removeFirstOrNull() }
                if (status != null) {
                    reply("job:status-result", JsonObject(mapOf("response" to status)), correlationId)
                } else {
                    val code = statusRefusal?.let { mapOf("code" to JsonPrimitive(it)) }.orEmpty()
                    reply("job:status-failed", JsonObject(mapOf("message" to JsonPrimitive("no status")) + code), correlationId)
                }
            }
        }
        return 1
    }

    override fun emitFuture(channel: String, payload: JsonObject, scope: ResourceId?, correlationId: String?): CompletableFuture<Long?> =
        throw UnsupportedOperationException("the client emits by its own future")

    override fun frames(channel: String): Events<Carried> = Broadcast<Carried>().listen()

    override fun isSubscribed(channel: String): Boolean = true

    override fun subscribeToResource(resourceId: ResourceId): ResourceHold = ResourceHold {}

    override fun failures(): Events<TransportError> = Broadcast<TransportError>().listen()

    override fun bridgeInto(bus: FrameSink) = Unit

    override fun trackReply(correlationId: String, replyChannels: Collection<String>): PendingReply = router.track(correlationId, replyChannels)

    override fun close() {
        now.set(ConnectionState.Closed)
        now.end()
        router.close()
    }
}

/**
 * Where work of a test runs: on the test's clock, under a supervisor of its
 * own, so a failure is heard by what awaits it and fails nothing else, and
 * under the test's background work, so a test that fails before it closes its
 * client leaves no follower running.
 */
private fun TestScope.ownWork(): CoroutineContext = StandardTestDispatcher(testScheduler) + SupervisorJob(backgroundScope.coroutineContext.job)

/** A client on the test's clock whose queue names its jobs `ids`, in turn, and waits as `timing` says. */
private fun TestScope.world(vararg ids: String, timing: ClientTiming = ClientTiming()): Pair<XynologClient, Queue> {
    val queue = Queue(ids.toList(), testScheduler)
    val recording = Recording()
    return XynologClient(queue, recording, recording, timing, null, ownWork(), testScheduler.timeSource) to queue
}

private fun XynologClient.highlighting(): Delegation<MarkJobCompleteCommand> = mark.delegate(RESOURCE, HighlightingJobParams())

private fun XynologClient.generation(stallDeadlineMs: Long?): Delegation<YieldJobCompleteCommand> {
    val params = wireJson.decodeFromJsonElement(
        GenerationJobParams.serializer(),
        JsonObject(mapOf("yields" to JsonPrimitive("resource"), "title" to JsonPrimitive("A summary"), "storageUri" to JsonPrimitive("file://a-summary.md"), "context" to CONTEXT)),
    )
    return yield.delegate(params, stallDeadlineMs)
}

/** A frame of the lifecycle of the job `jobId`, which is `of` that type. */
private fun XynologClient.say(channel: String, jobId: String, of: String = "mark", vararg more: Pair<String, JsonElement>) {
    val stated = mapOf("resourceId" to JsonPrimitive("res-1"), "jobId" to JsonPrimitive(jobId), "jobType" to JsonPrimitive(of)) + more
    bus.emit(channel, JsonObject(stated), null, null)
}

private fun progress(percentage: Int): Array<Pair<String, JsonElement>> =
    arrayOf("percentage" to JsonPrimitive(percentage), "progress" to JsonObject(mapOf("percentage" to JsonPrimitive(percentage))))

/** The client's tasks that have not ended. */
private fun XynologClient.running(): List<Job> = links.scope.coroutineContext.job.children.toList()

/** The dispatcher announces job-1 as `job` has it. */
private fun XynologClient.announce(job: JsonObject): Unit = bus.emit("job:announce", JsonObject(mapOf("jobId" to JsonPrimitive("job-1"), "job" to job)), null, null)

/** A frame on `channel` that names no job, which its reader refuses. */
private fun XynologClient.refuse(channel: String): Unit =
    bus.deliver(Refused(FrameRefusal(channel = channel, member = "payload.jobId", reason = FrameRefusalReason.Lacks, payload = json("""{"resourceId":"res-1"}"""))))

/** What the dispatcher's `job:conclude` says of a job beside what every frame of a job does: how it ended, and who created it. */
private fun concluded(outcome: String, vararg more: Pair<String, JsonElement>): Array<Pair<String, JsonElement>> =
    arrayOf("outcome" to JsonPrimitive(outcome), "requester" to JsonPrimitive("did:web:example.org:users:alice"), *more)

/** job-1, a job of `res-1` and of the type `verb`, as the queue holds it in the state `of`, with `more` of its members. */
private fun status(of: String, vararg more: Pair<String, JsonElement>, verb: String = "mark"): JsonObject {
    val began = "startedAt" to JsonPrimitive("2026-10-01T00:00:01.000Z")
    val ended = "completedAt" to JsonPrimitive("2026-10-01T00:00:05.000Z")
    val state = when (of) {
        "running" -> mapOf(began, "progress" to JsonObject(emptyMap()))
        // A job completed without a result is stored with an empty one.
        "complete" -> mapOf(began, ended, "result" to JsonObject(emptyMap()))
        else -> mapOf(ended)
    }
    return JsonObject(
        mapOf(
            "status" to JsonPrimitive(of),
            "metadata" to json("""{"id":"job-1","type":"$verb","userId":"did:web:example.org:users:alice","created":"2026-10-01T00:00:00.000Z","revision":1,"retryCount":0,"maxRetries":1}"""),
            "params" to json("""{"resourceId":"res-1"}"""),
        ) + state + more,
    )
}

private fun <C : JobCompleteCommand> kind(event: JobEvent<C>): String = when (event) {
    is JobEvent.Created -> "created ${event.data.jobId.value}"
    is JobEvent.Progress -> "progress ${event.data.percentage.toInt()}"
    is JobEvent.Failed -> "failed"
    is JobEvent.Refused -> "refused ${event.data.channel} ${event.data.member} ${event.data.reason.value}"
    is JobEvent.Complete -> "complete"
}

/** Everything a follower gives, as words: each event's kind, and the code of the failure that ended it; and the events and the failure themselves. */
private class Following<C : JobCompleteCommand>(delegation: Delegation<C>, scope: CoroutineScope) {
    val seen = CopyOnWriteArrayList<JobEvent<C>>()

    @Volatile
    var failure: XynologError? = null
        private set
    val words: Deferred<List<String>> = scope.async {
        val kinds = mutableListOf<String>()
        try {
            delegation.collect {
                seen += it
                kinds += kind(it)
            }
        } catch (error: XynologError) {
            failure = error
            kinds += "error ${codeOf(error)}"
        }
        kinds
    }
}

private fun <C : JobCompleteCommand> TestScope.following(delegation: Delegation<C>) = Following(delegation, CoroutineScope(ownWork()))

private fun <C : JobCompleteCommand> TestScope.awaiting(delegation: Delegation<C>): Deferred<C> = CoroutineScope(ownWork()).async { delegation.await() }

/** `work`'s value, which comes within five seconds of the test's clock. */
private suspend fun <T> soon(work: Deferred<T>): T = withTimeout(5_000) { work.await() }

private suspend fun <T> failedWith(work: Deferred<T>): Throwable = withTimeout(5_000) {
    try {
        work.await()
        error("it did not fail")
    } catch (failure: XynologError) {
        failure
    }
}

/** Following a job (protocol/contract/JOBS.md, Following a job), through the two methods that create one: `mark.delegate` and `yield.delegate`. */
class FollowTest {
    @Test
    fun aJobReportsItsProgressAndEndsWithItsCompletion() = runTest {
        val (client, queue) = world("job-1")
        val read = following(client.highlighting())
        queue.until("job:create")
        assertEquals(listOf(json("""{"jobType":"mark","resourceId":"res-1","params":{"motivation":"highlighting"}}""")), queue.asked.map { it.payload })
        client.say("job:report-progress", "job-1", "mark", *progress(10))
        // Another job's frames are not this follower's.
        client.say("job:report-progress", "job-2", "mark", *progress(99))
        client.say("job:complete", "job-2")
        client.say("job:report-progress", "job-1", "mark", *progress(60))
        // Progress that states nothing of how far the job is reports nothing.
        client.say("job:report-progress", "job-1", "mark", "percentage" to JsonPrimitive(70))
        client.say("job:complete", "job-1", "mark", "result" to json("""{"found":3,"persisted":2,"errors":1}"""))
        assertEquals(listOf("created job-1", "progress 10", "progress 60", "complete"), soon(read.words))
        // Its completion is the last of its events.
        val last = assertInstanceOf(JobEvent.Complete::class.java, read.seen.last())
        val done = assertInstanceOf(MarkJobCompleteCommand::class.java, last.data)
        assertEquals(Triple(JobEventKind.Complete, JobId("job-1"), RESOURCE), Triple(last.kind, done.jobId, done.resourceId))
        assertEquals(MarkJobDone(found = 3, persisted = 2, errors = 1), done.result)
        assertEquals(emptyList<Asked>(), queue.asked("job:status-requested"))
        client.close()
    }

    @Test
    fun aJobIsNamedBeforeAnythingElseOfItIsGiven() = runTest {
        val (client, queue) = world("job-1")
        val read = following(client.highlighting())
        queue.until("job:create")
        client.say("job:complete", "job-1")
        assertEquals("created job-1", soon(read.words).first())
        val first = assertInstanceOf(JobEvent.Created::class.java, read.seen.first())
        assertEquals(JobEventKind.Created, first.kind)
        assertEquals(json("""{"jobId":"job-1"}"""), wireJson.encodeToJsonElement(xynolog.types.JobCreatedResultResponse.serializer(), first.data))
        client.close()
    }

    @Test
    fun awaitedAJobGivesItsCompletion() = runTest {
        val (client, queue) = world("job-1")
        val awaited = awaiting(client.highlighting())
        queue.until("job:create")
        client.say("job:report-progress", "job-1", "mark", *progress(10))
        client.say("job:complete", "job-1", "mark", "result" to json("""{"found":2,"persisted":2}"""))
        // The completion itself, and no event to take it out of: a mark job's, whose result is what a mark job reports.
        val done = soon(awaited)
        assertEquals(Triple(JobId("job-1"), "mark", RESOURCE), Triple(done.jobId, done.jobType.value, done.resourceId))
        assertEquals(MarkJobDone(found = 2, persisted = 2), done.result)
        client.close()
    }

    @Test
    fun whatAMarkJobReportsIsItsCountsOrADecline() = runTest {
        suspend fun reported(result: String): MarkJobCompleteCommand {
            val (client, queue) = world("job-1")
            val awaited = awaiting(client.highlighting())
            queue.until("job:create")
            client.say("job:complete", "job-1", "mark", "result" to json(result))
            return soon(awaited).also { client.close() }
        }
        assertEquals(MarkJobDone(found = 4, persisted = 3), reported("""{"found":4,"persisted":3}""").result)
        assertInstanceOf(JobDeclined::class.java, reported("""{"declined":true,"reason":"encrypted"}""").result)
    }

    @Test
    fun awaitedAGenerationGivesTheResourceItMade() = runTest {
        val (client, queue) = world("job-1")
        val awaited = awaiting(client.generation(null))
        queue.until("job:create")
        client.say("job:complete", "job-1", "yield", "result" to GENERATED)
        val done = soon(awaited)
        assertEquals("yield", done.jobType.value)
        assertEquals(YieldJobDone(resourceId = ResourceId("res-summary"), resourceName = "A summary", truncated = false, citations = 0, citationsDropped = 0), done.result)
        client.close()
    }

    @Test
    fun aDelegationIsAwaitedOrReadAndOnce() = runTest {
        val (client, queue) = world("job-1", "job-1")
        val read = client.highlighting()
        val words = following(read).words
        queue.until("job:create")
        client.say("job:complete", "job-1")
        assertEquals(listOf("created job-1", "complete"), soon(words))
        assertInstanceOf(IllegalStateException::class.java, runCatching { read.await() }.exceptionOrNull())
        assertInstanceOf(IllegalStateException::class.java, runCatching { read.collect {} }.exceptionOrNull())

        val awaited = client.highlighting()
        val done = awaiting(awaited)
        queue.until("job:create", 2)
        assertInstanceOf(IllegalStateException::class.java, runCatching { awaited.collect {} }.exceptionOrNull())
        client.say("job:complete", "job-1")
        soon(done)
        // Each was one job, created once.
        assertEquals(2, queue.asked("job:create").size)
        client.close()
    }

    @Test
    fun aFollowerThatEndsOnAnythingButACompletionIsNoCompletion() = runTest {
        val ended = Delegation<MarkJobCompleteCommand>(Running(CoroutineScope(ownWork())) { JobEvent.Progress(JobProgress(percentage = 50.0)) })
        val failure = assertInstanceOf(IllegalStateException::class.java, runCatching { ended.await() }.exceptionOrNull())
        assertEquals("a delegated job ended on a progress event, not on its completion", failure.message)
    }

    @Test
    fun nothingIsSentUntilADelegationIsAwaitedOrRead() = runTest {
        val (client, queue) = world("job-1")
        client.highlighting()
        runCurrent()
        assertEquals(emptyList<Asked>(), queue.asked.toList())
        client.close()
    }

    @Test
    fun framesThatArriveBeforeTheJobsIdIsKnownAreKeptAndHandledInTheOrderTheyCame() = runTest {
        val (client, queue) = world()
        val read = following(client.highlighting())
        queue.until("job:create")
        val created = queue.asked("job:create").single()
        client.say("job:report-progress", "job-1", "mark", *progress(10))
        client.say("job:report-progress", "job-2", "mark", *progress(99))
        client.say("job:complete", "job-1")
        runCurrent()
        assertFalse(read.words.isCompleted)
        queue.reply("job:created", json("""{"response":{"jobId":"job-1"}}"""), created.correlationId)
        assertEquals(listOf("created job-1", "progress 10", "complete"), soon(read.words))
        client.close()
    }

    @Test
    fun aRefusedFrameOfTheLifecycleIsReportedOnceTheJobHasItsIdInTheOrderItCameAndTheFollowerGoesOn() = runTest {
        val (client, queue) = world()
        val read = following(client.highlighting())
        queue.until("job:create")
        val created = queue.asked("job:create").single()
        // Before the job has its id: held, as the job's own frames are.
        client.bus.deliver(Refused(FrameRefusal(channel = "job:fail", member = "payload.error", reason = FrameRefusalReason.Lacks, payload = json("""{"jobId":"job-1"}"""))))
        client.say("job:report-progress", "job-1", "mark", *progress(10))
        runCurrent()
        assertFalse(read.words.isCompleted)
        queue.reply("job:created", json("""{"response":{"jobId":"job-1"}}"""), created.correlationId)
        // A payload that names no job, which its channel's reader refuses.
        client.bus.emit("job:report-progress", json("""{"resourceId":"res-1","jobType":"mark","percentage":20,"progress":{"percentage":20}}"""), null, null)
        client.say("job:complete", "job-1")
        assertEquals(
            listOf("created job-1", "refused job:fail payload.error lacks", "progress 10", "refused job:report-progress payload.jobId lacks", "complete"),
            soon(read.words),
        )
        client.close()
    }

    @Test
    fun whatADropThatWasOverAtOnceTookIsLearnedFromTheJobsStatus() = runTest {
        val (client, queue) = world("job-1")
        queue.statuses(status("complete"))
        val read = following(client.highlighting())
        queue.until("job:create")
        runCurrent()
        assertEquals(emptyList<Asked>(), queue.asked("job:status-requested"))
        queue.reopen()
        assertEquals(listOf("created job-1", "complete"), soon(read.words))
        assertEquals(listOf(json("""{"jobId":"job-1"}""")), queue.asked("job:status-requested").map { it.payload })

        // What the stream did not carry, from the status, which says what the job was and what it was about.
        val done = assertInstanceOf(MarkJobCompleteCommand::class.java, assertInstanceOf(JobEvent.Complete::class.java, read.seen[1]).data)
        assertEquals(listOf(JobId("job-1"), RESOURCE, "mark", null), listOf(done.jobId, done.resourceId, done.jobType.value, done.result))
        client.close()
    }

    @Test
    fun aDropBeforeTheJobHasItsIdIsAskedAboutOnceItHas() = runTest {
        val (client, queue) = world()
        val read = following(client.highlighting())
        queue.until("job:create")
        queue.reopen()
        runCurrent()
        assertEquals(emptyList<Asked>(), queue.asked("job:status-requested"))
        queue.statuses(status("complete"))
        queue.reply("job:created", json("""{"response":{"jobId":"job-1"}}"""), queue.asked("job:create").single().correlationId)
        assertEquals(listOf("created job-1", "complete"), soon(read.words))
        assertEquals(1, queue.asked("job:status-requested").size)
        client.close()
    }

    @Test
    fun aFollowerThatBeganBeforeItsStreamWasOpenAsksNothingWhenItOpensAndAsksAfterADrop() = runTest {
        val (client, queue) = world("job-1")
        queue.become(ConnectionState.Connecting)
        val read = following(client.highlighting())
        runCurrent()
        assertEquals(emptyList<Asked>(), queue.asked)
        queue.become(ConnectionState.Open)
        runCurrent()
        assertEquals(listOf("job:create"), queue.asked.map { it.channel })
        queue.statuses(status("complete"))
        queue.reopen()
        assertEquals(listOf("created job-1", "complete"), soon(read.words))
        assertEquals(1, queue.asked("job:status-requested").size)
        client.close()
    }

    @TestFactory
    fun anAskForTheStatusThatFailsUnderACodeTheFollowRuleDoesNotNameEndsTheFollowerAndCancelsNothing(): List<DynamicTest> = listOf(
        // A refusal that states no code, a job's record deleted among them.
        null to "bus.rejected",
        "unauthorized" to "bus.unauthorized",
    ).map { (refusal, code) ->
        DynamicTest.dynamicTest(code) {
            runTest {
                val (client, queue) = world("job-1")
                queue.statusRefusal = refusal
                val read = following(client.highlighting())
                queue.until("job:create")
                client.refuse("job:announce")
                assertEquals(listOf("created job-1", "refused job:announce payload.jobId lacks", "error $code"), soon(read.words))
                assertEquals(1, queue.asked("job:status-requested").size)
                runCurrent()
                assertEquals(emptyList<Asked>(), queue.asked("job:cancel-requested"))
                client.close()
            }
        }
    }

    @Test
    fun aJobAnnouncedCompleteCarriesTheResultItWasStoredWithAndAnEmptyOneIsNone() = runTest {
        suspend fun learned(result: String): MarkJobCompleteCommand {
            val (client, queue) = world("job-1")
            val awaited = awaiting(client.highlighting())
            queue.until("job:create")
            client.announce(status("complete", "result" to json(result)))
            return soon(awaited).also { client.close() }
        }
        assertEquals(MarkJobDone(found = 3, persisted = 2), learned("""{"found":3,"persisted":2}""").result)
        assertNull(learned("{}").result)
    }

    @Test
    fun aCompletionHeardThatIsAnotherVerbsEndsTheFollowerAndIsNoFailureOfTheJob() = runTest {
        val (client, queue) = world("job-1")
        val awaited = awaiting(client.highlighting())
        queue.until("job:create")
        // The job that was delegated is a mark job, and this says a yield job completed.
        client.say("job:complete", "job-1", "yield", "result" to GENERATED)
        val ended = assertInstanceOf(TransportError::class.java, failedWith(awaited))
        assertEquals("The job:complete of job job-1 is a yield job's, and the job delegated is a mark job", ended.message)
        assertEquals("error", ended.code)
        assertEquals(emptyList<Asked>(), queue.asked("job:cancel-requested"))
        client.close()
    }

    @TestFactory
    fun aJobAnnouncedWithACompletionThatIsNotTheVerbsEndsTheFollowerAndIsNoFailureOfTheJob(): List<DynamicTest> = listOf(
        Triple("a mark job, and it is announced a yield job", "mark", status("complete", verb = "yield")),
        Triple("a mark job, and it is announced a yield job with its result", "mark", status("complete", "result" to GENERATED, verb = "yield")),
        Triple("a mark job, and the result is a generation's", "mark", status("complete", "result" to GENERATED)),
        Triple("a yield job, and it is announced a mark job", "yield", status("complete")),
        Triple("a yield job, and the result is a mark job's counts", "yield", status("complete", "result" to json("""{"found":3,"persisted":2}"""), verb = "yield")),
    ).map { (why, delegated, announced) ->
        DynamicTest.dynamicTest(why) {
            runTest {
                val (client, queue) = world("job-1")
                val words = if (delegated == "mark") following(client.highlighting()).words else following(client.generation(null)).words
                queue.until("job:create")
                client.announce(announced)
                // What the knowledge base announced is not the protocol's: no completion is made of it, and the job is not said to have failed.
                assertEquals(listOf("created job-1", "error error"), soon(words))
                client.close()
            }
        }
    }

    @Test
    fun aJobAnnouncedWithACompletionThatIsNotTheVerbsIsToldWithoutWhatItHolds() = runTest {
        val carried = "a-name-nobody-prints"
        val (client, queue) = world("job-1")
        val awaited = awaiting(client.highlighting())
        queue.until("job:create")
        client.announce(status("complete", "result" to JsonObject(GENERATED + ("resourceName" to JsonPrimitive(carried)))))
        val ended = assertInstanceOf(TransportError::class.java, failedWith(awaited))
        assertEquals("Job job-1, as the queue has it, is not a completed mark job's: it has no `result.found`", ended.message)
        assertFalse(ended.stackTraceToString().contains(carried), "the failure prints what the job made")
        assertEquals("error", ended.code)
        client.close()
    }

    @TestFactory
    fun aJobAnnouncedToHaveEndedWithoutCompletingEndsTheFollowerWithIt(): List<DynamicTest> = listOf(
        Triple(status("failed", "error" to JsonPrimitive("the worker gave up")), "job.failed", "the worker gave up"),
        Triple(status("cancelled"), "job.cancelled", "The job was cancelled"),
    ).map { (announced, code, message) ->
        DynamicTest.dynamicTest(code) {
            runTest {
                val (client, queue) = world("job-1")
                val awaited = awaiting(client.highlighting())
                queue.until("job:create")
                client.announce(announced)
                val ended = assertInstanceOf(JobError::class.java, failedWith(awaited))
                assertEquals(listOf(code, message, JobId("job-1")), listOf(ended.code, ended.message, ended.jobId))
                client.close()
            }
        }
    }

    @Test
    fun aFailureTheQueueWillRetryIsReportedAndFollowedPast() = runTest {
        val (client, queue) = world("job-1")
        val read = following(client.highlighting())
        queue.until("job:create")
        client.say("job:fail", "job-1", "mark", "error" to JsonPrimitive("a blip"), "willRetry" to JsonPrimitive(true))
        client.say("job:report-progress", "job-1", "mark", *progress(60))
        client.say("job:complete", "job-1")
        assertEquals(listOf("created job-1", "failed", "progress 60", "complete"), soon(read.words))
        val setback = assertInstanceOf(JobEvent.Failed::class.java, read.seen[1])
        assertEquals(JobEventKind.Failed to "a blip", setback.kind to setback.data.error)
        assertEquals(emptyList<Asked>(), queue.asked("job:status-requested"))
        client.close()
    }

    @Test
    fun aCancellationTheDispatcherAnnouncesEndsTheFollowerOfItsJobAlone() = runTest {
        val (client, queue) = world("job-1")
        val read = following(client.highlighting())
        queue.until("job:create")
        val cancelled = concluded("cancelled", "cancelledBy" to JsonPrimitive("did:web:example.org:users:alice"))
        client.say("job:conclude", "job-2", "mark", *cancelled)
        client.say("job:report-progress", "job-1", "mark", *progress(10))
        client.say("job:conclude", "job-1", "mark", *cancelled)
        assertEquals(listOf("created job-1", "progress 10", "error job.cancelled"), soon(read.words))
        val ended = assertInstanceOf(JobError::class.java, read.failure)
        assertEquals("The job was cancelled" to JobId("job-1"), ended.message to ended.jobId)
        // A job said to be cancelled is not asked for its status.
        assertEquals(emptyList<Asked>(), queue.asked("job:status-requested"))
        client.close()
    }

    /**
     * The conclusion of a job whose worker went silent is the `job:fail` it
     * stands for: a setback says what a `job:fail` names and nothing else, and
     * one that is final ends the follower with its class.
     */
    @Test
    fun theConclusionOfASilentWorkersJobIsReadAsTheFailureItStandsFor() = runTest {
        val (client, queue) = world("job-1")
        val read = following(client.highlighting())
        queue.until("job:create")
        fun swept(attempt: Int, willRetry: Boolean) = concluded(
            "failed",
            "_userId" to JsonPrimitive("did:web:example.org:services:dispatcher"),
            "attempt" to JsonPrimitive(attempt),
            "error" to JsonPrimitive("worker presumed dead"),
            "failureClass" to JsonPrimitive("transient"),
            "willRetry" to JsonPrimitive(willRetry),
        )
        client.say("job:conclude", "job-1", "mark", *swept(1, willRetry = true))
        client.say("job:conclude", "job-1", "mark", *swept(2, willRetry = false))
        assertEquals(listOf("created job-1", "failed", "error job.failed"), soon(read.words))
        assertEquals(emptyList<Asked>(), queue.asked("job:status-requested"))
        assertEquals(
            JobEvent.Failed(
                JobFailCommand(
                    userId = UserId("did:web:example.org:services:dispatcher"),
                    resourceId = RESOURCE,
                    jobId = JobId("job-1"),
                    jobType = JobType.Mark,
                    attempt = 1,
                    error = "worker presumed dead",
                    failureClass = FailureClass.Transient,
                    willRetry = true,
                ),
            ),
            read.seen[1],
        )
        val ended = assertInstanceOf(JobError::class.java, read.failure)
        assertEquals(listOf("worker presumed dead", JobId("job-1"), FailureClass.Transient), listOf(ended.message, ended.jobId, ended.failureClass))
        client.close()
    }

    @Test
    fun aConclusionHeardBeforeTheJobsIdIsKeptAndOneRefusedIsReported() = runTest {
        val (client, queue) = world()
        val read = following(client.highlighting())
        queue.until("job:create")
        val created = queue.asked("job:create").single()
        // A failed conclusion that lacks the failure, which its channel's reader refuses.
        client.say("job:conclude", "job-1", "mark", *concluded("failed", "attempt" to JsonPrimitive(1)))
        client.say("job:report-progress", "job-1", "mark", *progress(10))
        client.say("job:conclude", "job-1", "mark", *concluded("cancelled"))
        runCurrent()
        assertFalse(read.words.isCompleted)
        queue.reply("job:created", json("""{"response":{"jobId":"job-1"}}"""), created.correlationId)
        assertEquals(listOf("created job-1", "refused job:conclude payload.error lacks", "progress 10", "error job.cancelled"), soon(read.words))
        client.close()
    }

    @TestFactory
    fun aFailureThatIsFinalEndsTheFollowerAndOneThatDoesNotSayIsFinal(): List<DynamicTest> = listOf(
        "it says it will not be tried again" to arrayOf<Pair<String, JsonElement>>("willRetry" to JsonPrimitive(false)),
        "it does not say" to emptyArray(),
    ).map { (why, said) ->
        DynamicTest.dynamicTest(why) {
            runTest {
                val (client, queue) = world("job-1")
                val awaited = awaiting(client.highlighting())
                queue.until("job:create")
                client.say("job:fail", "job-1", "mark", "error" to JsonPrimitive("the budget is spent"), *said)
                val ended = assertInstanceOf(JobError::class.java, failedWith(awaited))
                assertEquals(listOf("job.failed", "the budget is spent", JobId("job-1")), listOf(ended.code, ended.message, ended.jobId))
                client.close()
            }
        }
    }

    @Test
    fun anOptionOfAJobGivenAsNothingIsNotSent() = runTest {
        val (client, queue) = world("job-1", "job-2")
        val commenting = awaiting(client.mark.delegate(RESOURCE, CommentingJobParams(tone = null, density = 1.5, language = null)))
        queue.until("job:create")
        val generating = awaiting(client.generation(null))
        queue.until("job:create", 2)
        assertEquals(
            listOf(
                json("""{"jobType":"mark","resourceId":"res-1","params":{"motivation":"commenting","density":1.5}}"""),
                JsonObject(mapOf("jobType" to JsonPrimitive("yield"), "params" to JsonObject(mapOf("yields" to JsonPrimitive("resource"), "title" to JsonPrimitive("A summary"), "storageUri" to JsonPrimitive("file://a-summary.md"), "context" to CONTEXT)))),
            ),
            queue.asked("job:create").map { it.payload },
        )
        client.say("job:complete", "job-1")
        client.say("job:complete", "job-2", "yield")
        soon(commenting)
        soon(generating)
        client.close()
    }

    @Test
    fun aJobWhoseCreationIsRefusedIsItsFollowersFailure() = runTest {
        val (client, queue) = world("job-1")
        queue.refusesCreation = true
        val refused = assertInstanceOf(BusRequestError::class.java, failedWith(awaiting(client.highlighting())))
        assertEquals("bus.rejected", refused.code)
        client.close()
    }

    // A generation, which may stall.

    @Test
    fun aGenerationThatRunsAndSaysNothingIsCancelledAndGivenUpOn() = runTest {
        val (client, queue) = world("job-1")
        val stalled = awaiting(client.generation(STALL))
        queue.until("job:create")
        // How long it may say nothing is its follower's alone, and no part of what is asked for.
        assertEquals(setOf("jobType", "params"), queue.asked("job:create").single().payload.keys)
        client.announce(status("running", verb = "yield"))
        val ran = testScheduler.currentTime
        val ended = assertInstanceOf(JobError::class.java, failedWith(stalled))
        assertEquals(listOf("job.stalled", JobId("job-1")), listOf(ended.code, ended.jobId))
        assertEquals("The job stalled: nothing was heard of it within ${STALL}ms", ended.message)
        queue.until("job:cancel-requested")
        val cancel = queue.asked("job:cancel-requested").single()
        assertEquals(json("""{"jobId":"job-1"}"""), cancel.payload)
        assertEquals(STALL, cancel.atMs - ran)
        client.close()
    }

    @Test
    fun aGenerationThatEndsWithinItsStallDeadlineIsNotCancelledOnceItPasses() = runTest {
        val (client, queue) = world("job-1")
        val done = awaiting(client.generation(STALL))
        queue.until("job:create")
        client.announce(status("running", verb = "yield"))
        client.say("job:complete", "job-1", "yield")
        soon(done)
        advanceTimeBy(STALL * 2)
        assertEquals(emptyList<Asked>(), queue.asked("job:cancel-requested"))
        client.close()
    }

    @Test
    fun aRefusedFrameStartsNoGenerationsStallDeadlineAgain() = runTest {
        val (client, queue) = world("job-1")
        val stalled = awaiting(client.generation(STALL))
        queue.until("job:create")
        client.announce(status("running", verb = "yield"))
        val ran = testScheduler.currentTime
        advanceTimeBy(STALL * 2 / 3)
        // What it says is asked for, and is no later than what was announced.
        queue.statuses(status("running", verb = "yield"))
        client.refuse("job:report-progress")
        val ended = assertInstanceOf(JobError::class.java, failedWith(stalled))
        assertEquals("job.stalled", ended.code)
        assertEquals(1, queue.asked("job:status-requested").size)
        queue.until("job:cancel-requested")
        // Cancelled a stall after the job was announced to run, not after the refusal.
        assertEquals(STALL, queue.asked("job:cancel-requested").single().atMs - ran)
        client.close()
    }

    @Test
    fun howLongAGenerationMayBeSilentGrowsWithWhatWasAskedOfIt() {
        assertEquals(Timings.GENERATION_STALL_FLOOR_MS, generationStallDeadlineMs(null))
        assertEquals(Timings.GENERATION_STALL_FLOOR_MS, generationStallDeadlineMs(100))
        assertEquals(300_000L, generationStallDeadlineMs(4000))
        assertEquals(300_075L, generationStallDeadlineMs(4001))
    }

    // A job for a text, which may be silent for as long as it runs.

    /** A page that is read says nothing, and a scan's may take minutes: no silence is a stall, and nobody cancels the job. */
    @Test
    fun aJobForATextThatRunsAndSaysNothingIsWaitedFor() = runTest {
        val (client, queue) = world("job-1")
        val done = awaiting(client.yield.delegateAnchoredText(RESOURCE, AnchoredTextJobParams(mediaType = DerivedTextMediaType.ApplicationPdf)))
        queue.until("job:create")
        assertEquals(
            json("""{"jobType":"yield","resourceId":"res-1","params":{"yields":"anchored-text","mediaType":"application/pdf"}}"""),
            queue.asked("job:create").single().payload,
        )
        client.announce(status("running", verb = "yield"))
        advanceTimeBy(3 * 60 * 60 * 1000L)
        assertFalse(done.isCompleted, "the text was given up on")
        assertEquals(emptyList<Asked>(), queue.asked("job:cancel-requested"))
        val result = json("""{"anchoredText":"added","contentChecksum":"${"9f".repeat(32)}"}""")
        client.say("job:complete", "job-1", "yield", "result" to result)
        assertEquals(result, wireJson.encodeToJsonElement(YieldJobResult.serializer(), checkNotNull(soon(done).result)))
        client.close()
    }

    // A client's waits, and its end.

    @Test
    fun aClientToldOtherWaitsKeepsThem() = runTest {
        val (client, queue) = world("job-1", timing = ClientTiming(jobAskAgainMs = 50))
        val awaited = awaiting(client.highlighting())
        queue.until("job:create")
        client.refuse("job:complete")
        queue.until("job:status-requested")
        queue.statuses(status("complete"))
        // The first ask was refused for now: a twentieth of a second is waited out, and the job's status asked for again.
        assertEquals(JobId("job-1"), soon(awaited).jobId)
        val (first, second) = queue.asked("job:status-requested").map { it.atMs }
        assertEquals(50L, second - first)
        client.close()
    }

    @TestFactory
    fun aFollowerAbandonedLeavesNothingBehindAndAsksNothingMore(): List<DynamicTest> = listOf<Pair<String, (XynologClient, Queue) -> Unit>>(
        "while its ask is unanswered" to { client, queue ->
            queue.isMute = true
            client.refuse("job:announce")
        },
        "while it waits to ask again" to { client, _ -> client.refuse("job:announce") },
        "while its job runs" to { client, _ -> client.announce(status("running", verb = "yield")) },
    ).map { (at, comeTo) ->
        DynamicTest.dynamicTest(at) {
            runTest {
                val (client, queue) = world("job-1")
                runCurrent()
                val before = client.running()
                val read = following(client.generation(STALL))
                queue.until("job:create")
                runCurrent()
                comeTo(client, queue)
                runCurrent()
                val asked = queue.asked
                read.words.cancel()
                runCurrent()
                assertEquals(before, client.running())
                assertEquals(emptyList<String>(), queue.awaited)
                queue.reopen()
                advanceTimeBy(maxOf(STALL, ClientTiming().jobAskAgainMs) * 2)
                assertEquals(asked, queue.asked)
                client.close()
            }
        }
    }

    @Test
    fun aClientThatClosesEndsTheJobsItWasFollowing() = runTest {
        val (client, queue) = world("job-1", "job-2")
        val read = following(client.highlighting())
        queue.until("job:create")
        val awaited = awaiting(client.highlighting())
        queue.until("job:create", 2)
        runCurrent()
        client.close()
        assertEquals(listOf("created job-1", "error bus.closed"), soon(read.words))
        val closed = assertInstanceOf(BusRequestError::class.java, failedWith(awaited))
        assertEquals("bus.closed", closed.code)
    }

    private companion object {
        const val STALL = 1500L
    }
}
