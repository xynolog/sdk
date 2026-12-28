import Foundation
import Synchronization
import Testing

@testable import Xynolog
@testable import XynologTesting

// Following a job (protocol/contract/JOBS.md § Following a job), through the methods that delegate
// one: `mark.delegate`, `yield.delegate` and `yield.delegateAnchoredText`.

func sleeping(_ clock: TestClock, until due: TestClock.Instant) async throws {
  try await withinTestDeadline {
    while !clock.wakes.contains(due) { try await Task.sleep(for: .milliseconds(1)) }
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

private let created = Operations.jobCreate.request.name
private let statusAsked = Operations.jobStatusRequested.request.name

/// A client that delegates jobs, and what answers it: each job it asks for is `job-1`, which waits
/// for somebody, and each question how it stands is answered with the next of `statuses`. Its time
/// is the test's to move.
private final class FollowWorld: Sendable {
  let clock = TestClock()
  let probe = ProbeTransport(channels: bridgedChannels)
  let client: XynologClient
  private let fates: Fates
  private let thread: CaseExecutor

  init(on thread: CaseExecutor, timing: ClientTiming = ClientTiming(), statuses: Job...)
    async throws
  {
    self.thread = thread
    fates = Fates(clock: clock)
    let left = Mutex(statuses)
    probe.handle { [fates] operation, _ in
      try await fates.meets(operation) {
        switch operation {
        case created: return try jobCreatedFixture()
        case statusAsked:
          let status = left.withLock { $0.isEmpty ? nil : $0.removeFirst() }
          return try jobStatusFixture(#require(status, "it asks how the job stands once too often"))
        default: throw ShapeFailure.shape("Unscripted request: \(operation)")
        }
      }
    }
    client = try await XynologClient(transport: probe, timing: timing, clock: clock)
  }

  /// What becomes of the next requests of `operation`, in turn.
  func meet<Request, Answer, Failure>(
    _ operation: Xynolog.Operation<Request, Answer, Failure>, _ fates: Fate...
  ) { self.fates.meet(operation.request.name, fates) }

  func settle() async { await thread.settle() }
  func pass(_ ms: Int) async {
    await settle()
    let target = clock.now.advanced(by: .milliseconds(ms))
    while clock.wakeNext(through: target) { await settle() }
  }

  /// A highlighting job on res-1, followed.
  func highlighting() throws -> Followed {
    Followed(
      try client.mark.delegate(
        resourceId: ResourceId("res-1"),
        params: decoded(MarkJobParams.self, .object(highlightingParams))))
  }

  func announce(_ jobs: Job...) async throws {
    for job in jobs { probe.deliver(try announcementFixture(job)) }
    await settle()
  }
  /// The queue lets go of `job`.
  func letGo(_ job: String) async {
    probe.deliver(
      .frame(
        ReceivedFrame(channel: Channels.jobAnnounce.name, payload: ["jobId": .string(job)])))
    await settle()
  }
  /// The stream drops and opens again, at once.
  func reopen() async {
    probe.state.set(.reconnecting)
    probe.state.set(.open)
    await settle()
  }

  /// The channels of everything sent so far, in order.
  var asked: [String] { probe.calls.map(\.name) }
}

/// A delegation read to its end: each copy of its job it gives, and why it ended.
private final class Followed: Sendable {
  private let given: Watched<[Job]>
  private let reading: Pending<Void>
  init(_ delegation: Delegation) {
    let given = Watched<[Job]>([])
    self.given = given
    reading = Pending {
      for try await job in delegation { given.set(given.value + [job]) }
    }
  }

  var jobs: [Job] { given.value }
  /// Each copy given, by its state and its revision.
  var said: [String] {
    jobs.map { job in
      let state =
        switch job {
        case .jobPending: "pending"
        case .jobRunning: "running"
        case .jobComplete: "complete"
        case .jobFailed: "failed"
        case .jobCancelled: "cancelled"
        }
      return "\(state) \(job.metadata.revision)"
    }
  }
  var hasEnded: Bool { reading.outcome != nil }
  var failure: (any Error)? { reading.failure }
  var code: RequestFailureCode? { reading.code }
  func letGo() { reading.cancel() }
}

@Test func aFollowerGivesTheJobAtEachChangeAndEndsWithIt() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    let following = try world.highlighting()
    await world.settle()
    #expect(following.said == ["pending 1"])
    var held = try jobRunningFixture(revision: 3)
    held.progress = .jobProgress(JobProgress(percentage: 40))
    var done = try jobCompleteFixture(revision: 4, result: .markJobDone(MarkJobDone(found: 3)))
    done.made = .annotationsMade(AnnotationsMade(annotations: 2))
    try await world.announce(.jobRunning(jobRunningFixture(revision: 2)), .jobRunning(held))
    #expect(!following.hasEnded)
    try await world.announce(.jobComplete(done), .jobRunning(jobRunningFixture(revision: 5)))

    #expect(following.said == ["pending 1", "running 2", "running 3", "complete 4"])
    #expect(following.jobs.suffix(2) == [.jobRunning(held), .jobComplete(done)])
    #expect(following.hasEnded)
    #expect(following.failure == nil)
    #expect(world.asked == [created])
  }
}

@Test func aDelegationAwaitedGivesTheJobOnceItIsComplete() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    let reading = try world.client.yield.delegateAnchoredText(
      resourceId: ResourceId("res-1"), params: AnchoredTextJobParams(mediaType: .applicationPdf))
    let completed = Pending { try await reading.completed() }
    await world.settle()
    try await world.announce(.jobRunning(jobRunningFixture(type: .yield)))
    #expect(completed.outcome == nil)
    let done = try jobCompleteFixture(type: .yield, result: .anchoredTextJobDone(textAdded))
    try await world.announce(.jobComplete(done))
    #expect(try completed.outcome?.get() == done)
  }
}

@Test func eachDelegationAsksForAJobOfItsOwnAndOfWhomItIsTold() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    let mark = try decoded(MarkJobParams.self, .object(highlightingParams))
    let bob = try UserId("did:web:kb.test:users:bob")
    let resource = try ResourceId("res-1")
    let delegations = try [
      world.client.mark.delegate(resourceId: resource, params: mark),
      world.client.mark.delegate(resourceId: resource, params: mark),
      world.client.mark.delegate(resourceId: resource, params: mark, askedOf: bob),
      world.client.yield.delegateAnchoredText(
        resourceId: resource, params: AnchoredTextJobParams(mediaType: .applicationPdf),
        askedOf: bob),
      world.client.yield.delegate(
        GenerationJobParams(
          title: "A summary", storageUri: "file://a-summary.md", context: contextFixture())),
    ]
    #expect(world.asked == [], "a delegation asks once it is read")
    let followed = delegations.map { Followed($0) }
    await world.settle()

    let asked = try world.probe.calls.map {
      try decoded(JobCreateCommand.self, .object($0.payload))
    }
    #expect(asked.count == followed.count)
    #expect(Set(asked.map(\.key)).count == asked.count, "each asking has a key of its own")
    #expect(asked.map(\.askedOf) == [nil, nil, bob, bob, nil])
    let types = try world.probe.calls.map {
      try required(required($0.payload, "job").object, "jobType").text
    }
    #expect(types == ["mark", "mark", "mark", "yield", "yield"])
  }
}

@Test func whatIsAnnouncedBeforeTheReplyThatNamesTheJobIsGivenAfterIt() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    world.meet(Operations.jobCreate, .late(1000))
    let following = try world.highlighting()
    await world.settle()
    try await world.announce(
      .jobComplete(jobCompleteFixture("job-2", revision: 9)),
      .jobRunning(jobRunningFixture(revision: 2)), .jobComplete(jobCompleteFixture(revision: 3)))
    #expect(following.said == [])
    await world.pass(1000)
    #expect(following.said == ["pending 1", "running 2", "complete 3"])
    #expect(following.hasEnded)
  }
}

@Test func aCopyNoLaterThanTheLastAndOneOfAnotherJobAreNotGiven() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    let following = try world.highlighting()
    await world.settle()
    try await world.announce(
      .jobRunning(jobRunningFixture(revision: 3)), .jobRunning(jobRunningFixture(revision: 2)),
      .jobCancelled(jobCancelledFixture(revision: 3)),
      .jobFailed(jobFailedFixture("job-2", revision: 9, error: "another's")))
    #expect(!following.hasEnded)
    try await world.announce(.jobComplete(jobCompleteFixture(revision: 4)))
    #expect(following.said == ["pending 1", "running 3", "complete 4"])
  }
}

@Test func aJobThatFailedIsGivenAndThenItsFollowerFailsWithItsError() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    let following = try world.highlighting()
    await world.settle()
    try await world.announce(
      .jobFailed(jobFailedFixture(error: "the worker gave up", failureClass: .transient)))
    #expect(following.said == ["pending 1", "failed 3"])
    let failure = try #require(following.failure as? DelegatedJobError)
    #expect(failure.reason == .jobFailed)
    #expect(failure.description == "the worker gave up")
    #expect(failure.jobId.value == "job-1")
    #expect(failure.failureClass == .transient)
  }
}

@Test func aJobThatWasCancelledIsGivenAndThenItsFollowerFails() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    let following = try world.highlighting()
    await world.settle()
    try await world.announce(.jobCancelled(jobCancelledFixture(revision: 2)))
    #expect(following.said == ["pending 1", "cancelled 2"])
    #expect((following.failure as? DelegatedJobError)?.reason == .jobCancelled)
  }
}

@Test func anAttemptThatFailedAndIsTriedAgainIsNoEnd() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    let following = try world.highlighting()
    await world.settle()
    var again = try jobPendingFixture(revision: 3)
    again.lastAttempt = JobLastAttempt(
      attempt: JobAttempt(1), holder: try UserId(holder), endedAt: "2026-11-04T00:00:20Z",
      error: JobError("busy"), failureClass: .transient)
    try await world.announce(
      .jobRunning(jobRunningFixture(revision: 2)), .jobPending(again),
      .jobRunning(jobRunningFixture(revision: 4, attempt: 2)))
    #expect(!following.hasEnded)
    try await world.announce(.jobComplete(jobCompleteFixture(revision: 5)))
    #expect(
      following.said == ["pending 1", "running 2", "pending 3", "running 4", "complete 5"])
  }
}

// Whoever has a job may need days for it, and one that waits may wait as long for somebody to take
// it.
@Test func aFollowerWaitsForAsLongAsItsJobDoesAndAsksForNothing() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    let following = try world.highlighting()
    let monthMs = 30 * 24 * 3600 * 1000
    await world.pass(monthMs)
    try await world.announce(.jobRunning(jobRunningFixture(revision: 2)))
    await world.pass(monthMs)
    #expect(world.asked == [created])
    #expect(world.clock.wakes.isEmpty, "nothing of it waits for a time")
    try await world.announce(.jobComplete(jobCompleteFixture(revision: 3)))
    #expect(following.said == ["pending 1", "running 2", "complete 3"])
  }
}

@Test func aRefusedAnnouncementHasTheStatusAskedForOnceTheJobIsNamed() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(
      on: thread, statuses: .jobRunning(try jobRunningFixture(revision: 2)),
      .jobComplete(try jobCompleteFixture(revision: 3)))
    world.meet(Operations.jobCreate, .late(1000))
    world.meet(Operations.jobStatusRequested, .late(1000), .late(1000))
    let following = try world.highlighting()
    await world.settle()
    world.probe.deliver(refusedAnnouncement)
    world.probe.deliver(refusedAnnouncement)
    await world.settle()
    #expect(world.asked == [created])
    await world.pass(1000)
    #expect(world.asked == [created, statusAsked], "both have it ask once")

    // What comes while one ask is unanswered has it ask once more, after it.
    world.probe.deliver(refusedAnnouncement)
    world.probe.deliver(refusedAnnouncement)
    await world.pass(999)
    #expect(world.asked == [created, statusAsked])
    await world.pass(1001)
    #expect(world.asked == [created, statusAsked, statusAsked])
    #expect(following.said == ["pending 1", "running 2", "complete 3"])
  }
}

@Test func anAskThatFailsWithACodeTheFollowRuleNamesIsMadeAgainAfterTheClientsWait() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(
      on: thread, timing: ClientTiming(jobAskAgainMs: 17_000),
      statuses: .jobComplete(try jobCompleteFixture()))
    world.meet(Operations.jobStatusRequested, .refused(nobodyConnected))
    let following = try world.highlighting()
    await world.settle()
    await world.reopen()
    await world.pass(16_999)
    #expect(world.asked == [created, statusAsked])
    await world.pass(1)
    #expect(world.asked == [created, statusAsked, statusAsked])
    #expect(following.said == ["pending 1", "complete 3"])
  }
}

@Test func aStreamThatOpensAgainEndsTheWaitToAskAgain() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(
      on: thread, statuses: .jobRunning(try jobRunningFixture(revision: 2)))
    world.meet(Operations.jobStatusRequested, .refused(nobodyConnected))
    let following = try world.highlighting()
    await world.settle()
    await world.reopen()
    await world.reopen()
    #expect(world.asked == [created, statusAsked, statusAsked])
    #expect(following.said == ["pending 1", "running 2"])
    await world.pass(10 * ClientTiming().jobAskAgainMs)
    #expect(world.asked.count == 3)
  }
}

@Test func anAskThatFailsWithAnyOtherCodeEndsTheFollowerWithItAndNotTheJob() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    world.meet(
      Operations.jobStatusRequested, .refused(BusRequestError(.busRejected, "not for you")))
    let following = try world.highlighting()
    await world.settle()
    await world.reopen()
    #expect(following.said == ["pending 1"])
    #expect(following.code == .busRequest(.busRejected))
    await world.pass(10 * ClientTiming().jobAskAgainMs)
    #expect(world.asked == [created, statusAsked], "it says nothing of the job")
  }
}

@Test func theQueueLettingGoOfTheJobHasItsStatusAskedForWhichEndsTheFollower() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    world.meet(
      Operations.jobStatusRequested, .refused(BusRequestError(.busNotFound, "no such job")))
    let following = try world.highlighting()
    await world.settle()
    await world.letGo("job-2")
    #expect(world.asked == [created])
    await world.letGo("job-1")
    #expect(world.asked == [created, statusAsked])
    #expect(following.code == .busRequest(.busNotFound))
  }
}

// A drop is noticed though it was over before the follower could see it, when its stream was not
// open as it began as when it was: what was published meanwhile never comes. A stream's first
// opening follows no drop.
@Test(arguments: [ConnectionState.open, .connecting])
func aDropThatIsOverAtOnceHasTheStatusAskedForAndTheFirstOpeningDoesNot(began: ConnectionState)
  async throws
{
  try await onOneThread { thread in
    let world = try await FollowWorld(
      on: thread, statuses: .jobRunning(try jobRunningFixture(revision: 2)),
      .jobComplete(try jobCompleteFixture(revision: 3)))
    world.probe.state.set(began)
    let following = try world.highlighting()
    await world.settle()
    if began != .open { world.probe.state.set(.open) }
    await world.settle()
    #expect(world.asked == [created])
    await world.reopen()
    #expect(world.asked == [created, statusAsked])
    #expect(world.probe.calls.last?.payload == ["jobId": .string("job-1")])
    await world.reopen()
    #expect(following.said == ["pending 1", "running 2", "complete 3"])
  }
}

@Test func aDropBeforeTheJobIsNamedIsAskedAboutOnceItIs() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(
      on: thread, statuses: .jobComplete(try jobCompleteFixture()))
    world.meet(Operations.jobCreate, .late(1000))
    let following = try world.highlighting()
    await world.settle()
    await world.reopen()
    #expect(world.asked == [created])
    await world.pass(1000)
    #expect(world.asked == [created, statusAsked])
    #expect(following.said == ["pending 1", "complete 3"])
  }
}

/// What a follower may be doing as it is let go of.
enum FollowerWaits: CaseIterable {
  case forItsJob, forAnAnswer, toAskAgain
}

@Test(arguments: FollowerWaits.allCases)
func aFollowerLetGoOfAsksNothingMoreAndLeavesNothingWaiting(waits: FollowerWaits) async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    switch waits {
    case .forItsJob: world.meet(Operations.jobCreate, .never)
    case .forAnAnswer: world.meet(Operations.jobStatusRequested, .never)
    case .toAskAgain: world.meet(Operations.jobStatusRequested, .refused(nobodyConnected))
    }
    let following = try world.highlighting()
    await world.settle()
    await world.reopen()
    let asked = world.asked
    #expect(asked.count == (waits == .forItsJob ? 1 : 2))

    following.letGo()
    await world.settle()
    #expect(following.hasEnded)
    #expect(world.clock.wakes.isEmpty)
    await world.reopen()
    try await world.announce(.jobComplete(jobCompleteFixture()))
    await world.pass(3_600_000)
    #expect(world.asked == asked, "and nothing is said of the job")
  }
}

@Test func aClientThatClosesEndsWhatFollowsItsJobs() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    let following = try world.highlighting()
    await world.settle()
    world.client.dispose()
    await world.settle()
    #expect(following.said == ["pending 1"])
    #expect(following.code == .busRequest(.busClosed))
  }
}

@Test func aJobTheQueueWouldNotHaveIsTheEndOfItsDelegation() async throws {
  try await onOneThread { thread in
    let world = try await FollowWorld(on: thread)
    world.meet(
      Operations.jobCreate, .refused(BusRequestError(.busRejected, "no such resource")))
    let following = try world.highlighting()
    await world.settle()
    #expect(following.said == [])
    #expect((following.failure as? BusRequestError)?.description == "no such resource")
  }
}
