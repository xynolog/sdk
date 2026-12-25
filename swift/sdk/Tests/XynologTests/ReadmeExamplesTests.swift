import Foundation
import Testing
import XynologTesting

@testable import Xynolog

@Test func readmeExamplesMatchAndRun() async throws {
  let examplesFile = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
    .appendingPathComponent("ReadmeExamples.swift")
  let source = try String(contentsOf: examplesFile, encoding: .utf8)
  let readme = try String(
    contentsOf: Checkout.repository.appendingPathComponent("swift/sdk/README.md"),
    encoding: .utf8)
  let examples = try source.components(separatedBy: "// README examples begin\n").dropFirst()
    .map { snippet in
      let end = try #require(snippet.range(of: "\n// README examples end"))
      return String(snippet[..<end.lowerBound])
    }
  let blocks = readme.components(separatedBy: "```swift\n").dropFirst().compactMap { block in
    block.range(of: "\n```").map { range in String(block[..<range.lowerBound]) }
  }
  #expect(!examples.isEmpty)
  #expect(blocks.sorted() == examples.sorted())

  let context = try decoded(
    GatheredContext.self, ProtocolData.clientStateUnits(Checkout.tree).fixtures.context)
  let resource: ResourceDescriptor
  switch context.focus {
  case .resource(let focus): resource = focus.resource
  case .annotation: throw ShapeFailure.shape("Expected a resource focus in the shared fixture")
  }
  let invalidTarget = KbTarget(
    id: "local", label: "Local",
    endpoint: .httpEndpoint(HttpEndpoint(host: "bad host", port: 4000, protocol: .http)))
  await #expect(throws: SignInError.self) {
    try await readFirstResource(resource.id, in: invalidTarget) { _ in
      Issue.record("An invalid endpoint produced a device code")
    }
  }

  let job = try JobId("job-1")
  let transport = ScriptedTransport(channels: bridgedChannels) { operation, _ in
    switch operation {
    case Channels.browseResourceRequested.name:
      try wirePayload(
        BrowseResourceResult(
          response: BrowseResourceResultResponse(resource: resource, lastSequence: 1)))
    case Channels.gatherResourceRequested.name:
      try wirePayload(GatherResourceComplete(resourceId: resource.id, response: context))
    case Channels.jobCreate.name:
      try wirePayload(JobCreatedResult(response: JobCreatedResultResponse(jobId: job)))
    default: throw ShapeFailure.shape("Unexpected README operation \(operation)")
    }
  }
  let client = try await XynologClient(transport: transport, timing: ClientTiming())
  defer { client.dispose() }
  let observation = Watched(false)
  let watching = Task {
    await watchResource(resource.id, using: client) { state in
      if case .ready(let read) = state, read.id == resource.id { observation.set(true) }
    }
  }
  defer { watching.cancel() }
  try await withinTestDeadline { for await shown in observation where shown { break } }

  let running = Task { try await generate(from: resource.id, using: client) }
  defer { running.cancel() }
  let completed = try await withinTestDeadline {
    while !transport.requestLog.contains(where: { $0.channel == Channels.jobCreate.name }) {
      try await Task.sleep(for: .milliseconds(2))
    }
    let completion = YieldJobCompleteCommand(resourceId: resource.id, jobId: job)
    transport.deliver(
      .frame(
        ReceivedFrame(channel: Channels.jobComplete.name, payload: try wirePayload(completion))))
    return try await running.value
  }
  #expect(completed.jobId == job)

  let probe = ProbeTransport(channels: bridgedChannels)
  surfaceReplies(probe, cloneAnswer: nil)
  let conversing = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { conversing.dispose() }
  try await converse(
    in: ConversationId("c-1"), asked: TurnId("t-1"), answered: TurnId("t-2"),
    run: RunId("run-1"), question: byteSourceOf(Data("Where does the river begin?".utf8)),
    instructions: byteSourceOf(Data("Answer in one sentence.".utf8)),
    answer: byteSourceOf(Data("It begins in the hills.".utf8)), using: conversing)
  #expect(
    probe.calls.map(\.name) == [
      "putMessage", "putGivenText", Operations.conversationStartRun.request.name, "putMessage",
    ])
  #expect(probe.calls.map { $0.payload["turnId"] } == [.string("t-1"), nil, nil, .string("t-2")])
  let started = try #require(probe.calls.first { $0.via == "request" })
  #expect(started.payload["givenResourceIds"] == .array([.string("uploaded")]))
}
