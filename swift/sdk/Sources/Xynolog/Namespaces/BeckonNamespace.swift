struct BeckonNamespace: BeckonNamespaceProtocol {
  let wire: Bus
  let bus: EventBus
  func attention(_ resourceId: ResourceId, annotationId: AnnotationId?) async throws -> Int? {
    try await wire.emit(
      Channels.beckonFocus, BeckonFocusEvent(annotationId: annotationId, resourceId: resourceId))
  }
  func click(_ annotationId: AnnotationId) async throws -> Int? {
    try await wire.emit(Channels.browseClick, BrowseClickEvent(annotationId: annotationId))
  }
  func openResource(_ resourceId: ResourceId) async throws -> Int? {
    try await wire.emit(
      Channels.browseResourceOpen, BrowseResourceOpenEvent(resourceId: resourceId))
  }
  func sparkleAll(_ annotationId: AnnotationId) async throws -> Int? {
    try await wire.emit(Channels.beckonSparkle, BeckonSparkleEvent(annotationId: annotationId))
  }
  func hover(_ annotationId: AnnotationId?) throws {
    try bus.emit(Channels.beckonHover, BeckonHoverEvent(annotationId: annotationId))
  }
  func sparkle(_ annotationId: AnnotationId) throws {
    try bus.emit(Channels.beckonSparkle, BeckonSparkleEvent(annotationId: annotationId))
  }
}
