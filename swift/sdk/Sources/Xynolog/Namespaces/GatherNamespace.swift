struct GatherNamespace: GatherNamespaceProtocol {
  let wire: Bus
  let lifetime: Lifetime
  let live: LiveQueries

  /// A page of what elsewhere refers to `resourceId`, annotations and conversations: the page
  /// `filters` state, and the service's own when they state none. The answer's `total` counts them
  /// all.
  func referencedBy(_ resourceId: ResourceId, filters: ReferencedByFilters?) -> Cached<
    GetReferencedByResponse
  > {
    live.referencedBy.observe(
      GatherReferencedByRequest(
        resourceId: resourceId, motivation: filters?.motivation, offset: filters?.offset,
        limit: filters?.limit))
  }
  func annotation(
    resourceId: ResourceId, annotationId: AnnotationId, options: GatherAnnotationOptions?
  ) -> Running<GatherAnnotationComplete> {
    let request = GatherAnnotationRequest(
      annotationId: annotationId, resourceId: resourceId, options: options)
    return Running(lifetime: lifetime) { _ in
      try await wire.request(Operations.gatherRequested, request)
    }
  }
  func resource(_ resourceId: ResourceId, options: GatherResourceOptions?) async throws
    -> GatheredContext
  {
    let excluded = options?.excludeEntityTypes.flatMap { $0.isEmpty ? nil : $0 }
    let options = GatherResourceRequestOptions(
      depth: options?.depth ?? OptionDefaults.gatherResourceDepth,
      maxResources: options?.maxResources ?? OptionDefaults.gatherResourceMaxResources,
      includeContent: options?.includeContent ?? OptionDefaults.gatherResourceIncludeContent,
      includeSummary: options?.includeSummary ?? OptionDefaults.gatherResourceIncludeSummary,
      excludeEntityTypes: excluded)
    return try await wire.request(
      Operations.gatherResourceRequested,
      GatherResourceRequest(resourceId: resourceId, options: options)
    ).response
  }
}
