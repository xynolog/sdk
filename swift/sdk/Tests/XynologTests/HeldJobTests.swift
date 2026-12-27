import Foundation
import Testing

@testable import Xynolog
@testable import XynologTesting

// What a worker's code says of the job it holds (protocol/contract/WORKER-CONTRACT.md), and what
// its worker says for it.

/// The end of `job`'s first attempt, as the wire carries it.
private func end(of job: String = "job-1", _ outcome: String, _ more: [String: JSONValue] = [:])
  -> [String: JSONValue]
{
  ["jobId": .string(job), "attempt": .number(1), "outcome": .string(outcome)]
    .merging(more) { _, more in more }
}

@Test func aHeldJobSaysWhatItReachedAndItsEndByItsJobAndItsAttempt() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer(jobRunningFixture(attempt: 2))
    let claims = try world.claims()
    let job = try await claims.holdsMark()
    let cursor = UnitCursor(next: 1200, size: 800, found: 4, emitted: 3, errors: 0)

    try await job.progress(JobProgress(percentage: 40))
    try await job.checkpoint(
      JobCheckpoint(completedUnits: ["Person"], unitCursors: ["Place": cursor]))
    try await job.complete(found(9))

    #expect(
      world.sent("job:report-progress") == [
        try stated(#"{"jobId": "job-1", "attempt": 2, "progress": {"percentage": 40}}"#)
      ])
    #expect(
      world.sent("job:checkpoint") == [
        try stated(
          """
          {"jobId": "job-1", "attempt": 2, "completedUnits": ["Person"],
           "unitCursors": {
             "Place": {"next": 1200, "size": 800, "found": 4, "emitted": 3, "errors": 0}}}
          """)
      ])
    #expect(
      world.ends == [
        try stated(
          #"{"jobId": "job-1", "attempt": 2, "outcome": "completed", "result": {"found": 9}}"#)
      ])
    #expect(
      world.order.dropFirst(2).prefix(3)
        == ["job:report-progress", "job:checkpoint", "job:settle"])
  }
}

/// A `yield` job's params as the queue has them: what it makes, without what from.
private let generation: [String: JSONValue] = [
  "yields": .string("resource"), "title": .string("A summary"),
  "storageUri": .string("file://summary.md"),
]

// WORKER-CONTRACT R1: what a `yield` job makes its resource from stands beside the job in the
// claim's answer, and is held with its params.
@Test func aYieldJobIsHeldWithTheContextThatCameBesideIt() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let context = try contextFixture()
    try world.offer(jobRunningFixture(type: .yield, params: generation), context: context)
    let claims = try world.claims()
    let job = try #require(try await claims.holds() as? any HeldYieldJob)

    #expect(try job.params.rest["context"] == .object(wirePayload(context)))
    guard case .generationJobParams(let makes) = job.description else {
      Issue.record("\(job.description)")
      return
    }
    #expect(makes.context == context)
    #expect(makes.title == "A summary")
    try await job.complete(
      .yieldJobDone(YieldJobDone(truncated: false, citations: 2, citationsDropped: 1)))
    #expect(
      world.ends == [
        end(
          "completed",
          [
            "result": .object([
              "truncated": .bool(false), "citations": .number(2), "citationsDropped": .number(1),
            ])
          ])
      ])
  }
}

// WORKER-CONTRACT R3.
@Test func aJobWhoseParamsAreNotItsJobTypesIsFailedAtOnceAndNeverHandedOut() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    var untitled = generation
    untitled.removeValue(forKey: "title")
    let dense: [String: JSONValue] = [
      "motivation": .string("highlighting"), "density": .string("many"),
    ]
    try world.offer(
      jobRunningFixture("job-1", type: .yield, params: untitled), context: contextFixture())
    try world.offer(jobRunningFixture("job-2", params: dense))
    // The queue gives what it is made from, or it cannot be made.
    try world.offer(jobRunningFixture("job-3", type: .yield, params: generation))
    try world.offer("job-4")
    let claims = try world.claims()

    let job = try await claims.holds("job-4")

    #expect(world.claims.count == 4, "it goes on claiming after each")
    func failed(_ job: String, _ error: String) -> [String: JSONValue] {
      end(of: job, "failed", ["error": .string(error), "failureClass": .string("deterministic")])
    }
    #expect(
      world.ends == [
        failed(
          "job-1", "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`"),
        failed(
          "job-2",
          "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed"
        ),
        failed(
          "job-3", "the params of a `yield` job are not `YieldJobParams`'s: it has no `context`"),
      ])
    #expect(claims.refusals == [], "none is a refusal")
    #expect(!job.settled)
  }
}

// WORKER-CONTRACT L8.
@Test func eachCallOfAHeldJobSaysTheInstrumentItWasGivenAndTheJobKeepsNone() async throws {
  try await onOneThread { thread in
    func used(_ name: String) -> [Instrument] { [Instrument(name: name)] }
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1", "job-2", "job-3", "job-4")
    let claims = try world.claims()

    let job = try await claims.holdsMark("job-1")
    try await job.progress(JobProgress(percentage: 40))
    try await job.checkpoint(JobCheckpoint(completedUnits: ["Person"]))
    let given: [(id: String, instrument: [Instrument]?)] = [
      ("ann-1", used("a")), ("ann-2", nil), ("ann-3", []),
    ]
    for (id, instrument) in given {
      try await job.commit(
        resourceId: job.resourceId, annotations: [highlightFixture(id)], instrument: instrument)
    }
    try await job.complete(found(3))
    try await claims.holdsMark("job-2").complete(found(0), instrument: used("b"))
    try await claims.holds("job-3").fail(
      "the model timed out", failure: nil, instrument: used("c"))
    try await claims.holds("job-4").release(nil, instrument: used("d"))

    let ofTheJob = ["job:report-progress", "job:checkpoint", "mark:commit", "job:settle"]
    let said = world.probe.calls.filter { ofTheJob.contains($0.name) }
    #expect(
      said.map(\.name) == [
        "job:report-progress", "job:checkpoint", "mark:commit", "mark:commit", "mark:commit",
        "job:settle", "job:settle", "job:settle", "job:settle",
      ])
    #expect(
      try said.map { try $0.payload["instrument"].map { try decoded([Instrument].self, $0) } }
        == [nil, nil, used("a"), nil, [], nil, used("b"), used("c"), used("d")])
  }
}

@Test func aFailureAndAReleaseSayWhatWasReached() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1", "job-2")
    let claims = try world.claims()
    let units: [String: JSONValue] = ["completedUnits": .array([.string("Person")])]

    try await claims.holds("job-1").fail(
      "the answer was withheld",
      failure: JobFailure(completedUnits: ["Person"], failureClass: .withheld))
    try await claims.holds("job-2").release(JobReached(completedUnits: ["Person"]))

    #expect(
      world.ends == [
        end(
          "failed",
          units.merging([
            "error": .string("the answer was withheld"), "failureClass": .string("withheld"),
          ]) { $1 }),
        end(of: "job-2", "released", units),
      ])
  }
}

// WORKER-CONTRACT L4: an error is cut to the longest its schema allows, by whole characters.
@Test func anErrorLongerThanItsSchemaAllowsIsCutToItsLongest() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1")
    let claims = try world.claims()

    try await claims.holds().fail(String(repeating: "\u{1F9EC}", count: 2001), failure: nil)

    let error = try required(try #require(world.ends.first), "error").text
    #expect(error == String(repeating: "\u{1F9EC}", count: 2000))
  }
}

// WORKER-CONTRACT L5: work that is done is not lost because nobody could write that it is.
@Test func anEndIsSaidUntilItIsAnsweredAndTheJobIsHeldUntilThen() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    world.meet(Operations.jobSettle, .refused(nobodyConnected), .never)
    try world.offer("job-1")
    let claims = try world.claims()
    let job = try await claims.holdsMark()
    let again = ClientTiming().jobAskAgainMs

    let ending = Pending { try await job.complete(found(9)) }
    await world.settle()
    #expect(job.settled)
    #expect(job.cancelled.value == false)
    try await world.announce(.jobPending(jobPendingFixture("job-9")))
    #expect(world.claims.count == 1, "it holds the job still")
    await world.pass(again - 1)
    #expect(world.ends.count == 1)
    await world.pass(1)
    #expect(world.ends.count == 2)
    await world.pass(Timings.jobClaimTimeoutMs + again - 1)
    #expect((world.ends.count, world.claims.count) == (2, 1))
    #expect(claims.claims.vitals.activeJob != nil)
    #expect(ending.outcome == nil)
    await world.pass(1)

    #expect(try ending.outcome?.get().accepted == true)
    #expect(world.ends.count == 3)
    #expect(Set(world.ends).count == 1, "each says the same")
    #expect(world.claims.count == 2)
  }
}

// WORKER-CONTRACT L6: an end the queue refuses as it was said is said once more as a failure with an
// error alone, and its call is told of the refusal.
@Test func anEndTheQueueRefusesIsSaidOnceMoreAsAFailure() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let refusal = Fate.refused(BusRequestError(.busRejected, "no such category"))
    world.meet(Operations.jobSettle, refusal, .asUsual, refusal, refusal)
    try world.offer("job-1", "job-2")
    let claims = try world.claims()
    let job = try await claims.holdsMark("job-1")

    let refused = Pending {
      try await job.complete(found(9), instrument: [Instrument(name: "a")])
    }
    let second = try await claims.holds("job-2")

    #expect((refused.failure as? BusRequestError)?.description == "no such category")
    #expect(refused.code == .busRequest(.busRejected))
    #expect(world.ends.last == end("failed", ["error": .string("no such category")]))
    #expect(world.claims.count == 2, "the attempt is over")

    // A failure keeps its own error, and one refused twice is over as well.
    let failure = JobFailure(completedUnits: ["Person"], failureClass: .withheld)
    let twice = Pending { try await second.fail("it was withheld", failure: failure) }
    await world.settle()
    #expect(twice.code == .busRequest(.busRejected))
    #expect(world.ends.last == end(of: "job-2", "failed", ["error": .string("it was withheld")]))
    #expect((world.ends.count, world.claims.count) == (4, 3))
  }
}

@Test func theEndOfAJobTheQueueDoesNotHaveIsOver() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    world.meet(Operations.jobSettle, .refused(BusRequestError(.busNotFound, "no such job")))
    try world.offer("job-1")
    let claims = try world.claims()
    let job = try await claims.holds()
    let ending = Pending { try await job.release() }
    await world.settle()
    #expect(ending.code == .busRequest(.busNotFound))
    #expect((world.ends.count, world.claims.count) == (1, 2))
  }
}

/// How the queue may say that the work on job-1 should stop.
enum StopSaid: CaseIterable {
  case asked, attemptIsAnothers, over, gone
}

// WORKER-CONTRACT X2, X3, X4.
@Test(arguments: StopSaid.allCases)
func theWorkIsSignalledWhenAStopIsAskedForOrItsAttemptIsOver(said: StopSaid) async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1")
    let claims = try world.claims()
    let job = try await claims.holds()
    func asked(_ job: String = "job-1", revision: Int) throws -> Job {
      var asked = try jobRunningFixture(job, revision: revision)
      asked.cancelRequested = try stopFixture()
      return .jobRunning(asked)
    }

    // Another job's stop, a report of its own, and a copy no later than one heard already.
    try await world.announce(asked("job-7", revision: 4))
    try await world.announce(.jobRunning(jobRunningFixture(revision: 3)))
    try await world.announce(asked(revision: 3))
    #expect(!job.cancelled.value)

    switch said {
    case .asked: try await world.announce(asked(revision: 4))
    case .attemptIsAnothers:
      try await world.announce(.jobRunning(jobRunningFixture(revision: 4, attempt: 2)))
    case .over:
      try await world.announce(
        .jobFailed(jobFailedFixture(revision: 4, error: "it took too long")))
    case .gone: await world.announce(["jobId": .string("job-1")])
    }
    #expect(job.cancelled.value)
    #expect(!job.settled, "its code ends it")
    #expect(try await job.release().accepted)
  }
}

@Test func theSignalOfAJobEndsAsItsAttemptDoes() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1")
    let claims = try world.claims()
    let job = try await claims.holds()
    let signals = Pending {
      var signals: [Bool] = []
      for await isCancelled in job.cancelled { signals.append(isCancelled) }
      return signals
    }
    await world.settle()
    #expect(signals.outcome == nil)
    try await job.release()
    await world.settle()
    #expect(try signals.outcome?.get() == [false])
  }
}

@Test func aJobAStopWasAskedForBeforeItWasTakenIsHandedOutCancelled() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    var asked = try jobRunningFixture()
    asked.cancelRequested = try stopFixture()
    try world.offer(asked)
    let claims = try world.claims()
    let job = try await claims.holds()
    #expect(job.cancelled.value)
    guard case .jobCancelled = try await job.release().job else {
      Issue.record("a job a stop was asked for is cancelled when it is given back")
      return
    }
  }
}

// WORKER-CONTRACT X1: a worker that may have missed an announcement asks how its job stands.
@Test func aWorkerWhoseStreamOpensAgainAsksHowTheJobItHoldsStands() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    let worker = Worker(accepts: try everything())
    try world.offer("job-1")
    let claims = world.claims(of: worker)
    let job = try await claims.holds()
    #expect(world.sent("job:status-requested") == [])

    world.probe.state.set(.reconnecting)
    await world.settle()
    var asked = try jobRunningFixture(revision: 4)
    asked.worker = worker.id
    asked.cancelRequested = try stopFixture()
    world.hold(asked)
    world.probe.state.set(.open)
    await world.settle()

    #expect(world.sent("job:status-requested") == [["jobId": .string("job-1")]])
    #expect(job.cancelled.value)
    #expect(world.claims.count == 1)
  }
}

@Test func theQuestionHowAJobStandsIsAskedAgainWhereNobodyCouldAnswerAndAJobThatIsGoneIsOver()
  async throws
{
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1")
    let claims = try world.claims()
    let job = try await claims.holds()
    world.meet(
      Operations.jobStatusRequested, .refused(nobodyConnected),
      .refused(BusRequestError(.busNotFound, "no such job")))
    world.probe.deliver(refusedAnnouncement)
    await world.settle()
    #expect(!job.cancelled.value)
    await world.pass(ClientTiming().jobAskAgainMs)
    #expect(world.sent("job:status-requested").count == 2)
    #expect(job.cancelled.value)
  }
}

// Code that lets go of a job without ending it has not done it. It is failed, of no class, and the
// job's budget says whether it is tried again.
@Test func aHeldJobLetGoOfWithoutAnEndIsFailedAndTheWorkerClaimsAgain() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1")
    let claims = try world.claims()
    var job: (any HeldJob)? = try await claims.holds()
    await world.settle()
    #expect(job?.settled == false)
    #expect(world.ends == [])

    job = nil
    await world.settle()

    #expect(
      world.ends == [
        end("failed", ["error": .string("The worker let go of the job without settling it")])
      ])
    #expect(world.claims.count == 2)
  }
}

@Test func aJobThatWasEndedSaysNothingMoreWhenItsCodeLetsGoOfIt() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1")
    let claims = try world.claims()
    try await claims.holdsMark().complete(found(0))
    await world.settle()
    #expect(world.ends == [end("completed", ["result": .object(["found": .number(0)])])])
  }
}

// A caller that no longer waits for the answer has ended its job all the same: the worker says it.
@Test func anEndWhoseCallerWaitsNoLongerIsSaidAllTheSame() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    world.meet(Operations.jobSettle, .refused(nobodyConnected))
    try world.offer("job-1")
    let claims = try world.claims()
    let job = try await claims.holdsMark()
    let ending = Pending { try await job.complete(found(0)) }
    await world.settle()

    ending.cancel()
    await world.settle()
    #expect(ending.failure is CancellationError)

    await world.pass(ClientTiming().jobAskAgainMs)
    #expect(
      world.ends
        == Array(repeating: end("completed", ["result": .object(["found": .number(0)])]), count: 2))
    #expect(world.claims.count == 2)
  }
}

@Test func aJobIsEndedOnceAndSaysNothingAfterIt() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1")
    let claims = try world.claims()
    let job = try await claims.holdsMark()
    try await job.release()
    let refused: [(channel: String, call: Pending<Void>)] = [
      ("job:settle", Pending { _ = try await job.complete(found(0)) }),
      ("job:settle", Pending { _ = try await job.release() }),
      ("job:report-progress", Pending { try await job.progress(JobProgress(percentage: 1)) }),
      ("job:checkpoint", Pending { try await job.checkpoint(JobCheckpoint(completedUnits: [])) }),
      (
        "mark:commit", Pending { try await job.commit(resourceId: job.resourceId, annotations: []) }
      ),
    ]
    await world.settle()
    for (channel, call) in refused {
      #expect(
        call.failure.map { String(describing: $0) }
          == "Job job-1 is already settled: it cannot say \(channel)")
    }
    #expect(world.ends == [end("released")])
  }
}

// ── Each job has a trace of its own (WORKER-CONTRACT T1) ────────────────

/// The trace a claim's reply arrives in, so the job's.
private let jobsTrace = TraceCarrier(
  traceparent: "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01")
/// A span the worker began for the job: of the job's trace, and not its carrier's span.
private let workersSpanForTheJob = TraceCarrier(
  traceparent: "00-0af7651916cd43dd8448eb211c80319c-00f067aa0ba902b7-01")
/// A span of the worker's code serving something else, in another trace.
private let workersSpanElsewhere = TraceCarrier(
  traceparent: "00-4bf92f3577b34da6a3ce929d0e0e4736-53995c3f42cd8ad8-01")

extension WorkerWorld {
  /// The trace each message on `channel` was sent in, an emit or a request.
  fileprivate func traces(of channel: String) -> [TraceCarrier?] {
    (probe.traces + probe.requestTraces).filter { $0.channel == channel }.map(\.trace)
  }
}

/// The id of the trace `carrier` states.
private func traceId(_ carrier: TraceCarrier) -> Substring {
  carrier.traceparent.split(separator: "-")[1]
}

/// What a held job sends up to its completion with its code in `sentFrom`'s span, or in none.
private func sentByAHeldJob(from sentFrom: TraceCarrier?) async throws -> [SentTrace] {
  var sent: [SentTrace] = []
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    world.probe.answerIn(jobsTrace)
    try world.offer("job-1")
    let claims = try world.claims()
    let job = try await claims.holdsMark()
    #expect(job.trace == jobsTrace)
    try await continuing(sentFrom) {
      try await job.progress(JobProgress(percentage: 50))
      try await job.checkpoint(JobCheckpoint(completedUnits: ["unit-1"]))
      try await job.commit(
        resourceId: job.resourceId, annotations: [highlightFixture("ann-1")])
      _ = try await job.complete(found(1))
    }
    await world.settle()
    #expect(world.traces(of: "job:claim") == [nil, nil], "a claim is made in no trace")
    #expect(world.traces(of: "job:register-workers") == [nil])
    let ofTheJob = ["mark:commit", "job:settle"]
    sent =
      world.probe.traces + world.probe.requestTraces.filter { ofTheJob.contains($0.channel) }
  }
  return sent
}

private let heldJobsMessages = [
  "job:report-progress", "job:checkpoint", "mark:commit", "job:settle",
]

@Test func aHeldJobSendsEachMessageAsAChildOfASpanOfItsOwnTraceItsCodeIsIn() async throws {
  let sent = try await sentByAHeldJob(from: workersSpanForTheJob)
  #expect(sent == heldJobsMessages.map { SentTrace(channel: $0, trace: workersSpanForTheJob) })
}

@Test(arguments: [workersSpanElsewhere, nil])
func aHeldJobSendsEachMessageInItsOwnTraceFromCodeInAnotherOrNone(_ sentFrom: TraceCarrier?)
  async throws
{
  let sent = try await sentByAHeldJob(from: sentFrom)
  #expect(sent == heldJobsMessages.map { SentTrace(channel: $0, trace: jobsTrace) })
}

@Test func aClaimIsMadeInNoTraceWhereverItsClaimsAreReadAndTheJobBeforeItWasEnded() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1", "job-2")
    let claims = try world.claims()
    let first = try await continuing(workersSpanElsewhere) { try await claims.holds("job-1") }
    try await continuing(workersSpanElsewhere) {
      _ = try await first.fail("kaboom", failure: nil)
    }
    let second = try await claims.holds("job-2")
    try await continuing(workersSpanElsewhere) { _ = try await second.release() }
    await world.settle()
    #expect(world.traces(of: "job:register-workers") == [nil])
    #expect(world.traces(of: "job:claim") == [nil, nil, nil])
    #expect(
      world.traces(of: "job:settle").map { $0.map { String(traceId($0)) } }
        == [String(traceId(first.trace)), String(traceId(second.trace))],
      "each is ended in its own trace")
  }
}

@Test func aJobWhoseReplyArrivedInNoTraceHasOneOfItsOwn() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    try world.offer("job-1", "job-2")
    let claims = try world.claims()
    let first = try await claims.holds("job-1")
    #expect(
      try first.trace.traceparent.wholeMatch(of: Regex("00-[0-9a-f]{32}-[0-9a-f]{16}-00")) != nil)
    try await first.release()
    let second = try await claims.holds("job-2")
    #expect(traceId(second.trace) != traceId(first.trace), "each job's own")
  }
}

@Test func whatAWorkerSaysOfAJobForItsCodeIsSaidInTheJobsTrace() async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    world.probe.answerIn(jobsTrace)
    try world.offer(
      jobRunningFixture(
        "job-1", params: ["motivation": .string("highlighting"), "density": .string("many")]))
    try world.offer("job-2", "job-3")
    let claims = try world.claims()
    // Its params are not its type's, so it is failed.
    var second: (any HeldJob)? = try await claims.holds("job-2")
    #expect(second?.trace == jobsTrace)
    #expect(world.traces(of: "job:settle") == [jobsTrace])

    world.probe.deliver(refusedAnnouncement)
    await world.settle()
    #expect(world.traces(of: "job:status-requested") == [jobsTrace])

    // Its code lets go of it, in another span.
    await continuing(workersSpanElsewhere) { second = nil }
    let third = try await claims.holds("job-3")
    #expect(world.traces(of: "job:settle") == [jobsTrace, jobsTrace])

    await continuing(workersSpanElsewhere) { await claims.claims.stop() }
    #expect(world.traces(of: "job:settle") == [jobsTrace, jobsTrace, jobsTrace])
    #expect(third.settled)
  }
}
