struct MarkNamespace: MarkNamespaceProtocol {
  let wire: Bus
  let bus: EventBus
  let following: Following
  func annotation(_ input: MarkAnnotationRequest, instrument: [Instrument]?) async throws
    -> MarkCreateOkResponse
  {
    let annotation = CreateAnnotationRequest(
      motivation: input.motivation, target: input.target, body: input.body)
    return try await wire.request(
      Operations.markCreateRequest,
      MarkCreateRequest(
        resourceId: input.target.source, request: annotation, instrument: instrument,
        jobId: input.jobId, attempt: input.attempt)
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
  func delegate(resourceId: ResourceId, params: MarkJobParams, askedOf: UserId?) -> Delegation {
    following.follow(
      .markJobDescription(MarkJobDescription(resourceId: resourceId, params: params)),
      askedOf: askedOf)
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
