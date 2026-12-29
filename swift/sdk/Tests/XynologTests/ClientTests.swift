import Foundation
import Synchronization
import Testing
import XynologProtocolData
import XynologTesting

@testable import Xynolog

@Test func localSignalsStayLocalAndFinishWithTheClientBus() async throws {
  let bus = EventBus()
  let events = bus.frames(Channels.beckonHover)
  try bus.emit(Channels.beckonHover, BeckonHoverEvent(annotationId: nil))
  var iterator = events.makeAsyncIterator()
  guard case .delivered(let first) = try await iterator.next() else {
    Issue.record("A local signal was not delivered")
    return
  }
  #expect(first.payload.annotationId == nil)
  bus.dispose()
  #expect(try await iterator.next() == nil)
}

/// The client's own tasks are held throughout, so that what its bus was given is what its transport
/// gave it before the request was answered.
@Test func aClientsBusHearsAScriptedReplyBeforeWhatIsSaidOnceTheRequestIsAnswered() async throws {
  let (asked, said) = (Operations.jobCreate, Channels.beckonHover)
  let held = HeldExecutor()
  defer { held.release() }
  let transport = ScriptedTransport(channels: bridgedChannels)
  let client = try await Spawning.$executor.withValue(held) {
    try await XynologClient(transport: transport, timing: ClientTiming())
  }
  defer { client.dispose() }
  let heard = client.bus.listen([asked.result.name, said.name])
  transport.queue(asked.request.name, reply: [:])
  _ = try await transport.request(
    operation: asked.request.name, payload: [:], trace: nil, enqueued: nil)
  try client.bus.emit(said, BeckonHoverEvent(annotationId: nil))
  held.release()
  let order = try await withinTestDeadline {
    var order: [String] = []
    for try await carried in heard {
      order.append(carried.channel)
      if order.count == 2 { break }
    }
    return order
  }
  #expect(order == [asked.result.name, said.name])
}

struct Call: Equatable, Sendable {
  let via: String
  let name: String
  let payload: [String: JSONValue]
}

/// What was sent on `channel`, an emit's channel or a request's operation, and the trace it was
/// sent in.
struct SentTrace: Equatable, Sendable {
  let channel: String
  let trace: TraceCarrier?
}
/// A transport given its global channels, as a real one is: it delivers those, and a
/// resource-scoped frame only while its scope is held, and refuses a read or a request of another.
final class ProbeTransport: Transport, GatewayOperations, Sendable {
  let baseUrl = "http://kb.test"
  let emitted = Watched(false)
  let state = Watched<ConnectionState>(.open)
  private let subscription: Subscription
  init(channels: [String]) { subscription = Subscription(channels: channels) }
  private let hub = Broadcast<Carried>()
  private let failureEvents = Broadcast<TransportError>(keepingForFirst: true)
  private struct State: Sendable {
    var calls: [Call] = []
    var traces: [SentTrace] = []
    var requestTraces: [SentTrace] = []
    var replyTrace: TraceCarrier?
    var count: Int? = 7
    var onFrames: (@Sendable () -> Void)?
    var frameEnds = 0
    var handler: (@Sendable (String, [String: JSONValue]) async throws -> [String: JSONValue])?
    var failure: BusRequestError?
    var disposals = 0
    var annotations: [Annotation] = []
    var strays = 0
  }
  private let storage = Mutex(State())
  var calls: [Call] { storage.withLock { $0.calls } }
  /// Each emit's channel, and the trace it was sent in.
  var traces: [SentTrace] { storage.withLock { $0.traces } }
  /// Each request's operation, and the trace it was sent in.
  var requestTraces: [SentTrace] { storage.withLock { $0.requestTraces } }
  /// How many reads, emits and requests came from a task that does not prefer the bound executor.
  var strays: Int { storage.withLock { $0.strays } }
  private func noteStray() {
    if !Spawning.onBoundExecutor { storage.withLock { $0.strays += 1 } }
  }
  var holds: Int { subscription.holds }
  var disposals: Int { storage.withLock { $0.disposals } }
  func handle(
    _ handler: @escaping @Sendable (String, [String: JSONValue]) async throws -> [String: JSONValue]
  ) { storage.withLock { $0.handler = handler } }
  var frameEnds: Int { storage.withLock { $0.frameEnds } }
  func onFrames(_ action: @escaping @Sendable () -> Void) {
    storage.withLock { $0.onFrames = action }
  }
  func reset() { storage.withLock { $0.calls = [] } }
  func setCount(_ count: Int?) { storage.withLock { $0.count = count } }
  func setFailure(_ failure: BusRequestError?) { storage.withLock { $0.failure = failure } }
  /// Each reply from now on arrives in `trace`, as a gateway's stream carries a reply's trace.
  func answerIn(_ trace: TraceCarrier?) { storage.withLock { $0.replyTrace = trace } }
  func deliver(_ carried: Carried) {
    if subscription.carries(carried) { hub.yield(carried) }
  }
  func frames(_ channels: [String]) async throws -> Events<Carried> {
    noteStray()
    if let channel = subscription.unreadable(channels) { throw unsubscribed(channel) }
    let source = hub.listen { [weak self] in self?.storage.withLock { $0.frameEnds += 1 } }
    storage.withLock { $0.onFrames }?()
    return source
  }
  func bridgeInto(_ bus: EventBus) { hub.onEach { bus.receive($0) } }
  func tellFailures(to listener: @escaping @Sendable (TransportError) -> Void) {
    failureEvents.onEach(listener)
  }
  func subscribeToResource(_ resource: ResourceId) async -> ResourceHold {
    subscription.hold(resource)
  }
  func emit(
    channel: String, payload: [String: JSONValue], scope: ResourceId?, correlationId: String?,
    trace: TraceCarrier?
  ) async throws -> Int? {
    noteStray()
    let count = storage.withLock {
      $0.calls.append(Call(via: "emit", name: channel, payload: payload))
      $0.traces.append(SentTrace(channel: channel, trace: trace))
      return $0.count
    }
    emitted.set(true)
    return count
  }
  func request(
    operation: String, payload: [String: JSONValue], trace: TraceCarrier?,
    enqueued: (@Sendable () -> Void)?
  ) async throws -> ReceivedFrame {
    noteStray()
    if let channel = subscription.unanswered(operation) { throw unsubscribed(channel) }
    guard let result = replyChannelsFor([operation]).first else {
      throw ShapeFailure.shape("Unknown operation: \(operation)")
    }
    let (handler, replyTrace) = try storage.withLock { state in
      state.calls.append(Call(via: "request", name: operation, payload: payload))
      state.requestTraces.append(SentTrace(channel: operation, trace: trace))
      if let failure = state.failure { throw failure }
      return (state.handler, state.replyTrace)
    }
    enqueued?()
    guard let handler else { throw ShapeFailure.shape("Unscripted request: \(operation)") }
    return ReceivedFrame(
      channel: result, payload: try await handler(operation, payload), trace: replyTrace)
  }
  func dispose() {
    storage.withLock { $0.disposals += 1 }
    hub.finish()
    failureEvents.finish()
    state.finish(with: .closed)
  }
  func getCurrentUser() async throws -> UserResponse {
    storage.withLock { $0.calls.append(Call(via: "gateway", name: "getCurrentUser", payload: [:])) }
    return UserResponse(
      did: try UserId("did:web:kb.test:users:person"), email: nil, name: nil, image: nil,
      domain: "kb.test")
  }
  func getMediaUrl(_ resource: ResourceId, checksum: String) async throws -> MediaUrl {
    storage.withLock {
      $0.calls.append(
        Call(
          via: "gateway", name: "getMediaUrl",
          payload: ["resourceId": .string(resource.value), "checksum": .string(checksum)]))
    }
    return MediaUrl(url: "http://kb.test/the-picture", expiresInSeconds: 90)
  }
  func getProtectedResourceMetadata() async throws -> ProtectedResourceMetadata {
    storage.withLock {
      $0.calls.append(Call(via: "gateway", name: "getProtectedResourceMetadata", payload: [:]))
    }
    return ProtectedResourceMetadata(
      resource: "http://kb.test", authorizationServers: ["https://issuer.test"],
      bearerMethodsSupported: [.header])
  }
  func healthCheck() async throws -> HealthResponse {
    storage.withLock { $0.calls.append(Call(via: "gateway", name: "healthCheck", payload: [:])) }
    return HealthResponse(
      status: "ok", message: "healthy", version: "test", timestamp: "2026-11-03T00:00:00Z")
  }
  func getStatus() async throws -> StatusResponse {
    storage.withLock { $0.calls.append(Call(via: "gateway", name: "getStatus", payload: [:])) }
    return StatusResponse(
      status: "ok", version: "test",
      features: StatusResponseFeatures(semanticContent: "yes", collaboration: "yes"),
      message: "ready")
  }
}
extension ProbeTransport: ContentTransport {
  private func recordContent(_ name: String, _ payload: [String: JSONValue]) {
    storage.withLock { $0.calls.append(Call(via: "content", name: name, payload: payload)) }
  }
  private func recordContent(_ name: String, resource: ResourceId, checksum: String? = nil) {
    var payload: [String: JSONValue] = ["resourceId": .string(resource.value)]
    if let checksum { payload["checksum"] = .string(checksum) }
    recordContent(name, payload)
  }
  func getBinary(_ resource: ResourceId, checksum: String?) async throws -> ResourceRepresentation {
    recordContent("getBinary", resource: resource, checksum: checksum)
    return ResourceRepresentation(
      data: Binary(Data([0, 255])), contentType: "text/plain; charset=windows-1252")
  }
  func getBinaryStream(_ resource: ResourceId, checksum: String?) async throws
    -> ResourceRepresentationStream
  {
    recordContent("getBinaryStream", resource: resource, checksum: checksum)
    let (stream, continuation) = AsyncThrowingStream<Data, any Error>.makeStream()
    continuation.yield(Data([0, 255]))
    continuation.finish()
    return ResourceRepresentationStream(
      stream: Events(stream, stop: {}), contentType: "application/octet-stream")
  }
  func setAnnotations(_ annotations: [Annotation]) {
    storage.withLock { $0.annotations = annotations }
  }
  func getAnnotations(_ resource: ResourceId) async throws -> GetAnnotationsResponse {
    recordContent("getAnnotations", resource: resource)
    let annotations = storage.withLock { $0.annotations }
    return GetAnnotationsResponse(annotations: annotations, total: annotations.count)
  }
  func getAnchoredText(_ resource: ResourceId) async throws -> AnchoredTextAnswer {
    recordContent("getAnchoredText", resource: resource)
    return .anchoredTextAbsent(AnchoredTextAbsent(kind: .notYet))
  }
  func getResourceGraph(_ resource: ResourceId) async throws -> GetResourceResponse {
    recordContent("getResourceGraph", resource: resource)
    guard case .resource(let focus) = try contextFixture().focus else {
      throw ShapeFailure.shape("resource focus")
    }
    return GetResourceResponse(resource: focus.resource, annotations: [])
  }
  /// An upload that reports nothing and answers what `answer` gives.
  private func upload<Answer: Sendable>(
    _ answer: @escaping @Sendable () async throws -> Answer
  ) -> Upload<Answer> {
    let (progress, continuation) = AsyncThrowingStream<UploadProgress, any Error>.makeStream()
    continuation.finish()
    return Upload(task: Task { try await answer() }, progress: Events(progress, stop: {}))
  }
  func putBinary(_ request: PutBinaryRequest) -> Upload<CreateResourceResponse> {
    upload { [self] in
      var payload: [String: JSONValue] = [
        "name": .string(request.name),
        "content": .string(String(decoding: try await everyByte(of: request.file), as: UTF8.self)),
        "format": .string(request.format),
        "storageUri": .string(request.storageUri),
      ]
      if let further = request.representations {
        var sent: [JSONValue] = []
        for file in further {
          sent.append(.object(try payloadOf(file, bytes: await everyByte(of: file.file))))
        }
        payload["representations"] = .array(sent)
      }
      if let token = request.cloneToken { payload["cloneToken"] = .string(token) }
      if let archive = request.archiveOriginal { payload["archiveOriginal"] = .bool(archive) }
      if let instrument = request.instrument { payload["instrument"] = try encoded(instrument) }
      recordContent("putBinary", payload)
      return try CreateResourceResponse(resourceId: ResourceId("uploaded"))
    }
  }
  func putRepresentation(resource: ResourceId, request: PutRepresentationRequest) -> Upload<
    AddRepresentationResponse
  > {
    upload { [self] in
      let bytes = try await everyByte(of: request.file)
      var payload = try payloadOf(request, bytes: bytes)
      payload["resourceId"] = .string(resource.value)
      recordContent("putRepresentation", payload)
      return AddRepresentationResponse(
        representation: Representation(
          mediaType: request.format, storageUri: request.storageUri, byteSize: bytes.count,
          checksum: checksum(of: bytes),
          language: request.language,
          rel: try decoded(RepresentationRel.self, encoded(request.rel))))
    }
  }
  func putAnchoredText(resource: ResourceId, request: PutAnchoredTextRequest) -> Upload<
    AddRepresentationResponse
  > {
    upload { [self] in
      let bytes = try await everyByte(of: request.file)
      var payload: [String: JSONValue] = [
        "resourceId": .string(resource.value),
        "content": .string(String(decoding: bytes, as: UTF8.self)),
        "contentChecksum": .string(request.contentChecksum),
      ]
      if let replaces = request.replaces { payload["replaces"] = .string(replaces) }
      if let job = request.jobId { payload["jobId"] = .string(job.value) }
      if let attempt = request.attempt { payload["attempt"] = .number(Double(attempt.value)) }
      if let language = request.language { payload["language"] = .string(language) }
      if let instrument = request.instrument { payload["instrument"] = try encoded(instrument) }
      recordContent("putAnchoredText", payload)
      return AddRepresentationResponse(
        representation: Representation(
          mediaType: AnchoredTextFieldsFormat.applicationVndXynologAnchoredTextPlusJson.rawValue,
          byteSize: bytes.count, checksum: checksum(of: bytes), language: request.language,
          rel: .anchoredText, contentChecksum: request.contentChecksum))
    }
  }
  func putMessage(conversation: ConversationId, turn: TurnId, request: PutMessageRequest)
    -> Upload<CreateResourceResponse>
  {
    upload { [self] in
      var payload: [String: JSONValue] = [
        "conversationId": .string(conversation.value), "turnId": .string(turn.value),
        "name": .string(request.name),
        "content": .string(String(decoding: try await everyByte(of: request.file), as: UTF8.self)),
        "format": .string(request.format),
      ]
      if let prior = request.priorTurnId { payload["priorTurnId"] = .string(prior.value) }
      if let run = request.runId { payload["runId"] = .string(run.value) }
      if let instrument = request.instrument { payload["instrument"] = try encoded(instrument) }
      recordContent("putMessage", payload)
      return try CreateResourceResponse(resourceId: ResourceId("uploaded"))
    }
  }
  func putGivenText(_ request: PutGivenTextRequest) -> Upload<CreateResourceResponse> {
    upload { [self] in
      recordContent(
        "putGivenText",
        [
          "madeAs": .string(request.madeAs.rawValue),
          "content": .string(
            String(decoding: try await everyByte(of: request.file), as: UTF8.self)),
        ])
      return try CreateResourceResponse(resourceId: ResourceId("uploaded"))
    }
  }
  func getConversation(_ conversation: ConversationId) async throws -> Conversation {
    recordContent("getConversation", ["conversationId": .string(conversation.value)])
    return try conversationFixture(conversation)
  }
  func getConversationRun(conversation: ConversationId, run: RunId) async throws
    -> ConversationRunDetail
  {
    recordContent(
      "getConversationRun",
      ["conversationId": .string(conversation.value), "runId": .string(run.value)])
    return try conversationRunFixture(run, of: conversation)
  }
  /// What a call records of a file added beside a display, whose bytes are `bytes`.
  private func payloadOf(_ request: PutRepresentationRequest, bytes: Data) throws
    -> [String: JSONValue]
  {
    var payload: [String: JSONValue] = [
      "content": .string(String(decoding: bytes, as: UTF8.self)),
      "format": .string(request.format), "rel": .string(request.rel.rawValue),
      "storageUri": .string(request.storageUri),
    ]
    if let language = request.language { payload["language"] = .string(language) }
    if let instrument = request.instrument { payload["instrument"] = try encoded(instrument) }
    return payload
  }
}
/// The instrument a surface case's `args`, or its `data`, states, nil when it states none.
private func instrument(in stated: [String: JSONValue]) throws -> [Instrument]? {
  try stated["instrument"].map { try decoded([Instrument].self, $0) }
}
/// The file a surface case's `data` states, its bytes the text of its `file`.
private func addedFile(_ data: [String: JSONValue]) throws -> PutRepresentationRequest {
  try PutRepresentationRequest(
    file: byteSourceOf(Data(required(data, "file").text.utf8)),
    format: required(data, "format").text,
    rel: decoded(AddedRepresentationRole.self, required(data, "rel")),
    storageUri: required(data, "storageUri").text, language: data["language"]?.text,
    instrument: instrument(in: data))
}
private let callsByName:
  [String: @Sendable (XynologClient, [String: JSONValue]) async throws -> JSONValue?] = [
    "browse.resources": { client, args in
      try await encoded(
        client.browse.resources(
          filters: args["filters"].map { try decoded(BrowseResourcesRequest.self, $0) }
        ).fresh())
    },
    "browse.profiles": { client, args in
      try await encoded(
        client.browse.profiles(dids: args["dids"].map { try decoded([UserId].self, $0) }))
    },
    "browse.engines": { client, _ in
      try await encoded(client.browse.engines().fresh())
    },
    "match.resources": { client, args in
      try await encoded(
        client.match.resources(
          required(args, "search").text,
          filters: args["filters"].map { try decoded(ResourceSearchFilters.self, $0) }
        ).fresh())
    },
    "browse.resource": { client, args in
      try await encoded(
        client.browse.resource(decoded(ResourceId.self, required(args, "resourceId"))).fresh())
    },
    "browse.annotations": { client, args in
      try await encoded(
        client.browse.annotations(decoded(ResourceId.self, required(args, "resourceId"))).fresh())
    },
    "browse.annotation": { client, args in
      try await encoded(
        client.browse.annotation(
          resourceId: decoded(ResourceId.self, required(args, "resourceId")),
          annotationId: decoded(AnnotationId.self, required(args, "annotationId"))
        ).fresh())
    },
    "browse.events": { client, args in
      try await encoded(
        client.browse.events(decoded(ResourceId.self, required(args, "resourceId"))).fresh())
    },
    "browse.conversations": { client, args in
      try await encoded(
        client.browse.conversations(
          filters: args["filters"].map { try decoded(BrowseConversationsRequest.self, $0) }
        ).fresh())
    },
    "browse.conversation": { client, args in
      try await encoded(
        client.browse.conversation(
          decoded(ConversationId.self, required(args, "conversationId"))
        ).fresh())
    },
    "browse.conversationRun": { client, args in
      try await encoded(
        client.browse.conversationRun(
          conversationId: decoded(ConversationId.self, required(args, "conversationId")),
          runId: decoded(RunId.self, required(args, "runId"))
        ).fresh())
    },
    "gather.referencedBy": { client, args in
      try await encoded(
        client.gather.referencedBy(
          decoded(ResourceId.self, required(args, "resourceId")),
          filters: args["filters"].map { try decoded(ReferencedByFilters.self, $0) }
        ).fresh())
    },
    "browse.entityTypes": { client, _ in
      try await encoded(client.browse.entityTypes().fresh())
    },
    "browse.tagSchemas": { client, _ in
      try await encoded(client.browse.tagSchemas().fresh())
    },
    "browse.resourceContent": { client, args in
      let decodedText = try await client.browse.resourceContent(
        decoded(ResourceId.self, required(args, "resourceId")))
      #expect(decodedText == "\u{0}ÿ")
      return .string(decodedText)
    },
    "browse.resourceGraph": { client, args in
      try await encoded(
        client.browse.resourceGraph(decoded(ResourceId.self, required(args, "resourceId"))))
    },
    "browse.resourceAnchoredText": { client, args in
      try await encoded(
        client.browse.resourceAnchoredText(
          decoded(ResourceId.self, required(args, "resourceId"))))
    },
    "browse.resourceRepresentation": { client, args in
      let reply = try await client.browse.resourceRepresentation(
        decoded(ResourceId.self, required(args, "resourceId")), checksum: args["checksum"]?.text)
      #expect(reply.contentType == "text/plain; charset=windows-1252")
      #expect(reply.data == Binary(Data([0, 255])))
      return nil
    },
    "browse.resourceRepresentationStream": { client, args in
      let stream = try await client.browse.resourceRepresentationStream(
        decoded(ResourceId.self, required(args, "resourceId")), checksum: args["checksum"]?.text)
      defer { stream.stream.dispose() }
      var bytes = Data()
      for try await chunk in stream.stream { bytes.append(chunk) }
      #expect(stream.contentType == "application/octet-stream")
      #expect(bytes == Data([0, 255]))
      return nil
    },
    "yield.resource": { client, args in
      let data = try required(args, "data").object
      let upload = try client.yield.resource(
        PutBinaryRequest(
          name: required(data, "name").text,
          file: byteSourceOf(Data(required(data, "file").text.utf8)),
          format: required(data, "format").text, storageUri: required(data, "storageUri").text,
          representations: data["representations"]?.array.map { try addedFile($0.object) },
          instrument: instrument(in: data)))
      return try await encoded(upload.completed())
    },
    "yield.representation": { client, args in
      let data = try required(args, "data").object
      let upload = try client.yield.representation(
        resourceId: decoded(ResourceId.self, required(args, "resourceId")), data: addedFile(data))
      let added = try await upload.completed().representation
      #expect(try added.mediaType == required(data, "format").text)
      #expect(try added.byteSize == required(data, "file").text.utf8.count)
      return try encoded(added)
    },
    "yield.anchoredText": { client, args in
      let data = try required(args, "data").object
      let bytes = try Data(required(data, "file").text.utf8)
      let upload = try client.yield.anchoredText(
        resourceId: decoded(ResourceId.self, required(args, "resourceId")),
        data: PutAnchoredTextRequest(
          file: byteSourceOf(bytes), instrument: instrument(in: data),
          jobId: data["jobId"].map { try decoded(JobId.self, $0) },
          attempt: data["attempt"].map { try decoded(JobAttempt.self, $0) },
          contentChecksum: required(data, "contentChecksum").text,
          replaces: data["replaces"]?.text, language: data["language"]?.text))
      let added = try await upload.completed().representation
      #expect(added.checksum == checksum(of: bytes))
      #expect(try added.contentChecksum == required(data, "contentChecksum").text)
      return try encoded(added)
    },
    "yield.message": { client, args in
      let data = try required(args, "data").object
      let upload = try client.yield.message(
        conversationId: decoded(ConversationId.self, required(args, "conversationId")),
        turnId: decoded(TurnId.self, required(args, "turnId")),
        data: PutMessageRequest(
          name: required(data, "name").text,
          file: byteSourceOf(Data(required(data, "file").text.utf8)),
          format: required(data, "format").text,
          priorTurnId: data["priorTurnId"].map { try decoded(TurnId.self, $0) },
          runId: data["runId"].map { try decoded(RunId.self, $0) },
          instrument: instrument(in: data)))
      return try await encoded(upload.completed())
    },
    "yield.turn": { client, args in
      try await client.yield.turn(
        conversationId: decoded(ConversationId.self, required(args, "conversationId")),
        turnId: decoded(TurnId.self, required(args, "turnId")),
        resourceId: decoded(ResourceId.self, required(args, "resourceId")),
        priorTurnId: args["priorTurnId"].map { try decoded(TurnId.self, $0) },
        runId: args["runId"].map { try decoded(RunId.self, $0) }, instrument: instrument(in: args))
      return nil
    },
    "yield.givenText": { client, args in
      let data = try required(args, "data").object
      let upload = try client.yield.givenText(
        PutGivenTextRequest(
          madeAs: decoded(GivenTextKind.self, required(data, "madeAs")),
          file: byteSourceOf(Data(required(data, "file").text.utf8))))
      return try await encoded(upload.completed())
    },
    "yield.createFromToken": { client, args in
      try await encoded(
        client.yield.createFromToken(
          decoded(CreateFromTokenOptions.self, required(args, "options"))))
    },
    "browse.resourceEvents": { client, args in
      try await encoded(
        client.browse.resourceEvents(decoded(ResourceId.self, required(args, "resourceId"))))
    },
    "browse.annotationHistory": { client, args in
      try await encoded(
        client.browse.annotationHistory(
          resourceId: decoded(ResourceId.self, required(args, "resourceId")),
          annotationId: decoded(AnnotationId.self, required(args, "annotationId"))))
    },
    "browse.files": { client, args in
      try await encoded(
        client.browse.files(
          dirPath: args["dirPath"]?.text,
          sort: args["sort"].map { try decoded(BrowseDirectoryRequestSort.self, $0) }))
    },
    "browse.kb": { client, _ in try await encoded(client.browse.kb()) },
    "browse.click": { client, args in
      try client.browse.click(
        decoded(AnnotationId.self, required(args, "annotationId")),
        anchorRect: args["anchorRect"].map { try decoded(AnchorRect.self, $0) })
      return nil
    },
    "browse.openResource": { client, args in
      try client.browse.openResource(decoded(ResourceId.self, required(args, "resourceId")))
      return nil
    },
    "browse.resourceViewed": { client, args in
      try client.browse.resourceViewed(decoded(ResourceId.self, required(args, "resourceId")))
      return nil
    },
    "mark.annotation": { client, args in
      try await encoded(
        client.mark.annotation(
          decoded(MarkAnnotationRequest.self, required(args, "input")),
          instrument: instrument(in: args)))
    },
    "mark.delete": { client, args in
      try await client.mark.delete(
        resourceId: decoded(ResourceId.self, required(args, "resourceId")),
        annotationId: decoded(AnnotationId.self, required(args, "annotationId")),
        instrument: instrument(in: args))
      return nil
    },
    "mark.archive": { client, args in
      try await client.mark.archive(
        decoded(ResourceId.self, required(args, "resourceId")), instrument: instrument(in: args))
      return nil
    },
    "mark.unarchive": { client, args in
      try await client.mark.unarchive(
        decoded(ResourceId.self, required(args, "resourceId")), instrument: instrument(in: args))
      return nil
    },
    "mark.updateEntityTypes": { client, args in
      try await client.mark.updateEntityTypes(
        resourceId: decoded(ResourceId.self, required(args, "resourceId")),
        current: decoded([String].self, required(args, "current")),
        updated: decoded([String].self, required(args, "updated")),
        instrument: instrument(in: args))
      return nil
    },
    "mark.nameConversation": { client, args in
      try await client.mark.nameConversation(
        conversationId: decoded(ConversationId.self, required(args, "conversationId")),
        name: required(args, "name").text, instrument: instrument(in: args))
      return nil
    },
    "mark.request": { client, args in
      try client.mark.request(
        source: decoded(ResourceId.self, required(args, "source")),
        selector: decoded(AnnotationSelector.self, required(args, "selector")),
        motivation: decoded(Motivation.self, required(args, "motivation")))
      return nil
    },
    "mark.submit": { client, args in
      try client.mark.submit(decoded(MarkSubmitEvent.self, required(args, "input")))
      return nil
    },
    "mark.reportDeleteError": { client, args in
      try client.mark.reportDeleteError(decoded(ResourceErrorEvent.self, required(args, "input")))
      return nil
    },
    "mark.delegate": { client, args in
      try await encoded(
        client.mark.delegate(
          resourceId: decoded(ResourceId.self, required(args, "resourceId")),
          params: decoded(MarkJobParams.self, required(args, "params")),
          askedOf: args["askedOf"].map { try decoded(UserId.self, $0) }
        ).completed())
    },
    "conversation.startRun": { client, args in
      try await client.conversation.startRun(
        conversationId: decoded(ConversationId.self, required(args, "conversationId")),
        runId: decoded(RunId.self, required(args, "runId")),
        answersTurnId: decoded(TurnId.self, required(args, "answersTurnId")),
        shownFromTurnId: decoded(TurnId.self, required(args, "shownFromTurnId")),
        givenResourceIds: decoded([ResourceId].self, required(args, "givenResourceIds")),
        callsShownFromTurnId: args["callsShownFromTurnId"].map { try decoded(TurnId.self, $0) },
        instrument: instrument(in: args))
      return nil
    },
    "conversation.callTools": { client, args in
      try await client.conversation.callTools(
        conversationId: decoded(ConversationId.self, required(args, "conversationId")),
        runId: decoded(RunId.self, required(args, "runId")),
        calls: decoded([ToolCall].self, required(args, "calls")), said: args["said"]?.text,
        instrument: instrument(in: args))
      return nil
    },
    "conversation.returnTool": { client, args in
      try await client.conversation.returnTool(
        conversationId: decoded(ConversationId.self, required(args, "conversationId")),
        runId: decoded(RunId.self, required(args, "runId")),
        callId: decoded(CallId.self, required(args, "callId")),
        outcome: decoded(ToolCallOutcome.self, required(args, "outcome")),
        told: required(args, "told").text, instrument: instrument(in: args))
      return nil
    },
    "conversation.endRun": { client, args in
      try await client.conversation.endRun(
        conversationId: decoded(ConversationId.self, required(args, "conversationId")),
        runId: decoded(RunId.self, required(args, "runId")),
        outcome: decoded(RunEnd.self, required(args, "outcome")), reason: args["reason"]?.text,
        instrument: instrument(in: args))
      return nil
    },
    "job.claim": { client, args in
      let listed = try decoded(JobWorker.self, required(args, "worker"))
      let claims = client.job.claim(
        Worker(accepts: listed.accepts, engine: listed.engine, limits: listed.limits),
        options: try args["options"].map { try decoded(ClaimOptions.self, $0) })
      let job = try #require(await claims.makeAsyncIterator().next())
      return try encoded(job.jobId)
    },
    "job.status": { client, args in
      try await encoded(client.job.status(decoded(JobId.self, required(args, "jobId"))))
    },
    "job.list": { client, args in
      try await encoded(client.job.list(decoded(JobListRequest.self, required(args, "page"))))
    },
    "job.create": { client, args in
      try await encoded(
        client.job.create(
          decoded(JobDescription.self, required(args, "job")),
          askedOf: args["askedOf"].map { try decoded(UserId.self, $0) }))
    },
    "job.take": { client, args in
      try await encoded(
        client.job.take(
          decoded(Job.self, required(args, "job")), instrument: instrument(in: args)))
    },
    "job.complete": { client, args in
      try await encoded(
        client.job.complete(
          decoded(JobRunning.self, required(args, "job")),
          result: args["result"].map { try decoded(JobResult.self, $0) },
          instrument: instrument(in: args)))
    },
    "job.release": { client, args in
      try await encoded(
        client.job.release(
          decoded(JobRunning.self, required(args, "job")),
          reached: args["reached"].map { try decoded(JobReached.self, $0) },
          instrument: instrument(in: args)))
    },
    "job.cancel": { client, args in
      try await encoded(
        client.job.cancel(
          decoded(JobId.self, required(args, "jobId")), instrument: instrument(in: args)))
    },
    "job.workers": { client, _ in try await encoded(client.job.workers()) },
    "yield.delegate": { client, args in
      try await encoded(
        client.yield.delegate(
          decoded(GenerationJobParams.self, required(args, "params")),
          askedOf: args["askedOf"].map { try decoded(UserId.self, $0) }
        ).completed())
    },
    "yield.delegateAnchoredText": { client, args in
      try await encoded(
        client.yield.delegateAnchoredText(
          resourceId: decoded(ResourceId.self, required(args, "resourceId")),
          params: decoded(AnchoredTextJobParams.self, required(args, "params")),
          askedOf: args["askedOf"].map { try decoded(UserId.self, $0) }
        ).completed())
    },
    "yield.cloneToken": { client, args in
      try await encoded(
        client.yield.cloneToken(decoded(ResourceId.self, required(args, "resourceId"))))
    },
    "yield.fromToken": { client, args in
      try await encoded(client.yield.fromToken(required(args, "token").text))
    },
    "yield.clone": { client, _ in
      try client.yield.clone()
      return nil
    },
    "gather.annotation": { client, args in
      try await encoded(
        client.gather.annotation(
          resourceId: decoded(ResourceId.self, required(args, "resourceId")),
          annotationId: decoded(AnnotationId.self, required(args, "annotationId")),
          options: args["options"].map { try decoded(GatherAnnotationOptions.self, $0) }
        ).completed())
    },
    "gather.resource": { client, args in
      try await encoded(
        client.gather.resource(
          decoded(ResourceId.self, required(args, "resourceId")),
          options: args["options"].map { try decoded(GatherResourceOptions.self, $0) }))
    },
    "match.search": { client, args in
      try await encoded(
        client.match.search(
          resourceId: decoded(ResourceId.self, required(args, "resourceId")),
          referenceId: decoded(AnnotationId.self, required(args, "referenceId")),
          context: decoded(GatheredContext.self, required(args, "context")),
          options: args["options"].map { try decoded(MatchSearchOptions.self, $0) }
        ).completed())
    },
    "match.requestSearch": { client, args in
      try client.match.requestSearch(
        input: decoded(MatchSearchRequest.self, required(args, "input")),
        correlationId: required(args, "correlationId").text)
      return nil
    },
    "frame.addEntityType": { client, args in
      try await encoded(
        client.frame.addEntityType(
          required(args, "type").text, instrument: instrument(in: args)))
    },
    "frame.addEntityTypes": { client, args in
      try await encoded(
        client.frame.addEntityTypes(
          decoded([String].self, required(args, "types")), instrument: instrument(in: args)))
    },
    "frame.addTagSchema": { client, args in
      try await encoded(
        client.frame.addTagSchema(
          decoded(TagSchema.self, required(args, "schema")), instrument: instrument(in: args)))
    },
    "bind.body": { client, args in
      try await client.bind.body(
        resourceId: decoded(ResourceId.self, required(args, "resourceId")),
        annotationId: decoded(AnnotationId.self, required(args, "annotationId")),
        operations: decoded([BindBodyOperation].self, required(args, "operations")),
        instrument: instrument(in: args))
      return nil
    },
    "bind.initiate": { client, args in
      try client.bind.initiate(decoded(BindInitiateCommand.self, required(args, "input")))
      return nil
    },
    "bind.reportBodyError": { client, args in
      try client.bind.reportBodyError(decoded(ResourceErrorEvent.self, required(args, "input")))
      return nil
    },
    "beckon.attention": { client, args in
      try await client.beckon.attention(
        decoded(ResourceId.self, required(args, "resourceId")),
        annotationId: args["annotationId"].map { try decoded(AnnotationId.self, $0) }
      ).map { .number(Double($0)) } ?? .null
    },
    "beckon.click": { client, args in
      try await client.beckon.click(decoded(AnnotationId.self, required(args, "annotationId"))).map
      { .number(Double($0)) } ?? .null
    },
    "beckon.openResource": { client, args in
      try await client.beckon.openResource(decoded(ResourceId.self, required(args, "resourceId")))
        .map { .number(Double($0)) } ?? .null
    },
    "beckon.sparkleAll": { client, args in
      try await client.beckon.sparkleAll(decoded(AnnotationId.self, required(args, "annotationId")))
        .map { .number(Double($0)) } ?? .null
    },
    "beckon.hover": { client, args in
      try client.beckon.hover(
        args["annotationId"] == .null
          ? nil : decoded(AnnotationId.self, required(args, "annotationId")))
      return nil
    },
    "beckon.sparkle": { client, args in
      try client.beckon.sparkle(decoded(AnnotationId.self, required(args, "annotationId")))
      return nil
    },
    "auth.me": { client, _ in try await encoded(#require(client.auth).me()) },
    "auth.mediaUrl": { client, args in
      try await encoded(
        #require(client.auth).mediaUrl(
          resourceId: decoded(ResourceId.self, required(args, "resourceId")),
          checksum: required(args, "checksum").text))
    },
    "auth.protectedResourceMetadata": { client, _ in
      try await encoded(#require(client.auth).protectedResourceMetadata())
    },
    "system.healthCheck": { client, _ in try await encoded(#require(client.system).healthCheck()) },
    "system.status": { client, _ in try await encoded(#require(client.system).status()) },
  ]
/// How a surface method reaches the wire, as ProbeTransport records the call, and the name it
/// reaches it by.
private func surfaceCall(_ via: ProtocolData.ClientSurfaceItemVia) -> (via: String, name: String) {
  switch via {
  case .request(let via): ("request", via.request)
  case .emit(let via): ("emit", via.emit)
  case .local(let via): ("local", via.local)
  case .content(let via): ("content", via.content)
  case .gateway(let via): ("gateway", via.gateway)
  case .observes(let via): ("observes", via.observes)
  }
}
/// The values a client makes for itself, each of which a case states as `{"$fresh": name}`. A name
/// stands for one value wherever it stands in a case, and no two names, nor two cases, are given the
/// same.
private struct FreshValues {
  private var inThisCase: [String: String] = [:]
  private var ever: Set<String> = []

  mutating func beginCase() { inThisCase = [:] }

  /// `stated` with each fresh value in it as `sent` has it in its place, once that is held to be one.
  mutating func read(_ stated: JSONValue, in sent: JSONValue?) throws -> JSONValue {
    switch stated {
    case .object(let members):
      if let name = try members["$fresh"]?.text { return .string(try fresh(name, in: sent)) }
      let sent = if case .object(let sent)? = sent { sent } else { [String: JSONValue]() }
      var read: [String: JSONValue] = [:]
      for (key, member) in members { read[key] = try self.read(member, in: sent[key]) }
      return .object(read)
    case .array(let items):
      let sent = if case .array(let sent)? = sent { sent } else { [JSONValue]() }
      return .array(
        try items.enumerated().map { at, item in
          try read(item, in: sent.indices.contains(at) ? sent[at] : nil)
        })
    default: return stated
    }
  }

  private mutating func fresh(_ name: String, in sent: JSONValue?) throws -> String {
    guard case .string(let made)? = sent, !made.isEmpty else {
      throw ShapeFailure.shape("no \(name) was made: \(String(describing: sent))")
    }
    if let before = inThisCase[name] { return before }
    #expect(ever.insert(made).inserted, "the \(name) \(made) was made before")
    inThisCase[name] = made
    return made
  }
}

@Test func everyNamespaceRunsEverySurfaceCase() async throws {
  let table = try ProtocolData.clientSurface(Checkout.tree)
  var made = FreshValues()
  let fixtures = try encoded(table.fixtures).object
  for namespace in table.namespaces {
    for row in namespace.methods {
      let key = namespace.namespace + "." + row.method
      let invoke = callsByName[key]
      let (kind, name) = surfaceCall(row.via)
      for value in row.cases {
        let item = try decoded(
          ProtocolData.ClientSurfaceCasesItem.self, expanded(encoded(value), fixtures: fixtures))
        let probe = ProbeTransport(channels: bridgedChannels + jobClaimChannels)
        surfaceReplies(probe, answers: key == "yield.createFromToken" ? item.answers : nil)
        let client = try await XynologClient(
          transport: probe, gateway: probe, timing: ClientTiming())
        defer { client.dispose() }
        let local: Events<Carried>?
        if case .local = row.via { local = client.bus.listen([name]) } else { local = nil }
        defer { local?.dispose() }
        if case .observes = row.via {
          let make = try #require(eventReadersByName[key])
          let read = make(client)
          probe.deliver(.frame(ReceivedFrame(channel: name, payload: try item.sends.object)))
          let result = try await withinTestDeadline { try await read() }
          #expect(result == item.sends)
          #expect(probe.calls.isEmpty)
          continue
        }
        let invoke = try #require(invoke)
        let result = try await withinTestDeadline {
          try await invoke(client, item.args.object)
        }
        if case .emit = row.via, row.shape == .signal {
          try await withinTestDeadline {
            for await sent in probe.emitted where sent { return }
          }
        }
        made.beginCase()
        // The job a claim gives is let go of as the call returns, and its worker says so after what
        // the case states.
        let calls = key == "job.claim" ? Array(probe.calls.prefix(2)) : probe.calls
        var expected = [Call(via: kind, name: name, payload: try item.sends.object)]
        for next in item.then ?? [] {
          switch next {
          case .request(let next):
            expected.append(
              Call(via: "request", name: next.request, payload: try next.sends.object))
          case .content(let next):
            expected.append(
              Call(via: "content", name: next.content, payload: try next.sends.object))
          }
        }
        for (at, call) in expected.enumerated() {
          let sent = calls.indices.contains(at) ? JSONValue.object(calls[at].payload) : nil
          expected[at] = Call(
            via: call.via, name: call.name,
            payload: try made.read(.object(call.payload), in: sent).object)
        }
        if let local {
          let carried = try await withinTestDeadline {
            var iterator = local.makeAsyncIterator()
            return try await iterator.next()
          }
          guard case .frame(let frame)? = carried else {
            Issue.record("\(key) said no frame on the client's own bus")
            continue
          }
          #expect(probe.calls.isEmpty)
          #expect(frame.payload == expected.first?.payload)
          if let correlation = item.correlationId {
            #expect(frame.correlationId == correlation)
          }
        } else {
          if key == "browse.engines" {
            #expect(probe.calls.first == expected.first)
            let limits = Operations.limits.map { $0.request.name }.sorted()
            #expect(probe.calls.dropFirst().map(\.name).sorted() == limits)
            #expect(
              probe.calls.dropFirst().allSatisfy { $0.via == "request" && $0.payload.isEmpty })
          } else {
            #expect(calls == expected, "\(key)")
          }
        }
        if row.shape == .count { #expect(result == .number(7)) }
        if case .gateway = row.via { #expect(result != nil) }
      }
    }
  }
}

// The gateway refuses an instrument of no things in its own words, so every call that takes one
// sends an empty list as it was given, and not as none.
@Test func everyCallThatTakesAnInstrumentSendsAnEmptyOneAsItIsGiven() async throws {
  let table = try ProtocolData.clientSurface(Checkout.tree)
  let fixtures = try encoded(table.fixtures).object
  var called = 0
  for namespace in table.namespaces {
    for row in namespace.methods {
      let key = namespace.namespace + "." + row.method
      for value in row.cases {
        var args = try expanded(value.args, fixtures: fixtures).object
        guard args["instrument"] != nil else { continue }
        args["instrument"] = .array([])
        let probe = ProbeTransport(channels: bridgedChannels)
        surfaceReplies(probe, answers: nil)
        let client = try await XynologClient(transport: probe, timing: ClientTiming())
        defer { client.dispose() }
        let invoke = try #require(callsByName[key])
        _ = try await invoke(client, args)
        #expect(!probe.calls.isEmpty, "\(key)")
        #expect(probe.calls.allSatisfy { $0.payload["instrument"] == .array([]) }, "\(key)")
        called += 1
      }
    }
  }
  #expect(called > 0, "the surface states no call with an instrument")
}

@Test func typedWirePreservesEnvelopeRefusesBadPayloadsAndKeepsReading() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  let bus = Bus(probe, timing: ClientTiming())
  let source = try await bus.frames(Channels.beckonFocus)
  let trace = TraceCarrier(traceparent: "00-trace-parent-01")
  probe.deliver(
    .frame(
      ReceivedFrame(
        channel: Channels.beckonFocus.name, correlationId: "first",
        payload: ["_userId": .string("did:web:kb.test:users:person")], trace: trace)))
  probe.deliver(
    .frame(
      ReceivedFrame(
        channel: Channels.beckonFocus.name, correlationId: "second",
        payload: [
          "resourceId": .string("res-1"), "_userId": .string("did:web:kb.test:users:person"),
          "_unrecognized": .string("ignore"),
        ], trace: trace)))
  var iterator = source.makeAsyncIterator()
  guard case .refused(let bad) = try await iterator.next() else {
    Issue.record("Malformed frame delivered")
    return
  }
  #expect(bad.channel == Channels.beckonFocus.name)
  #expect(bad.member == "payload.resourceId")
  #expect(bad.reason == .lacks)
  #expect(bad.correlationId == "first")
  #expect(try bad.payload?.object["_userId"] != nil)
  guard case .delivered(let good) = try await iterator.next() else {
    Issue.record("Valid frame refused")
    return
  }
  #expect(good.payload.resourceId.value == "res-1")
  #expect(good.correlationId == "second")
  #expect(good.trace == trace)
  #expect(good.userId?.value == "did:web:kb.test:users:person")
  var second = source.makeAsyncIterator()
  await #expect(throws: MultipleConsumers.self) { try await second.next() }
  probe.deliver(
    .frame(
      ReceivedFrame(channel: Channels.beckonFocus.name, payload: ["resourceId": .string("res-2")])))
  guard case .delivered(let third) = try await iterator.next() else {
    Issue.record("Second reader ended first")
    return
  }
  #expect(third.payload.resourceId.value == "res-2")
  source.dispose()
  #expect(try await iterator.next() == nil)
}
@Test func scopedReadsHoldOnlyTheirResourceAndReleaseAtTheEnd() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  let bus = Bus(probe, timing: ClientTiming())
  let resource = try ResourceId("res-1")
  let source = try await bus.frames(Channels.markAdded, resource: resource)
  #expect(probe.holds == 1)
  // Another reader holds res-2, so its frame reaches the stream, and this read passes it by.
  let elsewhere = await probe.subscribeToResource(try ResourceId("res-2"))
  probe.deliver(
    .frame(
      ReceivedFrame(channel: Channels.markAdded.name, payload: [:], scope: try ResourceId("res-2")))
  )
  probe.deliver(
    .frame(
      ReceivedFrame(
        channel: Channels.markAdded.name, payload: ["test-source": .string("wanted")],
        scope: resource)))
  elsewhere.dispose()
  probe.dispose()
  var iterator = source.makeAsyncIterator()
  guard case .refused(let wanted) = try await iterator.next() else {
    Issue.record("No scoped frame")
    return
  }
  #expect(try wanted.payload?.object["test-source"] == .string("wanted"))
  #expect(wanted.scope == resource)
  #expect(try await iterator.next() == nil)
  #expect(probe.holds == 0)
  source.dispose()
  #expect(probe.holds == 0)
}
@Test func clientsBridgeOnlyReceivedFramesAndDisposeExactlyOnce() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  var client: XynologClient? = try await XynologClient(transport: probe, timing: ClientTiming())
  #expect(client?.auth == nil)
  #expect(client?.system == nil)
  let bus = try #require(client?.bus)
  let local = bus.frames(Channels.beckonSparkle)
  _ = try await client?.beckon.sparkleAll(AnnotationId("ann-1"))
  // Emission itself cannot loop back. Only the received copy is bridged.
  probe.deliver(
    .frame(
      ReceivedFrame(
        channel: Channels.beckonSparkle.name, payload: ["annotationId": .string("ann-2")])))
  let first = try await withinTestDeadline {
    var iterator = local.makeAsyncIterator()
    return try await iterator.next()
  }
  guard case .delivered(let frame) = first else {
    Issue.record("Wire event was not bridged")
    return
  }
  #expect(frame.payload.annotationId.value == "ann-2")
  let closing = bus.frames(Channels.beckonSparkle)
  client?.dispose()
  client = nil
  #expect(probe.disposals == 1)
  var closingReader = closing.makeAsyncIterator()
  #expect(try await closingReader.next() == nil)
  #expect(throws: BusRequestError.self) {
    try bus.emit(Channels.beckonSparkle, BeckonSparkleEvent(annotationId: AnnotationId("ann-3")))
  }
}
/// What each method sends is held by the surface's cases.
@Test func addingToTheVocabularyGivesWhatTheKnowledgeBaseSaysItChanged() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  let vocabulary = Mutex<Set<String>>([])
  probe.handle { operation, payload in
    let named =
      try operation == Operations.frameAddEntityType.request.name
      ? payload["tag"] : payload["schema"]?.object["id"]
    let name = try #require(named).text
    let isNew = vocabulary.withLock { $0.insert(name).inserted }
    return try wirePayload(FrameAddOk(response: FrameAddOkResponse(changed: isNew)))
  }
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  #expect(try await client.frame.addEntityType("Person"))
  #expect(try await !client.frame.addEntityType("Person"))
  #expect(
    try await client.frame.addEntityTypes(["Place", "Person", "Event", "Place"])
      == ["Place", "Event"])
  #expect(try await client.frame.addEntityTypes(["Person"]) == [])
  let schema = TagSchema(
    id: "toulmin", name: "Toulmin", description: "The parts of an argument", domain: "general",
    tags: [])
  #expect(try await client.frame.addTagSchema(schema))
  #expect(try await !client.frame.addTagSchema(schema))
}
@Test func namespaceRequestsPropagateFailuresAndStopSequentialWrites() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  probe.setFailure(BusRequestError(.busRejected, "refused"))
  do {
    _ = try await client.frame.addEntityTypes(["first", "second"])
    Issue.record("Refusal succeeded")
  } catch let error as BusRequestError { #expect(error.reason == .busRejected) }
  #expect(probe.calls.count == 1)
  probe.reset()
  for count in [nil, 0, 11] as [Int?] {
    probe.setCount(count)
    #expect(try await client.beckon.attention(ResourceId("res-1")) == count)
  }
}
@Test func malformedOperationRepliesFailWithoutDiscardingARequiredName() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  probe.handle { _, _ in [:] }
  let bus = Bus(probe, timing: ClientTiming())
  do {
    _ = try await bus.request(
      Operations.browseResourceRequested, BrowseResourceRequest(resourceId: ResourceId("res-1")))
    Issue.record("A malformed reply succeeded")
  } catch let error as TransportError {
    #expect(error.reason == .error)
    #expect(error.description.contains("response"))
  }
}

/// Whether a schema admits null: null its second type, or a member of its union.
private func admitsNull(_ schema: [String: JSONValue]) -> Bool {
  if case .array(let types)? = schema["type"] { return types.contains(.string("null")) }
  let nullType = JSONValue.object(["type": .string("null")])
  return ["anyOf", "oneOf"].contains { key in
    if case .array(let members)? = schema[key] { return members.contains(nullType) }
    return false
  }
}

@Test func payloadDiagnosticsFollowTheSchemaAndPreferMissingParents() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  let user = try await encoded(probe.getCurrentUser()).object
  let schema = try ProtocolData.schema(
    Checkout.tree, "https://xynolog.org/protocol/UserResponse.json"
  ).object
  #expect(faultOf("UserResponse", .object(user)) == nil)
  for value in try required(schema, "required").array {
    let name = try value.text
    let lacking = Fault(member: name, reason: .lacks)
    var missing = user
    missing.removeValue(forKey: name)
    #expect(faultOf("UserResponse", .object(missing)) == lacking)
    missing[name] = .null
    let property = try #require(required(schema, "properties").object[name]).object
    #expect(
      faultOf("UserResponse", .object(missing))
        == (admitsNull(property) ? nil : lacking))
  }
  var status = try await encoded(probe.getStatus()).object
  status["features"] = .object([:])
  status.removeValue(forKey: "version")
  #expect(faultOf("StatusResponse", .object(status)) == Fault(member: "version", reason: .lacks))
  status["version"] = .string("test")
  #expect(
    faultOf("StatusResponse", .object(status))
      == Fault(member: "features.semanticContent", reason: .lacks))
}

@Test func cancellingScopedConstructionReleasesItsHold() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  let task = Task {
    withUnsafeCurrentTask { $0?.cancel() }
    return try await Bus(probe, timing: ClientTiming()).frames(
      Channels.markAdded, resource: ResourceId("res-1"))
  }
  do {
    _ = try await task.value
    Issue.record("A cancelled scoped read opened")
  } catch is CancellationError {}
  #expect(probe.holds == 0)
}

@Test func breakingOrCancellingATypedReadReleasesItsScopeWhileTheSequenceIsHeld() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  let source = try await Bus(probe, timing: ClientTiming()).frames(
    Channels.markAdded, resource: ResourceId("res-1"))
  probe.deliver(
    .frame(
      ReceivedFrame(channel: Channels.markAdded.name, payload: [:], scope: try ResourceId("res-1")))
  )
  for try await _ in source { break }
  #expect(probe.holds == 0)
  let waiting = try await Bus(probe, timing: ClientTiming()).frames(
    Channels.markAdded, resource: ResourceId("res-2"))
  #expect(probe.holds == 1)
  let task = Task { for try await _ in waiting {} }
  task.cancel()
  _ = try await task.value
  #expect(probe.holds == 0)
  source.dispose()
  waiting.dispose()
}
private func eventReader<Payload>(_ source: Typed<Payload>)
  -> @Sendable () async throws -> JSONValue
{
  {
    var iterator = source.makeAsyncIterator()
    guard case .delivered(let frame) = try await iterator.next() else {
      throw ShapeFailure.shape("No delivered event")
    }
    return try encoded(frame.payload)
  }
}
private let eventReadersByName:
  [String: @Sendable (XynologClient) -> @Sendable () async throws -> JSONValue] = [
    "job.announce": { eventReader($0.job.announce()) }
  ]

@Test func cancelledClientConstructionReleasesItsListenerBeforeTakingOwnership() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  probe.onFrames { withUnsafeCurrentTask { $0?.cancel() } }
  let task = Task { try await XynologClient(transport: probe, timing: ClientTiming()) }
  do {
    _ = try await task.value
    Issue.record("Cancelled constructor succeeded")
  } catch is CancellationError {}
  #expect(probe.frameEnds == 1)
  #expect(probe.disposals == 0)
  probe.dispose()
}
private struct ReadFailure: Error {}
@Test func aTypedReadReleasesItsResourceWhenItsSourceFails() async throws {
  let (stream, continuation) = AsyncThrowingStream<Carried, any Error>.makeStream()
  let released = Watched(false)
  let source = Events(stream, stop: { continuation.finish() })
  let typed = Typed<EnrichedResourceEvent>(
    channel: Channels.markAdded.name, source: source,
    resource: try ResourceId("res-1"), hold: ResourceHold { released.set(true) })
  continuation.finish(throwing: ReadFailure())
  var iterator = typed.makeAsyncIterator()
  await #expect(throws: ReadFailure.self) { try await iterator.next() }
  #expect(released.value)
}
@Test func requiredMemberDiagnosticsTraverseArraysAndMapsWithoutExposingTheirKeys() throws {
  let row = try #require(ProtocolData.annotationsReaderCases(Checkout.tree).cases.first)
  var annotation = try row.annotation.object
  annotation.removeValue(forKey: "id")
  let array = JSONValue.object(["annotations": .array([.object(annotation)]), "total": .number(1)])
  #expect(
    faultOf("GetAnnotationsResponse", array) == Fault(member: "annotations.id", reason: .lacks))
  let cursor = UnitCursor(next: 20, size: 100, found: 3, emitted: 2, errors: 0)
  let reached = try JobCheckpointCommand(
    jobId: JobId("job-1"), attempt: JobAttempt(1), completedUnits: [],
    unitCursors: ["some-unit": cursor])
  var payload = try wirePayload(reached)
  var incomplete = try wirePayload(cursor)
  incomplete.removeValue(forKey: "size")
  payload["unitCursors"] = .object(["some-unit": .object(incomplete)])
  #expect(
    faultOf("JobCheckpointCommand", .object(payload))
      == Fault(member: "unitCursors.size", reason: .lacks))
}

/// The steps of a pattern that take exactly `text`'s code points, one after another.
private func literally(_ text: String) -> [Term] {
  text.unicodeScalars.map { Term.step(Step(of: [$0.value...$0.value], min: 1, max: 1)) }
}
private let lowercase = Term.step(Step(of: [97...122], min: 1, max: nil))
private let malformedItself = Fault(member: "", reason: .malformed)

@Test func aPatternsGroupIsOneOfItsAlternativesAndATextIsOfItWhenSomeReadingTakesAllOfIt() {
  let anything = Term.step(Step(of: [0...0x10FFFF], min: 0, max: nil))
  let method = Shape(
    kinds: [.string],
    pattern: [Term.group(Group(either: [literally("GET"), literally("POST")], min: 1, max: 1))]
      + literally(" /") + [anything])
  #expect(faultOf(method, .string("GET /")) == nil)
  #expect(faultOf(method, .string("POST /kb/x")) == nil)
  #expect(faultOf(method, .string("PUT /")) == malformedItself)
  #expect(faultOf(method, .string("GET")) == malformedItself)

  let kebab = Shape(
    kinds: [.string],
    pattern: [lowercase, .group(Group(either: [literally("-") + [lowercase]], min: 0, max: nil))])
  #expect(faultOf(kebab, .string("a")) == nil)
  #expect(faultOf(kebab, .string("one-two-three")) == nil)
  #expect(faultOf(kebab, .string("one--two")) == malformedItself)
  #expect(faultOf(kebab, .string("one-")) == malformedItself)
  // Longer than a reader that calls itself for each repetition reads.
  let repeated = "a" + String(repeating: "-b", count: 100_000)
  #expect(faultOf(kebab, .string(repeated)) == nil)
  #expect(faultOf(kebab, .string(repeated + "-")) == malformedItself)

  let letter = Term.step(Step(of: [97...122], min: 1, max: 1))
  let twoOrThreeLetters = Shape(
    kinds: [.string], pattern: [.group(Group(either: [[letter]], min: 2, max: 3))])
  #expect(faultOf(twoOrThreeLetters, .string("ab")) == nil)
  #expect(faultOf(twoOrThreeLetters, .string("abc")) == nil)
  #expect(faultOf(twoOrThreeLetters, .string("a")) == malformedItself)
  #expect(faultOf(twoOrThreeLetters, .string("abcd")) == malformedItself)

  let anyNumberOfA = Term.step(Step(of: [97...97], min: 0, max: nil))
  let emptyRepeated = Shape(
    kinds: [.string],
    pattern: [Term.group(Group(either: [[anyNumberOfA]], min: 0, max: nil))] + literally("b"))
  #expect(faultOf(emptyRepeated, .string("aab")) == nil)
  #expect(faultOf(emptyRepeated, .string("aac")) == malformedItself)
}

@Test func anObjectsMembersAreHeldTogetherAndNamedAsItsNamesSay() {
  let either = Shape(kinds: [.object], notAll: [["port", "external"]])
  #expect(faultOf(either, .object(["port": .number(1)])) == nil)
  #expect(faultOf(either, .object(["external": .string("x")])) == nil)
  #expect(
    faultOf(either, .object(["port": .number(1), "external": .string("x")])) == malformedItself)
  #expect(faultOf(either, .object(["port": .number(1), "external": .null])) == malformedItself)
  let readAsAbsent = Shape(
    kinds: [.object], members: ["port": Shape(recognized: ["http"])],
    notAll: [["port", "external"]])
  #expect(
    faultOf(readAsAbsent, .object(["port": .string("ftp"), "external": .string("x")]))
      == malformedItself)

  let nonEmpty = Shape(kinds: [.object], minMembers: 1)
  #expect(faultOf(nonEmpty, .object(["a": .number(1)])) == nil)
  #expect(faultOf(nonEmpty, .object([:])) == malformedItself)

  let few = Shape(kinds: [.object], maxMembers: 1)
  #expect(faultOf(few, .object([:])) == nil)
  #expect(faultOf(few, .object(["a": .number(1)])) == nil)
  #expect(faultOf(few, .object(["a": .number(1), "b": .null])) == malformedItself)

  let lowerNames = Shape(kinds: [.string], pattern: [lowercase])
  let lower = Shape(kinds: [.object], names: lowerNames)
  #expect(faultOf(lower, .object(["ab": .number(1), "cd": .number(2)])) == nil)
  #expect(
    faultOf(lower, .object(["ab": .number(1), "Cd": .number(2), "X": .number(3)]))
      == Fault(member: "Cd", reason: .malformed))

  let ordered = Shape(
    kinds: [.object], required: ["a"], notAll: [["a", "b"]], names: lowerNames)
  #expect(faultOf(ordered, .object(["B": .number(1)])) == Fault(member: "a", reason: .lacks))
  #expect(
    faultOf(ordered, .object(["a": .number(1), "B": .number(1)]))
      == Fault(member: "B", reason: .malformed))
  #expect(faultOf(ordered, .object(["a": .number(1), "b": .number(1)])) == malformedItself)
  let bounded = Shape(kinds: [.object], required: ["a"], minMembers: 1)
  #expect(faultOf(bounded, .object([:])) == malformedItself)
}

@Test func localScopedReadersFilterResourcesAndFinishWithTheBus() async throws {
  let bus = EventBus()
  let resource = try ResourceId("res-1")
  let source = bus.frames(Channels.markAdded, resource: resource)
  bus.receive(
    .frame(
      ReceivedFrame(
        channel: Channels.markAdded.name, payload: [:], scope: try ResourceId("other"))))
  bus.receive(
    .frame(
      ReceivedFrame(
        channel: Channels.markAdded.name, payload: ["test-source": .string("wanted")],
        scope: resource)))
  bus.dispose()
  var iterator = source.makeAsyncIterator()
  guard case .refused(let refusal) = try await iterator.next() else {
    Issue.record("Expected the matching resource's malformed frame")
    return
  }
  #expect(refusal.channel == Channels.markAdded.name)
  #expect(try refusal.payload?.object["test-source"] == .string("wanted"))
  #expect(try await iterator.next() == nil)
}
