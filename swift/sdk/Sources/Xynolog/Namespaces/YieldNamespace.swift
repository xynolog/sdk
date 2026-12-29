import Foundation

struct YieldNamespace: YieldNamespaceProtocol {
  let wire: Bus
  let bus: EventBus
  let following: Following
  let content: (any ContentTransport)?

  func resource(_ data: PutBinaryRequest) throws -> Upload<CreateResourceResponse> {
    guard let content else { throw TransportError(.error, "No content transport is configured") }
    return content.putBinary(data)
  }
  func representation(resourceId: ResourceId, data: PutRepresentationRequest) throws
    -> Upload<AddRepresentationResponse>
  {
    guard let content else { throw TransportError(.error, "No content transport is configured") }
    return content.putRepresentation(resource: resourceId, request: data)
  }
  func anchoredText(resourceId: ResourceId, data: PutAnchoredTextRequest) throws
    -> Upload<AddRepresentationResponse>
  {
    guard let content else { throw TransportError(.error, "No content transport is configured") }
    return content.putAnchoredText(resource: resourceId, request: data)
  }
  func message(conversationId: ConversationId, turnId: TurnId, data: PutMessageRequest) throws
    -> Upload<CreateResourceResponse>
  {
    guard let content else { throw TransportError(.error, "No content transport is configured") }
    return content.putMessage(conversation: conversationId, turn: turnId, request: data)
  }
  func turn(
    conversationId: ConversationId, turnId: TurnId, resourceId: ResourceId, priorTurnId: TurnId?,
    runId: RunId?, instrument: [Instrument]?
  ) async throws {
    _ = try await wire.request(
      Operations.yieldAddTurn,
      YieldAddTurnCommand(
        conversationId: conversationId, turnId: turnId, priorTurnId: priorTurnId,
        resourceId: resourceId, runId: runId, instrument: instrument))
  }
  func givenText(_ data: PutGivenTextRequest) throws -> Upload<CreateResourceResponse> {
    guard let content else { throw TransportError(.error, "No content transport is configured") }
    return content.putGivenText(data)
  }
  func createFromToken(_ options: CreateFromTokenOptions) async throws
    -> CreateResourceResponse
  {
    guard let content else { throw TransportError(.error, "No content transport is configured") }
    let source = try await fromToken(options.token)
    try Task.checkCancellation()
    let format = cloneFormat(primaryMediaType(source))
    let upload = content.putBinary(
      PutBinaryRequest(
        name: options.name, file: byteSourceOf(Data(options.content.utf8)), format: format,
        storageUri: options.storageUri, instrument: options.instrument,
        cloneToken: options.token, archiveOriginal: options.archiveOriginal))
    return try await upload.completed()
  }
  /// The context's focus says what the job is about, so the job names no resource.
  func delegate(_ params: GenerationJobParams, askedOf: UserId?) -> Delegation {
    following.follow(
      .yieldJobDescription(YieldJobDescription(params: .generationJobParams(params))),
      askedOf: askedOf)
  }
  /// Whoever does it reads the bytes the display has by then. Where those have a text already, they
  /// leave it, unless `params.replaces` names that text by its checksum.
  func delegateAnchoredText(resourceId: ResourceId, params: AnchoredTextJobParams, askedOf: UserId?)
    -> Delegation
  {
    following.follow(
      .yieldJobDescription(
        YieldJobDescription(resourceId: resourceId, params: .anchoredTextJobParams(params))),
      askedOf: askedOf)
  }
  func cloneToken(_ resourceId: ResourceId) async throws -> CloneResourceWithTokenResponse {
    try await wire.request(
      Operations.yieldCloneTokenRequested, YieldCloneTokenRequest(resourceId: resourceId)
    ).response
  }
  func fromToken(_ token: String) async throws -> ResourceDescriptor {
    try await wire.request(
      Operations.yieldCloneResourceRequested, YieldCloneResourceRequest(token: token)
    ).response.sourceResource
  }
  func clone() throws { try bus.emit(Channels.yieldClone, BusEmptyPayload()) }
}
