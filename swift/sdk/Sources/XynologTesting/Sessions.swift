import Foundation
import Xynolog

/// The session's client keeps `clientTiming`, and its renewals back off by `transportTiming`'s
/// `reconnectMs`, as a session the real factory makes does: the kit builds no timing of its own.
public struct TestSessionOptions: Sendable {
  public let kb: KbTarget
  public let kept: any SignInKept
  public let transport: ScriptedTransport
  public let clientTiming: ClientTiming
  public let transportTiming: TransportTiming
  let random: RandomSource
  public let validate: @Sendable (String) async throws -> UserResponse
  public let renew: @Sendable (String?) async throws -> String?
  public let onAuthFailed: (@Sendable (SessionEndReason) -> Void)?

  public init(
    kb: KbTarget = OptionDefaults.testingCreateTestSessionKb, kept: any SignInKept = MemorySignIn(),
    transport: ScriptedTransport = ScriptedTransport(channels: bridgedChannels),
    clientTiming: ClientTiming, transportTiming: TransportTiming,
    random: any RandomNumberGenerator & Sendable = SystemRandomNumberGenerator(),
    validate: @escaping @Sendable (String) async throws -> UserResponse = { _ in
      UserResponse(
        did: try personDid("localhost", "test"), email: nil, name: nil, image: nil,
        domain: "localhost")
    },
    renew: @escaping @Sendable (String?) async throws -> String? = { _ in nil },
    onAuthFailed: (@Sendable (SessionEndReason) -> Void)? = nil
  ) {
    self.kb = kb
    self.kept = kept
    self.transport = transport
    self.clientTiming = clientTiming
    self.transportTiming = transportTiming
    self.random = RandomSource(random)
    self.validate = validate
    self.renew = renew
    self.onAuthFailed = onAuthFailed
  }
}

public struct TestSession: Sendable {
  public let opened: OpenedSession
  public let transport: ScriptedTransport
  public let kept: any SignInKept
}

public func createTestSession(_ options: TestSessionOptions) async throws -> TestSession {
  let client = try await XynologClient(
    transport: options.transport, timing: options.clientTiming, clock: options.transport.clock)
  let kept = options.kept
  let session = XynologSession(
    kb: options.kb, client: client, kept: kept, forget: { try await kept.forget() },
    renew: options.renew, validate: options.validate,
    reconnectMs: options.transportTiming.reconnectMs, random: options.random,
    onAuthFailed: options.onAuthFailed)
  await session.start()
  return TestSession(
    opened: OpenedSession(session: session), transport: options.transport, kept: options.kept)
}

public enum Renewal: Sendable {
  case issued(String)
  case refused
  case unavailable
}

/// A registry's session factory with scripted requests, renewals and revocation history. Each
/// session's client keeps `clientTiming`, and its renewals `transportTiming`, as
/// `HttpSessionFactory`'s do.
public actor ScriptedSessions: SessionFactory {
  public typealias Answer =
    @Sendable (String, String, [String: JSONValue]) async throws -> [String: JSONValue]

  private let answer: Answer
  private let clientTiming: ClientTiming
  private let transportTiming: TransportTiming
  private let clock: any Clock<Duration>
  private let random: RandomSource
  private var renewals: [Renewal] = []
  private var transports: [String: [ScriptedTransport]] = [:]
  public private(set) var revoked: [StoredSession] = []
  public private(set) var renewed = 0

  public init(
    clientTiming: ClientTiming, transportTiming: TransportTiming,
    clock: any Clock<Duration> = ContinuousClock(),
    random: any RandomNumberGenerator & Sendable = SystemRandomNumberGenerator(),
    answer: @escaping Answer
  ) {
    self.clientTiming = clientTiming
    self.transportTiming = transportTiming
    self.clock = clock
    self.random = RandomSource(random)
    self.answer = answer
  }

  public func queueRenewals(_ outcomes: [Renewal]) { renewals.append(contentsOf: outcomes) }

  public func transports(for kbId: String) -> [ScriptedTransport] { transports[kbId] ?? [] }

  public func session(_ options: SessionFactoryOptions) async throws -> OpenedSession {
    let kb = options.kb
    let answer = answer
    let transport = ScriptedTransport(channels: bridgedChannels, clock: clock) {
      operation, payload in
      try await answer(kb.id, operation, payload)
    }
    transports[kb.id, default: []].append(transport)
    let kept = keptIn(options.storage, kbId: kb.id)
    return try await createTestSession(
      TestSessionOptions(
        kb: KbTarget(id: kb.id, label: kb.label, endpoint: kb.endpoint), kept: kept,
        transport: transport, clientTiming: clientTiming, transportTiming: transportTiming,
        random: random,
        renew: { [weak self] holding in
          guard let self, let read = try await kept.held() else { return nil }
          if read.access.value != holding,
            !isTokenExpired(read.access.value, now: Date().timeIntervalSince1970)
          {
            return read.access.value
          }
          guard let next = try await self.issue() else { return nil }
          return try await kept.renewed(read: read, access: next, refresh: read.refresh)
        }, onAuthFailed: options.signals.notifySessionEnded)
    ).opened
  }

  private func issue() throws -> String? {
    renewed += 1
    guard !renewals.isEmpty else { return nil }
    switch renewals.removeFirst() {
    case .issued(let token): return token
    case .refused: return nil
    case .unavailable: throw SignInError(.exchange, "The scripted issuer is unavailable")
    }
  }

  public func revoke(_ session: StoredSession) { revoked.append(session) }
}
