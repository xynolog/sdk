package xynolog.jobs

import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.long
import xynolog.errors.TransportError
import xynolog.testing.Deliver
import xynolog.testing.FaultAction
import xynolog.testing.FaultyTransport
import xynolog.transport.Frame
import xynolog.transport.Refused
import xynolog.types.FrameRefusal
import xynolog.types.FrameRefusalReason
import xynolog.types.TraceCarrier
import kotlin.coroutines.CoroutineContext

private fun json(value: Any?): JsonElement = when (value) {
    null -> JsonNull
    is JsonElement -> value
    is String -> JsonPrimitive(value)
    is Number -> JsonPrimitive(value)
    is Boolean -> JsonPrimitive(value)
    is List<*> -> JsonArray(value.map(::json))
    else -> error("no JSON for $value")
}

internal fun obj(vararg members: Pair<String, Any?>): JsonObject = JsonObject(members.associate { (name, value) -> name to json(value) })

/** This with `members` stated, in place of what it stated of them. */
internal fun JsonObject.with(vararg members: Pair<String, Any?>): JsonObject = JsonObject(this + obj(*members))

/** This with none of `members`. */
internal fun JsonObject.without(vararg members: String): JsonObject = JsonObject(this - members.toSet())

/** A highlighting job's params. */
internal val HIGHLIGHTING_PARAMS: JsonObject = obj("motivation" to "highlighting")

/** A tagging job's params, as the caller sent them. */
internal val TAGGING_PARAMS: JsonObject = obj("motivation" to "tagging", "schemaId" to "legal-irac", "categories" to listOf("Issue"))

/** The params of a yield job that makes a resource, without the context it is made from, which stands beside the job. */
internal val GENERATION_PARAMS: JsonObject = obj("yields" to "resource", "title" to "A summary", "storageUri" to "file://summary.md")

/** A job somebody holds, in its first attempt, as the queue has it: a highlighting job, unless `params` says otherwise. */
internal fun running(jobId: String, jobType: String = "mark", metadata: JsonObject = obj(), params: JsonObject = HIGHLIGHTING_PARAMS): JsonObject = obj(
    "status" to "running",
    "metadata" to JsonObject(
        obj("id" to jobId, "type" to jobType, "userId" to "did:web:kb.example:users:u", "created" to "2026-01-01T00:00:00.000Z", "revision" to 2, "retryCount" to 0, "maxRetries" to 1) + metadata,
    ),
    "params" to JsonObject(obj("resourceId" to "res-1") + params),
    "attempt" to 1,
    "holder" to "did:web:kb.example:users:w",
    "startedAt" to "2026-01-01T00:00:01.000Z",
    "progress" to obj(),
    "heardAt" to "2026-01-01T00:00:01.000Z",
)

/**
 * A `mark` job of `motivation` that waits for somebody. It states less than the
 * spec has a tagging job state, on purpose: an announcement is compared with
 * what a worker takes as it came, so one this SDK could not type still wakes a
 * worker that takes it.
 */
internal fun waiting(motivation: String): JsonObject = obj(
    "status" to "pending",
    "metadata" to obj(
        "id" to "job-announced",
        "type" to "mark",
        "userId" to "did:web:kb.example:users:u",
        "created" to "2026-01-01T00:00:00.000Z",
        "revision" to 1,
        "retryCount" to 0,
        "maxRetries" to 1,
    ),
    "params" to obj("resourceId" to "res-9", "motivation" to motivation),
)

private const val ENDED_AT = "2026-01-01T00:00:09.000Z"

/** `job` as the queue has it once its attempt has `end`. */
internal fun ended(job: JsonObject, end: JsonObject): JsonObject {
    val metadata = job.getValue("metadata").jsonObject
    val over = job.without("heardAt", "worker").with("metadata" to metadata.with("revision" to metadata.getValue("revision").jsonPrimitive.long + 1))
    val stated = JsonObject(end.filterKeys { it in setOf("result", "error", "failureClass") })
    val outcome = end.getValue("outcome").jsonPrimitive.content
    return when {
        outcome == "completed" -> JsonObject(over + stated).with("status" to "complete", "completedAt" to ENDED_AT)
        outcome == "failed" -> JsonObject(over + stated).with("status" to "failed", "completedAt" to ENDED_AT)
        "cancelRequested" in job -> over.with("status" to "cancelled", "completedAt" to ENDED_AT)
        else -> over.without("startedAt", "progress", "attempt", "holder").with(
            "status" to "pending",
            "lastAttempt" to obj("attempt" to over.getValue("attempt"), "holder" to over.getValue("holder"), "endedAt" to ENDED_AT),
        )
    }
}

/** An annotation as the wire carries one: already made, with its id. */
internal fun annotation(id: String): JsonObject = obj(
    "@context" to "http://www.w3.org/ns/anno.jsonld",
    "type" to "Annotation",
    "id" to id,
    "motivation" to "highlighting",
    "target" to obj("source" to "res-1", "selector" to obj("type" to "TextQuoteSelector", "exact" to "the words of $id")),
    "created" to "2026-01-01T00:00:00.000Z",
)

/**
 * A stand-in for the dispatcher and the record, over a `FaultyTransport` whose
 * stream names `channels`. What a claim is offered is held by the worker that
 * claimed it until its end is said, and each list of a client's workers is
 * answered with what is held. The record acknowledges every commit. Whether an
 * answer arrives is the wire's: `wire` says what befalls the reply to each
 * request in turn, and every one after those is delivered. Replies come a turn
 * after the request, on `clock`.
 */
internal class Desk(clock: CoroutineContext, channels: Collection<String>, wire: List<FaultAction> = emptyList()) {
    private val offered = ArrayDeque<JsonObject>()
    private val held = mutableListOf<JsonObject>()

    /** How each attempt's end was answered, by its job's id. */
    private val over = mutableMapOf<String, JsonObject>()
    private val refusals = mutableMapOf<String, ArrayDeque<JsonObject?>>()

    /** The failures the emits of commits meet first, in order: none of them reaches the record. */
    val commitEmitFailures = ArrayDeque<TransportError>()

    val transport = FaultyTransport(channels, wire + List(64) { Deliver }, ::answer, clock).also { it.refuseWhen(::refusal) }

    /** The next claims are answered with `jobs`, each with one: none is pending once they are spent. */
    fun offer(vararg jobs: JsonObject): Unit = jobs.forEach { offerReply(obj("job" to it)) }

    /** The next claim is answered with `reply`. */
    fun offerReply(reply: JsonObject) {
        offered += reply
    }

    /** `job` runs, whoever has it. */
    fun hold(job: JsonObject) {
        held.removeAll { idOf(it) == idOf(job) }
        held += job
    }

    /** The next requests of `operation` are answered with `failures`, each with one: null in the place of one that is answered. */
    fun refuse(operation: String, vararg failures: JsonObject?) {
        refusals.getOrPut(operation) { ArrayDeque() } += failures
    }

    /** The queue says how `job` stands, to everyone. */
    fun announce(job: JsonObject): Unit = relay(obj("jobId" to idOf(job), "job" to job))

    /** An announcement as the gateway relays it. */
    fun relay(announcement: JsonObject): Unit = transport.deliver(Frame("job:announce", announcement))

    /** What a worker's transport delivers in place of an announcement it could not read: one whose payload is no object. */
    fun relayRefused(): Unit =
        transport.deliver(Refused(FrameRefusal(channel = "job:announce", member = "payload", reason = FrameRefusalReason.Malformed, payload = JsonPrimitive("job-8"))))

    /** Answer the first claim by hand with `job`, in the trace `arrivedIn`: the wire dropped the dispatcher's own answer. */
    fun answerFirstClaim(job: JsonObject, arrivedIn: TraceCarrier?) {
        val claim = requested("job:claim").first()
        val taken = job.with("worker" to claim.payload.getValue("worker"))
        hold(taken)
        transport.deliver(Frame("job:claimed", obj("response" to obj("job" to taken)), claim.correlationId, trace = arrivedIn))
    }

    /** Every frame sent on `channel` so far, in order, as it was sent. */
    fun requested(channel: String): List<Frame> = transport.emitted.filter { it.channel == channel }

    /** What was said on `channel`, in order. */
    fun sent(channel: String): List<JsonObject> = requested(channel).map { it.payload }

    /** Every list of the client's workers sent so far. */
    val listed: List<JsonObject> get() = sent("job:register-workers")

    /** Every claim sent so far. */
    val claimed: List<JsonObject> get() = sent("job:claim")

    /** Every end said so far. */
    val settled: List<JsonObject> get() = sent("job:settle")

    /** Everything said of a job, in order: what it reached, and its end. */
    fun said(): List<Pair<String, JsonObject>> =
        transport.emitted.filter { it.channel in setOf("job:report-progress", "job:checkpoint", "job:settle") }.map { it.channel to it.payload }

    /** The channel of everything sent so far, in order. */
    fun order(): List<String> = transport.emitted.map { it.channel }

    private fun idOf(job: JsonObject): String = job.getValue("metadata").jsonObject.getValue("id").jsonPrimitive.content

    /** Asked first of every request, as it is sent. */
    private fun refusal(operation: String, payload: JsonObject): JsonObject? = refusals[operation]?.removeFirstOrNull()
        ?: if (operation == "job:claim" && offered.isEmpty()) obj("message" to "No pending job matches", "code" to "none-pending") else null

    private fun answer(operation: String, payload: JsonObject): JsonElement {
        fun named(): JsonObject? = held.find { idOf(it) == payload.getValue("jobId").jsonPrimitive.content }
        return when (operation) {
            "job:register-workers" -> obj("held" to held.map { obj("jobId" to idOf(it), "worker" to it.getValue("worker"), "attempt" to it.getValue("attempt")) })
            "job:claim" -> {
                val reply = offered.removeFirst()
                val job = (reply["job"] as? JsonObject)?.with("worker" to payload.getValue("worker")) ?: return reply
                if ((job["metadata"] as? JsonObject)?.containsKey("id") == true && "attempt" in job) hold(job)
                reply.with("job" to job)
            }
            // An end that was answered already is answered alike.
            "job:settle" -> over.getOrPut(payload.getValue("jobId").jsonPrimitive.content) {
                val job = checkNotNull(named()) { "nobody holds the job of $payload" }
                held -= job
                obj("accepted" to true, "job" to ended(job, payload))
            }
            "job:status-requested" -> checkNotNull(named()) { "nobody holds the job of $payload" }
            "mark:commit" -> {
                commitEmitFailures.removeFirstOrNull()?.let { throw it }
                val ids = payload.getValue("annotations").jsonArray.map { it.jsonObject.getValue("id") }
                obj("persisted" to ids.size, "annotationIds" to ids)
            }
            else -> error("nothing is scripted to answer $operation")
        }
    }
}
