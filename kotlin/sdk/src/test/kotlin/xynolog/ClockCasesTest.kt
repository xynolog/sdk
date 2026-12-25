@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.cancel
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.put
import kotlinx.serialization.serializer
import okhttp3.Request
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import org.junit.jupiter.api.assertThrows
import xynolog.bus.Operations
import xynolog.bus.request
import xynolog.cache.Cache
import xynolog.cache.CachePersister
import xynolog.cache.CacheRefreshTrigger
import xynolog.channels.BRIDGED_CHANNELS
import xynolog.discovery.DiscoveryTransport
import xynolog.discovery.subscribeDiscovery
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.errors.TransportError
import xynolog.errors.XynologError
import xynolog.http.AgentToken
import xynolog.http.GET_CURRENT_USER
import xynolog.http.HttpTransport
import xynolog.http.SecretCredential
import xynolog.http.ServiceToken
import xynolog.http.signInDevice
import xynolog.identifiers.JobId
import xynolog.jobs.JOB_CLAIM_CHANNELS
import xynolog.jobs.running
import xynolog.live.KbWorld
import xynolog.live.RESOURCE
import xynolog.live.event
import xynolog.protocoldata.ClientClockCasesCasesItem
import xynolog.protocoldata.ClientClockCasesCounted
import xynolog.protocoldata.ClientClockCasesGiven
import xynolog.protocoldata.ClientClockCasesItemStepsItem
import xynolog.protocoldata.ClientClockCasesPassPass
import xynolog.protocoldata.ClientClockCasesStepsItem
import xynolog.protocoldata.ClientClockCasesSubject
import xynolog.protocoldata.ProtocolData
import xynolog.session.TARGET
import xynolog.session.XynologSession
import xynolog.session.alice
import xynolog.session.token
import xynolog.signin.MemorySignIn
import xynolog.signin.SCRIPT_CLIENT_ID
import xynolog.testing.FaultyTransport
import xynolog.testing.REFUSE_UNSCRIPTED
import xynolog.testing.Respond
import xynolog.transport.Frame
import xynolog.types.AccessToken
import xynolog.types.ClaimOptions
import xynolog.types.ConnectionState
import xynolog.types.DiscoveredKB
import xynolog.types.DiscoveryManaged
import xynolog.types.DiscoveryRead
import xynolog.types.DiscoveryUnchanged
import xynolog.types.HighlightingJobParams
import xynolog.types.Job
import xynolog.types.JobFilter
import xynolog.types.JobProgress
import xynolog.types.RetryBudget
import xynolog.types.StoredSession
import xynolog.types.wireJson
import java.net.ConnectException
import kotlin.random.Random
import kotlin.time.TimeSource

private val CASES: List<ClientClockCasesCasesItem> = ProtocolData.clientClockCases(PROTOCOL).cases

// ── Durations ───────────────────────────────────────────────────────────

/** A timing protocol/specs/src/client/timing.json names, as this SDK keeps it: a row, or a retry budget's member after a `.`. */
private fun timingMs(name: String): Long {
    val parts = name.split('.')
    val kept = timingRow(parts[0])
    return when (parts.size) {
        1 -> (kept as Number).toLong()
        2 -> RetryBudget::class.java.getMethod("get" + parts[1].replaceFirstChar(Char::uppercaseChar)).invoke(kept) as Long
        else -> throw AssertionError("$name names no timing")
    }
}

/** A duration as the table states it: milliseconds, or a timing scaled by `times` and moved by `plusMs`, a whole number of milliseconds either way. */
private fun durationMs(value: ClientClockCasesPassPass): Long = when (value) {
    is ClientClockCasesPassPass.Integer -> value.value
    is ClientClockCasesPassPass.Object -> {
        val stated = value.value
        val scaled = timingMs(stated.timing) * (stated.times ?: 1.0) + (stated.plusMs ?: 0)
        if (scaled != Math.floor(scaled)) throw AssertionError("$stated is not a whole number of milliseconds")
        scaled.toLong()
    }
}

// ── Where a case is played ──────────────────────────────────────────────

/**
 * Where a case is played: a dispatcher on the test's scheduler, which every
 * subject is made with, the scheduler's clock, and the work the subject sets
 * going. What the subject holds is closed when the case ends, its work
 * cancelled first.
 */
private class Bench(val test: TestScope) {
    val context = StandardTestDispatcher(test.testScheduler)
    val clock: TimeSource = test.testScheduler.timeSource
    val work = CoroutineScope(SupervisorJob() + context)
    private val holding = mutableListOf<AutoCloseable>()

    fun <T : AutoCloseable> held(it: T): T = it.also { holding += it }

    fun close() {
        work.cancel()
        holding.asReversed().forEach { it.close() }
        test.runCurrent()
    }
}

/** A random source whose every draw is the lowest it can give: the equal jitter of a step is half the step. */
private object LowestDraw : Random() {
    override fun nextBits(bitCount: Int): Int = 0
}

/** What a case drives: what it counts, and its action, when it has one. */
private class Subject(val counted: () -> Int, val act: (suspend () -> Unit)?)

/** How many of the values `told` gives, from the case's start, `counts` holds of. */
private fun <T> tally(bench: Bench, told: kotlinx.coroutines.flow.Flow<T>, counts: (T) -> Boolean): () -> Int {
    var seen = 0
    bench.work.launch { told.collect { if (counts(it)) seen += 1 } }
    return { seen }
}

// ── A gateway ───────────────────────────────────────────────────────────

private const val GATEWAY = "http://localhost:4000"
private const val SUBSCRIBE = "/bus/subscribe"
private const val EMIT = "/bus/emit"
private const val HEALTH = "/api/health"

/** How a gateway answers a subscribe: with a stream it holds open, with a 503, or never. */
private enum class Streams { HOLDS, REFUSES, NEVER }

/**
 * A gateway in this process. It answers a subscribe as `streams` says, refuses what `refused` names with a 503, never
 * answers what `unanswered` names, and counts what it is asked. Its refusals carry a `Retry-After` of
 * `retryAfterSeconds`, when it states one.
 */
private class Gateway(
    private val streams: Streams,
    private val retryAfterSeconds: Long?,
    private val unanswered: Set<String>,
    private val refused: Set<String> = emptySet(),
) {
    private val asked = mutableMapOf<String, Int>()

    /** How many of the streams it held open their readers have closed. */
    var closed = 0
        private set

    /** How many requests of `path` it has been asked. */
    fun asked(path: String): Int = asked.getOrDefault(path, 0)

    private fun answer(request: Request): Reply? {
        val path = request.url.encodedPath
        asked.merge(path, 1, Int::plus)
        if (path in unanswered) return null
        if (path in refused) return refusal()
        if (path != SUBSCRIBE) throw AssertionError("the gateway was asked ${request.method} $path, which this subject does not have it answer")
        return when (streams) {
            Streams.HOLDS -> Reply(200, mapOf("content-type" to listOf("text/event-stream")), "") { closed += 1 }
            Streams.REFUSES -> refusal()
            Streams.NEVER -> null
        }
    }

    private fun refusal() = Reply(
        503,
        if (retryAfterSeconds == null) mapOf("content-type" to listOf("application/json")) else mapOf("content-type" to listOf("application/json"), "retry-after" to listOf("$retryAfterSeconds")),
        """{"error":"The gateway is not ready"}""",
        null,
    )

    /** A transport to this gateway, holding a token, so its stream is set going. */
    fun transport(bench: Bench): HttpTransport = bench.held(
        HttpTransport(GATEWAY, MutableStateFlow<String?>("a-token"), BRIDGED_CHANNELS, TransportTiming(), http = network(::answer), context = bench.context, clock = bench.clock, random = LowestDraw),
    )
}

private fun retryAfter(given: ClientClockCasesGiven?): Long? = given?.retryAfterSeconds

private suspend fun refusedStream(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val gateway = Gateway(Streams.REFUSES, retryAfter(given), emptySet())
    gateway.transport(bench)
    return Subject({ gateway.asked(SUBSCRIBE) }, null)
}

private suspend fun unansweredStream(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val gateway = Gateway(Streams.NEVER, null, emptySet())
    gateway.transport(bench)
    return Subject({ gateway.asked(SUBSCRIBE) }, null)
}

private suspend fun degradedStream(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val transport = Gateway(Streams.REFUSES, retryAfter(given), emptySet()).transport(bench)
    return Subject(tally(bench, transport.state) { it == ConnectionState.Degraded }, null)
}

private suspend fun scopeTaken(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val gateway = Gateway(Streams.HOLDS, null, emptySet())
    val transport = gateway.transport(bench)
    return Subject({ gateway.asked(SUBSCRIBE) }, { bench.held(transport.subscribeToResource(RESOURCE)) })
}

private suspend fun scopeLetGo(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val gateway = Gateway(Streams.HOLDS, null, emptySet())
    val transport = gateway.transport(bench)
    bench.test.runCurrent()
    assertEquals(ConnectionState.Open, transport.state.value, "the stream opened")
    val hold = bench.held(transport.subscribeToResource(RESOURCE))
    return Subject({ gateway.asked(SUBSCRIBE) }, { hold.close() })
}

private suspend fun handoffLinger(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val gateway = Gateway(Streams.HOLDS, null, emptySet())
    val transport = gateway.transport(bench)
    return Subject({ gateway.closed }, { bench.held(transport.subscribeToResource(RESOURCE)) })
}

private suspend fun unansweredRequest(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val transport = Gateway(Streams.HOLDS, null, setOf(HEALTH)).transport(bench)
    val asked = bench.work.async { transport.healthCheck() }
    return Subject(
        {
            if (!asked.isCompleted) {
                0
            } else {
                val failure = asked.getCompletionExceptionOrNull()
                assertTrue(failure is TransportError && failure.status == null, "the health check ended otherwise: $failure")
                1
            }
        },
        null,
    )
}

private suspend fun unansweredEmit(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val gateway = Gateway(Streams.HOLDS, null, setOf(EMIT))
    val transport = gateway.transport(bench)
    // Its attempts are cut, with the subject's work, before the transport closes.
    bench.work.launch { transport.emit("beckon:hover", JsonObject(mapOf("annotationId" to JsonPrimitive("ann-1"))), null, null) }
    return Subject({ gateway.asked(EMIT) }, null)
}

/** A bus request of a resource's events, made as the case begins, over a gateway that holds its stream open and refuses every emit. */
private fun refusedRequest(given: ClientClockCasesGiven?, bench: Bench): Pair<Gateway, Deferred<JsonObject>> {
    val gateway = Gateway(Streams.HOLDS, retryAfter(given), emptySet(), refused = setOf(EMIT))
    val transport = gateway.transport(bench)
    val payload = JsonObject(mapOf("resourceId" to JsonPrimitive(RESOURCE.value)))
    return gateway to bench.work.async { request(transport, Operations.BROWSE_EVENTS_REQUESTED, payload, ClientTiming().busRequestTimeoutMs, bench.clock) }
}

private suspend fun refusedBusRequest(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val (gateway, asked) = refusedRequest(given, bench)
    return Subject(
        {
            // How it fails is what timedOutBusRequest counts.
            assertTrue(!asked.isCompleted || asked.getCompletionExceptionOrNull() != null, "the request was answered")
            gateway.asked(EMIT)
        },
        null,
    )
}

private suspend fun timedOutBusRequest(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val (_, asked) = refusedRequest(given, bench)
    return Subject(
        {
            if (!asked.isCompleted) {
                0
            } else {
                val failure = asked.getCompletionExceptionOrNull()
                assertTrue(failure is BusRequestError && failure.reason == BusRequestErrorCode.Timeout, "the request ended otherwise: $failure")
                1
            }
        },
        null,
    )
}

// ── An issuer ───────────────────────────────────────────────────────────

private const val ISSUER = "http://issuer.test/realms/xynolog"

/**
 * A knowledge base that trusts an issuer, and the issuer, in this process:
 * what a device grant asks. It mints a code that lives 900 seconds, with the
 * interval the case states, and answers each ask of its token endpoint with
 * the next of `answers`, the last repeating.
 */
private class Issuer(private val intervalSeconds: Long?, private val answers: List<String>) {
    var tokenAsks = 0
        private set

    fun answer(request: Request): Reply {
        val where = request.url.newBuilder().query(null).build().toString()
        return when (where) {
            "$GATEWAY/.well-known/oauth-protected-resource" -> json(
                200,
                buildJsonObject {
                    put("resource", GATEWAY)
                    put("authorization_servers", JsonArray(listOf(JsonPrimitive(ISSUER))))
                    put("bearer_methods_supported", JsonArray(listOf(JsonPrimitive("header"))))
                },
            )
            "$ISSUER/.well-known/openid-configuration" -> json(
                200,
                buildJsonObject {
                    put("issuer", ISSUER)
                    put("authorization_endpoint", "$ISSUER/auth")
                    put("token_endpoint", "$ISSUER/token")
                    put("device_authorization_endpoint", "$ISSUER/device")
                },
            )
            "$ISSUER/device" -> json(
                200,
                buildJsonObject {
                    put("device_code", "the-device-code")
                    put("user_code", "WDJB-MJHT")
                    put("verification_uri", "http://issuer.test/device")
                    put("expires_in", 900)
                    if (intervalSeconds != null) put("interval", intervalSeconds)
                },
            )
            "$ISSUER/token" -> {
                val said = answers[minOf(tokenAsks, answers.lastIndex)]
                tokenAsks += 1
                json(400, buildJsonObject { put("error", said) })
            }
            else -> throw AssertionError("the issuer was asked ${request.method} $where, which a device grant does not ask")
        }
    }
}

private suspend fun deviceGrant(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val issuer = Issuer(given?.intervalSeconds, checkNotNull(given?.answers) { "a device grant's case states what its issuer answers" })
    bench.work.launch { signInDevice(TARGET, MemorySignIn(), TransportTiming(), network(issuer::answer), bench.clock) {} }
    return Subject({ issuer.tokenAsks }, null)
}

// ── A session ───────────────────────────────────────────────────────────

private suspend fun renewal(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val lifetime = checkNotNull(given?.lifetimeSeconds) { "a renewal's case states its tokens' lifetime" }
    var renewals = 0
    val gateway = Recording()
    val client = bench.held(XynologClient(gateway, gateway, gateway, ClientTiming(), null, bench.context, bench.clock))
    val kept = MemorySignIn(StoredSession(AccessToken(token(lifetime, 0)), "a-refresh-token", SCRIPT_CLIENT_ID, "$ISSUER/token", null, null))
    val renew: suspend (String?) -> String? = {
        renewals += 1
        token(lifetime, renewals)
    }
    val session = bench.held(XynologSession(TARGET, client, MutableStateFlow(null), kept, renew, { alice }, null, LowestDraw, TransportTiming()))
    session.start()
    return Subject({ renewals }, null)
}

// ── An agent's sign-in ──────────────────────────────────────────────────

/** An agent's issuer's discovery document, which names its token endpoint. */
private fun issuerConfiguration(): Reply = json(
    200,
    buildJsonObject {
        put("issuer", ISSUER)
        put("token_endpoint", "$ISSUER/token")
    },
)

/** An agent's issuer's grant of its `n`th token, issued now, by the wall clock, and living an hour. */
private fun granted(n: Int): Reply = json(
    200,
    buildJsonObject {
        put("access_token", token(3600, n))
        put("token_type", "Bearer")
        put("expires_in", 3600)
    },
)

/**
 * An agent's issuer and gateway, in this process. The issuer grants a token
 * that lives an hour, or answers each grant with `grantStatus`; the gateway
 * answers who the agent is with `namingStatus`, or cannot be reached when
 * `unreachable`. It counts the requests the sign-in sends to either, a
 * connection it tried among them.
 */
private class AgentServers(private val grantStatus: Int?, private val namingStatus: Int?, private val unreachable: Boolean) {
    var sent = 0
        private set

    fun answer(request: Request): Reply {
        val where = request.url.newBuilder().query(null).build().toString()
        return when (where) {
            "$ISSUER/.well-known/openid-configuration" -> issuerConfiguration()
            "$ISSUER/token" -> {
                sent += 1
                if (grantStatus == null) {
                    granted(sent)
                } else {
                    json(grantStatus, buildJsonObject { put("error", "temporarily_unavailable") })
                }
            }
            "$GATEWAY${GET_CURRENT_USER.path}" -> {
                sent += 1
                if (unreachable) throw ConnectException("the gateway cannot be reached")
                json(namingStatus ?: throw AssertionError("the gateway was asked after a refused grant"), JsonObject(emptyMap()))
            }
            else -> throw AssertionError("the agent's sign-in asked ${request.method} $where, which it does not ask")
        }
    }
}

/** An agent's sign-in at `servers`, set going as the case begins. Every way it ends here is a failure, thrown to its caller. */
private fun agentSignIn(servers: AgentServers, bench: Bench): Subject {
    val network = network(servers::answer)
    val service = ServiceToken(SecretCredential(ISSUER, "smelter", "a-client-secret"), TransportTiming(), network, bench.context, bench.clock)
    val agent = bench.held(AgentToken(GATEWAY, service, TransportTiming(), network, bench.context, LowestDraw))
    val signingIn = bench.work.async { agent.signIn() }
    return Subject(
        {
            if (signingIn.isCompleted) {
                val failure = signingIn.getCompletionExceptionOrNull()
                assertTrue(failure is XynologError, "the sign-in ended otherwise: $failure")
            }
            servers.sent
        },
        null,
    )
}

private fun status(given: ClientClockCasesGiven?): Int = checkNotNull(given?.status) { "the case states the status it is answered with" }.toInt()

private suspend fun refusedAgentSignIn(given: ClientClockCasesGiven?, bench: Bench): Subject = agentSignIn(AgentServers(null, status(given), false), bench)

private suspend fun unreachableAgentSignIn(given: ClientClockCasesGiven?, bench: Bench): Subject = agentSignIn(AgentServers(null, null, true), bench)

private suspend fun refusedAgentGrant(given: ClientClockCasesGiven?, bench: Bench): Subject = agentSignIn(AgentServers(status(given), null, false), bench)

// ── One account's token ─────────────────────────────────────────────────

/**
 * An account's issuer and its agent's gateway, in this process. The issuer
 * grants another token each time it is asked, and counts its grants; the
 * gateway names the agent.
 */
private class AccountServers {
    var grants = 0
        private set

    fun answer(request: Request): Reply {
        val where = request.url.newBuilder().query(null).build().toString()
        return when (where) {
            "$ISSUER/.well-known/openid-configuration" -> issuerConfiguration()
            "$ISSUER/token" -> {
                grants += 1
                granted(grants)
            }
            "$GATEWAY${GET_CURRENT_USER.path}" -> json(
                200,
                buildJsonObject {
                    put("did", "did:web:example.org:agents:smelter")
                    put("email", JsonNull)
                    put("name", "Smelter")
                    put("image", JsonNull)
                    put("domain", "example.org")
                },
            )
            else -> throw AssertionError("the account's clients asked ${request.method} $where, which they do not ask")
        }
    }
}

/** The account's one `ServiceToken`, which the case asks as the account's second client, and an agent made with it, signed in, over `servers`. */
private suspend fun signedIn(servers: AccountServers, bench: Bench): Pair<ServiceToken, AgentToken> {
    val network = network(servers::answer)
    val service = ServiceToken(SecretCredential(ISSUER, "smelter", "a-client-secret"), TransportTiming(), network, bench.context, bench.clock)
    val agent = bench.held(AgentToken(GATEWAY, service, TransportTiming(), network, bench.context, LowestDraw))
    agent.signIn()
    return service to agent
}

private suspend fun sharedAccountToken(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val servers = AccountServers()
    val (service, _) = signedIn(servers, bench)
    return Subject({ servers.grants }, { service.token() })
}

private suspend fun refusedAccountToken(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val servers = AccountServers()
    val (service, agent) = signedIn(servers, bench)
    var holding = service.token()
    return Subject(
        { servers.grants },
        {
            val refused = holding
            coroutineScope {
                val agentRenewed = async { agent.refresh(agent.token.value) }
                val renewed = async { service.renew(refused) }
                agentRenewed.await()
                holding = renewed.await()
            }
            service.renew(refused)
        },
    )
}

// ── A worker's claims ───────────────────────────────────────────────────

private val MARK_JOBS: List<JobFilter> = wireJson.decodeFromString(ListSerializer(serializer<JobFilter>()), """[{"jobType":"mark","params":{"motivation":"highlighting"}}]""")

private suspend fun heldJobStall(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val dispatcher = Respond { operation, payload -> if (operation == "job:claim") running("job-1") else REFUSE_UNSCRIPTED.respond(operation, payload) }
    val transport = bench.held(FaultyTransport(JOB_CLAIM_CHANNELS, emptyList(), dispatcher, bench.context))
    val gateway = Recording()
    val client = bench.held(XynologClient(transport, gateway, gateway, ClientTiming(), null, bench.context, bench.clock))
    val claims = client.job.claim(ClaimOptions(MARK_JOBS))
    val claiming = bench.work.async { claims.next() }
    bench.test.runCurrent()
    val job = claiming.getCompleted() ?: throw AssertionError("the claims ended before they held a job")
    return Subject(tally(bench, claims.stalled()) { true }, { job.progress(JobProgress(percentage = 50.0)) })
}

// ── Discovery ───────────────────────────────────────────────────────────

private val MANAGED = DiscoveryManaged(
    kbs = listOf(wireJson.decodeFromString(DiscoveredKB.serializer(), """{"host":"localhost","port":4000,"placement":"local","managedBy":"xynolog-launcher","did":"did:web:example.org:kb-a"}""")),
)

/** A launcher's document: one managed knowledge base at the first read, and unchanged at every read after it. */
private class LauncherDocument : DiscoveryTransport {
    var reads = 0
        private set

    override suspend fun read(): DiscoveryRead {
        reads += 1
        return if (reads == 1) MANAGED else DiscoveryUnchanged()
    }
}

private suspend fun discovery(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val document = LauncherDocument()
    val changes = bench.held(subscribeDiscovery(document, Timings.DISCOVERY_INTERVAL_MS))
    bench.work.launch { changes.collect {} }
    return Subject({ document.reads }, null)
}

// ── A client's queries and caches ───────────────────────────────────────

private suspend fun invalidationWindow(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val world = KbWorld(bench.context, bench.clock, ClientTiming().invalidationWindowMs)
    bench.held(AutoCloseable { world.close() })
    world.watch(world.client.browse.events(RESOURCE))
    return Subject({ world.kb.askedFor("browse:events-requested").size }, { world.kb.deliver(event(CacheRefreshTrigger.MarkAdded)) })
}

/** A cache's storage: it keeps nothing to begin with, and records each save. */
private class Saves : CachePersister<String, Int> {
    val saved = mutableListOf<Map<String, String>>()

    override fun load(): Map<String, Int>? = null

    override fun written(key: String, value: Int): String = value.toString()

    override fun save(entries: Map<String, String>) {
        saved += entries
    }
}

private suspend fun saveDebounce(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val saves = Saves()
    val cache = bench.held(Cache<String, Int>({ key -> throw AssertionError("a cache that is only written fetched $key") }, saves, bench.context))
    var changes = 0
    return Subject(
        { saves.saved.size },
        {
            changes += 1
            cache.set("a key", changes)
        },
    )
}

private val JOB_RUNNING: JsonElement =
    Json.parseToJsonElement("""{"status":"running","metadata":{"id":"job-1","type":"mark","userId":"did:web:example.org:users:alice","created":"2026-10-01T00:00:00.000Z","revision":2,"retryCount":0,"maxRetries":1},"params":{"resourceId":"res-1"},"startedAt":"2026-10-01T00:00:01.000Z","progress":{}}""")

private val PROGRESSED: JsonObject =
    Json.parseToJsonElement("""{"resourceId":"res-1","jobId":"job-1","jobType":"mark","percentage":10,"progress":{"percentage":10}}""").jsonObject

private suspend fun jobFollower(given: ClientClockCasesGiven?, bench: Bench): Subject {
    // A job queue with one job, `job-1`, which it creates when asked and says is running whenever it is asked.
    val queue = Respond { operation, payload ->
        when (operation) {
            "job:create" -> JsonObject(mapOf("jobId" to JsonPrimitive("job-1")))
            "job:status-requested" -> JOB_RUNNING
            else -> REFUSE_UNSCRIPTED.respond(operation, payload)
        }
    }
    val transport = bench.held(FaultyTransport(BRIDGED_CHANNELS, emptyList(), queue, bench.context))
    val gateway = Recording()
    val client = bench.held(XynologClient(transport, gateway, gateway, ClientTiming(), null, bench.context, bench.clock))
    bench.work.launch { client.mark.delegate(RESOURCE, HighlightingJobParams()).collect {} }
    return Subject({ transport.requestLog.count { it.channel == "job:status-requested" } }, { transport.deliver(Frame("job:report-progress", PROGRESSED)) })
}

/** A client's poll of `job-1`, naming no interval and no limit, over a job queue that says the job is running whenever it is asked. */
private fun jobPolled(bench: Bench): Pair<FaultyTransport, Deferred<Job>> {
    val queue = Respond { operation, payload -> if (operation == "job:status-requested") JOB_RUNNING else REFUSE_UNSCRIPTED.respond(operation, payload) }
    val transport = bench.held(FaultyTransport(BRIDGED_CHANNELS, emptyList(), queue, bench.context))
    val gateway = Recording()
    val client = bench.held(XynologClient(transport, gateway, gateway, ClientTiming(), null, bench.context, bench.clock))
    return transport to bench.work.async { client.job.pollUntilComplete(JobId("job-1")) }
}

private suspend fun jobPoll(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val (transport, _) = jobPolled(bench)
    return Subject({ transport.requestLog.count { it.channel == "job:status-requested" } }, null)
}

private suspend fun jobPollTimeout(given: ClientClockCasesGiven?, bench: Bench): Subject {
    val (_, polling) = jobPolled(bench)
    return Subject(
        {
            if (!polling.isCompleted) {
                0
            } else {
                val failure = polling.getCompletionExceptionOrNull()
                assertTrue(failure is BusRequestError && failure.reason == BusRequestErrorCode.Timeout, "the poll ended otherwise: $failure")
                1
            }
        },
        null,
    )
}

/** How this SDK builds each subject the table names. */
private val SUBJECTS: Map<ClientClockCasesSubject, suspend (ClientClockCasesGiven?, Bench) -> Subject> = mapOf(
    ClientClockCasesSubject.RefusedStream to ::refusedStream,
    ClientClockCasesSubject.UnansweredStream to ::unansweredStream,
    ClientClockCasesSubject.DegradedStream to ::degradedStream,
    ClientClockCasesSubject.ScopeTaken to ::scopeTaken,
    ClientClockCasesSubject.ScopeLetGo to ::scopeLetGo,
    ClientClockCasesSubject.HandoffLinger to ::handoffLinger,
    ClientClockCasesSubject.Renewal to ::renewal,
    ClientClockCasesSubject.DeviceGrant to ::deviceGrant,
    ClientClockCasesSubject.HeldJobStall to ::heldJobStall,
    ClientClockCasesSubject.Discovery to ::discovery,
    ClientClockCasesSubject.InvalidationWindow to ::invalidationWindow,
    ClientClockCasesSubject.SaveDebounce to ::saveDebounce,
    ClientClockCasesSubject.JobFollower to ::jobFollower,
    ClientClockCasesSubject.UnansweredRequest to ::unansweredRequest,
    ClientClockCasesSubject.UnansweredEmit to ::unansweredEmit,
    ClientClockCasesSubject.RefusedBusRequest to ::refusedBusRequest,
    ClientClockCasesSubject.TimedOutBusRequest to ::timedOutBusRequest,
    ClientClockCasesSubject.JobPoll to ::jobPoll,
    ClientClockCasesSubject.JobPollTimeout to ::jobPollTimeout,
    ClientClockCasesSubject.RefusedAgentSignIn to ::refusedAgentSignIn,
    ClientClockCasesSubject.UnreachableAgentSignIn to ::unreachableAgentSignIn,
    ClientClockCasesSubject.RefusedAgentGrant to ::refusedAgentGrant,
    ClientClockCasesSubject.SharedAccountToken to ::sharedAccountToken,
    ClientClockCasesSubject.RefusedAccountToken to ::refusedAccountToken,
)

// ── A case, played ──────────────────────────────────────────────────────

private fun perform(bench: Bench, subject: Subject, step: ClientClockCasesStepsItem) {
    val test = bench.test
    when (step) {
        is ClientClockCasesStepsItem.String -> when (step.value) {
            ClientClockCasesItemStepsItem.Settle -> test.runCurrent()
            ClientClockCasesItemStepsItem.Act -> {
                val act = subject.act ?: throw AssertionError("the subject has no action")
                val acting = bench.work.async { act() }
                test.runCurrent()
                if (!acting.isCompleted) throw AssertionError("the action did not end without the clock moving")
                acting.getCompleted()
            }
        }
        is ClientClockCasesStepsItem.Pass -> {
            test.runCurrent()
            test.advanceTimeBy(durationMs(step.value.pass))
            test.runCurrent()
        }
        is ClientClockCasesStepsItem.Counted -> {
            test.runCurrent()
            val expected = step.value.counted
            val counted = subject.counted()
            if (counted.toLong() != expected) throw AssertionError("counted $counted, not $expected")
        }
    }
}

private fun play(case: ClientClockCasesCasesItem) = runTest {
    val bench = Bench(this)
    try {
        val subject = SUBJECTS.getValue(case.subject)(case.given, bench)
        for ((at, step) in case.steps.withIndex()) {
            try {
                perform(bench, subject, step)
            } catch (broken: AssertionError) {
                throw AssertionError("steps[$at] $step, at ${testScheduler.currentTime} ms: ${broken.message}", broken)
            }
        }
    } finally {
        bench.close()
    }
}

/**
 * Every wait a client keeps ends when protocol/specs/src/client/clock-cases.json
 * says, on a clock the test moves: each subject is made with a dispatcher on
 * the test's scheduler, its clock, and a random source that draws its lowest.
 */
class ClockCasesTest {
    @Test
    fun thisRunnerBuildsEverySubjectTheTableNamesAndNoOther() {
        assertEquals(CASES.map { it.subject }.toSet(), SUBJECTS.keys)
    }

    @TestFactory
    fun aWaitEndsWhenItsCaseSays(): List<DynamicTest> =
        CASES.map { case -> DynamicTest.dynamicTest("${case.subject.value}: ${case.case}") { play(case) } }

    @Test
    fun theRunnerFailsACaseWhoseWaitEndsAMillisecondEarly() {
        val case = CASES.first { it.subject == ClientClockCasesSubject.RefusedStream }
        // The last millisecond of the first wait: the case is told the stream was opened again in it.
        assertEquals(ClientClockCasesStepsItem.Counted(ClientClockCasesCounted(1)), case.steps[2])
        val told = case.copy(steps = case.steps.toMutableList().also { it[2] = ClientClockCasesStepsItem.Counted(ClientClockCasesCounted(2)) })
        val broken = assertThrows<AssertionError> { play(told) }
        assertEquals(true, broken.message?.startsWith("steps[2] "), broken.message)
    }
}
