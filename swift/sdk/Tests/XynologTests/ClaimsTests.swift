import Foundation
import Testing

@testable import Xynolog
@testable import XynologTesting

// A client says which workers it runs, and each claims when it is idle
// (protocol/contract/WORKER-CONTRACT.md). Each test runs on one thread, and moves the clock itself.

private let taggingParams: [String: JSONValue] = [
  "motivation": .string("tagging"), "schemaId": .string("schema-1"),
  "categories": .array([.string("Fact")]),
]

@Test func aWorkerSaysNothingUntilItsClaimsAreRead() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let claims = try world.claims()
    await world.settle()
    #expect(world.order == [])
    withExtendedLifetime(claims) {}
  }
}

@Test func aClientListsAWorkerAsItIsAndTheWorkerClaimsByItsId() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    var job = try jobRunningFixture(
      attempt: 4, params: ["motivation": .string("highlighting"), "density": .number(3)])
    let cursor = UnitCursor(next: 1200, size: 800, found: 4, emitted: 3, errors: 0)
    job.metadata.retryCount = 1
    job.metadata.maxRetries = 3
    job.metadata.completedUnits = ["Person"]
    job.metadata.unitCursors = ["Place": cursor]
    try world.offer(job)
    let worker = Worker(
      accepts: [try marks("highlighting")],
      engine: Engine(provider: .anthropic, model: "a-model"),
      limits: InferenceLimits(contextTokens: 200_000, maxOutputTokens: 8000))
    let claims = world.claims(of: worker)

    let held = try await claims.holds()

    let client = try required(try #require(world.lists.first), "client").text
    #expect(
      world.lists == [
        try stated(
          """
          {"client": "\(client)", "number": 1, "workers": [{
            "id": "\(worker.id.value)",
            "accepts": [{"jobType": "mark", "params": {"motivation": "highlighting"}}],
            "engine": {"provider": "anthropic", "model": "a-model"},
            "limits": {"contextTokens": 200000, "maxOutputTokens": 8000}}]}
          """)
      ])
    #expect(world.claims == [["worker": .string(worker.id.value)]])
    #expect(held.jobType == .mark)
    #expect(held.resourceId.value == "res-1")
    #expect(held.params == job.params)
    #expect((held.retryCount, held.maxRetries, held.attempt.value) == (1, 3, 4))
    #expect(held.completedUnits == ["Person"])
    #expect(held.unitCursors == ["Place": cursor])
    #expect(!held.cancelled.value)
    #expect(!held.settled)
  }
}

// WORKER-CONTRACT G1, G2: a client has one list, of every worker it was given, and all of them wait
// for its answer.
@Test func theWorkersOfAClientAreOneListAndNoneClaimsBeforeItIsAnswered() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    world.meet(Operations.jobRegisterWorkers, .never, .never)
    let workers = [Worker(accepts: try everything()), Worker(accepts: [try marks("tagging")])]
    let claims = workers.map { world.claims(of: $0) }
    for claims in claims { #expect(await claims.next() == nil) }
    // The list that was said as the first was read is unanswered, and the second worker is on the
    // one after it.
    #expect(world.lists.count == 1)

    await world.pass(2 * Timings.jobClaimTimeoutMs - 1)
    #expect(world.claims == [], "neither claims")
    #expect(try world.lists.map { try required($0, "number") } == [.number(1), .number(2)])
    #expect(try Set(world.lists.map { try required($0, "client").text }).count == 1)
    let listed = try decoded(
      JobRegisterWorkersCommand.self, .object(try #require(world.lists.last)))
    #expect(listed.workers.map(\.id) == workers.map(\.id), "each list is the whole of them")

    // The third is said after a wait, and answered, and each claims for itself.
    await world.pass(1 + ClientTiming().jobAskAgainMs)
    #expect(world.lists.count == 3)
    #expect(
      try Set(world.claims.map { try required($0, "worker").text })
        == Set(workers.map(\.id.value)))
    for claims in claims {
      #expect(claims.refusals.map(\.code) == [.busTimeout, .busTimeout])
      await claims.claims.stop()
    }
  }
}

@Test func anEnginesLimitsAreSaidInAListWhenTheyBecomeKnownAndWhenTheyChange() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let worker = Worker(accepts: try everything())
    let claims = world.claims(of: worker)
    #expect(await claims.next() == nil)
    for tokens in [200_000, 200_000, 100_000] {
      worker.setLimits(InferenceLimits(contextTokens: tokens, maxOutputTokens: 8000))
      await world.settle()
    }
    let said = try world.lists.map {
      try decoded(JobRegisterWorkersCommand.self, .object($0)).workers.first?.limits?.contextTokens
    }
    #expect(said == [nil, 200_000, 100_000])
    #expect(worker.limits?.contextTokens == 100_000)
  }
}

@Test func whatAnEarlierRunOfTheProgramLeftIsEndedBeforeAnybodyClaims() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    var left = try jobRunningFixture()
    left.worker = JobWorkerId("6f1c1a52-6a2f-4a7e-9d1c-0d6c1f7c2b11")
    world.hold(left)
    try world.offer("job-2")
    let claims = try world.claims()

    let job = try await claims.holds("job-2")

    #expect(world.order == ["job:register-workers", "job:settle", "job:claim"])
    #expect(
      world.ends == [
        try stated(
          """
          {"jobId": "job-1", "attempt": 1, "outcome": "failed", "failureClass": "transient",
           "error": "The program that was doing this job ended without saying how it went."}
          """)
      ])
    #expect(!job.settled)
  }
}

@Test func aClientWaitsForItsStreamToOpenBeforeItSaysAnything() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    world.probe.state.set(.connecting)
    try world.offer("job-1")
    let claims = try world.claims()
    #expect(await claims.next() == nil)
    #expect(world.order == [])

    world.probe.state.set(.open)
    let job = try await claims.holds()
    #expect((world.lists.count, world.claims.count) == (1, 1))
    #expect(!job.settled)
  }
}

@Test func aWorkerClaimsAgainAsSoonAsAnEndIsAnsweredHoweverItEnded() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1", "job-2", "job-3")
    let claims = try world.claims()

    let completed = try await claims.holdsMark("job-1").complete(found(0))
    #expect(completed.accepted)
    guard case .jobComplete = completed.job else {
      Issue.record("\(completed.job)")
      return
    }
    let second = try await claims.holds("job-2")
    #expect(world.claims.count == 2)

    let failed = try await second.fail("kaboom", failure: nil)
    guard case .jobFailed(let job) = failed.job else {
      Issue.record("\(failed.job)")
      return
    }
    #expect(job.error == JobError("kaboom"))
    let third = try await claims.holds("job-3")
    #expect(world.claims.count == 3)

    let released = try await third.release()
    guard case .jobPending(let job) = released.job else {
      Issue.record("\(released.job)")
      return
    }
    #expect(job.lastAttempt?.attempt == JobAttempt(1), "it waits for somebody again")
    await world.settle()
    #expect(world.claims.count == 4, "the end asks, and is told nothing is pending")
    #expect(claims.refusals == [])
  }
}

// An end that comes too late is answered all the same, and the worker goes on: it is no failure.
@Test func anEndTheQueueDidNotTakeIsAnAnswerAndCountsAsNoCompletion() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1")
    let claims = try world.claims()
    let job = try await claims.holdsMark()
    let anothers = Job.jobRunning(try jobRunningFixture(revision: 5, attempt: 2))
    world.meet(
      Operations.jobSettle,
      .answered(
        try wirePayload(JobSettleResult(response: JobReply(accepted: false, job: anothers)))))

    let reply = try await job.complete(found(0))

    #expect(reply == JobReply(accepted: false, job: anothers))
    await world.settle()
    #expect(claims.claims.vitals.jobsCompleted == 0)
    #expect(world.claims.count == 2)
  }
}

@Test func anAnnouncementOfAJobItTakesMakesAnIdleWorkerClaimAndNoOtherDoes() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let worker = Worker(accepts: [try marks("tagging")])
    let claims = world.claims(of: worker)
    #expect(await claims.next() == nil)
    #expect(world.claims.count == 1, "the first claim, answered with nothing pending")

    try await world.announce(.jobPending(jobPendingFixture()))
    var somebodys = try jobRunningFixture("job-5", params: taggingParams)
    try await world.announce(.jobRunning(somebodys))
    somebodys.worker = JobWorkerId("somebody-elses")
    try await world.announce(.jobRunning(somebodys))
    await world.announce(["jobId": .string("job-5")])
    #expect(
      world.claims.count == 1,
      "no round trip for a job this worker does not take, or that is somebody's")

    // It states less than the spec has a tagging job state, so this SDK could not type it.
    await world.announce(
      try stated(
        """
        {"jobId": "job-9", "job": {"status": "pending", "metadata": {"type": "mark"},
         "params": {"motivation": "tagging"}}}
        """))
    #expect(world.claims.count == 2)

    // It is said to hold a job it never heard of: the claim's answer was lost.
    try world.offer(jobRunningFixture(params: taggingParams))
    var itsOwn = try jobRunningFixture(params: taggingParams)
    itsOwn.worker = worker.id
    try await world.announce(.jobRunning(itsOwn))
    #expect(world.claims.count == 3)
    _ = try await claims.holds()
  }
}

@Test func anAnnouncementWhileAJobIsHeldCausesNoClaimAndTheEndDoes() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1")
    let claims = try world.claims()
    let job = try await claims.holdsMark()

    try await world.announce(.jobPending(jobPendingFixture("job-9")))
    #expect(world.claims.count == 1, "no claim while holding a job")

    try await job.complete(found(0))
    await world.settle()
    #expect(world.claims.count == 2)
  }
}

@Test(arguments: [false, true])
func whatIsHeardDuringAClaimInFlightEarnsExactlyOneMore(isRefused: Bool) async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    // The first claim's answer takes a while; every later one is prompt.
    world.meet(Operations.jobClaim, .late(50))
    let claims = try world.claims()
    #expect(await claims.next() == nil)
    #expect(world.claims.count == 1)

    // Two land while it is in flight: one bit, not a counter.
    for _ in 1...2 {
      world.probe.deliver(
        isRefused
          ? refusedAnnouncement : try announcementFixture(.jobPending(jobPendingFixture("job-9"))))
    }
    await world.settle()
    #expect(world.claims.count == 1)

    await world.pass(50)
    #expect(world.claims.count == 2, "exactly one more")
    await world.pass(200)
    #expect(world.claims.count == 2, "then nothing until the next idle moment")
  }
}

@Test func aRefusedAnnouncementIsStampedAsHeardAndWakesAnIdleWorker() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let claims = try world.claims(accepting: [try marks("tagging")])
    #expect(await claims.next() == nil)
    #expect(world.claims.count == 1, "the first claim, answered with nothing pending")
    #expect(claims.claims.vitals.lastQueuedEventAt == nil)

    // No filter can be compared with what cannot be read.
    try world.offer(jobRunningFixture(params: taggingParams))
    world.probe.deliver(refusedAnnouncement)
    let job = try await claims.holds()
    #expect(world.claims.count == 2, "it claims")
    #expect(claims.claims.vitals.lastQueuedEventAt != nil, "it was received")

    // It may have been of the job held, which is asked for.
    world.probe.deliver(refusedAnnouncement)
    await world.settle()
    #expect(world.claims.count == 2, "no claim while holding a job")
    #expect(world.sent("job:status-requested") == [["jobId": .string("job-1")]])
    #expect(!job.cancelled.value)
  }
}

@Test func theListIsSaidAgainWhenTheStreamOpensAgain() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let claims = try world.claims()
    #expect(await claims.next() == nil)
    #expect((world.lists.count, world.claims.count) == (1, 1))

    world.probe.state.set(.reconnecting)
    await world.settle()
    #expect((world.lists.count, world.claims.count) == (1, 1))
    world.probe.state.set(.open)
    await world.settle()
    #expect(
      (world.lists.count, world.claims.count) == (2, 2),
      "regaining it asks, once the list is answered")
  }
}

@Test func aRefusalIsHandedOutWithItsCodeAndNothingPendingIsNotOne() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    world.meet(
      Operations.jobClaim, .refused(BusRequestError(.busRejected, "the queue could not be read")))
    let claims = try world.claims()

    #expect(await claims.next() == nil)
    #expect(
      claims.refusals == [ClaimRefusal(code: .busRejected, message: "the queue could not be read")])
    await world.pass(ClientTiming().jobAskAgainMs)
    #expect(world.claims.count == 1, "it does not ask again by itself")

    // An empty queue is told to nobody.
    try await world.announce(.jobPending(jobPendingFixture()))
    try world.offer("job-1")
    try await world.announce(.jobPending(jobPendingFixture()))
    _ = try await claims.holds()
    #expect(world.claims.count == 3)
    #expect(claims.refusals.count == 1)
  }
}

// WORKER-CONTRACT C7: a queue that does not know the worker is told of it again. One that does not
// know it straight after that says why.
@Test func aQueueThatDoesNotKnowTheWorkerIsToldAgainAndASecondTimeIsARefusal() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let unknown = Fate.refused(BusRequestError(.busNotRegistered, "no such worker"))
    world.meet(Operations.jobClaim, unknown)
    try world.offer("job-1")
    let claims = try world.claims()

    let job = try await claims.holdsMark()
    #expect((world.lists.count, world.claims.count) == (2, 2))
    #expect(claims.refusals == [])

    world.meet(Operations.jobClaim, unknown, unknown)
    try await job.complete(found(0))
    await world.settle()
    #expect(claims.refusals.map(\.code) == [.busNotRegistered])
    #expect((world.lists.count, world.claims.count) == (3, 4))
  }
}

// WORKER-CONTRACT C9. A worker must not run what it cannot read, and must not stop claiming because
// of it.
@Test(arguments: ["id", "type", "params", "attempt", "metadata"])
func aReplyThatNamesNoJobIsRefusedNeverHeldAndTheNextAnnouncementClaims(missing: String)
  async throws
{
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    var job = try wirePayload(jobRunningFixture())
    if var metadata = try job["metadata"]?.object, metadata.removeValue(forKey: missing) != nil {
      job["metadata"] = .object(metadata)
    } else {
      job.removeValue(forKey: missing)
    }
    world.offer(reply: ["job": .object(job)])
    let claims = try world.claims()

    #expect(await claims.next() == nil)
    #expect(claims.refusals.count == 1)
    #expect(claims.refusals.first?.code == nil, "a failure of this worker's own, under no bus code")
    #expect(
      claims.refusals.first?.message.hasPrefix(
        "a payload on job:claimed is not that channel's: ") == true)

    try world.offer("job-1")
    try await world.announce(.jobPending(jobPendingFixture()))
    _ = try await claims.holds()
    #expect(world.claims.count == 2, "the worker is not left with a claim in flight")
  }
}

// WORKER-CONTRACT C10. A caller that must not wait the table's wait out states its own.
@Test func aClaimNobodyAnswersIsGivenUpAfterItsTimeoutReportedAndMadeAgain() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    world.meet(Operations.jobClaim, .never)
    let claims = try world.claims(ClaimOptions(jobClaimTimeoutMs: 20))
    #expect(await claims.next() == nil)
    await world.pass(19)
    #expect(claims.refusals == [])
    await world.pass(1)
    #expect(claims.refusals.map(\.code) == [.busTimeout])

    try world.offer("job-1")
    await world.pass(ClientTiming().jobAskAgainMs - 1)
    #expect(world.claims.count == 1)
    await world.pass(1)
    #expect(world.claims.count == 2, "after the wait before a client asks again")
    _ = try await claims.holds()
  }
}

@Test func aListNobodyTakesIsReportedAndSaidAgainAfterTheWaitBeforeAClientAsksAgain() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    world.meet(
      Operations.jobRegisterWorkers, .refused(nobodyConnected),
      .refused(BusRequestError(.busRejected, "no such engine")))
    let claims = try world.claims()
    #expect(await claims.next() == nil)
    #expect(claims.refusals.map(\.code) == [.busPeerUnavailable])
    await world.pass(ClientTiming().jobAskAgainMs - 1)
    #expect(world.lists.count == 1)
    await world.pass(1)
    #expect(claims.refusals.map(\.code) == [.busPeerUnavailable, .busRejected])
    await world.pass(10 * ClientTiming().jobAskAgainMs)
    #expect(
      (world.lists.count, world.claims.count) == (2, 0), "a refusal is no reason to ask again")
  }
}

@Test(arguments: jobClaimChannels)
func aStreamThatDoesNotNameWhatClaimingReadsCannotCarryAWorkersClaims(channel: String)
  async throws
{
  try await onOneThread { thread in
    let world = try await WorkerWorld(
      on: thread, channels: jobClaimChannels.filter { $0 != channel } + jobCommitChannels)
    let claims = try world.claims()

    #expect(await claims.next() == nil)

    #expect(claims.refusals.map(\.code) == [.busUnsubscribed])
    #expect(claims.refusals.first?.message.contains(channel) == true)
    #expect(world.order == [])
    // It has ended, so stopping it waits for nothing.
    await claims.claims.stop()
  }
}

@Test func theChannelsAWorkersStreamNamesAreTheRepliesItReadsAndTheAnnouncements() {
  let replies = replyChannelsFor([
    Operations.jobRegisterWorkers.request.name, Operations.jobClaim.request.name,
    Operations.jobSettle.request.name, Operations.jobStatusRequested.request.name,
  ])
  #expect(Set(jobClaimChannels) == Set(replies + [Channels.jobAnnounce.name]))
  #expect(jobClaimChannels.count == replies.count + 1)
}

// ── A worker that stops ─────────────────────────────────────────────────

/// The end of `job`, given back with nothing more to say of it.
private func givenBack(_ job: String) -> [String: JSONValue] {
  ["jobId": .string(job), "attempt": .number(1), "outcome": .string("released")]
}

// WORKER-CONTRACT Q1.
@Test func aWorkerThatStopsIsListedAsTakingNoneAndGivesBackTheJobItHolds() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1", "job-2")
    let claims = try world.claims(accepting: [try marks("highlighting")])
    let job = try await claims.holds()

    await claims.claims.stop()

    let last = try #require(world.lists.last)
    #expect(try required(last, "number") == .number(2))
    #expect(
      try required(last, "workers")
        == stated(
          """
          {"workers": [{"accepts": [{"jobType": "mark", "params": {"motivation": "highlighting"}}]}]}
          """)["workers"], "it is listed without the id it claims by")
    #expect(world.ends == [givenBack("job-1")])
    #expect(await claims.next() == nil, "the claiming has ended")
    // The work went on, and learns the job is not its to end.
    #expect(job.settled)
    let tooLate = Pending { try await job.fail("too late", failure: nil) }
    await world.settle()
    #expect(
      tooLate.failure.map { String(describing: $0) }
        == "Job job-1 is already settled: it cannot say job:settle")
    #expect((world.ends.count, world.claims.count) == (1, 1))
    // A second stop has nothing to do.
    await claims.claims.stop()
    #expect(world.lists.count == 2)
  }
}

@Test func claimsStoppedBeforeTheyAreReadNeverBegin() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let claims = try world.claims()
    await claims.claims.stop()
    #expect(await claims.next() == nil)
    #expect(world.order == [])
  }
}

@Test func aWorkerThatStopsWhileItClaimsGivesBackWhatItWasGiven() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    world.meet(Operations.jobClaim, .late(50))
    try world.offer("job-1")
    let claims = try world.claims()
    #expect(await claims.next() == nil)

    await claims.claims.stop()

    #expect(world.ends == [givenBack("job-1")])
    await world.pass(100)
    #expect(world.ends.count == 1)
  }
}

@Test func aWorkerThatStopsGivesBackAJobItsCodeNeverAskedFor() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let claims = try world.claims()
    #expect(await claims.next() == nil)
    try world.offer("job-1")
    try await world.announce(.jobPending(jobPendingFixture()))
    #expect(claims.claims.vitals.activeJob?.jobId.value == "job-1")

    await claims.claims.stop()

    #expect(world.ends == [givenBack("job-1")])
    #expect(await claims.next() == nil)
  }
}

@Test func aJobThatEndsAsItsWorkerStopsIsNotGivenBackAfterIt() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    // The list shows the job as held, and is answered once it is over.
    world.meet(Operations.jobRegisterWorkers, .asUsual, .late(50))
    try world.offer("job-1")
    let claims = try world.claims()
    let job = try await claims.holds()

    let stopping = Pending { await claims.claims.stop() }
    await world.pass(10)
    let reply = try await job.release()
    #expect(reply.accepted)
    #expect(stopping.outcome == nil)
    await world.pass(100)
    #expect(stopping.outcome != nil)
    #expect(world.ends == [givenBack("job-1")])
  }
}

@Test func aStopWaitsForTheEndThatIsBeingSaidAndSaysItOnceMoreAtMost() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1")
    world.meet(
      Operations.jobSettle, .refused(nobodyConnected), .refused(nobodyConnected),
      .refused(nobodyConnected))
    let claims = try world.claims()
    let job = try await claims.holdsMark()
    let ending = Pending { try await job.complete(found(0)) }
    await world.settle()
    #expect(world.ends.count == 1)

    let stopping = Pending { await claims.claims.stop() }
    await world.settle()

    #expect(stopping.outcome != nil)
    #expect(world.ends.count == 2)
    #expect(ending.code == .busRequest(.busClosed), "its worker says it at its next client")
  }
}

@Test func aStopNobodyAnswersIsOverOnceItHasWaitedAsLongAsAClaimDoes() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    world.meet(Operations.jobRegisterWorkers, .asUsual, .never)
    try world.offer("job-1")
    let claims = try world.claims()
    let job = try await claims.holds()
    let stopping = Pending { await claims.claims.stop() }
    await world.pass(Timings.jobClaimTimeoutMs - 1)
    #expect(stopping.outcome == nil)
    await world.pass(1)
    #expect(stopping.outcome != nil)
    #expect(world.ends == [], "the job is its worker's still")
    #expect(!job.settled)
  }
}

@Test func aWorkerWhoseClaimsAreLetGoOfLeavesTheJobInHandToItsCode() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1", "job-2")
    var claims: ReadClaims? = try world.claims()
    let job = try #require(try await claims?.holdsMark())

    claims = nil
    await world.settle()
    let last = try decoded(
      JobRegisterWorkersCommand.self, .object(try #require(world.lists.last)))
    #expect(last.workers.map(\.id) == [nil], "its client says at once that it takes none")
    #expect(world.ends == [])

    #expect(try await job.complete(found(0)).accepted)
    await world.settle()
    #expect(world.claims.count == 1, "and no other is claimed")
  }
}

// WORKER-CONTRACT L7: the job in hand is its worker's, and not its client's.
@Test func anEndAClosedClientCouldNotSayIsSaidByTheNextTheWorkerIsGivenTo() async throws {
  try await onOneThread { thread in
    let first = try await WorkerWorld(on: thread)
    try first.offer("job-1")
    first.meet(Operations.jobSettle, .refused(nobodyConnected))
    let worker = Worker(accepts: try everything())
    let claims = first.claims(of: worker)
    let job = try await claims.holdsMark()
    let ending = Pending { try await job.complete(found(9)) }
    await first.settle()

    first.client.dispose()
    await first.settle()

    #expect(ending.code == .busRequest(.busClosed))
    #expect(await claims.next() == nil)

    let second = try await WorkerWorld(on: thread)
    var stillRunning = try jobRunningFixture()
    stillRunning.worker = worker.id
    second.hold(stillRunning)
    try second.offer("job-2")
    let next = second.claims(of: worker)
    _ = try await next.holds("job-2")
    #expect(second.order == ["job:register-workers", "job:settle", "job:claim"])
    #expect(
      try required(try #require(second.ends.first), "result") == .object(["found": .number(9)]))
  }
}

@Test func aJobInHandGoesOnAtTheNextClientItsWorkerIsGivenTo() async throws {
  try await onOneThread { thread in
    let first = try await WorkerWorld(on: thread)
    try first.offer("job-1")
    let worker = Worker(accepts: try everything())
    let claims = first.claims(of: worker)
    let job = try await claims.holds()
    first.client.dispose()
    await first.settle()

    let saidToNobody = Pending { try await job.progress(JobProgress(percentage: 10)) }
    await first.settle()
    #expect(saidToNobody.code == .busRequest(.busClosed))

    let second = try await WorkerWorld(on: thread)
    var stillRunning = try jobRunningFixture()
    stillRunning.worker = worker.id
    second.hold(stillRunning)
    let next = second.claims(of: worker)
    #expect(await next.next() == nil, "the job is its code's already")
    // What was said of it while the worker had no client is not known.
    #expect(second.order == ["job:register-workers", "job:status-requested"])
    try await job.progress(JobProgress(percentage: 20))
    #expect(try await job.release().accepted)
    #expect(second.sent("job:report-progress").count == 1)
  }
}

@Test func aWorkerGivenToAnotherClientIsTakenFromTheFirst() async throws {
  try await onOneThread { thread in
    let first = try await WorkerWorld(on: thread)
    let second = try await WorkerWorld(on: thread)
    let worker = Worker(accepts: try everything())
    let claims = first.claims(of: worker)
    #expect(await claims.next() == nil)

    let next = second.claims(of: worker)
    #expect(await next.next() == nil)

    let over = Pending { await claims.claims.stop() }
    await first.settle()
    #expect(over.outcome != nil, "the claims at the first have ended")
    #expect(first.lists.count == 1, "of which nothing is said")
    try second.offer("job-1")
    try await first.announce(.jobPending(jobPendingFixture()))
    #expect(first.claims.count == 1)
    try await second.announce(.jobPending(jobPendingFixture()))
    _ = try await next.holds()
  }
}

// ── What a worker says of itself, and its stalls ────────────────────────

@Test func vitalsSayWhatTheWorkerHeardHoldsAndHasDone() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let claims = try world.claims()
    var vitals: WorkerVitals { claims.claims.vitals }
    #expect(
      vitals
        == WorkerVitals(
          lastQueuedEventAt: nil, lastClaimAt: nil, lastFinishedAt: nil, lastActivityAt: nil,
          activeJob: nil, jobsCompleted: 0))
    try world.offer("job-1", "job-2")
    let first = try await claims.holdsMark("job-1")
    #expect(vitals.lastQueuedEventAt == nil)
    #expect(vitals.lastClaimAt != nil)
    #expect(vitals.lastActivityAt == vitals.lastClaimAt)
    #expect(vitals.activeJob?.jobId.value == "job-1")
    #expect(vitals.activeJob?.type == .mark)
    #expect(vitals.activeJob?.since == vitals.lastClaimAt)
    #expect(vitals.lastFinishedAt == nil)

    try await first.complete(found(0))
    let second = try await claims.holds("job-2")
    #expect(vitals.jobsCompleted == 1)
    #expect(vitals.lastFinishedAt != nil)
    #expect(vitals.activeJob?.jobId.value == "job-2")

    try await world.announce(.jobPending(jobPendingFixture("job-9")))
    #expect(vitals.lastQueuedEventAt != nil, "one it hears of while it holds a job")
    try await second.fail("kaboom", failure: nil)
    await world.settle()
    #expect(vitals.activeJob == nil)
    #expect(vitals.jobsCompleted == 1, "a failure is no completion")
  }
}

/// Claims whose held job is stalled after 100 ms of silence, looked for every 10.
private let soonStalled = ClaimOptions(heldJobStallMs: 100, heldJobStallCheckMs: 10)

@Test func aHeldJobThatShowsNoActivityIsStalledOnceAndOneThatKeepsReportingIsNot() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1", "job-2")
    let claims = try world.claims(soonStalled)
    let first = try await claims.holds("job-1")
    for _ in 1...5 {
      await world.pass(60)
      try await first.progress(JobProgress(percentage: 1))
    }
    #expect(claims.stalls == [])
    try await first.checkpoint(JobCheckpoint(completedUnits: ["Person"]))
    await world.pass(100)
    #expect(claims.stalls == [], "it has been silent for no longer than it may")
    await world.pass(10)
    let stall = try #require(claims.stalls.first)
    #expect((stall.jobId.value, stall.jobType) == ("job-1", .mark))
    #expect((stall.silentForMs, stall.thresholdMs) == (110, 100))
    await world.pass(500)
    #expect(claims.stalls.count == 1, "it is reported once")
    #expect(!first.settled, "a stall ends nothing")

    try await first.release()
    let second = try await claims.holds("job-2")
    await world.pass(120)
    #expect(claims.stalls.map(\.jobId.value) == ["job-1", "job-2"])
    #expect(!second.settled)
  }
}

@Test func aHeldJobThatOnlyCommitsIsNotStalled() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1")
    let claims = try world.claims(soonStalled)
    let job = try await claims.holds()
    for id in ["ann-1", "ann-2", "ann-3"] {
      await world.pass(60)
      try await job.commit(resourceId: job.resourceId, annotations: [highlightFixture(id)])
    }
    #expect(claims.stalls == [])
  }
}

@Test func aJobWhoseEndWaitsForItsAnswerIsNeverStalledAndNorIsAnIdleWorker() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1")
    world.meet(Operations.jobSettle, .never)
    let claims = try world.claims(soonStalled)
    let job = try await claims.holdsMark()
    let ending = Pending { try await job.complete(found(0)) }
    await world.pass(1000)
    #expect(ending.outcome == nil)
    #expect(claims.stalls == [])
    await world.pass(Timings.jobClaimTimeoutMs + ClientTiming().jobAskAgainMs)
    #expect(ending.outcome != nil)
    await world.pass(1000)
    #expect(claims.stalls == [])
  }
}

// ── What is kept for a first listener ───────────────────────────────────

/// Every value `events` gives, to its end.
private func every<Value>(_ events: Events<Value>) async throws -> [Value] {
  var given: [Value] = []
  for try await value in events { given.append(value) }
  return given
}

@Test func claimsNobodyListenedToKeepTheLatestRefusalsForTheirFirstListener() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let kept = Timings.errorsKeptForFirstReaderCount
    let claims = world.client.job.claim(Worker(accepts: try everything()))
    let jobs = claims.makeAsyncIterator()
    let reading = spawn { await jobs.next() }
    for n in 1...(kept + 1) {
      world.meet(Operations.jobClaim, .refused(BusRequestError(.busRejected, "refusal \(n)")))
    }
    await world.settle()
    for _ in 1...kept { try await world.announce(.jobPending(jobPendingFixture())) }
    #expect(world.claims.count == kept + 1)

    let first = claims.refused()
    let second = claims.refused()
    world.meet(Operations.jobClaim, .refused(BusRequestError(.busRejected, "a later one")))
    try await world.announce(.jobPending(jobPendingFixture()))
    await claims.stop()

    let messages = try await every(first).map(\.message)
    #expect(messages == (2...(kept + 1)).map { "refusal \($0)" } + ["a later one"])
    #expect(try await every(second).map(\.message) == ["a later one"])
    #expect(try await every(claims.refused()) == [], "one who comes after the end hears nothing")
    #expect(await reading.value == nil)
  }
}

@Test func claimsNobodyListenedToKeepTheLatestStallsForTheirFirstListener() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let kept = Timings.errorsKeptForFirstReaderCount
    let claims = world.client.job.claim(Worker(accepts: try everything()), options: soonStalled)
    let jobs = claims.makeAsyncIterator()
    for n in 1...(kept + 1) {
      try world.offer("job-\(n)")
      if n > 1 { try await world.announce(.jobPending(jobPendingFixture())) }
      let job = try #require(await jobs.next())
      await world.pass(120)
      try await job.release()
      await world.settle()
    }
    let first = claims.stalled()
    await claims.stop()
    #expect(
      try await every(first).map(\.jobId.value) == (2...(kept + 1)).map { "job-\($0)" })
    #expect(try await every(claims.stalled()) == [], "one who comes after the end hears nothing")
  }
}

@Test func onlyTheFirstIteratorIsGivenTheJobs() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1")
    let claims = try world.claims()
    #expect(await claims.claims.makeAsyncIterator().next() == nil)
    #expect(world.order == [], "and it begins nothing")
    _ = try await claims.holds()
  }
}
