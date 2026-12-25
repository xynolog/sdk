// README examples begin
import AsyncHTTPClient
import Xynolog

func readFirstResource(
  _ resource: ResourceId, in kb: KbTarget,
  showCode: @Sendable (DeviceCode) -> Void
) async throws -> ResourceDescriptor {
  let http = HTTPClient(eventLoopGroupProvider: .singleton)
  let kept = MemorySignIn()
  let descriptor: ResourceDescriptor
  do {
    try await signInDevice(
      kb: kb, kept: kept, httpClient: http, timing: TransportTiming(), onCode: showCode)
    let opened = try await sessionFromKept(
      kb: kb, kept: kept, httpClient: http, clientTiming: ClientTiming(),
      transportTiming: TransportTiming())
    defer { opened.dispose() }
    try await opened.session.ready()
    descriptor = try await opened.client.browse.resource(resource).fresh()
  } catch {
    try? await http.shutdown()
    throw error
  }
  try await http.shutdown()
  return descriptor
}
// README examples end

// README examples begin
func generate(
  from resource: ResourceId, using client: XynologClient
) async throws -> YieldJobCompleteCommand {
  let context = try await client.gather.resource(resource)
  let run = try client.yield.delegate(
    GenerationJobParams(title: "Summary", storageUri: "file://summary.md", context: context))
  return try await run.completed()
}
// README examples end

// README examples begin
func watchResource(
  _ resource: ResourceId, using client: XynologClient,
  show: (CacheState<ResourceDescriptor>) -> Void
) async {
  for await state in client.browse.resource(resource) {
    switch state {
    case .pending: show(.pending)
    case .ready(let resource): show(.ready(value: resource))
    case .failed(let error): show(.failed(error: error))
    }
  }
}
// README examples end

// README examples begin
func converse(
  in conversation: ConversationId, asked: TurnId, answered: TurnId, run: RunId,
  question: ByteSource, instructions: ByteSource, answer: ByteSource, using client: XynologClient
) async throws {
  // A conversation begins with its first turn.
  _ = try await client.yield.message(
    conversationId: conversation, turnId: asked,
    data: PutMessageRequest(name: "Where does it begin?", file: question, format: "text/markdown")
  ).completed()

  // What a model is given is recorded before the model is asked.
  let given = try await client.yield.givenText(
    PutGivenTextRequest(madeAs: .instructions, file: instructions)
  ).completed()
  let model = [Instrument(name: "gemma3:27b")]
  try await client.conversation.startRun(
    conversationId: conversation, runId: run, answersTurnId: asked, shownFromTurnId: asked,
    givenResourceIds: [given.resourceId], instrument: model)

  // Its answer is a turn after the question, and ends the run.
  _ = try await client.yield.message(
    conversationId: conversation, turnId: answered,
    data: PutMessageRequest(
      name: "In the hills", file: answer, format: "text/markdown", priorTurnId: asked, runId: run,
      instrument: model)
  ).completed()
}
// README examples end
