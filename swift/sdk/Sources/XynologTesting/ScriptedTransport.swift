import Foundation
import Synchronization
import Xynolog

public typealias Respond =
  @Sendable (String, [String: JSONValue]) async throws -> [String: JSONValue]

/// What a double's stream is subscribed to, as a gateway holds a stream to what it subscribed: the
/// global channels it was given, and each resource whose scope it holds, once for every hold not
/// yet released.
package final class Subscription: Sendable {
  private let channels: [String]
  private let held = Mutex<[ResourceId: Int]>([:])

  package init(channels: [String]) { self.channels = channels }

  /// How many holds are not yet released, over every resource.
  package var holds: Int { held.withLock { $0.values.reduce(0, +) } }

  /// Whether a frame reaches the stream: one with a scope on a resource-scoped channel while that
  /// scope is held, and one with none on a channel it was given.
  package func carries(_ carried: Carried) -> Bool {
    guard let scope = carried.scope else { return channels.contains(carried.channel) }
    return resourceScopedChannels.contains(carried.channel) && held.withLock { $0[scope] != nil }
  }

  /// The first of `channels` the stream can never carry: one neither given nor resource-scoped. A
  /// resource-scoped channel is read with no scope held, and carries nothing until one is.
  package func unreadable(_ channels: [String]) -> String? {
    channels.first { !self.channels.contains($0) && !resourceScopedChannels.contains($0) }
  }

  /// The first reply channel of `operation` it was not given.
  package func unanswered(_ operation: String) -> String? {
    replyChannelsFor([operation]).first { !channels.contains($0) }
  }

  /// Holds `resource`'s scope until the hold is disposed; disposing it again releases nothing more.
  package func hold(_ resource: ResourceId) -> ResourceHold {
    held.withLock { $0[resource, default: 0] += 1 }
    return ResourceHold { [self] in
      held.withLock { held in
        guard let count = held[resource] else {
          preconditionFailure("\(resource.value) was released more often than it was held")
        }
        held[resource] = count > 1 ? count - 1 : nil
      }
    }
  }
}

/// A transport for composing SDK clients without a network. Faults are consumed in request order.
/// It keeps no deadline: a dropped reply never comes, and the bus that asked fails the request at
/// its own. As a real transport, it is given its global channels and assumes none of its own: it
/// delivers those, and a resource-scoped frame only while its scope is held, and refuses a read or a
/// request of another. As a gateway relays a frame to the streams that name it, it delivers what is
/// emitted through it, and each request before its reply, sent under the trace it was sent in, and
/// each reply sent under none; a request the wire rejects is not delivered. Each frame it carries
/// arrives as a frame the HTTP transport reads arrives: its arrival is marked in its
/// `bus.recv:{channel}` span, and it is delivered in the trace that marking gives (`arriving`). So a
/// job a claim is answered with is in the trace its reply's arrival began when the installed tracer
/// records that span, and in a fresh trace of its own otherwise, as it is over the wire
/// (WORKER-CONTRACT T1).
public final class ScriptedTransport: Transport {
  private struct State: Sendable {
    var requestLog: [RequestLogEntry] = []
    var queued: [String: [[String: JSONValue]]] = [:]
    var closed = false
    var pending: [UUID: Task<ReceivedFrame, any Error>] = [:]
  }

  public let baseUrl: String
  public let state = Watched<ConnectionState>(.open)
  private let subscription: Subscription
  private let events = Broadcast<Carried>()
  private let failureEvents = Broadcast<TransportError>(keepingForFirst: true)
  private let wire = Mutex(State())
  private let schedule: [FaultAction]
  let clock: any Clock<Duration>
  private let respond: Respond

  public init(
    channels: [String], baseUrl: String = "http://localhost:4000", schedule: [FaultAction] = [],
    clock: any Clock<Duration> = ContinuousClock(), respond: Respond? = nil
  ) {
    self.subscription = Subscription(channels: channels)
    self.baseUrl = baseUrl
    self.schedule = schedule
    self.clock = clock
    self.respond =
      respond ?? { operation, _ in
        throw BusRequestError(.busRejected, "No scripted answer to \(operation)")
      }
  }

  /// Every request it was sent, in the order it was sent them.
  public var requestLog: [RequestLogEntry] { wire.withLock { $0.requestLog } }

  public func queue(_ operation: String, reply: [String: JSONValue]) {
    wire.withLock { if !$0.closed { $0.queued[operation, default: []].append(reply) } }
  }

  /// Deliver a frame, or a frame's refusal in its place, as the transport's stream would: one with
  /// no scope on a channel it was not given, or with a scope it does not hold, never reaches it. A
  /// frame's `trace` is the one it was sent under, and it arrives as ``arrive(_:on:)`` says.
  public func deliver(_ carried: Carried) {
    guard subscription.carries(carried) else { return }
    switch carried {
    case .frame(let frame): _ = Self.arrive(frame, on: events)
    case .refused: events.yield(carried)
    }
  }

  /// `frame`, sent under its `trace`, as it arrives on the stream: its arrival marked as the HTTP
  /// transport marks it, and told to whoever listens in the trace it is delivered in, which it
  /// returns.
  private static func arrive(_ frame: ReceivedFrame, on events: Broadcast<Carried>)
    -> ReceivedFrame
  {
    arriving(channel: frame.channel, scope: frame.scope, sentUnder: frame.trace) { trace in
      var delivered = frame
      delivered.trace = trace
      events.yield(.frame(delivered))
      return delivered
    }
  }

  public func frames(_ channels: [String]) async throws -> Events<Carried> {
    if let channel = subscription.unreadable(channels) { throw unsubscribed(channel) }
    let source = events.listen()
    guard !channels.isEmpty else { return source }
    let selected = Set(channels)
    let (stream, continuation) = AsyncThrowingStream<Carried, any Error>.makeStream()
    let task = spawn {
      do {
        for try await carried in source where selected.contains(carried.channel) {
          continuation.yield(carried)
        }
        continuation.finish()
      } catch {
        continuation.finish(throwing: error)
      }
    }
    continuation.onTermination = { _ in
      task.cancel()
      source.dispose()
    }
    return Events(stream, stop: { continuation.finish() })
  }

  public func bridgeInto(_ bus: EventBus) { events.onEach { bus.receive($0) } }

  public func subscribeToResource(_ resource: ResourceId) async -> ResourceHold {
    subscription.hold(resource)
  }

  public func emit(
    channel: String, payload: [String: JSONValue], scope: ResourceId?, correlationId: String?,
    trace: TraceCarrier?
  ) async throws -> Int? {
    try Task.checkCancellation()
    guard !wire.withLock({ $0.closed }) else { throw closed() }
    deliver(
      .frame(
        ReceivedFrame(
          channel: channel, correlationId: correlationId, payload: payload, scope: scope,
          trace: trace)))
    return 1
  }

  public func request(
    operation: String, payload: [String: JSONValue], trace: TraceCarrier?,
    enqueued: (@Sendable () -> Void)?
  ) async throws -> ReceivedFrame {
    if let channel = subscription.unanswered(operation) { throw unsubscribed(channel) }
    guard let result = replyChannelsFor([operation]).first else {
      throw BusRequestError(.busRejected, "Unknown operation \(operation)")
    }
    try Task.checkCancellation()
    let id = UUID()
    let task = try wire.withLock { wire -> Task<ReceivedFrame, any Error> in
      guard !wire.closed else { throw closed() }
      let index = wire.requestLog.count
      let action = schedule.indices.contains(index) ? schedule[index] : .deliver
      wire.requestLog.append(
        RequestLogEntry(
          channel: operation, action: action, correlationId: id.uuidString,
          retryKey: try retryKey(operation, payload), payload: payload))
      let reply = wire.queued[operation]?.first
      if reply != nil { wire.queued[operation]?.removeFirst() }
      if action != .rejectEmit {
        deliver(
          .frame(
            ReceivedFrame(
              channel: operation, correlationId: id.uuidString, payload: payload, trace: trace)))
      }
      let task = spawn { [clock, respond, events, subscription] in
        switch action {
        case .rejectEmit:
          throw BusRequestError(.busPeerUnavailable, "The scripted wire rejected \(operation)")
        case .dropReply:
          let never = SharedWait<Void>()
          try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { never.install($0) }
          } onCancel: {
            never.resolve(.failure(CancellationError()))
          }
        case .delay(let duration):
          try await clock.sleep(for: duration)
        case .deliver, .duplicateReply: break
        }
        try Task.checkCancellation()
        let answer: [String: JSONValue]
        if let reply { answer = reply } else { answer = try await respond(operation, payload) }
        try Task.checkCancellation()
        let reply = ReceivedFrame(channel: result, correlationId: id.uuidString, payload: answer)
        guard subscription.carries(.frame(reply)) else { return reply }
        let delivered = Self.arrive(reply, on: events)
        if action == .duplicateReply { _ = Self.arrive(reply, on: events) }
        return delivered
      }
      wire.pending[id] = task
      return task
    }
    enqueued?()
    defer { _ = wire.withLock { $0.pending.removeValue(forKey: id) } }
    return try await withTaskCancellationHandler {
      try await task.value
    } onCancel: {
      task.cancel()
    }
  }

  /// Its failures are those `fail(_:)` reports, kept for the first listener as an HTTP transport
  /// keeps them.
  public func tellFailures(to listener: @escaping @Sendable (TransportError) -> Void) {
    failureEvents.onEach(listener)
  }

  /// Tells `error` to each listener of its failures before it returns, as a transport does of a
  /// request the gateway refused. One reported before anyone listens is kept for the first
  /// listener; one reported after the transport is disposed reaches nobody.
  public func fail(_ error: TransportError) { failureEvents.yield(error) }

  public func dispose() {
    let pending = wire.withLock { wire in
      wire.closed = true
      let pending = Array(wire.pending.values)
      wire.pending.removeAll()
      return pending
    }
    for task in pending { task.cancel() }
    state.set(.closed)
    state.finish()
    failureEvents.finish()
    events.finish()
  }

  deinit { dispose() }

  /// A request's identity across retries: its operation and its payload, the payload's members
  /// in order of their names.
  private func retryKey(_ operation: String, _ payload: [String: JSONValue]) throws -> String {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    let encoded = try encoder.encode(JSONValue.array([.string(operation), .object(payload)]))
    return String(decoding: encoded, as: UTF8.self)
  }

  private func closed() -> BusRequestError {
    BusRequestError(.busClosed, "The scripted wire closed")
  }
}
