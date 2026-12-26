struct MarkNamespace: MarkNamespaceProtocol {
  let wire: Bus
  let bus: EventBus
  let transport: any Transport
  let lifetime: Lifetime
  let timing: ClientTiming
  let clock: any Clock<Duration>
  func annotation(_ input: CreateAnnotationRequest, instrument: [Instrument]?) async throws
    -> MarkCreateOkResponse
  {
    try await wire.request(
      Operations.markCreateRequest,
      MarkCreateRequest(resourceId: input.target.source, request: input, instrument: instrument)
    ).response
  }
  func delete(resourceId: ResourceId, annotationId: AnnotationId, instrument: [Instrument]?)
    async throws
  {
    _ = try await wire.request(
      Operations.markDelete,
      MarkDeleteCommand(instrument: instrument, annotationId: annotationId, resourceId: resourceId))
  }
  func archive(_ resourceId: ResourceId, instrument: [Instrument]?) async throws {
    _ = try await wire.request(
      Operations.markArchive, MarkArchiveCommand(instrument: instrument, resourceId: resourceId))
  }
  func unarchive(_ resourceId: ResourceId, instrument: [Instrument]?) async throws {
    _ = try await wire.request(
      Operations.markUnarchive,
      MarkUnarchiveCommand(instrument: instrument, resourceId: resourceId))
  }
  func updateEntityTypes(
    resourceId: ResourceId, current: [String], updated: [String], instrument: [Instrument]?
  ) async throws {
    _ = try await wire.request(
      Operations.markUpdateEntityTypes,
      MarkUpdateEntityTypesCommand(
        resourceId: resourceId, instrument: instrument, currentEntityTypes: current,
        updatedEntityTypes: updated))
  }
  func nameConversation(conversationId: ConversationId, name: String, instrument: [Instrument]?)
    async throws
  {
    _ = try await wire.request(
      Operations.markNameConversation,
      MarkNameConversationCommand(
        conversationId: conversationId, name: name, instrument: instrument))
  }
  func delegate(resourceId: ResourceId, params: MarkJobParams) -> Delegation<
    MarkJobCompleteCommand
  > {
    let clock = clock
    return follow(
      create: .markJobCreateCommand(MarkJobCreateCommand(resourceId: resourceId, params: params)),
      wire: wire, bus: bus, transport: transport, lifetime: lifetime, timing: timing,
      clock: clock, completion: MarkJobCompleteCommand.self)
  }
  func request(source: ResourceId, selector: AnnotationSelector, motivation: Motivation)
    throws
  {
    try bus.emit(
      Channels.markRequested,
      MarkRequestedEvent(source: source, selector: selector, motivation: motivation))
  }
  func submit(_ input: MarkSubmitEvent) throws { try bus.emit(Channels.markSubmit, input) }
  func reportDeleteError(_ input: ResourceErrorEvent) throws {
    try bus.emit(Channels.markDeleteError, input)
  }
}
