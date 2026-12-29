import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1
import NIOPosix
import Testing
import XynologProtocolData

@testable import Xynolog

// The stream's reader, held to protocol/specs/src/bus/frame-cases.json: the table every SDK's
// stream reader runs. Each case's line is read as the `data` of a `bus-event` the stream carried,
// followed by a line that names no channel and a frame of `beckon:focus` read cleanly. What the
// transport delivers, what a typed read of the case's channel is given, what the failure report is
// told before that line, and what becomes of a request awaiting the case's reply are each held to
// the case; the frame's coming shows the stream went on. A delivered frame on a channel this
// runner reads by type is read so too, and what its typed reader reads is held to the case's
// `read`, or to the payload as the frame states it. A request chooses its own correlation id, so a
// request's case is carried with that id in place of the table's, in its frame or in its `data`
// line.

/// The channel every case told to its readers is on but a request's and a number's no double
/// holds, read here by type.
private let read = Channels.beckonFocus

/// The replies a request's case awaits, of `browse:resource-requested`, on which a request's case
/// and a number's no double holds are told to their readers.
private let replies = [Channels.browseResourceResult.name, Channels.browseResourceFailed.name]

/// The refusals a typed reader of one of the replies is given, made before the case's line is
/// carried: what it is given first, nil for a payload it heard.
private func refusalsHeard<Payload>(_ channel: Xynolog.Channel<Payload>)
  -> @Sendable (HttpTransport) async throws -> @Sendable () async throws -> [FrameRefusal?]
{
  { transport in
    let typed = try await Bus(transport, timing: ClientTiming()).frames(channel)
    return { try await first(1, of: typed).map(refusalOf) }
  }
}

private let replyReaders:
  [String: @Sendable (HttpTransport) async throws -> @Sendable () async throws -> [FrameRefusal?]] =
    [
      Channels.browseResourceResult.name: refusalsHeard(Channels.browseResourceResult),
      Channels.browseResourceFailed.name: refusalsHeard(Channels.browseResourceFailed),
    ]

/// What a case's `data` line names, read from the line as the runner reads it: its channel, its
/// correlation id and its scope. A line that holds a number no double holds is read so too, since
/// none of these is that number.
private struct Named: Decodable {
  let channel: JSONValue?
  let correlationId: JSONValue?
  let scope: JSONValue?
}

private func namedBy(_ data: String) -> Named? {
  readStreamLine(Data(data.utf8)).flatMap { try? $0.read(Named.self) }
}

/// A typed reader of one channel over a transport, made before the case's line is carried.
private struct TypedReading: Sendable {
  /// What it reads of the first frame it is given: the payload it decoded, as the wire states it,
  /// or nil for a refusal.
  let first: @Sendable () async throws -> JSONValue?
}

private func readingByType<Payload>(_ channel: Xynolog.Channel<Payload>)
  -> @Sendable (HttpTransport) async throws -> TypedReading
{
  { transport in
    let typed = try await Bus(transport, timing: ClientTiming()).frames(channel)
    return TypedReading {
      guard case .delivered(let delivered)? = try await first(1, of: typed).first else {
        return nil
      }
      return .object(try wirePayload(delivered.payload))
    }
  }
}

/// The channels a delivered case's payload is read on by type, as the table names them, and their
/// typed readers.
private let typedReaders: [String: @Sendable (HttpTransport) async throws -> TypedReading] = [
  read.name: readingByType(read),
  Channels.browseResourceFailed.name: readingByType(Channels.browseResourceFailed),
  Channels.gatherFailed.name: readingByType(Channels.gatherFailed),
]

/// The correlation id the table names the request awaiting a case's reply by.
private let awaited = "c-1"

/// A line that names no channel: what the failure report is told after each case's line.
private let namesNoChannel = "{"

/// The frame each case's line is followed by, read cleanly.
private let after =
  #"{"channel": "\#(Channels.beckonFocus.name)", "payload": {"resourceId": "after"}}"#

private func isAfter(_ heard: Heard<BeckonFocusEvent>) -> Bool {
  guard case .delivered(let delivered) = heard else { return false }
  return delivered.payload.resourceId.value == "after"
}

/// What a typed reader is given, as a case states it: a refusal, or none for a payload it heard.
private func refusalOf<Payload>(_ heard: Heard<Payload>) -> FrameRefusal? {
  guard case .refused(let refusal) = heard else { return nil }
  return refusal
}

private func isTheFrameAfter(_ carried: Carried) -> Bool {
  guard case .frame(let frame) = carried else { return false }
  return frame.payload["resourceId"] == .string("after")
}

/// What the failure report is told, as a case states it.
private struct Told: Equatable, CustomStringConvertible {
  let reason: TransportErrorCode
  let status: Int?
  let words: String
  init(_ failure: TransportError) {
    reason = failure.reason
    status = failure.status
    words = failure.description
  }
  init(_ fault: Fault) {
    reason = .error
    status = nil
    words = "the stream carried what is not a frame: \(fault.said)"
  }
  var description: String { "\(reason) \(status.map(String.init) ?? "-") \(words)" }
}

/// What `source` gives up to the first that `last` holds of, and without it.
private func before<Source: AsyncSequence & Sendable>(
  _ source: Source, _ last: @escaping @Sendable (Source.Element) -> Bool
) async throws -> [Source.Element] where Source.Element: Sendable {
  try await withinTestDeadline {
    var came: [Source.Element] = []
    for try await element in source {
      if last(element) { return came }
      came.append(element)
    }
    throw ShapeFailure.shape("the stream ended before the frame after the case's line")
  }
}

/// The first `count` that `source` gives.
private func first<Source: AsyncSequence & Sendable>(_ count: Int, of source: Source)
  async throws -> [Source.Element] where Source.Element: Sendable
{
  try await withinTestDeadline {
    var came: [Source.Element] = []
    for try await element in source {
      came.append(element)
      if came.count == count { return came }
    }
    throw ShapeFailure.shape("the stream ended after \(came.count) of \(count)")
  }
}

/// Each failure `transport` tells a listener taken now, in the order told.
private func failuresTold(by transport: HttpTransport) -> AsyncStream<TransportError> {
  let (told, telling) = AsyncStream<TransportError>.makeStream()
  transport.tellFailures { telling.yield($0) }
  return told
}

/// A gateway that answers nothing: an emit sent to it is never answered, so a request goes on
/// awaiting its reply until the case settles it.
private final class Unanswering: ChannelInboundHandler {
  typealias InboundIn = HTTPServerRequestPart
  func channelRead(context: ChannelHandlerContext, data: NIOAny) {}
}

/// A transport over a gateway that answers nothing, its stream open, for `run`.
private func carrying(_ run: @Sendable (HttpTransport) async throws -> Void) async throws {
  let channels = try namedChannels()
  let channel = try await ServerBootstrap(group: MultiThreadedEventLoopGroup.singleton)
    .childChannelInitializer { channel in
      channel.eventLoop.makeCompletedFuture {
        try channel.pipeline.syncOperations.configureHTTPServerPipeline()
        try channel.pipeline.syncOperations.addHandler(Unanswering())
      }
    }.bind(host: "127.0.0.1", port: 0).get()
  let port = try #require(channel.localAddress?.port)
  let http = HTTPClient(eventLoopGroupProvider: .singleton)
  let transport = HttpTransport(
    baseUrl: "http://127.0.0.1:\(port)", httpClient: http, token: nil,
    channels: channels, timing: TransportTiming())
  await transport.openedForTest()
  do {
    try await run(transport)
    transport.dispose()
    try await http.shutdown()
    try await channel.close().get()
  } catch {
    transport.dispose()
    try? await http.shutdown()
    try? await channel.close().get()
    throw error
  }
}

extension HttpTransport {
  fileprivate func openedForTest() {
    start()
    state.set(.open)
  }
  fileprivate func awaitingForTest() -> String? { pending.keys.first }
  /// `data`, as the `data` line of a `bus-event` the stream carried with the id `id`.
  fileprivate func carryForTest(_ data: String, id: String) {
    let connection = UUID()
    connections[connection] = Connection(task: connection, token: "test", previous: [])
    defer { connections.removeValue(forKey: connection) }
    received(SSEEvent(event: "bus-event", id: id, data: data), connection: connection)
  }
}

private func frameCases() throws -> [ProtocolData.BusFrameCasesCasesItem] {
  try ProtocolData.busFrameCases(Checkout.tree).cases
}

/// A case the table refuses, of a frame or of a line: the frame, or the line's `data`, and what
/// it states of the refusal.
private struct RefusedCase {
  let why: String
  let frame: [String: JSONValue]?
  let data: String?
  let member: String
  let reason: ProtocolData.BusFrameCasesFrameRefusalReason
  let told: ProtocolData.BusFrameCasesTold
  let payload: ProtocolData.BusFrameCasesPayload
  let correlationId: String?
  let request: ProtocolData.BusFrameCasesRequest?
}

/// The cases of `cases` the table refuses, in its order.
private func refusedCases(_ cases: [ProtocolData.BusFrameCasesCasesItem]) throws -> [RefusedCase] {
  try cases.compactMap { row -> RefusedCase? in
    switch row {
    case .delivered:
      return nil
    case .frameRefused(let row):
      return RefusedCase(
        why: row.why, frame: try row.frame.object, data: nil, member: row.member,
        reason: row.reason, told: row.told, payload: row.payload,
        correlationId: row.correlationId, request: row.request)
    case .lineRefused(let row):
      return RefusedCase(
        why: row.why, frame: nil, data: row.data, member: row.member, reason: row.reason,
        told: row.told, payload: ProtocolData.BusFrameCasesPayload.none,
        correlationId: row.correlationId, request: row.request)
    }
  }
}

/// Each channel the table's frames and lines name, once: the channels the transport subscribes to.
private func namedChannels() throws -> [String] {
  var named: [String] = []
  for row in try frameCases() {
    let stated: JSONValue?
    switch row {
    case .delivered(let row): stated = .string(row.frame.channel)
    case .frameRefused(let row):
      if case .object(let frame) = row.frame { stated = frame["channel"] } else { stated = nil }
    case .lineRefused(let row): stated = namedBy(row.data)?.channel
    }
    if case .string(let channel)? = stated, !named.contains(channel) { named.append(channel) }
  }
  return named
}

private func line<Frame: Encodable>(_ frame: Frame) throws -> String {
  String(decoding: try JSONEncoder().encode(frame), as: UTF8.self)
}

/// The request awaiting the reply of `browse:resource-requested`, and the correlation id it chose.
private func awaitingReply(_ transport: HttpTransport) async throws -> (
  Task<BrowseResourceResult, any Error>, String
) {
  let request = Task {
    try await Bus(transport, timing: ClientTiming()).request(
      Operations.browseResourceRequested, BrowseResourceRequest(resourceId: ResourceId("resource"))
    )
  }
  let correlation = try await withinTestDeadline {
    while true {
      if let id = await transport.awaitingForTest() { return id }
      try await Task.sleep(for: .milliseconds(5))
    }
  }
  return (request, correlation)
}

/// The client's own tasks are held throughout, so that what its bus was given is what its transport
/// gave it before the request was answered.
@Test func aClientsBusHearsAReplyOrItsRefusalBeforeWhatIsSaidOnceTheRequestIsAnswered()
  async throws
{
  let (failed, said) = (Channels.browseResourceFailed, Channels.beckonHover)
  try await carrying { transport in
    let held = HeldExecutor()
    defer { held.release() }
    let client = try await Spawning.$executor.withValue(held) {
      try await XynologClient(transport: transport, timing: ClientTiming())
    }
    defer { client.dispose() }
    let heard = client.bus.listen([failed.name, said.name])
    for payload in [#"{"message": "No such resource"}"#, "7"] {
      let (request, id) = try await awaitingReply(transport)
      await transport.carryForTest(
        #"{"channel": "\#(failed.name)", "correlationId": "\#(id)", "payload": \#(payload)}"#,
        id: id)
      await #expect(throws: (any Error).self) { try await request.value }
      try client.bus.emit(said, BeckonHoverEvent(annotationId: nil))
    }
    held.release()
    let order = try await first(4, of: heard).map(\.channel)
    #expect(order == [failed.name, said.name, failed.name, said.name])
  }
}

@Test func theTableHasAFrameOfEachKind() throws {
  let cases = try frameCases()
  let refused = try refusedCases(cases)
  #expect(refused.count < cases.count)
  #expect(Set(refused.map(\.reason.rawValue)) == ["lacks", "malformed"])
  #expect(Set(refused.map(\.told.rawValue)) == ["readers", "failure-report"])
  #expect(Set(refused.compactMap(\.request?.rawValue)) == ["fails", "waits"])
  #expect(Set(refused.map(\.payload.rawValue)) == ["as it came", "none"])
}

@Test func aFrameBusFrameAllowsIsDeliveredAsItStatesIt() async throws {
  for case .delivered(let row) in try frameCases() {
    let why = row.why
    let stated = row.frame
    let channel = stated.channel
    let reader = typedReaders[channel]
    if row.read != nil, reader == nil {
      Issue.record("it states what a typed reader of \(channel) reads, and none is made: \(why)")
      continue
    }
    // What its typed reader reads is the payload as the frame states it, unless the case says.
    let expected = row.read ?? stated.payload
    try await carrying { transport in
      let frames = try await transport.frames([channel])
      let typed = try await reader?(transport)
      let failures = failuresTold(by: transport)
      await transport.carryForTest(try line(stated), id: "e-1")
      await transport.carryForTest(namesNoChannel, id: "e-2")
      guard case .frame(let frame)? = try await first(1, of: frames).first else {
        Issue.record("it is not delivered: \(why)")
        return
      }
      #expect(frame.channel == stated.channel, "\(why)")
      #expect(JSONValue.object(frame.payload) == stated.payload, "\(why)")
      #expect(frame.correlationId == stated.correlationId, "\(why)")
      #expect(frame.scope?.value == stated.scope, "\(why)")
      if let typed { #expect(try await typed.first() == expected, "\(why)") }
      #expect(try await first(1, of: failures).map(Told.init) == [Told(.undecoded)], "\(why)")
    }
  }
}

// A number whose text rounds to zero is that zero, which JSONDecoder refuses the whole line for,
// and the greatest finite double is a number: a frame holding them is delivered with each. A
// number JSON does not write, which Double reads, is no number, and its line no JSON.
@Test func aFrameHoldingNumbersEveryDoubleHoldsIsDeliveredWithThem() async throws {
  try await carrying { transport in
    let frames = try await transport.frames([read.name])
    let failures = failuresTold(by: transport)
    await transport.carryForTest(
      #"{"channel":"beckon:focus","payload":{"small":1e-400,"less":-1e-400,"#
        + #""greatest":1.7976931348623157e308,"items":[{"share":2e-324}]}}"#, id: "e-1")
    for number in ["0.", "01", ".5", "1e", "-"] {
      await transport.carryForTest(
        #"{"channel":"beckon:focus","payload":{"n":\#(number)}}"#, id: "e-\(number)")
    }
    await transport.carryForTest(namesNoChannel, id: "e-2")
    guard case .frame(let frame)? = try await first(1, of: frames).first else {
      Issue.record("the frame is not delivered")
      return
    }
    #expect(
      frame.payload == [
        "small": .number(0), "less": .number(0), "greatest": .number(.greatestFiniteMagnitude),
        "items": .array([.object(["share": .number(0)])]),
      ])
    guard case .number(let less)? = frame.payload["less"] else {
      Issue.record("`less` is \(String(describing: frame.payload["less"]))")
      return
    }
    #expect(less.sign == .minus)
    #expect(
      try await first(6, of: failures).map(Told.init)
        == Array(repeating: Told(.undecoded), count: 6))
  }
}

@Test func aFrameBusFrameDoesNotAllowIsRefusedForTheFaultTheTableStatesAndToldToWhomItStates()
  async throws
{
  for refused in try refusedCases(frameCases()) {
    let why = refused.why
    let data = refused.data
    let stated = refused.frame
    let reason = try decoded(FrameRefusalReason.self, encoded(refused.reason))
    let fault = Fault(member: refused.member, reason: reason)
    let told = refused.told
    let payload = refused.payload
    let request = refused.request
    let named = data.flatMap(namedBy)
    let namedChannel = stated?["channel"] ?? named?.channel
    let channel = replies.first { namedChannel == .string($0) } ?? read.name
    let onRead = channel == read.name
    try await carrying { transport in
      let awaiting = request == nil ? nil : try await awaitingReply(transport)
      // A request chooses its own correlation id: the case's line is carried with it.
      let correlation: (JSONValue?) -> JSONValue? = { stated in
        guard let awaiting, stated == .string(awaited) else { return stated }
        return .string(awaiting.1)
      }
      var frame = stated
      frame?["correlationId"] = correlation(stated?["correlationId"])
      let frames = try await transport.frames([channel])
      let typed = try await Bus(transport, timing: ClientTiming()).frames(read)
      let typedReply = try await replyReaders[channel]?(transport)
      let failures = failuresTold(by: transport)
      let text: String
      if let data {
        // A line that is no JSON names no correlation id the runner can read, and is carried with
        // the request's in place of the table's all the same.
        text =
          if let awaiting {
            data.replacingOccurrences(
              of: #""correlationId":"\#(awaited)""#, with: #""correlationId":"\#(awaiting.1)""#)
          } else {
            data
          }
      } else {
        text = try line(#require(frame))
      }
      await transport.carryForTest(text, id: "e-1")
      await transport.carryForTest(namesNoChannel, id: "e-2")
      await transport.carryForTest(after, id: "e-3")
      let readByType = try await before(typed, isAfter)
      // A reply's channel carries nothing but the case's line, and the frame after it is on another.
      let carried = try await onRead ? before(frames, isTheFrameAfter) : first(1, of: frames)
      let heard = try await typedReply?() ?? readByType.map(refusalOf)
      switch told {
      case .readers:
        #expect(namedChannel == .string(channel), "\(why)")
        guard heard.count == 1, let refusal = heard[0] else {
          Issue.record("its typed reader is given \(heard), not its refusal: \(why)")
          return
        }
        #expect(refusal.channel == channel, "\(why)")
        #expect(refusal.member == fault.member, "\(why)")
        #expect(refusal.reason == fault.reason, "\(why)")
        switch payload {
        case .asItCame:
          guard let came = frame?["payload"] else {
            Issue.record("its refusal carries the payload as it came, and it states none: \(why)")
            return
          }
          #expect(refusal.payload == came, "\(why)")
        case .none: #expect(refusal.payload == nil, "\(why)")
        }
        #expect(
          refusal.scope.map { JSONValue.string($0.value) } == (frame?["scope"] ?? named?.scope),
          "\(why)")
        #expect(
          refusal.correlationId.map(JSONValue.string)
            == correlation(refused.correlationId.map(JSONValue.string)),
          "\(why)")
        // A frame's payload that is not its channel's is its typed reader's to refuse: the
        // transport delivers its frame. A number no double holds is the stream's to refuse.
        if let frame, fault.member.hasPrefix("payload.") {
          guard carried.count == 1, case .frame(let delivered) = carried[0] else {
            Issue.record("the transport delivers \(carried), not the frame: \(why)")
            return
          }
          #expect(JSONValue.object(delivered.payload) == frame["payload"], "\(why)")
        } else {
          guard carried.count == 1, case .refused(let delivered) = carried[0] else {
            Issue.record("the transport delivers \(carried), not the refusal: \(why)")
            return
          }
          #expect(delivered == refusal, "\(why)")
        }
        #expect(try await first(1, of: failures).map(Told.init) == [Told(.undecoded)], "\(why)")
      case .failureReport:
        #expect(
          payload == ProtocolData.BusFrameCasesPayload.none,
          "the failure report is given no payload: \(why)")
        #expect(carried.isEmpty, "the transport delivers \(carried): \(why)")
        #expect(heard.isEmpty, "its typed reader is given \(heard): \(why)")
        #expect(
          try await first(2, of: failures).map(Told.init) == [Told(fault), Told(.undecoded)],
          "\(why)")
      }
      guard let awaiting else { return }
      let (reading, id) = awaiting
      switch request {
      case .fails?:
        do {
          _ = try await withinTestDeadline { try await reading.value }
          Issue.record("the request awaiting the reply is answered: \(why)")
        } catch let failure as TransportError {
          #expect(failure.reason == .error, "\(why)")
          #expect(
            failure.description
              == "a frame on \(channel) is not that channel's: \(fault.said)", "\(why)")
        }
      case .waits?:
        // The frame after the case's line has been read, so the line has been read in full.
        #expect(await transport.awaitingForTest() == id, "the request goes on awaiting: \(why)")
        reading.cancel()
      case nil:
        Issue.record("a request is awaited, and the case states none: \(why)")
      }
    }
  }
}
