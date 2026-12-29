/// The ordered wire a client uses, independent of how it reaches a knowledge base.
public protocol Transport: Sendable {
  var baseUrl: String { get }
  var state: Watched<ConnectionState> { get }
  /// What this transport delivers on `channels`: each frame, or a frame's refusal in its place. An
  /// empty channel list listens to everything it delivers.
  func frames(_ channels: [String]) async throws -> Events<Carried>
  /// Publishes on `bus`, its client's own, what this transport delivers from now until it is
  /// disposed: each frame, or a frame's refusal in its place, by `EventBus.receive(_:)` and within
  /// the delivery. A request's reply is published before the request is answered, so what a program
  /// says on the bus once it has its answer is heard after the reply.
  func bridgeInto(_ bus: EventBus)
  func subscribeToResource(_ resource: ResourceId) async -> ResourceHold
  /// Sends one frame on `channel`, in the trace `trace` names, or in none.
  func emit(
    channel: String, payload: [String: JSONValue], scope: ResourceId?, correlationId: String?,
    trace: TraceCarrier?
  ) async throws -> Int?
  /// The reply to the request of `operation`, sent in the trace `trace` names, or in none: its
  /// result's frame, with the trace the reply arrived in, or its failure as the error. `enqueued`
  /// is told once the request is handed to the wire, before its reply can come. It keeps no
  /// deadline: the bus that asks keeps the request's, and gives the request up by cancelling its
  /// task, which ends it.
  func request(
    operation: String, payload: [String: JSONValue], trace: TraceCarrier?,
    enqueued: (@Sendable () -> Void)?
  ) async throws -> ReceivedFrame
  /// Tells `listener` each failure the transport meets (everything a server refused, every request
  /// the gateway never answered, and every line its stream carried that names no reader) within
  /// the telling: before the call that met it returns, so in the order they were met. Taken first,
  /// it is told at once the latest `Timings.errorsKeptForFirstReaderCount` met before it came, in
  /// order; taken later, those met from then on. It is held until the transport is disposed, and
  /// one taken after that is told nothing. It must not wait, nor call back into the transport's
  /// failures.
  func tellFailures(to listener: @escaping @Sendable (TransportError) -> Void)
  func dispose()
}
public protocol GatewayOperations: Sendable {
  func getCurrentUser() async throws -> UserResponse
  /// An address that opens, by itself, the one file of `resource` that has `checksum`. Each call
  /// asks the gateway for a new one.
  func getMediaUrl(_ resource: ResourceId, checksum: String) async throws -> MediaUrl
  func getProtectedResourceMetadata() async throws -> ProtectedResourceMetadata
  func healthCheck() async throws -> HealthResponse
  func getStatus() async throws -> StatusResponse
}

public protocol ContentTransport: Sendable {
  /// The bytes of the resource's display, or, given a `checksum`, those of its representation that
  /// has it.
  func getBinary(_ resource: ResourceId, checksum: String?) async throws -> ResourceRepresentation
  /// As `getBinary`, the bytes as they arrive.
  func getBinaryStream(_ resource: ResourceId, checksum: String?) async throws
    -> ResourceRepresentationStream
  /// The resource's anchored text, unpacked: the one read from its display's present bytes, or why
  /// there is none.
  func getAnchoredText(_ resource: ResourceId) async throws -> AnchoredTextAnswer
  func getAnnotations(_ resource: ResourceId) async throws -> GetAnnotationsResponse
  func getResourceGraph(_ resource: ResourceId) async throws -> GetResourceResponse
  /// A conversation: its turns, and the runs over it with how each stands.
  func getConversation(_ conversation: ConversationId) async throws -> Conversation
  /// A run over a conversation, with each tool it called.
  func getConversationRun(conversation: ConversationId, run: RunId) async throws
    -> ConversationRunDetail
  /// Creates a resource, with its further files when the request has any.
  func putBinary(_ request: PutBinaryRequest) -> Upload<CreateResourceResponse>
  /// Adds one more file to a resource, beside its display.
  func putRepresentation(resource: ResourceId, request: PutRepresentationRequest) -> Upload<
    AddRepresentationResponse
  >
  /// Adds the anchored text of what a resource shows, or showed: one more of its files, or, in the
  /// place of the text those bytes have, the one the request says it replaces.
  func putAnchoredText(resource: ResourceId, request: PutAnchoredTextRequest) -> Upload<
    AddRepresentationResponse
  >
  /// Adds a turn to a conversation: its message, which becomes a resource. A message sent again
  /// under one turn's id is that turn.
  func putMessage(conversation: ConversationId, turn: TurnId, request: PutMessageRequest)
    -> Upload<CreateResourceResponse>
  /// Keeps a text a model is given, which becomes a resource. The same text is one resource.
  func putGivenText(_ request: PutGivenTextRequest) -> Upload<CreateResourceResponse>
}
