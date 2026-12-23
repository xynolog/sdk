import AsyncHTTPClient
import Foundation
import NIOCore
import OpenTelemetryApi
import Synchronization

#if canImport(Darwin)
  import Darwin
#else
  import Glibc
#endif

/// Awaited, an upload gives the resource it created; iterated, what it reports as it goes:
/// `started` before any bytes are sent, `progress` as they are sent, and `finished` with the
/// resource made, once the knowledge base has answered. What it reports sent is its source's bytes,
/// never what carries them, and its last such report is all of them: an empty source reports 0.
/// Each report states the size when its source states its length, and states none when it does
/// not. An upload that fails throws to its awaiter, and its reports end without `finished`.
public final class Upload: AsyncSequence, Sendable {
  public typealias Element = UploadProgress
  public typealias AsyncIterator = Events<UploadProgress>.AsyncIterator
  private let progress: Events<UploadProgress>
  private let task: Task<CreateResourceResponse, any Error>
  public init(task: Task<CreateResourceResponse, any Error>, progress: Events<UploadProgress>) {
    self.task = task
    self.progress = progress
  }
  public func makeAsyncIterator() -> AsyncIterator { progress.makeAsyncIterator() }
  public func completed() async throws -> CreateResourceResponse {
    try await withTaskCancellationHandler {
      try await task.value
    } onCancel: {
      task.cancel()
    }
  }
  public func dispose() {
    task.cancel()
    progress.dispose()
  }
}
extension ResourceRepresentationStream {
  /// A content response's bytes as they arrive, each read when its reader asks for it.
  init(
    response: HTTPClientResponse, lifetime: Lifetime,
    onEnd: @escaping @Sendable () async -> Void = {}
  ) throws {
    guard let contentType = response.headers.first(name: "Content-Type") else {
      throw TransportError(.error, "Content response has no Content-Type")
    }
    let (demands, demand) = AsyncStream<Void>.makeStream(bufferingPolicy: .unbounded)
    let (stream, continuation) = AsyncThrowingStream<Data, any Error>.makeStream(
      bufferingPolicy: .unbounded)
    let id = UUID()
    let task = spawn {
      defer {
        lifetime.forget(id)
        demand.finish()
      }
      var failure: (any Error)?
      do {
        try await waitingOnNetwork(.body) {
          var source = response.body.makeAsyncIterator()
          for await _ in demands {
            guard let buffer = try await source.next() else { break }
            continuation.yield(Data(buffer.readableBytesView))
          }
        }
      } catch { failure = error }
      await onEnd()
      continuation.finish(throwing: failure)
    }
    lifetime.keep(task, id: id)
    self.init(
      stream: Events(
        stream, demand: { demand.yield(()) },
        stop: {
          demand.finish()
          task.cancel()
          continuation.finish()
        }),
      contentType: contentType)
  }
}

/// An upload's multipart body: its fields and its file's header, then its file's bytes as its
/// source gives them, then the closing boundary.
private struct Multipart: Sendable {
  let boundary = "xynolog-" + UUID().uuidString
  let head: Data
  let tail: Data
  init(_ request: PutBinaryRequest) throws {
    guard !request.format.contains("\r"), !request.format.contains("\n") else {
      throw TransportError(.error, "Invalid multipart content type")
    }
    func json<Value: Encodable>(_ value: Value) throws -> String {
      String(decoding: try wireJSON(value), as: UTF8.self)
    }
    let form = ResourceUpload(
      name: request.name, file: Binary(Data()), format: request.format,
      storageUri: request.storageUri,
      language: request.language,
      entityTypes: try request.entityTypes.flatMap { $0.isEmpty ? nil : try json($0) },
      sourceAnnotationId: request.sourceAnnotationId, sourceResourceId: request.sourceResourceId,
      generationPrompt: request.generationPrompt,
      originatedFrom: try request.originatedFrom.map { try json($0) },
      generator: try request.generator.map { try json($0) },
      jobId: request.jobId, isDraft: request.isDraft.map(String.init),
      cloneToken: request.cloneToken, archiveOriginal: request.archiveOriginal.map(String.init))
    let fields = try JSONDecoder().decode(
      [String: JSONValue].self, from: JSONEncoder().encode(form))
    var data = Data()
    for name in fields.keys.sorted() where name != UploadField.file.rawValue {
      guard case .string(let value) = fields[name] else {
        throw TransportError(.error, "Multipart field \(name) is not text")
      }
      data.append(
        Data(
          "--\(boundary)\r\nContent-Disposition: form-data; name=\"\(quoted(name))\"\r\n\r\n\(value)\r\n"
            .utf8))
    }
    data.append(
      Data(
        "--\(boundary)\r\nContent-Disposition: form-data; name=\"\(UploadField.file.rawValue)\"; filename=\"\(quoted(request.name))\"\r\nContent-Type: \(request.format)\r\n\r\n"
          .utf8))
    head = data
    tail = Data("\r\n--\(boundary)--\r\n".utf8)
  }
  /// The whole body's length, when its file's, `file`, is stated.
  func length(withFile file: Int64?) -> Int? {
    file.map { head.count + Int($0) + tail.count }
  }
}
extension GatewayRoute {
  /// The route's path for `resource`: its `{id}`, the id as it is, which the rule an id is held to
  /// keeps to one segment.
  fileprivate func path(for resource: ResourceId) -> String {
    path.replacingOccurrences(of: "{id}", with: resource.value)
  }
}
private func quoted(_ value: String) -> String {
  value.replacingOccurrences(of: "\"", with: "%22").replacingOccurrences(of: "\r", with: "%0D")
    .replacingOccurrences(of: "\n", with: "%0A")
}
/// The error an upload whose source failed ends with: it is not sent again.
private func sourceFailed(_ why: String, cause: (any Error)?) -> TransportError {
  TransportError(.error, "The upload's source failed: " + why, cause: cause)
}
/// Why a sending's source failed, once it has: the error its upload ends with.
private final class SourceFailure: Sendable {
  private let failure = Mutex<TransportError?>(nil)
  var met: TransportError? { failure.withLock { $0 } }
  func record(_ why: String, cause: (any Error)?) -> TransportError {
    let met = sourceFailed(why, cause: cause)
    failure.withLock { $0 = $0 ?? met }
    return met
  }
}
/// One sending's opening of an upload's source: its bytes, released however the sending ends, and
/// the length it states. A held file states one length for its whole upload: `stated`, the size its
/// first sending found, or nil when this is that first sending.
private struct OpenedSource {
  let bytes: Events<Data>
  let length: Int64?
  init(_ source: ByteSource, stated: Int64?, failures: Broadcast<TransportError>)
    throws(TransportError)
  {
    switch source {
    case .produced(let open, let length):
      bytes = open()
      self.length = length
    case .held(let url):
      let file = try HeldFile(url, stated: stated, failures: failures)
      bytes = Events(
        AsyncThrowingStream(unfolding: { try file.read() }), stop: { file.release() })
      length = file.size
    }
  }
}
/// A held file, opened for one sending: read from its first byte, at most 64 KiB at a time, and
/// closed when the sending releases it. A close that fails changes nothing of the upload: it is
/// told to the transport's failure listeners.
private final class HeldFile: Sendable {
  private struct Released: Error {}
  private let handle: Mutex<FileHandle?>
  private let failures: Broadcast<TransportError>
  /// The length it states: the size it had when its upload began.
  let size: Int64
  /// Opens the file at `url` for a sending of an upload that states `stated`, the size its first
  /// sending found, or nil when this is that first sending. A file found another size fails.
  init(_ url: URL, stated: Int64?, failures: Broadcast<TransportError>) throws(TransportError) {
    guard url.isFileURL else { throw sourceFailed("\(url) is not a file URL", cause: nil) }
    self.failures = failures
    let opened: FileHandle
    do {
      opened = try FileHandle(forReadingFrom: url)
    } catch {
      throw sourceFailed("\(url.path) could not be opened: \(error)", cause: error)
    }
    // Its size and its kind are read from the file opened: one that is not a regular file, a
    // directory among them, cannot be opened as one.
    var status = stat()
    guard fstat(opened.fileDescriptor, &status) == 0 else {
      let code = errno
      Self.close(opened, failures: failures)
      throw sourceFailed(
        "\(url.path) could not be read: \(String(cString: strerror(code)))",
        cause: POSIXErrorCode(rawValue: code).map { POSIXError($0) })
    }
    guard (status.st_mode & S_IFMT) == S_IFREG else {
      Self.close(opened, failures: failures)
      throw sourceFailed("\(url.path) could not be opened: it is not a regular file", cause: nil)
    }
    let found = Int64(status.st_size)
    if let stated, found != stated {
      Self.close(opened, failures: failures)
      throw sourceFailed("\(url.path) is \(found) bytes, not the \(stated) it states", cause: nil)
    }
    size = found
    handle = Mutex(opened)
  }
  /// Its next bytes, or nil at its end.
  func read() throws -> Data? {
    try handle.withLock { handle in
      guard let handle else { throw Released() }
      guard let bytes = try handle.read(upToCount: 64 * 1024), !bytes.isEmpty else { return nil }
      return bytes
    }
  }
  func release() {
    let held = handle.withLock { handle in
      defer { handle = nil }
      return handle
    }
    if let held { Self.close(held, failures: failures) }
  }
  private static func close(_ handle: FileHandle, failures: Broadcast<TransportError>) {
    do {
      try handle.close()
    } catch {
      failures.yield(
        TransportError(.error, "The upload's source could not be closed: \(error)", cause: error))
    }
  }
}
/// One sending's body: the form's head, the bytes of the file's opening as they come, and the
/// form's tail, at most 64 KiB at a time. It reports how many of the file's bytes it has sent. It
/// fails, recording why in `failure`, when the file fails or gives other than the length it states.
private struct UploadBytes: AsyncSequence, Sendable {
  typealias Element = ByteBuffer
  let form: Multipart
  let file: Events<Data>
  let length: Int64?
  let failure: SourceFailure
  let report: @Sendable (Int) -> Void
  struct AsyncIterator: AsyncIteratorProtocol {
    let tail: Data
    var file: Events<Data>.AsyncIterator
    let length: Int64?
    let failure: SourceFailure
    let report: @Sendable (Int) -> Void
    var current: Data
    var offset: Data.Index
    var currentIsFile = false
    var fileEnded = false
    var received = 0
    var sent = 0
    mutating func next() async throws -> ByteBuffer? {
      try Task.checkCancellation()
      while offset == current.endIndex {
        if fileEnded { return nil }
        if let chunk = try await nextOfFile() {
          current = chunk
          currentIsFile = true
        } else {
          fileEnded = true
          report(sent)
          current = tail
          currentIsFile = false
        }
        offset = current.startIndex
      }
      let end = Swift.min(offset + 64 * 1024, current.endIndex)
      let chunk = ByteBuffer(bytes: current[offset..<end])
      if currentIsFile {
        sent += end - offset
        report(sent)
      }
      offset = end
      return chunk
    }
    /// The file's next chunk, or nil at its end, none of it past the length the file states.
    mutating func nextOfFile() async throws -> Data? {
      let chunk: Data?
      do {
        chunk = try await file.next()
      } catch is CancellationError {
        throw CancellationError()
      } catch {
        throw failure.record("\(error)", cause: error)
      }
      guard let chunk else {
        // A cancelled reader's stream ends as if it had given every byte.
        try Task.checkCancellation()
        if let length, Int64(received) != length {
          throw failure.record(
            "it gave \(received) bytes of the \(length) it states", cause: nil)
        }
        return nil
      }
      received += chunk.count
      if let length, Int64(received) > length {
        throw failure.record("it gave more than the \(length) bytes it states", cause: nil)
      }
      return chunk
    }
  }
  func makeAsyncIterator() -> AsyncIterator {
    AsyncIterator(
      tail: form.tail, file: file.makeAsyncIterator(), length: length, failure: failure,
      report: report, current: form.head, offset: form.head.startIndex)
  }
}
extension HttpTransport: ContentTransport {
  public nonisolated func putBinary(_ request: PutBinaryRequest) -> Upload {
    let (stream, continuation) = AsyncThrowingStream<UploadProgress, any Error>.makeStream(
      bufferingPolicy: .unbounded)
    let life = lifetime
    let id = UUID()
    let task = spawn(on: self) { transport in
      defer {
        continuation.finish()
        life.forget(id)
      }
      return try await transport.sendUpload(request, progress: continuation)
    }
    life.keep(task, id: id)
    return Upload(
      task: task,
      progress: Events(
        stream,
        stop: {
          task.cancel()
          continuation.finish()
        }))
  }
  private func sendUpload(
    _ request: PutBinaryRequest,
    progress: AsyncThrowingStream<UploadProgress, any Error>.Continuation
  ) async throws -> CreateResourceResponse {
    let upload = transportSpan(
      .contentPut, attributes: [attributeContentFormat: .string(request.format)])
    defer { upload.end() }
    let form = try Multipart(request)
    let http = self.http
    let highWater = Mutex(-1)
    var started = false
    /// The length the upload states, once its first sending has opened its source.
    var stated: Int64?
    let idempotencyKey = UUID().uuidString
    var credential = token
    var renewed = false
    let route = GatewayRoute.uploadResource
    var resend = OneResend(method: route.method, keyed: true, clock: clock)
    while true {
      try Task.checkCancellation()
      if lifetime.ended { throw CancellationError() }
      // Each sending opens the file afresh, and releases what it opened however it ends.
      let file: OpenedSource
      do {
        file = try OpenedSource(request.file, stated: stated, failures: failureEvents)
      } catch {
        // A held file that cannot be opened has no size: the upload begins stating none, and
        // ends with its source's failure.
        if !started { progress.yield(.started(UploadProgressStarted(totalBytes: nil))) }
        failureEvents.yield(error)
        throw error
      }
      defer { file.bytes.dispose() }
      let total = file.length.map { Int($0) }
      if !started {
        started = true
        stated = file.length
        // A held file's size is known once it is opened, so the upload begins here.
        var logged: [String: JSONValue] = [
          "name": .string(request.name), "format": .string(request.format),
          "storageUri": .string(request.storageUri),
        ]
        if let length = file.length {
          upload.setAttribute(key: attributeContentSizeBytes, value: .int(Int(length)))
          logged["sizeBytes"] = .number(Double(length))
        }
        progress.yield(.started(UploadProgressStarted(totalBytes: total)))
        BusLog.line(
          .put, channel: "content", payload: logged, scope: nil, correlationID: nil,
          traceparent: traceCarrier(upload)["traceparent"])
      }
      let report: @Sendable (Int) -> Void = { sent in
        let newer = highWater.withLock { previous in
          if sent <= previous { return false }
          previous = sent
          return true
        }
        if newer {
          progress.yield(
            .progress(UploadProgressProgress(bytesUploaded: sent, totalBytes: total)))
        }
      }
      var wire = HTTPClientRequest(url: baseUrl + route.path)
      wire.method = .RAW(value: route.method)
      for (key, value) in traceCarrier(upload) { wire.headers.add(name: key, value: value) }
      wire.headers.add(
        name: "Content-Type",
        value: GatewayMedia.uploadResourceSends + "; boundary=" + form.boundary)
      wire.headers.add(name: GatewayRequestHeader.idempotencyKey, value: idempotencyKey)
      if let credential { wire.headers.add(name: "Authorization", value: "Bearer " + credential) }
      let failure = SourceFailure()
      wire.body = .stream(
        UploadBytes(
          form: form, file: file.bytes, length: file.length, failure: failure, report: report),
        length: form.length(withFile: file.length).map { .known(Int64($0)) } ?? .unknown)
      do {
        let response: HTTPClientResponse
        do {
          response = try await waitingOnNetwork(.head) {
            try await http.execute(wire, deadline: .distantFuture)
          }
        } catch {
          if Task.isCancelled || lifetime.ended { throw CancellationError() }
          // A source that failed ends the upload: it is not the network's failure to answer.
          if let met = failure.met { throw met }
          if try await resend.afterNoAnswer() { continue }
          throw TransportError(
            .unavailable, "\(route.method) \(route.path) got no answer: \(error)")
        }
        if let met = failure.met { throw met }
        if !(200..<300).contains(Int(response.status.code)) {
          let failure = await Self.refusal(
            response, path: route.path, deadlineMs: timing.httpRequestTimeoutMs, clock: clock)
          if failure.reason == .unauthorized {
            if !renewed {
              renewed = true
              if let newToken = try await renew(refused: credential) {
                credential = newToken
                continue
              }
            }
          } else if try await resend.after(failure) {
            continue
          }
          throw failure
        }
        let data = try await waitingOnNetwork(.body) {
          var data = Data()
          for try await chunk in response.body { data.append(contentsOf: chunk.readableBytesView) }
          return data
        }
        let created = try readJSON(CreateResourceResponse.self, from: data)
        progress.yield(.finished(UploadProgressFinished(resourceId: created.resourceId)))
        return created
      } catch {
        if Task.isCancelled || lifetime.ended { throw CancellationError() }
        let failure =
          (error as? TransportError) ?? TransportError(.error, "Upload failed: \(error)")
        failureEvents.yield(failure)
        throw failure
      }
    }
  }
  public func getBinaryStream(_ resource: ResourceId) async throws
    -> ResourceRepresentationStream
  {
    try await owned { owner in
      let read = StreamingReadTrace(resource)
      do {
        let trace = await read.headers()
        BusLog.line(
          .get, channel: "content",
          payload: ["resourceId": .string(resource.value), "stream": .bool(true)], scope: nil,
          correlationID: nil, traceparent: trace["traceparent"])
        let exchange = try await owner.begin(
          method: GatewayRoute.getResourceRepresentation.method,
          path: GatewayRoute.getResourceRepresentation.path(for: resource), trace: trace)
        return try ResourceRepresentationStream(
          response: exchange.response, lifetime: owner.lifetime, onEnd: { await read.end() })
      } catch {
        await read.end()
        throw error
      }
    }
  }
  public func getBinary(_ resource: ResourceId) async throws -> ResourceRepresentation {
    try await owned { owner in
      let read = transportSpan(
        .contentGet, attributes: [attributeResourceId: .string(resource.value)])
      defer { read.end() }
      BusLog.line(
        .get, channel: "content", payload: ["resourceId": .string(resource.value)], scope: nil,
        correlationID: nil, traceparent: traceCarrier(read)["traceparent"])
      let exchange = try await owner.begin(
        method: GatewayRoute.getResourceRepresentation.method,
        path: GatewayRoute.getResourceRepresentation.path(for: resource), trace: traceCarrier(read))
      do {
        let read = try ResourceRepresentationStream(
          response: exchange.response, lifetime: owner.lifetime)
        defer { read.stream.dispose() }
        return try await within(exchange.remaining(), on: owner.clock) {
          var data = Data()
          for try await chunk in read.stream { data.append(chunk) }
          return ResourceRepresentation(data: Binary(data), contentType: read.contentType)
        }
      } catch {
        if Task.isCancelled || owner.lifetime.ended { throw CancellationError() }
        let failure = TransportError(
          .unavailable,
          "\(GatewayRoute.getResourceRepresentation.method) "
            + "\(GatewayRoute.getResourceRepresentation.path(for: resource)) could not finish"
            + unanswered(error, within: owner.timing.httpRequestTimeoutMs)
        )
        owner.failureEvents.yield(failure)
        throw failure
      }
    }
  }
  public func getResourceGraph(_ resource: ResourceId) async throws -> GetResourceResponse {
    let read = transportSpan(
      .contentGetGraph, attributes: [attributeResourceId: .string(resource.value)])
    defer { read.end() }
    BusLog.line(
      .get, channel: "content",
      payload: ["resourceId": .string(resource.value), "graph": .bool(true)], scope: nil,
      correlationID: nil, traceparent: traceCarrier(read)["traceparent"])
    return try await answer(
      GetResourceResponse.self, method: GatewayRoute.getResourceJsonLd.method,
      path: GatewayRoute.getResourceJsonLd.path(for: resource),
      trace: traceCarrier(read))
  }
  public func getAnnotations(_ resource: ResourceId) async throws -> GetAnnotationsResponse {
    let read = transportSpan(
      .contentGetAnnotations, attributes: [attributeResourceId: .string(resource.value)])
    defer { read.end() }
    BusLog.line(
      .get, channel: "content",
      payload: ["resourceId": .string(resource.value), "annotations": .bool(true)], scope: nil,
      correlationID: nil, traceparent: traceCarrier(read)["traceparent"])
    return try await answer(
      GetAnnotationsResponse.self, method: GatewayRoute.getResourceAnnotations.method,
      path: GatewayRoute.getResourceAnnotations.path(for: resource),
      trace: traceCarrier(read))
  }
  public func getAnchoredText(_ resource: ResourceId) async throws -> AnchoredTextAnswer {
    let read = transportSpan(
      .contentGetAnchoredText, attributes: [attributeResourceId: .string(resource.value)])
    defer { read.end() }
    BusLog.line(
      .get, channel: "content",
      payload: ["resourceId": .string(resource.value), "anchoredText": .bool(true)], scope: nil,
      correlationID: nil, traceparent: traceCarrier(read)["traceparent"])
    return try await answer(
      AnchoredTextAnswer.self, method: GatewayRoute.getResourceAnchoredText.method,
      path: GatewayRoute.getResourceAnchoredText.path(for: resource),
      trace: traceCarrier(read))
  }
}
