@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.namespaces

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.job
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.currentTime
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertInstanceOf
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import org.junit.jupiter.api.assertThrows
import xynolog.ClientTiming
import xynolog.Delegation
import xynolog.Recording
import xynolog.Running
import xynolog.XynologClient
import xynolog.channels.BRIDGED_CHANNELS
import xynolog.codeOf
import xynolog.errors.BusRequestError
import xynolog.errors.JobError
import xynolog.errors.XynologError
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.UserId
import xynolog.jobs.obj
import xynolog.jobs.with
import xynolog.jobs.without
import xynolog.state.metadata
import xynolog.testing.Delay
import xynolog.testing.Deliver
import xynolog.testing.DropReply
import xynolog.testing.FaultAction
import xynolog.testing.FaultyTransport
import xynolog.testing.REFUSE_UNSCRIPTED
import xynolog.transport.Refused
import xynolog.types.AnchoredTextJobParams
import xynolog.types.CommentingJobParams
import xynolog.types.ConnectionState
import xynolog.types.DerivedTextMediaType
import xynolog.types.FailureClass
import xynolog.types.FrameRefusal
import xynolog.types.FrameRefusalReason
import xynolog.types.GenerationJobParams
import xynolog.types.HighlightingJobParams
import xynolog.types.Job
import xynolog.types.LinkingJobParams
import xynolog.types.wireJson
import kotlin.coroutines.CoroutineContext
import kotlin.time.Duration.Companion.days
import kotlin.time.Duration.Companion.hours
import kotlinx.coroutines.Job as Task

private val RESOURCE = ResourceId("res-1")
private const val ALICE = "did:web:kb.example.org:users:alice"
private const val BOB = "did:web:kb.example.org:users:bob"

/** Longer than any follower here takes: one that never ends is a failure, not a wait. */
private val LIMIT = 1.hours

/** The parameters of a generation from what is gathered of `res-1`. */
private val GENERATION = obj(
    "yields" to "resource",
    "title" to "A summary",
    "storageUri" to "file://a-summary.md",
    "context" to obj(
        "focus" to obj(
            "kind" to "resource",
            "resource" to obj(
                "@context" to "https://schema.org",
                "@id" to "res-1",
                "name" to "A resource",
                "representations" to listOf(
                    obj("mediaType" to "text/plain", "checksum" to "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08", "rel" to "display"),
                ),
            ),
        ),
        "graph" to obj("nodes" to emptyList<String>(), "edges" to emptyList<String>()),
        "metadata" to obj(),
    ),
)

/** The job `jobId` of `res-1` as the queue has it in the state `of` at `revision`, with `more` of its members. */
private fun asQueued(jobId: String, of: String, revision: Int, vararg more: Pair<String, Any?>): JsonObject {
    val begun = obj("attempt" to 1, "holder" to BOB, "startedAt" to "2026-10-01T00:00:01.000Z", "progress" to obj())
    val ended = obj("completedAt" to "2026-10-01T00:00:05.000Z")
    val state = when (of) {
        "pending" -> obj()
        "running" -> begun.with("heardAt" to "2026-10-01T00:00:02.000Z")
        "complete" -> JsonObject(begun + ended)
        "failed" -> JsonObject(begun + ended).with("error" to "the model refused")
        "cancelled" -> ended.with("cancelRequested" to obj("by" to ALICE, "at" to "2026-10-01T00:00:04.000Z"))
        else -> error("no job here is $of")
    }
    val metadata = obj("id" to jobId, "type" to "mark", "userId" to ALICE, "created" to "2026-10-01T00:00:00.000Z", "revision" to revision, "retryCount" to 0, "maxRetries" to 1)
    return JsonObject(obj("status" to of, "metadata" to metadata, "params" to obj("resourceId" to "res-1", "motivation" to "highlighting")) + state).with(*more)
}

/** `job-1` as the queue has it. */
private fun queued(of: String, revision: Int, vararg more: Pair<String, Any?>): JsonObject = asQueued("job-1", of, revision, *more)

/**
 * Where work of a test runs: on the test's clock, under a supervisor of its
 * own, so a failure is heard by what awaits it and fails nothing else, and
 * under the test's background work, so a test that fails before it closes its
 * client leaves no follower running.
 */
private fun TestScope.ownWork(): CoroutineContext = StandardTestDispatcher(testScheduler) + SupervisorJob(backgroundScope.coroutineContext.job)

/**
 * A client on the test's clock, over a queue that answers `job:create` with
 * `job-1` and each `job:status-requested` with one of `statuses`. `wire` says
 * what befalls each reply, in turn, and then again from its start.
 */
private class World(test: TestScope, statuses: List<JsonObject> = emptyList(), wire: List<FaultAction> = emptyList(), timing: ClientTiming = ClientTiming()) {
    val transport = FaultyTransport(BRIDGED_CHANNELS, wire, REFUSE_UNSCRIPTED, StandardTestDispatcher(test.testScheduler))
    private val gateway = Recording()
    val client = XynologClient(transport, gateway, gateway, timing, null, test.ownWork(), test.testScheduler.timeSource)

    init {
        transport.queueReply("job:create", listOf(queued("pending", 1)))
        transport.queueReply("job:status-requested", statuses)
    }

    fun highlighting(): Delegation = client.mark.delegate(RESOURCE, HighlightingJobParams())

    /** What was sent on `channel`, in order. */
    fun sent(channel: String): List<JsonObject> = transport.emitted.filter { it.channel == channel }.map { it.payload }

    /** How many times the job's status was asked for. */
    val asked: Int get() = sent("job:status-requested").size

    /** Announce `job` as the queue has it. */
    fun announce(job: JsonObject): Unit = relay(obj("jobId" to job.getValue("metadata").jsonObject["id"], "job" to job))

    fun relay(announcement: JsonObject) {
        client.bus.emit("job:announce", announcement, null, null)
    }

    /** The client's own bus is given a refusal in place of an announcement that lacks its job's id. */
    fun relayRefused(): Unit =
        client.bus.deliver(Refused(FrameRefusal(channel = "job:announce", member = "payload.jobId", reason = FrameRefusalReason.Lacks, payload = obj("job" to queued("complete", 9)))))

    /** A drop of the stream that is over at once. */
    fun reopen() {
        transport.setState(ConnectionState.Reconnecting)
        transport.setState(ConnectionState.Open)
    }

    /** Have the gateway refuse the first ask for the job's status, with `failure`. */
    fun refuseTheFirstAsk(failure: JsonObject) {
        var refusals = 1
        transport.refuseWhen { operation, _ -> if (operation == "job:status-requested" && refusals-- > 0) failure else null }
    }

    /** The client's tasks that have not ended. */
    fun running(): List<Task> = client.links.scope.coroutineContext.job.children.toList()
}

/** What the gateway says of an ask while the queue is not connected. */
private val NOT_CONNECTED = obj("code" to "peer-unavailable", "message" to "the queue is not connected yet")

/** The queue's refusal of an ask for a job it does not have. */
private val NO_SUCH_JOB = obj("code" to "not-found", "message" to "no such job: its record was deleted")

/** Everything a follower gives: each copy of the job, and the failure that ended it. */
private class Following(delegation: Delegation, scope: CoroutineScope) {
    val seen = mutableListOf<Job>()
    var failure: XynologError? = null
        private set
    private val reading = scope.async(start = CoroutineStart.UNDISPATCHED) {
        try {
            delegation.collect { seen += it }
        } catch (error: XynologError) {
            failure = error
        }
    }

    /** Each copy given, as its state and its revision, and the code of the failure that ended the follower, once it has ended. */
    suspend fun said(): List<String> {
        withTimeout(LIMIT) { reading.await() }
        return seen.map { "${written(it).getValue("status").toString().trim('"')} ${it.metadata.revision}" } + listOfNotNull(failure?.let(::codeOf))
    }

    fun abandon(): Unit = reading.cancel()
}

private fun written(job: Job): JsonObject = wireJson.encodeToJsonElement(Job.serializer(), job).jsonObject

private fun TestScope.following(delegation: Delegation) = Following(delegation, CoroutineScope(ownWork())).also { runCurrent() }

private fun <T> TestScope.started(work: suspend () -> T): Deferred<T> = CoroutineScope(ownWork()).async { work() }.also { runCurrent() }

/** Following a job (protocol/contract/JOBS.md, Following a job), through the methods that delegate one: `mark.delegate`, `yield.delegate` and `yield.delegateAnchoredText`. */
class FollowTest {
    @Test
    fun aFollowerGivesTheJobAtEachChangeAndEndsWithIt() = runTest {
        val w = World(this)
        val following = following(w.highlighting())
        val held = queued("running", 3, "progress" to obj("percentage" to 40))
        w.announce(queued("running", 2))
        w.announce(held)
        w.announce(queued("complete", 4, "result" to obj("found" to 3), "made" to obj("annotations" to 2)))
        // Once it has ended, nothing more is given.
        w.announce(queued("running", 5))
        assertEquals(listOf("pending 1", "running 2", "running 3", "complete 4"), following.said())
        assertEquals(held, written(following.seen[2]), "it is given as the queue announced it")
        w.client.close()
    }

    @Test
    fun awaitedADelegationGivesTheJobOnceItIsComplete() = runTest {
        val w = World(this)
        val awaited = started { w.highlighting().await() }
        w.announce(queued("running", 2))
        val complete = queued("complete", 3, "result" to obj("found" to 3), "made" to obj("annotations" to 2))
        w.announce(complete)
        assertEquals(complete, written(withTimeout(LIMIT) { awaited.await() }))
        w.client.close()
    }

    @Test
    fun eachDelegationAsksForAJobOfItsOwnAndOfWhomItIsTold() = runTest {
        val w = World(this)
        val linking = LinkingJobParams(entityTypes = listOf("Person"), includeDescriptiveReferences = true)
        val bob = UserId(BOB)
        for (askedOf in listOf(null, null, bob)) started { w.client.mark.delegate(RESOURCE, linking, askedOf).await() }
        started { w.client.yield.delegateAnchoredText(ResourceId("res-2"), AnchoredTextJobParams(mediaType = DerivedTextMediaType.ApplicationPdf), bob).await() }
        started { w.client.yield.delegate(wireJson.decodeFromJsonElement(GenerationJobParams.serializer(), GENERATION)).await() }
        // An option given as nothing is not sent.
        started { w.client.mark.delegate(RESOURCE, CommentingJobParams(tone = null, density = 1.5, language = null)).await() }

        val created = w.sent("job:create")
        assertEquals(created.size, created.map { it.getValue("key") }.toSet().size, "each names a key that is no other's")
        val asked = obj("jobType" to "mark", "resourceId" to "res-1", "params" to obj("motivation" to "linking", "entityTypes" to listOf("Person"), "includeDescriptiveReferences" to true))
        assertEquals(
            listOf(
                obj("job" to asked),
                obj("job" to asked),
                obj("job" to asked, "askedOf" to BOB),
                obj("job" to obj("jobType" to "yield", "resourceId" to "res-2", "params" to obj("yields" to "anchored-text", "mediaType" to "application/pdf")), "askedOf" to BOB),
                obj("job" to obj("jobType" to "yield", "params" to GENERATION)),
                obj("job" to obj("jobType" to "mark", "resourceId" to "res-1", "params" to obj("motivation" to "commenting", "density" to 1.5))),
            ),
            created.map { it.without("key") },
        )
        w.client.close()
    }

    @Test
    fun aDelegationIsAwaitedOrReadAndOnceAndNothingIsSentUntilThen() = runTest {
        val w = World(this)
        val read = w.highlighting()
        runCurrent()
        assertEquals(emptyList<JsonObject>(), w.sent("job:create"))

        val following = following(read)
        w.announce(queued("complete", 2))
        assertEquals(listOf("pending 1", "complete 2"), following.said())
        assertThrows<IllegalStateException> { read.await() }
        assertThrows<IllegalStateException> { read.collect {} }
        assertEquals(1, w.sent("job:create").size, "it was one job, asked for once")
        w.client.close()
    }

    @Test
    fun aFollowerThatEndsOnAJobThatIsNotCompleteHasNoneToGive() = runTest {
        val running = wireJson.decodeFromJsonElement(Job.serializer(), queued("running", 2))
        val ended = Delegation(Running(CoroutineScope(ownWork())) { running })
        assertEquals("a delegated job ended on a job that is not complete", assertThrows<IllegalStateException> { ended.await() }.message)
    }

    @Test
    fun aJobTheQueueRefusesIsItsFollowersFailure() = runTest {
        val w = World(this)
        w.transport.refuseWhen { operation, _ -> if (operation == "job:create") obj("message" to "the queue is full") else null }
        assertEquals("bus.rejected", assertThrows<BusRequestError> { w.highlighting().await() }.code)
        w.client.close()
    }

    @Test
    fun whatIsAnnouncedBeforeTheReplyThatNamesTheJobIsGivenAfterIt() = runTest {
        // The reply that names the job is a second behind what is said of it.
        val w = World(this, wire = listOf(Delay(1_000)))
        val following = following(w.highlighting())
        w.announce(asQueued("job-2", "complete", 9))
        w.announce(queued("running", 2))
        w.announce(queued("complete", 3))
        runCurrent()
        assertEquals(emptyList<Job>(), following.seen)
        assertEquals(listOf("pending 1", "running 2", "complete 3"), following.said())
        w.client.close()
    }

    @Test
    fun aCopyNoLaterThanTheLastAndOneOfAnotherJobAreNotGiven() = runTest {
        val w = World(this)
        val following = following(w.highlighting())
        w.announce(queued("running", 3))
        w.announce(queued("running", 2))
        w.announce(queued("cancelled", 3))
        w.announce(asQueued("job-2", "failed", 9))
        w.announce(queued("complete", 4))
        assertEquals(listOf("pending 1", "running 3", "complete 4"), following.said())
        w.client.close()
    }

    @Test
    fun aJobThatFailedIsGivenAndThenItsFollowerFailsWithItsError() = runTest {
        val w = World(this)
        val following = following(w.highlighting())
        w.announce(queued("failed", 3, "error" to "the worker gave up", "failureClass" to "transient"))
        assertEquals(listOf("pending 1", "failed 3", "job.failed"), following.said())
        val failure = assertInstanceOf(JobError::class.java, following.failure)
        assertEquals(Triple("the worker gave up", JobId("job-1"), FailureClass.Transient), Triple(failure.message, failure.jobId, failure.failureClass))
        w.client.close()
    }

    @Test
    fun aJobThatWasCancelledIsGivenAndThenItsFollowerFails() = runTest {
        val w = World(this)
        val following = following(w.highlighting())
        w.announce(queued("cancelled", 2))
        assertEquals(listOf("pending 1", "cancelled 2", "job.cancelled"), following.said())
        assertEquals(JobId("job-1"), assertInstanceOf(JobError::class.java, following.failure).jobId)
        w.client.close()
    }

    @Test
    fun anAttemptThatFailedAndIsTriedAgainIsNoEnd() = runTest {
        val w = World(this)
        val following = following(w.highlighting())
        w.announce(queued("running", 2))
        w.announce(queued("pending", 3, "lastAttempt" to obj("attempt" to 1, "holder" to BOB, "endedAt" to "2026-10-01T00:00:20.000Z", "error" to "busy", "failureClass" to "transient")))
        w.announce(queued("running", 4))
        w.announce(queued("complete", 5))
        assertEquals(listOf("pending 1", "running 2", "pending 3", "running 4", "complete 5"), following.said())
        w.client.close()
    }

    /** Whoever has a job may need days for it, and one that waits may wait as long for somebody to take it. */
    @Test
    fun aFollowerWaitsForAsLongAsItsJobDoesAndAsksForNothing() = runTest {
        val w = World(this)
        val following = following(w.highlighting())
        advanceTimeBy(30.days)
        w.announce(queued("running", 2))
        advanceTimeBy(30.days)
        assertEquals(listOf("job:create"), w.transport.emitted.map { it.channel })
        w.announce(queued("complete", 3))
        assertEquals(listOf("pending 1", "running 2", "complete 3"), following.said())
        w.client.close()
    }

    // What may have been missed, and the ask for the job's status.

    @Test
    fun aRefusedAnnouncementHasTheStatusAskedForOnceTheJobIsNamed() = runTest {
        // Each reply takes a second.
        val w = World(this, listOf(queued("running", 2), queued("complete", 3)), listOf(Delay(1_000)))
        val following = following(w.highlighting())
        w.relayRefused()
        w.relayRefused()
        runCurrent()
        assertEquals(0, w.asked)
        advanceTimeBy(5_000)
        assertEquals(1, w.asked)
        w.relayRefused()
        assertEquals(listOf("pending 1", "running 2", "complete 3"), following.said())
        assertEquals(2, w.asked)
        w.client.close()
    }

    @Test
    fun anAskThatFailsWithACodeTheFollowRuleNamesIsMadeAgainAfterTheClientsWait() = runTest {
        val wait = 17_000L
        val w = World(this, listOf(queued("complete", 3)), timing = ClientTiming(jobAskAgainMs = wait))
        w.refuseTheFirstAsk(NOT_CONNECTED)
        val following = following(w.highlighting())
        val failed = currentTime
        w.reopen()
        assertEquals(listOf("pending 1", "complete 3"), following.said())
        assertEquals(2 to wait, w.asked to currentTime - failed)
        w.client.close()
    }

    @TestFactory
    fun anAskThatFailsWithAnyOtherCodeEndsTheFollowerWithItAndNotTheJob(): List<DynamicTest> = listOf(
        "bus.not-found" to NO_SUCH_JOB,
        "bus.not-registered" to obj("code" to "not-registered", "message" to "it has no such worker"),
        // A refusal that states no code.
        "bus.rejected" to obj("message" to "it could not be read"),
    ).map { (code, refusal) ->
        DynamicTest.dynamicTest(code) {
            runTest {
                val w = World(this)
                w.refuseTheFirstAsk(refusal)
                val following = following(w.highlighting())
                w.reopen()
                assertEquals(listOf("pending 1", code), following.said())
                runCurrent()
                assertEquals(1, w.asked)
                assertEquals(emptyList<JsonObject>(), w.sent("job:cancel-requested"))
                w.client.close()
            }
        }
    }

    @Test
    fun theQueueLettingGoOfTheJobHasItsStatusAskedForWhichEndsTheFollower() = runTest {
        val w = World(this)
        w.refuseTheFirstAsk(NO_SUCH_JOB)
        val following = following(w.highlighting())
        w.relay(obj("jobId" to "job-2"))
        runCurrent()
        assertEquals(0, w.asked)
        w.relay(obj("jobId" to "job-1"))
        assertEquals(listOf("pending 1", "bus.not-found"), following.said())
        w.client.close()
    }

    /**
     * A drop is noticed though it was over before the follower could see it,
     * when its stream was not open as it began as when it was: what was
     * published meanwhile never comes. A stream's first opening follows no drop.
     */
    @TestFactory
    fun aDropThatIsOverAtOnceHasTheStatusAskedForAndTheFirstOpeningDoesNot(): List<DynamicTest> = listOf(ConnectionState.Open, ConnectionState.Connecting).map { began ->
        DynamicTest.dynamicTest("begun ${began.value}") {
            runTest {
                val w = World(this, listOf(queued("running", 2), queued("complete", 3)))
                w.transport.setState(began)
                val following = following(w.highlighting())
                if (began != ConnectionState.Open) {
                    assertEquals(emptyList<JsonObject>(), w.sent("job:create"))
                    w.transport.setState(ConnectionState.Open)
                    runCurrent()
                }
                assertEquals(1 to 0, w.sent("job:create").size to w.asked)

                w.reopen()
                runCurrent()
                assertEquals(listOf(obj("jobId" to "job-1")), w.sent("job:status-requested"))

                w.reopen()
                assertEquals(listOf("pending 1", "running 2", "complete 3"), following.said())
                w.client.close()
            }
        }
    }

    @Test
    fun aDropBeforeTheJobIsNamedIsAskedAboutOnceItIs() = runTest {
        val w = World(this, listOf(queued("complete", 3)), listOf(Delay(1_000)))
        val following = following(w.highlighting())
        w.reopen()
        runCurrent()
        assertEquals(0, w.asked)
        assertEquals(listOf("pending 1", "complete 3"), following.said())
        assertEquals(1, w.asked)
        w.client.close()
    }

    // The end of a follower that is not its job's.

    /** An ask refused for now: the refusal is lost, or it arrives and the follower waits to ask again. */
    @TestFactory
    fun aFollowerAbandonedAsksNothingMoreAndLeavesNoReplyAwaited(): List<DynamicTest> = listOf(
        Triple("while its ask is unanswered", DropReply, 1),
        Triple("while it waits to ask again", Deliver, 0),
    ).map { (at, answered, awaited) ->
        DynamicTest.dynamicTest(at) {
            runTest {
                val w = World(this, wire = listOf(Deliver, answered))
                w.refuseTheFirstAsk(NOT_CONNECTED)
                val before = w.running()
                val following = following(w.highlighting())
                w.reopen()
                runCurrent()
                assertEquals(listOf(1, 1, awaited), listOf(following.seen.size, w.asked, w.transport.pendingReplies.size))

                following.abandon()
                runCurrent()
                assertEquals(emptyList<String>(), w.transport.pendingReplies)
                assertEquals(before, w.running())
                w.reopen()
                advanceTimeBy(1.hours)
                assertEquals(1, w.asked)
                assertEquals(emptyList<JsonObject>(), w.sent("job:cancel-requested"))
                w.client.close()
            }
        }
    }

    @Test
    fun aClientThatClosesEndsTheJobsItWasFollowing() = runTest {
        val w = World(this)
        w.transport.queueReply("job:create", listOf<JsonElement?>(asQueued("job-2", "pending", 1)))
        val read = following(w.highlighting())
        val awaited = started { runCatching { w.highlighting().await() }.exceptionOrNull() }
        w.client.close()
        assertEquals(listOf("pending 1", "bus.closed"), read.said())
        assertEquals("bus.closed", assertInstanceOf(BusRequestError::class.java, awaited.await()).code)
    }
}
