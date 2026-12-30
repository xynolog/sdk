import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1
import NIOPosix
import Synchronization
import Testing

@testable import Xynolog
@testable import XynologTesting

// The bus log's lines, held to protocol/specs/src/service-telemetry/log-lines.json's `bus`, read
// here from the table the SDK carries.

private let bus = serviceTelemetryLogLines.bus

/// The table's head, with `op`'s text and `channel` in it.
private func tablesHead(_ op: ServiceTelemetryLogLinesBusOpsItem, _ channel: String) -> String {
  bus.line.replacingOccurrences(of: "{op}", with: op.rawValue)
    .replacingOccurrences(of: "{channel}", with: channel)
}

/// The table's part rows, each with its text's one placeholder filled by `values`, in the table's
/// order, leaving out a row whose placeholder has no value or an empty one.
private func tablesParts(_ values: [String: String]) throws -> String {
  try bus.parts.map { row in
    let opened = try #require(row.text.firstIndex(of: "{"))
    let closed = try #require(row.text.firstIndex(of: "}"))
    let placeholder = String(row.text[row.text.index(after: opened)..<closed])
    guard let value = values[placeholder], !value.isEmpty else { return "" }
    let shown = row.characters.map { String(value.prefix($0)) } ?? value
    return String(row.text[..<opened]) + shown + String(row.text[row.text.index(after: closed)...])
  }.joined()
}

@Test func aLineIsTheTablesHeadItsPartsInTheTablesOrderAndThePayload() throws {
  let scope = try ResourceId("res-1")
  let correlation = "a89a670a-1c2e-4f3d-9b8a-0e1f2a3b4c5d"
  let trace = "8f3ca4ed0b1c2d3e4f5a6b7c8d9e0f1a"
  let payload: [String: JSONValue] = ["resourceId": .string("res-1"), "token": .string("t")]
  let shown = #"{"resourceId":"res-1","token":"[withheld]"}"#
  for op in bus.ops {
    let values = Dictionary(
      uniqueKeysWithValues: BusPart.allCases.map { part in
        let value =
          switch part {
          case .scope: scope.value
          case .correlationId: correlation
          case .traceId: trace
          }
        return (part.rawValue, value)
      })
    let parts = try tablesParts(values)
    #expect(
      BusLog.text(
        op, channel: "mark:create-request", payload: payload, scope: scope,
        correlationID: correlation, traceparent: "00-\(trace)-b7ad6b7169203331-01")
        == tablesHead(op, "mark:create-request") + parts + " " + shown)
  }
}

@Test func aPartWithNoValueOrAnEmptyOneIsLeftOut() throws {
  let trace = "8f3ca4ed0b1c2d3e4f5a6b7c8d9e0f1a"
  let parts = try tablesParts([BusPart.traceId.rawValue: trace])
  #expect(
    BusLog.text(
      .put, channel: "content", payload: [:], scope: nil, correlationID: "",
      traceparent: "00-\(trace)-b7ad6b7169203331-01")
      == tablesHead(.put, "content") + parts + " {}")
  #expect(
    BusLog.text(
      .get, channel: "content", payload: [:], scope: nil, correlationID: nil, traceparent: nil)
      == tablesHead(.get, "content") + " {}")
}

// ── A handoff's lingering connection, over a gateway in this process ─────

/// The streams a gateway in this process holds open, in the order it was asked for them.
private final class HeldStreams: Sendable {
  private let held = Mutex<[any NIOCore.Channel]>([])
  func keep(_ channel: any NIOCore.Channel) { held.withLock { $0.append(channel) } }
  var all: [any NIOCore.Channel] { held.withLock { $0 } }
}

/// Answers each subscribe with an event stream it holds open, and keeps it.
private final class HoldingStreams: ChannelInboundHandler {
  typealias InboundIn = HTTPServerRequestPart
  typealias OutboundOut = HTTPServerResponsePart
  private let streams: HeldStreams
  init(_ streams: HeldStreams) { self.streams = streams }
  func channelRead(context: ChannelHandlerContext, data: NIOAny) {
    guard case .end = unwrapInboundIn(data) else { return }
    let head = HTTPResponseHead(
      version: .http1_1, status: .ok,
      headers: HTTPHeaders([("Content-Type", GatewayMedia.subscribeToBusAnswers)]))
    context.writeAndFlush(wrapOutboundOut(.head(head)), promise: nil)
    streams.keep(context.channel)
  }
}

private struct BusLogFailure: Error, CustomStringConvertible {
  let description: String
}

/// Waits until `holds` does, in real time, failing as hung past the test deadline.
private func waitUntil(_ holds: @escaping @Sendable () async -> Bool) async throws {
  try await withinTestDeadline {
    while !(await holds()) { try await Task.sleep(for: .milliseconds(5)) }
  }
}

/// Opens a transport's stream to a gateway in this process, hands it off to a second stream by
/// holding a resource, and, while the first lingers, has the gateway send a frame on the first
/// alone; returns once the transport has delivered it.
private func deliverOnARetiredConnection(_ channel: String) async throws {
  let streams = HeldStreams()
  let server = try await ServerBootstrap(group: MultiThreadedEventLoopGroup.singleton)
    .childChannelInitializer { child in
      child.eventLoop.makeCompletedFuture {
        try child.pipeline.syncOperations.configureHTTPServerPipeline(
          withPipeliningAssistance: false)
        try child.pipeline.syncOperations.addHandler(HoldingStreams(streams))
      }
    }.bind(host: "127.0.0.1", port: 0).get()
  guard let port = server.localAddress?.port else {
    throw BusLogFailure(description: "The gateway has no port")
  }
  let http = HTTPClient(eventLoopGroupProvider: .singleton)
  let clock = TestClock()
  let transport = HttpTransport(
    baseUrl: "http://127.0.0.1:\(port)", httpClient: http, token: "a-token", channels: [channel],
    timing: TransportTiming(), clock: clock)
  let events = try await transport.frames([channel])
  try await waitUntil { transport.state.value == .open }
  let resource = try ResourceId("res-1")
  let hold = await transport.subscribeToResource(resource)
  // The clock moves past the handoff's debounce, and then no further, so the second stream's open
  // never times out and the first, retired, is read until lingerMs passes.
  try await waitUntil {
    guard await transport.changed != nil else { return true }
    clock.advance(by: .milliseconds(Timings.reconnectDebounceMs))
    return false
  }
  try await waitUntil { await transport.superseded.count == 1 && streams.all.count == 2 }
  let frame = BusFrame(
    channel: channel, payload: ["annotationId": .string("annotation")], scope: resource)
  let data = String(decoding: try JSONEncoder().encode(frame), as: UTF8.self)
  let event = "event: \(BusEventMessageEvent.busEvent.rawValue)\nid: e-linger\ndata: \(data)\n\n"
  try await streams.all[0].writeAndFlush(
    HTTPServerResponsePart.body(.byteBuffer(ByteBuffer(string: event)))
  ).get()
  try await withinTestDeadline {
    for try await carried in events {
      guard case .frame(let received) = carried else {
        throw BusLogFailure(description: "The frame was refused: \(carried)")
      }
      if received.channel == channel { return }
    }
    throw BusLogFailure(description: "The stream ended before the frame arrived")
  }
  hold.dispose()
  transport.dispose()
  try await http.shutdown()
  try await server.close().get()
}

@Test func aFrameARetiredConnectionDeliversIsWrittenAsReceivedThenAsLingering() async throws {
  // The bus log reads its variable once, when it first would write, so the transport runs in a
  // process of its own that sets it first.
  let result = try await #require(
    processExitsWith: .success, observing: [\.standardErrorContent]
  ) {
    setenv(ServiceEnvironmentVariable.xynologBusLog, "1", 1)
    try await deliverOnARetiredConnection(Channels.beckonFocus.name)
  }
  let channel = Channels.beckonFocus.name
  let lines = String(decoding: result.standardErrorContent, as: UTF8.self)
    .split(separator: "\n").map(String.init)
  let received = try #require(
    lines.firstIndex { $0.hasPrefix(tablesHead(.recv, channel) + " ") }, "\(lines)")
  let lingered = tablesHead(.linger, channel) + " " + bus.lingerNote
  #expect(lines.indices.contains(received + 1) && lines[received + 1] == lingered, "\(lines)")
  #expect(lines.filter { $0 == lingered }.count == 1, "\(lines)")
}

// ── A read of content, in its span ──────────────────────────────────────

/// What a `traceparent` names as its trace: its second field.
private func tracedBy(_ traceparent: String) throws -> String {
  let fields = traceparent.split(separator: "-")
  guard fields.count == 4 else {
    throw BusLogFailure(description: "\(traceparent) is not a traceparent")
  }
  return String(fields[1])
}

/// The trace the reads and the upload below are made in: a read or an upload made in none is asked
/// in none, and written in none.
private let askedIn = TraceCarrier(
  traceparent: "00-8f3ca4ed0b1c2d3e4f5a6b7c8d9e0f1a-b7ad6b7169203331-00")

/// Reads a resource's content whole and as a stream, its display's and then that of a `checksum`, and
/// as its anchored text, its graph and its annotations, then a conversation and a run of it, from a
/// gateway in this process, in `askedIn`, and writes to standard error, beside the bus log's lines,
/// the `traceparent` each read was asked under, in turn.
private func readContentEachWay() async throws {
  let asked = Mutex<[String]>([])
  let resource = try ResourceId("res-1")
  try await httpServer(
    { _, headers, _ in
      asked.withLock { $0.append(headers.first(name: "traceparent") ?? "") }
      return (200, ["read": .bool(true)])
    },
    run: { base, http in
      let transport = HttpTransport(
        baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
      defer { transport.dispose() }
      try await continuing(askedIn) {
        for checksum in [nil, "9f86d081"] {
          _ = try await transport.getBinary(resource, checksum: checksum)
          let streamed = try await transport.getBinaryStream(resource, checksum: checksum)
          for try await _ in streamed.stream {}
        }
        // A read's line is written before it is asked, so what the gateway answers it does not
        // matter here.
        _ = try? await transport.getAnchoredText(resource)
        _ = try? await transport.getResourceGraph(resource)
        _ = try? await transport.getAnnotations(resource)
        let conversation = try ConversationId("c-1")
        _ = try? await transport.getConversation(conversation)
        _ = try? await transport.getConversationRun(conversation: conversation, run: RunId("run-1"))
      }
    })
  for traceparent in asked.withLock({ $0 }) {
    FileHandle.standardError.write(Data("asked under \(traceparent)\n".utf8))
  }
}

@Test func aReadOfContentIsWrittenInTheTraceItIsAskedIn() async throws {
  let result = try await #require(
    processExitsWith: .success, observing: [\.standardErrorContent]
  ) {
    setenv(ServiceEnvironmentVariable.xynologBusLog, "1", 1)
    try await readContentEachWay()
  }
  let lines = String(decoding: result.standardErrorContent, as: UTF8.self)
    .split(separator: "\n").map(String.init)
  let written = lines.filter { $0.hasPrefix(tablesHead(.get, "content")) }
  let asked = "asked under "
  let traces = try lines.compactMap { line in
    try line.hasPrefix(asked) ? tracedBy(String(line.dropFirst(asked.count))) : nil
  }
  let payloads = [
    #"{"resourceId":"res-1"}"#, #"{"resourceId":"res-1","stream":true}"#,
    #"{"checksum":"9f86d081","resourceId":"res-1"}"#,
    #"{"checksum":"9f86d081","resourceId":"res-1","stream":true}"#,
    #"{"accept":"application/vnd.xynolog.anchored-text+json","resourceId":"res-1"}"#,
    #"{"graph":true,"resourceId":"res-1"}"#, #"{"annotations":true,"resourceId":"res-1"}"#,
    #"{"conversationId":"c-1"}"#, #"{"conversationId":"c-1","runId":"run-1"}"#,
  ]
  #expect(written.count == payloads.count && traces.count == payloads.count, "\(lines)")
  let askedTrace = try tracedBy(askedIn.traceparent)
  #expect(traces.allSatisfy { $0 == askedTrace }, "\(lines)")
  for ((line, trace), payload) in zip(zip(written, traces), payloads) {
    let parts = try tablesParts([BusPart.traceId.rawValue: trace])
    #expect(line == tablesHead(.get, "content") + parts + " " + payload, "\(lines)")
  }
}

// ── An upload, in its span ──────────────────────────────────────────────

/// Uploads a resource with a further file to a gateway in this process, adds one more file to it and
/// its anchored text, then puts a turn's message and a text a model is given, in `askedIn`, the
/// source of each but the resource's display stating its length and then stating none, then writes to
/// standard error, beside the bus log's lines, the `traceparent` each sending was asked under, in
/// turn.
private func uploadEachWay() async throws {
  let asked = Mutex<[String]>([])
  let added: JSONValue = .object([
    "mediaType": .string("text/plain"), "checksum": .string("9f86d081"),
  ])
  try await httpServer(
    { path, headers, _ in
      asked.withLock { $0.append(headers.first(name: "traceparent") ?? "") }
      return path == GatewayRoute.uploadRepresentation.path.replacing("{id}", with: "res-1")
        ? (202, ["representation": added])
        : (202, ["resourceId": .string("res-1")])
    },
    run: { base, http in
      let transport = HttpTransport(
        baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
      defer { transport.dispose() }
      let sized = byteSourceOf(Data("beside it".utf8))
      guard case .produced(let open, _) = sized else {
        throw BusLogFailure(description: "Bytes held whole are a produced source")
      }
      try await continuing(askedIn) {
        for source in [sized, .produced(open: open, length: nil)] {
          let further = PutRepresentationRequest(
            file: source, format: "text/plain", rel: .source,
            storageUri: "file://uploads/beside.txt")
          _ = try await transport.putBinary(
            PutBinaryRequest(
              name: "A name", file: byteSourceOf(Data("what is uploaded".utf8)),
              format: "text/plain", storageUri: "file://uploads/a-name.txt",
              representations: [further])
          ).completed()
          _ = try await transport.putRepresentation(
            resource: ResourceId("res-1"), request: further
          ).completed()
          _ = try await transport.putAnchoredText(
            resource: ResourceId("res-1"),
            request: PutAnchoredTextRequest(
              file: source, contentChecksum: "9f86d081", language: "es")
          ).completed()
          _ = try await transport.putMessage(
            conversation: ConversationId("c-1"), turn: TurnId("t-1"),
            request: PutMessageRequest(name: "A message", file: source, format: "text/plain")
          ).completed()
          _ = try await transport.putGivenText(
            PutGivenTextRequest(madeAs: .toolDefinitions, file: source)
          ).completed()
        }
      }
    })
  for traceparent in asked.withLock({ $0 }) {
    FileHandle.standardError.write(Data("asked under \(traceparent)\n".utf8))
  }
}

@Test func anUploadIsWrittenOnceInItsTraceWithItsFilesSizeWhenEachStatesIts() async throws {
  let result = try await #require(
    processExitsWith: .success, observing: [\.standardErrorContent]
  ) {
    setenv(ServiceEnvironmentVariable.xynologBusLog, "1", 1)
    try await uploadEachWay()
  }
  let lines = String(decoding: result.standardErrorContent, as: UTF8.self)
    .split(separator: "\n").map(String.init)
  let written = lines.filter { $0.hasPrefix(tablesHead(.put, "content")) }
  let asked = "asked under "
  let traces = try lines.compactMap { line in
    try line.hasPrefix(asked) ? tracedBy(String(line.dropFirst(asked.count))) : nil
  }
  let askedTrace = try tracedBy(askedIn.traceparent)
  #expect(traces == Array(repeating: askedTrace, count: 10), "\(lines)")
  let head = try tablesHead(.put, "content") + tablesParts([BusPart.traceId.rawValue: askedTrace])
  #expect(
    written == [
      head
        + #" {"format":"text/plain","name":"A name","sizeBytes":25,"storageUri":"file://uploads/a-name.txt"}"#,
      head
        + #" {"format":"text/plain","rel":"source","resourceId":"res-1","sizeBytes":9,"storageUri":"file://uploads/beside.txt"}"#,
      head
        + #" {"contentChecksum":"9f86d081","format":"application/vnd.xynolog.anchored-text+json","rel":"anchored-text","resourceId":"res-1","sizeBytes":9}"#,
      head
        + #" {"conversationId":"c-1","format":"text/plain","name":"A message","sizeBytes":9,"turnId":"t-1"}"#,
      head + #" {"format":"application/json","madeAs":"tool-definitions","sizeBytes":9}"#,
      head
        + #" {"format":"text/plain","name":"A name","storageUri":"file://uploads/a-name.txt"}"#,
      head
        + #" {"format":"text/plain","rel":"source","resourceId":"res-1","storageUri":"file://uploads/beside.txt"}"#,
      head
        + #" {"contentChecksum":"9f86d081","format":"application/vnd.xynolog.anchored-text+json","rel":"anchored-text","resourceId":"res-1"}"#,
      head
        + #" {"conversationId":"c-1","format":"text/plain","name":"A message","turnId":"t-1"}"#,
      head + #" {"format":"application/json","madeAs":"tool-definitions"}"#,
    ], "\(lines)")
}
