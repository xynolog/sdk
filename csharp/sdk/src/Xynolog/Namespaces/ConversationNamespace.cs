using Xynolog.Identifiers;
using Xynolog.Types;

namespace Xynolog.Namespaces;

/// <summary>Running a model over a conversation: what is recorded of a run before the model is asked, of each tool it
/// calls before that is run, and of a run that ends with no answer. A run that answers is ended by its turn
/// (<see cref="YieldNamespace.Message"/>).</summary>
internal sealed class ConversationNamespace : IConversationNamespace
{
    private readonly Bus wire;

    internal ConversationNamespace(Bus wire) => this.wire = wire;

    /// <summary>Records that a run starts, before the model is asked: the turn it answers, the texts it is given, each one
    /// that <see cref="YieldNamespace.GivenText"/> made, the oldest turn it is shown, and, when it is also shown the tool
    /// calls of the runs before it, the oldest turn it is shown those from.</summary>
    public Task StartRunAsync(ConversationId conversationId, RunId runId, TurnId answersTurnId, TurnId shownFromTurnId,
        IReadOnlyList<ResourceId> givenResourceIds, TurnId? callsShownFromTurnId = null, IReadOnlyList<Instrument>? instrument = null,
        CancellationToken cancellation = default) =>
        wire.RequestAsync(BusOperations.ConversationStartRun, new ConversationStartRunCommand
        {
            ConversationId = conversationId,
            RunId = runId,
            AnswersTurnId = answersTurnId,
            ShownFromTurnId = shownFromTurnId,
            GivenResourceIds = givenResourceIds,
            CallsShownFromTurnId = callsShownFromTurnId,
            Instrument = instrument,
        }, cancellation: cancellation);

    /// <summary>Records the tools the model calls, before any of them is run, with what it said beside them.</summary>
    public Task CallToolsAsync(ConversationId conversationId, RunId runId, IReadOnlyList<ToolCall> calls, string? said = null,
        IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        wire.RequestAsync(BusOperations.ConversationCallTools, new ConversationCallToolsCommand
        {
            ConversationId = conversationId,
            RunId = runId,
            Calls = calls,
            Said = said,
            Instrument = instrument,
        }, cancellation: cancellation);

    /// <summary>Records what became of one call, and what the model is told of it, word for word.</summary>
    public Task ReturnToolAsync(ConversationId conversationId, RunId runId, CallId callId, ToolCallOutcome outcome, string told,
        IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        wire.RequestAsync(BusOperations.ConversationReturnTool, new ConversationReturnToolCommand
        {
            ConversationId = conversationId,
            RunId = runId,
            CallId = callId,
            Outcome = outcome,
            Told = told,
            Instrument = instrument,
        }, cancellation: cancellation);

    /// <summary>Records that a run ended with no answer, and why.</summary>
    public Task EndRunAsync(ConversationId conversationId, RunId runId, RunEnd outcome, string? reason = null,
        IReadOnlyList<Instrument>? instrument = null, CancellationToken cancellation = default) =>
        wire.RequestAsync(BusOperations.ConversationEndRun, new ConversationEndRunCommand
        {
            ConversationId = conversationId,
            RunId = runId,
            Outcome = outcome,
            Reason = reason,
            Instrument = instrument,
        }, cancellation: cancellation);
}
