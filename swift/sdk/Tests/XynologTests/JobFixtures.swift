import Crypto
import Foundation
import Testing
import XynologProtocolData

@testable import Xynolog

/// Who asked for a fixture's job, and who holds it.
let asker = "did:web:kb.test:users:person"
let holder = "did:web:kb.test:users:worker"

/// What the queue states of `job`, a job of `type`, in every state.
func jobMetadataFixture(
  _ job: String = "job-1", type: JobType = .mark, revision: Int = 1, retryCount: Int = 0,
  maxRetries: Int = 1
) throws -> JobMetadata {
  JobMetadata(
    id: try JobId(job), type: type, userId: try UserId(asker), created: "2026-11-04T00:00:00Z",
    revision: revision, retryCount: retryCount, maxRetries: maxRetries)
}
/// The checksum a representation of `data` states: its SHA-256, in lowercase hexadecimal.
func checksum(of data: Data) -> String {
  SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
}
/// What a job says that read a PDF's text and added it.
let textAdded = AnchoredTextJobDone(
  anchoredText: .added, contentChecksum: checksum(of: Data("a PDF".utf8)))
/// The params of a job on res-1, those its caller sent `sent`.
func jobParamsFixture(_ sent: [String: JSONValue] = highlightingParams) throws -> JobParams {
  JobParams(resourceId: try ResourceId("res-1"), rest: sent)
}
/// `job`, which waits for somebody.
func jobPendingFixture(
  _ job: String = "job-1", revision: Int = 1, params: [String: JSONValue] = highlightingParams
) throws -> JobPending {
  JobPending(
    metadata: try jobMetadataFixture(job, revision: revision), params: try jobParamsFixture(params))
}
/// `job`, which somebody holds.
func jobRunningFixture(
  _ job: String = "job-1", type: JobType = .mark, revision: Int = 2, attempt: Int = 1,
  params: [String: JSONValue] = highlightingParams
) throws -> JobRunning {
  JobRunning(
    metadata: try jobMetadataFixture(job, type: type, revision: revision),
    params: try jobParamsFixture(params), attempt: JobAttempt(attempt), holder: try UserId(holder),
    startedAt: "2026-11-04T00:00:01Z", progress: .empty(JobStoredProgressEmpty()),
    heardAt: "2026-11-04T00:00:01Z")
}
/// `job`, complete with `result`, or without one.
func jobCompleteFixture(
  _ job: String = "job-1", type: JobType = .mark, revision: Int = 3, result: JobResult? = nil
) throws -> JobComplete {
  JobComplete(
    metadata: try jobMetadataFixture(job, type: type, revision: revision),
    params: try jobParamsFixture(), attempt: JobAttempt(1), holder: try UserId(holder),
    startedAt: "2026-11-04T00:00:01Z", progress: .empty(JobStoredProgressEmpty()),
    completedAt: "2026-11-04T00:00:05Z", result: result)
}
func jobFailedFixture(
  _ job: String = "job-1", revision: Int = 3, error: String, failureClass: FailureClass? = nil
) throws -> JobFailed {
  JobFailed(
    metadata: try jobMetadataFixture(job, revision: revision), params: try jobParamsFixture(),
    completedAt: "2026-11-04T00:00:05Z", error: JobError(error), failureClass: failureClass)
}
/// That somebody asked for a stop.
func stopFixture() throws -> JobStopRequested {
  JobStopRequested(by: try UserId(asker), at: "2026-11-04T00:00:04Z")
}
func jobCancelledFixture(_ job: String = "job-1", revision: Int = 3) throws -> JobCancelled {
  JobCancelled(
    metadata: try jobMetadataFixture(job, revision: revision), params: try jobParamsFixture(),
    completedAt: "2026-11-04T00:00:05Z", cancelRequested: try stopFixture())
}
/// The queue's answer to one who asks for a job: `job`, which waits for somebody.
func jobCreatedFixture(_ job: String = "job-1") throws -> [String: JSONValue] {
  try wirePayload(JobCreatedResult(response: .jobPending(jobPendingFixture(job))))
}
/// The queue's answer to a claim: `job`, a mark job.
func jobClaimedFixture(
  _ job: String = "job-1", params: [String: JSONValue] = highlightingParams
) throws -> [String: JSONValue] {
  try wirePayload(
    JobClaimedResult(response: JobClaimReply(job: jobRunningFixture(job, params: params))))
}
/// A status request's reply of `job`.
func jobStatusFixture(_ job: Job) throws -> [String: JSONValue] {
  try wirePayload(JobStatusResult(response: job))
}
func contextFixture() throws -> GatheredContext {
  try decoded(GatheredContext.self, ProtocolData.clientSurface(Checkout.tree).fixtures.context)
}
/// A highlighting job's params, as the caller sent them.
let highlightingParams: [String: JSONValue] = ["motivation": .string("highlighting")]
/// An announcement of `job` as the queue has it.
func announcementFixture(_ job: Job) throws -> Carried {
  .frame(
    ReceivedFrame(
      channel: Channels.jobAnnounce.name,
      payload: try wirePayload(JobAnnouncement(jobId: job.metadata.id, job: job))))
}
/// What a transport delivers in place of an announcement it could not read: one whose payload is no
/// object.
let refusedAnnouncement = Carried.refused(
  FrameRefusal(
    channel: Channels.jobAnnounce.name, member: "payload", reason: .malformed,
    payload: .string("job-8")))
func annotationReply(_ annotation: Annotation) throws -> [String: JSONValue] {
  try wirePayload(
    BrowseAnnotationResult(
      response: GetAnnotationResponse(annotation: annotation, resource: nil, resolvedResource: nil))
  )
}

/// Answers each request the surface's methods make, a resource's description and a clone's source as
/// `answers` states them, where it does.
func surfaceReplies(_ probe: ProbeTransport, answers: JSONValue?) {
  // The queue's answer to an end, whichever end it is.
  @Sendable func settled() throws -> JobReply {
    JobReply(accepted: true, job: .jobComplete(try jobCompleteFixture()))
  }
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
      probe?.deliver(try announcementFixture(.jobComplete(jobCompleteFixture())))
      return try jobCreatedFixture()
    case Operations.jobRegisterWorkers.request.name:
      return try wirePayload(
        JobRegisterWorkersResult(response: JobRegisterWorkersResultResponse(held: [])))
    case Operations.jobClaim.request.name:
      return try jobClaimedFixture()
    case Operations.jobSettle.request.name:
      return try wirePayload(JobSettleResult(response: settled()))
    case Operations.jobTake.request.name:
      return try wirePayload(
        JobTakeResult(
          response: JobTakeReply(accepted: true, job: .jobRunning(jobRunningFixture()))))
    case Operations.jobWorkersRequested.request.name:
      return try wirePayload(
        JobWorkersResult(response: JobWorkersResultResponse(accounts: [])))
    case Operations.browseProfilesRequested.request.name:
      return try wirePayload(
        BrowseProfilesResult(response: BrowseProfilesResultResponse(profiles: [])))
    case Operations.jobStatusRequested.request.name:
      return try jobStatusFixture(.jobComplete(jobCompleteFixture()))
    case Operations.jobListRequested.request.name:
      let page = try decoded(JobListRequest.self, .object(payload))
      return try wirePayload(
        JobListResult(
          response: JobListResponse(
            jobs: [.jobRunning(jobRunningFixture())], total: 1, limit: page.limit)))
    case Operations.jobCancelRequested.request.name:
      return try wirePayload(JobCancelResult(response: settled()))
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
