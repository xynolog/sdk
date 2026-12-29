import AsyncHTTPClient
import Foundation
import Synchronization

public final class XynologClient: Sendable {
  public let transport: any Transport
  public let bus: EventBus
  public let wire: Bus
  public let browse: any BrowseNamespaceProtocol
  public let gather: any GatherNamespaceProtocol
  public let match: any MatchNamespaceProtocol
  public let yield: any YieldNamespaceProtocol
  public let mark: any MarkNamespaceProtocol
  public let job: any JobNamespaceProtocol
  public let conversation: any ConversationNamespaceProtocol
  public let frame: any FrameNamespaceProtocol
  public let bind: any BindNamespaceProtocol
  public let beckon: any BeckonNamespaceProtocol
  public let auth: (any AuthNamespaceProtocol)?
  public let system: (any SystemNamespaceProtocol)?
  public var state: Watched<ConnectionState> { transport.state }
  public var baseUrl: String { transport.baseUrl }
  let clock: any Clock<Duration>
  let timing: ClientTiming
  private let lifetime = Lifetime()
  private let disposed = Mutex(false)
  let keeping: KeptQueries?
  let live: LiveQueries
  public init(
    transport: any Transport, gateway: (any GatewayOperations)? = nil,
    content: (any ContentTransport)? = nil, timing: ClientTiming,
    persistence: CachePersistence? = nil, clock: any Clock<Duration> = ContinuousClock()
  ) async throws {
    self.clock = clock
    self.timing = timing
    let keeping = persistence.map { KeptQueries($0, clock: clock) }
    self.keeping = keeping
    var places: LastEventIds?
    if let keeping, let person = persistence?.person { places = keeping.attach(person) }
    if let http = transport as? HttpTransport, let places { await http.restoreBookmarks(places) }
    let source = try await transport.frames([])
    do { try Task.checkCancellation() } catch {
      source.dispose()
      throw error
    }
    self.transport = transport
    let bus = EventBus()
    self.bus = bus
    transport.bridgeInto(bus)
    let wire = Bus(transport, timing: timing, clock: clock)
    self.wire = wire
    let content = content ?? (transport as? any ContentTransport)
    let live = LiveQueries(
      wire: wire, transport: transport, content: content, lifetime: lifetime, keeping: keeping,
      invalidationWindowMs: timing.invalidationWindowMs, clock: clock)
    self.live = live
    browse = BrowseNamespace(
      wire: wire, bus: bus, lifetime: lifetime, content: content, live: live)
    gather = GatherNamespace(wire: wire, lifetime: lifetime, live: live)
    match = MatchNamespace(wire: wire, bus: bus, lifetime: lifetime, live: live)
    let following = Following(
      wire: wire, bus: bus, transport: transport, lifetime: lifetime, timing: timing, clock: clock)
    yield = YieldNamespace(wire: wire, bus: bus, following: following, content: content)
    mark = MarkNamespace(wire: wire, bus: bus, following: following)
    job = JobNamespace(
      wire: wire, bus: bus, roster: Roster(transport: transport, timing: timing, clock: clock))
    conversation = ConversationNamespace(wire: wire)
    frame = FrameNamespace(wire: wire)
    bind = BindNamespace(wire: wire, bus: bus)
    beckon = BeckonNamespace(wire: wire, bus: bus)
    auth = gateway.map { AuthNamespace(gateway: $0) }
    system = gateway.map { SystemNamespace(gateway: $0) }
    if places != nil { await live.rehydrate() }
    let life = lifetime
    let id = UUID()
    let task = spawn {
      defer {
        source.dispose()
        life.forget(id)
      }
      do {
        for try await carried in source {
          if Task.isCancelled { break }
          await live.receive(carried)
          if case .frame(let frame) = carried, let id = frame.eventId, let scope = frame.scope {
            keeping?.heard(id, in: scope)
          }
        }
      } catch {
        // The transport's failures are its public error channel; the end of its frames is silent.
      }
    }
    life.keep(task, id: id)
    life.onEnd { source.dispose() }
    let connection = transport.state.observations()
    life.start {
      var seenOpen = false
      var wasOpen = false
      for await state in connection {
        if Task.isCancelled || state == .closed { break }
        let open = state == .open
        if open, seenOpen, !wasOpen {
          await live.reopened()
        }
        seenOpen = seenOpen || open
        wasOpen = open
      }
    }
  }
  public static func fromHttp(
    baseUrl: String, httpClient: HTTPClient, token: String? = nil,
    persistence: CachePersistence? = nil, clientTiming: ClientTiming,
    transportTiming: TransportTiming, clock: any Clock<Duration> = ContinuousClock(),
    random: any RandomNumberGenerator & Sendable = SystemRandomNumberGenerator()
  )
    async throws -> XynologClient
  {
    try Task.checkCancellation()
    let transport = HttpTransport(
      baseUrl: baseUrl, httpClient: httpClient, token: token, channels: bridgedChannels,
      timing: transportTiming, clock: clock, random: random)
    do {
      return try await XynologClient(
        transport: transport, gateway: transport, timing: clientTiming, persistence: persistence,
        clock: clock)
    } catch {
      transport.dispose()
      throw error
    }
  }
  /// Starts keeping what the persisted queries hold for the person `person`, when this client
  /// keeps for no one yet: each query takes what is kept for a key it holds no value for, and the
  /// stream resumes each scope it has no place for from the place kept.
  func attach(_ person: String) async {
    guard let places = keeping?.attach(person) else { return }
    if let http = transport as? HttpTransport { await http.restoreBookmarks(places) }
    await live.rehydrate()
  }
  /// Waits until every write of what this client keeps that has begun has landed, or been dropped:
  /// once it is disposed, until its closing has written what it held.
  func closed() async { await keeping?.closed() }
  public func dispose() {
    guard
      disposed.withLock({ ended in
        if ended { return false }
        ended = true
        return true
      })
    else { return }
    keeping?.close()
    lifetime.end()
    transport.dispose()
    bus.dispose()
  }
  deinit { dispose() }
}
