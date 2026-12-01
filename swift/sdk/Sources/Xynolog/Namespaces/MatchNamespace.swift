struct MatchNamespace: MatchNamespaceProtocol {
  let wire: Bus
  let bus: EventBus
  let lifetime: Lifetime
  let live: LiveQueries

  func resources(_ search: String, filters: ResourceSearchFilters?) -> Cached<
    MatchResourcesResponse
  > {
    live.matchedResources.observe(
      MatchResourcesRequest(search, filters: filters ?? ResourceSearchFilters()))
  }
  func search(
    resourceId: ResourceId, referenceId: AnnotationId, context: GatheredContext,
    options: MatchSearchOptions?
  ) -> Running<MatchSearchResult> {
    search(
      MatchSearchRequest(
        resourceId: resourceId, referenceId: referenceId, context: context, limit: options?.limit,
        useSemanticScoring: options?.useSemanticScoring))
  }

  /// The search `request` asks for, its limit filled where it leaves it out with
  /// `OptionDefaults.matchSearchLimit`.
  func search(_ request: MatchSearchRequest) -> Running<MatchSearchResult> {
    var request = request
    if request.limit == nil { request.limit = OptionDefaults.matchSearchLimit }
    return Running(lifetime: lifetime) { [request] _ in
      try await wire.request(Operations.matchSearchRequested, request)
    }
  }
  func requestSearch(input: MatchSearchRequest, correlationId: String) throws {
    try bus.emit(Channels.matchSearchRequested, input, correlationId: correlationId)
  }
}
