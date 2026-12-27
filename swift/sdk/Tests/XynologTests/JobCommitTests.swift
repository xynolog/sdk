import Foundation
import Testing

@testable import Xynolog
@testable import XynologTesting

// A held job commits for itself (protocol/contract/WORKER-CONTRACT.md § Committing annotations: A1,
// A4 and A5).

/// How long one sending of a commit waits for its answer. The commit has twice this.
private let commitTimeoutMs = 100
/// How long after a failure a commit is sent again, where it did not fail by waiting.
private let commitAgainMs = 60

/// A worker that holds job-1, whose commits meet `fates`, in turn.
private struct CommittingWorker {
  let world: WorkerWorld
  let claims: ReadClaims
  let job: any HeldMarkJob

  init(
    on thread: CaseExecutor, _ fates: Fate..., againMs: Int = commitAgainMs,
    channels: [String] = jobClaimChannels + jobCommitChannels
  ) async throws {
    world = try await WorkerWorld(on: thread, channels: channels)
    for fate in fates { world.meet(Operations.markCommit, fate) }
    try world.offer("job-1")
    claims = try world.claims(
      ClaimOptions(markCommitTimeoutMs: commitTimeoutMs, markCommitAgainMs: againMs))
    job = try await claims.holdsMark()
  }

  /// How many times a commit was sent.
  var sendings: Int { world.sent(Operations.markCommit.request.name).count }

  /// A commit of ann-1, begun.
  func commit() async -> Pending<Void> {
    let commit = Pending { [job] in
      try await job.commit(resourceId: job.resourceId, annotations: [highlightFixture("ann-1")])
    }
    await world.settle()
    return commit
  }
}

@Test func theChannelsAWorkersStreamNamesForItsCommitsAreACommitsReplies() {
  #expect(jobCommitChannels == ["mark:commit-ok", "mark:commit-failed"])
  #expect(jobCommitChannels == replyChannelsFor([Operations.markCommit.request.name]))
}

@Test func aCommitCitesTheJobAndIsEstablishedWhenTheRecordAcknowledgesItAndNotBefore()
  async throws
{
  try await onOneThread { thread in
    let worker = try await CommittingWorker(on: thread, .late(50))
    // A job commits on more than one resource: here, on one that is not its own.
    let elsewhere = try ResourceId("res-new")
    let batch = try ["ann-1", "ann-2"].map { try highlightFixture($0, of: "res-new") }
    let commit = Pending { [job = worker.job] in
      try await job.commit(resourceId: elsewhere, annotations: batch)
    }
    await worker.world.pass(49)
    #expect(commit.outcome == nil)
    #expect(
      worker.world.sent("mark:commit") == [
        [
          "jobId": .string("job-1"), "attempt": .number(1), "resourceId": .string("res-new"),
          "annotations": .array(try batch.map { .object(try wirePayload($0)) }),
        ]
      ])
    await worker.world.pass(1)
    #expect(commit.outcome != nil)
    #expect(commit.failure == nil)
    #expect(worker.sendings == 1)
    #expect(!worker.job.settled)
  }
}

@Test func aBatchOfNoAnnotationsIsNoCommit() async throws {
  try await onOneThread { thread in
    let worker = try await CommittingWorker(on: thread)
    try await worker.job.commit(resourceId: worker.job.resourceId, annotations: [])
    #expect(worker.sendings == 0)
  }
}

@Test func aCommitTheRecordRefusesFailsAtOnceWithTheRecordsReasonAndIsNotSentAgain()
  async throws
{
  try await onOneThread { thread in
    let refusal = BusRequestError(.busRejected, "the record could not append")
    let worker = try await CommittingWorker(on: thread, .refused(refusal))
    let commit = await worker.commit()
    #expect((commit.failure as? BusRequestError)?.description == refusal.description)
    await worker.world.pass(3 * commitTimeoutMs)
    #expect(worker.sendings == 1)
  }
}

@Test func aCommitNobodyAnswersIsSentAgainAtOnce() async throws {
  try await onOneThread { thread in
    let worker = try await CommittingWorker(on: thread, .never)
    let commit = await worker.commit()
    await worker.world.pass(commitTimeoutMs - 1)
    #expect(worker.sendings == 1)
    #expect(commit.outcome == nil)
    await worker.world.pass(1)
    #expect(commit.outcome != nil)
    #expect(commit.failure == nil)
    let sent = worker.world.sent("mark:commit")
    #expect(sent.count == 2)
    #expect(Set(sent).count == 1, "the same batch")
  }
}

@Test func aCommitNobodyEverAnswersFailsAsItsSecondSendingDid() async throws {
  try await onOneThread { thread in
    let worker = try await CommittingWorker(on: thread, .never, .never)
    let commit = await worker.commit()
    await worker.world.pass(2 * commitTimeoutMs - 1)
    #expect(commit.outcome == nil)
    await worker.world.pass(1)
    #expect(commit.code == .busRequest(.busTimeout))
    #expect(worker.sendings == 2)
  }
}

// An answer that cannot be read is no yes, and no refusal either.
@Test(arguments: [1, 2])
func aCommitAnsweredWithWhatCannotBeReadIsSentAgainOnce(unread: Int) async throws {
  try await onOneThread { thread in
    let unreadable = Fate.answered(["response": .object([:])])
    let worker = try await CommittingWorker(
      on: thread, unreadable, unread == 2 ? unreadable : .asUsual)
    let commit = await worker.commit()
    await worker.world.pass(commitAgainMs - 1)
    #expect(worker.sendings == 1)
    await worker.world.pass(1)
    #expect(worker.sendings == 2)
    #expect(commit.outcome != nil)
    #expect(commit.code == (unread == 2 ? .transport(.error) : nil))
  }
}

@Test func aCommitAnsweredTwiceWithWhatCannotBeReadFailsWhateverCameBetween() async throws {
  try await onOneThread { thread in
    let unreadable = Fate.answered(["response": .object([:])])
    let worker = try await CommittingWorker(
      on: thread, unreadable, .refused(nobodyConnected), unreadable)
    let commit = await worker.commit()
    await worker.world.pass(2 * commitAgainMs)
    #expect(commit.code == .transport(.error))
    #expect(worker.sendings == 3)
  }
}

@Test(arguments: BusRequestErrorCode.allCases)
func aCommitIsSentAgainAfterAFailureTheFollowRuleNamesAndAfterNoOther(code: BusRequestErrorCode)
  async throws
{
  try await onOneThread { thread in
    let worker = try await CommittingWorker(on: thread, .refused(BusRequestError(code, "refused")))
    let commit = await worker.commit()
    await worker.world.pass(commitAgainMs)
    let again = RetryContext.follow.retryable(
      status: nil, method: nil, keyed: false, code: RequestFailureCode(code))
    #expect(worker.sendings == (again ? 2 : 1))
    #expect(commit.outcome != nil)
    #expect((commit.failure == nil) == again)
  }
}

// The commit has 200 ms. Its sendings are `againMs` apart, and each fails as it is made.
@Test(arguments: [(60, 4), (199, 2), (200, 1)])
func aCommitIsOverWhenItsNextSendingWouldBeginAtTheEndOfItsTimeOrLater(
  againMs: Int, sendings: Int
) async throws {
  try await onOneThread { thread in
    let worker = try await CommittingWorker(on: thread, againMs: againMs)
    for sent in 1...sendings {
      worker.world.meet(
        Operations.markCommit, .refused(BusRequestError(.busPeerUnavailable, "sending \(sent)")))
    }
    let commit = await worker.commit()
    await worker.world.pass((sendings - 1) * againMs)
    #expect(
      (commit.failure as? BusRequestError)?.description == "sending \(sendings)",
      "it fails as its last sending did")
    #expect(worker.sendings == sendings)
  }
}

// A wait can end late, as on a machine that slept.
@Test func aCommitIsNotSentAgainWhenItsWaitEndsAfterItsTime() async throws {
  try await onOneThread { thread in
    let worker = try await CommittingWorker(on: thread, .refused(nobodyConnected))
    let commit = await worker.commit()
    worker.world.clock.advance(by: .milliseconds(2 * commitTimeoutMs))
    await worker.world.settle()
    #expect(commit.code == .busRequest(.busPeerUnavailable), "it fails as its last sending did")
    #expect(worker.sendings == 1)
  }
}

@Test func aSendingIsGivenNoMoreThanWhatIsLeftOfItsCommitsTime() async throws {
  try await onOneThread { thread in
    let refused = Fate.refused(nobodyConnected)
    let worker = try await CommittingWorker(on: thread, refused, refused, refused, .never)
    let commit = await worker.commit()
    // The fourth is sent at 180 of the commit's 200 ms.
    await worker.world.pass(3 * commitAgainMs)
    #expect(worker.sendings == 4)
    await worker.world.pass(2 * commitTimeoutMs - 3 * commitAgainMs)
    #expect(
      (commit.failure as? BusRequestError)?.description
        == "Bus request timed out after 20ms on mark:commit-ok")
  }
}

/// What ends the attempt of a job while a commit of it waits.
enum AttemptEnds: CaseIterable {
  case completed, failed, released, stopped
}

// WORKER-CONTRACT L9. The commit waits for its answer, or, `betweenTwo`, to be sent again.
@Test(arguments: AttemptEnds.allCases, [false, true])
func whatEndsAnAttemptDoesNotWaitForItsCommitWhichFailsAsClosed(
  ends: AttemptEnds, betweenTwo: Bool
) async throws {
  try await onOneThread { thread in
    let worker = try await CommittingWorker(
      on: thread, betweenTwo ? .refused(nobodyConnected) : .never)
    let commit = await worker.commit()
    #expect(commit.outcome == nil)

    switch ends {
    case .completed: try await worker.job.complete(found(1))
    case .failed: try await worker.job.fail("the model timed out", failure: nil)
    case .released: try await worker.job.release()
    case .stopped: await worker.claims.claims.stop()
    }
    await worker.world.settle()

    #expect(commit.code == .busRequest(.busClosed))
    #expect(worker.world.ends.count == 1)
    await worker.world.pass(3 * commitTimeoutMs)
    #expect(worker.sendings == 1, "it is not sent again")
  }
}

@Test(arguments: [false, true])
func aCommitItsCallerAbandonsIsNotSentAgainAndTheJobIsStillHeld(betweenTwo: Bool) async throws {
  try await onOneThread { thread in
    let worker = try await CommittingWorker(
      on: thread, betweenTwo ? .refused(nobodyConnected) : .never)
    let commit = await worker.commit()
    commit.cancel()
    await worker.world.settle()
    #expect(commit.failure is CancellationError)
    await worker.world.pass(3 * commitTimeoutMs)
    #expect(worker.sendings == 1)
    #expect(!worker.job.settled)
    #expect(worker.world.ends == [])
  }
}

// WORKER-CONTRACT X2: that a stop is asked for is signalled to the work, which stops when it does.
@Test func aStopAskedOfTheJobEndsNoCommit() async throws {
  try await onOneThread { thread in
    let worker = try await CommittingWorker(on: thread, .refused(nobodyConnected))
    let commit = await worker.commit()
    var asked = try jobRunningFixture(revision: 3)
    asked.cancelRequested = try stopFixture()
    try await worker.world.announce(.jobRunning(asked))
    #expect(worker.job.cancelled.value)
    await worker.world.pass(commitAgainMs)
    #expect(commit.outcome != nil)
    #expect(commit.failure == nil)
    #expect(worker.sendings == 2)
  }
}

@Test func aWorkerWhoseStreamNamesNoCommitChannelClaimsAsAnyOtherAndItsCommitFails()
  async throws
{
  try await onOneThread { thread in
    // A worker that never commits names nothing more.
    let worker = try await CommittingWorker(on: thread, channels: jobClaimChannels)
    let commit = await worker.commit()
    #expect(commit.code == .busRequest(.busUnsubscribed))
    #expect(worker.sendings == 0)
  }
}
