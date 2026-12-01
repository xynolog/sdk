struct BindNamespace: BindNamespaceProtocol {
  let wire: Bus
  let bus: EventBus
  func body(
    resourceId: ResourceId, annotationId: AnnotationId, operations: [BindBodyOperation]
  ) async throws {
    _ = try await wire.request(
      Operations.bindUpdateBody,
      BindUpdateBodyCommand(
        annotationId: annotationId, resourceId: resourceId, operations: operations))
  }
  func initiate(_ input: BindInitiateCommand) throws {
    try bus.emit(Channels.bindInitiate, input)
  }
  func reportBodyError(_ input: ResourceErrorEvent) throws {
    try bus.emit(Channels.bindBodyError, input)
  }
}
