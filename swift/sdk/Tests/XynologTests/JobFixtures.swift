import Foundation
import Testing

@testable import Xynolog

/// What the queue states of `job`, a job of `type`, in every state.
func jobMetadataFixture(
  _ job: String = "job-1", type: JobType = .mark, retryCount: Int = 0, maxRetries: Int = 1
) throws -> JobMetadata {
  JobMetadata(
    id: try JobId(job), type: type, userId: try UserId("did:web:kb.test:users:person"),
    created: "2026-11-04T00:00:00Z", revision: 1, retryCount: retryCount, maxRetries: maxRetries)
}
/// What a job says that read a PDF's text and added it.
let textAdded = AnchoredTextJobDone(
  anchoredText: .added, contentChecksum: checksum(of: Data("a PDF".utf8)))
/// The params of a job on res-1, those its caller sent `sent`.
func jobParamsFixture(_ sent: [String: JSONValue] = highlightingParams) throws -> JobParams {
  JobParams(resourceId: try ResourceId("res-1"), rest: sent)
}
func jobRunningFixture() throws -> JobRunning {
  JobRunning(
    metadata: try jobMetadataFixture(), params: try jobParamsFixture(),
    startedAt: "2026-11-04T00:00:01Z", progress: .empty(JobStoredProgressEmpty()))
}
/// `job`, complete with `result`: an empty one when it completed without one.
func jobCompleteFixture(
  _ job: String = "job-1", type: JobType = .mark,
  result: JobStoredResult = .empty(JobStoredResultEmpty())
) throws -> JobComplete {
  JobComplete(
    metadata: try jobMetadataFixture(job, type: type), params: try jobParamsFixture(),
    startedAt: "2026-11-04T00:00:01Z", completedAt: "2026-11-04T00:00:05Z", result: result)
}
func jobFailedFixture(error: String) throws -> JobFailed {
  JobFailed(
    metadata: try jobMetadataFixture(), params: try jobParamsFixture(),
    completedAt: "2026-11-04T00:00:05Z", error: error)
}
func jobCancelledFixture() throws -> JobCancelled {
  JobCancelled(
    metadata: try jobMetadataFixture(), params: try jobParamsFixture(),
    completedAt: "2026-11-04T00:00:05Z")
}
/// A status request's reply of `job`.
func jobStatusFixture(_ job: Job) throws -> [String: JSONValue] {
  try wirePayload(JobStatusResult(response: job))
}
func contextFixture() throws -> GatheredContext {
  try decoded(GatheredContext.self, ProtocolData.clientSurface(Checkout.tree).fixtures.context)
}
func jobCreatedFixture(_ job: String = "job-1") throws -> [String: JSONValue] {
  try wirePayload(JobCreatedResult(response: JobCreatedResultResponse(jobId: JobId(job))))
}
/// A highlighting job's params, as the caller sent them.
let highlightingParams: [String: JSONValue] = ["motivation": .string("highlighting")]
/// A claim's reply of `job`, a job of `type` on res-1 with the params its caller sent `params`.
func jobClaimedFixture(
  _ job: String = "job-1", type: JobType = .mark, retryCount: Int = 0, maxRetries: Int = 1,
  params: [String: JSONValue] = highlightingParams
) throws -> [String: JSONValue] {
  var claimed = try jobRunningFixture()
  claimed.metadata = try jobMetadataFixture(
    job, type: type, retryCount: retryCount, maxRetries: maxRetries)
  claimed.params = try jobParamsFixture(params)
  return try wirePayload(JobClaimedResult(response: claimed))
}
func completionFixture(_ create: JobCreateCommand, job: String = "job-1") throws
  -> JobCompleteCommand
{
  let job = try JobId(job)
  switch create {
  case .markJobCreateCommand(let command):
    return .markJobCompleteCommand(
      MarkJobCompleteCommand(resourceId: command.resourceId, jobId: job))
  case .yieldJobCreateCommand(let command):
    let resource: ResourceId
    switch command.params {
    case .generationJobParams(let generation):
      switch generation.context.focus {
      case .resource(let focus): resource = focus.resource.id
      case .annotation(let focus): resource = focus.sourceResource.id
      }
    case .anchoredTextJobParams: resource = try #require(command.resourceId)
    }
    return .yieldJobCompleteCommand(YieldJobCompleteCommand(resourceId: resource, jobId: job))
  }
}
func annotationReply(_ annotation: Annotation) throws -> [String: JSONValue] {
  try wirePayload(
    BrowseAnnotationResult(
      response: GetAnnotationResponse(annotation: annotation, resource: nil, resolvedResource: nil))
  )
}

/// Answers each request the surface's methods make, a resource's description and a clone's source as
/// `answers` states them, where it does.
func surfaceReplies(_ probe: ProbeTransport, answers: JSONValue?) {
  probe.handle { [weak probe] name, payload in
    switch name {
    case Operations.browseEntityTypesRequested.request.name:
      return try wirePayload(
        BrowseEntityTypesResult(
          response: GetEntityTypesResponse(entityTypes: ["Person"])))
    case Operations.browseTagSchemasRequested.request.name:
      return try wirePayload(
        BrowseTagSchemasResult(response: GetTagSchemasResponse(tagSchemas: [])))
    case Operations.browseResourcesRequested.request.name:
      return try wirePayload(
        BrowseResourcesResult(
          response: ListResourcesResponse(resources: [], total: 0, offset: 0, limit: 100)))
    case Operations.matchResourcesRequested.request.name:
      return try wirePayload(
        MatchResourcesResult(
          response: MatchResourcesResponse(
            resources: [], total: 0, offset: 0, limit: 100, matchKind: .lexical)))
    case Operations.browseEnginesRequested.request.name:
      return try wirePayload(
        BrowseEnginesResult(response: BrowseEnginesResultResponse(engines: [])))
    case let name where Operations.limits.contains(where: { $0.request.name == name }):
      return try wirePayload(
        InferenceLimitsResult(response: InferenceLimitsResultResponse(limits: [])))
    case Operations.browseResourceRequested.request.name:
      if let answers { return ["response": answers] }
      guard case .resource(let focus) = try contextFixture().focus else {
        throw ShapeFailure.shape("resource focus")
      }
      return try wirePayload(
        BrowseResourceResult(
          response: BrowseResourceResultResponse(resource: focus.resource, lastSequence: 1)))
    case Operations.gatherReferencedByRequested.request.name:
      return try wirePayload(
        GatherReferencedByResult(
          response: GetReferencedByResponse(referencedBy: [], total: 0, offset: 0, limit: 50)))
    case Operations.browseConversationsRequested.request.name:
      return try wirePayload(
        BrowseConversationsResult(
          response: ListConversationsResponse(conversations: [], total: 0, offset: 0, limit: 50)))
    case Operations.browseEventsRequested.request.name:
      let request = try decoded(BrowseEventsRequest.self, .object(payload))
      return try wirePayload(
        BrowseEventsResult(
          response: GetEventsResponse(
            events: [], total: 0, resourceId: request.resourceId)))
    case Operations.browseAnnotationRequested.request.name:
      let request = try decoded(BrowseAnnotationRequest.self, .object(payload))
      return try annotationReply(
        Annotation(
          id: request.annotationId, motivation: .commenting,
          target: .resourceId(request.resourceId), created: "2026-11-03T00:00:00Z"))
    case Operations.browseAnnotationHistoryRequested.request.name:
      let request = try decoded(BrowseAnnotationHistoryRequest.self, .object(payload))
      return try wirePayload(
        BrowseAnnotationHistoryResult(
          response: GetAnnotationHistoryResponse(
            events: [], total: 0, annotationId: request.annotationId, resourceId: request.resourceId
          )))
    case Operations.browseDirectoryRequested.request.name:
      let request = try decoded(BrowseDirectoryRequest.self, .object(payload))
      return try wirePayload(
        BrowseDirectoryResult(
          response: BrowseDirectoryResultResponse(
            path: request.path, entries: [])))
    case Operations.browseKbRequested.request.name:
      return try wirePayload(
        BrowseKbResult(response: KbDescription(name: "Test", domain: "kb.test")))
    case Operations.jobCreate.request.name:
      let completion = try completionFixture(decoded(JobCreateCommand.self, .object(payload)))
      probe?.deliver(
        .frame(
          ReceivedFrame(channel: Channels.jobComplete.name, payload: try wirePayload(completion))))
      return try jobCreatedFixture()
    case Operations.jobClaim.request.name:
      return try jobClaimedFixture()
    case Operations.jobStatusRequested.request.name:
      return try jobStatusFixture(.jobComplete(jobCompleteFixture()))
    case Operations.jobListRequested.request.name:
      let page = try decoded(JobListRequest.self, .object(payload))
      return try wirePayload(
        JobListResult(
          response: JobListResponse(
            jobs: [.jobRunning(jobRunningFixture())], total: 1, limit: page.limit)))
    case Operations.jobCancelRequested.request.name:
      return try wirePayload(ResponseEnvelope(response: JobCancelResult(cancelled: true)))
    case Operations.markDelete.request.name:
      let request = try decoded(MarkDeleteCommand.self, .object(payload))
      return try wirePayload(
        MarkDeleteOk(response: MarkDeleteOkResponse(annotationId: request.annotationId)))
    case Operations.markCreateRequest.request.name:
      return try wirePayload(
        ResponseEnvelope(response: MarkCreateOkResponse(annotationId: AnnotationId("ann-1"))))
    case Operations.gatherRequested.request.name:
      let request = try decoded(GatherAnnotationRequest.self, .object(payload))
      return try wirePayload(
        GatherAnnotationComplete(annotationId: request.annotationId, response: contextFixture()))
    case Operations.gatherResourceRequested.request.name:
      let request = try decoded(GatherResourceRequest.self, .object(payload))
      return try wirePayload(
        GatherResourceComplete(resourceId: request.resourceId, response: contextFixture()))
    case Operations.matchSearchRequested.request.name:
      let request = try decoded(MatchSearchRequest.self, .object(payload))
      return try wirePayload(MatchSearchResult(referenceId: request.referenceId, response: []))
    case Operations.yieldCloneResourceRequested.request.name,
      Operations.yieldCloneTokenRequested.request.name:
      guard case .resource(let focus) = try contextFixture().focus else {
        throw ShapeFailure.shape("resource focus")
      }
      if name == Operations.yieldCloneTokenRequested.request.name {
        return try wirePayload(
          ResponseEnvelope(
            response: CloneResourceWithTokenResponse(
              token: "token", expiresAt: "2030-01-01T00:00:00Z", resource: focus.resource)))
      }
      if let answers {
        return try wirePayload(
          ResponseEnvelope(response: decoded(GetResourceByTokenResponse.self, answers)))
      }
      return try wirePayload(
        ResponseEnvelope(
          response: GetResourceByTokenResponse(
            sourceResource: focus.resource, expiresAt: "2030-01-01T00:00:00Z")))
    case Operations.frameAddEntityType.request.name, Operations.frameAddTagSchema.request.name:
      return try wirePayload(FrameAddOk(response: FrameAddOkResponse(changed: true)))
    case Operations.markArchive.request.name, Operations.markUnarchive.request.name,
      Operations.markUpdateEntityTypes.request.name, Operations.markNameConversation.request.name,
      Operations.yieldAddTurn.request.name, Operations.conversationStartRun.request.name,
      Operations.conversationCallTools.request.name,
      Operations.conversationReturnTool.request.name, Operations.conversationEndRun.request.name:
      return try wirePayload(BusEmptyPayload())
    case Operations.bindUpdateBody.request.name:
      return try wirePayload(BindBodyUpdated())
    default: throw ShapeFailure.shape("Unscripted surface operation: \(name)")
    }
  }
}
