import Foundation
import Synchronization
import Testing

@testable import Xynolog
@testable import XynologTesting

private actor ReplyGate<Value: Sendable> {
  let started = Watched(false)
  private var value: Value?
  private var continuation: CheckedContinuation<Value, Never>?
  func wait() async -> Value {
    started.set(true)
    if let value { return value }
    return await withCheckedContinuation { continuation = $0 }
  }
  func release(_ value: Value) {
    self.value = value
    continuation?.resume(returning: value)
    continuation = nil
  }
}
func markParams() throws -> MarkJobParams {
  let table = try ProtocolData.clientSurface(Checkout.tree)
  let namespace = try #require(table.namespaces.first { $0.namespace == "mark" })
  let method = try #require(namespace.methods.first { $0.method == "delegate" })
  let row = try #require(method.cases.first)
  return try decoded(MarkJobParams.self, required(row.args.object, "params"))
}
func progress(_ job: String = "job-1", percentage: Double) throws
  -> JobReportProgressCommand
{
  JobReportProgressCommand(
    resourceId: try ResourceId("res-1"), jobId: try JobId(job), jobType: .mark,
    percentage: percentage, progress: JobProgress(percentage: percentage))
}
private func report<Payload>(_ channel: Channel<Payload>, _ payload: Payload, on bus: EventBus)
  throws
{
  bus.receive(.frame(ReceivedFrame(channel: channel.name, payload: try wirePayload(payload))))
}
/// A frame of `channel` refused for its `member`, as its transport or its typed reader refuses one.
private func refused(
  _ channel: String, _ member: String, _ reason: FrameRefusalReason,
  _ payload: [String: JSONValue]
) -> Carried {
  .refused(
    FrameRefusal(
      channel: channel, member: member, reason: reason, payload: .object(payload)))
}
private func eventName<Value>(_ event: JobEvent<Value>) -> String {
  switch event {
  case .created: "created"
  case .progress: "progress"
  case .failed: "failed"
  case .refused(let frame): "refused \(frame.channel) \(frame.member) \(frame.reason.rawValue)"
  case .complete: "complete"
  }
}
/// The names of the events `delegation` reports, as they come, and their reading.
private func named<Value>(_ delegation: Delegation<Value>) -> (
  Watched<[String]>, Task<Void, any Error>
) {
  let names = Watched<[String]>([])
  let reading = spawn {
    for try await event in delegation { names.set(names.value + [eventName(event)]) }
  }
  return (names, reading)
}
/// What a test follows one job with: a client over a gateway that creates job-1 and answers for its
/// status as the test says, and a clock only the test moves.
private struct Followed {
  let probe = ProbeTransport(channels: bridgedChannels)
  let clock = TestClock()
  let client: XynologClient
  private let executor: CaseExecutor

  init(timing: ClientTiming, executor: CaseExecutor) async throws {
    self.executor = executor
    client = try await XynologClient(transport: probe, timing: timing, clock: clock)
    answer { throw BusRequestError(.busPeerUnavailable, "Nobody is there") }
  }

  /// Answers each status request from now on with `status`.
  func answer(_ status: @escaping @Sendable () async throws -> Job) {
    probe.handle { name, _ in
      switch name {
      case Operations.jobCreate.request.name: return try jobCreatedFixture()
      case Operations.jobStatusRequested.request.name: return try jobStatusFixture(await status())
      case Operations.jobCancelRequested.request.name:
        return try wirePayload(ResponseEnvelope(response: JobCancelResult(cancelled: true)))
      default: throw ShapeFailure.shape("Unscripted request: \(name)")
      }
    }
  }

  func mark() throws -> Delegation<MarkJobCompleteCommand> {
    try client.mark.delegate(resourceId: ResourceId("res-1"), params: markParams())
  }

  func generation(stallMs: Int) throws -> Delegation<YieldJobCompleteCommand> {
    try client.yield.delegate(
      GenerationJobParams(title: "Notes", storageUri: "file://notes.md", context: contextFixture()),
      stallDeadlineMs: stallMs)
  }

  func announce(_ job: Job) throws {
    try report(
      Channels.jobAnnounce, JobAnnouncement(jobId: JobId("job-1"), job: job), on: client.bus)
  }

  /// A frame on `channel` that names no job, which its reader refuses.
  func refuse(_ channel: String) {
    client.bus.receive(
      refused(channel, "payload.jobId", .lacks, ["resourceId": .string("res-1")]))
  }

  /// The stream drops and is open again, with nothing run between.
  func reopen() {
    probe.state.set(.reconnecting)
    probe.state.set(.open)
  }

  /// The operations asked for, once everything ready has run.
  func asked() async -> [String] {
    await executor.settle()
    return probe.calls.map(\.name)
  }

  func pass(_ duration: Duration) async {
    await executor.settle()
    clock.advance(by: duration)
    await executor.settle()
  }
}
/// Runs `test` on a thread of its own, so that its settle sees everything it made ready.
private func followed(
  timing: ClientTiming = ClientTiming(), _ test: (Followed) async throws -> Void
) async throws {
  let executor = CaseExecutor()
  defer { executor.stop() }
  try await executor.run {
    let followed = try await Followed(timing: timing, executor: executor)
    defer { followed.client.dispose() }
    try await test(followed)
  }
}
private let created = Operations.jobCreate.request.name
private let statusAsked = Operations.jobStatusRequested.request.name
private let cancelAsked = Operations.jobCancelRequested.request.name
/// Until `clock` has a sleeper due at `due`.
func sleeping(_ clock: TestClock, until due: TestClock.Instant) async throws {
  try await withinTestDeadline {
    while !clock.wakes.contains(due) { try await Task.sleep(for: .milliseconds(1)) }
  }
}
@Test func delegationBuffersEarlyFramesAndNamesTheJobFirst() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let gate = ReplyGate<[String: JSONValue]>()
  let reply = try jobCreatedFixture()
  defer { Task { await gate.release(reply) } }
  probe.handle { [weak client] name, payload in
    if name == statusAsked { return try jobStatusFixture(.jobRunning(jobRunningFixture())) }
    let bus = try #require(client?.bus)
    try report(Channels.jobReportProgress, progress("unrelated", percentage: 90), on: bus)
    bus.receive(.frame(ReceivedFrame(channel: Channels.jobReportProgress.name, payload: [:])))
    try report(Channels.jobReportProgress, progress(percentage: 10), on: bus)
    try report(
      Channels.jobComplete, completionFixture(decoded(JobCreateCommand.self, .object(payload))),
      on: bus)
    return await gate.wait()
  }
  let delegation = try client.mark.delegate(resourceId: ResourceId("res-1"), params: markParams())
  #expect(probe.calls.isEmpty)
  let collecting = Task {
    var events: [JobEvent<MarkJobCompleteCommand>] = []
    for try await event in delegation { events.append(event) }
    return events
  }
  try await withinTestDeadline { for await ready in gate.started where ready { return } }
  await gate.release(reply)
  let events = try await withinTestDeadline { try await collecting.value }
  #expect(
    events.map(eventName) == [
      "created", "refused job:report-progress payload.resourceId lacks", "progress", "complete",
    ])
  guard case .progress(let value) = events[2] else {
    Issue.record("No progress")
    return
  }
  #expect(value.percentage == 10)
  #expect(probe.calls.filter { $0.name == created }.count == 1)
}
@Test func aRefusedFrameOfTheLifecycleIsReportedOnceTheJobHasItsIdInTheOrderItCame() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let gate = ReplyGate<[String: JSONValue]>()
  let reply = try jobCreatedFixture()
  defer { Task { await gate.release(reply) } }
  probe.handle { [weak client] name, _ in
    if name == statusAsked { return try jobStatusFixture(.jobRunning(jobRunningFixture())) }
    let bus = try #require(client?.bus)
    // Before the job has its id: held, as the job's own frames are.
    bus.receive(
      refused(Channels.jobFail.name, "payload.error", .lacks, ["jobId": .string("job-1")]))
    try report(Channels.jobReportProgress, progress(percentage: 10), on: bus)
    bus.receive(
      refused(Channels.jobConclude.name, "payload.outcome", .lacks, ["jobId": .string("job-1")]))
    return await gate.wait()
  }
  let (names, reading) = named(
    try client.mark.delegate(resourceId: ResourceId("res-1"), params: markParams()))
  try await withinTestDeadline { for await ready in gate.started where ready { return } }
  await gate.release(reply)
  // A payload that names no job, which its channel's reader refuses.
  client.bus.receive(
    .frame(
      ReceivedFrame(
        channel: Channels.jobReportProgress.name,
        payload: [
          "resourceId": .string("res-1"), "jobType": .string("mark"), "percentage": .number(20),
          "progress": .object(["percentage": .number(20)]),
        ])))
  try report(
    Channels.jobComplete,
    .markJobCompleteCommand(
      MarkJobCompleteCommand(resourceId: ResourceId("res-1"), jobId: JobId("job-1"))),
    on: client.bus)
  try await withinTestDeadline { try await reading.value }
  #expect(
    names.value == [
      "created", "refused job:fail payload.error lacks", "progress",
      "refused job:conclude payload.outcome lacks",
      "refused job:report-progress payload.jobId lacks", "complete",
    ])
}
@Test func aCompletionWhoseJobTypeItsChannelRefusesIsReportedAndIsNotTheEnd() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  probe.handle { name, _ in
    if name == statusAsked { return try jobStatusFixture(.jobRunning(jobRunningFixture())) }
    return try jobCreatedFixture()
  }
  let (names, reading) = named(
    try client.mark.delegate(resourceId: ResourceId("res-1"), params: markParams()))
  try await withinTestDeadline { for await heard in names where heard == ["created"] { return } }
  client.bus.receive(
    .frame(
      ReceivedFrame(
        channel: Channels.jobComplete.name,
        payload: [
          "jobId": .string("job-1"), "resourceId": .string("res-1"),
          "jobType": .string("frobnicate"),
        ])))
  try report(
    Channels.jobComplete,
    .markJobCompleteCommand(
      MarkJobCompleteCommand(resourceId: ResourceId("res-1"), jobId: JobId("job-1"))),
    on: client.bus)
  try await withinTestDeadline { try await reading.value }
  #expect(names.value == ["created", "refused job:complete payload.jobType malformed", "complete"])
}
@Test func aRefusedFrameStartsNoGenerationsStallDeadlineAgain() async throws {
  try await followed { test in
    // What it says is no later than what is announced.
    test.answer { .jobRunning(try jobRunningFixture()) }
    let (names, reading) = named(try test.generation(stallMs: 1000))
    #expect(await test.asked() == [created])
    try test.announce(.jobRunning(jobRunningFixture()))
    await test.pass(.milliseconds(750))
    test.refuse(Channels.jobReportProgress.name)
    await test.pass(.milliseconds(249))
    #expect(await test.asked() == [created, statusAsked])
    await test.pass(.milliseconds(1))
    #expect(await test.asked() == [created, statusAsked, cancelAsked])
    let ended = await #expect(throws: JobError.self) { try await reading.value }
    #expect(ended?.reason == .jobStalled)
    #expect(names.value == ["created", "refused job:report-progress payload.jobId lacks"])
  }
}
/// A test clock that keeps each instant it is asked to sleep until.
final class AskedClock: Clock {
  let clock = TestClock()
  private let instants = Mutex<[TestClock.Instant]>([])
  var now: TestClock.Instant { clock.now }
  var minimumResolution: Duration { clock.minimumResolution }
  func sleep(until deadline: TestClock.Instant, tolerance: Duration?) async throws {
    instants.withLock { $0.append(deadline) }
    try await clock.sleep(until: deadline, tolerance: tolerance)
  }
  /// How many sleeps it has been asked for until `due`.
  func asked(_ due: TestClock.Instant) -> Int {
    instants.withLock { $0.filter { $0 == due }.count }
  }
}
@Test func aRetriedAttemptIsReportedAndNotAnEnd() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  probe.handle { [weak client] _, payload in
    let bus = try #require(client?.bus)
    try report(
      Channels.jobFail,
      JobFailCommand(
        resourceId: ResourceId("res-1"), jobId: JobId("job-1"),
        jobType: .mark, error: "try again", failureClass: .transient, willRetry: true),
      on: bus)
    try report(Channels.jobReportProgress, progress(percentage: 20), on: bus)
    try report(
      Channels.jobComplete, completionFixture(decoded(JobCreateCommand.self, .object(payload))),
      on: bus)
    return try jobCreatedFixture()
  }
  var events: [String] = []
  for try await event in try client.mark.delegate(
    resourceId: ResourceId("res-1"), params: markParams())
  {
    events.append(eventName(event))
  }
  #expect(events == ["created", "failed", "progress", "complete"])
}
@Test func terminalFailurePreservesItsMessageAndClassification() async throws {
  for retry in [nil, false] as [Bool?] {
    let probe = ProbeTransport(channels: bridgedChannels)
    let client = try await XynologClient(transport: probe, timing: ClientTiming())
    defer { client.dispose() }
    probe.handle { [weak client] _, _ in
      try report(
        Channels.jobFail,
        JobFailCommand(
          resourceId: ResourceId("res-1"), jobId: JobId("job-1"),
          jobType: .mark, error: "the model refused", failureClass: .withheld, willRetry: retry),
        on: #require(client?.bus))
      return try jobCreatedFixture()
    }
    do {
      _ = try await withinTestDeadline {
        try await client.mark.delegate(resourceId: ResourceId("res-1"), params: markParams())
          .completed()
      }
      Issue.record("A failed job completed")
    } catch let error as JobError {
      #expect(error.reason == .jobFailed)
      #expect(error.description == "the model refused")
      #expect(error.failureClass == .withheld)
      #expect(error.jobId.value == "job-1")
    }
  }
}
/// The dispatcher says another job was cancelled, job-1 its progress, and the dispatcher that job-1
/// was cancelled.
private func announceCancellations(on bus: EventBus) throws {
  let person = try UserId("did:web:kb.test:users:person")
  func cancelled(_ job: String) throws -> JobConclusion {
    .cancelledJobConclusion(
      CancelledJobConclusion(
        jobId: try JobId(job), jobType: .mark, resourceId: try ResourceId("res-1"),
        requester: person, cancelledBy: person))
  }
  try report(Channels.jobConclude, cancelled("job-2"), on: bus)
  try report(Channels.jobReportProgress, progress(percentage: 10), on: bus)
  try report(Channels.jobConclude, cancelled("job-1"), on: bus)
}
@Test(arguments: [false, true])
func aCancellationTheDispatcherAnnouncesEndsTheFollowerOfItsJobAlone(beforeTheJobHasItsId: Bool)
  async throws
{
  let probe = ProbeTransport(channels: bridgedChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  probe.handle { [weak client] name, _ in
    #expect(name == Operations.jobCreate.request.name)
    if beforeTheJobHasItsId { try announceCancellations(on: #require(client?.bus)) }
    return try jobCreatedFixture()
  }
  let delegation = try client.mark.delegate(resourceId: ResourceId("res-1"), params: markParams())
  let names = Watched<[String]>([])
  do {
    try await withinTestDeadline {
      for try await event in delegation {
        names.set(names.value + [eventName(event)])
        if case .created = event, !beforeTheJobHasItsId {
          try announceCancellations(on: client.bus)
        }
      }
    }
    Issue.record("A cancelled job completed")
  } catch let error as JobError {
    #expect(error.reason == .jobCancelled)
    #expect(error.description == "The job was cancelled")
    #expect(error.jobId.value == "job-1")
  }
  #expect(names.value == ["created", "progress"])
  #expect(probe.calls.map(\.name) == [Operations.jobCreate.request.name])
}
// The conclusion of a job whose worker went silent is the job:fail it stands for: a setback says
// what a job:fail names and nothing else, and one that is final ends the follower with its class.
@Test func theConclusionOfASilentWorkersJobIsReadAsTheFailureItStandsFor() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  probe.handle { name, _ in
    #expect(name == Operations.jobCreate.request.name)
    return try jobCreatedFixture()
  }
  let dispatcher = try UserId("did:web:kb.test:services:dispatcher")
  @Sendable func swept(attempt: Int, willRetry: Bool) throws -> JobConclusion {
    .failedJobConclusion(
      FailedJobConclusion(
        _userId: dispatcher, jobId: try JobId("job-1"), jobType: .yield,
        resourceId: try ResourceId("res-1"), requester: try UserId("did:web:kb.test:users:person"),
        attempt: attempt, error: "worker presumed dead", failureClass: .transient,
        willRetry: willRetry))
  }
  let params = try GenerationJobParams(
    title: "Notes", storageUri: "file://notes.md", context: contextFixture())
  let delegation = try client.yield.delegate(params)
  let events = Watched<[JobEvent<YieldJobCompleteCommand>]>([])
  do {
    try await withinTestDeadline {
      for try await event in delegation {
        events.set(events.value + [event])
        switch event {
        case .created:
          try report(Channels.jobConclude, swept(attempt: 1, willRetry: true), on: client.bus)
        case .failed:
          try report(Channels.jobConclude, swept(attempt: 2, willRetry: false), on: client.bus)
        case .progress, .refused, .complete: break
        }
      }
    }
    Issue.record("A job whose worker went silent completed")
  } catch let error as JobError {
    #expect(error.reason == .jobFailed)
    #expect(error.description == "worker presumed dead")
    #expect(error.failureClass == .transient)
    #expect(error.jobId.value == "job-1")
  }
  #expect(events.value.map(eventName) == ["created", "failed"])
  guard case .failed(let setback)? = events.value.last else {
    Issue.record("No setback")
    return
  }
  #expect(
    try setback
      == JobFailCommand(
        _userId: dispatcher, resourceId: ResourceId("res-1"), jobId: JobId("job-1"),
        jobType: .yield, attempt: 1, error: "worker presumed dead", failureClass: .transient,
        willRetry: true))
  #expect(probe.calls.map(\.name) == [Operations.jobCreate.request.name])
}
@Test func aJobAnnouncedToHaveEndedEndsItsFollowerWithThatEndUnlessItIsAnotherVerbs() async throws {
  let ends: [(announced: Job, code: DelegationFailureCode, message: String)] = [
    (
      .jobCancelled(try jobCancelledFixture()), DelegationFailureCode(JobErrorCode.jobCancelled),
      "The job was cancelled"
    ),
    (
      .jobFailed(try jobFailedFixture(error: "the worker gave up")),
      DelegationFailureCode(JobErrorCode.jobFailed), "the worker gave up"
    ),
    (
      .jobComplete(try jobCompleteFixture(type: .yield)),
      DelegationFailureCode(TransportErrorCode.error),
      "The job's completion is not the delegated verb's"
    ),
  ]
  for (announced, code, message) in ends {
    try await followed { test in
      let (_, reading) = named(try test.mark())
      #expect(await test.asked() == [created])
      try test.announce(announced)
      #expect(await test.asked() == [created])
      let ended = await #expect(throws: (any Error).self) { try await reading.value }
      let failure = try #require(ended as? any DelegationFailure)
      #expect(failure.delegationFailureCode == code)
      #expect(String(describing: failure) == message)
    }
  }
}
@Test func generationStallCancelsTheNamedJobAndEndsAsStalled() async throws {
  try await followed { test in
    let (_, reading) = named(try test.generation(stallMs: 100))
    #expect(await test.asked() == [created])
    try test.announce(.jobRunning(jobRunningFixture()))
    await test.pass(.milliseconds(100))
    #expect(await test.asked() == [created, cancelAsked])
    #expect(test.probe.calls.last?.payload == ["jobId": .string("job-1")])
    let ended = await #expect(throws: JobError.self) { try await reading.value }
    #expect(ended?.reason == .jobStalled)
    #expect(ended?.jobId.value == "job-1")
  }
}
/// A page that is read says nothing, and a scan's may take minutes: no silence is a stall, and nobody
/// cancels the job.
@Test func aJobForATextThatRunsAndSaysNothingIsWaitedFor() async throws {
  try await followed { test in
    let delegation = try test.client.yield.delegateAnchoredText(
      resourceId: ResourceId("res-1"), params: AnchoredTextJobParams(mediaType: .applicationPdf))
    let (names, reading) = named(delegation)
    #expect(await test.asked() == [created])
    try test.announce(.jobRunning(jobRunningFixture()))
    await test.pass(.seconds(3 * 60 * 60))
    #expect(await test.asked() == [created])
    #expect(names.value == ["created"])
    var over = try jobCompleteFixture(
      type: .yield, result: .jobResult(.anchoredTextJobDone(textAdded)))
    over.metadata.revision += 1
    try test.announce(.jobComplete(over))
    #expect(await test.asked() == [created])
    try await reading.value
    #expect(names.value == ["created", "complete"])
    #expect(try YieldJobCompleteCommand.learned(over).result == .anchoredTextJobDone(textAdded))
  }
}
@Test func cancellingAFollowerStopsFollowingWithoutCancellingItsJob() async throws {
  let probe = ProbeTransport(channels: bridgedChannels)
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let created = Watched(false)
  probe.handle { _, _ in
    created.set(true)
    return try jobCreatedFixture()
  }
  let following = try client.mark.delegate(resourceId: ResourceId("res-1"), params: markParams())
  let waiter = Task { try await following.completed() }
  try await withinTestDeadline { for await ready in created where ready { return } }
  waiter.cancel()
  do {
    _ = try await withinTestDeadline { try await waiter.value }
    Issue.record("Cancelled follower completed")
  } catch is CancellationError {}
  #expect(probe.calls.map(\.name) == [Operations.jobCreate.request.name])
}
private struct UnexpectedStatusFailure: Error {}
@Test func aStatusFailureThatIsNoRequestsReachesTheCaller() async throws {
  try await followed { test in
    test.answer { throw UnexpectedStatusFailure() }
    let (_, reading) = named(try test.mark())
    #expect(await test.asked() == [created])
    test.reopen()
    #expect(await test.asked() == [created, statusAsked])
    await #expect(throws: UnexpectedStatusFailure.self) { try await reading.value }
  }
}
@Test func aCompletionFrameOfAnotherVerbReachesTheCaller() async throws {
  try await followed { test in
    let (_, reading) = named(try test.mark())
    #expect(await test.asked() == [created])
    try report(
      Channels.jobComplete,
      JobCompleteCommand.yieldJobCompleteCommand(
        YieldJobCompleteCommand(resourceId: ResourceId("res-1"), jobId: JobId("job-1"))),
      on: test.client.bus)
    #expect(await test.asked() == [created])
    let ended = await #expect(throws: TransportError.self) { try await reading.value }
    #expect(ended?.reason == .error)
  }
}
@Test func learnedCompletionUsesOnlyTheDelegatedVerbsResult() throws {
  var job = try jobCompleteFixture(
    result: .jobResult(.markJobDone(MarkJobDone(found: 7, persisted: 4))))
  let completion = try MarkJobCompleteCommand.learned(job)
  guard case .markJobDone(let result) = completion.result else {
    Issue.record("Wrong result")
    return
  }
  #expect(result.found == 7 && result.persisted == 4)
  #expect(throws: TransportError.self) { try YieldJobCompleteCommand.learned(job) }
  job.metadata.type = .yield
  #expect(throws: TransportError.self) { try YieldJobCompleteCommand.learned(job) }
}
@Test func generationDeadlineUsesTheGeneratedTimingAndRefusesAnUnrepresentableLength() throws {
  #expect(
    try generationStallDeadline(maxTokens: nil)
      == max(
        Timings.generationStallFloorMs,
        Timings.generationStallAssumedTokensCount * Timings.generationStallPerTokenMs))
  #expect(try generationStallDeadline(maxTokens: -1) == Timings.generationStallFloorMs)
  #expect(
    try generationStallDeadline(maxTokens: 100000) == 100000 * Timings.generationStallPerTokenMs)
  #expect(throws: TransportError.self) { try generationStallDeadline(maxTokens: .max) }
}

@Test func learnedCompletionsPreserveYieldResultsAndDeclines() throws {
  let generated = YieldJobDone(
    resourceId: try ResourceId("res-new"), resourceName: "Generated", truncated: true,
    citations: 3, citationsDropped: 1)
  var job = try jobCompleteFixture(type: .yield, result: .jobResult(.yieldJobDone(generated)))
  let completion = try YieldJobCompleteCommand.learned(job)
  #expect(completion.jobId == job.metadata.id && completion.resourceId == job.params.resourceId)
  guard case .yieldJobDone(let result) = completion.result else {
    Issue.record("Yield result lost")
    return
  }
  #expect(result == generated)
  job.metadata.type = .mark
  #expect(throws: TransportError.self) { try MarkJobCompleteCommand.learned(job) }
  job.metadata.type = .yield
  let declined = JobDeclined(reason: .encrypted)
  job.result = .jobResult(.jobDeclined(declined))
  guard case .jobDeclined(let yieldDecline) = try YieldJobCompleteCommand.learned(job).result
  else {
    Issue.record("Yield decline lost")
    return
  }
  #expect(yieldDecline.reason == declined.reason)
  job.metadata.type = .mark
  guard case .jobDeclined(let markDecline) = try MarkJobCompleteCommand.learned(job).result
  else {
    Issue.record("Mark decline lost")
    return
  }
  #expect(markDecline.reason == declined.reason)
}
@Test func followingRefusesAnotherJobsStatusAndExposesItsFailureCode() async throws {
  try await followed { test in
    test.answer { .jobComplete(try jobCompleteFixture("another-job")) }
    let (_, reading) = named(try test.mark())
    #expect(await test.asked() == [created])
    test.reopen()
    #expect(await test.asked() == [created, statusAsked])
    let ended = await #expect(throws: TransportError.self) { try await reading.value }
    #expect(ended?.reason == .error)
    #expect(ended?.description.contains("not the followed job") == true)
  }
  let failed = JobError(
    reason: .jobFailed, description: "failed", jobId: try JobId("job-1"), failureClass: .transient)
  #expect(failed.code == failed.reason.rawValue)
}
@Test func anAskThatFailedForNowIsMadeAgainAfterTheClientsOwnWait() async throws {
  try await followed(timing: ClientTiming(jobAskAgainMs: 17_000)) { test in
    let (names, reading) = named(try test.mark())
    #expect(await test.asked() == [created])
    test.reopen()
    #expect(await test.asked() == [created, statusAsked])
    test.answer { .jobComplete(try jobCompleteFixture()) }
    await test.pass(.milliseconds(16_999))
    #expect(await test.asked() == [created, statusAsked])
    await test.pass(.milliseconds(1))
    #expect(await test.asked() == [created, statusAsked, statusAsked])
    try await reading.value
    #expect(names.value == ["created", "complete"])
  }
}
@Test func anAskThatFailedWithAnyOtherCodeEndsTheFollowerAndNotTheJob() async throws {
  try await followed { test in
    test.answer { throw BusRequestError(.busRejected, "The job's record is gone") }
    let (_, reading) = named(try test.mark())
    #expect(await test.asked() == [created])
    test.reopen()
    #expect(await test.asked() == [created, statusAsked])
    let ended = await #expect(throws: (any Error).self) { try await reading.value }
    #expect(
      (ended as? any DelegationFailure)?.delegationFailureCode
        == DelegationFailureCode(BusRequestErrorCode.busRejected))
  }
}
@Test func aDropBeforeTheJobHasItsIdIsAskedAboutOnceItHas() async throws {
  try await followed { test in
    test.probe.handle { [clock = test.clock] name, _ in
      if name == statusAsked { return try jobStatusFixture(.jobComplete(jobCompleteFixture())) }
      try await clock.sleep(for: .seconds(1))
      return try jobCreatedFixture()
    }
    let (names, reading) = named(try test.mark())
    #expect(await test.asked() == [created])
    test.reopen()
    #expect(await test.asked() == [created])
    await test.pass(.seconds(1))
    #expect(await test.asked() == [created, statusAsked])
    try await reading.value
    #expect(names.value == ["created", "complete"])
  }
}
@Test func aFollowerThatBeganBeforeItsStreamWasOpenAsksNothingWhenItOpensAndAsksAfterADrop()
  async throws
{
  try await followed { test in
    test.answer { .jobComplete(try jobCompleteFixture()) }
    test.probe.state.set(.connecting)
    let (names, reading) = named(try test.mark())
    #expect(await test.asked() == [created])
    test.probe.state.set(.open)
    #expect(await test.asked() == [created])
    // A stream handed over says that it is open again, and never closed.
    test.probe.state.set(.open)
    #expect(await test.asked() == [created])
    test.reopen()
    #expect(await test.asked() == [created, statusAsked])
    try await reading.value
    #expect(names.value == ["created", "complete"])
  }
}
@Test(arguments: [
  "while its ask is unanswered", "while it waits to ask again", "while its job runs",
])
func aFollowerAbandonedLeavesNoTimerAndAsksNothingMore(at: String) async throws {
  try await followed { test in
    #expect(test.clock.wakes.isEmpty)
    let (_, reading) = named(try test.generation(stallMs: 1000))
    #expect(await test.asked() == [created])
    switch at {
    case "while its ask is unanswered":
      test.answer { [clock = test.clock] in
        try await clock.sleep(for: .seconds(1))
        return .jobRunning(try jobRunningFixture())
      }
      test.reopen()
    case "while it waits to ask again": test.reopen()
    default: try test.announce(.jobRunning(jobRunningFixture()))
    }
    let asked = await test.asked()
    #expect(!test.clock.wakes.isEmpty)
    reading.cancel()
    #expect(await test.asked() == asked)
    #expect(test.clock.wakes.isEmpty)
    test.reopen()
    await test.pass(.milliseconds(2 * ClientTiming().jobAskAgainMs))
    #expect(await test.asked() == asked)
  }
}
