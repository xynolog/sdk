import Foundation

struct YieldNamespace: YieldNamespaceProtocol {
  let wire: Bus
  let bus: EventBus
  let transport: any Transport
  let lifetime: Lifetime
  let timing: ClientTiming
  let clock: any Clock<Duration>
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
  func delegate(_ params: GenerationJobParams, stallDeadlineMs: Int?) throws
    -> Delegation<YieldJobCompleteCommand>
  {
    let stall = try stallDeadlineMs ?? generationStallDeadline(maxTokens: params.maxTokens)
    let clock = clock
    return follow(
      create: .yieldJobCreateCommand(YieldJobCreateCommand(params: .generationJobParams(params))),
      wire: wire, bus: bus, transport: transport, lifetime: lifetime, timing: timing,
      stallMs: stall, clock: clock, completion: YieldJobCompleteCommand.self)
  }
  /// It has no stall deadline: a page that is read says nothing, and a scan's may take minutes.
  func delegateAnchoredText(resourceId: ResourceId, params: AnchoredTextJobParams) throws
    -> Delegation<YieldJobCompleteCommand>
  {
    let clock = clock
    return follow(
      create: .yieldJobCreateCommand(
        YieldJobCreateCommand(resourceId: resourceId, params: .anchoredTextJobParams(params))),
      wire: wire, bus: bus, transport: transport, lifetime: lifetime, timing: timing,
      clock: clock, completion: YieldJobCompleteCommand.self)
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
func generationStallDeadline(maxTokens: Int?) throws -> Int {
  let tokens = max(0, maxTokens ?? Timings.generationStallAssumedTokensCount)
  let (computed, overflowed) = Timings.generationStallPerTokenMs.multipliedReportingOverflow(
    by: tokens)
  guard !overflowed else {
    throw TransportError(.error, "The generation's stall deadline cannot be represented")
  }
  return max(Timings.generationStallFloorMs, computed)
}
