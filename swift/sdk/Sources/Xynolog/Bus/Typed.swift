import Foundation

/// Who emitted `frame`, as the gateway stamped it on its payload.
private func emitter(_ frame: ReceivedFrame) -> UserId? {
  guard case .string(let value) = frame.payload[userField] else { return nil }
  return UserId.parse(value)
}
/// What a transport delivers on a channel, one after another: a frame, or, in the place of a frame
/// BusFrame does not allow that names its channel's readers, the frame's refusal.
public enum Carried: Sendable {
  case frame(ReceivedFrame)
  case refused(FrameRefusal)

  /// The channel it was delivered on.
  public var channel: String {
    switch self {
    case .frame(let frame): frame.channel
    case .refused(let refusal): refusal.channel
    }
  }
  /// What pairs it with the request awaiting it, when it carries one BusFrame allows.
  public var correlationId: String? {
    switch self {
    case .frame(let frame): frame.correlationId
    case .refused(let refusal): refusal.correlationId
    }
  }
  /// The resource whose scope it was delivered on.
  package var scope: ResourceId? {
    switch self {
    case .frame(let frame): frame.scope
    case .refused(let refusal): refusal.scope
    }
  }
}
public enum Heard<Payload: Sendable>: Sendable {
  case delivered(Delivered<Payload>)
  case refused(FrameRefusal)
}
func wirePayload<Value: Encodable>(_ payload: Value) throws -> [String: JSONValue] {
  try JSONDecoder().decode([String: JSONValue].self, from: JSONEncoder().encode(payload))
}
func declared(_ payload: [String: JSONValue], stamps: Set<String>) -> [String: JSONValue] {
  payload.filter { !$0.key.hasPrefix("_") || stamps.contains($0.key) }
}
/// `payload`, a payload on `channel`, as `Value`, held to the table before it is decoded. What the
/// gateway stamps on a payload (a member whose name begins `_`) is the bus's: one the channel's
/// payload does not declare in `stamps` is left out before it is read, as is a member the table
/// reads as absent. It is refused for its first fault, or, where the table finds none and its
/// decoder refuses it, for the payload itself.
func held<Value: Decodable>(
  _ type: Value.Type, _ payload: [String: JSONValue], on channel: String, stamps: Set<String>
) throws(Fault) -> Value {
  let read = try payloadAsRead(declared(payload, stamps: stamps), on: channel)
  do {
    return try JSONDecoder().decode(type, from: JSONEncoder().encode(read))
  } catch {
    throw Fault.undecoded
  }
}
/// The way from a frame to the member of its payload whose way from the payload is `member`.
private func inPayload(_ member: String) -> String {
  member.isEmpty ? "payload" : "payload.\(member)"
}
/// What a typed read of `channel` gives for `carried`, one thing its transport carried: a frame,
/// its payload decoded, or the refusal of one whose payload is not the channel's; and a frame the
/// transport refused, its refusal as it came. A program that reads several channels as one
/// stream, in the order they were delivered, reads each frame as its channel's with it. Throws
/// `TransportError` (`.error`) for what was carried on another channel: a typed read of `channel`
/// is never given it.
public func heard<Payload>(_ channel: Channel<Payload>, _ carried: Carried) throws(TransportError)
  -> Heard<Payload>
{
  try onlyOn(channel.name, carried)
  return heard(Payload.self, on: channel.name, stamps: channel.stamps, carried)
}
/// What a typed read of `channel`, read for the resource whose scope `carried` was delivered on,
/// gives for it, as `heard(_:_:)` gives for a channel of no scope.
public func heard<Payload>(_ channel: ScopedChannel<Payload>, _ carried: Carried)
  throws(TransportError) -> Heard<Payload>
{
  try onlyOn(channel.name, carried)
  return heard(Payload.self, on: channel.name, stamps: channel.stamps, carried)
}
/// Throws for `carried` when it was carried on another channel than `channel`.
private func onlyOn(_ channel: String, _ carried: Carried) throws(TransportError) {
  if carried.channel != channel {
    throw TransportError(.error, "a frame on \(carried.channel) read as one on \(channel)")
  }
}
/// What a typed read of the channel named `channel` gives for `carried`, which was carried on it.
func heard<Payload: Decodable & Sendable>(
  _ type: Payload.Type, on channel: String, stamps: Set<String>, _ carried: Carried
) -> Heard<Payload> {
  switch carried {
  case .refused(let refusal): return .refused(refusal)
  case .frame(let frame):
    do throws(Fault) {
      let payload = try held(type, frame.payload, on: channel, stamps: stamps)
      return .delivered(
        Delivered(
          payload: payload, correlationId: frame.correlationId, scope: frame.scope,
          userId: emitter(frame), trace: frame.trace))
    } catch {
      return .refused(
        FrameRefusal(
          channel: frame.channel, member: inPayload(error.member), reason: error.reason,
          payload: .object(frame.payload), scope: frame.scope, correlationId: frame.correlationId))
    }
  }
}

/// Lossless, from-now-on frames. A frame refused, by the transport or because its payload is not
/// the channel's, is refused in its place, and the frames after it follow.
public final class Typed<Payload: Codable & Sendable>: AsyncSequence, Sendable {
  public typealias Element = Heard<Payload>
  private let channel: String
  private let stamps: Set<String>
  private let source: Events<Carried>
  private let resource: ResourceId?
  private let hold: ResourceHold?
  init(
    channel: String, stamps: Set<String>, source: Events<Carried>,
    resource: ResourceId? = nil, hold: ResourceHold? = nil
  ) {
    self.channel = channel
    self.stamps = stamps
    self.source = source
    self.resource = resource
    self.hold = hold
  }
  public struct AsyncIterator: AsyncIteratorProtocol {
    private let owner: Typed<Payload>
    private let finishReading: ResourceHold?
    private let rejected: Bool
    private var iterator: Events<Carried>.AsyncIterator
    fileprivate init(_ owner: Typed<Payload>) {
      self.owner = owner
      let source = owner.source.makeAsyncIterator()
      rejected = source.rejected
      iterator = source
      finishReading = rejected ? nil : ResourceHold { owner.dispose() }
    }
    public mutating func next() async throws -> Heard<Payload>? {
      if rejected { throw MultipleConsumers() }
      do {
        while let carried = try await iterator.next() {
          if carried.channel != owner.channel { continue }
          if let resource = owner.resource, carried.scope != resource { continue }
          return heard(Payload.self, on: owner.channel, stamps: owner.stamps, carried)
        }
        owner.dispose()
        return nil
      } catch {
        if !(error is MultipleConsumers) { owner.dispose() }
        throw error
      }
    }
  }
  public func makeAsyncIterator() -> AsyncIterator { AsyncIterator(self) }
  public func dispose() {
    source.dispose()
    hold?.dispose()
  }
  deinit { dispose() }
}
