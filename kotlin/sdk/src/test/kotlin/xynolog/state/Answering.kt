package xynolog.state

import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import xynolog.channels.BRIDGED_CHANNELS
import xynolog.testing.Delay
import xynolog.testing.DropReply
import xynolog.testing.FaultyTransport
import xynolog.testing.REFUSE_UNSCRIPTED
import xynolog.testing.Respond
import kotlin.coroutines.CoroutineContext

/** How the gateway behind a case's transport answers what nothing was queued for (the table's `answers`). */
internal enum class Answers {
    /** Every request is refused at once. */
    REFUSES,

    /** Every request reaches the gateway, and its reply is lost on the way: a step answers instead. */
    NEVER,

    /** A job is created and is running; anything else is refused at once. */
    JOBS,
}

/** `job:create` answered with job-1, and its status asked answered running; anything else refused by name. */
private val JOBS = Respond { operation, payload ->
    when (operation) {
        "job:create" -> JsonObject(mapOf("jobId" to JsonPrimitive("job-1")))
        "job:status-requested" -> JsonObject(
            mapOf(
                "status" to JsonPrimitive("running"),
                "metadata" to JsonObject(
                    mapOf(
                        "id" to JsonPrimitive("job-1"),
                        "type" to JsonPrimitive("mark"),
                        "userId" to JsonPrimitive("did:web:example.org:users:alice"),
                        "created" to JsonPrimitive("2026-10-01T00:00:00.000Z"),
                        "revision" to JsonPrimitive(2),
                        "retryCount" to JsonPrimitive(0),
                        "maxRetries" to JsonPrimitive(1),
                    ),
                ),
                "params" to JsonObject(mapOf("resourceId" to JsonPrimitive("res-1"))),
                "startedAt" to JsonPrimitive("2026-10-01T00:00:01.000Z"),
                "progress" to JsonObject(emptyMap()),
            ),
        )
        else -> REFUSE_UNSCRIPTED.respond(operation, payload)
    }
}

/** Nothing: the reply is dropped on its way, and a step answers instead. */
private val NOBODY = Respond { _, _ -> null as JsonElement? }

/**
 * The transport a case of protocol/specs/src/client/state-units.json states, on the
 * case's clock: a `FaultyTransport` whose stream carries what a client's does,
 * the replies and the broadcasts and never the requests, answering as
 * `answers` says, `delayMs` after each request when the case says so.
 */
internal fun answering(answers: Answers, delayMs: Long?, clock: CoroutineContext): FaultyTransport = when (answers) {
    Answers.NEVER -> {
        check(delayMs == null) { "a transport that never answers holds no reply" }
        FaultyTransport(BRIDGED_CHANNELS, listOf(DropReply), NOBODY, clock)
    }
    Answers.REFUSES -> FaultyTransport(BRIDGED_CHANNELS, listOfNotNull(delayMs?.let(::Delay)), REFUSE_UNSCRIPTED, clock)
    Answers.JOBS -> FaultyTransport(BRIDGED_CHANNELS, listOfNotNull(delayMs?.let(::Delay)), JOBS, clock)
}
