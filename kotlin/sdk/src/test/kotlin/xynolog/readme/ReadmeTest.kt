@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.readme

import kotlinx.coroutines.async
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.put
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.ClientTiming
import xynolog.channels.BRIDGED_CHANNELS
import xynolog.http.HttpTransport
import xynolog.http.Realm
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.jobs.GENERATION_PARAMS
import xynolog.jobs.ended
import xynolog.jobs.obj
import xynolog.jobs.running
import xynolog.jobs.with
import xynolog.jobs.without
import xynolog.testing.Delay
import xynolog.testing.FaultyTransport
import xynolog.testing.GetAnnotations
import xynolog.testing.InMemoryContent
import xynolog.testing.PutGivenText
import xynolog.testing.PutMessage
import xynolog.testing.TestClient
import xynolog.transport.Frame
import xynolog.types.GetAnnotationsResponse
import xynolog.types.Instrument
import xynolog.types.PutMessageRequest
import xynolog.types.byteSourceOf
import xynolog.types.jsonOf
import xynolog.types.wireJson
import java.io.ByteArrayOutputStream
import java.io.PrintStream
import java.nio.file.Files
import java.nio.file.Path
import kotlin.io.path.extension
import kotlin.io.path.readText
import kotlin.time.Duration.Companion.seconds

private val README: String = Path.of("README.md").readText()

private val MARK = Regex("""<!-- readme: ([\w-]+) -->\n( *)```(kotlin|java)\n(.*?)\n\2```""", RegexOption.DOT_MATCHES_ALL)
private val FENCE = Regex("""(?m)^ *```(kotlin|java)$""")

/** Lines with as much of their indent taken off as all of them share. */
private fun dedented(lines: List<String>): String {
    val indent = lines.filter { it.isNotBlank() }.minOfOrNull { line -> line.takeWhile { it == ' ' }.length } ?: 0
    return lines.joinToString("\n") { it.drop(indent) }.trimEnd()
}

/** The README's Kotlin and Java blocks, by the name each is marked with. */
private fun blocks(): Map<String, String> = MARK.findAll(README).associate { it.groupValues[1] to dedented(it.groupValues[4].lines()) }

/** The regions of the programs' files, by name. */
private fun regions(): Map<String, String> = listOf(Path.of("src/test/kotlin/xynolog/readme"), Path.of("src/fromJava/java/xynolog/readme"))
    .flatMap { directory -> Files.list(directory).use { files -> files.filter { it.extension == "kt" || it.extension == "java" }.toList() } }
    .flatMap { file ->
        val lines = file.readText().lines()
        lines.withIndex().filter { (_, line) -> line.trim().startsWith("// readme: ") && line.trim() != "// readme: end" }.map { (at, line) ->
            val name = line.trim().removePrefix("// readme: ")
            val end = (at + 1 until lines.size).first { lines[it].trim() == "// readme: end" }
            name to dedented(lines.subList(at + 1, end))
        }
    }.toMap()

private val CONTEXT: JsonObject = Json.parseToJsonElement(
    """{"focus": {"kind": "resource", "resource": {"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []}}, "graph": {"nodes": [], "edges": []}, "metadata": {}}""",
).jsonObject

/** The README's programs: each Kotlin and Java block a region of a file the build compiles, word for word, and each Kotlin program run. */
class ReadmeTest {
    @Test
    fun everyKotlinAndJavaBlockIsAProgramWordForWordAndEveryProgramIsShown() {
        val shown = blocks()
        assertEquals(FENCE.findAll(README).count(), shown.size, "every Kotlin and Java block is marked with the program it is")
        val programs = regions()
        assertEquals(programs.keys.sorted(), shown.keys.sorted())
        for ((name, block) in shown) assertEquals(programs.getValue(name), block, "README's $name")
    }

    @Test
    fun theFirstProgramAsksTheKnowledgeBaseItsNameAndSaysIt() {
        Realm().use { realm ->
            realm.onEmit = { emit ->
                if (emit.getValue("channel").jsonPrimitive.content == "browse:kb-requested") {
                    realm.send(
                        buildJsonObject {
                            put("channel", "browse:kb-result")
                            put("payload", Json.parseToJsonElement("""{"response": {"name": "Papers", "domain": "kb.example"}}"""))
                            put("correlationId", emit.getValue("correlationId"))
                        },
                    )
                }
            }
            val shown = ByteArrayOutputStream()
            val standard = System.out
            System.setOut(PrintStream(shown, true))
            try {
                runBlocking { withTimeout(10.seconds) { main(arrayOf(realm.origin, "a-token")) } }
            } finally {
                System.setOut(standard)
            }
            assertEquals("Papers", shown.toString().trim())
            assertEquals(listOf("Bearer a-token"), realm.of("/bus/emit").map { it.authorization })
        }
    }

    @Test
    fun connectingMakesAClientOverHttp() {
        val client = connect("http://127.0.0.1:9", "a-token")
        assertTrue(client.transport is HttpTransport)
        client.close()
        client.transport.close()
    }

    @Test
    fun gatheringThenDelegatingFollowsTheJobToItsCompletion() = runTest(timeout = 10.seconds) {
        val made = TestClient(ClientTiming(), StandardTestDispatcher(testScheduler), testScheduler.timeSource)
        val transport = made.transport
        transport.queueReply("gather:requested", listOf(CONTEXT))
        val held = running("job-1", "yield", params = GENERATION_PARAMS)
        transport.queueReply("job:create", listOf(held.without("startedAt", "progress", "attempt", "holder", "heardAt").with("status" to "pending")))
        val following = async { gatherThenDelegate(made.client, ResourceId("res-1"), AnnotationId("ann-1")) }
        runCurrent()
        assertEquals(listOf("gather:requested", "job:create"), transport.requestLog.map { it.channel })
        transport.deliver(Frame("job:announce", obj("jobId" to "job-1", "job" to held.with("progress" to obj("percentage" to 50)))))
        val complete = ended(held, obj("outcome" to "completed", "result" to obj("truncated" to false, "citations" to 0, "citationsDropped" to 0)))
        transport.deliver(Frame("job:announce", obj("jobId" to "job-1", "job" to complete.with("made" to obj("resourceId" to "res-2", "resourceName" to "A summary")))))
        runCurrent()
        following.await()
        made.client.close()
        transport.close()
    }

    @Test
    fun watchingLiveShowsEachStateOfTheQuery() = runTest(timeout = 10.seconds) {
        val content = InMemoryContent()
        content.seedAnnotations(ResourceId("res-1"), wireJson.decodeFromJsonElement(GetAnnotationsResponse.serializer(), Json.parseToJsonElement("""{"annotations": [], "total": 0}""")))
        val made = TestClient(ClientTiming(), StandardTestDispatcher(testScheduler), testScheduler.timeSource, content = content)
        val watching = launch { watchingLive(made.client, ResourceId("res-1")) }
        runCurrent()
        assertEquals(listOf(GetAnnotations(ResourceId("res-1"))), content.calls)
        watching.cancel()
        made.client.close()
        made.transport.close()
    }

    @Test
    fun aConversationRecordsWhatTheModelIsGivenBetweenItsTwoTurns() = runTest(timeout = 10.seconds) {
        val dispatcher = StandardTestDispatcher(testScheduler)
        val transport = FaultyTransport(BRIDGED_CHANNELS, listOf(Delay(50)), context = dispatcher)
        transport.queueReply("conversation:start-run", listOf(null))
        val made = TestClient(ClientTiming(), dispatcher, testScheduler.timeSource, transport)
        val (conversation, asked, answered) = Triple(ConversationId("c-1"), TurnId("t-1"), TurnId("t-2"))
        val (question, answer) = byteSourceOf("Where does it begin?".toByteArray()) to byteSourceOf("In the hills.".toByteArray())
        val running = async { aConversation(made.client, conversation, asked, RunId("run-1"), answered, question, answer) }
        runCurrent()
        // The answer is not sent until the record has the run it is of.
        assertEquals(listOf(PutMessage::class, PutGivenText::class), made.content.calls.map { it::class })
        val started = """{"conversationId":"c-1","runId":"run-1","answersTurnId":"t-1","shownFromTurnId":"t-1","givenResourceIds":["test-content-2"],"instrument":[{"name":"gemma3:27b"}]}"""
        assertEquals("conversation:start-run" to jsonOf(started), transport.requestLog.single().let { it.channel to it.payload })
        advanceTimeBy(51)
        running.await()
        val written = PutMessageRequest("In the hills", answer, "text/markdown", asked, RunId("run-1"), listOf(Instrument(name = "gemma3:27b")))
        assertEquals(PutMessage(conversation, answered, written), made.content.calls.last())
        assertEquals(3, made.content.calls.size)
        made.client.close()
        transport.close()
    }
}
