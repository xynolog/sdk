import Foundation
import Synchronization
import Testing

@testable import Xynolog
@testable import XynologTesting

// A worker's claims, told of an announcement its transport refused: it is still one received, so
// it is stamped as heard, and, since no filter can be compared with what cannot be read, it wakes
// the worker as a matching one would.

private func accepted() throws -> [JobFilter] {
  try decoded(
    [JobFilter].self,
    .array([
      .object(["jobType": .string("mark"), "params": .object(["motivation": .string("tagging")])])
    ]))
}

/// An announcement of `job` the transport refused, its payload being no object.
private func refusedAnnouncement(_ job: String) -> Carried {
  .refused(
    FrameRefusal(
      channel: Channels.jobQueued.name, member: "payload", reason: .malformed,
      payload: .string(job)))
}

private func claimsAsked(_ probe: ProbeTransport) -> Int {
  probe.calls.filter { $0.name == Operations.jobClaim.request.name }.count
}

private func nonePending() -> BusRequestError {
  BusRequestError(.busNonePending, "No pending job matches")
}

/// Until `holds` holds.
private func until(_ holds: @escaping @Sendable () async -> Bool) async throws {
  try await withinTestDeadline {
    while !(await holds()) { try await Task.sleep(for: .milliseconds(5)) }
  }
}

/// How many times it has been asked, this time among them.
private final class Answers: Sendable {
  private let count = Mutex(0)
  func next() -> Int {
    count.withLock {
      $0 += 1
      return $0
    }
  }
}

// WORKER-CONTRACT R3 and T1: a claimed job whose params are not its job type's is failed at once,
// in the trace its claim's reply arrived in, and the worker claims again; the job it holds next
// states the trace its own reply arrived in.
@Test func aJobWhoseParamsAreNotItsJobTypesIsFailedInTheTraceItsReplyArrivedIn() async throws {
  let probe = ProbeTransport(channels: jobClaimChannels)
  let answers = Answers()
  let replyTrace = TraceCarrier(
    traceparent: "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01")
  probe.answerIn(replyTrace)
  probe.handle { _, _ in
    if answers.next() == 1 {
      return try jobClaimedFixture(
        "job-1", params: ["motivation": .string("highlighting"), "density": .string("many")])
    }
    return try jobClaimedFixture("job-2")
  }
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let accepts = try decoded(
    [JobFilter].self,
    .array([
      .object([
        "jobType": .string("mark"), "params": .object(["motivation": .string("highlighting")]),
      ])
    ]))
  let claims = client.job.claim(ClaimOptions(accepts: accepts))
  let reading = Task {
    var jobs = claims.makeAsyncIterator()
    return await jobs.next()
  }
  let held = try #require(try await withinTestDeadline { await reading.value })
  #expect(held.jobId.value == "job-2")
  #expect(held.trace == replyTrace, "the held job states the trace its reply arrived in")
  let failed = probe.traces.filter { $0.channel == Channels.jobFail.name }
  #expect(failed.count == 1, "\(failed)")
  #expect(
    failed.first?.trace?.traceparent.split(separator: "-")[1] == "0af7651916cd43dd8448eb211c80319c",
    "the failure continues the trace its reply arrived in")
  await claims.stop()
}

/// The trace a held job's claim's reply arrived in, so the job's.
private let jobsTrace = TraceCarrier(
  traceparent: "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01")
/// A span the worker began for the job: of the job's trace, and not its carrier's span.
private let workersSpanForTheJob = TraceCarrier(
  traceparent: "00-0af7651916cd43dd8448eb211c80319c-00f067aa0ba902b7-01")
/// A span of the worker's code serving something else, in another trace.
private let workersSpanElsewhere = TraceCarrier(
  traceparent: "00-4bf92f3577b34da6a3ce929d0e0e4736-53995c3f42cd8ad8-01")

/// A highlight of the whole of `resource`.
private func highlight(_ id: String, of resource: ResourceId) throws -> Annotation {
  Annotation(
    id: try AnnotationId(id), motivation: .highlighting, target: .resourceId(resource),
    created: "2026-11-04T00:00:00Z")
}

/// The record's answer that it holds a batch of ann-1.
private func acknowledgement() throws -> [String: JSONValue] {
  try wirePayload(
    MarkCommitOk(
      response: MarkCommitOkResponse(persisted: 1, annotationIds: [AnnotationId("ann-1")])))
}

/// A gateway's stream to a worker that annotates: it answers each claim with the next of
/// `claimed`, then with nothing pending, and leaves the first sending of each commit unanswered, so
/// that every commit is sent twice.
private func answeringSecondSendings(_ claimed: [[String: JSONValue]]) -> ProbeTransport {
  let probe = ProbeTransport(channels: jobClaimChannels + jobCommitChannels)
  let answers = Answers()
  let commits = Answers()
  probe.handle { name, _ in
    switch name {
    case Operations.jobClaim.request.name:
      let answer = answers.next()
      guard answer <= claimed.count else { throw nonePending() }
      return claimed[answer - 1]
    case Operations.markCommit.request.name:
      guard commits.next().isMultiple(of: 2) else {
        throw BusRequestError(.busTimeout, "nobody answered mark:commit")
      }
      return try acknowledgement()
    default:
      throw ShapeFailure.shape("Unscripted request: \(name)")
    }
  }
  return probe
}

/// What the one job a worker holds, claimed in `jobsTrace`, sends with its code in `sentFrom`'s
/// span, or in none: its start, a progress, a checkpoint and its completion, then a commit, sent
/// twice, each by its channel and the trace it was sent in.
private func sentByAHeldJob(from sentFrom: TraceCarrier?) async throws -> [SentTrace] {
  let probe = answeringSecondSendings([try jobClaimedFixture()])
  probe.answerIn(jobsTrace)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let claims = client.job.claim(ClaimOptions(accepts: try accepted()))
  let reading = Task {
    var jobs = claims.makeAsyncIterator()
    return await jobs.next()
  }
  let held = try #require(try await withinTestDeadline { await reading.value } as? any HeldMarkJob)
  #expect(held.trace == jobsTrace)
  let annotation = try highlight("ann-1", of: held.resourceId)
  try await continuing(sentFrom) {
    try await held.start()
    try await held.progress(JobProgress(percentage: 50))
    try await held.checkpoint(JobCheckpoint(completedUnits: ["unit-1"]))
    try await held.commit(resourceId: held.resourceId, annotations: [annotation])
    try await held.complete(.markJobDone(MarkJobDone(found: 1, persisted: 1)))
  }
  await claims.stop()
  return probe.traces
    + probe.requestTraces.filter { $0.channel != Operations.jobClaim.request.name }
}

/// Each message a held job sends, `sentByAHeldJob`'s, each sending of its commit among them.
private let heldJobsMessages = [
  Channels.jobStart.name, Channels.jobReportProgress.name, Channels.jobCheckpoint.name,
  Channels.jobComplete.name, Operations.markCommit.request.name,
  Operations.markCommit.request.name,
]

// WORKER-CONTRACT T1: every message a held job sends is in its trace. Code in a span of the job's
// own trace keeps that span: each lifecycle message and each sending of a commit is sent as its
// child, so the transport's `bus.emit` span for it is that span's.
@Test func aHeldJobSendsEachMessageAsAChildOfASpanOfItsOwnTraceItsCodeIsIn() async throws {
  #expect(workersSpanForTheJob.traceparent != jobsTrace.traceparent)
  let sent = try await sentByAHeldJob(from: workersSpanForTheJob)
  #expect(sent.map(\.channel) == heldJobsMessages, "\(sent)")
  for message in sent {
    #expect(message.trace == workersSpanForTheJob, "\(message.channel)")
  }
}

// WORKER-CONTRACT T1: code in a span of another trace, or in none, sends each of a held job's
// messages in the job's trace, as a child of the trace its claim's reply arrived in.
@Test(arguments: [workersSpanElsewhere, nil])
func aHeldJobSendsEachMessageInItsOwnTraceFromCodeInAnotherOrNone(_ sentFrom: TraceCarrier?)
  async throws
{
  let sent = try await sentByAHeldJob(from: sentFrom)
  #expect(sent.map(\.channel) == heldJobsMessages, "\(sent)")
  for message in sent {
    #expect(message.trace == jobsTrace, "\(message.channel)")
  }
}

@Test func aRefusedAnnouncementIsHeardAndClaimsAsAMatchingOneDoes() async throws {
  let probe = ProbeTransport(channels: jobClaimChannels)
  let answers = Answers()
  probe.handle { name, _ in
    #expect(name == Operations.jobClaim.request.name)
    if answers.next() == 1 { throw nonePending() }
    return try jobClaimedFixture("job-8")
  }
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let claims = client.job.claim(ClaimOptions(accepts: try accepted()))
  let reading = Task {
    var jobs = claims.makeAsyncIterator()
    return await jobs.next()?.jobId
  }
  try await until { claimsAsked(probe) == 1 }
  #expect(await claims.vitals.lastQueuedEventAt == nil)
  probe.deliver(refusedAnnouncement("job-8"))
  #expect(try await withinTestDeadline { await reading.value }?.value == "job-8")
  #expect(claimsAsked(probe) == 2)
  #expect(await claims.vitals.lastQueuedEventAt != nil)
  await claims.stop()
}

@Test func aHeldJobsHealthIsWhatItsEngineSaysToAWorkersHealthEndpoint() async throws {
  let probe = ProbeTransport(channels: jobClaimChannels)
  probe.handle { _, _ in try jobClaimedFixture("job-8") }
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let claims = client.job.claim(ClaimOptions(accepts: try accepted()))
  let reading = Task {
    var jobs = claims.makeAsyncIterator()
    return await jobs.next()
  }
  let held = try #require(try await withinTestDeadline { await reading.value })
  let engine = Engine(provider: .ollama, model: "model")
  let health = await claims.health(of: engine)
  let read = try JSONDecoder().decode(WorkerEngineHealth.self, from: JSONEncoder().encode(health))
  #expect(read == health)
  #expect(health.engine == engine)
  #expect(health.jobs == (try accepted()))
  #expect(health.activeJob?.jobId == held.jobId)
  #expect(health.activeJob?.type == held.jobType)
  let claimedAt = try #require(health.lastClaimAt)
  #expect(try Date.ISO8601FormatStyle(includingFractionalSeconds: true).parse(claimedAt) <= Date())
  #expect(health.lastFinishedAt == nil)
  #expect(health.jobsCompleted == 0)
  await claims.stop()
}

// Claims' health copies the vitals into the health member by member. Every member of the vitals,
// each set to a value of its own, arrives in the health; the vitals are held to have every member
// set, so they grow with the type.
@Test func aWorkersHealthCarriesEveryMemberOfItsVitals() throws {
  let vitals = WorkerVitals(
    lastQueuedEventAt: "2026-11-25T00:00:01.000Z", lastClaimAt: "2026-11-25T00:00:02.000Z",
    lastFinishedAt: "2026-11-25T00:00:03.000Z", lastActivityAt: "2026-11-25T00:00:04.000Z",
    activeJob: WorkerActiveJob(
      jobId: try JobId("job-1"), type: .mark, since: "2026-11-25T00:00:05.000Z"),
    jobsCompleted: 6)
  let members = Mirror(reflecting: vitals).children
  for member in members {
    let value = Mirror(reflecting: member.value)
    #expect(
      value.displayStyle != .optional || !value.children.isEmpty, "\(member.label ?? "") is set")
  }
  let said = try wirePayload(vitals)
  #expect(said.count == members.count)
  let health = try wirePayload(
    Claims.health(vitals, of: Engine(provider: .ollama, model: "model"), jobs: []))
  for (name, value) in said { #expect(health[name] == value, "\(name) arrives") }
  // An engine that reads files for their text has no model.
  #expect(try wirePayload(Claims.health(vitals, of: nil, jobs: []))["engine"] == nil)
}

@Test func aRefusedAnnouncementWhileAClaimIsInFlightEarnsOneMoreClaim() async throws {
  let probe = ProbeTransport(channels: jobClaimChannels)
  let answers = Answers()
  let answer = Watched(false)
  probe.handle { _, _ in
    if answers.next() == 1 {
      for await given in answer where given { break }
    }
    throw nonePending()
  }
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let claims = client.job.claim(ClaimOptions(accepts: try accepted()))
  let reading = Task {
    var jobs = claims.makeAsyncIterator()
    _ = await jobs.next()
  }
  try await until { claimsAsked(probe) == 1 }
  probe.deliver(refusedAnnouncement("job-9"))
  try await until { await claims.vitals.lastQueuedEventAt != nil }
  #expect(claimsAsked(probe) == 1, "one claim is in flight at a time")
  answer.set(true)
  try await until { claimsAsked(probe) == 2 }
  reading.cancel()
  await claims.stop()
}

@Test func aRefusedAnnouncementWhileAJobIsHeldIsHeardAndIgnored() async throws {
  let probe = ProbeTransport(channels: jobClaimChannels)
  let answers = Answers()
  probe.handle { _, _ in
    if answers.next() == 1 { return try jobClaimedFixture("job-1") }
    throw nonePending()
  }
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let claims = client.job.claim(ClaimOptions(accepts: try accepted()))
  var jobs = claims.makeAsyncIterator()
  let job = try #require(await jobs.next())
  probe.deliver(refusedAnnouncement("job-8"))
  try await until { await claims.vitals.lastQueuedEventAt != nil }
  #expect(claimsAsked(probe) == 1)
  try await job.fail("done", failure: nil)
  try await until { claimsAsked(probe) == 2 }
  await claims.stop()
  #expect(claimsAsked(probe) == 2, "the settle claims, and nothing was owed")
}

// ── What a claimed job's params are read as ─────────────────────────────

/// A yield job's params, as the caller sent them: what it makes, and from `context`.
private func generation(_ context: JSONValue) -> [String: JSONValue] {
  [
    "yields": .string("resource"), "title": .string("A summary"),
    "storageUri": .string("file://summary.md"), "context": context,
  ]
}

/// The surface's context, focused on its resource's annotation `id` instead.
private func focusedOnAnnotation(_ id: String) throws -> JSONValue {
  var context = try contextFixture()
  guard case .resource(let focus) = context.focus else {
    throw ShapeFailure.shape("resource focus")
  }
  context.focus = .annotation(
    GatheredContextFocusAnnotation(
      annotation: Annotation(
        id: try AnnotationId(id), motivation: .commenting, target: .resourceId(focus.resource.id),
        created: "2026-11-03T00:00:00Z"),
      sourceResource: focus.resource))
  return .object(try wirePayload(context))
}

/// Claims over `probe` that answer each claim with the next of `replies`, then with nothing
/// pending.
private func claimsAnswering(
  _ replies: [[String: JSONValue]], over probe: ProbeTransport, client: XynologClient
) throws -> Claims {
  let answers = Answers()
  probe.handle { _, _ in
    let answer = answers.next()
    guard answer <= replies.count else { throw nonePending() }
    return replies[answer - 1]
  }
  return client.job.claim(ClaimOptions(accepts: try accepted()))
}

@Test func aYieldJobFocusedOnAnAnnotationIsAnchoredToItAndOneOnAResourceToNone() async throws {
  let probe = ProbeTransport(channels: jobClaimChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let claims = try claimsAnswering(
    [
      try jobClaimedFixture(
        "job-1", type: .yield, params: generation(focusedOnAnnotation("ann-7"))),
      try jobClaimedFixture(
        "job-2", type: .yield, params: generation(.object(wirePayload(contextFixture())))),
    ], over: probe, client: client)
  var jobs = claims.makeAsyncIterator()
  let anchored = try #require(await jobs.next())
  #expect(anchored.annotationId?.value == "ann-7")
  try await anchored.fail("done", failure: nil)
  let unanchored = try #require(await jobs.next())
  #expect(unanchored.jobId.value == "job-2")
  #expect(unanchored.annotationId == nil)
  await claims.stop()
}

/// A job that reads a file for its text is a `yield` job too: its description is that kind's params, no
/// annotation anchors it, and its start says what it yields, as a generation's does and a `mark` job's
/// does not. No message after the start says it.
@Test func aJobForATextIsHeldAsItsParamsAndItsStartSaysWhatItYields() async throws {
  let probe = ProbeTransport(channels: jobClaimChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let params = AnchoredTextJobParams(
    mediaType: .applicationPdf, replaces: checksum(of: Data("its text".utf8)))
  let claims = try claimsAnswering(
    [
      try jobClaimedFixture("job-1", type: .yield, params: wirePayload(params)),
      try jobClaimedFixture(
        "job-2", type: .yield, params: generation(.object(wirePayload(contextFixture())))),
      try jobClaimedFixture("job-3"),
    ], over: probe, client: client)
  var jobs = claims.makeAsyncIterator()
  let reading = try #require(await jobs.next() as? any HeldYieldJob)
  #expect(reading.description == .anchoredTextJobParams(params))
  #expect(reading.annotationId == nil)
  try await reading.start()
  try await reading.progress(JobProgress(percentage: 50))
  try await reading.complete(.anchoredTextJobDone(textAdded))
  for _ in ["job-2", "job-3"] {
    let job = try #require(await jobs.next())
    try await job.start()
    try await job.fail("done", failure: nil)
  }
  await claims.stop()

  let said = probe.calls.filter { $0.via == "emit" }
  #expect(
    said.filter { $0.name == Channels.jobStart.name }.map { $0.payload["yields"] }
      == [.string("anchored-text"), .string("resource"), nil])
  #expect(
    said.allSatisfy { $0.name == Channels.jobStart.name || $0.payload["yields"] == nil })
  let completed = try #require(said.first { $0.name == Channels.jobComplete.name })
  #expect(try completed.payload["result"] == .object(wirePayload(textAdded)))
}

// WORKER-CONTRACT L9: each of a held job's four calls says the instrument it was given, an empty
// one too, and nothing when it was given none, whatever the call before it was given. Each sending
// of a commit says the commit's. What else the job says carries none.
@Test func eachCallOfAHeldJobSaysItsOwnInstrumentAndNoneIsKeptForTheNext() async throws {
  func used(_ name: String) -> [Instrument] { [Instrument(name: name)] }
  let summary = generation(.object(try wirePayload(contextFixture())))
  let probe = answeringSecondSendings([
    try jobClaimedFixture("job-1"), try jobClaimedFixture("job-2", type: .yield, params: summary),
    try jobClaimedFixture("job-3"), try jobClaimedFixture("job-4"),
  ])
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let claims = client.job.claim(ClaimOptions(accepts: try accepted()))
  var jobs = claims.makeAsyncIterator()

  let marking = try #require(await jobs.next() as? any HeldMarkJob)
  let annotation = try highlight("ann-1", of: marking.resourceId)
  let marked = MarkJobResult.markJobDone(MarkJobDone(found: 1, persisted: 1))
  try await marking.start(instrument: used("to start"))
  try await marking.progress(JobProgress(percentage: 50))
  try await marking.checkpoint(JobCheckpoint(completedUnits: ["unit-1"]))
  try await marking.commit(
    resourceId: marking.resourceId, annotations: [annotation], instrument: used("to commit"))
  try await marking.commit(resourceId: marking.resourceId, annotations: [annotation])
  try await marking.complete(marked, instrument: used("to mark"))

  let generating = try #require(await jobs.next() as? any HeldYieldJob)
  let generated = YieldJobResult.yieldJobDone(
    YieldJobDone(
      resourceId: try ResourceId("res-2"), resourceName: "A summary", truncated: false,
      citations: 0, citationsDropped: 0))
  try await generating.start(instrument: [])
  try await generating.complete(generated, instrument: used("to generate"))

  let failing = try #require(await jobs.next())
  try await failing.start()
  try await failing.fail("the model timed out", failure: nil, instrument: used("to fail"))

  let unsaid = try #require(await jobs.next() as? any HeldMarkJob)
  try await unsaid.start(instrument: used("to start"))
  try await unsaid.complete(marked)
  await claims.stop()

  let expected: [(message: String, instrument: [Instrument]?)] = [
    (Channels.jobStart.name, used("to start")),
    (Channels.jobReportProgress.name, nil),
    (Channels.jobCheckpoint.name, nil),
    (Operations.markCommit.request.name, used("to commit")),
    (Operations.markCommit.request.name, used("to commit")),
    (Operations.markCommit.request.name, nil),
    (Operations.markCommit.request.name, nil),
    (Channels.jobComplete.name, used("to mark")),
    (Channels.jobStart.name, []),
    (Channels.jobComplete.name, used("to generate")),
    (Channels.jobStart.name, nil),
    (Channels.jobFail.name, used("to fail")),
    (Channels.jobStart.name, used("to start")),
    (Channels.jobComplete.name, nil),
  ]
  let said = probe.calls.filter { $0.name != Operations.jobClaim.request.name }
  #expect(said.map(\.name) == expected.map { $0.message })
  #expect(
    try said.map { try $0.payload["instrument"].map { try decoded([Instrument].self, $0) } }
      == expected.map { $0.instrument })
}

// WORKER-CONTRACT L8 and L9: the failure a stopping worker sends of the job it holds is the SDK's
// own word, so it carries no instrument, though the worker gave the job's start one.
@Test func aStoppingWorkersFailureOfTheJobItHoldsCarriesNoInstrument() async throws {
  let probe = ProbeTransport(channels: jobClaimChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let claims = try claimsAnswering([try jobClaimedFixture()], over: probe, client: client)
  var jobs = claims.makeAsyncIterator()
  let job = try #require(await jobs.next())
  try await job.start(instrument: [Instrument(name: "gemma3:27b")])
  await claims.stop()
  #expect(
    probe.calls.filter { $0.name == Channels.jobFail.name } == [
      Call(
        via: "emit", name: Channels.jobFail.name,
        payload: [
          "resourceId": .string("res-1"), "jobId": .string("job-1"), "jobType": .string("mark"),
          "attempt": .number(1), "error": .string("The worker stopped while it held the job"),
          "willRetry": .bool(true),
        ])
    ])
}

@Test func aJobWhoseParamsAreNotItsJobTypesIsFailedAtOnceAndNeverHandedOut() async throws {
  var untitled = generation(.object(try wirePayload(contextFixture())))
  untitled.removeValue(forKey: "title")
  // A null where the context allows none is a fault, not an absence.
  guard case .object(var unsituated) = try focusedOnAnnotation("ann-7") else {
    throw ShapeFailure.shape("a context object")
  }
  unsituated["semanticContext"] = .null
  let probe = ProbeTransport(channels: jobClaimChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let claims = try claimsAnswering(
    [
      try jobClaimedFixture("job-1", type: .yield, maxRetries: 3, params: untitled),
      try jobClaimedFixture(
        "job-2", type: .mark, retryCount: 1, maxRetries: 3,
        params: ["motivation": .string("highlighting"), "density": .string("many")]),
      try jobClaimedFixture("job-3", type: .yield, params: generation(.object(unsituated))),
      try jobClaimedFixture("job-4"),
    ], over: probe, client: client)
  let refusals = claims.refused()
  var jobs = claims.makeAsyncIterator()
  let job = try #require(await jobs.next())
  #expect(job.jobId.value == "job-4")
  #expect(claimsAsked(probe) == 4, "it goes on claiming after each")
  func failed(_ job: String, _ type: String, attempt: Double, _ error: String) -> Call {
    Call(
      via: "emit", name: Channels.jobFail.name,
      payload: [
        "resourceId": .string("res-1"), "jobId": .string(job), "jobType": .string(type),
        "attempt": .number(attempt), "error": .string(error),
        "failureClass": .string("deterministic"), "willRetry": .bool(false),
      ])
  }
  #expect(
    probe.calls.filter { $0.via == "emit" } == [
      failed(
        "job-1", "yield", attempt: 1,
        "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`"),
      failed(
        "job-2", "mark", attempt: 2,
        "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed"),
      failed(
        "job-3", "yield", attempt: 1,
        "the params of a `yield` job are not `YieldJobParams`'s: its `context.semanticContext` is malformed"
      ),
    ], "no job:start for any")
  await claims.stop()
  #expect(try await everyRefusal(refusals) == [], "none is a refusal")
}

// WORKER-CONTRACT C9, as worker/cases/malformed-reply.json has it: a reply to a claim that names
// no job is refused where it arrives, held to the table as every reply is, never held as a job,
// and the worker goes on claiming.
@Test func aClaimReplyThatNamesNoJobIsRefusedByItsFirstFaultAndTheWorkerGoesOnClaiming()
  async throws
{
  let probe = ProbeTransport(channels: jobClaimChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let unnamed: [String: JSONValue] = [
    "response": .object([
      "status": .string("running"), "params": .object(["resourceId": .string("res-1")]),
    ])
  ]
  let fault = try #require(faultOf("JobClaimedResult", .object(unnamed)))
  let claims = try claimsAnswering(
    [unnamed, try jobClaimedFixture("job-2")], over: probe, client: client)
  let refusals = claims.refused()
  let reading = Task {
    var jobs = claims.makeAsyncIterator()
    return await jobs.next()?.jobId
  }
  try await until { claimsAsked(probe) == 1 }
  // The next announcement wakes it, as malformed-reply.json's job:queued does.
  probe.deliver(refusedAnnouncement("job-2"))
  #expect(try await withinTestDeadline { await reading.value }?.value == "job-2")
  #expect(claimsAsked(probe) == 2, "the worker goes on claiming")
  #expect(
    probe.calls.filter { $0.via == "emit" } == [],
    "the reply is never held, so nothing is said of it")
  await claims.stop()
  #expect(
    try await everyRefusal(refusals) == [
      "a payload on job:claimed is not that channel's: \(fault.said)"
    ])
}

// ── A held job commits for itself ───────────────────────────────────────
//
// WORKER-CONTRACT § Committing annotations (A1, A4 and A5), and L10. Each worker here keeps its
// waits on a clock that only its test moves, so a commit that waited where its test does not say so
// would never end.

/// How long one sending of a commit waits for its answer. The commit has twice this.
private let commitTimeoutMs = 100
/// How long after a failure a commit is sent again, where it did not fail by waiting.
private let commitAgainMs = 60

/// What one sending of a commit is answered with.
private enum CommitAnswer: Sendable {
  case acknowledged
  /// A `mark:commit-ok` that is not that channel's.
  case unreadable
  case failure(any Error)
  case nothing
}

/// What ends a held job.
enum JobEnding: CaseIterable {
  case complete, fail, cancel, stop
}

/// A worker that holds job-1.
private struct CommittingWorker: Sendable {
  let probe: ProbeTransport
  let client: XynologClient
  let claims: Claims
  let job: any HeldMarkJob
  let clock: TestClock

  /// How many times a commit was sent.
  var sendings: Int { probe.calls.filter { $0.name == Operations.markCommit.request.name }.count }
  /// The channel of each message the job sent, its commits aside.
  var said: [String] { probe.calls.filter { $0.via == "emit" }.map(\.name) }

  /// A commit of ann-1, under way while the test moves the clock.
  func commit() -> Task<Void, any Error> {
    Task {
      try await job.commit(
        resourceId: job.resourceId, annotations: [highlight("ann-1", of: job.resourceId)])
    }
  }

  /// Ends the job by `ending`. The channel that says so.
  func end(by ending: JobEnding) async throws -> String {
    switch ending {
    case .complete:
      try await job.complete(.markJobDone(MarkJobDone(found: 1, persisted: 1)))
      return Channels.jobComplete.name
    case .fail:
      try await job.fail("the model timed out", failure: nil)
      return Channels.jobFail.name
    case .cancel:
      try await job.cancel(nil)
      return Channels.jobCancel.name
    case .stop:
      await claims.stop()
      return Channels.jobFail.name
    }
  }
}

/// The claims of a worker over `transport`, and the job they are answered with first.
private func holdingAJob(over transport: any Transport, againMs: Int, on clock: TestClock)
  async throws -> (client: XynologClient, claims: Claims, job: any HeldMarkJob)
{
  let client = try await XynologClient(transport: transport, timing: ClientTiming(), clock: clock)
  let claims = client.job.claim(
    ClaimOptions(
      accepts: try accepted(), markCommitTimeoutMs: commitTimeoutMs, markCommitAgainMs: againMs))
  var jobs = claims.makeAsyncIterator()
  let job = try #require(await jobs.next() as? any HeldMarkJob)
  return (client, claims, job)
}

/// A worker that holds job-1, and whose commit is answered with `answers`, one for each sending.
private func committingWorker(answering answers: [CommitAnswer], againMs: Int = commitAgainMs)
  async throws -> CommittingWorker
{
  let probe = ProbeTransport(channels: jobClaimChannels + jobCommitChannels)
  let claimed = Answers()
  let commits = Answers()
  probe.handle { name, _ in
    switch name {
    case Operations.jobClaim.request.name:
      if claimed.next() > 1 { throw nonePending() }
      return try jobClaimedFixture()
    case Operations.markCommit.request.name:
      let commit = commits.next()
      guard commit <= answers.count else {
        throw ShapeFailure.shape("The commit was sent \(commit) times")
      }
      switch answers[commit - 1] {
      case .acknowledged: return try acknowledgement()
      case .unreadable: return ["response": .object([:])]
      case .failure(let error): throw error
      case .nothing:
        try await Task.sleep(for: .seconds(3600))
        throw ShapeFailure.shape("A sending nobody answers was never given up")
      }
    default:
      throw ShapeFailure.shape("Unscripted request: \(name)")
    }
  }
  let clock = TestClock()
  let (client, claims, job) = try await holdingAJob(over: probe, againMs: againMs, on: clock)
  return CommittingWorker(probe: probe, client: client, claims: claims, job: job, clock: clock)
}

/// The instant `ms` after a test's clock began, which is when its commit is called.
private func at(_ ms: Int) -> TestClock.Instant { TestClock.Instant(offset: .milliseconds(ms)) }

/// Moves `clock` to `ms`, once something waits until then.
private func reach(_ ms: Int, on clock: TestClock) async throws {
  try await sleeping(clock, until: at(ms))
  clock.advance(by: clock.now.duration(to: at(ms)))
}

/// What `commit` fails with, or nil once it is established. One that hangs is abandoned.
private func failure(of commit: Task<Void, any Error>) async throws -> (any Error)? {
  let result = try await withinTestDeadline {
    await withTaskCancellationHandler {
      await commit.result
    } onCancel: {
      commit.cancel()
    }
  }
  switch result {
  case .success: return nil
  case .failure(let error): return error
  }
}

/// What the gateway says while nobody who records annotations is connected.
private func nobodyConnected() -> BusRequestError {
  BusRequestError(.busPeerUnavailable, "nobody answers mark:commit")
}

/// A commit that waits, until `end`: for the answer to its first sending, or, `betweenTwo`, to be
/// sent again after the first failed.
private func waitingCommit(betweenTwo: Bool)
  async throws -> (worker: CommittingWorker, commit: Task<Void, any Error>, end: TestClock.Instant)
{
  let worker = try await committingWorker(
    answering: [betweenTwo ? .failure(nobodyConnected()) : .nothing])
  let commit = worker.commit()
  let end = at(betweenTwo ? commitAgainMs : commitTimeoutMs)
  try await sleeping(worker.clock, until: end)
  try await until { worker.sendings == 1 }
  return (worker, commit, end)
}

@Test func theChannelsAWorkersStreamNamesForItsCommitsAreACommitsReplies() {
  #expect(jobCommitChannels == ["mark:commit-ok", "mark:commit-failed"])
  #expect(jobCommitChannels == replyChannelsFor([Operations.markCommit.request.name]))
}

@Test func aCommitCitesTheJobAndIsEstablishedWhenTheRecordAcknowledgesItAndNotBefore()
  async throws
{
  let worker = try await committingWorker(answering: [])
  defer { worker.client.dispose() }
  let answer = Watched(false)
  worker.probe.handle { _, _ in
    for await given in answer where given { break }
    return try acknowledgement()
  }
  // A job commits on more than one resource: here, on one that is not its own.
  let elsewhere = try ResourceId("res-new")
  let batch = [try highlight("ann-1", of: elsewhere), try highlight("ann-2", of: elsewhere)]
  let established = Watched(false)
  let commit = Task {
    try await worker.job.commit(resourceId: elsewhere, annotations: batch)
    established.set(true)
  }
  try await until { worker.sendings == 1 }
  #expect(!established.value)
  answer.set(true)
  #expect(try await failure(of: commit) == nil)
  let annotations = try batch.map { JSONValue.object(try wirePayload($0)) }
  #expect(
    worker.probe.calls.last
      == Call(
        via: "request", name: Operations.markCommit.request.name,
        payload: [
          "jobId": .string("job-1"), "resourceId": .string("res-new"),
          "annotations": .array(annotations),
        ]))
  #expect(worker.said == [], "a commit is no lifecycle message")
  // The start is still the job's first.
  try await worker.job.start()
}

@Test func aBatchOfNoAnnotationsIsNoCommit() async throws {
  let worker = try await committingWorker(answering: [])
  defer { worker.client.dispose() }
  try await worker.job.commit(resourceId: worker.job.resourceId, annotations: [])
  #expect(worker.sendings == 0)
}

@Test func aSettledJobCommitsNothing() async throws {
  let worker = try await committingWorker(answering: [])
  defer { worker.client.dispose() }
  try await worker.job.fail("done", failure: nil)
  let failed = try await failure(of: worker.commit()) as? BusRequestError
  #expect(failed?.reason == .busRejected)
  #expect(worker.sendings == 0)
}

@Test func aCommitTheRecordRefusesFailsAtOnceWithTheRecordsReasonAndIsNotSentAgain() async throws {
  let failures = Operations.markCommit.failure
  let refusal = projectFailure(
    ["message": .string("the record could not append")], on: failures.name)
  let worker = try await committingWorker(answering: [.failure(refusal)])
  defer { worker.client.dispose() }
  let failed = try await failure(of: worker.commit()) as? BusRequestError
  #expect(failed?.reason == .busRejected)
  #expect(failed?.description == "the record could not append")
  #expect(worker.sendings == 1)
}

@Test func aCommitNobodyAnswersIsSentAgainAtOnceAsARequestOfItsOwn() async throws {
  let clock = TestClock()
  // The first request is the claim.
  let transport = ScriptedTransport(
    channels: jobClaimChannels + jobCommitChannels, schedule: [.deliver, .dropReply], clock: clock
  ) { operation, _ in
    try operation == Operations.jobClaim.request.name ? jobClaimedFixture() : acknowledgement()
  }
  let (client, claims, job) = try await holdingAJob(
    over: transport, againMs: commitAgainMs, on: clock)
  defer { client.dispose() }
  let annotation = try highlight("ann-1", of: job.resourceId)
  let commit = Task {
    try await job.commit(resourceId: job.resourceId, annotations: [annotation])
  }
  // Its wait may begin before it is sent.
  try await until {
    transport.requestLog.contains { $0.channel == Operations.markCommit.request.name }
  }
  try await reach(commitTimeoutMs, on: clock)
  #expect(try await failure(of: commit) == nil)
  let sent = transport.requestLog.filter { $0.channel == Operations.markCommit.request.name }
  #expect(sent.map(\.action) == [.dropReply, .deliver])
  #expect(Set(sent.map(\.payload)).count == 1, "the same batch")
  #expect(Set(sent.map(\.correlationId)).count == 2, "each a request of its own")
  await claims.stop()
}

@Test func aCommitNobodyEverAnswersFailsAsItsSecondSendingDid() async throws {
  let worker = try await committingWorker(answering: [.nothing, .nothing])
  defer { worker.client.dispose() }
  let commit = worker.commit()
  try await reach(commitTimeoutMs, on: worker.clock)
  try await reach(2 * commitTimeoutMs, on: worker.clock)
  let failed = try await failure(of: commit) as? BusRequestError
  #expect(failed?.reason == .busTimeout)
  #expect(worker.sendings == 2)
}

// An answer that cannot be read is no yes, and no refusal either.
@Test func aCommitAnsweredWithWhatCannotBeReadIsSentAgain() async throws {
  let worker = try await committingWorker(answering: [.unreadable, .acknowledged])
  defer { worker.client.dispose() }
  let commit = worker.commit()
  try await reach(commitAgainMs, on: worker.clock)
  #expect(try await failure(of: commit) == nil)
  #expect(worker.sendings == 2)
}

@Test func aCommitAnsweredTwiceWithWhatCannotBeReadFailsWhateverCameBetween() async throws {
  let worker = try await committingWorker(
    answering: [.unreadable, .failure(nobodyConnected()), .unreadable])
  defer { worker.client.dispose() }
  let commit = worker.commit()
  try await reach(commitAgainMs, on: worker.clock)
  try await reach(2 * commitAgainMs, on: worker.clock)
  let failed = try await failure(of: commit) as? TransportError
  #expect(failed?.reason == .error)
  #expect(worker.sendings == 3)
}

/// Every code a request fails with.
private let requestFailureCodes =
  BusRequestErrorCode.allCases.map { RequestFailureCode($0) }
  + TransportErrorCode.allCases.map { RequestFailureCode($0) }

@Test(arguments: requestFailureCodes)
func aCommitIsSentAgainAfterAnErrorAndAfterAFailureTheFollowRuleNamesAndAfterNoOther(
  code: RequestFailureCode
) async throws {
  let refusal: any Error =
    switch code {
    case .busRequest(let reason): BusRequestError(reason, "refused")
    case .transport(let reason): TransportError(reason, "refused")
    }
  let worker = try await committingWorker(answering: [.failure(refusal), .acknowledged])
  defer { worker.client.dispose() }
  let again =
    code == .transport(.error)
    || RetryContext.follow.retryable(status: nil, method: nil, keyed: false, code: code)
  let commit = worker.commit()
  // One that timed out has waited already.
  if again, code != .busRequest(.busTimeout) { try await reach(commitAgainMs, on: worker.clock) }
  let failed = try await failure(of: commit)
  #expect((failed == nil) == again)
  #expect(worker.sendings == (again ? 2 : 1))
}

// The commit has 200 ms. Its sendings are `againMs` apart, and each fails as it is made.
@Test(arguments: [(60, 4), (199, 2), (200, 1)])
func aCommitIsOverWhenItsNextSendingWouldBeginAtTheEndOfItsTimeOrLater(
  againMs: Int, sendings: Int
) async throws {
  let answers = (1...sendings).map {
    CommitAnswer.failure(BusRequestError(.busPeerUnavailable, "sending \($0)"))
  }
  let worker = try await committingWorker(answering: answers, againMs: againMs)
  defer { worker.client.dispose() }
  let commit = worker.commit()
  for sent in 1..<sendings { try await reach(sent * againMs, on: worker.clock) }
  let failed = try await failure(of: commit) as? BusRequestError
  #expect(failed?.description == "sending \(sendings)", "it fails as its last sending did")
  #expect(worker.sendings == sendings)
}

// A wait can end late, as on a machine that slept.
@Test func aCommitIsNotSentAgainWhenItsWaitEndsAfterItsTime() async throws {
  let (worker, commit, _) = try await waitingCommit(betweenTwo: true)
  defer { worker.client.dispose() }
  worker.clock.advance(by: .milliseconds(2 * commitTimeoutMs))
  let failed = try await failure(of: commit) as? BusRequestError
  #expect(failed?.reason == .busPeerUnavailable, "it fails as its last sending did")
  #expect(worker.sendings == 1)
}

@Test func aSendingIsGivenNoMoreThanWhatIsLeftOfItsCommitsTime() async throws {
  let worker = try await committingWorker(
    answering: [
      .failure(nobodyConnected()), .failure(nobodyConnected()), .failure(nobodyConnected()),
      .nothing,
    ])
  defer { worker.client.dispose() }
  let commit = worker.commit()
  for sent in 1...3 { try await reach(sent * commitAgainMs, on: worker.clock) }
  // The fourth is sent at 180 of the commit's 200 ms.
  try await reach(2 * commitTimeoutMs, on: worker.clock)
  let failed = try await failure(of: commit) as? BusRequestError
  #expect(failed?.reason == .busTimeout)
  #expect(failed?.description == "Bus request timed out after 20ms on mark:commit-ok")
  #expect(worker.sendings == 4)
}

@Test(arguments: JobEnding.allCases, [false, true])
func whatEndsAJobDoesNotWaitForItsCommitWhichFailsAsClosed(ending: JobEnding, betweenTwo: Bool)
  async throws
{
  let (worker, commit, end) = try await waitingCommit(betweenTwo: betweenTwo)
  defer { worker.client.dispose() }
  let said = try await withinTestDeadline { try await worker.end(by: ending) }
  let failed = try await failure(of: commit) as? BusRequestError
  #expect(failed?.reason == .busClosed)
  #expect(worker.said == [said])
  #expect(!worker.clock.wakes.contains(end), "nothing of the commit waits any longer")
  #expect(worker.sendings == 1)
}

@Test(arguments: [false, true])
func aCommitItsCallerAbandonsIsNotSentAgainAndTheJobIsStillHeld(betweenTwo: Bool) async throws {
  let (worker, commit, end) = try await waitingCommit(betweenTwo: betweenTwo)
  defer { worker.client.dispose() }
  commit.cancel()
  let failed = try await failure(of: commit)
  #expect(failed is CancellationError)
  #expect(!worker.clock.wakes.contains(end), "nothing of the commit waits any longer")
  #expect(worker.sendings == 1)
  #expect(worker.said == [])
  try await worker.job.start()
}

// WORKER-CONTRACT X1: a cancellation asked of the job is signalled to the work, which stops when it
// does.
@Test func aCancellationAskedOfTheJobEndsNoCommit() async throws {
  let worker = try await committingWorker(answering: [.failure(nobodyConnected()), .acknowledged])
  defer { worker.client.dispose() }
  let commit = worker.commit()
  try await sleeping(worker.clock, until: at(commitAgainMs))
  worker.probe.deliver(
    .frame(
      ReceivedFrame(
        channel: Channels.jobCancelRequested.name, payload: ["jobId": .string("job-1")])))
  try await until { worker.job.cancelled.value }
  try await reach(commitAgainMs, on: worker.clock)
  #expect(try await failure(of: commit) == nil)
  #expect(worker.sendings == 2)
}

// ── What is kept for a first listener ───────────────────────────────────

/// The refusal of the `n`th claim.
private func refusal(_ n: Int) -> BusRequestError { BusRequestError(.busRejected, "refusal \(n)") }

/// Claims over `probe` whose first `refused` claims are refused, each with its own refusal, and
/// whose next is answered with job-1; nobody listens to their refusals. Each refused claim, an
/// announcement asks for the next. Each refusal is said before the next claim is asked, so all
/// are said once job-1 is handed out, which is when this returns.
private func claimsRefused(_ refused: Int, over probe: ProbeTransport, client: XynologClient)
  async throws -> Claims
{
  let answers = Answers()
  probe.handle { name, _ in
    guard name == Operations.jobClaim.request.name else { throw nonePending() }
    let answer = answers.next()
    if answer > refused { return try jobClaimedFixture("job-1") }
    throw refusal(answer)
  }
  let claims = client.job.claim(ClaimOptions(accepts: try accepted()))
  let reading = Task {
    var jobs = claims.makeAsyncIterator()
    return await jobs.next()?.jobId
  }
  for asked in 1...refused {
    try await until { claimsAsked(probe) == asked }
    probe.deliver(refusedAnnouncement("job-\(asked)"))
  }
  #expect(try await withinTestDeadline { await reading.value }?.value == "job-1")
  return claims
}

/// What each refusal `refusals` hands out says of itself, until they end.
private func everyRefusal(_ refusals: Events<ClaimRefusal>) async throws -> [String] {
  try await withinTestDeadline {
    var heard: [String] = []
    for try await refused in refusals { heard.append(refused.message) }
    return heard
  }
}

@Test func claimsNobodyListenedToKeepTheLatestRefusalsForTheirFirstListener() async throws {
  let probe = ProbeTransport(channels: jobClaimChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let beyond = 5
  let refused = Timings.errorsKeptForFirstReaderCount + beyond
  let claims = try await claimsRefused(refused, over: probe, client: client)
  let refusals = claims.refused()
  await claims.stop()
  let latest = ((beyond + 1)...refused).map { String(describing: refusal($0)) }
  #expect(try await everyRefusal(refusals) == latest)
}

@Test func aFirstListenerWhoComesAfterTheClaimsHaveStoppedHearsNothing() async throws {
  let probe = ProbeTransport(channels: jobClaimChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let claims = try await claimsRefused(1, over: probe, client: client)
  await claims.stop()
  #expect(try await everyRefusal(claims.refused()) == [])
}

/// How often the claims look for a stall; a held job is stalled once it has been silent for less.
private let stallCheck = Duration.milliseconds(2)

/// Claims over `probe` that answer every claim with the next job, job-1 first, and call a held job
/// stalled once it has been silent for longer than a millisecond.
private func claimsOfJobs(over probe: ProbeTransport, client: XynologClient) throws -> Claims {
  let answers = Answers()
  probe.handle { name, _ in
    guard name == Operations.jobClaim.request.name else { throw nonePending() }
    return try jobClaimedFixture("job-\(answers.next())")
  }
  return client.job.claim(
    ClaimOptions(accepts: try accepted(), heldJobStallMs: 1, heldJobStallCheckMs: 2))
}

/// Until the claims wait on `clock` to look for a stall again: the look they took when the clock
/// last moved is done.
private func looking(on clock: TestClock) async throws {
  try await until { clock.wakes.contains(clock.now.advanced(by: stallCheck)) }
}

/// Takes the next job `jobs` hands out, leaves it silent until the claims have looked at it and
/// called it stalled, and fails it, which claims the next. The job's id.
private func stallTheNext(_ jobs: inout Claims.AsyncIterator, on clock: TestClock) async throws
  -> String
{
  let job = try #require(await jobs.next())
  try await looking(on: clock)
  clock.advance(by: stallCheck)
  try await looking(on: clock)
  try await job.fail("stalled", failure: nil)
  return job.jobId.value
}

/// The job each stall `stalls` hands out names, until they end.
private func everyStall(_ stalls: Events<HeldJobStall>) async throws -> [String] {
  try await withinTestDeadline {
    var heard: [String] = []
    for try await stall in stalls { heard.append(stall.jobId.value) }
    return heard
  }
}

@Test func claimsNobodyListenedToKeepTheLatestStallsForTheirFirstListener() async throws {
  let clock = TestClock()
  let probe = ProbeTransport(channels: jobClaimChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming(), clock: clock)
  defer { client.dispose() }
  let claims = try claimsOfJobs(over: probe, client: client)
  var jobs = claims.makeAsyncIterator()
  let beyond = 5
  var stalled: [String] = []
  for _ in 0..<(Timings.errorsKeptForFirstReaderCount + beyond) {
    stalled.append(try await stallTheNext(&jobs, on: clock))
  }
  let first = claims.stalled()
  let later = claims.stalled()
  let last = try await stallTheNext(&jobs, on: clock)
  await claims.stop()
  let firstHeard = try await everyStall(first)
  let laterHeard = try await everyStall(later)
  #expect(firstHeard == Array(stalled.dropFirst(beyond)) + [last])
  #expect(laterHeard == [last], "a later listener hears only what follows it")
}

@Test func aFirstListenerWhoComesAfterTheClaimsHaveStoppedHearsOfNoStall() async throws {
  let clock = TestClock()
  let probe = ProbeTransport(channels: jobClaimChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming(), clock: clock)
  defer { client.dispose() }
  let claims = try claimsOfJobs(over: probe, client: client)
  var jobs = claims.makeAsyncIterator()
  _ = try await stallTheNext(&jobs, on: clock)
  await claims.stop()
  #expect(try await everyStall(claims.stalled()) == [])
}
