import Foundation
import Synchronization

/// One of the things a program runs that take jobs: what it takes, and the engine it does them
/// with. A program makes one for each of its loops when it starts, and gives it to `job.claim` of
/// whatever client it has.
///
/// The job in hand is the worker's, and not its client's. A client can close while the worker's code
/// is busy with the job, or before the end of its attempt is answered: the next client the worker is
/// given to says that end, before the worker claims again.
///
/// It is given to one client at a time: given to another, it is taken from the first, whose claims
/// end.
public final class Worker: Sendable {
  /// Made with it, and never another's.
  public let id: JobWorkerId
  /// The jobs it takes.
  public let accepts: [JobFilter]
  /// What it does them with. One that reads files for their text has none.
  public let engine: Engine?
  private let state: Mutex<State>

  private struct State: Sendable {
    var limits: InferenceLimits?
    /// The client's claims it is given to now.
    var run: ClaimRun?
    /// The attempt in hand: one its code works on, or one whose end is still to be said.
    var held: Holding?
    var heldSince: String?
    /// How long ago the work was last active, on the clock a silence is measured on.
    var sinceActivity: (@Sendable () -> Duration)?
    var lastActivityAt: String?
    var lastQueuedEventAt: String?
    var lastClaimAt: String?
    var lastFinishedAt: String?
    var jobsCompleted = 0

    mutating func isActive(on clock: any Clock<Duration>) {
      sinceActivity = stopwatch(clock)
      lastActivityAt = dateTime(Date())
    }
  }

  /// `limits` are its engine's, where they are known.
  public init(accepts: [JobFilter], engine: Engine? = nil, limits: InferenceLimits? = nil) {
    id = JobWorkerId(UUID().uuidString)
    self.accepts = accepts
    self.engine = engine
    state = Mutex(State(limits: limits))
  }

  /// Its engine's limits, where they are known.
  public var limits: InferenceLimits? { state.withLock { $0.limits } }

  /// Its engine's limits are `limits` from now on. The client it is given to says so to the queue.
  public func setLimits(_ limits: InferenceLimits) {
    let run: ClaimRun? = state.withLock { state in
      guard state.limits != limits else { return nil }
      state.limits = limits
      return state.run
    }
    run?.roster.ask()
  }

  /// Gives it to `run`, and takes it from where it was.
  func attach(_ run: ClaimRun) {
    let before = state.withLock { state in
      let before = state.run
      state.run = run
      return before
    }
    before?.tell(.displaced)
  }

  /// The claims `run` have ended: whether it was given to them still. A call that waits for the
  /// answer to an end fails as `busClosed`, and the end stays the worker's to say. A commit that
  /// waits for the record fails so too.
  func detach(_ run: ClaimRun) -> Bool {
    run.open.end()
    let (wasGiven, held): (Bool, Holding?) = state.withLock { state in
      guard state.run === run else { return (false, nil) }
      state.run = nil
      return (true, state.held)
    }
    held?.letGo()
    return wasGiven
  }

  var run: ClaimRun? { state.withLock { $0.run } }
  var held: Holding? { state.withLock { $0.held } }

  /// `holding` is the attempt in hand, from now.
  func hold(_ holding: Holding, on clock: any Clock<Duration>) {
    state.withLock { state in
      state.held = holding
      state.isActive(on: clock)
      state.heldSince = state.lastActivityAt
      state.lastClaimAt = state.lastActivityAt
    }
  }

  /// The end of the attempt in hand was answered. `completed` when that is how it ended.
  func finished(completed: Bool, on clock: any Clock<Duration>) {
    state.withLock { state in
      state.held = nil
      state.heldSince = nil
      state.isActive(on: clock)
      state.lastFinishedAt = state.lastActivityAt
      if completed { state.jobsCompleted += 1 }
    }
  }

  /// The work showed it is alive.
  func active(on clock: any Clock<Duration>) { state.withLock { $0.isActive(on: clock) } }

  /// A job that waits was heard of.
  func heard() { state.withLock { $0.lastQueuedEventAt = dateTime(Date()) } }

  /// The attempt in hand has an end to be said.
  func hasAnEnd() { run?.tell(.ended) }

  /// The attempt in hand, when it has shown no activity for longer than `stallMs`. One is reported
  /// once. One whose end waits for its answer is never stalled.
  func stalled(after stallMs: Int) -> HeldJobStall? {
    state.withLock { state in
      guard let holding = state.held, let silent = state.sinceActivity?(),
        let lastActivityAt = state.lastActivityAt, let heldSince = state.heldSince,
        silent > .milliseconds(stallMs), holding.stalls()
      else { return nil }
      return HeldJobStall(
        jobId: holding.record.jobId, jobType: holding.record.jobType, heldSince: heldSince,
        lastActivityAt: lastActivityAt, silentForMs: wholeMilliseconds(silent),
        thresholdMs: stallMs)
    }
  }

  var vitals: WorkerVitals {
    state.withLock { state in
      WorkerVitals(
        lastQueuedEventAt: state.lastQueuedEventAt, lastClaimAt: state.lastClaimAt,
        lastFinishedAt: state.lastFinishedAt, lastActivityAt: state.lastActivityAt,
        activeJob: state.held.flatMap { holding in
          state.heldSince.map {
            WorkerActiveJob(jobId: holding.record.jobId, type: holding.record.jobType, since: $0)
          }
        },
        jobsCompleted: state.jobsCompleted)
    }
  }

  /// The worker as its client lists it: with its id when it takes jobs, and without when it takes
  /// none.
  func listed(takesJobs: Bool) -> JobWorker {
    JobWorker(id: takesJobs ? id : nil, accepts: accepts, engine: engine, limits: limits)
  }
}

/// A span of time in whole milliseconds, a part of one dropped.
func wholeMilliseconds(_ span: Duration) -> Int {
  let (seconds, attoseconds) = span.components
  return Int(seconds) * 1000 + Int(attoseconds / 1_000_000_000_000_000)
}
