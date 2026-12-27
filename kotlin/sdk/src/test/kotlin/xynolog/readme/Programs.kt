package xynolog.readme

import kotlinx.coroutines.flow.MutableStateFlow
import xynolog.ClientTiming
import xynolog.TransportTiming
import xynolog.XynologClient
import xynolog.channels.BRIDGED_CHANNELS
import xynolog.http.HttpContentTransport
import xynolog.http.HttpTransport
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.types.ByteSource
import xynolog.types.CacheState
import xynolog.types.GenerationJobParams
import xynolog.types.GivenTextKind
import xynolog.types.Instrument
import xynolog.types.JobComplete
import xynolog.types.JobRunning
import xynolog.types.PutGivenTextRequest
import xynolog.types.PutMessageRequest
import xynolog.types.byteSourceOf

/*
 * The README's Kotlin programs. Each region between `// readme: <name>` and
 * `// readme: end` is a block of README.md, word for word once its indent is
 * taken off (ReadmeTest holds the two together), and each is run there.
 */

/** Open a client of the knowledge base at `baseUrl`, signed in with `token`. */
internal fun connect(baseUrl: String, token: String): XynologClient {
    // readme: connect
    val transport = HttpTransport(baseUrl, MutableStateFlow(token), BRIDGED_CHANNELS, TransportTiming())
    val client = XynologClient(transport, HttpContentTransport(transport), transport, ClientTiming())
    // readme: end
    return client
}

/** Gather the context around an annotation, and delegate a summary of it as a `yield` job, following the job. */
internal suspend fun gatherThenDelegate(client: XynologClient, resource: ResourceId, annotation: AnnotationId) {
    // readme: gather-then-delegate
    val context = client.gather.annotation(resource, annotation).await().response
    val params = GenerationJobParams(title = "A summary", storageUri = "file://summary.md", context = context)
    client.yield.delegate(params).collect { job ->
        when (job) {
            is JobRunning -> println("under way: ${job.progress}")
            is JobComplete -> println("made ${job.made}")
            else -> {}
        }
    }
    // readme: end
}

/** Watch a resource's annotations: each state of the live query, until whoever runs this stops it. */
internal suspend fun watchingLive(client: XynologClient, resource: ResourceId) {
    // readme: watching-live
    client.browse.annotations(resource).collect { state ->
        when (state) {
            is CacheState.Pending -> {}
            is CacheState.Ready -> println("${state.value.size} annotations")
            is CacheState.Failed -> println("not read: ${state.error.message}")
        }
    }
    // readme: end
}

/** Ask a question in a conversation, record the run of a model over it, and add what the model answers. */
internal suspend fun aConversation(
    client: XynologClient,
    conversation: ConversationId,
    asked: TurnId,
    run: RunId,
    answered: TurnId,
    question: ByteSource,
    answer: ByteSource,
) {
    // readme: a-conversation
    // A conversation begins with its first turn.
    client.yield.message(conversation, asked, PutMessageRequest("Where does it begin?", question, "text/markdown")).await()

    // What a model is given is recorded before the model is asked.
    val instructions = byteSourceOf("Answer in one sentence.".toByteArray())
    val given = client.yield.givenText(PutGivenTextRequest(GivenTextKind.Instructions, instructions)).await()
    val model = listOf(Instrument(name = "gemma3:27b"))
    client.conversation.startRun(
        conversation,
        run,
        answersTurnId = asked,
        shownFromTurnId = asked,
        givenResourceIds = listOf(given.resourceId),
        instrument = model,
    )

    // Its answer is a turn after the question, and ends the run.
    val message = PutMessageRequest("In the hills", answer, "text/markdown", priorTurnId = asked, runId = run, instrument = model)
    client.yield.message(conversation, answered, message).await()
    // readme: end
}
