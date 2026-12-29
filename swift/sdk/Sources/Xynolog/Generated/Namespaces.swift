// Generated from protocol/specs/src/client/surface.json; do not edit.
// Regenerate: make generate (codegen/lib/surface/swift.ml)
import Foundation

/// The knowledge base's vocabulary: what kinds of things exist.
public protocol FrameNamespaceProtocol: Sendable {
  func addEntityType(_ type: String, instrument: [Instrument]?) async throws -> Bool
  func addEntityTypes(_ types: [String], instrument: [Instrument]?) async throws -> [String]
  func addTagSchema(_ schema: TagSchema, instrument: [Instrument]?) async throws -> Bool
}

extension FrameNamespaceProtocol {
  public func addEntityType(_ type: String) async throws -> Bool {
    try await addEntityType(type, instrument: nil)
  }
  public func addEntityTypes(_ types: [String]) async throws -> [String] {
    try await addEntityTypes(types, instrument: nil)
  }
  public func addTagSchema(_ schema: TagSchema) async throws -> Bool {
    try await addTagSchema(schema, instrument: nil)
  }
}

/// Reads: live queries, one-shot reads, and this viewer's own signals.
public protocol BrowseNamespaceProtocol: Sendable {
  func resource(_ resourceId: ResourceId) -> Cached<ResourceDescriptor>
  func resources(filters: BrowseResourcesRequest?) -> Cached<ListResourcesResponse>
  func annotations(_ resourceId: ResourceId) -> Cached<[Annotation]>
  func annotation(resourceId: ResourceId, annotationId: AnnotationId) -> Cached<Annotation>
  func conversations(filters: BrowseConversationsRequest?) -> Cached<ListConversationsResponse>
  func conversation(_ conversationId: ConversationId) -> Cached<Conversation>
  func conversationRun(conversationId: ConversationId, runId: RunId) -> Cached<
    ConversationRunDetail
  >
  func entityTypes() -> Cached<[String]>
  func tagSchemas() -> Cached<[TagSchema]>
  func engines() -> Cached<EnginesWithLimits>
  func profiles(dids: [UserId]?) async throws -> [Agent]
  func events(_ resourceId: ResourceId) -> Cached<[AttributedEvent]>
  func resourceContent(_ resourceId: ResourceId) async throws -> String
  func resourceGraph(_ resourceId: ResourceId) async throws -> GetResourceResponse
  func resourceAnchoredText(_ resourceId: ResourceId) async throws -> AnchoredTextAnswer
  func resourceRepresentation(_ resourceId: ResourceId, checksum: String?) async throws
    -> ResourceRepresentation
  func resourceRepresentationStream(_ resourceId: ResourceId, checksum: String?) async throws
    -> ResourceRepresentationStream
  func resourceEvents(_ resourceId: ResourceId) async throws -> [AttributedEvent]
  func annotationHistory(resourceId: ResourceId, annotationId: AnnotationId) async throws
    -> GetAnnotationHistoryResponse
  func files(dirPath: String?, sort: BrowseDirectoryRequestSort?) async throws
    -> BrowseDirectoryResultResponse
  func kb() async throws -> KbDescription
  func click(_ annotationId: AnnotationId, anchorRect: AnchorRect?) throws
  func openResource(_ resourceId: ResourceId) throws
  func resourceViewed(_ resourceId: ResourceId) throws
}

extension BrowseNamespaceProtocol {
  public func resources() -> Cached<ListResourcesResponse> { resources(filters: nil) }
  public func conversations() -> Cached<ListConversationsResponse> { conversations(filters: nil) }
  public func profiles() async throws -> [Agent] { try await profiles(dids: nil) }
  public func resourceRepresentation(_ resourceId: ResourceId) async throws
    -> ResourceRepresentation
  { try await resourceRepresentation(resourceId, checksum: nil) }
  public func resourceRepresentationStream(_ resourceId: ResourceId) async throws
    -> ResourceRepresentationStream
  { try await resourceRepresentationStream(resourceId, checksum: nil) }
  public func files(dirPath: String?) async throws -> BrowseDirectoryResultResponse {
    try await files(dirPath: dirPath, sort: nil)
  }
  public func files(sort: BrowseDirectoryRequestSort?) async throws -> BrowseDirectoryResultResponse
  { try await files(dirPath: nil, sort: sort) }
  public func files() async throws -> BrowseDirectoryResultResponse {
    try await files(dirPath: nil, sort: nil)
  }
  public func click(_ annotationId: AnnotationId) throws {
    try click(annotationId, anchorRect: nil)
  }
}

/// Annotations: their creation and removal, a resource's own metadata, and the annotating of a resource delegated as a job.
public protocol MarkNamespaceProtocol: Sendable {
  func annotation(_ input: MarkAnnotationRequest, instrument: [Instrument]?) async throws
    -> MarkCreateOkResponse
  func delete(resourceId: ResourceId, annotationId: AnnotationId, instrument: [Instrument]?)
    async throws
  func archive(_ resourceId: ResourceId, instrument: [Instrument]?) async throws
  func unarchive(_ resourceId: ResourceId, instrument: [Instrument]?) async throws
  func updateEntityTypes(
    resourceId: ResourceId, current: [String], updated: [String], instrument: [Instrument]?
  ) async throws
  func nameConversation(conversationId: ConversationId, name: String, instrument: [Instrument]?)
    async throws
  func delegate(resourceId: ResourceId, params: MarkJobParams, askedOf: UserId?) throws
    -> Delegation
  func request(source: ResourceId, selector: AnnotationSelector, motivation: Motivation) throws
  func submit(_ input: MarkSubmitEvent) throws
  func reportDeleteError(_ input: ResourceErrorEvent) throws
}

extension MarkNamespaceProtocol {
  public func annotation(_ input: MarkAnnotationRequest) async throws -> MarkCreateOkResponse {
    try await annotation(input, instrument: nil)
  }
  public func delete(resourceId: ResourceId, annotationId: AnnotationId) async throws {
    try await delete(resourceId: resourceId, annotationId: annotationId, instrument: nil)
  }
  public func archive(_ resourceId: ResourceId) async throws {
    try await archive(resourceId, instrument: nil)
  }
  public func unarchive(_ resourceId: ResourceId) async throws {
    try await unarchive(resourceId, instrument: nil)
  }
  public func updateEntityTypes(resourceId: ResourceId, current: [String], updated: [String])
    async throws
  {
    try await updateEntityTypes(
      resourceId: resourceId, current: current, updated: updated, instrument: nil)
  }
  public func nameConversation(conversationId: ConversationId, name: String) async throws {
    try await nameConversation(conversationId: conversationId, name: name, instrument: nil)
  }
  public func delegate(resourceId: ResourceId, params: MarkJobParams) throws -> Delegation {
    try delegate(resourceId: resourceId, params: params, askedOf: nil)
  }
}

/// Linking a reference to what it refers to.
public protocol BindNamespaceProtocol: Sendable {
  func body(
    resourceId: ResourceId, annotationId: AnnotationId, operations: [BindBodyOperation],
    instrument: [Instrument]?
  ) async throws
  func initiate(_ input: BindInitiateCommand) throws
  func reportBodyError(_ input: ResourceErrorEvent) throws
}

extension BindNamespaceProtocol {
  public func body(
    resourceId: ResourceId, annotationId: AnnotationId, operations: [BindBodyOperation]
  ) async throws {
    try await body(
      resourceId: resourceId, annotationId: annotationId, operations: operations, instrument: nil)
  }
}

/// Assembling the context a model is given, and what refers to a resource.
public protocol GatherNamespaceProtocol: Sendable {
  func annotation(
    resourceId: ResourceId, annotationId: AnnotationId, options: GatherAnnotationOptions?
  ) -> Running<GatherAnnotationComplete>
  func resource(_ resourceId: ResourceId, options: GatherResourceOptions?) async throws
    -> GatheredContext
  func referencedBy(_ resourceId: ResourceId, filters: ReferencedByFilters?) -> Cached<
    GetReferencedByResponse
  >
}

extension GatherNamespaceProtocol {
  public func annotation(resourceId: ResourceId, annotationId: AnnotationId) -> Running<
    GatherAnnotationComplete
  > { annotation(resourceId: resourceId, annotationId: annotationId, options: nil) }
  public func resource(_ resourceId: ResourceId) async throws -> GatheredContext {
    try await resource(resourceId, options: nil)
  }
  public func referencedBy(_ resourceId: ResourceId) -> Cached<GetReferencedByResponse> {
    referencedBy(resourceId, filters: nil)
  }
}

/// Searching: for what a reference could refer to, and for resources by text.
public protocol MatchNamespaceProtocol: Sendable {
  func search(
    resourceId: ResourceId, referenceId: AnnotationId, context: GatheredContext,
    options: MatchSearchOptions?
  ) -> Running<MatchSearchResult>
  func requestSearch(input: MatchSearchRequest, correlationId: String) throws
  func resources(_ search: String, filters: ResourceSearchFilters?) -> Cached<
    MatchResourcesResponse
  >
}

extension MatchNamespaceProtocol {
  public func search(resourceId: ResourceId, referenceId: AnnotationId, context: GatheredContext)
    -> Running<MatchSearchResult>
  { search(resourceId: resourceId, referenceId: referenceId, context: context, options: nil) }
  public func resources(_ search: String) -> Cached<MatchResourcesResponse> {
    resources(search, filters: nil)
  }
}

/// Creating resources: by upload, by a generation delegated as a job, by cloning; and adding to a conversation, whose messages are resources.
public protocol YieldNamespaceProtocol: Sendable {
  func resource(_ data: PutBinaryRequest) throws -> Upload<CreateResourceResponse>
  func representation(resourceId: ResourceId, data: PutRepresentationRequest) throws -> Upload<
    AddRepresentationResponse
  >
  func anchoredText(resourceId: ResourceId, data: PutAnchoredTextRequest) throws -> Upload<
    AddRepresentationResponse
  >
  func message(conversationId: ConversationId, turnId: TurnId, data: PutMessageRequest) throws
    -> Upload<CreateResourceResponse>
  func turn(
    conversationId: ConversationId, turnId: TurnId, resourceId: ResourceId, priorTurnId: TurnId?,
    runId: RunId?, instrument: [Instrument]?
  ) async throws
  func givenText(_ data: PutGivenTextRequest) throws -> Upload<CreateResourceResponse>
  func delegate(_ params: GenerationJobParams, askedOf: UserId?) throws -> Delegation
  func delegateAnchoredText(resourceId: ResourceId, params: AnchoredTextJobParams, askedOf: UserId?)
    throws -> Delegation
  func cloneToken(_ resourceId: ResourceId) async throws -> CloneResourceWithTokenResponse
  func fromToken(_ token: String) async throws -> ResourceDescriptor
  func createFromToken(_ options: CreateFromTokenOptions) async throws -> CreateResourceResponse
  func clone() throws
}

extension YieldNamespaceProtocol {
  public func turn(
    conversationId: ConversationId, turnId: TurnId, resourceId: ResourceId, priorTurnId: TurnId?,
    runId: RunId?
  ) async throws {
    try await turn(
      conversationId: conversationId, turnId: turnId, resourceId: resourceId,
      priorTurnId: priorTurnId, runId: runId, instrument: nil)
  }
  public func turn(
    conversationId: ConversationId, turnId: TurnId, resourceId: ResourceId, priorTurnId: TurnId?,
    instrument: [Instrument]?
  ) async throws {
    try await turn(
      conversationId: conversationId, turnId: turnId, resourceId: resourceId,
      priorTurnId: priorTurnId, runId: nil, instrument: instrument)
  }
  public func turn(
    conversationId: ConversationId, turnId: TurnId, resourceId: ResourceId, priorTurnId: TurnId?
  ) async throws {
    try await turn(
      conversationId: conversationId, turnId: turnId, resourceId: resourceId,
      priorTurnId: priorTurnId, runId: nil, instrument: nil)
  }
  public func turn(
    conversationId: ConversationId, turnId: TurnId, resourceId: ResourceId, runId: RunId?,
    instrument: [Instrument]?
  ) async throws {
    try await turn(
      conversationId: conversationId, turnId: turnId, resourceId: resourceId, priorTurnId: nil,
      runId: runId, instrument: instrument)
  }
  public func turn(
    conversationId: ConversationId, turnId: TurnId, resourceId: ResourceId, runId: RunId?
  ) async throws {
    try await turn(
      conversationId: conversationId, turnId: turnId, resourceId: resourceId, priorTurnId: nil,
      runId: runId, instrument: nil)
  }
  public func turn(
    conversationId: ConversationId, turnId: TurnId, resourceId: ResourceId,
    instrument: [Instrument]?
  ) async throws {
    try await turn(
      conversationId: conversationId, turnId: turnId, resourceId: resourceId, priorTurnId: nil,
      runId: nil, instrument: instrument)
  }
  public func turn(conversationId: ConversationId, turnId: TurnId, resourceId: ResourceId)
    async throws
  {
    try await turn(
      conversationId: conversationId, turnId: turnId, resourceId: resourceId, priorTurnId: nil,
      runId: nil, instrument: nil)
  }
  public func delegate(_ params: GenerationJobParams) throws -> Delegation {
    try delegate(params, askedOf: nil)
  }
  public func delegateAnchoredText(resourceId: ResourceId, params: AnchoredTextJobParams) throws
    -> Delegation
  { try delegateAnchoredText(resourceId: resourceId, params: params, askedOf: nil) }
}

/// Attention: driving the other participants' viewers, and this viewer's own signals.
public protocol BeckonNamespaceProtocol: Sendable {
  func attention(_ resourceId: ResourceId, annotationId: AnnotationId?) async throws -> Int?
  func click(_ annotationId: AnnotationId) async throws -> Int?
  func openResource(_ resourceId: ResourceId) async throws -> Int?
  func sparkleAll(_ annotationId: AnnotationId) async throws -> Int?
  func hover(_ annotationId: AnnotationId?) throws
  func sparkle(_ annotationId: AnnotationId) throws
}

extension BeckonNamespaceProtocol {
  public func attention(_ resourceId: ResourceId) async throws -> Int? {
    try await attention(resourceId, annotationId: nil)
  }
}

/// Jobs: asking for one, taking one and ending one's attempt at it, asking for one to be stopped, how each stands, by itself, in a list and as it is announced, who takes which, and, for a worker, the claiming of them.
public protocol JobNamespaceProtocol: Sendable {
  func announce() -> Typed<JobAnnouncement>
  func status(_ jobId: JobId) async throws -> Job
  func list(_ page: JobListRequest) async throws -> JobListResponse
  func create(_ job: JobDescription, askedOf: UserId?) async throws -> Job
  func take(_ job: Job, instrument: [Instrument]?) async throws -> JobTakeReply
  func complete(_ job: JobRunning, result: JobResult?, instrument: [Instrument]?) async throws
    -> JobReply
  func release(_ job: JobRunning, reached: JobReached?, instrument: [Instrument]?) async throws
    -> JobReply
  func cancel(_ jobId: JobId, instrument: [Instrument]?) async throws -> JobReply
  func workers() async throws -> [JobWorkersOfAccount]
  func claim(_ worker: Worker, options: ClaimOptions?) -> Claims
}

extension JobNamespaceProtocol {
  public func create(_ job: JobDescription) async throws -> Job {
    try await create(job, askedOf: nil)
  }
  public func take(_ job: Job) async throws -> JobTakeReply { try await take(job, instrument: nil) }
  public func complete(_ job: JobRunning, result: JobResult?) async throws -> JobReply {
    try await complete(job, result: result, instrument: nil)
  }
  public func complete(_ job: JobRunning, instrument: [Instrument]?) async throws -> JobReply {
    try await complete(job, result: nil, instrument: instrument)
  }
  public func complete(_ job: JobRunning) async throws -> JobReply {
    try await complete(job, result: nil, instrument: nil)
  }
  public func release(_ job: JobRunning, reached: JobReached?) async throws -> JobReply {
    try await release(job, reached: reached, instrument: nil)
  }
  public func release(_ job: JobRunning, instrument: [Instrument]?) async throws -> JobReply {
    try await release(job, reached: nil, instrument: instrument)
  }
  public func release(_ job: JobRunning) async throws -> JobReply {
    try await release(job, reached: nil, instrument: nil)
  }
  public func cancel(_ jobId: JobId) async throws -> JobReply {
    try await cancel(jobId, instrument: nil)
  }
  public func claim(_ worker: Worker) -> Claims { claim(worker, options: nil) }
}

/// Running a model over a conversation: what is recorded of a run before the model is asked, of each tool it calls before that is run, and of a run that ends with no answer. A run that answers is ended by its turn (`yield.message`).
public protocol ConversationNamespaceProtocol: Sendable {
  func startRun(
    conversationId: ConversationId, runId: RunId, answersTurnId: TurnId, shownFromTurnId: TurnId,
    givenResourceIds: [ResourceId], callsShownFromTurnId: TurnId?, instrument: [Instrument]?
  ) async throws
  func callTools(
    conversationId: ConversationId, runId: RunId, calls: [ToolCall], said: String?,
    instrument: [Instrument]?
  ) async throws
  func returnTool(
    conversationId: ConversationId, runId: RunId, callId: CallId, outcome: ToolCallOutcome,
    told: String, instrument: [Instrument]?
  ) async throws
  func endRun(
    conversationId: ConversationId, runId: RunId, outcome: RunEnd, reason: String?,
    instrument: [Instrument]?
  ) async throws
}

extension ConversationNamespaceProtocol {
  public func startRun(
    conversationId: ConversationId, runId: RunId, answersTurnId: TurnId, shownFromTurnId: TurnId,
    givenResourceIds: [ResourceId], callsShownFromTurnId: TurnId?
  ) async throws {
    try await startRun(
      conversationId: conversationId, runId: runId, answersTurnId: answersTurnId,
      shownFromTurnId: shownFromTurnId, givenResourceIds: givenResourceIds,
      callsShownFromTurnId: callsShownFromTurnId, instrument: nil)
  }
  public func startRun(
    conversationId: ConversationId, runId: RunId, answersTurnId: TurnId, shownFromTurnId: TurnId,
    givenResourceIds: [ResourceId], instrument: [Instrument]?
  ) async throws {
    try await startRun(
      conversationId: conversationId, runId: runId, answersTurnId: answersTurnId,
      shownFromTurnId: shownFromTurnId, givenResourceIds: givenResourceIds,
      callsShownFromTurnId: nil, instrument: instrument)
  }
  public func startRun(
    conversationId: ConversationId, runId: RunId, answersTurnId: TurnId, shownFromTurnId: TurnId,
    givenResourceIds: [ResourceId]
  ) async throws {
    try await startRun(
      conversationId: conversationId, runId: runId, answersTurnId: answersTurnId,
      shownFromTurnId: shownFromTurnId, givenResourceIds: givenResourceIds,
      callsShownFromTurnId: nil, instrument: nil)
  }
  public func callTools(
    conversationId: ConversationId, runId: RunId, calls: [ToolCall], said: String?
  ) async throws {
    try await callTools(
      conversationId: conversationId, runId: runId, calls: calls, said: said, instrument: nil)
  }
  public func callTools(
    conversationId: ConversationId, runId: RunId, calls: [ToolCall], instrument: [Instrument]?
  ) async throws {
    try await callTools(
      conversationId: conversationId, runId: runId, calls: calls, said: nil, instrument: instrument)
  }
  public func callTools(conversationId: ConversationId, runId: RunId, calls: [ToolCall])
    async throws
  {
    try await callTools(
      conversationId: conversationId, runId: runId, calls: calls, said: nil, instrument: nil)
  }
  public func returnTool(
    conversationId: ConversationId, runId: RunId, callId: CallId, outcome: ToolCallOutcome,
    told: String
  ) async throws {
    try await returnTool(
      conversationId: conversationId, runId: runId, callId: callId, outcome: outcome, told: told,
      instrument: nil)
  }
  public func endRun(conversationId: ConversationId, runId: RunId, outcome: RunEnd, reason: String?)
    async throws
  {
    try await endRun(
      conversationId: conversationId, runId: runId, outcome: outcome, reason: reason,
      instrument: nil)
  }
  public func endRun(
    conversationId: ConversationId, runId: RunId, outcome: RunEnd, instrument: [Instrument]?
  ) async throws {
    try await endRun(
      conversationId: conversationId, runId: runId, outcome: outcome, reason: nil,
      instrument: instrument)
  }
  public func endRun(conversationId: ConversationId, runId: RunId, outcome: RunEnd) async throws {
    try await endRun(
      conversationId: conversationId, runId: runId, outcome: outcome, reason: nil, instrument: nil)
  }
}

/// The gateway's view of who is signed in. Present when the client was given a gateway.
public protocol AuthNamespaceProtocol: Sendable {
  func me() async throws -> UserResponse
  func mediaUrl(resourceId: ResourceId, checksum: String) async throws -> MediaUrl
  func protectedResourceMetadata() async throws -> ProtectedResourceMetadata
}

/// What the knowledge base says about itself. Present when the client was given a gateway.
public protocol SystemNamespaceProtocol: Sendable {
  func healthCheck() async throws -> HealthResponse
  func status() async throws -> StatusResponse
}
