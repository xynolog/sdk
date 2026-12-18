import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1
import NIOPosix
import Synchronization
import Testing

@testable import Xynolog
@testable import XynologTesting

// The time a client keeps, against protocol/specs/src/client/clock-cases.json. Each case builds its
// subject over a network faked in this process, on a TestClock that moves only when the case moves
// it, at this SDK's timings, which are the table's, and with a random source whose every draw is
// the lowest it can give. A `pass` moves the clock to each instant a sleeper falls due on the way,
// in turn, and lets what falls due run there, so a wait ends at the instant it was set to end, or
// the case fails. Each case runs on a CaseExecutor of its own, so a settle sees everything the case
// has made ready; what a network still owes it, NetworkWaits and the network's ledger say. What
// the table may say is held by its schema,
// protocol/specs/src/client/ClientClockCases.json, which
// Protocol's compiler, protocol/compiler, holds it to.

private func clockCases() throws -> [ProtocolData.ClientClockCasesCasesItem] {
  try ProtocolData.clientClockCases(Checkout.tree).cases
}

private struct ClockCaseFailure: Error, CustomStringConvertible {
  let description: String
  init(_ description: String) { self.description = description }
}

private struct LowestDraw: RandomNumberGenerator, Sendable {
  // A bounded draw maps 1 to the bottom of its range; it rejects 0, and draws again, for ever.
  mutating func next() -> UInt64 { 1 }
}

private final class Counter: Sendable {
  private let value = Mutex(0)
  @discardableResult func add() -> Int {
    value.withLock {
      $0 += 1
      return $0
    }
  }
  var count: Int { value.withLock { $0 } }
}

/// A count of the values `watched` comes to hold that `counts` counts, from now on, and its reader.
private func tally<Value: Sendable>(
  _ watched: Watched<Value>, _ counts: @escaping @Sendable (Value) -> Bool
) -> (Counter, Task<Void, Never>) {
  let counter = Counter()
  let values = watched.observations()
  let reader = spawn {
    for await value in values where counts(value) { counter.add() }
  }
  return (counter, reader)
}

// ── Settling ────────────────────────────────────────────────────────────

/// Lets what is ready run, and what that makes ready, without moving the clock, until nothing more
/// is: the case's executor has nothing left to run, and `owed` names nothing a network owes the
/// case. A network's work runs on threads of its own, which the executor does not see, so while a
/// network owes the case something the settle looks again, in real time, until it does not; a case
/// whose network still owes it something after testDeadlineMs is hung.
private func settled(_ executor: CaseExecutor, owed: () -> String?) async throws {
  let began = ContinuousClock.now
  while true {
    await executor.settle()
    guard let owing = owed() else { return }
    guard ContinuousClock.now - began < .milliseconds(testDeadlineMs) else {
      throw ClockCaseFailure("it did not settle: \(owing)")
    }
    try await Task.sleep(for: .milliseconds(1))
  }
}

// ── What a case drives ──────────────────────────────────────────────────

private struct Subject: Sendable {
  /// How many times what the subject counts has happened since the case began.
  let counted: @Sendable () -> Int
  /// What the network the subject speaks over owes it, or nil once it owes nothing.
  let owed: @Sendable () -> String?
  let act: (@Sendable () async throws -> Void)?
  let close: @Sendable () async throws -> Void
}

private typealias Build =
  @Sendable (ProtocolData.ClientClockCasesGiven?, TestClock, CaseExecutor) async throws -> Subject

private final class Holding: Sendable {
  private let holds = Mutex<[ResourceHold]>([])
  func keep(_ hold: ResourceHold) { holds.withLock { $0.append(hold) } }
}

// ── The network ─────────────────────────────────────────────────────────

/// A request the network was asked.
private struct Asked: Sendable {
  let path: String
  /// The scheme and the host the request named.
  let origin: String
  /// How many requests of its path the network has been asked, it among them.
  let nth: Int
}

private enum Reply: Sendable {
  case json(Int, [String: String], JSONValue)
  /// A stream held open, on which nothing is said.
  case held
  /// No answer at all.
  case silent
}

/// What a network in this process answers, and what it has heard: each request answered at once,
/// as `route` has it. Each count is taken before what it counts reaches the client.
private final class Ledger: Sendable {
  private struct Heard: Sendable {
    var asked: [String: Int] = [:]
    /// Requests heard to their end, each counted at once with how it was answered, so that no
    /// count shows a request heard and not yet answered.
    var arrived = 0
    /// Requests answered whole.
    var answered = 0
    /// Requests answered with a stream held open, and how many of those its readers have closed.
    var held = 0
    var heldClosed = 0
    /// Requests never answered, and how many of those their senders have closed.
    var silent = 0
    var silentClosed = 0
    /// Connections failed, each closed unanswered as its request arrived.
    var failed = 0
    var unrouted: [String] = []
  }
  private let route: @Sendable (Asked) -> Reply?
  private let heard = Mutex(Heard())
  /// The local ports of the connections the case's client made, each taken as the client sets the
  /// connection up, before it writes a byte on it.
  private let clientPorts = Mutex<Set<Int>>([])
  init(_ route: @escaping @Sendable (Asked) -> Reply?) { self.route = route }

  func clientConnected(from port: Int) { clientPorts.withLock { _ = $0.insert(port) } }
  /// Whether a connection from `port` is the case's client's. Asked once a connection has sent
  /// something, so after its client has said so. Every test of the process opens and closes
  /// servers on loopback, so a port this network holds may be one another test's client still
  /// tries: a connection from there is no request of the case's, and the network counts none of it.
  func fromClient(_ port: Int?) -> Bool {
    guard let port else { return false }
    return clientPorts.withLock { $0.contains(port) }
  }

  func answer(path: String, origin: String) -> Reply {
    let nth = heard.withLock { heard in
      heard.asked[path, default: 0] += 1
      return heard.asked[path, default: 0]
    }
    let reply =
      route(Asked(path: path, origin: origin, nth: nth))
      ?? {
        heard.withLock { $0.unrouted.append(path) }
        return .json(404, [:], .object(["error": .string("No route for \(path)")]))
      }()
    heard.withLock { heard in
      heard.arrived += 1
      switch reply {
      case .json: heard.answered += 1
      case .held: heard.held += 1
      case .silent: heard.silent += 1
      }
    }
    return reply
  }
  func closedStream() { heard.withLock { $0.heldClosed += 1 } }
  func closedUnanswered() { heard.withLock { $0.silentClosed += 1 } }
  /// A connection the network failed as its request arrived, counted as a request of
  /// `connectionPath`.
  func failedConnection() {
    heard.withLock { heard in
      heard.failed += 1
      heard.asked[connectionPath, default: 0] += 1
    }
  }
  func asked(_ path: String) -> Int { heard.withLock { $0.asked[path, default: 0] } }
  /// How many of the streams it held open their readers have closed.
  var closed: Int { heard.withLock { $0.heldClosed } }
  var unrouted: [String] { heard.withLock { $0.unrouted } }

  /// What this network owes a client whose waits on it `waits` counts, or nil once it owes nothing.
  /// Each of the client's waits for a head is for a request the network has heard, or a connection
  /// it failed; each that ended with its head, for an answer the network gave; each that ended
  /// without, for a request it never answered whose connection it has seen closed, or a connection
  /// it failed. Each of its reads of a body to its end is of an answer the network gave whole; each
  /// it stopped, of a stream whose close the network has seen; and each it is still reading, of a
  /// stream the network holds open.
  func owed(_ waits: NetworkWaits) -> String? {
    let head = waits.tally(.head)
    let body = waits.tally(.body)
    let cancelledOpen = waits.cancelledOpen
    if cancelledOpen != 0 {
      return "the client cancelled \(cancelledOpen) waits its HTTP client has yet to end"
    }
    return heard.withLock { heard in
      if head.begun != heard.arrived + heard.failed {
        return "the client sent \(head.begun) requests, and the network heard \(heard.arrived)"
          + " and failed \(heard.failed) connections"
      }
      if head.met != heard.answered + heard.held {
        return "the network answered \(heard.answered + heard.held) requests, and the client took"
          + " in \(head.met) answers"
      }
      if head.unmet != heard.silentClosed + heard.failed {
        return "the client gave up on \(head.unmet) requests, and the network saw"
          + " \(heard.silentClosed) unanswered ones closed and failed \(heard.failed) connections"
      }
      if body.met != heard.answered {
        return "the network answered \(heard.answered) requests whole, and the client read"
          + " \(body.met) bodies"
      }
      if body.unmet != heard.heldClosed {
        return "the client stopped reading \(body.unmet) streams, and the network saw"
          + " \(heard.heldClosed) closed"
      }
      let reading = body.begun - body.met - body.unmet
      if reading != heard.held - heard.heldClosed {
        return "the client reads \(reading) streams, and the network holds"
          + " \(heard.held - heard.heldClosed) open"
      }
      return nil
    }
  }
}

private final class Answering: ChannelInboundHandler {
  typealias InboundIn = HTTPServerRequestPart
  typealias OutboundOut = HTTPServerResponsePart
  private let ledger: Ledger
  private var head: HTTPRequestHead?
  private var holding = false
  private var unanswered = false
  init(_ ledger: Ledger) { self.ledger = ledger }
  func channelRead(context: ChannelHandlerContext, data: NIOAny) {
    switch unwrapInboundIn(data) {
    case .head(let head):
      guard ledger.fromClient(context.remoteAddress?.port) else {
        context.close(promise: nil)
        return
      }
      self.head = head
    case .body: break
    case .end:
      guard let head, let host = head.headers.first(name: "Host") else { return }
      let path = String(head.uri.prefix { $0 != "?" })
      switch ledger.answer(path: path, origin: "http://" + host) {
      case .silent: unanswered = true
      case .held:
        holding = true
        let headers = HTTPHeaders([
          ("Content-Type", "text/event-stream"), ("Content-Length", "1000000"),
        ])
        context.writeAndFlush(
          wrapOutboundOut(
            .head(HTTPResponseHead(version: .http1_1, status: .ok, headers: headers))),
          promise: nil)
      case .json(let status, let stated, let body):
        guard let encoded = try? JSONEncoder().encode(body) else { return }
        var headers = HTTPHeaders([
          ("Content-Type", "application/json"), ("Content-Length", String(encoded.count)),
        ])
        for (name, value) in stated { headers.add(name: name, value: value) }
        let response = HTTPResponseHead(
          version: .http1_1, status: HTTPResponseStatus(statusCode: status), headers: headers)
        context.write(wrapOutboundOut(.head(response)), promise: nil)
        context.write(wrapOutboundOut(.body(.byteBuffer(ByteBuffer(bytes: encoded)))), promise: nil)
        context.writeAndFlush(wrapOutboundOut(.end(nil)), promise: nil)
      }
    }
  }
  func channelInactive(context: ChannelHandlerContext) {
    if holding { ledger.closedStream() }
    if unanswered { ledger.closedUnanswered() }
    context.fireChannelInactive()
  }
}

/// A network in this process, over loopback, and a client of it whose waits on it the case's
/// NetworkWaits counts.
private struct Loopback: Sendable {
  let base: String
  let port: Int
  let http: HTTPClient
  let server: any NIOCore.Channel
  let ledger: Ledger
  let waits: NetworkWaits
  static func open(_ ledger: Ledger) async throws -> Loopback {
    guard let waits = NetworkWaits.bound else {
      throw ClockCaseFailure("A network was opened outside a case, which counts no waits on it")
    }
    let server = try await ServerBootstrap(group: MultiThreadedEventLoopGroup.singleton)
      .childChannelInitializer { channel in
        channel.eventLoop.makeCompletedFuture {
          // Pipelining assistance stops reading a connection until its response ends, and a held
          // stream's never does. On kqueue a peer's close is seen only by reading, so it would
          // never reach channelInactive there; epoll reports it unasked.
          try channel.pipeline.syncOperations.configureHTTPServerPipeline(
            withPipeliningAssistance: false)
          try channel.pipeline.syncOperations.addHandler(Answering(ledger))
        }
      }.bind(host: "127.0.0.1", port: 0).get()
    guard let port = server.localAddress?.port else {
      throw ClockCaseFailure("The loopback network has no port")
    }
    let http = HTTPClient(
      eventLoopGroup: MultiThreadedEventLoopGroup.singleton,
      configuration: HTTPClient.Configuration(http1_1ConnectionDebugInitializer: { channel in
        guard let port = channel.localAddress?.port else {
          return channel.eventLoop.makeFailedFuture(
            ClockCaseFailure("A connection of the case's client has no local port"))
        }
        ledger.clientConnected(from: port)
        return channel.eventLoop.makeSucceededVoidFuture()
      }))
    return Loopback(
      base: "http://127.0.0.1:\(port)", port: port, http: http, server: server, ledger: ledger,
      waits: waits)
  }
  /// What the network owes the client, or nil once it owes nothing.
  func owed() -> String? { ledger.owed(waits) }
  func close() async throws {
    try await http.shutdown()
    try await server.close().get()
  }
}

// ── The gateway ─────────────────────────────────────────────────────────

private let subscribePath = "/bus/subscribe"
private let emitPath = "/bus/emit"
private let healthPath = "/api/health"

private enum StreamAnswer: Sendable { case holds, refuses, never }

private struct Gateway: Sendable {
  let stream: StreamAnswer
  let ledger: Ledger
  let loopback: Loopback
  let transport: HttpTransport

  /// A gateway that answers a subscribe as `stream` says, refuses the paths `refused` names with a
  /// 503, and never answers the paths `unanswered` names, and a transport to it, holding a token, so
  /// its stream is set going. Its refusals carry a `Retry-After` of `retryAfterSeconds`, when it
  /// states one.
  static func open(
    _ stream: StreamAnswer, retryAfterSeconds: Int? = nil, refused: Set<String> = [],
    unanswered: Set<String> = [], clock: TestClock
  ) async throws -> Gateway {
    var stated: [String: String] = [:]
    if let retryAfterSeconds { stated["Retry-After"] = String(retryAfterSeconds) }
    let refusal = Reply.json(503, stated, .object(["error": .string("The gateway is not ready")]))
    let ledger = Ledger { asked in
      if unanswered.contains(asked.path) { return .silent }
      if refused.contains(asked.path) { return refusal }
      guard asked.path == subscribePath else { return nil }
      switch stream {
      case .holds: return .held
      case .never: return .silent
      case .refuses: return refusal
      }
    }
    let loopback = try await Loopback.open(ledger)
    let transport = HttpTransport(
      baseUrl: loopback.base, httpClient: loopback.http, token: "a-token",
      channels: bridgedChannels, timing: TransportTiming(), clock: clock, random: LowestDraw())
    return Gateway(stream: stream, ledger: ledger, loopback: loopback, transport: transport)
  }

  func close() async throws {
    transport.dispose()
    try await loopback.close()
    let unrouted = ledger.unrouted
    guard unrouted.isEmpty else {
      throw ClockCaseFailure("The gateway was asked \(unrouted), which the subject does not answer")
    }
  }
}

private func refusedStream(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws -> Subject
{
  let gateway = try await Gateway.open(
    .refuses, retryAfterSeconds: given?.retryAfterSeconds, clock: clock)
  return Subject(
    counted: { gateway.ledger.asked(subscribePath) }, owed: gateway.loopback.owed, act: nil,
    close: gateway.close)
}

private func unansweredStream(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws
  -> Subject
{
  let gateway = try await Gateway.open(.never, clock: clock)
  return Subject(
    counted: { gateway.ledger.asked(subscribePath) }, owed: gateway.loopback.owed, act: nil,
    close: gateway.close)
}

private func degradedStream(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws
  -> Subject
{
  let gateway = try await Gateway.open(
    .refuses, retryAfterSeconds: given?.retryAfterSeconds, clock: clock)
  let (degraded, reader) = tally(gateway.transport.state) { $0 == .degraded }
  return Subject(
    counted: { degraded.count }, owed: gateway.loopback.owed, act: nil,
    close: {
      reader.cancel()
      try await gateway.close()
    })
}

private func scopeTaken(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws -> Subject
{
  let gateway = try await Gateway.open(.holds, clock: clock)
  let holding = Holding()
  let resource = try ResourceId("res-1")
  return Subject(
    counted: { gateway.ledger.asked(subscribePath) }, owed: gateway.loopback.owed,
    act: { holding.keep(await gateway.transport.subscribeToResource(resource)) },
    close: gateway.close)
}

private func scopeLetGo(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _ executor: CaseExecutor
)
  async throws -> Subject
{
  let gateway = try await Gateway.open(.holds, clock: clock)
  try await settled(executor, owed: gateway.loopback.owed)
  guard gateway.transport.state.value == .open else {
    throw ClockCaseFailure("The stream did not open: it is \(gateway.transport.state.value)")
  }
  let hold = await gateway.transport.subscribeToResource(try ResourceId("res-1"))
  return Subject(
    counted: { gateway.ledger.asked(subscribePath) }, owed: gateway.loopback.owed,
    act: { hold.dispose() }, close: gateway.close)
}

private func handoffLinger(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws
  -> Subject
{
  let gateway = try await Gateway.open(.holds, clock: clock)
  let holding = Holding()
  let resource = try ResourceId("res-1")
  return Subject(
    counted: { gateway.ledger.closed }, owed: gateway.loopback.owed,
    act: { holding.keep(await gateway.transport.subscribeToResource(resource)) },
    close: gateway.close)
}

private func unansweredRequest(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws
  -> Subject
{
  let gateway = try await Gateway.open(.holds, unanswered: [healthPath], clock: clock)
  let unanswered = Counter()
  let asking = spawn {
    do { _ = try await gateway.transport.healthCheck() } catch let failure as TransportError
      where failure.status == nil
    { unanswered.add() }
  }
  return Subject(
    counted: { unanswered.count }, owed: gateway.loopback.owed,
    act: nil,
    close: {
      asking.cancel()
      try await gateway.close()
    })
}

private func unansweredEmit(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws
  -> Subject
{
  let gateway = try await Gateway.open(.holds, unanswered: [emitPath], clock: clock)
  let emitting = spawn {
    try await gateway.transport.emit(
      channel: Channels.beckonHover.name, payload: ["annotationId": .string("ann-1")], scope: nil,
      correlationId: nil, trace: nil)
  }
  return Subject(
    counted: { gateway.ledger.asked(emitPath) }, owed: gateway.loopback.owed, act: nil,
    close: {
      emitting.cancel()
      try await gateway.close()
    })
}

/// How a bus request ended.
private enum Ending: Sendable, Equatable {
  case answered
  case timedOut
  case otherwise(String)
}

private final class Ended: Sendable {
  private let ending = Mutex<Ending?>(nil)
  func tell(_ ended: Ending) { ending.withLock { $0 = ended } }
  var value: Ending? { ending.withLock { $0 } }
}

/// A bus request of a resource's events, made as the case begins by a bus on the case's clock,
/// which keeps the request's deadline, over a gateway that holds its stream open and refuses every
/// emit; how it ended, once it has; and the task that asks it.
private func refusedRequest(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock
) async throws -> (Gateway, Ended, Task<Void, Never>) {
  let gateway = try await Gateway.open(
    .holds, retryAfterSeconds: given?.retryAfterSeconds, refused: [emitPath],
    clock: clock)
  let ended = Ended()
  let bus = Bus(gateway.transport, timing: ClientTiming(), clock: clock)
  let asking = spawn {
    do {
      _ = try await bus.request(
        Operations.browseEventsRequested, BrowseEventsRequest(resourceId: try ResourceId("res-1")))
      ended.tell(.answered)
    } catch let failure as BusRequestError where failure.reason == .busTimeout {
      ended.tell(.timedOut)
    } catch {
      ended.tell(.otherwise("\(error)"))
    }
  }
  return (gateway, ended, asking)
}

private func refusedBusRequest(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws
  -> Subject
{
  // How the request fails is what timedOutBusRequest counts.
  let (gateway, _, asking) = try await refusedRequest(given, clock)
  return Subject(
    counted: { gateway.ledger.asked(emitPath) }, owed: gateway.loopback.owed, act: nil,
    close: {
      asking.cancel()
      try await gateway.close()
    })
}

private func timedOutBusRequest(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws
  -> Subject
{
  let (gateway, ended, asking) = try await refusedRequest(given, clock)
  return Subject(
    counted: { ended.value == .timedOut ? 1 : 0 },
    owed: gateway.loopback.owed, act: nil,
    close: {
      asking.cancel()
      try await gateway.close()
      if case .otherwise(let failure) = ended.value {
        throw ClockCaseFailure("The request ended otherwise: \(failure)")
      }
    })
}

// ── The issuer ──────────────────────────────────────────────────────────

private let issuerPath = "/realms/xynolog"

/// A knowledge base that trusts an issuer, and the issuer: what a device grant asks. Its code lives
/// 900 seconds, with the interval the case states, and its token endpoint answers each ask with the
/// next of the case's answers, the last repeating.
private func deviceGrant(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws -> Subject
{
  let interval = given?.intervalSeconds
  guard let answers = given?.answers, !answers.isEmpty else {
    throw ClockCaseFailure("The token endpoint has no answers")
  }
  let ledger = Ledger { asked in
    let issuer = asked.origin + issuerPath
    switch asked.path {
    case "/.well-known/oauth-protected-resource":
      return .json(
        200, [:],
        .object([
          "resource": .string(asked.origin), "authorization_servers": .array([.string(issuer)]),
          "bearer_methods_supported": .array([.string("header")]),
        ]))
    case issuerPath + "/.well-known/openid-configuration":
      return .json(
        200, [:],
        .object([
          "issuer": .string(issuer), "authorization_endpoint": .string(issuer + "/auth"),
          "token_endpoint": .string(issuer + "/token"),
          "device_authorization_endpoint": .string(issuer + "/device"),
        ]))
    case issuerPath + "/device":
      var minted: [String: JSONValue] = [
        "device_code": .string("the-device-code"), "user_code": .string("WDJB-MJHT"),
        "verification_uri": .string(asked.origin + "/device"), "expires_in": .number(900),
      ]
      if let interval { minted["interval"] = .number(Double(interval)) }
      return .json(200, [:], .object(minted))
    case issuerPath + "/token":
      return .json(
        400, [:], .object(["error": .string(answers[min(asked.nth, answers.count) - 1])]))
    default: return nil
    }
  }
  let loopback = try await Loopback.open(ledger)
  let kb = KbTarget(
    id: "kb-alpha", label: "Alpha",
    endpoint: .httpEndpoint(HttpEndpoint(host: "127.0.0.1", port: loopback.port, protocol: .http)))
  let signingIn = spawn {
    try await signInDevice(
      kb: kb, kept: MemorySignIn(), httpClient: loopback.http, timing: TransportTiming(),
      clock: clock
    ) {
      _ in
    }
  }
  return Subject(
    counted: { ledger.asked(issuerPath + "/token") }, owed: loopback.owed,
    act: nil,
    close: {
      signingIn.cancel()
      try await loopback.close()
      let unrouted = ledger.unrouted
      guard unrouted.isEmpty else {
        throw ClockCaseFailure(
          "The issuer was asked \(unrouted), which a device grant does not ask")
      }
    })
}

// ── An agent's sign-in ──────────────────────────────────────────────────

private let namingPath = GatewayRoute.getCurrentUser.path
/// Not a path: what the ledger counts a request to an unreachable gateway as, whose connection
/// fails as the request arrives.
private let connectionPath = "connection"

/// Fails each connection as its request arrives: counts it, when it is the case's client's, then
/// closes it unanswered. Closing it
/// as it is accepted instead lets the close reach AsyncHTTPClient before its pool has set the
/// connection up, which the pool takes for a connection never made and makes again for the same
/// request (retryConnectionEstablishment), so one request would be counted as two tries.
private final class Unreachable: ChannelInboundHandler {
  typealias InboundIn = ByteBuffer
  private let ledger: Ledger
  init(_ ledger: Ledger) { self.ledger = ledger }
  func channelRead(context: ChannelHandlerContext, data: NIOAny) {
    if ledger.fromClient(context.remoteAddress?.port) { ledger.failedConnection() }
    context.close(promise: nil)
  }
}

/// A gateway every connection to which fails, each closed as its request arrives: its server, and
/// the base a client names it by.
private func unreachableGateway(_ ledger: Ledger) async throws -> (
  server: any NIOCore.Channel, base: String
) {
  let server = try await ServerBootstrap(group: MultiThreadedEventLoopGroup.singleton)
    .childChannelInitializer { channel in
      channel.eventLoop.makeCompletedFuture {
        try channel.pipeline.syncOperations.addHandler(Unreachable(ledger))
      }
    }.bind(host: "127.0.0.1", port: 0).get()
  guard let port = server.localAddress?.port else {
    throw ClockCaseFailure("The unreachable gateway has no port")
  }
  return (server, "http://127.0.0.1:\(port)")
}

/// An agent's issuer, which grants another token each time it is asked, issued now, by the wall
/// clock, and living an hour, or answers its grant with `grantStatus` when it states one, and its
/// gateway, which names the agent, or answers its naming request with `namingStatus` when it
/// states one.
private func agentServers(grantStatus: Int?, namingStatus: Int?) -> Ledger {
  Ledger { asked in
    let issuer = asked.origin + issuerPath
    switch asked.path {
    case issuerPath + "/.well-known/openid-configuration":
      return .json(
        200, [:],
        .object(["issuer": .string(issuer), "token_endpoint": .string(issuer + "/token")]))
    case issuerPath + "/token":
      if let grantStatus {
        return .json(grantStatus, [:], .object(["error": .string("temporarily_unavailable")]))
      }
      let iat = Date().timeIntervalSince1970.rounded(.down)
      let claims: JSONValue = .object([
        "iat": .number(iat), "exp": .number(iat + 3600), "jti": .number(Double(asked.nth)),
      ])
      guard let token = try? jwt(claims) else { return nil }
      return .json(
        200, [:],
        .object([
          "access_token": .string(token), "token_type": .string("Bearer"),
          "expires_in": .number(3600),
        ]))
    case namingPath:
      if let namingStatus { return .json(namingStatus, [:], .object([:])) }
      return .json(
        200, [:],
        .object([
          "did": .string("did:web:example.org:agents:smelter"), "email": .null,
          "name": .string("Smelter"), "image": .null, "domain": .string("example.org"),
        ]))
    default: return nil
    }
  }
}

/// An agent's sign-in at `agentServers`, or at a gateway that it cannot reach when `unreachable`.
/// It counts the grants, the naming requests, and the connections it tried.
private func agentSignIn(grantStatus: Int?, namingStatus: Int?, unreachable: Bool, clock: TestClock)
  async throws -> Subject
{
  let ledger = agentServers(grantStatus: grantStatus, namingStatus: namingStatus)
  let loopback = try await Loopback.open(ledger)
  let refusing = unreachable ? try await unreachableGateway(ledger) : nil
  let gateway = refusing?.base ?? loopback.base
  let service = ServiceToken(
    credential: .secret(
      issuer: loopback.base + issuerPath, clientId: "smelter", clientSecret: "a-client-secret"),
    httpClient: loopback.http, timing: TransportTiming(), clock: clock)
  let agent = AgentToken(
    gateway: gateway, service: service, httpClient: loopback.http, timing: TransportTiming(),
    random: LowestDraw())
  let signingIn = spawn { try await agent.signIn() }
  return Subject(
    counted: {
      ledger.asked(issuerPath + "/token") + ledger.asked(namingPath) + ledger.asked(connectionPath)
    }, owed: loopback.owed, act: nil,
    close: {
      signingIn.cancel()
      agent.dispose()
      try await refusing?.server.close().get()
      try await loopback.close()
      let unrouted = ledger.unrouted
      guard unrouted.isEmpty else {
        throw ClockCaseFailure(
          "The issuer or the gateway was asked \(unrouted), which an agent's sign-in does not ask")
      }
    })
}

private func givenStatus(_ given: ProtocolData.ClientClockCasesGiven?) throws -> Int {
  guard let status = given?.status else { throw ClockCaseFailure("The case states no status") }
  return status
}

private func refusedAgentSignIn(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws
  -> Subject
{
  try await agentSignIn(
    grantStatus: nil, namingStatus: givenStatus(given), unreachable: false, clock: clock)
}

private func unreachableAgentSignIn(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
) async throws
  -> Subject
{
  try await agentSignIn(grantStatus: nil, namingStatus: nil, unreachable: true, clock: clock)
}

private func refusedAgentGrant(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws
  -> Subject
{
  try await agentSignIn(
    grantStatus: givenStatus(given), namingStatus: nil, unreachable: false, clock: clock)
}

// ── One account's token ─────────────────────────────────────────────────

/// An agent of an account at `agentServers`, signed in, and the account's one ServiceToken, which
/// the agent was made with and which the case asks as the account's second client.
private struct Account: Sendable {
  let ledger: Ledger
  let loopback: Loopback
  let service: ServiceToken
  let agent: AgentToken

  static func signedIn(clock: TestClock) async throws -> Account {
    let ledger = agentServers(grantStatus: nil, namingStatus: nil)
    let loopback = try await Loopback.open(ledger)
    let service = ServiceToken(
      credential: .secret(
        issuer: loopback.base + issuerPath, clientId: "smelter", clientSecret: "a-client-secret"),
      httpClient: loopback.http, timing: TransportTiming(), clock: clock)
    let agent = AgentToken(
      gateway: loopback.base, service: service, httpClient: loopback.http,
      timing: TransportTiming(), random: LowestDraw())
    try await agent.signIn()
    return Account(ledger: ledger, loopback: loopback, service: service, agent: agent)
  }

  /// The case's subject, which does `act` and counts grants.
  func subject(act: @escaping @Sendable () async throws -> Void) -> Subject {
    Subject(
      counted: { ledger.asked(issuerPath + "/token") }, owed: loopback.owed, act: act,
      close: {
        agent.dispose()
        try await loopback.close()
        let unrouted = ledger.unrouted
        guard unrouted.isEmpty else {
          throw ClockCaseFailure(
            "The account's clients asked \(unrouted), which they do not ask")
        }
      })
  }
}

private func sharedAccountToken(
  _: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
) async throws -> Subject {
  let account = try await Account.signedIn(clock: clock)
  let service = account.service
  return account.subject { _ = try await service.token() }
}

private func refusedAccountToken(
  _: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
) async throws -> Subject {
  let account = try await Account.signedIn(clock: clock)
  let (service, agent) = (account.service, account.agent)
  let holding = Watched(try await service.token())
  return account.subject {
    let refused = holding.value
    async let agentRenewed = agent.refresh(agent.token.value)
    async let renewed = service.renew(refused: refused)
    _ = try await agentRenewed
    holding.set(try await renewed)
    _ = try await service.renew(refused: refused)
  }
}

// ── A session ───────────────────────────────────────────────────────────

private let alphaKb = KbTarget(
  id: "kb-alpha", label: "Alpha",
  endpoint: .httpEndpoint(HttpEndpoint(host: "localhost", port: 4000, protocol: .http)))

/// A session signed in on a token issued now, by the wall clock, that lives `lifetimeSeconds`, and
/// renewed every time with a token that lives as long, issued when it renews.
private func renewal(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
) async throws
  -> Subject
{
  guard let lifetime = given?.lifetimeSeconds else {
    throw ClockCaseFailure("A renewal's case states how long its tokens live")
  }
  let issued = Counter()
  let renewals = Counter()
  @Sendable func token() throws -> String {
    let iat = Date().timeIntervalSince1970.rounded(.down)
    return try jwt(
      .object([
        "iat": .number(iat), "exp": .number(iat + Double(lifetime)),
        "jti": .number(Double(issued.add())),
      ]))
  }
  let kept = MemorySignIn(
    StoredSession(
      access: AccessToken(try token()), refresh: "a-refresh-token", clientId: scriptClientID,
      tokenEndpoint: "http://issuer.test/realms/xynolog/token"))
  let client = try await XynologClient(
    transport: ScriptedTransport(channels: bridgedChannels, clock: clock), timing: ClientTiming(),
    clock: clock)
  let session = XynologSession(
    kb: alphaKb, client: client, kept: kept, forget: { await kept.forget() },
    renew: { _ in
      renewals.add()
      return try token()
    },
    validate: { _ in
      try UserResponse(
        did: UserId("did:web:example.org:users:alice"), email: nil, name: "Alice",
        image: nil, domain: "example.org")
    }, reconnectMs: TransportTiming().reconnectMs, random: RandomSource(LowestDraw()))
  await session.start()
  return Subject(
    counted: { renewals.count }, owed: { nil }, act: nil,
    close: {
      session.dispose()
      client.dispose()
    })
}

// ── A worker's claims ───────────────────────────────────────────────────

/// A worker's claims over a transport that answers `job:claim` with one job, claimed as the case
/// begins; `act` reports that job's progress.
private func heldJobStall(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws -> Subject
{
  let probe = ProbeTransport(channels: jobClaimChannels)
  surfaceReplies(probe, cloneAnswer: nil)
  let client = try await XynologClient(transport: probe, timing: ClientTiming(), clock: clock)
  let claims = client.job.claim(
    ClaimOptions(
      accepts: try decoded(
        [JobFilter].self,
        .array([
          .object([
            "jobType": .string("mark"), "params": .object(["motivation": .string("highlighting")]),
          ])
        ]))))
  var jobs = claims.makeAsyncIterator()
  guard let job = await jobs.next() else { throw ClockCaseFailure("No job was claimed") }
  let stalled = claims.stalled()
  let stalls = Counter()
  let reader = spawn { for try await _ in stalled { stalls.add() } }
  return Subject(
    counted: { stalls.count }, owed: { nil },
    act: { try await job.progress(JobProgress(percentage: 50)) },
    close: {
      reader.cancel()
      await claims.stop()
      client.dispose()
    })
}

// ── Discovery ───────────────────────────────────────────────────────────

/// A launcher's document: one managed knowledge base at the first read, unchanged at every read
/// after it.
private final class LauncherDocument: DiscoveryTransport {
  let reads = Counter()
  let did: KbDid
  init() throws { did = try kbDid("example.org:kb-a") }
  func read() async -> DiscoveryRead {
    guard reads.add() == 1 else { return .discoveryUnchanged(DiscoveryUnchanged()) }
    return .discoveryManaged(
      DiscoveryManaged(kbs: [
        DiscoveredKB(
          host: "localhost", port: 4000, placement: .local,
          did: did, managedBy: "xynolog-launcher")
      ]))
  }
}

private func discovery(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws -> Subject
{
  let document = try LauncherDocument()
  let following = spawn {
    for await _ in subscribeDiscovery(document, interval: discoveryInterval, clock: clock) {}
  }
  return Subject(
    counted: { document.reads.count }, owed: { nil },
    act: nil,
    close: { following.cancel() })
}

// ── A client's queries and caches ───────────────────────────────────────

private func requested(_ probe: ProbeTransport, _ operation: String) -> Int {
  probe.calls.filter { $0.via == "request" && $0.name == operation }.count
}

/// A client observing the `events` query of one resource, whose every request is answered; `act`
/// delivers from the wire a `mark:added` frame of that resource.
private func invalidationWindow(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws
  -> Subject
{
  let probe = ProbeTransport(channels: bridgedChannels)
  surfaceReplies(probe, cloneAnswer: nil)
  let client = try await XynologClient(transport: probe, timing: ClientTiming(), clock: clock)
  let resource = try ResourceId("res-1")
  let events = client.browse.events(resource)
  let observing = spawn { for await _ in events {} }
  let added = Counter()
  let asked = Operations.browseEventsRequested.request.name
  return Subject(
    counted: { requested(probe, asked) }, owed: { nil },
    act: {
      let sequence = added.add()
      let event = StoredEventResponse(
        id: "event-\(sequence)", type: Channels.markAdded.name,
        timestamp: "2026-10-01T00:00:00.000Z",
        userId: try UserId("did:web:example.org:users:alice"), resourceId: resource, version: 1,
        payload: [:], metadata: EventMetadata(sequenceNumber: sequence))
      probe.deliver(
        .frame(
          ReceivedFrame(
            channel: Channels.markAdded.name, payload: try wirePayload(event), scope: resource)))
    },
    close: {
      observing.cancel()
      client.dispose()
    })
}

/// A storage that keeps nothing, and records each save.
private final class Saves: SessionStorage {
  let saved = Counter()
  func get(_ key: String) throws -> String? { nil }
  func set(_ key: String, _ value: String) throws { saved.add() }
  func delete(_ key: String) throws {}
  func update(_ key: String, _ change: @Sendable (String?) throws -> String?) throws {
    _ = try change(nil)
    saved.add()
  }
  func subscribe(_ key: String) -> AsyncStream<String?>? { nil }
}

private func saveDebounce(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws -> Subject
{
  let saves = Saves()
  let cache = Cache<String, Int>(
    persister: StoragePersister(storage: saves, storageKey: "a-cache", clock: clock),
    timing: ClientTiming(), clock: clock
  ) { key in throw ClockCaseFailure("A cache that is only written fetched \(key)") }
  let changes = Counter()
  return Subject(
    counted: { saves.saved.count }, owed: { nil },
    act: { try await cache.set("a key", value: changes.add()) }, close: { cache.dispose() })
}

/// A client's `mark.delegate`, over a transport that answers `job:create` with a job and every
/// status request with that job running; `act` delivers from the wire a progress report of it.
private func jobFollower(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws -> Subject
{
  let probe = ProbeTransport(channels: bridgedChannels)
  probe.handle { operation, _ in
    switch operation {
    case Operations.jobCreate.request.name: return try jobCreatedFixture()
    case Operations.jobStatusRequested.request.name:
      return try wirePayload(JobStatusResult(response: statusFixture(status: .running)))
    default: throw ShapeFailure.shape("Unscripted request: \(operation)")
    }
  }
  let client = try await XynologClient(transport: probe, timing: ClientTiming(), clock: clock)
  let delegation = try client.mark.delegate(
    resourceId: try ResourceId("res-1"), params: try markParams())
  let following = spawn { for try await _ in delegation {} }
  let asked = Operations.jobStatusRequested.request.name
  return Subject(
    counted: { requested(probe, asked) }, owed: { nil },
    act: {
      probe.deliver(
        .frame(
          ReceivedFrame(
            channel: Channels.jobReportProgress.name,
            payload: try wirePayload(progress(percentage: 10)))))
    },
    close: {
      following.cancel()
      delegation.dispose()
      client.dispose()
    })
}

/// A client's `job.pollUntilComplete` of one job, naming no interval and no limit, set going as the
/// case begins, over a transport that answers every status request with that job running; how it
/// ended, once it has; and the task that polls.
private func polling(_ clock: TestClock) async throws -> (
  ProbeTransport, XynologClient, Ended, Task<Void, Never>
) {
  let probe = ProbeTransport(channels: bridgedChannels)
  probe.handle { operation, _ in
    guard operation == Operations.jobStatusRequested.request.name else {
      throw ShapeFailure.shape("Unscripted request: \(operation)")
    }
    return try wirePayload(JobStatusResult(response: statusFixture(status: .running)))
  }
  let client = try await XynologClient(transport: probe, timing: ClientTiming(), clock: clock)
  let ended = Ended()
  let asking = spawn {
    do {
      _ = try await client.job.pollUntilComplete(JobId("job-1"))
      ended.tell(.answered)
    } catch let failure as BusRequestError where failure.reason == .busTimeout {
      ended.tell(.timedOut)
    } catch {
      ended.tell(.otherwise("\(error)"))
    }
  }
  return (probe, client, ended, asking)
}

private func jobPoll(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
) async throws
  -> Subject
{
  // How the poll ends is what jobPollTimeout counts.
  let (probe, client, _, asking) = try await polling(clock)
  let asked = Operations.jobStatusRequested.request.name
  return Subject(
    counted: { requested(probe, asked) }, owed: { nil },
    act: nil,
    close: {
      asking.cancel()
      client.dispose()
    })
}

private func jobPollTimeout(
  _ given: ProtocolData.ClientClockCasesGiven?, _ clock: TestClock, _: CaseExecutor
)
  async throws
  -> Subject
{
  let (_, client, ended, asking) = try await polling(clock)
  return Subject(
    counted: { ended.value == .timedOut ? 1 : 0 },
    owed: { nil }, act: nil,
    close: {
      asking.cancel()
      client.dispose()
      if case .otherwise(let failure) = ended.value {
        throw ClockCaseFailure("The poll ended otherwise: \(failure)")
      }
    })
}

private let subjects: [String: Build] = [
  "refusedStream": refusedStream,
  "unansweredStream": unansweredStream,
  "degradedStream": degradedStream,
  "scopeTaken": scopeTaken,
  "scopeLetGo": scopeLetGo,
  "handoffLinger": handoffLinger,
  "renewal": renewal,
  "deviceGrant": deviceGrant,
  "heldJobStall": heldJobStall,
  "discovery": discovery,
  "invalidationWindow": invalidationWindow,
  "saveDebounce": saveDebounce,
  "jobFollower": jobFollower,
  "unansweredRequest": unansweredRequest,
  "unansweredEmit": unansweredEmit,
  "refusedBusRequest": refusedBusRequest,
  "timedOutBusRequest": timedOutBusRequest,
  "jobPoll": jobPoll,
  "jobPollTimeout": jobPollTimeout,
  "refusedAgentSignIn": refusedAgentSignIn,
  "unreachableAgentSignIn": unreachableAgentSignIn,
  "refusedAgentGrant": refusedAgentGrant,
  "sharedAccountToken": sharedAccountToken,
  "refusedAccountToken": refusedAccountToken,
]

// ── A case, played ──────────────────────────────────────────────────────

private final class Played {
  let clock: TestClock
  let executor: CaseExecutor
  let start: TestClock.Instant
  let subject: Subject
  /// How far the case has moved the clock.
  private(set) var at = Duration.zero

  init(_ subject: Subject, on clock: TestClock, _ executor: CaseExecutor) {
    self.subject = subject
    self.clock = clock
    self.executor = executor
    start = clock.now
  }

  func settle() async throws { try await settled(executor, owed: subject.owed) }

  /// Settles, then moves the clock `duration` on: to each instant a sleeper falls due on the way,
  /// in turn, letting what falls due run there.
  func pass(_ duration: Duration) async throws {
    try await settle()
    at += duration
    let until = start.advanced(by: at)
    while let wake = clock.wakes.first, wake <= until {
      clock.advance(by: clock.now.duration(to: wake))
      try await settle()
    }
    if clock.now < until {
      clock.advance(by: clock.now.duration(to: until))
      try await settle()
    }
  }

  func perform(_ step: ProtocolData.ClientClockCasesStepsItem) async throws {
    switch step {
    case .string(.settle):
      try await settle()
    case .string(.act):
      guard let act = subject.act else { throw ClockCaseFailure("The subject has no action") }
      try await withinTestDeadline(act)
      try await settle()
    case .pass(let step):
      try await pass(stateCaseDuration(encoded(step.pass)))
    case .counted(let expected):
      try await settle()
      let counted = subject.counted()
      guard counted == expected.counted else {
        throw ClockCaseFailure("counted \(counted), not \(expected.counted)")
      }
    }
  }
}

/// Plays the case `row`, taking `steps`, on an executor of its own, which it returns, stopped, once
/// the case ends.
private func play(
  _ row: ProtocolData.ClientClockCasesCasesItem, steps: [ProtocolData.ClientClockCasesStepsItem]
) async throws -> CaseExecutor {
  let name = row.subject.rawValue
  guard let build = subjects[name] else { throw ClockCaseFailure("No subject \(name)") }
  let given = row.given
  let clock = TestClock()
  let executor = CaseExecutor()
  defer { executor.stop() }
  try await executor.run {
    try await NetworkWaits.$bound.withValue(NetworkWaits()) {
      let subject = try await withinTestDeadline { try await build(given, clock, executor) }
      let played = Played(subject, on: clock, executor)
      do {
        for (index, step) in steps.enumerated() {
          do { try await played.perform(step) } catch let failure as ClockCaseFailure {
            throw ClockCaseFailure("steps[\(index)] \(step), at \(played.at): \(failure)")
          }
        }
      } catch {
        try await subject.close()
        throw error
      }
      try await subject.close()
    }
  }
  guard clock.strays == 0 else {
    throw ClockCaseFailure("\(clock.strays) sleeps began off the case's executor")
  }
  return executor
}

// ── The tests ───────────────────────────────────────────────────────────

@Test func clockCasesNameNoSubjectThisRunnerDoesNotBuild() throws {
  let named = Set(try clockCases().map(\.subject.rawValue))
  #expect(Set(subjects.keys) == named)
}

@Test func everyClockCaseEndsEachWaitWhenItSays() async throws {
  var ended: [(name: String, executor: CaseExecutor)] = []
  for row in try clockCases() {
    let named = "\(row.subject.rawValue): \(row.case)"
    do {
      ended.append((named, try await play(row, steps: row.steps)))
    } catch {
      Issue.record("\(named): \(error)")
    }
  }
  // A job is late only once its case's thread has ended, so each case is held to none once every
  // case has run: the longest any could take to come.
  for (name, executor) in ended {
    #expect(executor.late == 0, "\(name) — jobs made ready after the case ended")
  }
}

/// How a network met a request from a client that is not the case's.
private enum StrangerMet: Sendable { case answered, closed }

private final class Stranger: ChannelInboundHandler {
  typealias InboundIn = ByteBuffer
  private let met: EventLoopPromise<StrangerMet>
  init(_ met: EventLoopPromise<StrangerMet>) { self.met = met }
  func channelRead(context: ChannelHandlerContext, data: NIOAny) {
    met.succeed(.answered)
    context.close(promise: nil)
  }
  func channelInactive(context: ChannelHandlerContext) {
    met.succeed(.closed)
    context.fireChannelInactive()
  }
}

/// Sends a request to `port` on loopback from a client that is not the case's, as another test's
/// client might once the port is the case's: how the network met it, answering it or closing it
/// unanswered, whichever it did first.
private func asStranger(_ port: Int, path: String) async throws -> StrangerMet {
  let eventLoop = MultiThreadedEventLoopGroup.singleton.next()
  let met = eventLoop.makePromise(of: StrangerMet.self)
  let stranger = try await ClientBootstrap(group: eventLoop)
    .channelInitializer { channel in
      channel.eventLoop.makeCompletedFuture {
        try channel.pipeline.syncOperations.addHandler(Stranger(met))
      }
    }
    .connect(host: "127.0.0.1", port: port).get()
  try await stranger.writeAndFlush(
    ByteBuffer(string: "GET \(path) HTTP/1.1\r\nHost: 127.0.0.1:\(port)\r\n\r\n")
  ).get()
  return try await met.futureResult.get()
}

@Test func aCasesNetworkCountsNoRequestOfAnotherClient() async throws {
  try await NetworkWaits.$bound.withValue(NetworkWaits()) {
    let ledger = Ledger { _ in .json(200, [:], .object([:])) }
    let loopback = try await Loopback.open(ledger)
    let unreachable = try await unreachableGateway(ledger)
    guard let unreachablePort = URL(string: unreachable.base)?.port else {
      throw ClockCaseFailure("The unreachable gateway's base names no port")
    }
    #expect(try await asStranger(loopback.port, path: namingPath) == .closed)
    #expect(try await asStranger(unreachablePort, path: namingPath) == .closed)
    #expect(ledger.asked(namingPath) == 0)
    #expect(ledger.asked(connectionPath) == 0)
    #expect(loopback.owed() == nil)
    try await unreachable.server.close().get()
    try await loopback.close()
  }
}

/// A step that holds the subject to having counted `count`.
private func countedStep(_ count: Int) throws -> ProtocolData.ClientClockCasesStepsItem {
  try decoded(
    ProtocolData.ClientClockCasesStepsItem.self, .object(["counted": .number(Double(count))]))
}

@Test func theClockRunnerFailsACaseWhoseWaitEndsAMillisecondEarly() async throws {
  let told = try #require(clockCases().first { $0.subject == .refusedStream })
  var steps = told.steps
  // The last millisecond of the first wait: the case is told the stream was opened again in it.
  #expect(try steps[2] == countedStep(1))
  steps[2] = try countedStep(2)
  do {
    _ = try await play(told, steps: steps)
    Issue.record("A stream said to open a millisecond early passed")
  } catch let failure as ClockCaseFailure {
    #expect(failure.description.hasPrefix("steps[2]"))
  }
}
