@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.state

import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.contentOrNull
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.serializer
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import org.junit.jupiter.api.assertThrows
import xynolog.ClientTiming
import xynolog.PROTOCOL
import xynolog.Recording
import xynolog.StateUnit
import xynolog.Timings
import xynolog.XynologClient
import xynolog.codeOf
import xynolog.errors.DelegationFailure
import xynolog.errors.XynologError
import xynolog.frame
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.KbDid
import xynolog.identifiers.ResourceId
import xynolog.protocoldata.ClientStateUnitsAnswers
import xynolog.protocoldata.ClientStateUnitsCasesItem
import xynolog.protocoldata.ClientStateUnitsCorrelationId
import xynolog.protocoldata.ClientStateUnitsFixtures
import xynolog.protocoldata.ClientStateUnitsHeard
import xynolog.protocoldata.ClientStateUnitsMadeValue
import xynolog.protocoldata.ClientStateUnitsPass
import xynolog.protocoldata.ClientStateUnitsStepsItem
import xynolog.protocoldata.ProtocolData
import xynolog.session.SessionSignals
import xynolog.testing.FaultyTransport
import xynolog.testing.RequestLogEntry
import xynolog.timingRow
import xynolog.transport.Frame
import xynolog.transport.Watched
import xynolog.types.AnnotationSelector
import xynolog.types.ConnectionState
import xynolog.types.GatherAnnotationOptions
import xynolog.types.GenerationJobParams
import xynolog.types.Job
import xynolog.types.JobsState
import xynolog.types.KbIdentityConflict
import xynolog.types.MarkJobParams
import xynolog.types.Motivation
import xynolog.types.SessionEndReason
import xynolog.types.wireJson
import kotlin.coroutines.CoroutineContext

private val TABLE = ProtocolData.clientStateUnits(PROTOCOL)

/** The table's fixtures, by name, as a value's `{"$fixture": name}` names one. */
private val FIXTURES: JsonObject = wireJson.encodeToJsonElement(ClientStateUnitsFixtures.serializer(), TABLE.fixtures).jsonObject

private fun JsonElement.text(): String = jsonPrimitive.content

/** `value` with each `{"$fixture": name}` replaced by the table's fixture. */
private fun resolved(value: JsonElement): JsonElement = when (value) {
    is JsonArray -> JsonArray(value.map(::resolved))
    is JsonObject ->
        if (value.keys == setOf("\$fixture")) {
            val name = value.getValue("\$fixture").text()
            resolved(FIXTURES[name] ?: error("the table has no fixture $name"))
        } else {
            JsonObject(value.mapValues { (_, item) -> resolved(item) })
        }
    else -> value
}

/** A duration as the table states it, in milliseconds: a number, or a timing of protocol/specs/src/client/timing.json, scaled and moved. */
private fun durationMs(value: ClientStateUnitsPass): Long = when (value) {
    is ClientStateUnitsPass.Integer -> value.value
    is ClientStateUnitsPass.Object -> {
        val stated = value.value
        val base = (timingRow(stated.timing) as Number).toLong()
        Math.round(base * (stated.times ?: 1.0)) + (stated.plusMs ?: 0)
    }
}

/** The one member of an error as a state's reading writes it: a name no value the wire writes has. */
private const val ERROR = "\$error"

/** Whether `actual` has each member `stated` states. */
private fun holds(stated: JsonObject, actual: JsonObject): Boolean = stated.all { (key, value) -> actual[key]?.let { matches(value, it) } == true }

/** Whether `actual` is what `expected` states: exactly, but where `$has` asks only for some members, and of an error, wherever it sits, what is stated of it. */
private fun matches(expected: JsonElement, actual: JsonElement): Boolean = when {
    expected is JsonObject && actual is JsonObject -> when {
        ERROR in actual -> holds(expected, actual.getValue(ERROR).jsonObject)
        expected.keys == setOf("\$has") -> holds(expected.getValue("\$has").jsonObject, actual)
        else -> expected.keys == actual.keys && holds(expected, actual)
    }
    expected is JsonArray -> actual is JsonArray && expected.size == actual.size && expected.indices.all { matches(expected[it], actual[it]) }
    else -> expected == actual
}

/** One state of a unit: what it holds now, as the wire writes it, and its readers. */
internal class State<T>(private val watched: Watched<T>, private val written: (T) -> JsonElement) {
    fun now(): JsonElement = written(watched.value)

    fun reader(): Flow<T> = watched
}

/** An error, which the wire does not write: its code and its message. */
private fun writtenError(code: String, message: String): JsonElement =
    JsonObject(mapOf(ERROR to JsonObject(mapOf("code" to JsonPrimitive(code), "message" to JsonPrimitive(message)))))

private fun writtenFailure(failure: XynologError): JsonElement = writtenError(checkNotNull(codeOf(failure)) { "a state unit failed with no code: $failure" }, failure.message)

/** A state holding a value the wire writes, or none. */
internal inline fun <reified T> wire(watched: Watched<T?>): State<T?> =
    State(watched) { held -> if (held == null) JsonNull else wireJson.encodeToJsonElement(serializer<T>(), held) }

/** A state holding a failure, or none. */
internal fun failure(watched: Watched<XynologError?>): State<XynologError?> = State(watched) { held -> held?.let(::writtenFailure) ?: JsonNull }

/** What a delegating unit holds of why its job ended, as the case writes it: none, or its code and its message. */
internal fun delegationFailure(watched: Watched<DelegationFailure?>): State<DelegationFailure?> =
    State(watched) { held -> held?.let { writtenError(it.code, it.message) } ?: JsonNull }

/** The jobs a unit follows. The state may hold an error, so the wire has no form of it: a failure it has none of is left out. */
private fun following(watched: Watched<JobsState>): State<JobsState> = State(watched) { held ->
    val listed = mapOf("jobs" to wireJson.encodeToJsonElement(serializer<List<Job>>(), held.jobs), "isListed" to JsonPrimitive(held.isListed))
    JsonObject(listed + listOfNotNull(held.failure?.let { "failure" to writtenFailure(it as XynologError) }))
}

/** One unit a case made: its states by member, its methods by member, and its end. */
internal class Made(private val unit: StateUnit, private val states: Map<String, State<*>>, private val methods: Map<String, (JsonObject) -> Unit>) {
    fun read(member: String): JsonElement = (states[member] ?: error("the unit has no state $member")).now()

    fun reader(member: String): Flow<*> = (states[member] ?: error("the unit has no state $member")).reader()

    fun invoke(member: String, args: JsonObject): Unit = (methods[member] ?: error("the unit has no method $member"))(args)

    fun dispose(): Unit = unit.close()
}

/**
 * What a case's search pipeline searches with: it records each query it is
 * asked, and gives each the answers a step gives it, none while one is on its
 * way. A query abandoned has nobody to give its answers to.
 */
internal class Searches {
    val asked = mutableListOf<Pair<String, Channel<List<String>?>>>()

    fun search(query: String): Flow<List<String>?> {
        val answers = Channel<List<String>?>(Channel.UNLIMITED)
        asked += query to answers
        return flow { for (answer in answers) emit(answer) }
    }

    fun answer(nth: Int, results: List<String>?) {
        assertTrue(asked.size > nth, "query #$nth was not asked")
        asked[nth].second.trySend(results)
    }
}

/** What a unit is made over: the case's client, its search, and its clock. */
internal class Over(val client: XynologClient, val searches: Searches, val clock: CoroutineContext)

private fun Over.match(): Made = Made(MatchStateUnit(client), emptyMap(), emptyMap())

/** The resource a unit is made over. */
private fun ClientStateUnitsMadeValue.resource(): ResourceId = ResourceId(checkNotNull(resourceId) { "the unit is made over no resource" })

private fun Over.beckon(made: ClientStateUnitsMadeValue): Made {
    val unit = BeckonStateUnit(client, made.resource())
    return Made(
        unit,
        mapOf("hoveredAnnotationId" to wire(unit.hoveredAnnotationId)),
        mapOf("focus" to { args -> unit.focus(AnnotationId(args.getValue("annotationId").text())) }),
    )
}

private fun Over.hoverDwell(made: ClientStateUnitsMadeValue): Made {
    val unit = HoverDwell(client.beckon::hover, durationMs(checkNotNull(made.delayMs) { "a hover dwell is made with no delay" }), clock)
    return Made(
        unit,
        emptyMap(),
        mapOf(
            "enter" to { args -> unit.enter(AnnotationId(args.getValue("annotationId").text())) },
            "leave" to { _ -> unit.leave() },
        ),
    )
}

private fun Over.search(made: ClientStateUnitsMadeValue): Made {
    val unit = SearchPipeline(
        searches::search,
        made.debounceMs ?: Timings.SEARCH_DEBOUNCE_MS,
        made.initialQuery ?: "",
        clock,
    )
    return Made(
        unit,
        mapOf(
            "query" to State(unit.query) { JsonPrimitive(it) },
            "state" to State(unit.state) {
                JsonObject(mapOf("results" to JsonArray(it.results.map(::JsonPrimitive)), "isSearching" to JsonPrimitive(it.isSearching)))
            },
        ),
        mapOf("setQuery" to { args -> unit.setQuery(args.getValue("value").text()) }),
    )
}

private fun flag(watched: Watched<Boolean>): State<Boolean> = State(watched) { JsonPrimitive(it) }

private fun Over.gather(made: ClientStateUnitsMadeValue): Made {
    val unit = GatherStateUnit(client, made.resource())
    return Made(
        unit,
        mapOf(
            "context" to wire(unit.context),
            "loading" to flag(unit.loading),
            "error" to failure(unit.error),
            "annotationId" to wire(unit.annotationId),
            "resourceContext" to wire(unit.resourceContext),
            "resourceLoading" to flag(unit.resourceLoading),
            "resourceError" to failure(unit.resourceError),
        ),
        mapOf(
            "gatherAnnotation" to { args ->
                val annotationId = AnnotationId(args.getValue("annotationId").text())
                val options = args["options"]
                if (options == null) {
                    unit.gatherAnnotation(annotationId)
                } else {
                    unit.gatherAnnotation(annotationId, wireJson.decodeFromJsonElement(GatherAnnotationOptions.serializer(), options))
                }
            },
            "gatherResource" to { args -> unit.gatherResource(ResourceId(args.getValue("resourceId").text())) },
        ),
    )
}

private fun Over.yielding(made: ClientStateUnitsMadeValue): Made {
    val unit = YieldStateUnit(client, checkNotNull(made.locale) { "a yield unit is made with no locale" })
    return Made(
        unit,
        mapOf(
            "isGenerating" to flag(unit.isGenerating),
            "progress" to wire(unit.progress),
            "outcome" to wire(unit.outcome),
            "failure" to delegationFailure(unit.failure),
            "jobId" to wire(unit.jobId),
        ),
        mapOf(
            "generate" to { args ->
                val stallDeadlineMs = args["stallDeadlineMs"]?.let { durationMs(wireJson.decodeFromJsonElement(ClientStateUnitsPass.serializer(), it)) }
                unit.generate(wireJson.decodeFromJsonElement(GenerationJobParams.serializer(), args.getValue("params")), stallDeadlineMs)
            },
            "dismissProgress" to { _ -> unit.dismissProgress() },
        ),
    )
}

private fun Over.mark(made: ClientStateUnitsMadeValue): Made {
    val unit = MarkStateUnit(client, made.resource())
    return Made(
        unit,
        mapOf(
            "pendingAnnotation" to State(unit.pendingAnnotation) { held ->
                held?.let {
                    JsonObject(mapOf("selector" to wireJson.encodeToJsonElement(serializer<AnnotationSelector>(), it.selector), "motivation" to wireJson.encodeToJsonElement(serializer<Motivation>(), it.motivation)))
                } ?: JsonNull
            },
            "delegatingMotivation" to wire(unit.delegatingMotivation),
            "progress" to wire(unit.progress),
            "progressMotivation" to wire(unit.progressMotivation),
            "failure" to delegationFailure(unit.failure),
            "jobId" to wire(unit.jobId),
        ),
        mapOf(
            "requestDelegate" to { args -> unit.requestDelegate(wireJson.decodeFromJsonElement(serializer<MarkJobParams>(), args.getValue("params"))) },
            "cancelPending" to { _ -> unit.cancelPending() },
            "dismissProgress" to { _ -> unit.dismissProgress() },
        ),
    )
}

private fun Over.jobs(made: ClientStateUnitsMadeValue): Made {
    val unit = JobsStateUnit(client, made.resourceId?.let { ResourceId(it) })
    return Made(unit, mapOf("state" to following(unit.state)), emptyMap())
}

private fun signals(): Made {
    val signals = SessionSignals()
    return Made(
        signals,
        mapOf(
            "sessionEnded" to State(signals.sessionEnded) { held -> held?.let { JsonObject(mapOf("reason" to JsonPrimitive(it.reason.value))) } ?: JsonNull },
            "permissionDenied" to State(signals.permissionDenied) { held -> held?.let { JsonObject(mapOf("detail" to JsonPrimitive(it.detail))) } ?: JsonNull },
            "kbIdentityConflict" to State(signals.kbIdentityConflict) { held ->
                held?.let { JsonObject(mapOf("expectedDid" to JsonPrimitive(it.expectedDid.value), "observedDid" to JsonPrimitive(it.observedDid.value))) } ?: JsonNull
            },
        ),
        mapOf(
            "notifySessionEnded" to { args -> signals.notifySessionEnded(SessionEndReason.entries.single { it.value == args.getValue("reason").text() }) },
            "notifyPermissionDenied" to { args -> signals.notifyPermissionDenied(args.getValue("detail").jsonPrimitive.contentOrNull) },
            "notifyKbIdentityConflict" to { args ->
                val conflict = args.getValue("conflict").jsonObject
                signals.notifyKbIdentityConflict(KbIdentityConflict(KbDid(conflict.getValue("expectedDid").text()), KbDid(conflict.getValue("observedDid").text())))
            },
            "acknowledgeSessionEnded" to { _ -> signals.acknowledgeSessionEnded() },
            "acknowledgePermissionDenied" to { _ -> signals.acknowledgePermissionDenied() },
            "acknowledgeKbIdentityConflict" to { _ -> signals.acknowledgeKbIdentityConflict() },
        ),
    )
}

/** How Kotlin makes each unit it has, by the name the table gives it, from what the case makes it from. */
private val MAKERS: Map<String, Over.(ClientStateUnitsMadeValue) -> Made> = mapOf(
    "match" to { _ -> match() },
    "beckon" to { made -> beckon(made) },
    "hoverDwell" to { made -> hoverDwell(made) },
    "search" to { made -> search(made) },
    "gather" to { made -> gather(made) },
    "yield" to { made -> yielding(made) },
    "mark" to { made -> mark(made) },
    "jobs" to { made -> jobs(made) },
    "sessionSignals" to { _ -> signals() },
)

private val CASES: List<ClientStateUnitsCasesItem> = TABLE.cases

private fun answersOf(stated: ClientStateUnitsAnswers): Answers = Answers.entries.single { it.name.lowercase() == stated.value }

/** A case, played step by step on a clock only its steps move. */
private fun play(case: ClientStateUnitsCasesItem) = runTest {
    val clock = StandardTestDispatcher(testScheduler)
    val stated = case.transport
    val transport = answering(answersOf(stated.answers), stated.delayMs, clock)
    for ((operation, responses) in stated.replies.orEmpty()) {
        transport.queueReply(operation, responses.map { resolved(it).takeUnless { response -> response is JsonNull } })
    }
    val gateway = Recording()
    val client = XynologClient(transport, gateway, gateway, ClientTiming(), null, clock, testScheduler.timeSource)
    val searches = Searches()
    val over = Over(client, searches, clock)
    val maker = MAKERS.getValue(case.unit)
    val units = case.made.mapValues { (_, from) -> over.maker(from) }
    // Taken now, before anything runs, so what is said from the moment the units are made is heard.
    val listening = case.listen.orEmpty()
    val heard = mutableListOf<Frame>()
    if (listening.isNotEmpty()) {
        val frames = client.bus.framesAmong(listening)
        backgroundScope.launch(clock) { frames.collect { heard += it.frame() } }
    }
    val steps = Steps(transport, client, searches, units, heard)
    try {
        for ((at, step) in case.steps.withIndex()) {
            try {
                steps.perform(this, step)
            } catch (broken: AssertionError) {
                throw AssertionError("steps[$at] $step: ${broken.message}", broken)
            }
        }
    } finally {
        units.values.forEach { it.dispose() }
        client.close()
        transport.close()
        runCurrent()
    }
}

private class Steps(
    private val transport: FaultyTransport,
    private val client: XynologClient,
    private val searches: Searches,
    private val units: Map<String, Made>,
    private val heard: List<Frame>,
) {
    /** How much of what was heard has been checked. */
    private var told = 0

    private fun unit(name: String): Made = units[name] ?: error("the case made no unit $name")

    /** The correlation id the `nth` request sent on `channel` carried. */
    private fun requestId(channel: String, nth: Int): String? {
        val sent = transport.requestLog.filter { it.channel == channel }
        assertTrue(sent.size > nth, "request #$nth on $channel was not sent")
        return sent[nth].correlationId
    }

    /** Every request sent on `channel` so far, by its payload. */
    private fun sentOn(channel: String): JsonArray = JsonArray(transport.requestLog.filter { it.channel == channel }.map { it.payload })

    fun perform(test: TestScope, step: ClientStateUnitsStepsItem) {
        when (step) {
            // The one text a step is, as its schema has it, is `settle`.
            is ClientStateUnitsStepsItem.String -> test.runCurrent()
            is ClientStateUnitsStepsItem.Say -> client.bus.emit(step.value.say, resolved(step.value.payload).jsonObject, null, step.value.correlationId)
            is ClientStateUnitsStepsItem.Deliver -> transport.deliver(Frame(step.value.deliver, resolved(step.value.payload).jsonObject, step.value.correlationId))
            is ClientStateUnitsStepsItem.Answer -> {
                val asked = requestId(step.value.answer, step.value.nth.toInt())
                transport.deliver(Frame(step.value.reply, resolved(step.value.payload).jsonObject, asked))
            }
            is ClientStateUnitsStepsItem.QueueReply -> transport.queueReply(step.value.queueReply, listOf(resolved(step.value.response).takeUnless { it is JsonNull }))
            is ClientStateUnitsStepsItem.Invoke -> unit(step.value.of).invoke(step.value.invoke, resolved(JsonObject(step.value.args)).jsonObject)
            is ClientStateUnitsStepsItem.Pass -> {
                // What is ready runs at the time it became ready, before the clock moves; what falls due runs to its end.
                test.runCurrent()
                test.advanceTimeBy(durationMs(step.value.pass))
                test.runCurrent()
            }
            is ClientStateUnitsStepsItem.Dispose -> unit(step.value.dispose).dispose()
            is ClientStateUnitsStepsItem.Reopen -> {
                transport.setState(ConnectionState.Reconnecting)
                transport.setState(ConnectionState.Open)
            }
            is ClientStateUnitsStepsItem.AnswerSearch -> searches.answer(step.value.answerSearch.toInt(), step.value.results)
            is ClientStateUnitsStepsItem.Searched -> {
                val queries = searches.asked.map { it.first }
                assertEquals(step.value.searched, queries, "the search was asked $queries")
            }
            is ClientStateUnitsStepsItem.Expect -> for ((name, members) in step.value.expect) {
                for ((member, expected) in members) {
                    val held = unit(name).read(member)
                    assertTrue(matches(resolved(expected), held), "$name.$member holds $held, not $expected")
                }
            }
            is ClientStateUnitsStepsItem.SentCount -> {
                val channel = step.value.sent
                val sent = sentOn(channel)
                assertEquals(step.value.count.toInt(), sent.size, "${sent.size} requests were sent on $channel")
            }
            is ClientStateUnitsStepsItem.SentPayloads -> {
                val channel = step.value.sent
                val sent = sentOn(channel)
                assertTrue(matches(resolved(JsonArray(step.value.payloads)), sent), "sent on $channel: $sent")
            }
            is ClientStateUnitsStepsItem.NothingSent -> assertEquals(emptyList<RequestLogEntry>(), transport.requestLog, "requests were sent")
            is ClientStateUnitsStepsItem.Heard -> {
                test.runCurrent()
                val frames = heard.drop(told)
                val wanted = step.value.heard
                val got = frames.map { "${it.channel} ${it.payload} ${it.correlationId}" }
                assertEquals(wanted.size, frames.size, "heard $got")
                for ((one, frame) in wanted.zip(frames)) {
                    val expectedId = when (val stated = one.correlationId) {
                        null -> null
                        is ClientStateUnitsCorrelationId.Object -> requestId(stated.value.sent, stated.value.nth.toInt())
                        is ClientStateUnitsCorrelationId.String -> stated.value
                    }
                    assertEquals(one.channel, frame.channel, "heard $got")
                    assertTrue(matches(resolved(one.payload), frame.payload), "heard $got")
                    assertEquals(expectedId, frame.correlationId, "heard $got")
                }
                told = heard.size
            }
            is ClientStateUnitsStepsItem.Ended -> for ((name, members) in step.value.ended) {
                for (member in members) {
                    val reading = test.backgroundScope.launch { unit(name).reader(member).collect {} }
                    test.runCurrent()
                    val ended = reading.isCompleted
                    reading.cancel()
                    assertTrue(ended, "$name.$member has not ended")
                }
            }
            is ClientStateUnitsStepsItem.BusDestroyed -> assertEquals(step.value.busDestroyed, client.bus.isDestroyed, "whether the client's bus is destroyed")
        }
    }
}

/**
 * protocol/specs/src/client/state-units.json, run against Kotlin's units: each case,
 * step by step, as the table's `$comment` reads them, on a clock only the steps
 * move.
 */
class StateUnitCasesTest {
    @Test
    fun kotlinMakesEachUnitTheTableHasCasesOfAndNoOther() {
        // A unit the table states no case of (the cache and the session, whose behaviour their own tables hold) needs no maker here.
        assertEquals(CASES.map { it.unit }.toSet(), MAKERS.keys)
    }

    @Test
    fun everyCaseIsOfAUnitTheNamesTableHas() {
        val named = ProtocolData.clientSurface(PROTOCOL).stateUnits.map { it.unit }.toSet()
        assertTrue(named.containsAll(CASES.map { it.unit }))
    }

    @TestFactory
    fun aUnitDoesWhatItsCaseSays(): List<DynamicTest> =
        CASES.map { case -> DynamicTest.dynamicTest("${case.unit}: ${case.case}") { play(case) } }

    @Test
    fun theRunnerFailsACaseWhoseCheckIsWrong() {
        val case = CASES.first { it.unit == "match" }
        val told = case.copy(steps = case.steps.map { step -> if (step is ClientStateUnitsStepsItem.Heard) ClientStateUnitsStepsItem.Heard(ClientStateUnitsHeard(emptyList())) else step })
        val broken = assertThrows<AssertionError> { play(told) }
        assertTrue(broken.message!!.contains("heard"), broken.message)
    }
}
