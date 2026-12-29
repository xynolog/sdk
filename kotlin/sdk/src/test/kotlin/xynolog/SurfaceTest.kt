package xynolog

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.KSerializer
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.serializer
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.TestFactory
import xynolog.bus.Typed
import xynolog.bus.decoded
import xynolog.channels.Channel
import xynolog.channels.Channels
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.CallId
import xynolog.identifiers.ConversationId
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.identifiers.UserId
import xynolog.jobs.Worker
import xynolog.protocoldata.ClientSurfaceCasesItem
import xynolog.protocoldata.ClientSurfaceFixtures
import xynolog.protocoldata.ClientSurfaceItemVia
import xynolog.protocoldata.ClientSurfaceMethodsItem
import xynolog.protocoldata.ClientSurfaceThenItem
import xynolog.protocoldata.ProtocolData
import xynolog.transport.Heard
import xynolog.transport.Refused
import xynolog.types.AddedRepresentationRole
import xynolog.types.AnchorRect
import xynolog.types.AnchoredTextJobParams
import xynolog.types.AnnotationSelector
import xynolog.types.BindBodyOperation
import xynolog.types.BindInitiateCommand
import xynolog.types.BrowseConversationsRequest
import xynolog.types.BrowseDirectoryRequestSort
import xynolog.types.BrowseResourcesRequest
import xynolog.types.ClaimOptions
import xynolog.types.CreateFromTokenOptions
import xynolog.types.Engine
import xynolog.types.GatherAnnotationOptions
import xynolog.types.GatherResourceOptions
import xynolog.types.GatheredContext
import xynolog.types.GenerationJobParams
import xynolog.types.GivenTextKind
import xynolog.types.InferenceLimits
import xynolog.types.Instrument
import xynolog.types.Job
import xynolog.types.JobAttempt
import xynolog.types.JobDescription
import xynolog.types.JobFilter
import xynolog.types.JobListRequest
import xynolog.types.JobReached
import xynolog.types.JobResult
import xynolog.types.JobRunning
import xynolog.types.MarkAnnotationRequest
import xynolog.types.MarkJobParams
import xynolog.types.MarkSubmitEvent
import xynolog.types.MatchSearchOptions
import xynolog.types.MatchSearchRequest
import xynolog.types.Motivation
import xynolog.types.PutAnchoredTextRequest
import xynolog.types.PutBinaryRequest
import xynolog.types.PutGivenTextRequest
import xynolog.types.PutMessageRequest
import xynolog.types.PutRepresentationRequest
import xynolog.types.ReferencedByFilters
import xynolog.types.ResourceErrorEvent
import xynolog.types.ResourceSearchFilters
import xynolog.types.RunEnd
import xynolog.types.TagSchema
import xynolog.types.ToolCall
import xynolog.types.ToolCallOutcome
import xynolog.types.byteSourceOf
import xynolog.types.wireJson

/** `value` with every `{"$fixture": name}` in it the table's fixture of that name. */
private fun resolved(value: JsonElement, fixtures: JsonObject): JsonElement = when (value) {
    is JsonObject -> value["\$fixture"]?.let { fixtures.getValue(it.jsonPrimitive.content) } ?: JsonObject(value.mapValues { resolved(it.value, fixtures) })
    is JsonArray -> JsonArray(value.map { resolved(it, fixtures) })
    else -> value
}

/** A case's arguments, read as the method takes them. */
private class Args(private val stated: JsonObject, private val fixtures: JsonObject) {
    operator fun get(name: String): JsonElement? = stated[name]?.let { resolved(it, fixtures) }

    fun getValue(name: String): JsonElement = get(name) ?: error("the case states no $name")

    fun text(name: String): String = getValue(name).jsonPrimitive.content

    fun texts(name: String): List<String> = getValue(name).jsonArray.map { it.jsonPrimitive.content }

    fun <T> read(name: String, serializer: KSerializer<T>): T = wireJson.decodeFromJsonElement(serializer, getValue(name))

    /** An argument the case may leave out: null where it is left out. */
    fun <T> stated(name: String, serializer: KSerializer<T>): T? = get(name)?.let { wireJson.decodeFromJsonElement(serializer, it) }

    fun resource(name: String = "resourceId"): ResourceId = ResourceId(text(name))

    fun annotation(name: String = "annotationId"): AnnotationId = AnnotationId(text(name))

    fun job(): JobId = JobId(text("jobId"))

    fun conversation(): ConversationId = ConversationId(text("conversationId"))

    fun turn(name: String = "turnId"): TurnId = TurnId(text(name))

    /** A turn the case may leave out: null where it is left out. */
    fun statedTurn(name: String): TurnId? = get(name)?.let { TurnId(it.jsonPrimitive.content) }

    fun run(): RunId = RunId(text("runId"))

    /** Whom the case has the job asked of: null where it says nobody. */
    fun askedOf(): UserId? = get("askedOf")?.let { UserId(it.jsonPrimitive.content) }

    /** What the case says the call is made with: null where it says nothing. */
    fun instrument(): List<Instrument>? = stated("instrument", INSTRUMENT)
}

private fun JsonObject.text(name: String): String = getValue(name).jsonPrimitive.content

private val INSTRUMENT = list(Instrument.serializer())

/** What a case says a file was made with: null where it says nothing. */
private fun JsonObject.instrument(): List<Instrument>? = get("instrument")?.let { wireJson.decodeFromJsonElement(INSTRUMENT, it) }

/** `value` with nothing in each `instrument` it states. */
private fun withNothingNamed(value: JsonElement): JsonElement = when (value) {
    is JsonObject -> JsonObject(value.mapValues { (name, member) -> if (name == "instrument") JsonArray(emptyList()) else withNothingNamed(member) })
    is JsonArray -> JsonArray(value.map(::withNothingNamed))
    else -> value
}

/**
 * The values the client makes for itself, which a case states as
 * `{"$fresh": name}`: a name stands for one value in a case, wherever in what
 * the case's steps send it stands, and no two cases, nor two names, are given
 * the same. `ever` is every value any case was given.
 */
private class Made(private val ever: MutableSet<String>) {
    private val named = mutableMapOf<String, String>()

    /** `stated` with each made value of it the one `sent` has in its place, once that is held to be one. */
    fun read(stated: JsonElement, sent: JsonElement?): JsonElement = when (stated) {
        is JsonObject -> stated["\$fresh"]?.let { JsonPrimitive(made(it.jsonPrimitive.content, sent)) }
            ?: JsonObject(stated.mapValues { (name, member) -> read(member, (sent as? JsonObject)?.get(name)) })
        is JsonArray -> JsonArray(stated.mapIndexed { at, item -> read(item, (sent as? JsonArray)?.getOrNull(at)) })
        else -> stated
    }

    private fun made(name: String, sent: JsonElement?): String = named.getOrPut(name) {
        val value = (sent as? JsonPrimitive)?.takeIf { it.isString }?.content.orEmpty()
        assertTrue(value.isNotEmpty(), "no $name was made: $sent")
        assertTrue(ever.add(value), "the $name $value was made before")
        value
    }
}

/** A file a case adds to a resource beside its display. */
private fun added(data: JsonObject): PutRepresentationRequest = PutRepresentationRequest(
    file = byteSourceOf(data.text("file").toByteArray()),
    format = data.text("format"),
    rel = wireJson.decodeFromJsonElement(AddedRepresentationRole.serializer(), data.getValue("rel")),
    storageUri = data.text("storageUri"),
    instrument = data.instrument(),
)

/** A method as a case calls it. */
private typealias Call = suspend (XynologClient, Args) -> Any?

private fun <T> list(of: KSerializer<T>) = ListSerializer(of)

/** Each method this SDK has, as its cases call it, by `namespace.method`. */
private val calls: Map<String, Call> = mapOf(
    "frame.addEntityType" to { c, a -> c.frame.addEntityType(a.text("type"), a.instrument()) },
    "frame.addEntityTypes" to { c, a -> c.frame.addEntityTypes(a.texts("types"), a.instrument()) },
    "frame.addTagSchema" to { c, a -> c.frame.addTagSchema(a.read("schema", TagSchema.serializer()), a.instrument()) },
    "browse.resource" to { c, a -> c.browse.resource(a.resource()).fresh() },
    "browse.resources" to { c, a -> c.browse.resources(a.stated("filters", BrowseResourcesRequest.serializer())).fresh() },
    "browse.annotations" to { c, a -> c.browse.annotations(a.resource()).fresh() },
    "browse.annotation" to { c, a -> c.browse.annotation(a.resource(), a.annotation()).fresh() },
    "browse.entityTypes" to { c, _ -> c.browse.entityTypes().fresh() },
    "browse.tagSchemas" to { c, _ -> c.browse.tagSchemas().fresh() },
    "browse.engines" to { c, _ -> c.browse.engines().fresh() },
    "browse.profiles" to { c, a -> c.browse.profiles(a.stated("dids", list(UserId.serializer()))) },
    "browse.events" to { c, a -> c.browse.events(a.resource()).fresh() },
    "browse.conversations" to { c, a -> c.browse.conversations(a.stated("filters", BrowseConversationsRequest.serializer())).fresh() },
    "browse.conversation" to { c, a -> c.browse.conversation(a.conversation()).fresh() },
    "browse.conversationRun" to { c, a -> c.browse.conversationRun(a.conversation(), a.run()).fresh() },
    "browse.resourceGraph" to { c, a -> c.browse.resourceGraph(a.resource()) },
    "browse.resourceAnchoredText" to { c, a -> c.browse.resourceAnchoredText(a.resource()) },
    "browse.resourceContent" to { c, a -> c.browse.resourceContent(a.resource()) },
    "browse.resourceRepresentation" to { c, a -> c.browse.resourceRepresentation(a.resource(), a.stated("checksum", String.serializer())) },
    "browse.resourceRepresentationStream" to { c, a -> c.browse.resourceRepresentationStream(a.resource(), a.stated("checksum", String.serializer())) },
    "browse.resourceEvents" to { c, a -> c.browse.resourceEvents(a.resource()) },
    "browse.annotationHistory" to { c, a -> c.browse.annotationHistory(a.resource(), a.annotation()) },
    "browse.files" to { c, a -> c.browse.files(a.stated("dirPath", String.serializer()), a.stated("sort", BrowseDirectoryRequestSort.serializer())) },
    "browse.kb" to { c, _ -> c.browse.kb() },
    "browse.click" to { c, a -> c.browse.click(a.annotation(), a.stated("anchorRect", AnchorRect.serializer())) },
    "browse.openResource" to { c, a -> c.browse.openResource(a.resource()) },
    "browse.resourceViewed" to { c, a -> c.browse.resourceViewed(a.resource()) },
    "mark.annotation" to { c, a -> c.mark.annotation(a.read("input", MarkAnnotationRequest.serializer()), a.instrument()) },
    "mark.delete" to { c, a -> c.mark.delete(a.resource(), a.annotation(), a.instrument()) },
    "mark.archive" to { c, a -> c.mark.archive(a.resource(), a.instrument()) },
    "mark.unarchive" to { c, a -> c.mark.unarchive(a.resource(), a.instrument()) },
    "mark.updateEntityTypes" to { c, a -> c.mark.updateEntityTypes(a.resource(), a.texts("current"), a.texts("updated"), a.instrument()) },
    "mark.nameConversation" to { c, a -> c.mark.nameConversation(a.conversation(), a.text("name"), a.instrument()) },
    "mark.delegate" to { c, a -> c.mark.delegate(a.resource(), a.read("params", MarkJobParams.serializer()), a.askedOf()).await() },
    "mark.request" to { c, a ->
        c.mark.request(a.resource("source"), a.read("selector", AnnotationSelector.serializer()), a.read("motivation", Motivation.serializer()))
    },
    "mark.submit" to { c, a -> c.mark.submit(a.read("input", MarkSubmitEvent.serializer())) },
    "mark.reportDeleteError" to { c, a -> c.mark.reportDeleteError(a.read("input", ResourceErrorEvent.serializer())) },
    "bind.body" to { c, a -> c.bind.body(a.resource(), a.annotation(), a.read("operations", list(BindBodyOperation.serializer())), a.instrument()) },
    "bind.initiate" to { c, a -> c.bind.initiate(a.read("input", BindInitiateCommand.serializer())) },
    "bind.reportBodyError" to { c, a -> c.bind.reportBodyError(a.read("input", ResourceErrorEvent.serializer())) },
    "gather.resource" to { c, a -> c.gather.resource(a.resource(), a.stated("options", GatherResourceOptions.serializer())) },
    "gather.referencedBy" to { c, a -> c.gather.referencedBy(a.resource(), a.stated("filters", ReferencedByFilters.serializer())).fresh() },
    "gather.annotation" to { c, a -> c.gather.annotation(a.resource(), a.annotation(), a.stated("options", GatherAnnotationOptions.serializer())).await() },
    "match.search" to { c, a ->
        c.match.search(
            a.resource(),
            a.annotation("referenceId"),
            a.read("context", GatheredContext.serializer()),
            a.stated("options", MatchSearchOptions.serializer()),
        ).await()
    },
    "match.resources" to { c, a -> c.match.resources(a.text("search"), a.stated("filters", ResourceSearchFilters.serializer())).fresh() },
    "match.requestSearch" to { c, a -> c.match.requestSearch(a.read("input", MatchSearchRequest.serializer()), a.text("correlationId")) },
    "yield.resource" to { c, a ->
        val data = a.getValue("data").jsonObject
        c.yield.resource(
            PutBinaryRequest(
                name = data.text("name"),
                file = byteSourceOf(data.text("file").toByteArray()),
                format = data.text("format"),
                storageUri = data.text("storageUri"),
                representations = data["representations"]?.jsonArray?.map { added(it.jsonObject) },
                instrument = data.instrument(),
            ),
        )
    },
    "yield.representation" to { c, a -> c.yield.representation(a.resource(), added(a.getValue("data").jsonObject)) },
    "yield.anchoredText" to { c, a ->
        val data = a.getValue("data").jsonObject
        c.yield.anchoredText(
            a.resource(),
            PutAnchoredTextRequest(
                file = byteSourceOf(data.text("file").toByteArray()),
                contentChecksum = data.text("contentChecksum"),
                replaces = data["replaces"]?.jsonPrimitive?.content,
                jobId = data["jobId"]?.let { JobId(it.jsonPrimitive.content) },
                attempt = data["attempt"]?.let { wireJson.decodeFromJsonElement(JobAttempt.serializer(), it) },
                language = data["language"]?.jsonPrimitive?.content,
                instrument = data.instrument(),
            ),
        )
    },
    "yield.message" to { c, a ->
        val data = a.getValue("data").jsonObject
        c.yield.message(
            a.conversation(),
            a.turn(),
            PutMessageRequest(
                name = data.text("name"),
                file = byteSourceOf(data.text("file").toByteArray()),
                format = data.text("format"),
                priorTurnId = data["priorTurnId"]?.let { TurnId(it.jsonPrimitive.content) },
                runId = data["runId"]?.let { RunId(it.jsonPrimitive.content) },
                instrument = data.instrument(),
            ),
        )
    },
    "yield.turn" to { c, a ->
        c.yield.turn(a.conversation(), a.turn(), a.resource(), a.statedTurn("priorTurnId"), a.stated("runId", RunId.serializer()), a.instrument())
    },
    "yield.givenText" to { c, a ->
        val data = a.getValue("data").jsonObject
        c.yield.givenText(PutGivenTextRequest(wireJson.decodeFromJsonElement(GivenTextKind.serializer(), data.getValue("madeAs")), byteSourceOf(data.text("file").toByteArray())))
    },
    "yield.delegate" to { c, a -> c.yield.delegate(a.read("params", GenerationJobParams.serializer()), a.askedOf()).await() },
    "yield.delegateAnchoredText" to { c, a -> c.yield.delegateAnchoredText(a.resource(), a.read("params", AnchoredTextJobParams.serializer()), a.askedOf()).await() },
    "yield.createFromToken" to { c, a -> c.yield.createFromToken(a.read("options", CreateFromTokenOptions.serializer())) },
    "yield.cloneToken" to { c, a -> c.yield.cloneToken(a.resource()) },
    "yield.fromToken" to { c, a -> c.yield.fromToken(a.text("token")) },
    "yield.clone" to { c, _ -> c.yield.clone() },
    "beckon.attention" to { c, a -> c.beckon.attention(a.resource(), a["annotationId"]?.let { AnnotationId(it.jsonPrimitive.content) }) },
    "beckon.click" to { c, a -> c.beckon.click(a.annotation()) },
    "beckon.openResource" to { c, a -> c.beckon.openResource(a.resource()) },
    "beckon.sparkleAll" to { c, a -> c.beckon.sparkleAll(a.annotation()) },
    "beckon.hover" to { c, a -> c.beckon.hover(a["annotationId"]?.takeUnless { it is JsonNull }?.let { AnnotationId(it.jsonPrimitive.content) }) },
    "beckon.sparkle" to { c, a -> c.beckon.sparkle(a.annotation()) },
    "job.announce" to { c, _ -> c.job.announce() },
    "job.status" to { c, a -> c.job.status(a.job()) },
    "job.list" to { c, a -> c.job.list(a.read("page", JobListRequest.serializer())) },
    "job.create" to { c, a -> c.job.create(a.read("job", JobDescription.serializer()), a.askedOf()) },
    "job.take" to { c, a -> c.job.take(a.read("job", Job.serializer()), a.instrument()) },
    "job.complete" to { c, a -> c.job.complete(a.read("job", JobRunning.serializer()), a.stated("result", JobResult.serializer()), a.instrument()) },
    "job.release" to { c, a -> c.job.release(a.read("job", JobRunning.serializer()), a.stated("reached", JobReached.serializer()), a.instrument()) },
    "job.cancel" to { c, a -> c.job.cancel(a.job(), a.instrument()) },
    "job.workers" to { c, _ -> c.job.workers() },
    // Read, the claims say what works here and then claim, which is what the row holds.
    "job.claim" to { c, a ->
        val stated = a.getValue("worker").jsonObject
        val worker = Worker(
            wireJson.decodeFromJsonElement(list(serializer<JobFilter>()), stated.getValue("accepts")),
            stated["engine"]?.let { wireJson.decodeFromJsonElement(Engine.serializer(), it) },
            stated["limits"]?.let { wireJson.decodeFromJsonElement(InferenceLimits.serializer(), it) },
        )
        c.job.claim(worker, a.stated("options", ClaimOptions.serializer())).next()
    },
    "conversation.startRun" to { c, a ->
        c.conversation.startRun(
            a.conversation(),
            a.run(),
            a.turn("answersTurnId"),
            a.turn("shownFromTurnId"),
            a.texts("givenResourceIds").map(::ResourceId),
            a.statedTurn("callsShownFromTurnId"),
            a.instrument(),
        )
    },
    "conversation.callTools" to { c, a ->
        c.conversation.callTools(a.conversation(), a.run(), a.read("calls", list(ToolCall.serializer())), a.stated("said", String.serializer()), a.instrument())
    },
    "conversation.returnTool" to { c, a ->
        c.conversation.returnTool(
            a.conversation(),
            a.run(),
            CallId(a.text("callId")),
            a.read("outcome", ToolCallOutcome.serializer()),
            a.text("told"),
            a.instrument(),
        )
    },
    "conversation.endRun" to { c, a ->
        c.conversation.endRun(a.conversation(), a.run(), a.read("outcome", RunEnd.serializer()), a.stated("reason", String.serializer()), a.instrument())
    },
    "auth.me" to { c, _ -> c.auth.me() },
    "auth.mediaUrl" to { c, a -> c.auth.mediaUrl(a.resource(), a.text("checksum")) },
    "auth.protectedResourceMetadata" to { c, _ -> c.auth.protectedResourceMetadata() },
    "system.healthCheck" to { c, _ -> c.system.healthCheck() },
    "system.status" to { c, _ -> c.system.status() },
)

/** The route a row's `via` names, and the name on it the method goes to. */
private fun routeOf(via: ClientSurfaceItemVia): Pair<String, String> = when (via) {
    is ClientSurfaceItemVia.Request -> "request" to via.value.request
    is ClientSurfaceItemVia.Emit -> "emit" to via.value.emit
    is ClientSurfaceItemVia.Local -> "local" to via.value.local
    is ClientSurfaceItemVia.Content -> "content" to via.value.content
    is ClientSurfaceItemVia.Gateway -> "gateway" to via.value.gateway
    is ClientSurfaceItemVia.Observes -> "observes" to via.value.observes
}

/** The registry's channel of `name`, as the SDK has it. */
private fun channelNamed(name: String): Channel<*> = Channels::class.java.fields.map { it.get(null) }.filterIsInstance<Channel<*>>().single { it.name == name }

/**
 * The client's surface against protocol/specs/src/client/surface.json: every method the
 * table lists is called as each of its cases states, and what the call did
 * first is held to the row. That the SDK has every method the table lists is
 * the generated namespaces' interfaces', which the client's classes implement.
 */
class SurfaceTest {
    private val table = ProtocolData.clientSurface(PROTOCOL)

    /** The table's fixtures, by name, as a case's `{"$fixture": name}` names one. */
    private val fixtures = wireJson.encodeToJsonElement(ClientSurfaceFixtures.serializer(), table.fixtures).jsonObject

    /** Every value the client made for itself in any case. */
    private val ever = mutableSetOf<String>()

    /** Each method the table has, with its row. */
    private val rows: Map<String, ClientSurfaceMethodsItem> =
        table.namespaces.flatMap { namespace -> namespace.methods.map { row -> "${namespace.namespace}.${row.method}" to row } }.toMap()

    @TestFactory
    fun eachCaseDoesWhatItsRowSays(): List<DynamicTest> = rows.flatMap { (method, row) ->
        row.cases.mapIndexed { index, case -> DynamicTest.dynamicTest("$method ${case.why ?: "#${index + 1}"}") { held(method, row, case) } }
    }

    /** The gateway refuses an `instrument` that names nothing, in its own words, so one reaches it as it was given. */
    @TestFactory
    fun anInstrumentThatNamesNothingIsSentAsItIsGiven(): List<DynamicTest> = rows.flatMap { (method, row) ->
        row.cases.mapNotNull { case ->
            val stated = wireJson.encodeToJsonElement(ClientSurfaceCasesItem.serializer(), case)
            val namingNothing = withNothingNamed(stated)
            if (namingNothing == stated) null else DynamicTest.dynamicTest(method) { held(method, row, wireJson.decodeFromJsonElement(ClientSurfaceCasesItem.serializer(), namingNothing)) }
        }
    }

    /** One thing a call does: through which route, to what, with what. */
    private data class Step(val route: String, val name: String, val sends: JsonObject)

    /** The steps a case states after its first, each as its row's `via` is stated. */
    private fun thenOf(case: ClientSurfaceCasesItem): List<Step> = case.then.orEmpty().map { step ->
        when (step) {
            is ClientSurfaceThenItem.Request -> Step("request", step.value.request, resolved(step.value.sends, fixtures).jsonObject)
            is ClientSurfaceThenItem.Content -> Step("content", step.value.content, resolved(step.value.sends, fixtures).jsonObject)
        }
    }

    private fun held(method: String, row: ClientSurfaceMethodsItem, case: ClientSurfaceCasesItem) = runBlocking {
        val (route, name) = routeOf(row.via)
        val sends = resolved(case.sends, fixtures).jsonObject
        val args = Args(case.args.jsonObject, fixtures)
        val recording = Recording()
        XynologClient(recording, recording, recording, ClientTiming()).use { client ->
            val call = calls.getValue(method)
            when (route) {
                "local" -> {
                    val heard = client.bus.framesOn(name, null)
                    call(client, args)
                    val frame = withTimeout(5_000) { heard.first() }.frame()
                    assertEquals(sends, frame.payload, "published ${frame.payload}, not $sends")
                }
                "observes" -> {
                    val reading = call(client, args) as Typed<*>
                    client.bus.emit(name, sends, null, null)
                    val delivered = when (val heard = withTimeout(5_000) { reading.first() }) {
                        is Heard.Delivered<*> -> heard.frame
                        is Refused -> throw AssertionError("a payload on ${heard.channel} was refused: its `${heard.refusal.member}` ${heard.refusal.reason.value}")
                    }
                    // What the reader handed over is what the case's payload is as its channel's type.
                    assertEquals(decoded(channelNamed(name), sends), delivered.payload)
                }
                else -> {
                    case.answers?.let { recording.answer(name, resolved(it, fixtures)) }
                    val made = Made(ever)
                    val running = launch(Dispatchers.Default) { call(client, args) }
                    for ((at, step) in (listOf(Step(route, name, sends)) + thenOf(case)).withIndex()) {
                        withTimeout(5_000) { while (recording.did.size <= at) delay(5) }
                        val did = recording.did[at]
                        // A request is an emit on its operation's request channel, as a drive is on its own.
                        val expected = if (step.route == "request" || step.route == "emit") "emit" else step.route
                        assertEquals(expected to step.name, did.route to did.name)
                        assertEquals(made.read(step.sends, did.sends), did.sends, "sent ${did.sends}, not ${step.sends}")
                    }
                    running.cancelAndJoin()
                }
            }
        }
    }
}
