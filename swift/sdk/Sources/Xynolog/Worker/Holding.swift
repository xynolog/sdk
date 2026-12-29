import Synchronization

/// The error of an attempt whose code let go of its job without ending it.
private let droppedUnsettled = "The worker let go of the job without settling it"

/// The attempt a worker has in hand, as its claims know it: what its messages name it by, how the
/// job stands as far as it knows, and its end once it has one.
final class Holding: Sendable {
  let record: HeldJobRecord
  let trace: TraceCarrier
  /// Whether the work has been told to stop.
  let cancelled: Watched<Bool>
  /// Ends as the attempt is ended, and with it each commit that waits for the record.
  let open = Lifetime()
  private let state: Mutex<State>

  private struct State: Sendable {
    /// Of the last copy taken of the job.
    var revision: Int
    /// Given once, by whoever is first: the job's code, or its worker's stop.
    var end: End?
    /// The call that waits for the answer to the end.
    var answer: SharedWait<JobReply>?
    /// Whether its code was handed the job.
    var isHanded = false
    var stallIsReported = false
  }

  init(_ record: HeldJobRecord, revision: Int, isCancelled: Bool, trace: TraceCarrier) {
    self.record = record
    self.trace = trace
    cancelled = Watched(isCancelled)
    state = Mutex(State(revision: revision))
  }

  /// Its end, once it has one.
  var end: End? { state.withLock { $0.end } }

  /// Gives it its end: what waits for the answer, or nil where it was ended before.
  func settle(_ end: End) -> SharedWait<JobReply>? {
    let answer: SharedWait<JobReply>? = state.withLock { state in
      guard state.end == nil else { return nil }
      let answer = SharedWait<JobReply>()
      state.end = end
      state.answer = answer
      return answer
    }
    if answer != nil {
      cancelled.finish()
      open.end()
    }
    return answer
  }

  /// Ends it as given back, with nothing more to say of it. False where it was ended before.
  @discardableResult
  func release() -> Bool {
    settle(unasked(givenBack(record.jobId, record.attempt), in: trace)) != nil
  }

  /// The last of the job's code let go of it. False where it was ended before. Code that lets go of
  /// a job it was handed has not done it, and the job's budget says whether it is tried again. One
  /// that never reached its code is given back.
  func letGoOf() -> Bool {
    guard state.withLock({ $0.isHanded }) else { return release() }
    let failed = FailedJobSettleCommand(
      jobId: record.jobId, attempt: record.attempt, error: jobError(droppedUnsettled))
    return settle(unasked(.failedJobSettleCommand(failed), in: trace)) != nil
  }

  /// Hands it to its code. False where its worker gave it back before that.
  func hand() -> Bool {
    state.withLock { state in
      guard state.end == nil else { return false }
      state.isHanded = true
      return true
    }
  }

  /// Its end was answered so.
  func answered(_ ended: Ended) {
    let answer = state.withLock { state in
      let answer = state.answer
      state.answer = nil
      return answer
    }
    answer?.resolve(ended)
  }

  /// Nobody says its end here any more: the call that waits for the answer fails as `busClosed`.
  func letGo() {
    answered(
      .failure(
        BusRequestError(
          .busClosed,
          "The client closed before the end of job \(record.jobId.value) was answered: the next one its worker is given to says it"
        )))
  }

  /// Tells the work, once, that it should stop.
  func signal() {
    if !cancelled.value { cancelled.set(true) }
  }

  /// The job as the queue has it now. The work is told when a stop was asked for, and when the job
  /// no longer runs in this attempt. A copy no later than the last taken says nothing.
  func stands(_ job: Job) {
    let revision = job.metadata.revision
    let isLater = state.withLock { state in
      guard revision > state.revision else { return false }
      state.revision = revision
      return true
    }
    guard isLater else { return }
    if case .jobRunning(let running) = job, running.attempt == record.attempt,
      running.cancelRequested == nil
    {
      return
    }
    signal()
  }

  /// Reports its stall. False where that was done before, and where its end is being said.
  func stalls() -> Bool {
    state.withLock { state in
      guard state.end == nil, !state.stallIsReported else { return false }
      state.stallIsReported = true
      return true
    }
  }
}

/// The end of an attempt given back, with nothing more to say of it.
func givenBack(_ jobId: JobId, _ attempt: JobAttempt) -> JobSettleCommand {
  .releasedJobSettleCommand(ReleasedJobSettleCommand(jobId: jobId, attempt: attempt))
}
