import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1
import Synchronization
import Testing

@testable import Xynolog
@testable import XynologTesting

// A request's emit when its reply comes before the gateway has answered the emit. Emits go one at a
// time, so where the next one arrives, and when, says how the request's own ended.

private let operation = Operations.frameAddEntityType

/// An emit a gateway was sent, and the connection it came on, numbered from 0 in the order the
/// gateway took them.
private struct Emitted: Sendable {
  let request: BusEmitRequest
  let connection: Int
}

/// What a gateway does on a connection.
private enum Act: Sendable {
  case answer(Int, String)
  case openStream
  case say(String)
  case close

  func perform(on context: ChannelHandlerContext) {
    func write(_ part: HTTPServerResponsePart) { context.write(NIOAny(part), promise: nil) }
    switch self {
    case .answer(let status, let body):
      let headers = HTTPHeaders([
        ("Content-Type", "application/json"), ("Content-Length", String(body.utf8.count)),
      ])
      write(
        .head(
          HTTPResponseHead(version: .http1_1, status: .init(statusCode: status), headers: headers)))
      write(.body(.byteBuffer(ByteBuffer(string: body))))
      write(.end(nil))
    case .openStream:
      // A length no stream reaches keeps it open with nothing more to frame.
      let headers = HTTPHeaders([
        ("Content-Type", GatewayMedia.subscribeToBusAnswers), ("Content-Length", "1000000"),
      ])
      write(.head(HTTPResponseHead(version: .http1_1, status: .ok, headers: headers)))
    case .say(let text): write(.body(.byteBuffer(ByteBuffer(string: text))))
    case .close:
      context.close(promise: nil)
      return
    }
    context.flush()
  }
}

/// A gateway that opens the stream it is asked for, and holds each emit it is sent, unanswered,
/// until the test ends it.
private final class HoldingGateway: Sendable {
  private struct State: Sendable {
    var connections = 0
    var stream: (@Sendable (Act) -> Void)?
    var emits: [Int: @Sendable (Act) -> Void] = [:]
  }
  private let state = Mutex(State())
  let emits = Watched<[Emitted]>([])
  /// The connections that have closed.
  let closed = Watched<Set<Int>>([])

  func connected() -> Int {
    state.withLock { state in
      defer { state.connections += 1 }
      return state.connections
    }
  }
  func asked(
    _ path: String, _ body: Data, on connection: Int, act: @escaping @Sendable (Act) -> Void
  ) {
    switch path {
    case GatewayRoute.subscribeToBus.path:
      state.withLock { $0.stream = act }
      act(.openStream)
    case GatewayRoute.emitOnBus.path:
      guard let request = try? readJSON(BusEmitRequest.self, from: body) else {
        Issue.record("An emit that is no BusEmitRequest was sent")
        return act(.close)
      }
      state.withLock { $0.emits[connection] = act }
      emits.set(emits.value + [Emitted(request: request, connection: connection)])
    default:
      Issue.record("The gateway was asked \(path)")
      act(.close)
    }
  }
  func disconnected(_ connection: Int) { closed.set(closed.value.union([connection])) }

  /// The emit that is `nth` to arrive, from 0, once it has.
  func emit(_ nth: Int) async throws -> Emitted {
    try await withinTestDeadline { [emits] in
      for await arrived in emits where arrived.count > nth { return arrived[nth] }
      throw CancellationError()
    }
  }
  /// Says on the stream the reply to the request `emit` makes: its result, or, where it is not
  /// `readable`, a frame on its result's channel that BusFrame does not allow.
  func reply(to emit: Emitted, readable: Bool) throws {
    let correlation = try #require(emit.request.correlationId)
    let frame: JSONValue = .object([
      "channel": .string(operation.result.name), "correlationId": .string(correlation),
      "payload": readable
        ? .object(["response": .object(["changed": .bool(true)])]) : .string("no object"),
    ])
    let data = String(decoding: try JSONEncoder().encode(frame), as: UTF8.self)
    let stream = try #require(state.withLock { $0.stream })
    stream(.say("event: \(BusEventMessageEvent.busEvent.rawValue)\ndata: \(data)\n\n"))
  }
  /// Answers `emit` with `status`, or, with none, closes its connection unanswered.
  func end(_ emit: Emitted, status: Int?) throws {
    let act = try #require(state.withLock { $0.emits.removeValue(forKey: emit.connection) })
    switch status {
    case nil: act(.close)
    case 202?: act(.answer(202, #"{"subscribers":1}"#))
    case let refused?: act(.answer(refused, #"{"error":"refused"}"#))
    }
  }

  /// `run` with the base URL of this gateway and a client of it.
  func serve(_ run: @Sendable (String, HTTPClient) async throws -> Void) async throws {
    try await serving(
      { channel in
        // Pipelining assistance stops reading a connection until its response ends, and on kqueue a
        // connection's close is seen only by reading it.
        try channel.pipeline.syncOperations.configureHTTPServerPipeline(
          withPipeliningAssistance: false)
        try channel.pipeline.syncOperations.addHandler(HoldingEndpoint(self))
      }, run: run)
  }
}
private final class HoldingEndpoint: ChannelInboundHandler {
  typealias InboundIn = HTTPServerRequestPart
  private let gateway: HoldingGateway
  private let connection: Int
  private var path = ""
  private var body = Data()
  init(_ gateway: HoldingGateway) {
    self.gateway = gateway
    connection = gateway.connected()
  }
  func channelRead(context: ChannelHandlerContext, data: NIOAny) {
    switch unwrapInboundIn(data) {
    case .head(let head):
      path = head.uri
      body = Data()
    case .body(let chunk): body.append(contentsOf: chunk.readableBytesView)
    case .end:
      let loop = context.eventLoop
      let bound = NIOLoopBound(context, eventLoop: loop)
      gateway.asked(path, body, on: connection) { act in
        loop.execute { act.perform(on: bound.value) }
      }
    }
  }
  func channelInactive(context: ChannelHandlerContext) {
    gateway.disconnected(connection)
    context.fireChannelInactive()
  }
}

/// A request over `transport`, and its emit once the gateway holds it.
private func asked(_ gateway: HoldingGateway, over transport: HttpTransport) async throws -> (
  Task<ReceivedFrame, any Error>, Emitted
) {
  let payload = try wirePayload(FrameAddEntityTypeCommand(tag: "Person"))
  let asking = Task {
    try await transport.request(
      operation: operation.request.name, payload: payload, trace: nil, enqueued: nil)
  }
  return (asking, try await gateway.emit(0))
}
/// Until `asking` has settled with its reply: its result, or the refusal of what is not one.
private func expectSettled(_ asking: Task<ReceivedFrame, any Error>, readable: Bool) async throws {
  do {
    let reply = try await withinTestDeadline { try await asking.value }
    #expect(readable && reply.channel == operation.result.name)
  } catch let refused as TransportError {
    #expect(!readable && refused.reason == .error, "\(refused)")
  }
}
/// The connection the emit made after a request's arrives on, the gateway having been sent the
/// request's once.
private func nextEmitsConnection(
  _ gateway: HoldingGateway, over transport: HttpTransport
) async throws -> Int {
  let next = Task {
    try await transport.emit(
      channel: Channels.beckonHover.name, payload: ["annotationId": .string("annotation")],
      scope: nil, correlationId: nil, trace: nil)
  }
  let sent = try await gateway.emit(1)
  try #require(sent.request.channel == Channels.beckonHover.name, "the request's was sent again")
  try gateway.end(sent, status: 202)
  #expect(try await withinTestDeadline { try await next.value } == 1)
  return sent.connection
}

// The gateway publishes a reply, then answers the emit that asked for it: accepted, refused, its
// credential refused, or not at all.
@Test(arguments: [202, 503, 401, nil], [true, false])
func anEmitWhoseReplyComesFirstEndsTheAttemptItIsMakingAndMakesNoOther(
  status: Int?, readable: Bool
) async throws {
  let gateway = HoldingGateway()
  try await gateway.serve { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token",
      channels: [operation.result.name, operation.failure.name],
      timing: TransportTiming(
        emitRetry: RetryBudget(attempts: 4, initialDelayMs: 1, maxDelayMs: 1)),
      refresher: { _ in "another-token" })
    defer { transport.dispose() }
    let failures = Mutex<[TransportError]>([])
    transport.tellFailures { failure in failures.withLock { $0.append(failure) } }
    let (asking, emit) = try await asked(gateway, over: transport)
    try gateway.reply(to: emit, readable: readable)
    try await expectSettled(asking, readable: readable)
    try gateway.end(emit, status: status)
    let connection = try await nextEmitsConnection(gateway, over: transport)
    if status != nil { #expect(connection == emit.connection, "the emit's connection was closed") }
    #expect(failures.withLock { $0.map(\.status) } == (status == 202 ? [] : [status]))
  }
}

// Between its attempts an emit waits, for its backoff after a 503 and for another credential after
// a 401. The clock never moves, so neither wait ends of itself.
@Test(arguments: [503, 401])
func anEmitWaitingToBeSentAgainEndsOnceItsReplyHasCome(after status: Int) async throws {
  let gateway = HoldingGateway()
  try await gateway.serve { base, http in
    let clock = TestClock()
    let backoff = RetryBudget(attempts: 4, initialDelayMs: 20, maxDelayMs: 20)
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token",
      channels: [operation.result.name, operation.failure.name],
      timing: TransportTiming(emitRetry: backoff), clock: clock,
      refresher: { _ in
        try await clock.sleep(for: .milliseconds(backoff.maxDelayMs))
        return "another-token"
      })
    defer { transport.dispose() }
    let (asking, emit) = try await asked(gateway, over: transport)
    try gateway.end(emit, status: status)
    let latest = clock.now.advanced(by: .milliseconds(backoff.maxDelayMs))
    try await withinTestDeadline {
      while !clock.wakes.contains(where: { $0 <= latest }) {
        try await Task.sleep(for: .milliseconds(1))
      }
    }
    try gateway.reply(to: emit, readable: true)
    try await expectSettled(asking, readable: true)
    _ = try await nextEmitsConnection(gateway, over: transport)
  }
}

private enum GivenUp: CaseIterable, Sendable {
  case abandoned
  case disposed
  case disposedOnceReplied
}
@Test(arguments: GivenUp.allCases)
private func anEmitStillInFlightIsGivenUpWithItsRequestOrItsTransport(_ way: GivenUp) async throws {
  let gateway = HoldingGateway()
  try await gateway.serve { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token",
      channels: [operation.result.name, operation.failure.name], timing: TransportTiming(),
      clock: TestClock())
    defer { transport.dispose() }
    let (asking, emit) = try await asked(gateway, over: transport)
    switch way {
    case .abandoned: asking.cancel()
    case .disposed: transport.dispose()
    case .disposedOnceReplied:
      try gateway.reply(to: emit, readable: true)
      try await expectSettled(asking, readable: true)
      transport.dispose()
    }
    try await withinTestDeadline {
      for await closed in gateway.closed where closed.contains(emit.connection) { return }
      throw CancellationError()
    }
  }
}
