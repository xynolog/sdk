@testable import Xynolog

private func writerFixture() throws -> Agent {
  .agentPerson(AgentPerson(id: "did:web:kb.test:users:person"))
}
private let messageFixtureChecksum = String(repeating: "a", count: 64)

/// A run over a conversation that answers its turn `t-1`, still open.
private func openRunFixture(_ run: RunId) throws -> ConversationRun {
  ConversationRun(
    runId: run, answersTurnId: try TurnId("t-1"), given: [], shownFromTurnId: try TurnId("t-1"),
    by: try writerFixture(), started: "2026-11-04T00:00:01Z", state: .open)
}

/// The conversation `id`: one turn, `t-1`, and one run over it, `run-1`.
func conversationFixture(_ id: ConversationId) throws -> Conversation {
  Conversation(
    conversationId: id, title: "Where does it begin?",
    turns: [
      ConversationTurn(
        turnId: try TurnId("t-1"),
        message: ResourceAtChecksum(
          resourceId: try ResourceId("res-asked"), contentChecksum: messageFixtureChecksum),
        by: try writerFixture(), added: "2026-11-04T00:00:00Z")
    ], runs: [try openRunFixture(RunId("run-1"))])
}

/// The run `run` of `conversation`, which called one tool and was given no result yet.
func conversationRunFixture(_ run: RunId, of conversation: ConversationId) throws
  -> ConversationRunDetail
{
  ConversationRunDetail(
    conversationId: conversation, run: try openRunFixture(run),
    steps: [
      ToolCallsMade(
        calls: [
          ToolCallMade(
            callId: try CallId("call-1"), tool: "match_search",
            arguments: ToolArguments(["limit": ToolArgument(.number(5))]))
        ], by: try writerFixture(), called: "2026-11-04T00:00:02Z")
    ])
}

/// `event`, recorded about a conversation on `channel`, as a client hears it.
func conversationEventFixture(_ channel: String, _ event: [String: JSONValue]) throws -> Carried {
  .frame(
    ReceivedFrame(
      channel: channel,
      payload: try wirePayload(
        StoredEventResponse(
          id: "e-conversation", type: channel, timestamp: "2026-11-04T00:00:03Z",
          userId: UserId("did:web:kb.test:users:person"), version: 1, payload: event,
          metadata: EventMetadata(sequenceNumber: 1)))))
}
