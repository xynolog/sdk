@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.namespaces

import xynolog.bus.Operations
import xynolog.identifiers.CallId
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.types.ConversationCallToolsCommand
import xynolog.types.ConversationEndRunCommand
import xynolog.types.ConversationReturnToolCommand
import xynolog.types.ConversationStartRunCommand
import xynolog.types.Instrument
import xynolog.types.RunEnd
import xynolog.types.ToolCall
import xynolog.types.ToolCallOutcome
import java.util.concurrent.CompletableFuture

/**
 * Running a model over a conversation: what is recorded of a run before the
 * model is asked, of each tool it calls before that is run, and of a run that
 * ends with no answer. A run that answers is ended by its turn
 * (`yield.message`). Each call returns once the knowledge base says it is
 * recorded, and sends the `instrument` it is given, what it was done with, as
 * it is given. That a run started or ended then arrives on the `browse`
 * queries; no event says that it called a tool.
 */
public class ConversationNamespaceImpl internal constructor(private val links: Links) : ConversationNamespace {
    /**
     * Record that a run starts, before the model is asked: the turn it
     * answers, the oldest turn it is shown, the texts it is given, each one
     * `yield.givenText` made, and, when it is also shown the tool calls of the
     * runs before it, the oldest turn it is shown those from.
     */
    override suspend fun startRun(
        conversationId: ConversationId,
        runId: RunId,
        answersTurnId: TurnId,
        shownFromTurnId: TurnId,
        givenResourceIds: List<ResourceId>,
        callsShownFromTurnId: TurnId?,
        instrument: List<Instrument>?,
    ) {
        links.request(
            Operations.CONVERSATION_START_RUN,
            ConversationStartRunCommand(
                conversationId = conversationId,
                runId = runId,
                answersTurnId = answersTurnId,
                givenResourceIds = givenResourceIds,
                shownFromTurnId = shownFromTurnId,
                callsShownFromTurnId = callsShownFromTurnId,
                instrument = instrument,
            ),
        )
    }

    /** `startRun`, for Java. */
    @JvmExposeBoxed
    override fun startRunFuture(
        conversationId: ConversationId,
        runId: RunId,
        answersTurnId: TurnId,
        shownFromTurnId: TurnId,
        givenResourceIds: List<ResourceId>,
        callsShownFromTurnId: TurnId?,
        instrument: List<Instrument>?,
    ): CompletableFuture<Unit> =
        links.future { startRun(conversationId, runId, answersTurnId, shownFromTurnId, givenResourceIds, callsShownFromTurnId, instrument) }

    /** Record the tools the model calls, before any of them is run, with what it said beside them. */
    override suspend fun callTools(conversationId: ConversationId, runId: RunId, calls: List<ToolCall>, said: String?, instrument: List<Instrument>?) {
        links.request(
            Operations.CONVERSATION_CALL_TOOLS,
            ConversationCallToolsCommand(conversationId = conversationId, runId = runId, said = said, calls = calls, instrument = instrument),
        )
    }

    /** `callTools`, for Java. */
    @JvmExposeBoxed
    override fun callToolsFuture(
        conversationId: ConversationId,
        runId: RunId,
        calls: List<ToolCall>,
        said: String?,
        instrument: List<Instrument>?,
    ): CompletableFuture<Unit> = links.future { callTools(conversationId, runId, calls, said, instrument) }

    /** Record what became of one call, and what the model is told of it, word for word. */
    override suspend fun returnTool(
        conversationId: ConversationId,
        runId: RunId,
        callId: CallId,
        outcome: ToolCallOutcome,
        told: String,
        instrument: List<Instrument>?,
    ) {
        links.request(
            Operations.CONVERSATION_RETURN_TOOL,
            ConversationReturnToolCommand(conversationId = conversationId, runId = runId, callId = callId, outcome = outcome, told = told, instrument = instrument),
        )
    }

    /** `returnTool`, for Java. */
    @JvmExposeBoxed
    override fun returnToolFuture(
        conversationId: ConversationId,
        runId: RunId,
        callId: CallId,
        outcome: ToolCallOutcome,
        told: String,
        instrument: List<Instrument>?,
    ): CompletableFuture<Unit> = links.future { returnTool(conversationId, runId, callId, outcome, told, instrument) }

    /** Record that a run ended with no answer, and why. */
    override suspend fun endRun(conversationId: ConversationId, runId: RunId, outcome: RunEnd, reason: String?, instrument: List<Instrument>?) {
        links.request(
            Operations.CONVERSATION_END_RUN,
            ConversationEndRunCommand(conversationId = conversationId, runId = runId, outcome = outcome, reason = reason, instrument = instrument),
        )
    }

    /** `endRun`, for Java. */
    @JvmExposeBoxed
    override fun endRunFuture(conversationId: ConversationId, runId: RunId, outcome: RunEnd, reason: String?, instrument: List<Instrument>?): CompletableFuture<Unit> =
        links.future { endRun(conversationId, runId, outcome, reason, instrument) }
}
