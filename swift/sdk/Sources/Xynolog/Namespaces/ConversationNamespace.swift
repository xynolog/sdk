struct ConversationNamespace: ConversationNamespaceProtocol {
  let wire: Bus

  func startRun(
    conversationId: ConversationId, runId: RunId, answersTurnId: TurnId, shownFromTurnId: TurnId,
    givenResourceIds: [ResourceId], callsShownFromTurnId: TurnId?, instrument: [Instrument]?
  ) async throws {
    _ = try await wire.request(
      Operations.conversationStartRun,
      ConversationStartRunCommand(
        conversationId: conversationId, runId: runId, answersTurnId: answersTurnId,
        givenResourceIds: givenResourceIds, shownFromTurnId: shownFromTurnId,
        callsShownFromTurnId: callsShownFromTurnId, instrument: instrument))
  }
  func callTools(
    conversationId: ConversationId, runId: RunId, calls: [ToolCall], said: String?,
    instrument: [Instrument]?
  ) async throws {
    _ = try await wire.request(
      Operations.conversationCallTools,
      ConversationCallToolsCommand(
        conversationId: conversationId, runId: runId, said: said, calls: calls,
        instrument: instrument))
  }
  func returnTool(
    conversationId: ConversationId, runId: RunId, callId: CallId, outcome: ToolCallOutcome,
    told: String, instrument: [Instrument]?
  ) async throws {
    _ = try await wire.request(
      Operations.conversationReturnTool,
      ConversationReturnToolCommand(
        conversationId: conversationId, runId: runId, callId: callId, outcome: outcome, told: told,
        instrument: instrument))
  }
  func endRun(
    conversationId: ConversationId, runId: RunId, outcome: RunEnd, reason: String?,
    instrument: [Instrument]?
  ) async throws {
    _ = try await wire.request(
      Operations.conversationEndRun,
      ConversationEndRunCommand(
        conversationId: conversationId, runId: runId, outcome: outcome, reason: reason,
        instrument: instrument))
  }
}
