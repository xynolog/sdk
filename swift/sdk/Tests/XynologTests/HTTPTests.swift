import AsyncHTTPClient
import Foundation
import NIOCore
import NIOHTTP1
import NIOPosix
import OpenTelemetryApi
import OpenTelemetrySdk
import Synchronization
import Testing

@testable import Xynolog
@testable import XynologTesting

private enum Answer: Sendable { case noHeaders, noBody, refusalWithoutBody, idleStream }
private final class Endpoint: ChannelInboundHandler {
  typealias InboundIn = HTTPServerRequestPart
  typealias OutboundOut = HTTPServerResponsePart
  let answer: Answer
  init(_ answer: Answer) { self.answer = answer }
  func channelRead(context: ChannelHandlerContext, data: NIOAny) {
    guard case .end = unwrapInboundIn(data), answer != .noHeaders else { return }
    let status: HTTPResponseStatus = answer == .refusalWithoutBody ? .unauthorized : .ok
    let type = answer == .idleStream ? "text/event-stream" : "application/json"
    let headers = HTTPHeaders([("Content-Type", type), ("Content-Length", "1000")])
    context.writeAndFlush(
      wrapOutboundOut(.head(HTTPResponseHead(version: .http1_1, status: status, headers: headers))),
      promise: nil)
  }
}
private enum UploadReply: Sendable {
  case answer(Int, String)
  case unanswered
  /// Unanswered, once the gateway has done this, the whole of the sending having arrived.
  case unansweredOnceDone(@Sendable () -> Void)
}
private struct UploadArrival: Sendable, Equatable {
  let method: String
  let path: String
  let authorization: String?
  let key: String?
  /// Its `Content-Length`, which an upload whose source states no length has none of.
  let length: String?
  let body: Data
}
/// The replies a test's gateway gives the uploads sent to it, in turn. One past the last is held.
private final class UploadScript: Sendable {
  let arrivals = Watched<[UploadArrival]>([])
  private let replies: Mutex<[UploadReply]>
  init(_ replies: [UploadReply]) { self.replies = Mutex(replies) }
  func reply(to arrival: UploadArrival) -> UploadReply? {
    replies.withLock { replies in
      arrivals.set(arrivals.value + [arrival])
      return replies.isEmpty ? nil : replies.removeFirst()
    }
  }
}
private final class UploadEndpoint: ChannelInboundHandler {
  typealias InboundIn = HTTPServerRequestPart
  typealias OutboundOut = HTTPServerResponsePart
  let script: UploadScript
  var head: HTTPRequestHead?
  var body = Data()
  init(_ script: UploadScript) { self.script = script }
  func channelRead(context: ChannelHandlerContext, data: NIOAny) {
    switch unwrapInboundIn(data) {
    case .head(let head):
      self.head = head
      body = Data()
    case .body(let chunk): body.append(contentsOf: chunk.readableBytesView)
    case .end:
      guard let head else { return }
      let arrival = UploadArrival(
        method: head.method.rawValue, path: head.uri,
        authorization: head.headers.first(name: "Authorization"),
        key: head.headers.first(name: "Idempotency-Key"),
        length: head.headers.first(name: "Content-Length"), body: body)
      switch script.reply(to: arrival) {
      case nil: break
      case .unanswered: context.close(promise: nil)
      case .unansweredOnceDone(let act):
        act()
        context.close(promise: nil)
      case .answer(let status, let text):
        let bytes = ByteBuffer(string: text)
        var headers = HTTPHeaders()
        headers.add(name: "Content-Type", value: "application/json")
        headers.add(name: "Content-Length", value: String(bytes.readableBytes))
        let head = HTTPResponseHead(
          version: .http1_1, status: HTTPResponseStatus(statusCode: status), headers: headers)
        context.write(wrapOutboundOut(.head(head)), promise: nil)
        context.write(wrapOutboundOut(.body(.byteBuffer(bytes))), promise: nil)
        context.writeAndFlush(wrapOutboundOut(.end(nil)), promise: nil)
      }
    }
  }
}
/// Reads nothing of what each connection sends, from its acceptance until it is let go, so a
/// sender fills what lies between them and waits. `held` is how many connections it holds.
private final class HeldBack: Sendable {
  let held = Watched(0)
  private let channels = Mutex<[any NIOCore.Channel]>([])
  func hold(_ channel: any NIOCore.Channel) {
    channels.withLock { channels in
      channels.append(channel)
      _ = channel.setOption(ChannelOptions.autoRead, value: false)
      held.set(channels.count)
    }
  }
  func release() {
    channels.withLock { channels in
      for channel in channels { _ = channel.setOption(ChannelOptions.autoRead, value: true) }
    }
  }
}
/// Reads of each connection the request's head and the first 64 KiB of its body, then reads nothing
/// more of it and never answers, so a sender fills what lies between them and waits. `stalled` is
/// how many connections it has stopped reading.
private final class Stalling: Sendable {
  let stalled = Watched(0)
  func stall(_ channel: any NIOCore.Channel) {
    _ = channel.setOption(ChannelOptions.autoRead, value: false)
    stalled.set(stalled.value + 1)
  }
}
private final class StallingEndpoint: ChannelInboundHandler {
  typealias InboundIn = HTTPServerRequestPart
  let stalling: Stalling
  var read = 0
  var stalled = false
  init(_ stalling: Stalling) { self.stalling = stalling }
  func channelRead(context: ChannelHandlerContext, data: NIOAny) {
    guard case .body(let chunk) = unwrapInboundIn(data) else { return }
    read += chunk.readableBytes
    // What the connection had read before it stopped still arrives here; it stalls once.
    if read >= 64 * 1024, !stalled {
      stalled = true
      stalling.stall(context.channel)
    }
  }
}
/// What a test's gateway heard of each emit: its channel, and the `traceparent` and `tracestate`
/// it was sent in.
private struct EmitArrival: Sendable, Equatable {
  let channel: String
  let traceparent: String?
  let tracestate: String?
}
/// The emits a test's gateway took, in the order they arrived.
private final class EmitLog: Sendable {
  let arrivals = Watched<[EmitArrival]>([])
  /// The text of each, as it was sent.
  let bodies = Watched<[String]>([])
  func took(_ arrival: EmitArrival, body: Data) {
    arrivals.set(arrivals.value + [arrival])
    bodies.set(bodies.value + [String(decoding: body, as: UTF8.self)])
  }
}
/// A gateway that takes every emit, telling `log` of it, and never answers a stream.
private final class EmitEndpoint: ChannelInboundHandler {
  typealias InboundIn = HTTPServerRequestPart
  typealias OutboundOut = HTTPServerResponsePart
  let log: EmitLog
  var head: HTTPRequestHead?
  var body = Data()
  init(_ log: EmitLog) { self.log = log }
  func channelRead(context: ChannelHandlerContext, data: NIOAny) {
    switch unwrapInboundIn(data) {
    case .head(let head):
      self.head = head
      body = Data()
    case .body(let chunk): body.append(contentsOf: chunk.readableBytesView)
    case .end:
      guard let head, head.uri == GatewayRoute.emitOnBus.path,
        let emitted = try? JSONDecoder().decode(BusEmitRequest.self, from: body)
      else { return }
      log.took(
        EmitArrival(
          channel: emitted.channel, traceparent: head.headers.first(name: "traceparent"),
          tracestate: head.headers.first(name: "tracestate")), body: body)
      let bytes = ByteBuffer(string: #"{"subscribers":1}"#)
      let headers = HTTPHeaders([
        ("Content-Type", "application/json"), ("Content-Length", String(bytes.readableBytes)),
      ])
      context.write(
        wrapOutboundOut(
          .head(HTTPResponseHead(version: .http1_1, status: .accepted, headers: headers))),
        promise: nil)
      context.write(wrapOutboundOut(.body(.byteBuffer(bytes))), promise: nil)
      context.writeAndFlush(wrapOutboundOut(.end(nil)), promise: nil)
    }
  }
}
/// What a test's gateway does with each connection: a fixed answer, an upload script, read at
/// once or held back, stalling, or taking emits.
private enum Gateway: Sendable {
  case answering(Answer)
  case uploads(UploadScript)
  case heldBack(UploadScript, HeldBack)
  case stalling(Stalling)
  case emits(EmitLog)
  func accepted(_ channel: any NIOCore.Channel) {
    if case .heldBack(_, let held) = self { held.hold(channel) }
  }
  func endpoint() -> any ChannelHandler {
    switch self {
    case .answering(let answer): return Endpoint(answer)
    case .uploads(let script), .heldBack(let script, _): return UploadEndpoint(script)
    case .stalling(let stalling): return StallingEndpoint(stalling)
    case .emits(let log): return EmitEndpoint(log)
    }
  }
}
private func server<Value: Sendable>(
  _ gateway: Gateway, _ run: @Sendable (String, HTTPClient) async throws -> Value
) async throws -> Value {
  var bootstrap = ServerBootstrap(group: MultiThreadedEventLoopGroup.singleton)
    .childChannelInitializer { channel in
      channel.eventLoop.makeCompletedFuture {
        try channel.pipeline.syncOperations.configureHTTPServerPipeline()
        try channel.pipeline.syncOperations.addHandler(gateway.endpoint())
        gateway.accepted(channel)
      }
    }
  if case .stalling = gateway {
    // A stalling gateway's connections take in at most 64 KiB it has not read, however much the
    // host's kernel would otherwise allow. A connection takes its receive buffer from the
    // listener's, set before it accepts, so the window it offers is that small from the start.
    bootstrap = bootstrap.serverChannelOption(.socketOption(.so_rcvbuf), value: 64 * 1024)
  }
  let channel = try await bootstrap.bind(host: "127.0.0.1", port: 0).get()
  let port = try #require(channel.localAddress?.port)
  let http = HTTPClient(eventLoopGroupProvider: .singleton)
  do {
    let result = try await run("http://127.0.0.1:\(port)", http)
    try await http.shutdown()
    try await channel.close().get()
    return result
  } catch {
    try? await http.shutdown()
    try? await channel.close().get()
    throw error
  }
}
@Test func streamOpeningDeadlineBoundsHeadersAndNotAnIdleOpenStream() async throws {
  try await server(.answering(.noHeaders)) { base, http in
    let clock = TestClock()
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: [Channels.beckonFocus.name],
      timing: TransportTiming(streamOpenTimeoutMs: 20, reconnectMs: 500), clock: clock)
    defer { transport.dispose() }
    try await sleeping(clock, until: clock.now.advanced(by: .milliseconds(20)))
    clock.advance(by: .milliseconds(20))
    let state = try await withinTestDeadline {
      for await state in transport.state where state == .reconnecting { return state }
      throw CancellationError()
    }
    #expect(state == .reconnecting)
  }
  try await server(.answering(.idleStream)) { base, http in
    let clock = TestClock()
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: [Channels.beckonFocus.name],
      timing: TransportTiming(streamOpenTimeoutMs: 20), clock: clock)
    defer { transport.dispose() }
    let opening = clock.now.advanced(by: .milliseconds(20))
    try await withinTestDeadline { try await transport.waitUntilOpen() }
    #expect(!clock.wakes.contains(opening), "the open stream still waits on its opening deadline")
    clock.advance(by: .milliseconds(80))
    #expect(transport.state.value == .open)
  }
}
/// Until a request's body read waits for `deadline`: the clock is never moved before it, so the
/// read asks the instant its headers' wait asked.
private func bodyDeadlineAsked(_ clock: AskedClock, at deadline: TestClock.Instant) async throws {
  try await withinTestDeadline {
    while clock.asked(deadline) < 2 { try await Task.sleep(for: .milliseconds(1)) }
  }
}
@Test func refusalBodyDeadlinePreservesTheStatus() async throws {
  try await server(.answering(.refusalWithoutBody)) { base, http in
    let clock = AskedClock()
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: [],
      timing: TransportTiming(httpRequestTimeoutMs: 100), clock: clock)
    defer { transport.dispose() }
    let asking = Task { try await transport.getCurrentUser() }
    try await bodyDeadlineAsked(clock, at: clock.now.advanced(by: .milliseconds(100)))
    clock.clock.advance(by: .milliseconds(100))
    do {
      _ = try await withinTestDeadline { try await asking.value }
      Issue.record("A 401 succeeded")
    } catch let failure as TransportError {
      #expect(failure.status == 401)
      #expect(failure.reason == .unauthorized)
    }
  }
}
@Test func aReadDeadlineIncludesTheBody() async throws {
  try await server(.answering(.noBody)) { base, http in
    let clock = AskedClock()
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: [],
      timing: TransportTiming(httpRequestTimeoutMs: 20), clock: clock)
    defer { transport.dispose() }
    let reading = Task { try await transport.getBinary(ResourceId("resource")) }
    try await bodyDeadlineAsked(clock, at: clock.now.advanced(by: .milliseconds(20)))
    clock.clock.advance(by: .milliseconds(20))
    do {
      _ = try await withinTestDeadline { try await reading.value }
      Issue.record("An unfinished read succeeded")
    } catch let failure as TransportError {
      #expect(failure.reason == .unavailable)
      #expect(failure.description.hasSuffix(" could not finish within 20ms"))
    }
  }
}
@Test func aRequestUnansweredByItsDeadlineSaysTheDeadline() async throws {
  try await server(.answering(.noHeaders)) { base, http in
    let clock = TestClock()
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: [],
      timing: TransportTiming(httpRequestTimeoutMs: 40), clock: clock)
    defer { transport.dispose() }
    let asking = Task { try await transport.getCurrentUser() }
    try await sleeping(clock, until: clock.now.advanced(by: .milliseconds(40)))
    clock.advance(by: .milliseconds(40))
    do {
      _ = try await withinTestDeadline { try await asking.value }
      Issue.record("An unanswered request succeeded")
    } catch let failure as TransportError {
      #expect(failure.reason == .unavailable)
      let route = GatewayRoute.getCurrentUser
      #expect(failure.description == "\(route.method) \(route.path) got no answer within 40ms")
    }
  }
}
@Test func anIssuerRequestUnansweredByItsDeadlineSaysTheDeadline() async throws {
  try await server(.answering(.noHeaders)) { base, http in
    let clock = TestClock()
    let asking = Task {
      try await whoAmI(
        baseUrl: base, token: "token", httpClient: http,
        timing: TransportTiming(httpRequestTimeoutMs: 40), clock: clock)
    }
    try await sleeping(clock, until: clock.now.advanced(by: .milliseconds(40)))
    clock.advance(by: .milliseconds(40))
    do {
      _ = try await withinTestDeadline { try await asking.value }
      Issue.record("An unanswered request succeeded")
    } catch let failure as TransportError {
      #expect(failure.reason == .unavailable)
      #expect(failure.description == "The gateway did not answer who the token is within 40ms")
    }
  }
}
@Test func disposalCancelsInFlightGatewayOperations() async throws {
  try await server(.answering(.noHeaders)) { base, http in
    let clock = TestClock()
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: [],
      timing: TransportTiming(httpRequestTimeoutMs: 5000), clock: clock)
    let request = Task { try await transport.getCurrentUser() }
    // In flight: its deadline waits on a clock that never reaches it.
    try await sleeping(clock, until: clock.now.advanced(by: .milliseconds(5000)))
    transport.dispose()
    do {
      _ = try await withinTestDeadline { try await request.value }
      Issue.record("A disposed request succeeded")
    } catch is CancellationError {}
  }
}

private let sampleBytes = Data("sent twice, kept once".utf8)
private let sampleUpload = PutBinaryRequest(
  name: "Sample", file: byteSourceOf(sampleBytes), format: "text/plain",
  storageUri: "file://uploads/sample.txt")
private let sampleLength = Int64(sampleBytes.count)
private struct SourceBroke: Error, Equatable {}
/// A source that counts each opening and each opening released. Each opening gives `chunks`, one
/// each time its reader asks, then ends as `end` says, and states `length`.
private final class CountedSource: Sendable {
  enum End: Sendable {
    case finishing
    case failing
    /// Gives nothing more until it is released.
    case waiting
  }
  /// One opening's chunks not yet given.
  private final class Remaining: Sendable {
    let chunks: Mutex<ArraySlice<Data>>
    init(_ chunks: [Data]) { self.chunks = Mutex(chunks[...]) }
  }
  let openings = Mutex(0)
  let released = Mutex(Set<Int>())
  func source(_ chunks: [Data], then end: End, length: Int64?) -> ByteSource {
    .produced(
      open: { [self] in
        let opening = openings.withLock { count in
          count += 1
          return count
        }
        let remaining = Remaining(chunks)
        let (stream, continuation) = AsyncThrowingStream<Data, any Error>.makeStream()
        return Events(
          stream,
          demand: {
            guard let chunk = remaining.chunks.withLock({ $0.popFirst() }) else {
              switch end {
              case .finishing: continuation.finish()
              case .failing: continuation.finish(throwing: SourceBroke())
              case .waiting: break
              }
              return
            }
            continuation.yield(chunk)
          },
          stop: { [self] in
            _ = released.withLock { $0.insert(opening) }
            continuation.finish()
          })
      }, length: length)
  }
  var openedAndReleased: (openings: Int, released: Set<Int>) {
    (openings.withLock { $0 }, released.withLock { $0 })
  }
}
/// What the gateway answers an upload that created a resource.
private let created = UploadReply.answer(202, #"{"resourceId":"uploaded"}"#)
/// `run` with a transport to a gateway that gives `replies` in turn, a refused token renewed as
/// `renewed`, and what arrived there.
private func uploading<Value: Sendable>(
  _ replies: [UploadReply], renewedAs renewed: String? = nil,
  _ run: @escaping @Sendable (HttpTransport) async throws -> Value
) async throws -> (value: Value, arrivals: [UploadArrival]) {
  let script = UploadScript(replies)
  let value = try await server(.uploads(script)) { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming(),
      refresher: { _ in renewed })
    defer { transport.dispose() }
    return try await withinTestDeadline { try await run(transport) }
  }
  return (value, script.arrivals.value)
}
/// The sample upload, its bytes from `source`, with `further` files beside it.
private func sample(
  from source: ByteSource, with further: [PutRepresentationRequest]? = nil
) -> PutBinaryRequest {
  PutBinaryRequest(
    name: sampleUpload.name, file: source, format: sampleUpload.format,
    storageUri: sampleUpload.storageUri, representations: further)
}
/// `request`, sent to a gateway that gives `replies` in turn, with what it reported.
private func sent(_ replies: [UploadReply], _ request: PutBinaryRequest) async throws -> (
  arrivals: [UploadArrival], reported: [UploadProgress]
) {
  let (reported, arrivals) = try await uploading(replies) { transport in
    let upload = transport.putBinary(request)
    var reported: [UploadProgress] = []
    for try await report in upload { reported.append(report) }
    let created = try await upload.completed()
    #expect(created.resourceId.value == "uploaded")
    return reported
  }
  return (arrivals, reported)
}
/// How `request`, sent to a gateway that gives `replies` in turn, failed, with what its transport
/// told its listener, what it reported and what arrived.
private func failed(_ replies: [UploadReply], _ request: PutBinaryRequest) async throws -> (
  failure: TransportError, told: [String], reported: [UploadProgress], arrivals: [UploadArrival]
) {
  let ((failure, told, reported), arrivals) = try await uploading(replies) { transport in
    let heard = Heard(listeningTo: transport)
    let upload = transport.putBinary(request)
    var reported: [UploadProgress] = []
    for try await report in upload { reported.append(report) }
    do {
      _ = try await upload.completed()
    } catch let failure as TransportError {
      return (failure, heard.all, reported)
    }
    throw ShapeFailure.shape("The upload succeeded")
  }
  return (failure, told, reported, arrivals)
}
/// Its start first, stating `total`; then the source's bytes sent, never going back, ending at
/// `size`, each stating `total`; then the resource made.
private func expectReported(_ reported: [UploadProgress], size: Int, total: Int?) throws {
  guard case .started(let started)? = reported.first,
    case .finished(let finished)? = reported.last
  else { throw ShapeFailure.shape("An upload reports its start first and its end last") }
  #expect(started.totalBytes == total)
  #expect(finished.resourceId.value == "uploaded")
  let sent = try reported.dropFirst().dropLast().map { report in
    guard case .progress(let progress) = report else {
      throw ShapeFailure.shape("An upload reports only progress between its start and its end")
    }
    #expect(progress.totalBytes == total)
    return progress.bytesUploaded
  }
  #expect(sent == Array(Set(sent)).sorted())
  #expect(sent.last == size)
}
private func uploadSentOnceMore(after first: UploadReply, statingLength: Bool) async throws {
  let counted = CountedSource()
  let (arrivals, reported) = try await sent(
    [first, created],
    sample(
      from: counted.source(
        [sampleBytes], then: .finishing, length: statingLength ? sampleLength : nil)))
  #expect(arrivals.count == 2)
  #expect(arrivals.first?.key != nil)
  #expect(arrivals.first == arrivals.last)
  // Each sending opened the source afresh, had every byte, and released what it opened.
  #expect(counted.openedAndReleased == (2, [1, 2]))
  let size = try #require(arrivals.last?.body.count)
  #expect(arrivals.last?.body.range(of: sampleBytes) != nil)
  #expect(arrivals.last?.length == (statingLength ? String(size) : nil))
  try expectReported(
    reported, size: sampleBytes.count, total: statingLength ? sampleBytes.count : nil)
}
@Test func anUploadThatSucceedsReportsItsSourcesBytesAndReleasesWhatItOpened() async throws {
  let counted = CountedSource()
  let (arrivals, reported) = try await sent(
    [created],
    sample(from: counted.source([sampleBytes], then: .finishing, length: sampleLength)))
  let arrival = try #require(arrivals.first)
  #expect(arrivals.count == 1)
  // The request carries more than the source's bytes; what is reported is the source's alone.
  #expect(arrival.length == String(arrival.body.count))
  #expect(arrival.body.count > sampleBytes.count)
  #expect(counted.openedAndReleased == (1, [1]))
  try expectReported(reported, size: sampleBytes.count, total: sampleBytes.count)
}
/// A part of a form as it was sent: its headers, and its bytes.
private struct SentPart: Equatable {
  let head: String
  let bytes: Data
  /// The member it is sent under: the first quoted value of its first header.
  var member: String { String(head.split(separator: "\"")[1]) }
}
/// The parts of the form `body` is, in their order.
private func parts(of body: Data) throws -> [SentPart] {
  let line = Data("\r\n".utf8)
  // A form begins with its boundary, on a line of its own.
  let opening = try #require(body.range(of: line))
  let boundary = line + body[..<opening.lowerBound]
  var rest = body[opening.upperBound...]
  var parts: [SentPart] = []
  while let end = rest.range(of: boundary) {
    let part = rest[..<end.lowerBound]
    let blank = try #require(part.range(of: line + line))
    parts.append(
      SentPart(
        head: String(decoding: part[..<blank.lowerBound], as: UTF8.self),
        bytes: Data(part[blank.upperBound...])))
    // A boundary is followed by a line's end, or, the last, by two hyphens.
    rest = rest[end.upperBound...].dropFirst(2)
  }
  #expect(Data(rest) == line)
  return parts
}
/// The parts a gateway is sent of `request`.
private func formSent(of request: PutBinaryRequest) async throws -> [SentPart] {
  try parts(of: #require(try await sent([created], request).arrivals.first).body)
}
/// What `form` holds as text under `member`, nil when it has no such part.
private func text(of member: String, in form: [SentPart]) -> Data? {
  form.first { $0.head == "Content-Disposition: form-data; name=\"\(member)\"" }?.bytes
}
/// Holds `request` to stating every member it has, so one it gains fails here until its test
/// states it.
private func expectEveryMemberStated(of request: Any) {
  for (name, value) in Mirror(reflecting: request).children {
    let held = Mirror(reflecting: value)
    #expect(held.displayStyle != .optional || !held.children.isEmpty, "\(name ?? "") is unstated")
  }
}
private let drawingBytes = Data([0, 1, 2, 3, 253, 254, 255, 13, 10, 45, 45, 13, 10])
/// The strokes a picture was drawn as.
private let drawing = PutRepresentationRequest(
  file: byteSourceOf(drawingBytes), format: "application/vnd.apple.drawing", rel: .source,
  storageUri: "file://uploads/sketch.drawing")
private let wordsBytes = Data("Las palabras".utf8)
/// The words written on it.
private let words = PutRepresentationRequest(
  file: byteSourceOf(wordsBytes), format: "text/plain", rel: .other,
  storageUri: "file://sketch.txt", language: "es")
/// What a model made something with: the model as it was set, and the app that asked it.
private let modelAndApp = [
  Instrument(
    name: "gemma3:27b", provider: "ollama",
    settings: ["temperature": .number(0.2), "seeded": .boolean(true), "style": .text("plain")]),
  Instrument(name: "notes-app", version: "3.1"),
]
/// `words`, stating every member a further file has.
private let wordsSayingWhatMadeThem = {
  var made = words
  made.instrument = modelAndApp
  return made
}()
@Test func aFormCarriesEveryMemberARequestStates() async throws {
  let request = try PutBinaryRequest(
    name: sampleUpload.name, file: sampleUpload.file, format: sampleUpload.format,
    storageUri: sampleUpload.storageUri, language: "en",
    representations: [wordsSayingWhatMadeThem],
    entityTypes: ["Person"], sourceAnnotationId: AnnotationId("ann-1"),
    sourceResourceId: ResourceId("res-1"), generationPrompt: "Write it.",
    originatedFrom: ResourceOrigin(address: "https://example.org/sample?page=1", learned: .read),
    instrument: modelAndApp, jobId: JobId("job-1"), attempt: JobAttempt(2),
    isDraft: true, cloneToken: "a-token", archiveOriginal: false)
  expectEveryMemberStated(of: request)
  expectEveryMemberStated(of: wordsSayingWhatMadeThem)
  let form = try await formSent(of: request)
  // The generated forms' members, so one either gains fails here until it is sent.
  #expect(form.map(\.member).sorted() == ResourceUploadField.allCases.map(\.rawValue).sorted())
  #expect(text(of: ResourceUploadField.jobId.rawValue, in: form) == "job-1")
  #expect(text(of: ResourceUploadField.attempt.rawValue, in: form) == "2")
  let described = try readJSON(
    [[String: JSONValue]].self,
    from: #require(text(of: ResourceUploadField.representationFields.rawValue, in: form)))
  #expect(
    described.map { Set($0.keys) }
      == [Set(RepresentationUploadField.allCases.filter { $0 != .file }.map(\.rawValue))])
}
@Test func anAddedFilesFormCarriesEveryMemberItsRequestStates() async throws {
  expectEveryMemberStated(of: wordsSayingWhatMadeThem)
  let form = try await formSent(adding: wordsSayingWhatMadeThem)
  #expect(
    form.map(\.member).sorted() == RepresentationUploadField.allCases.map(\.rawValue).sorted())
}
@Test func anUploadSendsItsFurtherFilesInOrderWithWhatDescribesThem() async throws {
  let form = try await formSent(of: sample(from: sampleUpload.file, with: [drawing, words]))
  // Every text goes before the files, and the resource's display before the others.
  #expect(
    form.suffix(3) == [
      SentPart(
        head: """
          Content-Disposition: form-data; name="file"; filename="Sample"\r
          Content-Type: text/plain
          """, bytes: sampleBytes),
      SentPart(
        head: """
          Content-Disposition: form-data; name="representation"; filename="sketch.drawing"\r
          Content-Type: application/vnd.apple.drawing
          """, bytes: drawingBytes),
      SentPart(
        head: """
          Content-Disposition: form-data; name="representation"; filename="sketch.txt"\r
          Content-Type: text/plain
          """, bytes: wordsBytes),
    ])
  #expect(
    try readJSON(
      JSONValue.self, from: #require(text(of: "representationFields", in: form)))
      == .array([
        .object([
          "format": .string("application/vnd.apple.drawing"), "rel": .string("source"),
          "storageUri": .string("file://uploads/sketch.drawing"),
        ]),
        .object([
          "format": .string("text/plain"), "rel": .string("other"),
          "storageUri": .string("file://sketch.txt"), "language": .string("es"),
        ]),
      ]))
}
/// What a gateway is sent of `request`, added to `res-1`.
private func formSent(adding request: PutRepresentationRequest) async throws -> [SentPart] {
  let (_, arrivals) = try await uploading([added]) { transport in
    try await transport.putRepresentation(
      resource: ResourceId("res-1"), request: request
    ).completed()
  }
  return try parts(of: #require(arrivals.first).body)
}
@Test func aFileIsNamedByWhatFollowsTheLastSlashOfWhereItGoesAndWritesNoHeaderOfItsOwn()
  async throws
{
  let named = [
    ("file://uploads/a \"b\".txt", "a %22b%22.txt"),
    ("file://uploads/a\rX-Added: 1", "a%0DX-Added: 1"),
    ("file://uploads/a\nX-Added: 1", "a%0AX-Added: 1"),
    ("file://uploads/a\r\nX-Added: 1", "a%0D%0AX-Added: 1"),
    ("file://uploads/a\\b.txt", "a\\b.txt"),
    ("file://uploads/\u{e9} \u{3bb}.txt", "\u{e9} \u{3bb}.txt"),
    // The slash and the accent after it are one character, which is no slash.
    ("file://uploads/\u{301}a.txt", "\u{301}a.txt"),
    ("file://uploads/", ""), ("a.txt", "a.txt"),
  ]
  let files = named.map { storageUri, _ in
    PutRepresentationRequest(
      file: byteSourceOf(wordsBytes), format: "text/plain", rel: .other, storageUri: storageUri)
  }
  func headers(_ member: String) -> [String] {
    named.map { _, filename in
      "Content-Disposition: form-data; name=\"\(member)\"; filename=\"\(filename)\"\r\n"
        + "Content-Type: text/plain"
    }
  }
  let form = try await formSent(of: sample(from: sampleUpload.file, with: files))
  #expect(form.suffix(files.count).map(\.head) == headers("representation"))
  var alone: [String] = []
  for file in files { alone.append(try #require(try await formSent(adding: file).last).head) }
  #expect(alone == headers("file"))
}
@Test func anEmptyLanguageIsNoneOfAFileBesideTheDisplay() async throws {
  var unsaid = words
  unsaid.language = ""
  let form = try await formSent(of: sample(from: sampleUpload.file, with: [unsaid]))
  #expect(
    try readJSON(
      JSONValue.self, from: #require(text(of: "representationFields", in: form)))
      == .array([
        .object([
          "format": .string("text/plain"), "rel": .string("other"),
          "storageUri": .string("file://sketch.txt"),
        ])
      ]))
  let alone = try await formSent(adding: unsaid)
  #expect(alone.map(\.member) == ["format", "rel", "storageUri", "file"])
}
/// An anchored text's form states its type and its role, which no caller says, and what it was read
/// from. Its file is named by that role. An empty language is none, and what is not given is not sent.
@Test func anAnchoredTextIsSentAsTheTextOfWhatItWasReadFrom() async throws {
  let packed = Data(#"{"declined":"no-text-layer"}"#.utf8)
  let format = "application/vnd.xynolog.anchored-text+json"
  func formSent(_ request: PutAnchoredTextRequest) async throws -> [SentPart] {
    let (_, arrivals) = try await uploading([added]) { transport in
      try await transport.putAnchoredText(
        resource: ResourceId("res-1"), request: request
      ).completed()
    }
    let arrival = try #require(arrivals.first)
    #expect(arrival.path == "/resources/res-1/representations")
    return try parts(of: arrival.body)
  }
  func text(_ member: String, _ value: String) -> SentPart {
    SentPart(
      head: "Content-Disposition: form-data; name=\"\(member)\"", bytes: Data(value.utf8))
  }
  let stated = [
    text("format", format), text("rel", "anchored-text"), text("contentChecksum", "9f86d081"),
  ]
  let file = SentPart(
    head: "Content-Disposition: form-data; name=\"file\"; filename=\"anchored-text\"\r\n"
      + "Content-Type: \(format)", bytes: packed)
  var request = PutAnchoredTextRequest(
    file: byteSourceOf(packed), contentChecksum: "9f86d081", language: "")
  #expect(try await formSent(request) == stated + [file])
  request.replaces = "60303ae2"
  request.jobId = try JobId("job-1")
  request.attempt = JobAttempt(2)
  request.language = "es"
  request.instrument = [Instrument(name: "tesseract")]
  #expect(
    try await formSent(request) == stated + [
      text("replaces", "60303ae2"), text("jobId", "job-1"), text("attempt", "2"),
      text("language", "es"), text("instrument", #"[{"name":"tesseract"}]"#), file,
    ])
}
/// The files' lengths together, and then the whole body's, are more than a length holds.
@Test(arguments: [Int64.max, Int64.max - 1])
func anUploadStatingMoreBytesThanALengthHoldsFailsUnsent(ofItsDisplay length: Int64) async throws {
  let display = CountedSource()
  let further = CountedSource()
  let (failure, told, reported, arrivals) = try await failed(
    [created],
    sample(
      from: display.source([sampleBytes], then: .finishing, length: length),
      with: [
        PutRepresentationRequest(
          file: further.source([Data([1])], then: .finishing, length: 1), format: "text/plain",
          rel: .other, storageUri: "file://uploads/further.txt")
      ]))
  #expect(failure.reason == .error)
  #expect(failure.description == "The upload's files state more bytes than one body can hold")
  #expect(told == ["\(failure)"])
  #expect(reported == [.started(UploadProgressStarted(totalBytes: nil))])
  #expect(arrivals.isEmpty)
  for source in [display, further] { #expect(source.openedAndReleased == (1, [1])) }
}
@Test(arguments: [true, false])
func anUploadWithNoFurtherFilesSendsNothingOfThem(statingNone: Bool) async throws {
  let form = try await formSent(
    of: sample(from: sampleUpload.file, with: statingNone ? [] : nil))
  #expect(form.map(\.member).sorted() == ["file", "format", "name", "storageUri"])
}
@Test(arguments: [true, false])
func anUploadOfSeveralFilesReportsOneCountAndTheirSizeOnlyWhenEachStatesIts(
  statingLength: Bool
) async throws {
  let display = CountedSource()
  let empty = CountedSource()
  let last = CountedSource()
  let request = sample(
    from: display.source([sampleBytes], then: .finishing, length: sampleLength),
    with: [
      PutRepresentationRequest(
        file: empty.source([], then: .finishing, length: 0), format: "text/plain", rel: .preview,
        storageUri: "file://uploads/empty.txt"),
      PutRepresentationRequest(
        file: last.source(
          [drawingBytes, wordsBytes], then: .finishing,
          length: statingLength ? Int64(drawingBytes.count + wordsBytes.count) : nil),
        format: "text/plain", rel: .other, storageUri: "file://uploads/last.txt"),
    ])
  // Sent twice, it never reports less than it did.
  let (arrivals, reported) = try await sent([.unanswered, created], request)
  let size = sampleBytes.count + drawingBytes.count + wordsBytes.count
  try expectReported(reported, size: size, total: statingLength ? size : nil)
  #expect(arrivals.count == 2)
  #expect(arrivals.first == arrivals.last)
  let arrival = try #require(arrivals.last)
  #expect(arrival.length == (statingLength ? String(arrival.body.count) : nil))
  #expect(
    try parts(of: arrival.body).suffix(3).map(\.bytes)
      == [sampleBytes, Data(), drawingBytes + wordsBytes])
  for source in [display, empty, last] { #expect(source.openedAndReleased == (2, [1, 2])) }
}
@Test func aFormatThatWouldBreakItsPartsHeaderIsRefusedUnsent() async throws {
  for format in ["text/plain\r\nX-Added: 1", "text/plain\nX-Added: 1", "text/plain\rX-Added: 1"] {
    var further = words
    further.format = format
    let (failure, _, _, arrivals) = try await failed(
      [created], sample(from: sampleUpload.file, with: [further]))
    #expect(failure.description == "Invalid multipart content type")
    #expect(arrivals.isEmpty)
  }
}
@Test func anUploadsOriginIsSentAsItsJSONTextAndNoneWhenItStatesNone() async throws {
  let origin = ResourceOrigin(address: "https://example.org/sample?page=1", learned: .given)
  var request = sampleUpload
  request.originatedFrom = origin
  let form = try await formSent(of: request)
  let written = try #require(text(of: "originatedFrom", in: form))
  #expect(
    try readJSON(JSONValue.self, from: written)
      == .object(["address": .string(origin.address), "learned": .string("given")]))
  let without = try await formSent(of: sampleUpload)
  #expect(text(of: "originatedFrom", in: without) == nil)
}
// Each file's instrument is its own: the display's in the form's field, a further file's in what
// describes that file, and an added file's in its own form. An empty one, which the gateway refuses
// in its own words, is sent as it is given.
@Test(arguments: [modelAndApp, []])
func anUploadSendsEachFilesInstrumentAsItsJSONText(instrument: [Xynolog.Instrument]) async throws {
  let stated = try encoded(instrument)
  var made = drawing
  made.instrument = instrument
  var request = sample(from: sampleUpload.file, with: [words, made])
  request.instrument = instrument
  let form = try await formSent(of: request)
  #expect(try readJSON(JSONValue.self, from: #require(text(of: "instrument", in: form))) == stated)
  let described = try readJSON(
    [RepresentationFields].self, from: #require(text(of: "representationFields", in: form)))
  #expect(described.count == 2)
  #expect(described.first?.instrument == nil)
  let further = try #require(described.last?.instrument)
  #expect(try readJSON(JSONValue.self, from: Data(further.utf8)) == stated)
  let alone = try await formSent(adding: made)
  #expect(try readJSON(JSONValue.self, from: #require(text(of: "instrument", in: alone))) == stated)
}
// JSON holds no text for a NaN or an infinity, so an upload whose instrument is set to one, the
// display's, a further file's or an added file's, fails before the gateway is sent anything.
@Test func anInstrumentSetToANumberWithNoFiniteValueIsRefusedUnsent() async throws {
  for nonFinite in [Double.nan, .infinity, -.infinity] {
    let instrument = [Instrument(name: "gemma3:27b", settings: ["temperature": .number(nonFinite)])]
    var display = sampleUpload
    display.instrument = instrument
    var further = words
    further.instrument = instrument
    let uploads = [display, sample(from: sampleUpload.file, with: [further])]
    let (_, arrivals) = try await uploading([created]) { [further] transport in
      for upload in uploads {
        await #expect(throws: EncodingError.self, "\(nonFinite)") {
          try await transport.putBinary(upload).completed()
        }
      }
      await #expect(throws: EncodingError.self, "\(nonFinite)") {
        try await transport.putRepresentation(
          resource: ResourceId("res-1"), request: further
        ).completed()
      }
    }
    #expect(arrivals.isEmpty)
  }
}
/// What the gateway answers an upload that added a representation, and that representation.
private let added = UploadReply.answer(
  202,
  #"{"representation":{"mediaType":"text/plain","storageUri":"file://sketch.txt","byteSize":12,"checksum":"9f86d081","language":"es","rel":"other"}}"#
)
private let addedRepresentation = Representation(
  mediaType: "text/plain", storageUri: "file://sketch.txt", byteSize: 12, checksum: "9f86d081",
  language: "es", rel: .other)
/// `words` added to `res-1` through a client whose gateway gives `replies` in turn, which renews a
/// refused token as `renewed`: what it reported and answered, and what arrived.
private func addingWords(_ replies: [UploadReply]) async throws -> (
  reported: [UploadProgress], answer: AddRepresentationResponse, arrivals: [UploadArrival]
) {
  let ((reported, answer), arrivals) = try await uploading(
    replies, renewedAs: "renewed"
  ) { transport in
    let client = try await XynologClient(transport: transport, timing: ClientTiming())
    defer { client.dispose() }
    let upload = try client.yield.representation(resourceId: ResourceId("res-1"), data: words)
    var reported: [UploadProgress] = []
    for try await report in upload { reported.append(report) }
    return (reported, try await upload.completed())
  }
  return (reported, answer, arrivals)
}
@Test func anAddedFileReportsItsProgressThenItsResourceAndAnswersItsRepresentation() async throws {
  let (reported, answer, arrivals) = try await addingWords([added])
  let size = wordsBytes.count
  #expect(
    reported == [
      .started(UploadProgressStarted(totalBytes: size)),
      .progress(UploadProgressProgress(bytesUploaded: size, totalBytes: size)),
      .finished(UploadProgressFinished(resourceId: try ResourceId("res-1"))),
    ])
  #expect(answer == AddRepresentationResponse(representation: addedRepresentation))
  let arrival = try #require(arrivals.first)
  #expect(arrivals.count == 1)
  #expect(arrival.path == "/resources/res-1/representations")
  #expect(arrival.length == String(arrival.body.count))
  func text(_ member: String, _ value: String) -> SentPart {
    SentPart(
      head: "Content-Disposition: form-data; name=\"\(member)\"", bytes: Data(value.utf8))
  }
  #expect(
    try parts(of: arrival.body) == [
      text("format", "text/plain"), text("rel", "other"), text("storageUri", "file://sketch.txt"),
      text("language", "es"),
      SentPart(
        head: """
          Content-Disposition: form-data; name="file"; filename="sketch.txt"\r
          Content-Type: text/plain
          """, bytes: wordsBytes),
    ])
}
@Test func anAddedFileIsSentOnceMoreWithItsKeyAndWithARenewedCredential() async throws {
  let refused = UploadReply.answer(401, #"{"error":"Unauthorized"}"#)
  let (reported, answer, arrivals) = try await addingWords([.unanswered, refused, added])
  #expect(answer.representation == addedRepresentation)
  guard case .finished? = reported.last else {
    throw ShapeFailure.shape("An upload reports its end last")
  }
  #expect(arrivals.map(\.authorization) == ["Bearer token", "Bearer token", "Bearer renewed"])
  #expect(arrivals.first?.key != nil)
  #expect(Set(arrivals.map(\.key)).count == 1)
  #expect(Set(arrivals.map(\.body)).count == 1)
}
@Test func anAddedFileRefusedIsNotSentAgainAndTellsItsFailureOnce() async throws {
  let ((failure, told), arrivals) = try await uploading(
    [.answer(409, #"{"error":"Another file is there"}"#)]
  ) { transport in
    let heard = Heard(listeningTo: transport)
    do {
      _ = try await transport.putRepresentation(
        resource: ResourceId("res-1"), request: words
      ).completed()
    } catch let failure as TransportError {
      return (failure, heard.all)
    }
    throw ShapeFailure.shape("A refused file was added")
  }
  #expect(failure.status == 409)
  #expect(told == ["\(failure)"])
  #expect(arrivals.count == 1)
}
/// How the upload `begin` begins ended, its gateway giving `replies` in turn and a refused token
/// renewed as `renewed`, with what its transport told its listener and what arrived.
private func ended(
  _ replies: [UploadReply], renewedAs renewed: String? = nil,
  _ begin: @escaping @Sendable (HttpTransport) throws -> Upload<CreateResourceResponse>
) async throws -> (
  answer: Result<CreateResourceResponse, TransportError>, told: [String], arrivals: [UploadArrival]
) {
  typealias Ended = (Result<CreateResourceResponse, TransportError>, [String])
  let ((answer, told), arrivals) = try await uploading(replies, renewedAs: renewed) {
    transport -> Ended in
    let heard = Heard(listeningTo: transport)
    do {
      return (.success(try await begin(transport).completed()), heard.all)
    } catch let failure as TransportError {
      return (.failure(failure), heard.all)
    }
  }
  return (answer, told, arrivals)
}
/// A part of a form that is a text.
private func textPart(_ member: String, _ value: String) -> SentPart {
  SentPart(head: "Content-Disposition: form-data; name=\"\(member)\"", bytes: Data(value.utf8))
}
private let saidBytes = Data("It begins in the hills.".utf8)
/// An answer in a conversation, stating every member a message has.
private func answerSaid() throws -> PutMessageRequest {
  PutMessageRequest(
    name: "In the \"hills\"", file: byteSourceOf(saidBytes), format: "text/markdown",
    priorTurnId: try TurnId("t-1"), runId: try RunId("run-1"), instrument: modelAndApp)
}
private func putAnswer(_ transport: HttpTransport) throws -> Upload<CreateResourceResponse> {
  try transport.putMessage(
    conversation: ConversationId("c-1"), turn: TurnId("t-2"), request: answerSaid())
}
private let givenBytes = Data("Answer in one sentence.".utf8)
private func putInstructions(_ transport: HttpTransport) -> Upload<CreateResourceResponse> {
  transport.putGivenText(
    PutGivenTextRequest(madeAs: .instructions, file: byteSourceOf(givenBytes)))
}
private let unavailable = UploadReply.answer(503, #"{"error":"The gateway is starting"}"#)
private let tokenRefused = UploadReply.answer(401, #"{"error":"Unauthorized"}"#)

@Test func aMessageIsPutToItsTurnsOwnPathWithEveryMemberItStates() async throws {
  expectEveryMemberStated(of: try answerSaid())
  let (answer, told, arrivals) = try await ended([created], putAnswer)
  #expect(try answer.get().resourceId.value == "uploaded")
  #expect(told.isEmpty)
  let arrival = try #require(arrivals.first)
  #expect(arrivals.count == 1)
  #expect(arrival.method == "PUT")
  #expect(arrival.path == "/conversations/c-1/turns/t-2")
  #expect(arrival.key == nil)
  let form = try parts(of: arrival.body)
  #expect(form.map(\.member).sorted() == MessageUploadField.allCases.map(\.rawValue).sorted())
  // Every text goes before the file.
  #expect(
    form.dropLast(2) == [
      textPart("name", "In the \"hills\""), textPart("format", "text/markdown"),
      textPart("priorTurnId", "t-1"), textPart("runId", "run-1"),
    ])
  let instrument = try #require(text(of: "instrument", in: form))
  #expect(try readJSON(JSONValue.self, from: instrument) == encoded(modelAndApp))
  #expect(
    form.last
      == SentPart(
        head: """
          Content-Disposition: form-data; name="file"; filename="In the %22hills%22"\r
          Content-Type: text/markdown
          """, bytes: saidBytes))
}
@Test func aMessageThatStatesNoMoreThanItMustSendsNothingOfTheRest() async throws {
  let (_, _, arrivals) = try await ended([created]) { transport in
    try transport.putMessage(
      conversation: ConversationId("c-1"), turn: TurnId("t-1"),
      request: PutMessageRequest(
        name: "Where does it begin?", file: byteSourceOf(saidBytes), format: "text/plain"))
  }
  #expect(
    try parts(of: #require(arrivals.first).body).map(\.member) == ["name", "format", "file"])
}
@Test func aGivenTextIsPostedAsItsWordWithAFileOfThatNameAndItsMediaType() async throws {
  let formats: [GivenTextKind: String] = [
    .instructions: "text/plain", .toolDefinitions: "application/json",
  ]
  #expect(Set(formats.keys) == Set(GivenTextKind.allCases))
  for (madeAs, format) in formats {
    let (answer, told, arrivals) = try await ended([created]) { transport in
      transport.putGivenText(PutGivenTextRequest(madeAs: madeAs, file: byteSourceOf(givenBytes)))
    }
    #expect(try answer.get().resourceId.value == "uploaded")
    #expect(told.isEmpty)
    let arrival = try #require(arrivals.first)
    #expect(arrivals.count == 1)
    #expect(arrival.method == "POST")
    #expect(arrival.path == "/given-texts")
    #expect(arrival.key == nil)
    let form = try parts(of: arrival.body)
    #expect(form.map(\.member) == GivenTextUploadField.allCases.map(\.rawValue))
    #expect(
      form == [
        textPart("madeAs", madeAs.rawValue),
        SentPart(
          head: """
            Content-Disposition: form-data; name="file"; filename="\(madeAs.rawValue)"\r
            Content-Type: \(format)
            """, bytes: givenBytes),
      ])
  }
}
// A message's path names its turn, so it is the same turn however often it is sent.
@Test func aMessageIsSentOnceMoreWithNoKeyAfterNoAnswerAndAfterAStatusThatPromisesRecovery()
  async throws
{
  for first in [UploadReply.unanswered, unavailable] {
    let (answer, told, arrivals) = try await ended([first, created], putAnswer)
    #expect(try answer.get().resourceId.value == "uploaded")
    #expect(told.isEmpty)
    #expect(arrivals.count == 2)
    #expect(arrivals.first == arrivals.last)
    #expect(arrivals.first?.key == nil)
  }
}
@Test func aMessageIsSentAgainAsItWasWithARenewedCredential() async throws {
  let (answer, told, arrivals) = try await ended(
    [tokenRefused, created], renewedAs: "renewed", putAnswer)
  #expect(try answer.get().resourceId.value == "uploaded")
  #expect(told.isEmpty)
  #expect(arrivals.map(\.authorization) == ["Bearer token", "Bearer renewed"])
  #expect(arrivals.map(\.key) == [nil, nil])
  #expect(arrivals.map(\.path) == Array(repeating: "/conversations/c-1/turns/t-2", count: 2))
  #expect(Set(arrivals.map(\.body)).count == 1)
}
// A given text is a POST with no key, so a second sending could be a second act: it has one, on a
// fresh connection and on one AsyncHTTPClient pooled, where a library beneath might send it again.
@Test func aGivenTextIsNotSentAgainAfterNoAnswerNorAfterAStatusThatPromisesRecovery()
  async throws
{
  for (first, reason, status) in [
    (UploadReply.unanswered, TransportErrorCode.unavailable, Int?.none),
    (unavailable, .unavailable, 503),
  ] {
    let (answer, told, arrivals) = try await ended([first, created], putInstructions)
    guard case .failure(let failure) = answer else {
      Issue.record("A given text refused or unanswered was sent again")
      continue
    }
    #expect(failure.reason == reason)
    #expect(failure.status == status)
    #expect(told == ["\(failure)"])
    #expect(arrivals.count == 1)
  }
  let (_, arrivals) = try await uploading([created, .unanswered, created]) { transport in
    _ = try await putInstructions(transport).completed()
    await #expect(throws: TransportError.self) {
      try await putInstructions(transport).completed()
    }
  }
  #expect(arrivals.count == 2)
}
@Test func aGivenTextIsSentAgainAsItWasWithARenewedCredential() async throws {
  let (answer, told, arrivals) = try await ended(
    [tokenRefused, created], renewedAs: "renewed", putInstructions)
  #expect(try answer.get().resourceId.value == "uploaded")
  #expect(told.isEmpty)
  #expect(arrivals.map(\.authorization) == ["Bearer token", "Bearer renewed"])
  #expect(arrivals.map(\.key) == [nil, nil])
  #expect(Set(arrivals.map(\.body)).count == 1)
}
@Test func aConversationAndARunOfOneAreWhatTheGatewayAnswersAndOneNotThereIsNotFound() async throws
{
  let id = try ConversationId("c-1")
  let missing = try ConversationId("c-2")
  let run = try RunId("run-1")
  let conversation = try conversationFixture(id)
  let detail = try conversationRunFixture(run, of: id)
  let answers = [
    "/conversations/c-1": try wirePayload(conversation),
    "/conversations/c-1/runs/run-1": try wirePayload(detail),
  ]
  try await httpServer(
    { path, _, _ in answers[path].map { (200, $0) } ?? (404, ["error": .string("Not found")]) },
    run: { base, http in
      let transport = HttpTransport(
        baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
      defer { transport.dispose() }
      let heard = Heard(listeningTo: transport)
      #expect(try await transport.getConversation(id) == conversation)
      #expect(try await transport.getConversationRun(conversation: id, run: run) == detail)
      #expect(heard.all.isEmpty)
      let reads: [@Sendable () async throws -> Void] = [
        { _ = try await transport.getConversation(missing) },
        { _ = try await transport.getConversationRun(conversation: missing, run: run) },
      ]
      var failures: [String] = []
      for read in reads {
        do {
          try await read()
          Issue.record("A read of what is not there succeeded")
        } catch let failure as TransportError {
          #expect(failure.reason == .notFound)
          #expect(failure.status == 404)
          failures.append("\(failure)")
        }
      }
      #expect(heard.all == failures)
    })
}
@Test func aReadNamesARepresentationByItsChecksumAndTheDisplayByNone() async throws {
  let asked = Mutex<[String]>([])
  try await httpServer(
    { path, _, _ in
      asked.withLock { $0.append(path) }
      return (200, ["read": .bool(true)])
    },
    run: { base, http in
      let transport = HttpTransport(
        baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
      let client = try await XynologClient(transport: transport, timing: ClientTiming())
      defer { client.dispose() }
      let resource = try ResourceId("res-1")
      for checksum in ["9f86d081", "a b&c=+/é", nil] {
        _ = try await client.browse.resourceRepresentation(resource, checksum: checksum)
        let streamed = try await client.browse.resourceRepresentationStream(
          resource, checksum: checksum)
        for try await _ in streamed.stream {}
      }
      _ = try await client.browse.resourceContent(resource)
    })
  let named = "/resources/res-1?checksum=9f86d081"
  let encoded = "/resources/res-1?checksum=a%20b%26c%3D%2B%2F%C3%A9"
  let display = "/resources/res-1"
  #expect(
    asked.withLock { $0 } == [named, named, encoded, encoded, display, display, display])
}
@Test func anAddressIsMadeOfTheTokenMintedForItsFileAndOpensItWithNoOtherCredential() async throws {
  let script = UploadScript([
    .answer(200, #"{"token":"a&b=c+d","expiresInSeconds":90}"#),
    .answer(200, #"{"token":"the-next","expiresInSeconds":45}"#), .answer(200, "the picture"),
  ])
  let checksum = "sha256:9f86 d081"
  let file = "/api/resources/res-1?checksum=sha256%3A9f86%20d081"
  try await server(.uploads(script)) { base, http in
    let transport = HttpTransport(
      baseUrl: base + "/", httpClient: http, token: "token", channels: [], timing: TransportTiming()
    )
    defer { transport.dispose() }
    try await withinTestDeadline {
      let resource = try ResourceId("res-1")
      let first = try await transport.getMediaUrl(resource, checksum: checksum)
      #expect(first == MediaUrl(url: base + file + "&token=a%26b%3Dc%2Bd", expiresInSeconds: 90))
      let second = try await transport.getMediaUrl(resource, checksum: checksum)
      #expect(second == MediaUrl(url: base + file + "&token=the-next", expiresInSeconds: 45))
      let opened = try await http.execute(
        HTTPClientRequest(url: first.url), deadline: .distantFuture)
      let bytes = try await opened.body.collect(upTo: 1024)
      #expect(String(buffer: bytes) == "the picture")
    }
  }
  let arrivals = script.arrivals.value
  #expect(arrivals.map(\.method) == ["POST", "POST", "GET"])
  #expect(
    arrivals.map(\.path)
      == ["/api/tokens/media", "/api/tokens/media", file + "&token=a%26b%3Dc%2Bd"])
  #expect(arrivals.map(\.authorization) == ["Bearer token", "Bearer token", nil])
  for minting in arrivals.prefix(2) {
    #expect(
      try readJSON(JSONValue.self, from: minting.body)
        == .object(["resourceId": .string("res-1"), "checksum": .string(checksum)]))
  }
}
@Test(arguments: [true, false])
func anEmptySourceReportsItsStartThenNoBytesSent(statingLength: Bool) async throws {
  let empty = byteSourceOf(Data())
  guard case .produced(let open, _) = empty else {
    throw ShapeFailure.shape("Bytes held whole are a produced source")
  }
  let (_, reported) = try await sent(
    [created], sample(from: statingLength ? empty : .produced(open: open, length: nil)))
  let total = statingLength ? 0 : nil
  #expect(
    reported == [
      .started(UploadProgressStarted(totalBytes: total)),
      .progress(UploadProgressProgress(bytesUploaded: 0, totalBytes: total)),
      .finished(UploadProgressFinished(resourceId: try ResourceId("uploaded"))),
    ])
}
enum BrokenSource: Sendable, CaseIterable {
  case failingMidRead, givingFewerBytesThanItStates, givingMoreBytesThanItStates
}
@Test(arguments: BrokenSource.allCases, [true, false])
func aSourceThatFailsEndsItsUploadUnsentAgainAndReleasesWhatItOpened(
  _ broken: BrokenSource, ofAFurtherFile: Bool
) async throws {
  let counted = CountedSource()
  let whole = CountedSource()
  let source =
    switch broken {
    case .failingMidRead: counted.source([sampleBytes], then: .failing, length: sampleLength * 2)
    case .givingFewerBytesThanItStates:
      counted.source([sampleBytes], then: .finishing, length: sampleLength + 1)
    case .givingMoreBytesThanItStates:
      counted.source([sampleBytes], then: .finishing, length: sampleLength - 1)
    }
  let sound = whole.source([wordsBytes], then: .finishing, length: Int64(wordsBytes.count))
  let (failure, told, _, arrivals) = try await failed(
    [created],
    sample(
      from: ofAFurtherFile ? sound : source,
      with: [
        PutRepresentationRequest(
          file: ofAFurtherFile ? source : sound, format: "text/plain", rel: .other,
          storageUri: "file://uploads/further.txt")
      ]))
  #expect(failure.reason == .error)
  #expect(failure.description.hasPrefix("The upload's source failed: "))
  #expect((failure.cause as? SourceBroke) == (broken == .failingMidRead ? SourceBroke() : nil))
  #expect(told == ["\(failure)"])
  #expect(arrivals.isEmpty)
  #expect(counted.openedAndReleased == (1, [1]))
  #expect(whole.openedAndReleased == (1, [1]))
}
@Test func anUploadTheNetworkFailsTwiceIsUnavailableAndReleasesEachOpening() async throws {
  let counted = CountedSource()
  let (failure, told, _, arrivals) = try await failed(
    [.unanswered, .unanswered],
    sample(from: counted.source([sampleBytes], then: .finishing, length: sampleLength)))
  #expect(failure.reason == .unavailable)
  #expect(told == ["\(failure)"])
  #expect(arrivals.count == 2)
  #expect(counted.openedAndReleased == (2, [1, 2]))
}
@Test func anUploadCancelledMidBodyReleasesWhatItOpened() async throws {
  let counted = CountedSource()
  let script = UploadScript([])
  try await server(.uploads(script)) { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
    defer { transport.dispose() }
    let upload = transport.putBinary(
      PutBinaryRequest(
        name: sampleUpload.name, file: counted.source([sampleBytes], then: .waiting, length: nil),
        format: sampleUpload.format, storageUri: sampleUpload.storageUri))
    try await withinTestDeadline {
      for try await report in upload {
        if case .progress(let progress) = report, progress.bytesUploaded > 0 { return }
      }
    }
    upload.dispose()
    do {
      _ = try await withinTestDeadline { try await upload.completed() }
      Issue.record("A cancelled upload succeeded")
    } catch is CancellationError {}
  }
  #expect(script.arrivals.value.isEmpty)
  #expect(counted.openedAndReleased == (1, [1]))
}
@Test func anUploadCancelledWhileItsConnectionIsStalledReleasesItsOpening() async throws {
  let counted = CountedSource()
  let stalling = Stalling()
  try await server(.stalling(stalling)) { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
    defer { transport.dispose() }
    let upload = transport.putBinary(
      PutBinaryRequest(
        name: sampleUpload.name,
        file: counted.source(
          stride(from: 0, to: heldBackBytes.count, by: 64 * 1024).map { start in
            heldBackBytes[start..<min(start + 64 * 1024, heldBackBytes.count)]
          }, then: .finishing, length: Int64(heldBackBytes.count)),
        format: sampleUpload.format, storageUri: sampleUpload.storageUri))
    let completing = Task { try await upload.completed() }
    try await withinTestDeadline {
      for await count in stalling.stalled where count == 1 { return }
    }
    // Stalled, the sending holds its opening.
    #expect(counted.openedAndReleased == (1, []))
    completing.cancel()
    do {
      _ = try await withinTestDeadline { try await completing.value }
      Issue.record("A cancelled upload succeeded")
    } catch is CancellationError {}
    // The gateway still holds the connection: the upload, not the connection, released it.
    #expect(counted.openedAndReleased == (1, [1]))
  }
}
@Test func aRequestOutsideATransportWaitsItsCallersDeadline() async throws {
  try await server(.answering(.noHeaders)) { base, http in
    let clock = TestClock()
    let asking = Task {
      try await whoAmI(
        baseUrl: base, token: "token", httpClient: http,
        timing: TransportTiming(httpRequestTimeoutMs: 40), clock: clock)
    }
    try await sleeping(clock, until: clock.now.advanced(by: .milliseconds(40)))
    clock.advance(by: .milliseconds(40))
    do {
      _ = try await withinTestDeadline { try await asking.value }
      Issue.record("An unanswered request succeeded")
    } catch let failure as TransportError { #expect(failure.reason == .unavailable) }
  }
}
/// A file of `bytes`, removed once `run` is done with it.
private func heldFile<Value>(_ bytes: Data, _ run: (URL) async throws -> Value) async throws
  -> Value
{
  let url = FileManager.default.temporaryDirectory.appendingPathComponent(
    "xynolog-held-" + UUID().uuidString)
  try bytes.write(to: url)
  defer { try? FileManager.default.removeItem(at: url) }
  return try await run(url)
}
/// How many of this process's open files are the file at `url`.
private func openings(of url: URL) throws -> Int {
  guard let resolved = realpath(url.path, nil) else { throw ShapeFailure.shape("\(url) is gone") }
  let path = String(cString: resolved)
  free(resolved)
  #if os(Linux)
    return try FileManager.default.contentsOfDirectory(atPath: "/proc/self/fd").filter {
      (try? FileManager.default.destinationOfSymbolicLink(atPath: "/proc/self/fd/" + $0)) == path
    }.count
  #else
    return try FileManager.default.contentsOfDirectory(atPath: "/dev/fd").filter { name in
      guard let fd = Int32(name) else { return false }
      var buffer = [CChar](repeating: 0, count: Int(MAXPATHLEN))
      guard fcntl(fd, F_GETPATH, &buffer) != -1 else { return false }
      let named = buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }
      return String(decoding: named, as: UTF8.self) == path
    }.count
  #endif
}
@Test func aHeldFileUploadsWithItsSizeAndIsReadFromItsFirstByteWhenSentOnceMore() async throws {
  try await heldFile(sampleBytes) { url in
    let (arrivals, reported) = try await sent([.unanswered, created], sample(from: .held(url)))
    #expect(arrivals.count == 2)
    #expect(arrivals.first == arrivals.last)
    let arrival = try #require(arrivals.last)
    #expect(arrival.body.range(of: sampleBytes) != nil)
    #expect(arrival.length == String(arrival.body.count))
    try expectReported(reported, size: sampleBytes.count, total: sampleBytes.count)
    // What each sending opened, it closed.
    #expect(try openings(of: url) == 0)
  }
}
@Test func aHeldFileResizedBeforeItIsSentAgainFailsItsUploadUnsentAgain() async throws {
  let resized = sampleBytes + Data(", and longer for it".utf8)
  try await heldFile(sampleBytes) { url in
    let script = UploadScript([
      .unansweredOnceDone { try? resized.write(to: url) },
      .answer(202, #"{"resourceId":"uploaded"}"#),
    ])
    let (reported, outcome, told) = try await server(.uploads(script)) { base, http in
      let transport = HttpTransport(
        baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
      defer { transport.dispose() }
      let heard = Heard(listeningTo: transport)
      return try await withinTestDeadline {
        let upload = transport.putBinary(
          PutBinaryRequest(
            name: sampleUpload.name, file: .held(url), format: sampleUpload.format,
            storageUri: sampleUpload.storageUri))
        var reported: [UploadProgress] = []
        for try await report in upload { reported.append(report) }
        let outcome: Result<CreateResourceResponse, any Error>
        do {
          outcome = .success(try await upload.completed())
        } catch {
          outcome = .failure(error)
        }
        return (reported, outcome, heard.all)
      }
    }
    #expect(try Data(contentsOf: url) == resized)
    guard case .failure(let failure as TransportError) = outcome else {
      throw ShapeFailure.shape("A held file resized before it was sent again was sent")
    }
    #expect(failure.reason == .error)
    let stating = "is \(resized.count) bytes, not the \(sampleBytes.count) it states"
    #expect(failure.description.contains(stating))
    #expect(failure.cause == nil)
    #expect(told == ["\(failure)"])
    // The first sending alone arrived: the resized file was not sent.
    #expect(script.arrivals.value.count == 1)
    // One upload has one length: the size the file had when it began, which every report states.
    guard case .started(let started)? = reported.first else {
      throw ShapeFailure.shape("An upload reports its start first")
    }
    #expect(started.totalBytes == sampleBytes.count)
    for report in reported.dropFirst() {
      guard case .progress(let progress) = report else {
        throw ShapeFailure.shape("A failed upload reports only progress after its start")
      }
      #expect(progress.totalBytes == sampleBytes.count)
    }
    #expect(try openings(of: url) == 0)
  }
}
enum UnreadableFile: Sendable, CaseIterable { case missing, aDirectory, notAFileURL }
@Test(arguments: UnreadableFile.allCases)
func aHeldFileThatCannotBeReadEndsItsUploadUnsentAgain(_ file: UnreadableFile) async throws {
  let directory = FileManager.default.temporaryDirectory
  let url =
    switch file {
    case .missing: directory.appendingPathComponent("xynolog-missing-" + UUID().uuidString)
    case .aDirectory: directory
    case .notAFileURL: try #require(URL(string: "https://example.org/sample.txt"))
    }
  let (failure, told, _, arrivals) = try await failed([created], sample(from: .held(url)))
  #expect(failure.reason == .error)
  #expect(failure.description.hasPrefix("The upload's source failed: "))
  // A directory opens, and is no regular file: nothing the file system raised is its cause.
  #expect((failure.cause == nil) == (file != .missing))
  #expect(told == ["\(failure)"])
  #expect(arrivals.isEmpty)
}
@Test(arguments: [UnreadableFile.missing, .aDirectory])
func aHeldFileThatCannotBeOpenedBeginsStatingNoSizeAndFailsUnsent(_ file: UnreadableFile)
  async throws
{
  let directory = FileManager.default.temporaryDirectory
  let url =
    file == .missing
    ? directory.appendingPathComponent("xynolog-missing-" + UUID().uuidString) : directory
  let script = UploadScript([.answer(202, #"{"resourceId":"uploaded"}"#)])
  let (reported, outcome) = try await server(.uploads(script)) { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
    defer { transport.dispose() }
    return try await withinTestDeadline {
      let upload = transport.putBinary(
        PutBinaryRequest(
          name: sampleUpload.name, file: .held(url), format: sampleUpload.format,
          storageUri: sampleUpload.storageUri))
      var reported: [UploadProgress] = []
      for try await report in upload { reported.append(report) }
      let outcome: Result<CreateResourceResponse, any Error>
      do {
        outcome = .success(try await upload.completed())
      } catch {
        outcome = .failure(error)
      }
      return (reported, outcome)
    }
  }
  guard case .failure(let failure as TransportError) = outcome else {
    throw ShapeFailure.shape("A held file that cannot be opened was sent")
  }
  #expect(failure.reason == .error)
  if file == .aDirectory {
    #expect(
      failure.description.hasSuffix("\(url.path) could not be opened: it is not a regular file"))
  }
  guard reported.count == 1, case .started(let started) = reported[0] else {
    throw ShapeFailure.shape("A held file that cannot be opened reports only its start")
  }
  #expect(started.totalBytes == nil)
  #expect(script.arrivals.value.isEmpty)
}
@Test func aFurtherFileThatCannotBeOpenedFailsItsUploadUnsentAndReleasesTheOthers() async throws {
  let counted = CountedSource()
  let missing = FileManager.default.temporaryDirectory.appendingPathComponent(
    "xynolog-missing-" + UUID().uuidString)
  let (failure, told, reported, arrivals) = try await failed(
    [created],
    sample(
      from: counted.source([sampleBytes], then: .finishing, length: sampleLength),
      with: [
        PutRepresentationRequest(
          file: .held(missing), format: "text/plain", rel: .source,
          storageUri: "file://uploads/missing.txt")
      ]))
  #expect(failure.reason == .error)
  #expect(told == ["\(failure)"])
  #expect(reported == [.started(UploadProgressStarted(totalBytes: nil))])
  #expect(arrivals.isEmpty)
  #expect(counted.openedAndReleased == (1, [1]))
}
/// Larger than what lies between a sender and a gateway that reads nothing of it.
private let heldBackBytes = Data(repeating: 7, count: 32 * 1024 * 1024)
/// An upload of a held file of `heldBackBytes` to a gateway that reads none of it until `act` has
/// been done once the first of its bytes was sent: how it ended.
private func heldBackUpload(
  _ act: @escaping @Sendable (URL, Upload<CreateResourceResponse>) throws -> Void
) async throws -> (outcome: Result<CreateResourceResponse, any Error>, openings: Int) {
  try await heldFile(heldBackBytes) { url in
    let held = HeldBack()
    let script = UploadScript([.answer(202, #"{"resourceId":"uploaded"}"#)])
    let outcome: Result<CreateResourceResponse, any Error> = try await server(
      .heldBack(script, held)
    ) { base, http in
      let transport = HttpTransport(
        baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
      defer { transport.dispose() }
      let upload = transport.putBinary(
        PutBinaryRequest(
          name: sampleUpload.name, file: .held(url), format: sampleUpload.format,
          storageUri: sampleUpload.storageUri))
      try await withinTestDeadline {
        for try await report in upload {
          if case .progress(let progress) = report, progress.bytesUploaded > 0 { break }
        }
        for await count in held.held where count == 1 { return }
      }
      // Mid-send, the sending holds the file open.
      #expect(try openings(of: url) == 1)
      try act(url, upload)
      held.release()
      do {
        return .success(try await withinTestDeadline { try await upload.completed() })
      } catch {
        return .failure(error)
      }
    }
    #expect(script.arrivals.value.isEmpty)
    return (outcome, try openings(of: url))
  }
}
@Test func aHeldFileWhoseSizeChangesMidSendFailsAsItsLengthAndIsClosed() async throws {
  let (outcome, openings) = try await heldBackUpload { url, _ in
    let writing = try FileHandle(forWritingTo: url)
    try writing.truncate(atOffset: 0)
    try writing.close()
  }
  #expect(openings == 0)
  guard case .failure(let failure as TransportError) = outcome else {
    throw ShapeFailure.shape("A held file whose size changed mid-send was not refused")
  }
  #expect(failure.reason == .error)
  #expect(failure.description.contains("bytes of the \(heldBackBytes.count) it states"))
  #expect(failure.cause == nil)
}
@Test func aHeldFileCancelledMidBodyIsClosed() async throws {
  let (outcome, openings) = try await heldBackUpload { _, upload in upload.dispose() }
  #expect(openings == 0)
  guard case .failure(let failure) = outcome, failure is CancellationError else {
    throw ShapeFailure.shape("A held file's upload cancelled mid-body did not end cancelled")
  }
}
@Test func anUploadAnsweredWithoutItsResourceFailsAndReportsNoneMade() async throws {
  let script = UploadScript([.answer(201, "{}")])
  let reported = try await server(.uploads(script)) { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
    defer { transport.dispose() }
    return try await withinTestDeadline {
      let upload = transport.putBinary(sampleUpload)
      var reported: [UploadProgress] = []
      for try await report in upload { reported.append(report) }
      do {
        _ = try await upload.completed()
        Issue.record("An upload answered without its resource succeeded")
      } catch let failure as TransportError { #expect(failure.reason == .error) }
      return reported
    }
  }
  #expect(!reported.isEmpty)
  for report in reported {
    if case .finished = report { Issue.record("An upload that failed reported a resource made") }
  }
}
@Test func anUploadAnswered503IsSentOnceMoreWithItsKeyAndBytes() async throws {
  try await uploadSentOnceMore(
    after: .answer(503, #"{"error":"Unavailable"}"#), statingLength: true)
}
@Test func anUploadThatGotNoAnswerIsSentOnceMoreWithItsKeyAndBytes() async throws {
  try await uploadSentOnceMore(after: .unanswered, statingLength: true)
}
/// `sdk/wire/upload-unsized-unanswered`.
@Test func anUploadWhoseSourceStatesNoLengthOpensItAgainWhenSentOnceMore() async throws {
  try await uploadSentOnceMore(after: .unanswered, statingLength: false)
}
/// `sdk/wire/upload-unsized-progress`.
@Test func anUploadWhoseSourceStatesNoLengthReportsNoSizeAndSendsEveryByte() async throws {
  let counted = CountedSource()
  let (arrivals, reported) = try await sent(
    [created], sample(from: counted.source([sampleBytes], then: .finishing, length: nil)))
  let arrival = try #require(arrivals.first)
  #expect(arrivals.count == 1)
  #expect(arrival.length == nil)
  #expect(arrival.body.range(of: sampleBytes) != nil)
  #expect(counted.openedAndReleased == (1, [1]))
  try expectReported(reported, size: sampleBytes.count, total: nil)
}
@Test(arguments: [400, 422])
func aRefusedUploadIsNotSentAgain(status: Int) async throws {
  let script = UploadScript([.answer(status, #"{"error":"Refused"}"#)])
  try await server(.uploads(script)) { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
    defer { transport.dispose() }
    do {
      _ = try await withinTestDeadline {
        try await transport.putBinary(sampleUpload).completed()
      }
      Issue.record("A refused upload succeeded")
    } catch let failure as TransportError { #expect(failure.status == status) }
  }
  #expect(script.arrivals.value.count == 1)
}
@Test func aCancelledUploadIsNotSentAgain() async throws {
  let script = UploadScript([])
  try await server(.uploads(script)) { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
    defer { transport.dispose() }
    let upload = transport.putBinary(sampleUpload)
    try await withinTestDeadline {
      for await arrivals in script.arrivals where arrivals.count == 1 { return }
    }
    upload.dispose()
    do {
      _ = try await withinTestDeadline { try await upload.completed() }
      Issue.record("A cancelled upload succeeded")
    } catch is CancellationError {}
  }
  #expect(script.arrivals.value.count == 1)
}

private actor RenewalGate {
  let started = Watched(0)
  private var continuation: CheckedContinuation<String?, Never>?
  func renew() async -> String? {
    started.set(started.value + 1)
    return await withCheckedContinuation { continuation = $0 }
  }
  func release() {
    continuation?.resume(returning: "new-token")
    continuation = nil
  }
}
@Test func cancellationLeavesASharedRenewalForOtherCallers() async throws {
  try await server(.answering(.noHeaders)) { base, http in
    let gate = RenewalGate()
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "old-token", channels: [],
      timing: TransportTiming(), refresher: { _ in await gate.renew() })
    defer { transport.dispose() }
    let completed = Watched<Result<String?, any Error>?>(nil)
    let first = Task {
      do { completed.set(.success(try await transport.renew(refused: "old-token"))) } catch {
        completed.set(.failure(error))
      }
    }
    try await withinTestDeadline { for await count in gate.started where count == 1 { return } }
    let second = Task { try await transport.renew(refused: "old-token") }
    first.cancel()
    do {
      let result = try await withinTestDeadline {
        for await result in completed { if let result { return result } }
        throw CancellationError()
      }
      _ = try result.get()
      Issue.record("A cancelled waiter succeeded")
    } catch is CancellationError {} catch {
      await gate.release()
      await first.value
      _ = try? await second.value
      throw error
    }
    await gate.release()
    #expect(try await second.value == "new-token")
    #expect(gate.started.value == 1)
  }
}

extension HttpTransport {
  fileprivate func deliverForTest(_ frame: BusFrame, id: String) throws {
    let connection = UUID()
    connections[connection] = Connection(task: connection, token: "test", previous: [])
    defer { connections.removeValue(forKey: connection) }
    let data = String(decoding: try JSONEncoder().encode(frame), as: UTF8.self)
    received(SSEEvent(event: "bus-event", id: id, data: data), connection: connection)
  }
}
@Test func aMultichannelViewKeepsArrivalOrderAndTraceMetadataSeparate() async throws {
  try await server(.answering(.noHeaders)) { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: nil,
      channels: [Channels.beckonFocus.name, Channels.beckonSparkle.name], timing: TransportTiming())
    let events = try await transport.frames([
      Channels.beckonFocus.name, Channels.beckonSparkle.name,
    ])
    let resource = try ResourceId("resource")
    let trace = TraceCarrier(traceparent: "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01")
    let payload: [String: JSONValue] = [
      "annotationId": .string("annotation"),
      traceField: try JSONDecoder().decode(JSONValue.self, from: JSONEncoder().encode(trace)),
    ]
    for (channel, id) in [
      (Channels.beckonFocus.name, "p-resource-1"), (Channels.beckonSparkle.name, "e-two"),
      (Channels.beckonFocus.name, "p-resource-3"),
      (Channels.beckonSparkle.name, "e-two"), (Channels.beckonFocus.name, "e-four"),
    ] {
      try await transport.deliverForTest(
        BusFrame(channel: channel, payload: payload, scope: resource), id: id)
    }
    transport.dispose()
    var received: [ReceivedFrame] = []
    for try await carried in events {
      guard case .frame(let frame) = carried else {
        Issue.record("A frame BusFrame allows was refused: \(carried)")
        continue
      }
      received.append(frame)
    }
    #expect(
      received.map(\.channel) == [
        Channels.beckonFocus.name, Channels.beckonSparkle.name, Channels.beckonFocus.name,
        Channels.beckonFocus.name,
      ])
    // Each is received in its `bus.recv` span, a child of the trace it was sent under.
    #expect(
      received.allSatisfy {
        $0.payload[traceField] == nil
          && $0.trace?.traceparent.split(separator: "-")[1]
            == trace.traceparent.split(separator: "-")[1]
      })
    #expect(await transport.watermarks.value[resource] == PersistedEventId("p-resource-3"))
  }
}

/// The first frame Protocol's frame table delivers on `beckon:focus`, sent under no trace.
private func focusFrame() throws -> BusFrame {
  for case .delivered(let row) in try ProtocolData.busFrameCases(Checkout.tree).cases
  where row.frame.channel == Channels.beckonFocus.name {
    return try decoded(BusFrame.self, encoded(row.frame))
  }
  throw ShapeFailure.shape("the frame table delivers no frame on \(Channels.beckonFocus.name)")
}

/// `frame`, its payload carrying `trace` in the trace field, as the gateway writes the trace a
/// frame was sent under.
private func sentUnder(_ trace: JSONValue, _ frame: BusFrame) -> BusFrame {
  var sent = frame
  sent.payload[traceField] = trace
  return sent
}

private let sentTrace = TraceCarrier(
  traceparent: "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01")

/// The frames an HTTP transport reading `beckon:focus` delivers of `frames`, sent in turn.
private func delivered(_ frames: [BusFrame]) async throws -> [ReceivedFrame] {
  try await server(.answering(.noHeaders)) { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: nil, channels: [Channels.beckonFocus.name],
      timing: TransportTiming())
    let events = try await transport.frames([Channels.beckonFocus.name])
    for (index, frame) in frames.enumerated() {
      try await transport.deliverForTest(frame, id: "e-\(index)")
    }
    transport.dispose()
    var received: [ReceivedFrame] = []
    for try await carried in events {
      guard case .frame(let frame) = carried else {
        Issue.record("A frame BusFrame allows was refused: \(carried)")
        continue
      }
      received.append(frame)
    }
    return received
  }
}

/// Of `frames` delivered by an HTTP transport, the trace each is delivered in, its payload without
/// the trace field.
private func deliveredTraces(_ frames: [BusFrame]) async throws -> [TraceCarrier?] {
  let received = try await delivered(frames)
  #expect(received.count == frames.count, "\(received)")
  #expect(received.allSatisfy { $0.payload[traceField] == nil })
  return received.map(\.trace)
}

extension InstalledTelemetry {
  // Protocol's `Delivered.trace`: with no tracer installed, a frame sent under no trace, under one
  // the table refuses, or under a `traceparent` the table allows and W3C reads no trace from, is
  // delivered in none: no tracer recorded the `bus.recv` span it was received in, the root of a
  // trace of its own, so its trace has nothing to join. One sent under a trace is delivered in it.
  @Test func aTracelessFrameIsDeliveredInNoTraceWithNoTracerInstalled() async throws {
    let frame = try focusFrame()
    let refused = JSONValue.object([
      "traceparent": .string(sentTrace.traceparent), "tracestate": .string(""),
    ])
    let unread = JSONValue.object(["traceparent": .string("not a traceparent")])
    let traces = try await deliveredTraces([
      frame, sentUnder(refused, frame), sentUnder(unread, frame),
      sentUnder(try encoded(sentTrace), frame),
    ])
    #expect(traces == [nil, nil, nil, sentTrace])
  }

  // Protocol's `Delivered.trace` and telemetry table: when the installed tracer records the
  // `bus.recv:{channel}` span a frame sent under no trace is received in, a consumer span naming
  // its channel and the root of a trace of its own, the frame is delivered in that span's trace,
  // sampled.
  @Test func aTracelessFrameIsDeliveredInItsRecordedRecvSpansTrace() async throws {
    let exported = RecordedSpans()
    let traces = TracerProviderBuilder().add(
      spanProcessor: SimpleSpanProcessor(spanExporter: exported)
    ).build()
    OpenTelemetry.registerTracerProvider(tracerProvider: traces)
    defer {
      traces.shutdown()
      OpenTelemetry.registerTracerProvider(tracerProvider: DefaultTracerProvider.instance)
    }
    let stated = try await deliveredTraces([try focusFrame()])
    try #require(stated.count == 1)
    let trace = try #require(stated[0])
    traces.forceFlush()
    // The provider is the process's, so other tests' recv spans are exported here too.
    let traceId = try #require(trace.traceparent.split(separator: "-").dropFirst().first)
    let received = exported.named("bus.recv:\(Channels.beckonFocus.name)").filter {
      $0.traceId.hexString == traceId
    }
    #expect(received.count == 1, "\(received.map(\.spanId))")
    let span = try #require(received.first)
    #expect(span.kind == .consumer)
    #expect(span.attributes[attributeBusChannel] == .string(Channels.beckonFocus.name))
    #expect(span.parentSpanId == nil, "a frame sent under no trace is received in a root")
    #expect(trace.traceparent == "00-\(span.traceId.hexString)-\(span.spanId.hexString)-01")
  }

  // Protocol's `Delivered.trace`: when the installed tracer's sampler drops the `bus.recv` span a
  // frame sent under no trace is received in, the frame is delivered in no trace, never in the
  // ids of a span nothing recorded. One sent under a trace is delivered in it.
  @Test func aTracelessFrameIsDeliveredInNoTraceWhenTheSamplerDropsItsRecvSpan() async throws {
    let traces = TracerProviderBuilder().with(sampler: Samplers.alwaysOff).build()
    OpenTelemetry.registerTracerProvider(tracerProvider: traces)
    defer {
      traces.shutdown()
      OpenTelemetry.registerTracerProvider(tracerProvider: DefaultTracerProvider.instance)
    }
    let frame = try focusFrame()
    let received = try await deliveredTraces([frame, sentUnder(try encoded(sentTrace), frame)])
    #expect(received == [nil, sentTrace])
  }
}

private final class RecordedSpans: SpanExporter {
  private let spans = Mutex<[SpanData]>([])
  func export(spans: [SpanData], explicitTimeout: TimeInterval?) -> SpanExporterResultCode {
    self.spans.withLock { $0.append(contentsOf: spans) }
    return .success
  }
  func flush(explicitTimeout: TimeInterval?) -> SpanExporterResultCode { .success }
  func shutdown(explicitTimeout: TimeInterval?) {}
  func ended(_ resource: String) -> Bool {
    spans.withLock { $0.contains { $0.attributes["resource.id"] == .string(resource) } }
  }
  func named(_ name: String) -> [SpanData] { spans.withLock { $0.filter { $0.name == name } } }
  func ofTrace(_ trace: String) -> [SpanData] {
    spans.withLock { $0.filter { $0.traceId.hexString == trace } }
  }
}
extension InstalledTelemetry {
  @Test func aStreamingReadSpanEndsWhenItsBodyEnds() async throws {
    try await server(.answering(.noBody)) { base, http in
      let exported = RecordedSpans()
      let traces = TracerProviderBuilder().add(
        spanProcessor: SimpleSpanProcessor(spanExporter: exported)
      ).build()
      OpenTelemetry.registerTracerProvider(tracerProvider: traces)
      defer {
        traces.shutdown()
        OpenTelemetry.registerTracerProvider(tracerProvider: DefaultTracerProvider.instance)
      }
      let transport = HttpTransport(
        baseUrl: base, httpClient: http, token: "token", channels: [], timing: TransportTiming())
      let client = try await XynologClient(transport: transport, timing: ClientTiming())
      defer { client.dispose() }
      let resource = UUID().uuidString
      let read = try await client.browse.resourceRepresentationStream(ResourceId(resource))
      traces.forceFlush()
      #expect(!exported.ended(resource))
      read.stream.dispose()
      try await withinTestDeadline {
        while !exported.ended(resource) { try await Task.sleep(for: .milliseconds(1)) }
      }
    }
  }
}

extension InstalledTelemetry {
  @Test(arguments: [true, false])
  func anUploadsSpanStatesTheSizeOfAllItsFilesWhenEachStatesIts(statingLength: Bool) async throws {
    let exported = RecordedSpans()
    let traces = TracerProviderBuilder().add(
      spanProcessor: SimpleSpanProcessor(spanExporter: exported)
    ).build()
    OpenTelemetry.registerTracerProvider(tracerProvider: traces)
    defer {
      traces.shutdown()
      OpenTelemetry.registerTracerProvider(tracerProvider: DefaultTracerProvider.instance)
    }
    // A format no other test uploads: what is installed here every test runs under.
    var request = sample(
      from: CountedSource().source(
        [sampleBytes], then: .finishing, length: statingLength ? sampleLength : nil),
      with: [drawing, words])
    request.format = "text/x-\(statingLength ? "sized" : "unsized")"
    let format = request.format
    _ = try await sent([created], request)
    traces.forceFlush()
    let spans = exported.named(TransportSpan.contentPut.rawValue).filter {
      $0.attributes[attributeContentFormat] == .string(format)
    }
    let size = sampleBytes.count + drawingBytes.count + wordsBytes.count
    #expect(
      spans.map { $0.attributes[attributeContentSizeBytes] }
        == [statingLength ? .int(size) : nil])
  }
}

extension InstalledTelemetry {
  // A message's upload and a given text's are each one `content.put` span, with the media type and
  // the size of what is sent, and a read of a conversation or of a run begins none.
  @Test func aConversationsUploadsAreSpansAndItsReadsAreNone() async throws {
    let exported = RecordedSpans()
    let traces = TracerProviderBuilder().add(
      spanProcessor: SimpleSpanProcessor(spanExporter: exported)
    ).build()
    OpenTelemetry.registerTracerProvider(tracerProvider: traces)
    defer {
      traces.shutdown()
      OpenTelemetry.registerTracerProvider(tracerProvider: DefaultTracerProvider.instance)
    }
    // Made in a trace of their own: what is installed here every test runs under.
    let trace = "6d1f0c3ab2e94857a0f1c2d3e4b5a697"
    let calling = TraceCarrier(traceparent: "00-\(trace)-b7ad6b7169203331-01")
    let (_, arrivals) = try await uploading([created, created, created, created]) { transport in
      try await continuing(calling) {
        _ = try await putAnswer(transport).completed()
        _ = try await transport.putGivenText(
          PutGivenTextRequest(madeAs: .toolDefinitions, file: byteSourceOf(givenBytes))
        ).completed()
        // What the gateway answers is no conversation and no run: each is asked for, and fails.
        let conversation = try ConversationId("c-1")
        await #expect(throws: TransportError.self) {
          try await transport.getConversation(conversation)
        }
        await #expect(throws: TransportError.self) {
          try await transport.getConversationRun(conversation: conversation, run: RunId("run-1"))
        }
      }
    }
    traces.forceFlush()
    #expect(arrivals.map(\.method) == ["PUT", "POST", "GET", "GET"])
    let spans = exported.ofTrace(trace)
    #expect(spans.map(\.name) == Array(repeating: TransportSpan.contentPut.rawValue, count: 2))
    #expect(
      spans.map { $0.attributes[attributeContentFormat] }
        == [.string("text/markdown"), .string("application/json")])
    #expect(
      spans.map { $0.attributes[attributeContentSizeBytes] }
        == [.int(saidBytes.count), .int(givenBytes.count)])
  }
}

// A tool's arguments are any JSON it takes: each reaches the gateway as it was given, a null among
// them, and a whole number with no point.
@Test func aToolCallsArgumentsReachTheGatewayAsTheyWereGiven() async throws {
  let given = [
    #"{"query":"the river"}"#, #"{"limit":5}"#, #"{"exact":false}"#, #"{"types":["Place"]}"#,
    #"{"within":{"shelf":null}}"#,
  ]
  let log = EmitLog()
  try await server(.emits(log)) { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: "token", channels: bridgedChannels,
      timing: TransportTiming())
    let client = try await XynologClient(transport: transport, timing: ClientTiming())
    defer { client.dispose() }
    await transport.openForTest()
    let calls = try given.enumerated().map { index, arguments in
      ToolCall(
        callId: try CallId("call-\(index)"), tool: "match_search",
        arguments: try readJSON(ToolArguments.self, from: Data(arguments.utf8)))
    }
    let calling = Task {
      try await client.conversation.callTools(
        conversationId: ConversationId("c-1"), runId: RunId("run-1"), calls: calls)
    }
    // The gateway answers a request it has read. A reply that comes before then ends the test with
    // the emit still on its way, and disposing the client gives it up.
    let sent = try await withinTestDeadline {
      for await bodies in log.bodies { if let body = bodies.first { return body } }
      throw ShapeFailure.shape("The gateway was sent no request")
    }
    let correlation = try #require(
      try readJSON(BusEmitRequest.self, from: Data(sent.utf8)).correlationId)
    try await transport.deliverForTest(
      BusFrame(
        channel: Operations.conversationCallTools.result.name, correlationId: correlation,
        payload: [:]), id: "e-called")
    try await withinTestDeadline { try await calling.value }
  }
  let body = try #require(log.bodies.value.first)
  #expect(log.arrivals.value.map(\.channel) == [Operations.conversationCallTools.request.name])
  for arguments in given {
    #expect(body.contains(#""arguments":"# + arguments), "\(arguments) is not in \(body)")
  }
}

@Test func httpClientBridgesAllDeliveredChannelsIntoItsOwnBus() async throws {
  try await server(.answering(.noHeaders)) { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: nil,
      channels: [Channels.beckonFocus.name, Channels.beckonSparkle.name], timing: TransportTiming())
    let client = try await XynologClient(
      transport: transport, gateway: transport, timing: ClientTiming())
    defer { client.dispose() }
    let focus = client.bus.frames(Channels.beckonFocus)
    let sparkle = client.bus.frames(Channels.beckonSparkle)
    try await transport.deliverForTest(
      BusFrame(channel: Channels.beckonFocus.name, payload: ["resourceId": .string("resource")]),
      id: "e-focus"
    )
    try await transport.deliverForTest(
      BusFrame(
        channel: Channels.beckonSparkle.name, payload: ["annotationId": .string("annotation")]),
      id: "e-sparkle")
    let heardFocus = try await withinTestDeadline {
      var iterator = focus.makeAsyncIterator()
      return try await iterator.next()
    }
    let heardSparkle = try await withinTestDeadline {
      var iterator = sparkle.makeAsyncIterator()
      return try await iterator.next()
    }
    guard case .delivered(let first) = heardFocus, case .delivered(let second) = heardSparkle else {
      Issue.record("HTTP frames were not bridged")
      return
    }
    #expect(first.payload.resourceId.value == "resource")
    #expect(second.payload.annotationId.value == "annotation")
  }
}

extension HttpTransport {
  fileprivate func openForTest() {
    start()
    state.set(.open)
  }
  /// The correlation id of a request of `operation` that awaits its reply, once there is one.
  fileprivate nonisolated func awaitedForTest(_ operation: String) async throws -> String {
    try await withinTestDeadline {
      while true {
        if let id = await self.pendingIDForTest(operation) { return id }
        try await Task.sleep(for: .milliseconds(5))
      }
    }
  }
  private func pendingIDForTest(_ operation: String) -> String? {
    guard let result = wireOperations[operation]?.result else { return nil }
    return pending.first { $0.value.result == result }?.key
  }
  /// Tells a worker's client that its list of workers is taken, once it has said it.
  fileprivate nonisolated func takeWorkersForTest() async throws {
    let correlation = try await awaitedForTest(Operations.jobRegisterWorkers.request.name)
    try await deliverForTest(
      BusFrame(
        channel: Operations.jobRegisterWorkers.result.name, correlationId: correlation,
        payload: try noWorkHeld()),
      id: "e-listed")
  }
}
/// The queue's answer to a client whose workers hold no job.
private func noWorkHeld() throws -> [String: JSONValue] {
  try wirePayload(JobRegisterWorkersResult(response: JobRegisterWorkersResultResponse(held: [])))
}
// A trace is carried as each SDK carries one: the `traceparent` and `tracestate` W3C trace context
// writes, and none when it writes no `traceparent`, whatever else is beside them.
@Test func aTraceIsCarriedAsItsTraceparentAndTracestateOrNotAtAll() {
  let traceparent = "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"
  #expect(carried([:]) == nil)
  #expect(carried(["X-B3-TraceId": "4bf92f3577b34da6a3ce929d0e0e4736"]) == nil)
  #expect(
    carried(["traceparent": traceparent, "tracestate": "vendor=1", "baggage": "user=1"])
      == TraceCarrier(traceparent: traceparent, tracestate: "vendor=1"))
  #expect(carried(["traceparent": traceparent]) == TraceCarrier(traceparent: traceparent))
}

/// The trace of the job a claim's reply sent under no trace hands over through an HTTP transport.
private func heldOverHttpUntraced() async throws -> TraceCarrier {
  try await server(.emits(EmitLog())) { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: nil, channels: jobClaimChannels,
      timing: TransportTiming())
    let client = try await XynologClient(
      transport: transport, gateway: transport, timing: ClientTiming())
    defer { client.dispose() }
    await transport.openForTest()
    let claims = client.job.claim(Worker(accepts: [try marks("highlighting")]))
    let reading = Task { await claims.makeAsyncIterator().next() }
    try await transport.takeWorkersForTest()
    let correlation = try await transport.awaitedForTest(Operations.jobClaim.request.name)
    try await transport.deliverForTest(
      BusFrame(
        channel: Operations.jobClaim.result.name, correlationId: correlation,
        payload: try jobClaimedFixture("job-1")),
      id: "e-claimed")
    return try #require(try await withinTestDeadline { await reading.value }).trace
  }
}

// WORKER-CONTRACT R3 and T1: a claimed job whose params are not its job type's is failed at once,
// and its job:settle goes out in the trace its claim's reply arrived in. Over the HTTP transport the
// trace is read where the gateway reads it: the emit's `traceparent`.
extension InstalledTelemetry {
  @Test func aJobFailedForItsParamsIsFailedInTheTraceItsClaimsReplyArrivedIn() async throws {
    let log = EmitLog()
    try await server(.emits(log)) { base, http in
      let transport = HttpTransport(
        baseUrl: base, httpClient: http, token: nil, channels: jobClaimChannels,
        timing: TransportTiming())
      let client = try await XynologClient(
        transport: transport, gateway: transport, timing: ClientTiming())
      defer { client.dispose() }
      await transport.openForTest()
      let claims = client.job.claim(Worker(accepts: [try marks("highlighting")]))
      let reading = Task { await claims.makeAsyncIterator().next()?.jobId }
      try await transport.takeWorkersForTest()
      let correlation = try await transport.awaitedForTest(Operations.jobClaim.request.name)
      let traceId = "4bf92f3577b34da6a3ce929d0e0e4736"
      var claimed = try jobClaimedFixture(
        "job-1", params: ["motivation": .string("highlighting"), "density": .string("many")])
      claimed[traceField] = .object([
        "traceparent": .string("00-\(traceId)-00f067aa0ba902b7-01")
      ])
      try await transport.deliverForTest(
        BusFrame(
          channel: Operations.jobClaim.result.name, correlationId: correlation, payload: claimed),
        id: "e-claimed")
      let failed = try await withinTestDeadline {
        while true {
          if let failed = log.arrivals.value.first(where: {
            $0.channel == Operations.jobSettle.request.name
          }) {
            return failed
          }
          try await Task.sleep(for: .milliseconds(5))
        }
      }
      #expect(failed.traceparent?.hasPrefix("00-\(traceId)-") == true, "\(failed)")
      client.dispose()
      #expect(try await withinTestDeadline { await reading.value } == nil, "it is never held")
    }
  }

  // WORKER-CONTRACT T1 and Protocol's telemetry table: over HTTP a claim's reply is received in one
  // span, the transport's `bus.recv:job:claimed`, and the job it hands over is in that span's
  // trace: for a reply sent under no trace, the root of a fresh one. The SDK begins no other span
  // for the job.
  @Test func aJobIsInTheOneRecvSpanItsClaimsReplyWasReceivedIn() async throws {
    let exported = RecordedSpans()
    let traces = TracerProviderBuilder().add(
      spanProcessor: SimpleSpanProcessor(spanExporter: exported)
    ).build()
    OpenTelemetry.registerTracerProvider(tracerProvider: traces)
    defer {
      traces.shutdown()
      OpenTelemetry.registerTracerProvider(tracerProvider: DefaultTracerProvider.instance)
    }
    let jobTrace = try await heldOverHttpUntraced()
    traces.forceFlush()
    // The provider is the process's, so other tests' recv spans are exported here too.
    let jobTraceId = try #require(jobTrace.traceparent.split(separator: "-").dropFirst().first)
    let received = exported.named("bus.recv:\(Operations.jobClaim.result.name)").filter {
      $0.traceId.hexString == jobTraceId
    }
    #expect(received.count == 1, "\(received.map(\.spanId))")
    let span = try #require(received.first)
    #expect(span.parentSpanId == nil, "a reply sent under no trace is received in a root")
    #expect(jobTrace.traceparent == "00-\(span.traceId.hexString)-\(span.spanId.hexString)-01")
  }

  // WORKER-CONTRACT T1: over HTTP a claim's reply sent under no trace, received in a span no tracer
  // records, as with no tracer installed or when the sampler drops it, is delivered in none, and
  // the job it hands over states a fresh trace all the same, unsampled (`-00`).
  @Test func aJobWhoseReplyWasReceivedInNoRecordedSpanStatesAFreshUnsampledTrace() async throws {
    let first = try await heldOverHttpUntraced()
    let dropping = TracerProviderBuilder().with(sampler: Samplers.alwaysOff).build()
    OpenTelemetry.registerTracerProvider(tracerProvider: dropping)
    defer {
      dropping.shutdown()
      OpenTelemetry.registerTracerProvider(tracerProvider: DefaultTracerProvider.instance)
    }
    let second = try await heldOverHttpUntraced()
    for trace in [first, second] { try expectFreshUnsampled(trace) }
    #expect(first.traceparent != second.traceparent, "two traceless jobs share one trace")
  }

  // WORKER-CONTRACT T1 and Protocol's telemetry table: a claim's reply is received in one span, its
  // transport's `bus.recv:job:claimed`. When the sampler drops that span, the reply is delivered in
  // no trace and the job is in a fresh one begun through no tracer, unsampled (`-00`): no second
  // `bus.recv:job:claimed` span is begun for it, though this sampler, as a ratio sampler may, would
  // record one.
  @Test func aJobWhoseRecvSpanTheSamplerDroppedIsInAFreshTraceAndNoSecondRecvSpan() async throws {
    let exported = RecordedSpans()
    let sampler = DropsTheFirstClaimedRecvSpan()
    let traces = TracerProviderBuilder().with(sampler: sampler).add(
      spanProcessor: SimpleSpanProcessor(spanExporter: exported)
    ).build()
    OpenTelemetry.registerTracerProvider(tracerProvider: traces)
    defer {
      traces.shutdown()
      OpenTelemetry.registerTracerProvider(tracerProvider: DefaultTracerProvider.instance)
    }
    let job = try await heldOverHttpUntraced()
    traces.forceFlush()
    try expectFreshUnsampled(job)
    #expect(sampler.claimedRecvSpans == 1, "the reply was received in more than one span")
    #expect(exported.named(claimedRecvSpan).isEmpty, "\(exported.named(claimedRecvSpan))")
  }

  // WORKER-CONTRACT T1 and Protocol's telemetry table: the testing kit's transport marks a claim's
  // reply's arrival as the HTTP transport does, in one `bus.recv:job:claimed` span. A reply sent
  // under no trace is received in a root, and the job it hands over is in that span's trace, so a
  // parent-based sampler, as a deployment's is, records what is done for the job.
  @Test func aJobOverTheTestingKitsTransportIsInItsRepliesRecvSpanAndWhatIsDoneForItIsRecorded()
    async throws
  {
    let exported = RecordedSpans()
    let traces = TracerProviderBuilder().with(
      sampler: Samplers.parentBased(root: Samplers.alwaysOn)
    )
    .add(spanProcessor: SimpleSpanProcessor(spanExporter: exported)).build()
    OpenTelemetry.registerTracerProvider(tracerProvider: traces)
    defer {
      traces.shutdown()
      OpenTelemetry.registerTracerProvider(tracerProvider: DefaultTracerProvider.instance)
    }
    let transport = ScriptedTransport(channels: jobClaimChannels)
    transport.queue(Operations.jobRegisterWorkers.request.name, reply: try noWorkHeld())
    transport.queue(Operations.jobClaim.request.name, reply: try jobClaimedFixture("job-1"))
    let client = try await XynologClient(transport: transport, timing: ClientTiming())
    defer { client.dispose() }
    let claims = client.job.claim(Worker(accepts: [try marks("highlighting")]))
    let reading = Task { await claims.makeAsyncIterator().next() }
    let job = try #require(try await withinTestDeadline { await reading.value })
    let work = await continuing(job.trace) {
      traces.get(instrumentationName: "a worker").spanBuilder(spanName: "the job's work")
        .startSpan()
    }
    work.end()
    traces.forceFlush()
    // The provider is the process's, so other tests' recv spans are exported here too.
    let jobTraceId = try #require(job.trace.traceparent.split(separator: "-").dropFirst().first)
    let received = exported.named(claimedRecvSpan).filter { $0.traceId.hexString == jobTraceId }
    #expect(received.count == 1, "\(received.map(\.spanId))")
    let arrival = try #require(received.first)
    #expect(arrival.parentSpanId == nil, "a reply sent under no trace is received in a root")
    #expect(arrival.traceFlags.sampled)
    #expect(
      job.trace.traceparent == "00-\(arrival.traceId.hexString)-\(arrival.spanId.hexString)-01")
    let worked = try #require(
      exported.named("the job's work").first { $0.traceId == arrival.traceId },
      "what was done for the job was not recorded")
    #expect(worked.parentSpanId == arrival.spanId)
  }
}

// EVENT-BUS § Trace context on a relayed frame: an emit made inside a span is sent in its own
// `bus.emit` span, that span's child, and carries to the gateway what W3C trace context writes of
// the emit span's context, its `traceparent` and `tracestate`, whatever propagator the process
// installed: none, or one that writes none (B3's).
extension InstalledTelemetry {
  @Test func anEmitFromInsideASpanCarriesItsTraceToTheGatewayWhateverPropagatorIsInstalled()
    async throws
  {
    let exported = RecordedSpans()
    let traces = TracerProviderBuilder().add(
      spanProcessor: SimpleSpanProcessor(spanExporter: exported)
    ).build()
    OpenTelemetry.registerTracerProvider(tracerProvider: traces)
    defer {
      traces.shutdown()
      installDefaultTelemetry()
    }
    let carried = try #require(
      W3CTraceContextPropagator().extract(
        carrier: ["traceparent": "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01"],
        getter: TraceMap()))
    let propagators: [[any TextMapPropagator]] = [[], [B3Propagator()]]
    for installed in propagators {
      OpenTelemetry.registerPropagators(
        textPropagators: installed, baggagePropagator: W3CBaggagePropagator())
      let log = EmitLog()
      let work = traces.get(instrumentationName: "a worker").spanBuilder(spanName: "work")
        .setParent(carried).startSpan()
      // The emit is made inside `work`, the active span.
      try await OpenTelemetry.instance.contextProvider.withActiveSpan(work) {
        try await server(.emits(log)) { base, http in
          let transport = HttpTransport(
            baseUrl: base, httpClient: http, token: nil, channels: [Channels.beckonSparkle.name],
            timing: TransportTiming())
          defer { transport.dispose() }
          _ = try await Bus(transport, timing: ClientTiming()).emit(
            Channels.beckonSparkle, BeckonSparkleEvent(annotationId: try AnnotationId("a-1")))
        }
      }
      work.end()
      traces.forceFlush()
      let arrival = try #require(log.arrivals.value.first, "\(installed)")
      // The provider is the process's, so other tests' emit spans are exported here too.
      let emission = try #require(
        exported.named("bus.emit:\(Channels.beckonSparkle.name)").first {
          $0.parentSpanId == work.context.spanId
        }, "\(installed)")
      let written = wireTrace(
        SpanContext.create(
          traceId: emission.traceId, spanId: emission.spanId, traceFlags: emission.traceFlags,
          traceState: emission.traceState))
      #expect(arrival.traceparent == written.traceparent, "\(installed)")
      #expect(arrival.tracestate == written.tracestate, "\(installed)")
      #expect(emission.traceId.hexString == "0af7651916cd43dd8448eb211c80319c", "\(installed)")
    }
  }
}

// EVENT-BUS § Trace context on a relayed frame: an emit made in no span, with no tracer installed or
// with one whose sampler drops its `bus.emit` span, is sent in no trace. It carries no
// `traceparent` to the gateway, which would put the reply to it in that trace, one no tracer began.
extension InstalledTelemetry {
  @Test func anEmitMadeInNoTraceCarriesNoTraceToTheGatewayWhenNothingRecordsIt() async throws {
    let dropping = TracerProviderBuilder().with(sampler: Samplers.alwaysOff).build()
    defer {
      dropping.shutdown()
      installDefaultTelemetry()
    }
    let installed: [any TracerProvider] = [DefaultTracerProvider.instance, dropping]
    for tracer in installed {
      OpenTelemetry.registerTracerProvider(tracerProvider: tracer)
      let log = EmitLog()
      try await server(.emits(log)) { base, http in
        let transport = HttpTransport(
          baseUrl: base, httpClient: http, token: nil, channels: [Channels.beckonSparkle.name],
          timing: TransportTiming())
        defer { transport.dispose() }
        _ = try await Bus(transport, timing: ClientTiming()).emit(
          Channels.beckonSparkle, BeckonSparkleEvent(annotationId: try AnnotationId("a-1")))
      }
      let arrival = try #require(log.arrivals.value.first, "\(tracer)")
      #expect(arrival.traceparent == nil, "\(tracer)")
      #expect(arrival.tracestate == nil, "\(tracer)")
    }
  }
}

// EVENT-BUS § Trace context on a relayed frame: an emit made in a span the sampler dropped, or in
// that span's child, is sent in the span's trace, unsampled, so whatever records further on joins
// it.
extension InstalledTelemetry {
  @Test func anEmitMadeInADroppedSpanOrItsChildCarriesItsTraceUnsampled() async throws {
    let dropping = TracerProviderBuilder().with(sampler: Samplers.alwaysOff).build()
    OpenTelemetry.registerTracerProvider(tracerProvider: dropping)
    defer {
      dropping.shutdown()
      installDefaultTelemetry()
    }
    let log = EmitLog()
    try await server(.emits(log)) { base, http in
      let transport = HttpTransport(
        baseUrl: base, httpClient: http, token: nil, channels: [Channels.beckonSparkle.name],
        timing: TransportTiming())
      defer { transport.dispose() }
      let bus = Bus(transport, timing: ClientTiming())
      let caller = droppedSpan("caller")
      defer { caller.end() }
      let trace = caller.context.traceId.hexString
      try await OpenTelemetry.instance.contextProvider.withActiveSpan(caller) {
        _ = try await bus.emit(
          Channels.beckonSparkle, BeckonSparkleEvent(annotationId: try AnnotationId("a-1")))
        let callee = droppedSpan("callee")
        defer { callee.end() }
        try await OpenTelemetry.instance.contextProvider.withActiveSpan(callee) {
          _ = try await bus.emit(
            Channels.beckonSparkle, BeckonSparkleEvent(annotationId: try AnnotationId("a-2")))
        }
      }
      let arrivals = log.arrivals.value
      try #require(arrivals.count == 2)
      for arrival in arrivals {
        let fields = try #require(arrival.traceparent).split(separator: "-")
        try #require(fields.count == 4)
        #expect(fields[1] == Substring(trace))
        #expect(fields[3] == "00")
      }
    }
  }
}

/// A span named `name`, the active span's child, begun by the installed tracer: one whose sampler
/// drops it.
private func droppedSpan(_ name: String) -> any Span {
  OpenTelemetry.instance.tracerProvider.get(instrumentationName: "caller")
    .spanBuilder(spanName: name).startSpan()
}

/// That `trace` is a valid trace, written unsampled (`-00`).
private func expectFreshUnsampled(_ trace: TraceCarrier) throws {
  let fields = trace.traceparent.split(separator: "-")
  try #require(fields.count == 4, "\(trace)")
  #expect(fields[3] == "00", "\(trace)")
  #expect(fields[1] != Substring(TraceId.invalid.hexString), "\(trace)")
}

/// The name of the span a claim's reply is received in, Protocol's `bus.recv:{channel}`.
private let claimedRecvSpan = "bus.recv:\(Operations.jobClaim.result.name)"

/// A sampler that drops the first `bus.recv:job:claimed` span it is asked to sample and records
/// every other span, as a ratio sampler may record a second span after dropping a first. It counts
/// the `bus.recv:job:claimed` spans begun through it.
private final class DropsTheFirstClaimedRecvSpan: Sampler {
  private let asked = Mutex(0)
  let description = "drops the first \(claimedRecvSpan) span and records every other"
  /// How many `bus.recv:job:claimed` spans it was asked to sample.
  var claimedRecvSpans: Int { asked.withLock { $0 } }
  func shouldSample(
    parentContext: SpanContext?, traceId: TraceId, name: String, kind: SpanKind,
    attributes: [String: AttributeValue], parentLinks: [SpanData.Link]
  ) -> Decision {
    var sampler = Samplers.alwaysOn
    if name == claimedRecvSpan {
      let nth = asked.withLock {
        $0 += 1
        return $0
      }
      if nth == 1 { sampler = Samplers.alwaysOff }
    }
    return sampler.shouldSample(
      parentContext: parentContext, traceId: traceId, name: name, kind: kind,
      attributes: attributes, parentLinks: parentLinks)
  }
}

@Test func nativeRequestsStripUndeclaredStampsAndRefuseMissingReplyMembers() async throws {
  try await server(.answering(.noHeaders)) { base, http in
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: nil,
      channels: [
        Channels.frameEntityTypeAddOk.name, Channels.frameEntityTypeAddFailed.name,
        Channels.browseResourceResult.name, Channels.browseResourceFailed.name,
      ], timing: TransportTiming())
    defer { transport.dispose() }
    await transport.openForTest()
    let write = Task {
      try await Bus(transport, timing: ClientTiming()).request(
        Operations.frameAddEntityType, FrameAddEntityTypeCommand(tag: "Person"))
    }
    let correlation = try await withinTestDeadline {
      while true {
        if let id = await transport.pendingIDForTest() { return id }
        try await Task.sleep(for: .milliseconds(5))
      }
    }
    try await transport.deliverForTest(
      BusFrame(
        channel: Channels.frameEntityTypeAddOk.name, correlationId: correlation,
        payload: [
          "response": .object(["changed": .bool(true)]),
          "_userId": .string("did:web:kb.test:users:person"),
        ]), id: "e-write")
    #expect(try await withinTestDeadline { try await write.value }.response.changed)
    let read = Task {
      try await Bus(transport, timing: ClientTiming()).request(
        Operations.browseResourceRequested,
        BrowseResourceRequest(resourceId: ResourceId("resource")))
    }
    let next = try await withinTestDeadline {
      while true {
        if let id = await transport.pendingIDForTest() { return id }
        try await Task.sleep(for: .milliseconds(5))
      }
    }
    try await transport.deliverForTest(
      BusFrame(
        channel: Channels.browseResourceResult.name, correlationId: next,
        payload: ["response": .object(["lastSequence": .number(1)])]), id: "e-read")
    do {
      _ = try await withinTestDeadline { try await read.value }
      Issue.record("Malformed native reply succeeded")
    } catch let error as TransportError {
      #expect(error.reason == .error)
      #expect(error.description.contains("response.resource"))
    }
  }
}

@Test func httpClientFactoryOwnsItsTransportAndRefusesCancelledConstruction() async throws {
  try await server(.answering(.noHeaders)) { base, http in
    let client = try await XynologClient.fromHttp(
      baseUrl: base, httpClient: http, clientTiming: ClientTiming(),
      transportTiming: TransportTiming())
    #expect(client.auth != nil && client.system != nil)
    #expect(client.baseUrl == base)
    client.dispose()
    #expect(client.state.value == .closed)
    let cancelled = Task {
      withUnsafeCurrentTask { $0?.cancel() }
      return try await XynologClient.fromHttp(
        baseUrl: base, httpClient: http, clientTiming: ClientTiming(),
        transportTiming: TransportTiming())
    }
    do {
      _ = try await cancelled.value
      Issue.record("Cancelled factory succeeded")
    } catch is CancellationError {}
  }
}

// A failure is held to its channel's schema as a result is: one with no words,
// or with a code that is no text, is not its channel's, and is refused naming
// its first fault. One whose code the wire does not list keeps its words.
@Test(arguments: ["listed", "unlisted", "wordless", "codeIsNoText"])
func nativeRequestsReadFailuresByTheirChannelsSchema(failure: String) async throws {
  try await server(.answering(.noHeaders)) { base, http in
    let operation = Operations.frameAddEntityType
    let transport = HttpTransport(
      baseUrl: base, httpClient: http, token: nil,
      channels: [operation.result.name, operation.failure.name], timing: TransportTiming())
    defer { transport.dispose() }
    await transport.openForTest()
    let request = Task {
      try await transport.request(
        operation: operation.request.name,
        payload: wirePayload(FrameAddEntityTypeCommand(tag: "Person")), trace: nil,
        enqueued: nil)
    }
    let correlation = try await withinTestDeadline {
      while true {
        if let id = await transport.pendingIDForTest() { return id }
        try await Task.sleep(for: .milliseconds(5))
      }
    }
    let listed = try wirePayload(CommandError(code: .peerUnavailable, message: "still starting"))
    let payload: [String: JSONValue] =
      switch failure {
      case "listed": listed
      case "unlisted":
        ["message": .string("a code from a later peer"), "code": .string("not-a-code-yet")]
      case "wordless": ["code": .string("not-found")]
      default: ["message": .string("refused"), "code": .number(7)]
      }
    try await transport.deliverForTest(
      BusFrame(channel: operation.failure.name, correlationId: correlation, payload: payload),
      id: "e-failure")
    let refused = "a payload on \(operation.failure.name) is not that channel's: "
    do {
      _ = try await withinTestDeadline { try await request.value }
      Issue.record("A failed native request succeeded")
    } catch let error as BusRequestError {
      switch failure {
      case "listed":
        #expect(error.reason == .busPeerUnavailable)
        #expect(error.description == "still starting")
      case "unlisted":
        #expect(error.reason == unrecognizedBusFailure)
        #expect(error.description == "a code from a later peer")
      default: Issue.record("A failure that is not its channel's was read: \(error)")
      }
    } catch let error as TransportError {
      #expect(error.reason == .error)
      switch failure {
      case "wordless": #expect(error.description == refused + "it has no `message`")
      case "codeIsNoText": #expect(error.description == refused + "its `code` is malformed")
      default: Issue.record("A failure of its channel's was refused: \(error)")
      }
    }
  }
}
/// What `run` gives, over a transport that names no channel and so connects nowhere: all its
/// failures say is what `run` has it meet.
private func overAQuietTransport(_ run: (HttpTransport) async throws -> [String]) async throws
  -> [String]
{
  let http = HTTPClient(eventLoopGroupProvider: .singleton)
  let ran: Result<[String], any Error>
  do {
    let transport = HttpTransport(
      baseUrl: "http://127.0.0.1:1", httpClient: http, token: nil, channels: [],
      timing: TransportTiming())
    defer { transport.dispose() }
    ran = .success(try await run(transport))
  } catch {
    ran = .failure(error)
  }
  try await http.shutdown()
  return try ran.get()
}
/// A listener of `transport`'s failures, taken as it is made: what it has been told, as what each
/// says of itself.
private final class Heard: Sendable {
  private let told = Mutex<[String]>([])
  init(listeningTo transport: any Transport) {
    transport.tellFailures { [self] failure in told.withLock { $0.append("\(failure)") } }
  }
  var all: [String] { told.withLock { $0 } }
}
@Test func aTransportNobodyHasListenedToKeepsTheLatestOfItsFailuresForItsFirstListener()
  async throws
{
  let beyond = 5
  let met = (0..<(Timings.errorsKeptForFirstReaderCount + beyond)).map { n in
    TransportError(.unavailable, "failure \(n)", status: 503)
  }
  let heard = try await overAQuietTransport { transport in
    for failure in met { transport.failureEvents.yield(failure) }
    // What was kept is told as the listener is taken.
    return Heard(listeningTo: transport).all
  }
  #expect(heard == met.dropFirst(beyond).map { "\($0)" })
}
@Test func aFirstListenerWhoComesAfterTheTransportIsDisposedHearsNothing() async throws {
  let heard = try await overAQuietTransport { transport in
    transport.failureEvents.yield(TransportError(.unavailable, "HTTP 503", status: 503))
    transport.dispose()
    return Heard(listeningTo: transport).all
  }
  #expect(heard == [])
}
@Test func aScriptedTransportTellsEachFailureWithinTheTellingAsAnHTTPOneDoes() {
  let transport = ScriptedTransport(channels: [])
  let beyond = 5
  let said = (0..<(Timings.errorsKeptForFirstReaderCount + beyond)).map { n in
    TransportError(.unavailable, "failure \(n)", status: 503)
  }
  for failure in said { transport.fail(failure) }
  let first = Heard(listeningTo: transport)
  let later = Heard(listeningTo: transport)
  let last = TransportError(.unavailable, "a failure once the first listened", status: 503)
  transport.fail(last)
  let toldBeforeTheDispose = (Array(said.dropFirst(beyond)) + [last]).map { "\($0)" }
  #expect(first.all == toldBeforeTheDispose)
  #expect(later.all == ["\(last)"], "a later listener hears only what follows it")
  transport.dispose()
  transport.fail(TransportError(.unavailable, "a failure once disposed", status: 503))
  #expect(first.all == toldBeforeTheDispose, "a failure once disposed reaches nobody")
}
@Test func aFirstListenerWhoComesAfterAScriptedTransportIsDisposedHearsNothing() {
  let transport = ScriptedTransport(channels: [])
  transport.fail(TransportError(.unavailable, "HTTP 503", status: 503))
  transport.dispose()
  #expect(Heard(listeningTo: transport).all == [])
}

/// What a scripted transport delivers on `channels` while `act` runs, until it is disposed.
private func heardOverScripted(
  _ transport: ScriptedTransport, reading channels: [String], _ act: () async throws -> Void
) async throws -> [ReceivedFrame] {
  let events = try await transport.frames(channels)
  try await act()
  transport.dispose()
  var heard: [ReceivedFrame] = []
  for try await carried in events {
    guard case .frame(let frame) = carried else {
      Issue.record("A frame BusFrame allows was refused: \(carried)")
      continue
    }
    heard.append(frame)
  }
  return heard
}

// EVENT-BUS § Trace context on a relayed frame: a scripted transport delivers what is emitted
// through it as a gateway relays it, to a stream that names its channel, in the trace it was sent
// under, written as W3C trace context, as the HTTP transport delivers a frame with no tracer
// installed; one on a channel its stream does not name reaches nobody.
extension InstalledTelemetry {
  @Test func aScriptedTransportDeliversWhatIsEmittedThroughItInTheTraceItWasSentUnder() async throws
  {
    let focus: [String: JSONValue] = ["resourceId": .string("res-1")]
    let given = [Channels.beckonFocus.name]
    let transport = ScriptedTransport(channels: given)
    let heard = try await heardOverScripted(transport, reading: given) {
      let reached = try await transport.emit(
        channel: Channels.beckonFocus.name, payload: focus, scope: nil, correlationId: nil,
        trace: sentTrace)
      #expect(reached == 1)
      _ = try await transport.emit(
        channel: Channels.beckonHover.name, payload: ["annotationId": .string("ann-1")], scope: nil,
        correlationId: nil, trace: sentTrace)
      _ = try await transport.emit(
        channel: Channels.beckonFocus.name, payload: focus, scope: nil, correlationId: "c-1",
        trace: nil)
    }
    #expect(
      heard == [
        ReceivedFrame(channel: Channels.beckonFocus.name, payload: focus, trace: sentTrace),
        ReceivedFrame(channel: Channels.beckonFocus.name, correlationId: "c-1", payload: focus),
      ])
  }

  // A scripted transport delivers a request, in the trace it was sent under, before its reply, as a
  // gateway relays it, with no tracer installed; a request the wire rejects never reaches the
  // gateway, and is not delivered.
  @Test func aScriptedTransportDeliversARequestBeforeItsReplyAndNoneTheWireRejects() async throws {
    let operation = Operations.browseKbRequested
    let given = [operation.request.name, operation.result.name, operation.failure.name]
    let kb: JSONValue = .object(["name": .string("KB"), "domain": .string("example.org")])
    let answer: [String: JSONValue] = ["response": kb]
    let transport = ScriptedTransport(
      channels: given, schedule: [.deliver, .rejectEmit], respond: { _, _ in answer })
    let heard = try await heardOverScripted(transport, reading: given) {
      _ = try await transport.request(
        operation: operation.request.name, payload: [:], trace: sentTrace, enqueued: nil)
      await #expect(throws: BusRequestError.self) {
        try await transport.request(
          operation: operation.request.name, payload: [:], trace: sentTrace, enqueued: nil)
      }
    }
    #expect(transport.requestLog.map(\.action) == [.deliver, .rejectEmit])
    let asked = try #require(transport.requestLog.first?.correlationId)
    #expect(
      heard == [
        ReceivedFrame(
          channel: operation.request.name, correlationId: asked, payload: [:], trace: sentTrace),
        ReceivedFrame(channel: operation.result.name, correlationId: asked, payload: answer),
      ])
  }
}

/// A trace a frame is sent under, as a test states it, and the trace a frame sent under it is
/// delivered in with no tracer installed: the one W3C trace context reads of it, written as
/// version `00`, or none.
private struct ReadTrace {
  let rule: String
  let sent: [String: String]
  let delivered: TraceCarrier?
}

private let readIds = "4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7"
private let readTrace = TraceCarrier(traceparent: "00-\(readIds)-01")

/// Each rule of W3C Trace Context § 3.2 and § 3.3, as a frame's trace states it.
private let readTraces = [
  ReadTrace(
    rule: "a version that is not hex",
    sent: ["traceparent": "zz-\(readIds)-01"],
    delivered: nil),
  ReadTrace(
    rule: "version 00, four fields",
    sent: ["traceparent": "00-\(readIds)-01"],
    delivered: readTrace),
  ReadTrace(
    rule: "version 00, a fifth field",
    sent: ["traceparent": "00-\(readIds)-01-00"],
    delivered: nil),
  ReadTrace(
    rule: "a higher version, four fields",
    sent: ["traceparent": "cc-\(readIds)-01"],
    delivered: readTrace),
  ReadTrace(
    rule: "a higher version, more after a dash",
    sent: ["traceparent": "cc-\(readIds)-01-what-next"],
    delivered: readTrace),
  ReadTrace(
    rule: "a higher version, more after no dash",
    sent: ["traceparent": "cc-\(readIds)-01x"],
    delivered: nil),
  ReadTrace(
    rule: "version ff",
    sent: ["traceparent": "ff-\(readIds)-01"],
    delivered: nil),
  ReadTrace(
    rule: "an uppercase trace id",
    sent: ["traceparent": "00-4BF92F3577B34DA6A3CE929D0E0E4736-00f067aa0ba902b7-01"],
    delivered: nil),
  ReadTrace(
    rule: "uppercase flags",
    sent: ["traceparent": "00-\(readIds)-0A"],
    delivered: nil),
  ReadTrace(
    rule: "a signed trace id",
    sent: ["traceparent": "00-+bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"],
    delivered: nil),
  ReadTrace(
    rule: "a trace id a digit short",
    sent: ["traceparent": "00-4bf92f3577b34da6a3ce929d0e0e473-00f067aa0ba902b7-011"],
    delivered: nil),
  ReadTrace(
    rule: "an all-zero trace id",
    sent: ["traceparent": "00-00000000000000000000000000000000-00f067aa0ba902b7-01"],
    delivered: nil),
  ReadTrace(
    rule: "an all-zero parent id",
    sent: ["traceparent": "00-4bf92f3577b34da6a3ce929d0e0e4736-0000000000000000-01"],
    delivered: nil),
  ReadTrace(
    rule: "a tracestate, its white space and empty members dropped",
    sent: [
      "traceparent": "00-\(readIds)-01", "tracestate": "congo=t61rcWkgMzE, ,rojo=00f067aa0ba902b7 ",
    ],
    delivered: TraceCarrier(
      traceparent: "00-\(readIds)-01", tracestate: "congo=t61rcWkgMzE,rojo=00f067aa0ba902b7")),
  ReadTrace(
    rule: "a tracestate with an uppercase key",
    sent: ["traceparent": "00-\(readIds)-01", "tracestate": "Congo=t61rcWkgMzE"],
    delivered: readTrace),
  ReadTrace(
    rule: "a tracestate naming a key twice",
    sent: ["traceparent": "00-\(readIds)-01", "tracestate": "congo=1,congo=2"],
    delivered: readTrace),
  ReadTrace(
    rule: "a tracestate member with no value",
    sent: ["traceparent": "00-\(readIds)-01", "tracestate": "congo=1,rojo"],
    delivered: readTrace),
]

extension InstalledTelemetry {
  // W3C Trace Context § 3.2 and § 3.3: the SDK reads a frame's trace itself, never handing
  // OpenTelemetry's reader a `traceparent` it has not read, as that reader stops the process on a
  // version that is not hex (`zz-…`). A `traceparent` W3C does not read is no trace; a
  // `tracestate` that does not parse is discarded and leaves the `traceparent` as it read. With no
  // tracer installed, a frame is delivered in the trace it was sent under, written as version
  // `00`, or in none.
  @Test func aFramesTraceIsReadAsW3CTraceContextReadsOne() async throws {
    let frame = try focusFrame()
    let traces = try await deliveredTraces(
      readTraces.map { sentUnder(.object($0.sent.mapValues(JSONValue.string)), frame) })
    #expect(traces.count == readTraces.count)
    for (read, delivered) in zip(readTraces, traces) {
      #expect(delivered == read.delivered, "\(read.rule)")
    }
  }
}
