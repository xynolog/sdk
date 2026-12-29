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

/// Awaited, an upload gives what the knowledge base answered: the resource it created, or the
/// representation it added to one. Iterated, it gives what it reports as it goes: `started` before
/// any bytes are sent, `progress` as they are sent, and `finished` with the resource, once the
/// knowledge base has answered. What it reports sent is its sources' bytes, those of all its files
/// in one count, never what carries them, and its last such report is all of them: an upload of no
/// bytes reports 0. Each report states the size when every source states its length, and states
/// none when one does not. An upload that fails throws to its awaiter, and its reports end without
/// `finished`.
public final class Upload<Answer: Sendable>: AsyncSequence, Sendable {
  public typealias Element = UploadProgress
  public typealias AsyncIterator = Events<UploadProgress>.AsyncIterator
  private let progress: Events<UploadProgress>
  private let task: Task<Answer, any Error>
  public init(task: Task<Answer, any Error>, progress: Events<UploadProgress>) {
    self.task = task
    self.progress = progress
  }
  public func makeAsyncIterator() -> AsyncIterator { progress.makeAsyncIterator() }
  public func completed() async throws -> Answer {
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

/// A file a form carries: its part's name and media type, and the source of its bytes.
private struct FormFile {
  let name: String
  let format: String
  let source: ByteSource
}
/// What a form holds under one of its members: a text, nil when it sends none, or files, a part for
/// each.
private enum FormMember {
  case text(String?)
  case files([FormFile])
}
private func jsonText<Value: Encodable>(_ value: Value) throws -> String {
  String(decoding: try wireJSON(value), as: UTF8.self)
}
// Each request's members are named by a switch over the generated form's, so a member the form
// gains does not compile until the request says what it holds.
extension PutBinaryRequest {
  fileprivate func held(under member: ResourceUploadField) throws -> FormMember {
    switch member {
    case .name: .text(name)
    case .file: .files([FormFile(name: name, format: format, source: file)])
    case .representation: .files((representations ?? []).map(\.formFile))
    case .representationFields:
      .text(
        try representations.flatMap { $0.isEmpty ? nil : try jsonText($0.map { try $0.fields }) })
    case .format: .text(format)
    case .storageUri: .text(storageUri)
    case .language: .text(language)
    case .entityTypes: .text(try entityTypes.flatMap { $0.isEmpty ? nil : try jsonText($0) })
    case .sourceAnnotationId: .text(sourceAnnotationId?.value)
    case .sourceResourceId: .text(sourceResourceId?.value)
    case .generationPrompt: .text(generationPrompt)
    case .originatedFrom: .text(try originatedFrom.map { try jsonText($0) })
    case .instrument: .text(try instrument.map { try jsonText($0) })
    case .jobId: .text(jobId?.value)
    case .attempt: .text(attempt.map { String($0.value) })
    case .isDraft: .text(isDraft.map(String.init))
    case .cloneToken: .text(cloneToken)
    case .archiveOriginal: .text(archiveOriginal.map(String.init))
    }
  }
}
extension PutRepresentationRequest {
  /// Its file, which states no name of its own: what follows the last `/` of where it is stored,
  /// read by its scalars, since a `/` and an accent after it are one character.
  fileprivate var formFile: FormFile {
    let stored = storageUri.unicodeScalars
    let start = stored.lastIndex(of: "/").map { stored.index(after: $0) } ?? stored.startIndex
    return FormFile(name: String(stored[start...]), format: format, source: file)
  }
  /// What is said of it. An empty language is none.
  fileprivate var fields: RepresentationFields {
    get throws {
      RepresentationFields(
        format: format, rel: rel, storageUri: storageUri,
        language: language.flatMap { $0.isEmpty ? nil : $0 },
        instrument: try instrument.map { try jsonText($0) })
    }
  }
  fileprivate func held(under member: RepresentationUploadField) throws -> FormMember {
    switch member {
    case .format: .text(format)
    case .rel: .text(rel.rawValue)
    case .storageUri: .text(storageUri)
    case .language: .text(try fields.language)
    case .instrument: .text(try fields.instrument)
    case .file: .files([formFile])
    }
  }
}
extension PutAnchoredTextRequest {
  /// What is said of it. An empty language is none.
  fileprivate var fields: AnchoredTextFields {
    get throws {
      AnchoredTextFields(
        contentChecksum: contentChecksum, replaces: replaces, jobId: jobId,
        attempt: attempt.map { String($0.value) },
        language: language.flatMap { $0.isEmpty ? nil : $0 },
        instrument: try instrument.map { try jsonText($0) })
    }
  }
  /// Its file has no name of its own: the resource keeps it by what it is for.
  fileprivate func held(under member: AnchoredTextUploadField) throws -> FormMember {
    let fields = try fields
    return switch member {
    case .format: .text(fields.format.rawValue)
    case .rel: .text(fields.rel.rawValue)
    case .contentChecksum: .text(fields.contentChecksum)
    case .replaces: .text(fields.replaces)
    case .jobId: .text(fields.jobId?.value)
    case .attempt: .text(fields.attempt)
    case .language: .text(fields.language)
    case .instrument: .text(fields.instrument)
    case .file:
      .files([FormFile(name: fields.rel.rawValue, format: fields.format.rawValue, source: file)])
    }
  }
}
extension PutMessageRequest {
  fileprivate func held(under member: MessageUploadField) throws -> FormMember {
    switch member {
    case .name: .text(name)
    case .file: .files([FormFile(name: name, format: format, source: file)])
    case .format: .text(format)
    case .priorTurnId: .text(priorTurnId?.value)
    case .runId: .text(runId?.value)
    case .instrument: .text(try instrument.map { try jsonText($0) })
    }
  }
}
extension PutGivenTextRequest {
  /// Its file is named by the word for which text it is, which is all it is known by.
  fileprivate func held(under member: GivenTextUploadField) -> FormMember {
    switch member {
    case .madeAs: .text(madeAs.rawValue)
    case .file:
      .files([
        FormFile(name: madeAs.rawValue, format: givenTextFormat(of: madeAs), source: file)
      ])
    }
  }
}
/// An upload's multipart body: its texts, then each file, its part's header and then its bytes as
/// its source gives them, then the closing boundary.
private struct Multipart: Sendable {
  /// A file, and all the body has between the bytes of the one before it and its own.
  struct File: Sendable {
    let before: Data
    let source: ByteSource
  }
  let boundary = "xynolog-" + UUID().uuidString
  let files: [File]
  let tail: Data
  /// The body of the form that holds `held` of each of its members.
  init<Member: CaseIterable & RawRepresentable<String>>(
    _ held: (Member) throws -> FormMember
  ) throws {
    var texts = ""
    var parts: [(header: String, source: ByteSource)] = []
    for member in Member.allCases {
      let part =
        "--\(boundary)\r\nContent-Disposition: form-data; name=\"\(quoted(member.rawValue))\""
      switch try held(member) {
      case .text(let value):
        if let value { texts += part + "\r\n\r\n\(value)\r\n" }
      case .files(let files):
        for file in files {
          // Read by its scalars: a CR and LF together are one character, which is neither.
          guard !file.format.unicodeScalars.contains(where: { $0 == "\r" || $0 == "\n" }) else {
            throw TransportError(.error, "Invalid multipart content type")
          }
          let header =
            part + "; filename=\"\(quoted(file.name))\"\r\nContent-Type: \(file.format)\r\n\r\n"
          parts.append((header, file.source))
        }
      }
    }
    var before = texts
    var files: [File] = []
    for part in parts {
      files.append(File(before: Data((before + part.header).utf8), source: part.source))
      before = "\r\n"
    }
    self.files = files
    tail = Data("\(before)--\(boundary)--\r\n".utf8)
  }
  /// The whole body's length, when that of its files' bytes together, `bytes`, is stated.
  func length(withFiles bytes: Int?) throws(TransportError) -> Int? {
    try sum([bytes, tail.count] + files.map { $0.before.count })
  }
}
/// The sum of an upload's `lengths`, stated only when each of them is. Its sources can state more
/// than it can be, which fails the upload.
private func sum(_ lengths: [Int?]) throws(TransportError) -> Int? {
  let stated = lengths.compactMap { $0 }
  guard stated.count == lengths.count else { return nil }
  var sum = 0
  for length in stated {
    let (longer, overflow) = sum.addingReportingOverflow(length)
    guard !overflow else {
      throw TransportError(.error, "The upload's files state more bytes than one body can hold")
    }
    sum = longer
  }
  return sum
}
extension GatewayRoute {
  /// The route's path for `resource`: its `{id}`, the id as it is, which the rule an id is held to
  /// keeps to one segment.
  func path(for resource: ResourceId) -> String {
    path.replacingOccurrences(of: "{id}", with: resource.value)
  }
  /// The route's path for the file of `resource` that has `checksum`, which its query names.
  func path(for resource: ResourceId, checksum: String) -> String {
    "\(path(for: resource))?\(GatewayQueryParameter.checksum)=\(encodeUriComponent(checksum))"
  }
  /// The route's path for `conversation`: its `{conversationId}`.
  fileprivate func path(for conversation: ConversationId) -> String {
    path.replacingOccurrences(of: "{conversationId}", with: conversation.value)
  }
  /// The route's path for the turn `turn` of `conversation`.
  fileprivate func path(for conversation: ConversationId, turn: TurnId) -> String {
    path(for: conversation).replacingOccurrences(of: "{turnId}", with: turn.value)
  }
  /// The route's path for the run `run` of `conversation`.
  fileprivate func path(for conversation: ConversationId, run: RunId) -> String {
    path(for: conversation).replacingOccurrences(of: "{runId}", with: run.value)
  }
}
/// The media type of a packed anchored text: what one is uploaded as, and asked for by.
private let packedText =
  AnchoredTextFieldsFormat.applicationVndXynologAnchoredTextPlusJson.rawValue

/// Why a resource has no anchored text to give, where a refusal says so; nil where it says something
/// else.
private func whyAbsent(_ refused: HttpTransport.Refused) -> AnchoredTextAbsent? {
  guard let body = refused.body else { return nil }
  switch refused.failure.status {
  case 406:
    guard let said = try? readJSON(RepresentationNotAcceptable.self, from: body) else { return nil }
    switch said.code {
    case .notYet: return AnchoredTextAbsent(kind: .notYet)
    case .noSuchType: return AnchoredTextAbsent(kind: .noMap)
    }
  case 404:
    guard let said = try? readJSON(RepresentationNotFound.self, from: body),
      said.code == .representation
    else { return nil }
    return AnchoredTextAbsent(kind: .noMap)
  default: return nil
  }
}

/// Where `resource`'s bytes are read: its display's, or, given a `checksum`, those of its
/// representation that has it.
private func bytesPath(for resource: ResourceId, checksum: String?) -> String {
  let route = GatewayRoute.getResourceRepresentation
  guard let checksum else { return route.path(for: resource) }
  return route.path(for: resource, checksum: checksum)
}
/// What the bus log's line says of a read of `resource`'s bytes: the `checksum` it names, when it
/// names one, and that it is a stream, when it is.
private func loggedRead(
  of resource: ResourceId, checksum: String?, streaming: Bool
) -> [String: JSONValue] {
  var logged: [String: JSONValue] = ["resourceId": .string(resource.value)]
  if let checksum { logged["checksum"] = .string(checksum) }
  if streaming { logged["stream"] = .bool(true) }
  return logged
}
/// `value` as a part's header quotes it, so that it ends neither its quotes nor its line. Read by
/// its scalars, as a CR and LF together are one character.
private func quoted(_ value: String) -> String {
  value.unicodeScalars.reduce(into: "") { quoted, scalar in
    switch scalar {
    case "\"": quoted += "%22"
    case "\r": quoted += "%0D"
    case "\n": quoted += "%0A"
    default: quoted.unicodeScalars.append(scalar)
    }
  }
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
/// One sending's opening of one of an upload's sources: its bytes, released however the sending
/// ends, and the length it states. A held file states one length for its whole upload: `stated`,
/// the size its first sending found, or nil when this is that first sending.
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
/// One sending's body: for each file, what the form has before it, then the bytes of its opening as
/// they come; then the form's tail, at most 64 KiB at a time. It reports how many of the files'
/// bytes it has sent, all of them in one count. It fails, recording why in `failure`, when a file
/// fails or gives other than the length it states.
private struct UploadBytes: AsyncSequence, Sendable {
  typealias Element = ByteBuffer
  let form: Multipart
  /// The opening of each of the form's files, in their order.
  let files: [OpenedSource]
  let failure: SourceFailure
  let report: @Sendable (Int) -> Void
  /// A file being read, and how many bytes it has given.
  struct Reading {
    var bytes: Events<Data>.AsyncIterator
    let length: Int64?
    let failure: SourceFailure
    var received: Int64 = 0
    /// The file's next chunk, or nil at its end, none of it past the length the file states.
    mutating func next() async throws -> Data? {
      let chunk: Data?
      do {
        chunk = try await bytes.next()
      } catch is CancellationError {
        throw CancellationError()
      } catch {
        throw failure.record("\(error)", cause: error)
      }
      guard let chunk else {
        // A cancelled reader's stream ends as if it had given every byte.
        try Task.checkCancellation()
        if let length, received != length {
          throw failure.record(
            "it gave \(received) bytes of the \(length) it states", cause: nil)
        }
        return nil
      }
      received += Int64(chunk.count)
      if let length, received > length {
        throw failure.record("it gave more than the \(length) bytes it states", cause: nil)
      }
      return chunk
    }
  }
  struct AsyncIterator: AsyncIteratorProtocol {
    /// The files not yet begun, each with what the form has before it.
    var unread: ArraySlice<(before: Data, file: OpenedSource)>
    /// What is left of the form after its files, until it is sent.
    var tail: Data?
    let failure: SourceFailure
    let report: @Sendable (Int) -> Void
    var reading: Reading?
    var current = Data()
    var offset = 0
    var currentIsFile = false
    var sent = 0
    mutating func next() async throws -> ByteBuffer? {
      try Task.checkCancellation()
      while offset == current.endIndex {
        guard let piece = try await nextPiece() else { return nil }
        current = piece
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
    /// The body's next piece, a chunk of a file or what the form has around its files, or nil at
    /// the body's end.
    mutating func nextPiece() async throws -> Data? {
      if let chunk = try await reading?.next() {
        currentIsFile = true
        return chunk
      }
      currentIsFile = false
      if let (before, file) = unread.popFirst() {
        reading = Reading(
          bytes: file.bytes.makeAsyncIterator(), length: file.length, failure: failure)
        return before
      }
      reading = nil
      guard let last = tail else { return nil }
      tail = nil
      report(sent)
      return last
    }
  }
  func makeAsyncIterator() -> AsyncIterator {
    AsyncIterator(
      unread: zip(form.files, files).map { (before: $0.before, file: $1) }[...],
      tail: form.tail, failure: failure, report: report)
  }
}
/// An upload as the transport sends it: where, its form, and what is said of it.
private struct OutgoingUpload<Answer: Decodable & Sendable>: Sendable {
  let route: GatewayRoute
  /// The route's path, its parameters filled.
  let path: String
  /// The media type of what it sends, which its form's boundary completes.
  let mediaType: String
  let format: String
  /// What the bus log's line says of it, but for its size.
  let logged: [String: JSONValue]
  let form: @Sendable () throws -> Multipart
  /// The resource its answer is of.
  let resource: @Sendable (Answer) -> ResourceId
}
extension HttpTransport: ContentTransport {
  public nonisolated func putBinary(_ request: PutBinaryRequest) -> Upload<CreateResourceResponse> {
    upload(
      OutgoingUpload(
        route: .uploadResource, path: GatewayRoute.uploadResource.path,
        mediaType: GatewayMedia.uploadResourceSends, format: request.format,
        logged: [
          "name": .string(request.name), "format": .string(request.format),
          "storageUri": .string(request.storageUri),
        ], form: { try Multipart(request.held(under:)) }, resource: { $0.resourceId }))
  }
  public nonisolated func putRepresentation(
    resource: ResourceId, request: PutRepresentationRequest
  ) -> Upload<AddRepresentationResponse> {
    upload(
      OutgoingUpload(
        route: .uploadRepresentation,
        path: GatewayRoute.uploadRepresentation.path(for: resource),
        mediaType: GatewayMedia.uploadRepresentationSends, format: request.format,
        logged: [
          "resourceId": .string(resource.value), "format": .string(request.format),
          "rel": .string(request.rel.rawValue), "storageUri": .string(request.storageUri),
        ], form: { try Multipart(request.held(under:)) }, resource: { _ in resource }))
  }
  public nonisolated func putAnchoredText(
    resource: ResourceId, request: PutAnchoredTextRequest
  ) -> Upload<AddRepresentationResponse> {
    upload(
      OutgoingUpload(
        route: .uploadRepresentation,
        path: GatewayRoute.uploadRepresentation.path(for: resource),
        mediaType: GatewayMedia.uploadRepresentationSends, format: packedText,
        logged: [
          "resourceId": .string(resource.value), "format": .string(packedText),
          "rel": .string(AnchoredTextFieldsRel.anchoredText.rawValue),
          "contentChecksum": .string(request.contentChecksum),
        ], form: { try Multipart(request.held(under:)) }, resource: { _ in resource }))
  }
  public nonisolated func putMessage(
    conversation: ConversationId, turn: TurnId, request: PutMessageRequest
  ) -> Upload<CreateResourceResponse> {
    upload(
      OutgoingUpload(
        route: .uploadMessage,
        path: GatewayRoute.uploadMessage.path(for: conversation, turn: turn),
        mediaType: GatewayMedia.uploadMessageSends, format: request.format,
        logged: [
          "conversationId": .string(conversation.value), "turnId": .string(turn.value),
          "name": .string(request.name), "format": .string(request.format),
        ], form: { try Multipart(request.held(under:)) }, resource: { $0.resourceId }))
  }
  public nonisolated func putGivenText(_ request: PutGivenTextRequest) -> Upload<
    CreateResourceResponse
  > {
    let format = givenTextFormat(of: request.madeAs)
    return upload(
      OutgoingUpload(
        route: .uploadGivenText, path: GatewayRoute.uploadGivenText.path,
        mediaType: GatewayMedia.uploadGivenTextSends, format: format,
        logged: ["madeAs": .string(request.madeAs.rawValue), "format": .string(format)],
        form: { try Multipart(request.held(under:)) }, resource: { $0.resourceId }))
  }
  private nonisolated func upload<Answer>(_ outgoing: OutgoingUpload<Answer>) -> Upload<Answer> {
    let (stream, continuation) = AsyncThrowingStream<UploadProgress, any Error>.makeStream(
      bufferingPolicy: .unbounded)
    let life = lifetime
    let id = UUID()
    let task = spawn(on: self) { transport in
      defer {
        continuation.finish()
        life.forget(id)
      }
      return try await transport.sendUpload(outgoing, progress: continuation)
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
  private func sendUpload<Answer>(
    _ outgoing: OutgoingUpload<Answer>,
    progress: AsyncThrowingStream<UploadProgress, any Error>.Continuation
  ) async throws -> Answer {
    let upload = transportSpan(
      .contentPut, attributes: [attributeContentFormat: .string(outgoing.format)])
    defer { upload.end() }
    let form = try outgoing.form()
    let http = self.http
    let highWater = Mutex(-1)
    /// The length each source states, once the upload's first sending has opened them.
    var stated: [Int64?]?
    let idempotencyKey = outgoing.route.keyed ? UUID().uuidString : nil
    var credential = token
    var renewed = false
    var resend = OneResend(
      method: outgoing.route.method, keyed: outgoing.route.keyed, clock: clock)
    while true {
      try Task.checkCancellation()
      if lifetime.ended { throw CancellationError() }
      // Each sending opens every file afresh, and releases what it opened however it ends.
      var files: [OpenedSource] = []
      defer { for file in files { file.bytes.dispose() } }
      /// The length of all the files' bytes, and the body's, when every source states its own.
      let total: Int?
      let length: Int?
      do {
        for (index, file) in form.files.enumerated() {
          files.append(
            try OpenedSource(file.source, stated: stated?[index], failures: failureEvents))
        }
        total = try sum(files.map { $0.length.map { Int($0) } })
        length = try form.length(withFiles: total)
      } catch {
        // A held file that cannot be opened has no size, and lengths that make no sum state none:
        // the upload begins stating none, and ends with its sources' failure.
        if stated == nil { progress.yield(.started(UploadProgressStarted(totalBytes: nil))) }
        failureEvents.yield(error)
        throw error
      }
      if stated == nil {
        stated = files.map(\.length)
        // A held file's size is known once it is opened, so the upload begins here.
        var logged = outgoing.logged
        if let total {
          upload.setAttribute(key: attributeContentSizeBytes, value: .int(total))
          logged["sizeBytes"] = .number(Double(total))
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
      var wire = HTTPClientRequest(url: baseUrl + outgoing.path)
      wire.method = .RAW(value: outgoing.route.method)
      for (key, value) in traceCarrier(upload) { wire.headers.add(name: key, value: value) }
      wire.headers.add(
        name: "Content-Type", value: outgoing.mediaType + "; boundary=" + form.boundary)
      if let idempotencyKey {
        wire.headers.add(name: GatewayRequestHeader.idempotencyKey, value: idempotencyKey)
      }
      if let credential { wire.headers.add(name: "Authorization", value: "Bearer " + credential) }
      let failure = SourceFailure()
      wire.body = .stream(
        UploadBytes(form: form, files: files, failure: failure, report: report),
        length: length.map { .known(Int64($0)) } ?? .unknown)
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
            .unavailable, "\(outgoing.route.method) \(outgoing.path) got no answer: \(error)")
        }
        if let met = failure.met { throw met }
        if !(200..<300).contains(Int(response.status.code)) {
          let failure = await Self.refusal(
            response, path: outgoing.path, deadlineMs: timing.httpRequestTimeoutMs, clock: clock
          ).failure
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
        let answer = try readJSON(Answer.self, from: data)
        progress.yield(
          .finished(UploadProgressFinished(resourceId: outgoing.resource(answer))))
        return answer
      } catch {
        if Task.isCancelled || lifetime.ended { throw CancellationError() }
        let failure =
          (error as? TransportError) ?? TransportError(.error, "Upload failed: \(error)")
        failureEvents.yield(failure)
        throw failure
      }
    }
  }
  public func getBinaryStream(_ resource: ResourceId, checksum: String? = nil) async throws
    -> ResourceRepresentationStream
  {
    try await owned { owner in
      let read = StreamingReadTrace(resource)
      do {
        let trace = await read.headers()
        BusLog.line(
          .get, channel: "content",
          payload: loggedRead(of: resource, checksum: checksum, streaming: true), scope: nil,
          correlationID: nil, traceparent: trace["traceparent"])
        let exchange = try await owner.begin(
          method: GatewayRoute.getResourceRepresentation.method,
          path: bytesPath(for: resource, checksum: checksum), trace: trace)
        return try ResourceRepresentationStream(
          response: exchange.response, lifetime: owner.lifetime, onEnd: { await read.end() })
      } catch {
        await read.end()
        throw error
      }
    }
  }
  public func getBinary(_ resource: ResourceId, checksum: String? = nil) async throws
    -> ResourceRepresentation
  {
    try await owned { owner in
      let path = bytesPath(for: resource, checksum: checksum)
      let read = transportSpan(
        .contentGet, attributes: [attributeResourceId: .string(resource.value)])
      defer { read.end() }
      BusLog.line(
        .get, channel: "content",
        payload: loggedRead(of: resource, checksum: checksum, streaming: false), scope: nil,
        correlationID: nil, traceparent: traceCarrier(read)["traceparent"])
      let exchange = try await owner.begin(
        method: GatewayRoute.getResourceRepresentation.method, path: path,
        trace: traceCarrier(read))
      return try await owner.whole(exchange, path: path)
    }
  }
  /// The whole of the bytes `exchange`, a read of `path`, answers with.
  private func whole(_ exchange: Exchange, path: String) async throws -> ResourceRepresentation {
    do {
      let read = try ResourceRepresentationStream(response: exchange.response, lifetime: lifetime)
      defer { read.stream.dispose() }
      return try await within(exchange.remaining(), on: clock) {
        var data = Data()
        for try await chunk in read.stream { data.append(chunk) }
        return ResourceRepresentation(data: Binary(data), contentType: read.contentType)
      }
    } catch {
      if Task.isCancelled || lifetime.ended { throw CancellationError() }
      let failure = TransportError(
        .unavailable,
        "\(GatewayRoute.getResourceRepresentation.method) \(path) could not finish"
          + unanswered(error, within: timing.httpRequestTimeoutMs))
      failureEvents.yield(failure)
      throw failure
    }
  }
  /// Which of the resource's files the text is, the knowledge base says.
  public func getAnchoredText(_ resource: ResourceId) async throws -> AnchoredTextAnswer {
    try await owned { owner in
      let path = bytesPath(for: resource, checksum: nil)
      let read = transportSpan(
        .contentGet, attributes: [attributeResourceId: .string(resource.value)])
      defer { read.end() }
      BusLog.line(
        .get, channel: "content",
        payload: ["resourceId": .string(resource.value), "accept": .string(packedText)],
        scope: nil, correlationID: nil, traceparent: traceCarrier(read)["traceparent"])
      switch try await owner.begun(
        method: GatewayRoute.getResourceRepresentation.method, path: path, accept: packedText,
        trace: traceCarrier(read))
      {
      case .failure(let refused):
        if let absent = whyAbsent(refused) { return .anchoredTextAbsent(absent) }
        owner.failureEvents.yield(refused.failure)
        throw refused.failure
      case .success(let exchange):
        let packed = try await owner.whole(exchange, path: path).data.value
        do {
          switch try unpackAnchoredText(packed) {
          case .extractedText(let extracted): return .extractedText(extracted)
          case .extractionDeclined(let declined): return .extractionDeclined(declined)
          }
        } catch let broken as TransportError {
          owner.failureEvents.yield(broken)
          throw broken
        }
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
      GetResourceResponse.self, method: GatewayRoute.getResourceRepresentationAsLdJson.method,
      path: GatewayRoute.getResourceRepresentationAsLdJson.path(for: resource),
      accept: GatewayMedia.getResourceRepresentationAsLdJsonAnswers,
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
  public func getConversation(_ conversation: ConversationId) async throws -> Conversation {
    try await readConversation(
      Conversation.self, at: .getConversation,
      path: GatewayRoute.getConversation.path(for: conversation),
      logged: ["conversationId": .string(conversation.value)])
  }
  public func getConversationRun(conversation: ConversationId, run: RunId) async throws
    -> ConversationRunDetail
  {
    try await readConversation(
      ConversationRunDetail.self, at: .getConversationRun,
      path: GatewayRoute.getConversationRun.path(for: conversation, run: run),
      logged: ["conversationId": .string(conversation.value), "runId": .string(run.value)])
  }
  /// A read that has no span of its own: it is asked, and its line written, in the trace it is made
  /// in.
  private func readConversation<Value: Decodable & Sendable>(
    _ type: Value.Type, at route: GatewayRoute, path: String, logged: [String: JSONValue]
  ) async throws -> Value {
    let trace = OpenTelemetry.instance.contextProvider.activeSpan.map(traceCarrier) ?? [:]
    BusLog.line(
      .get, channel: "content", payload: logged, scope: nil, correlationID: nil,
      traceparent: trace["traceparent"])
    return try await answer(type, method: route.method, path: path, trace: trace)
  }
}
