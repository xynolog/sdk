struct BrowseNamespace: BrowseNamespaceProtocol {
  let wire: Bus
  let bus: EventBus
  let lifetime: Lifetime
  let content: (any ContentTransport)?
  let live: LiveQueries

  func entityTypes() -> Cached<[String]> { live.entityTypes }
  func tagSchemas() -> Cached<[TagSchema]> { live.tagSchemas }

  func resources(filters: BrowseResourcesRequest?) -> Cached<ListResourcesResponse> {
    live.listedResources.observe(filters ?? BrowseResourcesRequest())
  }
  func engines() -> Cached<EnginesWithLimits> { live.enginesWithLimits }
  func conversations(filters: BrowseConversationsRequest?) -> Cached<ListConversationsResponse> {
    live.conversations.observe(filters ?? BrowseConversationsRequest())
  }
  func conversation(_ conversationId: ConversationId) -> Cached<Conversation> {
    live.conversation.observe(conversationId)
  }
  func conversationRun(conversationId: ConversationId, runId: RunId) -> Cached<
    ConversationRunDetail
  > {
    live.conversationRun.observe(LiveQueries.RunKey(conversation: conversationId, run: runId))
  }

  func resource(_ resourceId: ResourceId) -> Cached<ResourceDescriptor> {
    live.resources.observe(resourceId)
  }
  func events(_ resourceId: ResourceId) -> Cached<[AttributedEvent]> {
    live.events.observe(resourceId)
  }

  func annotations(_ resourceId: ResourceId) -> Cached<[Annotation]> {
    live.annotationList(resourceId)
  }
  func annotation(resourceId: ResourceId, annotationId: AnnotationId) -> Cached<Annotation> {
    live.annotation(resourceId: resourceId, annotationId: annotationId)
  }

  private var contentTransport: any ContentTransport {
    get throws {
      guard let content else { throw TransportError(.error, "No content transport is configured") }
      return content
    }
  }
  func resourceContent(_ resourceId: ResourceId) async throws -> String {
    let representation = try await resourceRepresentation(resourceId)
    return try decodeRepresentation(
      representation.data.value, contentType: representation.contentType)
  }
  func resourceGraph(_ resourceId: ResourceId) async throws -> GetResourceResponse {
    try await contentTransport.getResourceGraph(resourceId)
  }
  func resourceAnchoredText(_ resourceId: ResourceId) async throws -> AnchoredTextAnswer {
    let files = try contentTransport
    var again = false
    while true {
      let resource = try await wire.request(
        Operations.browseResourceRequested, BrowseResourceRequest(resourceId: resourceId)
      ).response.resource
      let named: String
      switch anchoredTextChecksum(resource) {
      case .success(let checksum): named = checksum
      case .failure(let absent): return .anchoredTextAbsent(absent)
      }
      do {
        let data = try await files.getBinary(resourceId, checksum: named).data.value
        if checksum(of: data) == named {
          switch try unpackAnchoredText(data) {
          case .extractedText(let extracted): return .extractedText(extracted)
          case .extractionDeclined(let declined): return .extractionDeclined(declined)
          }
        }
        if again {
          throw TransportError(
            .error,
            "The file read as \(resourceId.value)'s anchored text is not the one of checksum \(named)"
          )
        }
      } catch let failure as TransportError where failure.reason == .notFound && !again {}
      // The file was written over since it was described: what is there now is what a new description
      // names.
      again = true
    }
  }
  func resourceRepresentation(_ resourceId: ResourceId, checksum: String?) async throws
    -> ResourceRepresentation
  {
    try await contentTransport.getBinary(resourceId, checksum: checksum)
  }
  func resourceRepresentationStream(_ resourceId: ResourceId, checksum: String?) async throws
    -> ResourceRepresentationStream
  {
    try await contentTransport.getBinaryStream(resourceId, checksum: checksum)
  }

  func resourceEvents(_ resourceId: ResourceId) async throws -> [AttributedEvent] {
    try await wire.request(
      Operations.browseEventsRequested, BrowseEventsRequest(resourceId: resourceId)
    ).response.events
  }
  func annotationHistory(resourceId: ResourceId, annotationId: AnnotationId) async throws
    -> GetAnnotationHistoryResponse
  {
    try await wire.request(
      Operations.browseAnnotationHistoryRequested,
      BrowseAnnotationHistoryRequest(resourceId: resourceId, annotationId: annotationId)
    ).response
  }
  func files(dirPath: String?, sort: BrowseDirectoryRequestSort?) async throws
    -> BrowseDirectoryResultResponse
  {
    try await wire.request(
      Operations.browseDirectoryRequested,
      BrowseDirectoryRequest(
        path: dirPath ?? OptionDefaults.browseFilesDirPath,
        sort: sort ?? OptionDefaults.browseFilesSort)
    ).response
  }
  /// Everybody the knowledge base knows by name, or those of `dids`: whom a job can be asked of, and
  /// who somebody is that a job or an event names.
  func profiles(dids: [UserId]?) async throws -> [Agent] {
    try await wire.request(Operations.browseProfilesRequested, BrowseProfilesRequest(dids: dids))
      .response.profiles
  }
  func kb() async throws -> KbDescription {
    try await wire.request(Operations.browseKbRequested, BrowseKbRequest()).response
  }
  /// Open an annotation for this viewer, and where it is on this viewer's screen when that is
  /// known.
  func click(_ annotationId: AnnotationId, anchorRect: AnchorRect?) throws {
    try bus.emit(
      Channels.browseClick, BrowseClickEvent(annotationId: annotationId, anchorRect: anchorRect))
  }
  func openResource(_ resourceId: ResourceId) throws {
    try bus.emit(Channels.browseResourceOpen, BrowseResourceOpenEvent(resourceId: resourceId))
  }
  func resourceViewed(_ resourceId: ResourceId) {
    lifetime.start {
      _ = try? await wire.emit(
        Channels.browseResourceViewed, BrowseResourceViewedEvent(resourceId: resourceId))
    }
  }
}
