import Foundation
import Testing

@testable import Xynolog

private func watched<Value>(_ query: Cached<Value>) async throws -> Cached<Value>.AsyncIterator {
  var reader = query.makeAsyncIterator()
  while let state = await reader.next() {
    if case .ready = state { return reader }
  }
  throw ShapeFailure.shape("The query ended before it had a value")
}

// client/refresh.json: an event that names a run asks for that run alone, and one that names a
// conversation and no run for each run held of it.
@Test func anEventThatNamesARunAsksForItAloneAndOneThatNamesNoneForEachHeldOfItsConversation()
  async throws
{
  let transport = ProbeTransport(channels: bridgedChannels)
  let client = try await XynologClient(
    transport: transport, timing: ClientTiming(invalidationWindowMs: 1))
  defer { client.dispose() }
  let held = [("c-1", "run-1"), ("c-1", "run-2"), ("c-2", "run-1")]
  try await withinTestDeadline {
    var readers: [Cached<ConversationRunDetail>.AsyncIterator] = []
    for (conversation, run) in held {
      readers.append(
        try await watched(
          client.browse.conversationRun(
            conversationId: ConversationId(conversation), runId: RunId(run))))
    }
    #expect(transport.holds == 0, "A run is of no resource, so watching one holds no scope")
    transport.reset()
    // The last names a run that is held, so what the others wrongly asked for is counted by then.
    let events: [(conversation: String, run: String?, asks: [[String]])] = [
      ("c-1", "run-2", [["c-1", "run-2"]]), ("c-1", nil, [["c-1", "run-1"], ["c-1", "run-2"]]),
      ("c-1", "run-nobody-holds", []), ("c-3", nil, []), ("c-2", "run-1", [["c-2", "run-1"]]),
    ]
    var asked = 0
    for (conversation, run, asks) in events {
      var payload: [String: JSONValue] = ["conversationId": .string(conversation)]
      if let run { payload["runId"] = .string(run) }
      transport.deliver(
        try conversationEventFixture(Channels.yieldTurnAdded.name, payload))
      while transport.calls.count < asked + asks.count {
        try await Task.sleep(for: .milliseconds(1))
      }
      let names = try transport.calls.dropFirst(asked).map {
        [try required($0.payload, "conversationId").text, try required($0.payload, "runId").text]
      }
      #expect(Set(names) == Set(asks), "\(conversation), \(run ?? "no run")")
      asked = transport.calls.count
    }
    #expect(asked == 4)
    #expect(transport.calls.allSatisfy { $0.name == "getConversationRun" })
    readers.removeAll()
  }
}

@Test func watchingAConversationOrTheListOfThemHoldsNoScope() async throws {
  let transport = ProbeTransport(channels: bridgedChannels)
  surfaceReplies(transport, cloneAnswer: nil)
  let client = try await XynologClient(transport: transport, timing: ClientTiming())
  defer { client.dispose() }
  try await withinTestDeadline {
    let id = try ConversationId("c-1")
    let one = client.browse.conversation(id)
    let list = client.browse.conversations()
    #expect(one === client.browse.conversation(id))
    #expect(list === client.browse.conversations(filters: BrowseConversationsRequest()))
    let readers = (try await watched(one), try await watched(list))
    #expect(transport.holds == 0)
    _ = readers
  }
}

/// What refers to `res-1` as a client reads it, when the knowledge base answers with `entry`.
private func referring(_ entry: JSONValue) async throws -> [IncomingReference] {
  let transport = ProbeTransport(channels: bridgedChannels)
  transport.handle { _, _ in
    [
      "response": .object([
        "referencedBy": .array([entry]), "total": .number(1), "offset": .number(0),
        "limit": .number(50),
      ])
    ]
  }
  let client = try await XynologClient(transport: transport, timing: ClientTiming())
  defer { client.dispose() }
  return try await withinTestDeadline {
    try await client.gather.referencedBy(ResourceId("res-1")).fresh().referencedBy
  }
}

@Test func whatRefersToAResourceIsReadByItsKind() async throws {
  let target: JSONValue = .object([
    "source": .string("res-2"), "selector": .object(["exact": .string("the river")]),
  ])
  let annotation = try await referring(
    .object(["kind": .string("annotation"), "id": .string("ann-1"), "target": target]))
  #expect(
    annotation == [
      .annotationReference(
        AnnotationReference(
          id: try AnnotationId("ann-1"),
          target: AnnotationReferenceTarget(
            source: try ResourceId("res-2"),
            selector: AnnotationReferenceTargetSelector(exact: "the river"))))
    ])
  let conversation = try await referring(
    .object([
      "kind": .string("conversation"), "conversationId": .string("c-1"),
      "title": .string("Where does it begin?"),
    ]))
  #expect(
    conversation == [
      .conversationReference(
        ConversationReference(
          conversationId: try ConversationId("c-1"), title: "Where does it begin?"))
    ])
  // One that does not say what it is is no answer: the read fails.
  do {
    _ = try await referring(.object(["id": .string("ann-1"), "target": target]))
    Issue.record("A reference that says no kind was read")
  } catch let refused as TransportError {
    #expect(refused.reason == .error)
    #expect(refused.description.contains("referencedBy"), "\(refused)")
  }
}
