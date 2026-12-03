import Foundation
import Synchronization
import Testing

@testable import Xynolog

// `Bus.answer`, held to protocol/specs/src/bus/answer-cases.json: the table every SDK's answer to
// one request of an operation runs. Each case's frame is read as its channel's with `heard`, and
// handed to `answer` with a handler that does what the case's `handled` says, or fails the case
// when it is called and the case says it never is. What the answer sent is held to the case's
// `sends`.

/// One frame an answer sent: its channel, its payload as the wire writes it, and its correlation
/// id.
private struct Answered: Equatable, CustomStringConvertible {
  let channel: String
  let payload: JSONValue
  let correlationId: String?
  var description: String { "\(channel) \(payload) under \(correlationId ?? "none")" }
}

/// A transport that keeps what is emitted through it, and is asked nothing else.
private final class Kept: Transport {
  let baseUrl = "http://kb.test"
  let state = Watched<ConnectionState>(.open)
  private let kept = Mutex<[Answered]>([])
  var sent: [Answered] { kept.withLock { $0 } }
  func frames(_ channels: [String]) async throws -> Events<Carried> {
    throw TransportError(.error, "an answer reads no frames")
  }
  func subscribeToResource(_ resource: ResourceId) async -> ResourceHold { ResourceHold {} }
  func emit(
    channel: String, payload: [String: JSONValue], scope: ResourceId?, correlationId: String?,
    trace: TraceCarrier?
  ) async throws -> Int? {
    kept.withLock {
      $0.append(
        Answered(channel: channel, payload: .object(payload), correlationId: correlationId))
    }
    return 1
  }
  func request(
    operation: String, payload: [String: JSONValue], trace: TraceCarrier?,
    enqueued: (@Sendable () -> Void)?
  ) async throws -> ReceivedFrame {
    throw BusRequestError(.busRejected, "\(operation) is not asked here")
  }
  func tellFailures(to listener: @escaping @Sendable (TransportError) -> Void) {}
  func dispose() {}
}

/// An error of the handler's own, which is no `CommandError`, written as its message.
private struct Raised: Error, CustomStringConvertible {
  let description: String
}

/// What `answer` sends for one case of `operation`'s.
private func answering<Request, Result, Failure>(
  _ operation: Xynolog.Operation<Request, Result, Failure>
) -> @Sendable ([String: JSONValue]) async throws -> [Answered] {
  { item in
    let why = try required(item, "why").text
    let frame = try decoded(ReceivedFrame.self, required(item, "frame"))
    let handled = try item["handled"]?.object
    let transport = Kept()
    try await Bus(transport, timing: ClientTiming()).answer(
      operation, try heard(operation.request, .frame(frame))
    ) { _ in
      guard let handled else {
        Issue.record("the handler was handed a request it is never handed: \(why)")
        throw Raised(description: "never handed")
      }
      if let answers = handled["answers"] { return try decoded(Result.self, answers) }
      if let fails = handled["fails"] { throw try decoded(CommandError.self, fails) }
      throw Raised(description: try required(handled, "raises").text)
    }
    return transport.sent
  }
}

/// The operations the table's cases answer a request of, by name.
private let answerers: [String: @Sendable ([String: JSONValue]) async throws -> [Answered]] = [
  Operations.gatherLimitsRequested.request.name: answering(Operations.gatherLimitsRequested),
  Operations.browseDirectoryRequested.request.name: answering(Operations.browseDirectoryRequested),
  Operations.browseResourceRequested.request.name: answering(Operations.browseResourceRequested),
]

@Test func everyAnswerCaseSendsWhatTheTableStates() async throws {
  let cases = try required(Spec.read("bus/answer-cases.json").object, "cases").array
  #expect(!cases.isEmpty)
  for value in cases {
    let item = try value.object
    let why = try required(item, "why").text
    let operation = try required(item, "operation").text
    guard let answer = answerers[operation] else {
      Issue.record("no answer runs a request of \(operation): \(why)")
      continue
    }
    let expected: [Answered] =
      switch try required(item, "sends") {
      case .null: []
      case let sends:
        [
          Answered(
            channel: try required(sends.object, "channel").text,
            payload: try required(sends.object, "payload"),
            correlationId: try sends.object["correlationId"]?.text)
        ]
      }
    #expect(try await answer(item) == expected, "\(why)")
  }
}

/// A request of `gather:limits-requested` under `c-1`, as a typed read of its channel gives it.
private func askedForLimits() throws -> Heard<InferenceLimitsRequest> {
  try heard(
    Operations.gatherLimitsRequested.request,
    .frame(
      ReceivedFrame(
        channel: Operations.gatherLimitsRequested.request.name, correlationId: "c-1", payload: [:]
      )))
}

@Test func theTasksOwnCancellationIsThrownAgainAndNothingIsSent() async throws {
  let transport = Kept()
  let answering = Task {
    try await Bus(transport, timing: ClientTiming()).answer(
      Operations.gatherLimitsRequested, try askedForLimits()
    ) { _ in
      withUnsafeCurrentTask { $0?.cancel() }
      throw CancellationError()
    }
  }
  await #expect(throws: CancellationError.self) { try await answering.value }
  #expect(transport.sent.isEmpty)
}

@Test func aCancellationErrorWhileTheTaskIsNotCancelledIsAnsweredAsAFailure() async throws {
  let transport = Kept()
  try await Bus(transport, timing: ClientTiming()).answer(
    Operations.gatherLimitsRequested, try askedForLimits()
  ) { _ in throw CancellationError() }
  #expect(
    transport.sent == [
      Answered(
        channel: Operations.gatherLimitsRequested.failure.name,
        payload: .object(["message": .string(String(describing: CancellationError()))]),
        correlationId: "c-1")
    ])
}
