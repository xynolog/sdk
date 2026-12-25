import Foundation

/// The typed bus over a transport. A request it sends has, from the call, its emit included, its
/// `timing`'s `busRequestTimeoutMs` on its clock to be answered, unless its caller gives another
/// deadline, whatever the transport.
public struct Bus: Sendable {
  private let transport: any Transport
  private let busRequestTimeoutMs: Int
  private let clock: any Clock<Duration>
  public init(
    _ transport: any Transport, timing: ClientTiming,
    clock: any Clock<Duration> = ContinuousClock()
  ) {
    self.transport = transport
    self.busRequestTimeoutMs = timing.busRequestTimeoutMs
    self.clock = clock
  }
  public func emit<Payload>(
    _ channel: Channel<Payload>, _ payload: Payload, scope: ResourceId? = nil,
    correlationId: String? = nil
  ) async throws -> Int? {
    try await transport.emit(
      channel: channel.name, payload: wirePayload(payload), scope: scope,
      correlationId: correlationId, trace: activeTrace())
  }
  public func frames<Payload>(_ channel: Channel<Payload>) async throws -> Typed<Payload> {
    let source = try await transport.frames([channel.name])
    do { try Task.checkCancellation() } catch {
      source.dispose()
      throw error
    }
    return Typed(channel: channel.name, stamps: channel.stamps, source: source)
  }
  public func frames<Payload>(_ channel: ScopedChannel<Payload>, resource: ResourceId) async throws
    -> Typed<Payload>
  {
    let source = try await transport.frames([channel.name])
    let hold = await transport.subscribeToResource(resource)
    do { try Task.checkCancellation() } catch {
      source.dispose()
      hold.dispose()
      throw error
    }
    return Typed(
      channel: channel.name, stamps: channel.stamps, source: source, resource: resource, hold: hold)
  }
  public func request<Request, Result, Failure>(
    _ operation: Operation<Request, Result, Failure>, _ payload: Request, timeoutMs: Int? = nil
  ) async throws -> Result {
    try await request(operation, payload, timeoutMs: timeoutMs, enqueued: nil)
  }

  func request<Request, Result, Failure>(
    _ operation: Operation<Request, Result, Failure>, _ payload: Request, timeoutMs: Int? = nil,
    enqueued: (@Sendable () -> Void)?
  ) async throws -> Result {
    let answer = try await resultOf(
      operation.request.name, wirePayload(payload), over: transport,
      timeoutMs: timeoutMs ?? busRequestTimeoutMs, clock: clock, trace: activeTrace(),
      enqueued: enqueued)
    return try readAnswer(answer, to: operation)
  }
  /// Answers one request of `operation`, as a typed read of its request channel gave it
  /// (`frames(operation.request)`, or `heard(operation.request, carried)`), under its correlation
  /// id, or under none when it carried none, as Protocol's bus/answer-cases.json states. A request
  /// delivered as its channel's is handed to `handle` in the trace it was delivered in
  /// (`Delivered.trace`), and what `handle` answers with is sent on the operation's result channel.
  /// A `CommandError` it throws is sent on the operation's failure channel as it is; any other
  /// error it throws is sent there as a `CommandError` whose `message` is the error as
  /// `String(describing:)` writes it, and nothing else of it. A failure states again, beside the
  /// error, each member the operation's `failureNames` names, as the request states it. The task's
  /// own cancellation is no failure: a `CancellationError` `handle` throws while the task is
  /// cancelled is thrown again, and nothing is sent; one it throws while the task is not is
  /// answered as any other error is.
  ///
  /// A refusal is never handed to `handle`. It is answered on the failure channel, as a
  /// `CommandError` that names its first fault, when it carries a correlation id and its payload
  /// states each member the failure names as the failure allows it. Otherwise nobody can be told,
  /// and it is not answered. Throws what the send of the answer throws.
  public func answer<Request, Result, Failure>(
    _ operation: Operation<Request, Result, Failure>, _ asked: Heard<Request>,
    handle: (Delivered<Request>) async throws -> Result
  ) async throws {
    switch asked {
    case .refused(let refusal):
      guard let correlationId = refusal.correlationId else { return }
      let stated: [String: JSONValue] =
        if case .object(let payload)? = refusal.payload { payload } else { [:] }
      let written = try wirePayload(CommandError(message: notTheFrames(refusal)))
      let failure: Failure
      do throws(Fault) {
        failure = try failed(operation, written, stating: stated)
      } catch { return }
      _ = try await emit(operation.failure, failure, correlationId: correlationId)
    case .delivered(let delivered):
      try await continuing(delivered.trace) {
        let result: Result
        do {
          result = try await handle(delivered)
        } catch {
          if error is CancellationError, Task.isCancelled { throw error }
          let thrown = error as? CommandError ?? CommandError(message: String(describing: error))
          let written = try wirePayload(thrown)
          let stated = try wirePayload(delivered.payload)
          let failure: Failure
          do throws(Fault) {
            failure = try failed(operation, written, stating: stated)
          } catch {
            throw TransportError(.error, notTheChannels(operation.failure.name, error))
          }
          _ = try await emit(operation.failure, failure, correlationId: delivered.correlationId)
          return
        }
        _ = try await emit(operation.result, result, correlationId: delivered.correlationId)
      }
    }
  }
}

/// A handler's failure: what `Bus.answer` sends on the operation's failure channel as it is.
extension CommandError: Error {}

/// `error`, a `CommandError` as the wire writes it, as a payload of `operation`'s failure channel,
/// beside each member the operation's `failureNames` names as `request` states it. Refused for its
/// first fault when `request` does not state one of them as the failure allows it.
private func failed<Request, Result, Failure>(
  _ operation: Operation<Request, Result, Failure>, _ error: [String: JSONValue],
  stating request: [String: JSONValue]
) throws(Fault) -> Failure {
  let named = request.filter { operation.failureNames.contains($0.key) }
  return try held(
    Failure.self, named.merging(error) { _, written in written }, on: operation.failure.name,
    stamps: operation.failure.stamps)
}

/// A request of the operation whose request channel is `operation`, over `transport`, as far as
/// the frame that answers it on the operation's result channel. It fails as timed out once
/// `timeoutMs` has passed on `clock` since it was asked, whatever the transport, which keeps no
/// deadline of its own. Every request the SDK makes is made here: a bus's, a worker's claim and a
/// held job's commit. It is sent in the trace `trace` names, or in none, and `enqueued` is told once
/// the transport hands it to the wire.
package func resultOf(
  _ operation: String, _ payload: [String: JSONValue], over transport: any Transport,
  timeoutMs: Int, clock: any Clock<Duration>, trace: TraceCarrier?,
  enqueued: (@Sendable () -> Void)?
) async throws -> ReceivedFrame {
  guard let result = wireOperations[operation]?.result else {
    throw BusRequestError(.busRejected, "Unknown operation \(operation)")
  }
  do {
    return try await within(.milliseconds(timeoutMs), on: clock) {
      try await transport.request(
        operation: operation, payload: payload, trace: trace, enqueued: enqueued)
    }
  } catch is RequestDeadline {
    throw BusRequestError(.busTimeout, "Bus request timed out after \(timeoutMs)ms on \(result)")
  }
}

/// The payload of `answer`, the frame that answered a request of `operation` on its result channel,
/// as that channel's type. One with a fault is no result: the request fails as `error`, naming its
/// first fault.
func readAnswer<Request, Result, Failure>(
  _ answer: ReceivedFrame, to operation: Operation<Request, Result, Failure>
) throws(TransportError) -> Result {
  do throws(Fault) {
    return try held(
      Result.self, answer.payload, on: operation.result.name, stamps: operation.result.stamps)
  } catch {
    throw TransportError(.error, notTheChannels(operation.result.name, error))
  }
}

/// What every SDK says of a payload on `channel` that has `fault`.
func notTheChannels(_ channel: String, _ fault: Fault) -> String {
  "a payload on \(channel) is not that channel's: \(fault.said)"
}

/// What every SDK says of a frame it refused, for the fault the refusal names.
func notTheFrames(_ refusal: FrameRefusal) -> String {
  "a frame on \(refusal.channel) is not that channel's: "
    + Fault(member: refusal.member, reason: refusal.reason).said
}

/// Reply subscriptions for the given requests, in request order with duplicates removed.
public func replyChannelsFor(_ requests: [String]) -> [String] {
  var seen: Set<String> = []
  return requests.flatMap { request -> [String] in
    guard let operation = wireOperations[request] else { return [] }
    return [operation.result, operation.failure].filter { seen.insert($0).inserted }
  }
}

public func unsubscribed(_ channel: String) -> BusRequestError {
  BusRequestError(.busUnsubscribed, "Transport is not subscribed to \(channel)")
}
