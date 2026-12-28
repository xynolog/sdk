import AsyncHTTPClient
import Foundation
import OpenTelemetryApi
import Xynolog

struct Misuse: Error, CustomStringConvertible { let description: String }
extension Dictionary where Key == String, Value == JSONValue {
  func text(_ key: String) throws -> String {
    guard case .string(let value) = self[key] else {
      throw Misuse(description: "\(key) must be text")
    }
    return value
  }
  func optionalText(_ key: String) throws -> String? {
    guard self[key] != nil else { return nil }
    return try text(key)
  }
  func integer(_ key: String) throws -> Int {
    guard case .number(let n) = self[key], n.rounded() == n, n >= Double(Int.min),
      n < Double(Int.max)
    else { throw Misuse(description: "\(key) must be a whole number") }
    return Int(n)
  }
  func optionalBool(_ key: String) throws -> Bool? {
    guard let value = self[key] else { return nil }
    guard case .bool(let flag) = value else { throw Misuse(description: "\(key) must be boolean") }
    return flag
  }
  func object(_ key: String) throws -> [String: JSONValue] {
    guard case .object(let value) = self[key] else {
      throw Misuse(description: "\(key) must be an object")
    }
    return value
  }
  func objects(_ key: String) throws -> [[String: JSONValue]] {
    guard case .array(let values) = self[key] else {
      throw Misuse(description: "\(key) must be a list")
    }
    return try values.map { value in
      guard case .object(let object) = value else {
        throw Misuse(description: "\(key) contains a non-object")
      }
      return object
    }
  }
  func texts(_ key: String) throws -> [String] {
    guard case .array(let values) = self[key] else {
      throw Misuse(description: "\(key) must be a list")
    }
    return try values.map { value in
      guard case .string(let text) = value else {
        throw Misuse(description: "\(key) contains non-text")
      }
      return text
    }
  }
  func decoded<T: Decodable>(_ key: String, as type: T.Type) throws -> T {
    guard let value = self[key] else { throw Misuse(description: "\(key) is required") }
    do {
      return try JSONDecoder().decode(type, from: JSONEncoder().encode(value))
    } catch {
      throw Misuse(description: "\(key) is invalid: \(error)")
    }
  }
  func optional<T: Decodable>(_ key: String, as type: T.Type) throws -> T? {
    guard self[key] != nil else { return nil }
    return try decoded(key, as: type)
  }
}
func encoded<Value: Encodable>(_ value: Value) throws -> JSONValue {
  try JSONDecoder().decode(JSONValue.self, from: JSONEncoder().encode(value))
}
actor Output {
  func say(_ line: ConformanceDriverLine) {
    do {
      var data = try wireJSON(line)
      data.append(10)
      FileHandle.standardOutput.write(data)
    } catch { FileHandle.standardError.write(Data("Cannot encode driver output: \(error)\n".utf8)) }
  }
}
/// Each failure `transport` tells a listener taken now, in the order told, and what ends them: a
/// disposed transport tells nothing more, so a driver ends them once it has disposed it.
func failuresTold(by transport: any Transport) -> (
  AsyncStream<TransportError>, AsyncStream<TransportError>.Continuation
) {
  let (told, telling) = AsyncStream<TransportError>.makeStream()
  transport.tellFailures { telling.yield($0) }
  return (told, telling)
}
func failure(_ error: any Error) -> ConformanceFailure {
  let detail = String(describing: error)
  return switch error {
  case let error as TransportError:
    ConformanceFailure(code: error.code, status: error.status.map(HttpStatus.init), detail: detail)
  case let error as BusRequestError: ConformanceFailure(code: error.code, detail: detail)
  case let error as DelegatedJobError:
    ConformanceFailure(code: error.code, failureClass: error.failureClass, detail: detail)
  default: ConformanceFailure(detail: detail)
  }
}
private actor Renewals {
  private var tokens: [String]
  init(_ tokens: [String]) { self.tokens = tokens }
  func next() -> String? { tokens.isEmpty ? nil : tokens.removeFirst() }
}
private actor Driver {
  let output: Output
  let flush: @Sendable () async -> Void
  let http = HTTPClient(eventLoopGroupProvider: .singleton)
  var transport: HttpTransport?
  /// Ends the failures `transport` told, once it is disposed.
  var telling: AsyncStream<TransportError>.Continuation?
  let live: LiveDriver?
  let worker: WorkerDriver?
  var tasks: [Int: Task<Void, Never>] = [:]
  var abandoned: Set<Int> = []
  var reporters: [Task<Void, Never>] = []
  var holds: [String: [ResourceHold]] = [:]
  /// The directory `upload-held` writes each file in, under the name it is given, made when the
  /// first is written.
  var heldDirectory: URL?
  init(output: Output, mode: String?, flush: @escaping @Sendable () async -> Void) {
    self.output = output
    self.flush = flush
    self.live = mode == "--live" ? LiveDriver(output: output, http: http) : nil
    self.worker = mode == "--worker" ? WorkerDriver(output: output, http: http) : nil
  }
  func accept(_ args: [String: JSONValue]) async {
    let id: Int
    let op: String
    do {
      id = try args.integer("id")
      op = try args.text("op")
    } catch {
      FileHandle.standardError.write(Data("\(error)\n".utf8))
      return
    }
    let supported: Set<String> = [
      "open", "close", "set-token", "listen", "subscribe-resource", "release-resource", "emit",
      "request", "abandon", "put", "upload", "upload-unsized", "upload-held", "resize-held",
      "put-representation", "get", "get-stream", "graph", "annotations", "put-message",
      "put-given-text", "conversation", "conversation-run", "put-anchored-text", "health",
      "status", "current-user", "media-url", "protected-resource-metadata", "sync",
    ]
    let operations =
      worker != nil ? WorkerDriver.operations : live != nil ? LiveDriver.operations : supported
    guard operations.contains(op) else {
      await output.say(.unsupported(ConformanceDriverLineUnsupported(id: id)))
      return
    }
    var immediate: Set<String> = [
      "open", "set-token", "listen", "subscribe-resource", "release-resource", "abandon",
      "resize-held", "sync",
    ]
    // A worker's `close` waits for a list that some cases answer only once a later `sync` is.
    if worker == nil { immediate.insert("close") }
    if immediate.contains(op) || (live != nil && LiveDriver.immediate.contains(op))
      || (worker != nil && WorkerDriver.immediate.contains(op))
    {
      do {
        let value = try await run(op, args: args, id: id)
        await complete(id, value: value)
      } catch { await complete(id, error: error) }
    } else {
      tasks[id] = Task {
        do {
          let value = try await self.run(op, args: args, id: id)
          await self.complete(id, value: value)
        } catch { await self.complete(id, error: error) }
      }
    }
  }
  func complete(_ id: Int, value: JSONValue) async {
    tasks.removeValue(forKey: id)
    if abandoned.remove(id) != nil {
      await output.say(.abandoned(ConformanceDriverLineAbandoned(id: id)))
    } else {
      await output.say(.ok(ConformanceDriverLineOk(id: id, ok: value)))
    }
  }
  func complete(_ id: Int, error: any Error) async {
    tasks.removeValue(forKey: id)
    if abandoned.remove(id) != nil {
      await output.say(.abandoned(ConformanceDriverLineAbandoned(id: id)))
    } else if let misuse = error as? Misuse {
      await output.say(.misuse(ConformanceDriverLineMisuse(id: id, misuse: misuse.description)))
    } else {
      await output.say(.failed(ConformanceDriverLineFailed(id: id, error: failure(error))))
    }
  }
  func current() throws -> HttpTransport {
    guard let transport else { throw Misuse(description: "No transport is open") }
    return transport
  }
  func run(_ op: String, args: [String: JSONValue], id: Int) async throws -> JSONValue {
    if let worker {
      let answer = try await worker.run(op, args: args)
      if op == "close" { await flush() }
      return answer
    }
    if let live {
      let answer = try await live.run(op, args: args)
      if op == "close" { await flush() }
      return answer
    }
    switch op {
    case "open":
      guard transport == nil else { throw Misuse(description: "A transport is already open") }
      var timing = TransportTiming()
      try refuseUnheld(setting(&timing, TransportTiming.timingRows, from: args.timingRows()))
      let refresh: (@Sendable (String?) async throws -> String?)?
      if args["renewals"] != nil {
        let renewals = Renewals(try args.texts("renewals"))
        refresh = { _ in await renewals.next() }
      } else {
        refresh = nil
      }
      let client = HttpTransport(
        baseUrl: try args.text("baseUrl"), httpClient: http, token: try args.text("token"),
        channels: try args.texts("channels"), timing: timing, refresher: refresh)
      transport = client
      let (errors, telling) = failuresTold(by: client)
      self.telling = telling
      let output = self.output
      reporters.append(
        Task {
          for await state in client.state {
            await output.say(.state(ConformanceDriverLineState(state: state.rawValue)))
          }
        })
      reporters.append(
        Task {
          for await error in errors {
            await output.say(.errorStream(ConformanceDriverLineErrorStream(error: failure(error))))
          }
        })
      return .null
    case "close":
      try current().dispose()
      telling?.finish()
      await flush()
      return .null
    case "set-token":
      try await current().setToken(args.text("token"))
      return .null
    case "listen":
      let channel = try args.text("channel")
      let frames = try await current().frames([channel])
      let output = self.output
      reporters.append(
        Task {
          do {
            for try await carried in frames {
              let frame: ReceivedFrame
              switch carried {
              case .frame(let delivered): frame = delivered
              // The suite's backend sends only frames BusFrame allows, and its lines have none for
              // a refusal: a frame the transport refused is its bug, which ends the driver.
              case .refused(let refusal):
                FileHandle.standardError.write(
                  Data(
                    ("the transport refused a frame on \(channel): \(refusal.reason.rawValue), "
                      + "at its `\(refusal.member)`\n").utf8))
                exit(1)
              }
              await output.say(
                .frame(
                  ConformanceDriverLineFrame(
                    frame: ConformanceDriverLineFrameFrame(
                      channel: frame.channel, payload: .object(frame.payload),
                      correlationId: frame.correlationId, scope: frame.scope,
                      trace: frame.trace))))
            }
          } catch {}
        })
      return .null
    case "subscribe-resource":
      let resource = try args.decoded("resource", as: ResourceId.self)
      let hold = try await current().subscribeToResource(resource)
      holds[resource.value, default: []].append(hold)
      return .null
    case "release-resource":
      let resource = try args.text("resource")
      guard let hold = holds[resource]?.popLast() else {
        throw Misuse(description: "No hold on \(resource)")
      }
      hold.dispose()
      return .null
    case "abandon":
      let target = try args.integer("request")
      guard let task = tasks[target], !abandoned.contains(target) else {
        throw Misuse(description: "No such unsettled operation")
      }
      abandoned.insert(target)
      task.cancel()
      return .null
    case "emit":
      let transport = try current()
      let channel = try args.text("channel")
      let payload = try args.object("payload")
      let scope = try args.optional("scope", as: ResourceId.self)
      let correlationId = try args.optionalText("correlationId")
      let emitted = { (trace: TraceCarrier?) in
        try await transport.emit(
          channel: channel, payload: payload, scope: scope, correlationId: correlationId,
          trace: trace)
      }
      // Given `continuing`, the emit is made in a span `caller` of that trace, and given `child`
      // as well, in caller's child `callee`.
      let child = try args.optionalBool("child") ?? false
      let count: Int?
      switch (try args.optionalText("continuing"), child) {
      case (nil, false): count = try await emitted(nil)
      case (nil, true):
        throw Misuse(description: "child is a child of the span continuing opens")
      case (let traceparent?, _):
        let caller = await begun(
          "caller", kind: .internal, continuing: TraceCarrier(traceparent: traceparent))
        defer { caller.end() }
        if child {
          let callee = begun("callee", kind: .internal, parent: caller.context)
          defer { callee.end() }
          count = try await within(callee.context) { try await emitted(trace(of: callee.context)) }
        } else {
          count = try await within(caller.context) { try await emitted(trace(of: caller.context)) }
        }
      }
      return count.map { .object(["subscribers": .number(Double($0))]) } ?? .object([:])
    case "request":
      let response = try await resultOf(
        args.text("operation"), args.object("payload"), over: current(),
        timeoutMs: args.integer("timeoutMs"), clock: ContinuousClock(), trace: nil, enqueued: nil
      ).payload
      return .object(response["response"].map { ["response": $0] } ?? [:])
    case "health": return try await encoded(current().healthCheck())
    case "status": return try await encoded(current().getStatus())
    case "current-user": return try await encoded(current().getCurrentUser())
    case "protected-resource-metadata":
      return try await encoded(current().getProtectedResourceMetadata())
    case "media-url":
      return try await encoded(
        current().getMediaUrl(
          args.decoded("resource", as: ResourceId.self), checksum: args.text("checksum")))
    case "graph":
      return try await encoded(
        current().getResourceGraph(args.decoded("resource", as: ResourceId.self)))
    case "annotations":
      return try await encoded(
        current().getAnnotations(args.decoded("resource", as: ResourceId.self)))
    case "conversation":
      return try await encoded(
        current().getConversation(args.decoded("conversation", as: ConversationId.self)))
    case "conversation-run":
      return try await encoded(
        current().getConversationRun(
          conversation: args.decoded("conversation", as: ConversationId.self),
          run: args.decoded("run", as: RunId.self)))
    case "put-message":
      let upload = try current().putMessage(
        conversation: args.decoded("conversation", as: ConversationId.self),
        turn: args.decoded("turn", as: TurnId.self),
        request: PutMessageRequest(
          name: args.text("name"), file: byteSourceOf(base64Bytes(args)),
          format: args.text("format"),
          priorTurnId: args.optional("priorTurnId", as: TurnId.self),
          runId: args.optional("runId", as: RunId.self),
          instrument: args.optional("instrument", as: [Instrument].self)))
      defer { upload.dispose() }
      return try await encoded(upload.completed())
    case "put-given-text":
      let upload = try current().putGivenText(
        PutGivenTextRequest(
          madeAs: args.decoded("madeAs", as: GivenTextKind.self),
          file: byteSourceOf(base64Bytes(args))))
      defer { upload.dispose() }
      return try await encoded(upload.completed())
    case "get", "get-stream":
      let client = try current()
      let resource = try args.decoded("resource", as: ResourceId.self)
      let checksum = try args.optionalText("checksum")
      let bytes: Data
      let contentType: String
      if op == "get" {
        let read = try await client.getBinary(resource, checksum: checksum)
        bytes = read.data.value
        contentType = read.contentType
      } else {
        let read = try await client.getBinaryStream(resource, checksum: checksum)
        defer { read.stream.dispose() }
        var data = Data()
        for try await chunk in read.stream { data.append(chunk) }
        bytes = data
        contentType = read.contentType
      }
      return .object([
        "contentType": .string(contentType), "bytes": .string(bytes.base64EncodedString()),
      ])
    case "resize-held":
      let name = try args.text("file")
      guard let url = heldDirectory?.appendingPathComponent(name),
        FileManager.default.fileExists(atPath: url.path)
      else { throw Misuse(description: "No held file \(name)") }
      try base64Bytes(args).write(to: url)
      return .null
    case "put-representation":
      return try encoded(
        await current().putRepresentation(
          resource: args.decoded("resource", as: ResourceId.self), request: furtherFile(args)
        ).completed())
    case "put-anchored-text":
      return try encoded(
        await current().putAnchoredText(
          resource: args.decoded("resource", as: ResourceId.self),
          request: PutAnchoredTextRequest(
            file: byteSourceOf(base64Bytes(args)),
            instrument: args.optional("instrument", as: [Instrument].self),
            jobId: args.optional("jobId", as: JobId.self),
            attempt: args.optional("attempt", as: JobAttempt.self),
            contentChecksum: args.text("contentChecksum"),
            replaces: args.optionalText("replaces"), language: args.optionalText("language"))
        ).completed())
    case "put", "upload", "upload-unsized", "upload-held":
      let data = try base64Bytes(args)
      let file: ByteSource
      switch op {
      case "upload-held":
        // A file the driver writes and keeps, given as the host's own handle to it.
        let url = try heldDirectoryMade().appendingPathComponent(args.text("file"))
        try data.write(to: url)
        file = .held(url)
      case "upload-unsized":
        // The same bytes, opened afresh each time they are asked for, stating no length.
        guard case .produced(let open, _) = byteSourceOf(data) else {
          preconditionFailure("Bytes held whole are a produced source")
        }
        file = .produced(open: open, length: nil)
      default: file = byteSourceOf(data)
      }
      let request = PutBinaryRequest(
        name: try args.text("name"), file: file, format: try args.text("format"),
        storageUri: try args.text("storageUri"), language: try args.optionalText("language"),
        representations: args["representations"] == nil
          ? nil
          : try args.objects("representations").map(furtherFile),
        entityTypes: args["entityTypes"] == nil ? nil : try args.texts("entityTypes"),
        sourceAnnotationId: try args.optional("sourceAnnotationId", as: AnnotationId.self),
        sourceResourceId: try args.optional("sourceResourceId", as: ResourceId.self),
        generationPrompt: try args.optionalText("generationPrompt"),
        originatedFrom: try args.optional("originatedFrom", as: ResourceOrigin.self),
        instrument: try args.optional("instrument", as: [Instrument].self),
        jobId: try args.optional("jobId", as: JobId.self),
        attempt: try args.optional("attempt", as: JobAttempt.self),
        isDraft: try args.optionalBool("isDraft"), cloneToken: try args.optionalText("cloneToken"),
        archiveOriginal: try args.optionalBool("archiveOriginal"))
      let upload = try current().putBinary(request)
      defer { upload.dispose() }
      let progress: Task<Void, Never>?
      if op != "put" {
        let output = self.output
        progress = Task {
          do {
            // The driver protocol reports the bytes sent: the upload's start and its end are its
            // answer's.
            for try await case .progress(let sent) in upload {
              await output.say(
                .progress(
                  ConformanceDriverLineProgress(
                    progress: ConformanceDriverLineProgressProgress(
                      upload: id, bytesUploaded: sent.bytesUploaded, totalBytes: sent.totalBytes))))
            }
          } catch {}
        }
      } else {
        progress = nil
      }
      do {
        let response = try await upload.completed()
        if let progress { await progress.value }
        return try encoded(response)
      } catch {
        progress?.cancel()
        throw error
      }
    case "sync": return .null
    default: throw Misuse(description: "Unknown operation \(op)")
    }
  }
  func base64Bytes(_ args: [String: JSONValue]) throws -> Data {
    guard let data = Data(base64Encoded: try args.text("bytes")) else {
      throw Misuse(description: "bytes is not base64")
    }
    return data
  }
  /// The file beside a resource's display that `args` state.
  func furtherFile(_ args: [String: JSONValue]) throws -> PutRepresentationRequest {
    PutRepresentationRequest(
      file: byteSourceOf(try base64Bytes(args)), format: try args.text("format"),
      rel: try args.decoded("rel", as: AddedRepresentationRole.self),
      storageUri: try args.text("storageUri"), language: try args.optionalText("language"),
      instrument: try args.optional("instrument", as: [Instrument].self))
  }
  func heldDirectoryMade() throws -> URL {
    if let heldDirectory { return heldDirectory }
    let made = FileManager.default.temporaryDirectory.appendingPathComponent(
      "xynolog-driver-" + UUID().uuidString)
    try FileManager.default.createDirectory(at: made, withIntermediateDirectories: false)
    heldDirectory = made
    return made
  }
  func finish() async {
    transport?.dispose()
    await live?.finish()
    await worker?.finish()
    let pending = Array(tasks.values)
    for task in pending { task.cancel() }
    for task in pending { await task.value }
    for reporter in reporters { reporter.cancel() }
    for reporter in reporters { await reporter.value }
    if let heldDirectory { try? FileManager.default.removeItem(at: heldDirectory) }
    try? await http.shutdown()
  }
}

@main
struct WireDriver {
  static func main() async {
    let telemetry = DriverTelemetry(
      endpoint: ProcessInfo.processInfo.environment["OTEL_EXPORTER_OTLP_ENDPOINT"])
    let output = Output()
    let driver = Driver(output: output, mode: CommandLine.arguments.dropFirst().first) {
      await telemetry?.flush()
    }
    await output.say(.ready(ConformanceDriverLineReady()))
    while let line = readLine() {
      do {
        let args = try readJSON([String: JSONValue].self, from: Data(line.utf8))
        await driver.accept(args)
      } catch { FileHandle.standardError.write(Data("Invalid driver input: \(error)\n".utf8)) }
    }
    await driver.finish()
    telemetry?.finish()
  }
}
