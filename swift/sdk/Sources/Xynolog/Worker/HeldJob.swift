import Foundation
import Synchronization

/// A job a worker holds, from its claim until its attempt is over. Each member of its `record` is
/// the held job's own: `job.jobId` is `job.record.jobId`.
///
/// `complete`, `fail` and `release` each end the attempt, and an attempt is ended once. The worker
/// says its end until the queue answers, and each returns that answer. One whose task is cancelled
/// waits no more for it, and takes nothing back: the end is said all the same.
///
/// Code that lets go of a job without ending it has not done it: once nothing holds the job, its
/// attempt is ended as failed. So a worker's code keeps the job for as long as it works on it.
///
/// `commit`, `complete`, `fail` and `release` each say the `instrument` they are given, what the
/// worker did it with, and the job keeps none of one call for the next (WORKER-CONTRACT L8).
@dynamicMemberLookup
public protocol HeldJob: Sendable {
  /// The job as its claim handed it.
  var record: HeldJobRecord { get }
  /// The trace its claim's reply was delivered in (WORKER-CONTRACT T1): the trace the reply was
  /// sent under, or, for one sent under none, its transport's `bus.recv:job:claimed` span's when
  /// the installed tracer records it. A reply its transport delivered in none gives the job a fresh
  /// trace of its own, begun through no tracer, unsampled (`-00`). Every message the job sends is
  /// sent in it, whatever trace the code sending it is in: as a child of the active span when that
  /// span is of this trace, so a worker's own spans for the job hold what it sends, and else as a
  /// child of this carrier.
  var trace: TraceCarrier { get }
  /// Whether the work should stop: somebody asked for a stop, or the attempt is over at the queue.
  /// The work stops where it can, and the worker says `release`. It ends as the attempt does.
  var cancelled: Watched<Bool> { get }
  /// Whether its attempt has been ended: by its code, or by a stop of its worker.
  var settled: Bool { get }
  /// `job:report-progress`. Counts as activity.
  func progress(_ progress: JobProgress) async throws
  /// `job:checkpoint`: what a later attempt resumes from. Counts as activity.
  func checkpoint(_ checkpoint: JobCheckpoint) async throws
  /// Sends `annotations`, a batch that cites the job, to the record, and returns once the record
  /// has answered that it holds them. An empty batch sends nothing. Counts as activity.
  ///
  /// The record's refusal fails the commit at once. Where no answer comes, or one that cannot be
  /// read, the same batch is sent again, for up to twice `ClaimOptions.markCommitTimeoutMs`
  /// (WORKER-CONTRACT A5): an annotation is recorded once, by its `id`. A commit that is over fails
  /// as its last sending did, and the record may hold the batch all the same.
  ///
  /// One that still waits when the attempt is ended, or when its worker stops, fails then as
  /// `busClosed`. To abandon one, cancel its task. Neither sends it again.
  func commit(resourceId: ResourceId, annotations: [Annotation], instrument: [Instrument]?)
    async throws
  /// Ends the attempt: it could not be done, for `error`, and for the class of `failure` where that
  /// is known. The queue decides whether the job is tried again, and the answer shows it.
  @discardableResult
  func fail(_ error: String, failure: JobFailure?, instrument: [Instrument]?) async throws
    -> JobReply
  /// Ends the attempt: lets go of the job, once the work has stopped, with what it `reached`: the
  /// units it finished, and the furthest each unit begun got, a finished unit's cursor where it
  /// ended. The job is cancelled when a stop was asked for, and otherwise waits for somebody again,
  /// with no retry spent.
  @discardableResult
  func release(_ reached: JobReached?, instrument: [Instrument]?) async throws -> JobReply
}

extension HeldJob {
  public subscript<Member>(dynamicMember member: KeyPath<HeldJobRecord, Member>) -> Member {
    record[keyPath: member]
  }
  public func commit(resourceId: ResourceId, annotations: [Annotation]) async throws {
    try await commit(resourceId: resourceId, annotations: annotations, instrument: nil)
  }
  @discardableResult
  public func fail(_ error: String, failure: JobFailure?) async throws -> JobReply {
    try await fail(error, failure: failure, instrument: nil)
  }
  @discardableResult
  public func release(_ reached: JobReached? = nil) async throws -> JobReply {
    try await release(reached, instrument: nil)
  }
}

public protocol HeldMarkJob: HeldJob {
  /// Its params as the worker read them, `MarkJobParams`, without what the dispatcher adds
  /// (WORKER-CONTRACT R3): read them here, not from `record.params`.
  var description: MarkJobParams { get }
  /// Ends the attempt: the job is done, with what a `mark` job reports.
  @discardableResult
  func complete(_ result: MarkJobResult, instrument: [Instrument]?) async throws -> JobReply
}

extension HeldMarkJob {
  @discardableResult
  public func complete(_ result: MarkJobResult) async throws -> JobReply {
    try await complete(result, instrument: nil)
  }
}

public protocol HeldYieldJob: HeldJob {
  /// Its params as the worker read them, `YieldJobParams`, which say what it yields, without what the
  /// dispatcher adds (WORKER-CONTRACT R3): read them here, not from `record.params`.
  var description: YieldJobParams { get }
  /// Ends the attempt: the job is done, with what a `yield` job reports: how its resource was
  /// written, what became of the anchored text it was to add, or a decline.
  @discardableResult
  func complete(_ result: YieldJobResult, instrument: [Instrument]?) async throws -> JobReply
}

extension HeldYieldJob {
  @discardableResult
  public func complete(_ result: YieldJobResult) async throws -> JobReply {
    try await complete(result, instrument: nil)
  }
}

/// The job of an attempt, for the code that does it, typed by its verb's params.
final class HeldWork<Description: Sendable>: HeldJob {
  let description: Description
  private let worker: Worker
  private let holding: Holding

  init(_ holding: Holding, of worker: Worker, description: Description) {
    self.holding = holding
    self.worker = worker
    self.description = description
  }

  deinit {
    if holding.letGoOf() { worker.hasAnEnd() }
  }

  var record: HeldJobRecord { holding.record }
  var trace: TraceCarrier { holding.trace }
  var cancelled: Watched<Bool> { holding.cancelled }
  var settled: Bool { holding.end != nil }

  /// The claims its messages go by: those of the client its worker is given to now.
  private func run(saying channel: String) throws -> ClaimRun {
    if settled { throw alreadySettled(channel) }
    guard let run = worker.run else {
      throw BusRequestError(
        .busClosed,
        "Job \(record.jobId.value) is held by a worker that no client has: it cannot say \(channel)"
      )
    }
    return run
  }

  private func alreadySettled(_ channel: String) -> TransportError {
    TransportError(
      .error, "Job \(record.jobId.value) is already settled: it cannot say \(channel)")
  }

  private func say<Payload>(_ channel: Channel<Payload>, _ payload: Payload) async throws {
    let run = try run(saying: channel.name)
    worker.active(on: run.clock)
    _ = try await run.transport.emit(
      channel: channel.name, payload: wirePayload(payload), scope: nil, correlationId: nil,
      trace: jobSendingTrace(trace))
  }

  func progress(_ progress: JobProgress) async throws {
    try await say(
      Channels.jobReportProgress,
      JobReportProgressCommand(jobId: record.jobId, attempt: record.attempt, progress: progress))
  }

  func checkpoint(_ checkpoint: JobCheckpoint) async throws {
    try await say(
      Channels.jobCheckpoint,
      JobCheckpointCommand(
        jobId: record.jobId, attempt: record.attempt, completedUnits: checkpoint.completedUnits,
        unitCursors: checkpoint.unitCursors))
  }

  func commit(resourceId: ResourceId, annotations: [Annotation], instrument: [Instrument]?)
    async throws
  {
    let channel = Operations.markCommit.request.name
    let run = try run(saying: channel)
    guard !annotations.isEmpty else { return }
    let spent = stopwatch(run.clock)
    let batch = try wirePayload(
      MarkCommitCommand(
        instrument: instrument, jobId: record.jobId, attempt: record.attempt,
        resourceId: resourceId, annotations: annotations))
    worker.active(on: run.clock)
    let trace = jobSendingTrace(trace)
    let establishing: Task<Void, any Error> = spawn {
      try await establish(batch, by: run, in: trace, spent: spent)
    }
    let ended = holding.open.onEnd { establishing.cancel() }
    let stopped = run.open.onEnd { establishing.cancel() }
    defer {
      holding.open.forgetEnding(ended)
      run.open.forgetEnding(stopped)
    }
    do {
      try await withTaskCancellationHandler {
        try await establishing.value
      } onCancel: {
        establishing.cancel()
      }
    } catch is CancellationError where !Task.isCancelled {
      let what = settled ? "The attempt was ended" : "The worker stopped"
      throw BusRequestError(
        .busClosed, "\(what) while \(channel) of job \(record.jobId.value) waited for the record")
    }
  }

  func fail(_ error: String, failure: JobFailure?, instrument: [Instrument]?) async throws
    -> JobReply
  {
    try await settle(
      .failedJobSettleCommand(
        FailedJobSettleCommand(
          instrument: instrument, jobId: record.jobId, attempt: record.attempt,
          error: jobError(error), failureClass: failure?.failureClass,
          completedUnits: failure?.completedUnits, unitCursors: failure?.unitCursors)))
  }

  func release(_ reached: JobReached?, instrument: [Instrument]?) async throws -> JobReply {
    try await settle(
      .releasedJobSettleCommand(
        ReleasedJobSettleCommand(
          instrument: instrument, jobId: record.jobId, attempt: record.attempt,
          completedUnits: reached?.completedUnits, unitCursors: reached?.unitCursors)))
  }

  fileprivate func completed(_ result: JobResult, _ instrument: [Instrument]?) async throws
    -> JobReply
  {
    try await settle(
      .completedJobSettleCommand(
        CompletedJobSettleCommand(
          instrument: instrument, jobId: record.jobId, attempt: record.attempt, result: result)))
  }

  /// Ends the attempt. The worker's claims say it until it is answered. It is said in the trace it
  /// was called in, where that is the job's.
  private func settle(_ command: JobSettleCommand) async throws -> JobReply {
    let end = try End(command, in: jobSendingTrace(trace))
    // Its worker may have stopped, and given it back, while the work went on.
    guard let answer = holding.settle(end) else {
      throw alreadySettled(Operations.jobSettle.request.name)
    }
    if worker.run == nil { holding.letGo() }
    worker.hasAnEnd()
    return try await withTaskCancellationHandler {
      try await withCheckedThrowingContinuation { answer.install($0) }
    } onCancel: {
      answer.resolve(.failure(CancellationError()))
    }
  }
}

extension HeldWork: HeldMarkJob where Description == MarkJobParams {
  func complete(_ result: MarkJobResult, instrument: [Instrument]?) async throws -> JobReply {
    let result: JobResult =
      switch result {
      case .markJobDone(let done): .markJobDone(done)
      case .jobDeclined(let declined): .jobDeclined(declined)
      }
    return try await completed(result, instrument)
  }
}

extension HeldWork: HeldYieldJob where Description == YieldJobParams {
  func complete(_ result: YieldJobResult, instrument: [Instrument]?) async throws -> JobReply {
    let result: JobResult =
      switch result {
      case .yieldJobDone(let done): .yieldJobDone(done)
      case .anchoredTextJobDone(let done): .anchoredTextJobDone(done)
      case .jobDeclined(let declined): .jobDeclined(declined)
      }
    return try await completed(result, instrument)
  }
}

/// Sends `batch` until the record answers for it, or until twice the wait of one sending is `spent`
/// since the commit's call (WORKER-CONTRACT A5). A commit that is over fails as its last sending
/// did.
private func establish(
  _ batch: [String: JSONValue], by run: ClaimRun, in trace: TraceCarrier,
  spent: @Sendable () -> Duration
) async throws {
  let eachMs = run.waits.commitTimeoutMs
  let time = Duration.milliseconds(eachMs) * 2
  var left = time - spent()
  var timedOut = false
  var unread = false
  while true {
    let givenMs = min(eachMs, max(0, wholeMilliseconds(left)))
    let failed: any RequestFailure
    do {
      let answer = try await resultOf(
        Operations.markCommit.request.name, batch, over: run.transport, timeoutMs: givenMs,
        clock: run.clock, trace: trace, enqueued: nil)
      _ = try readAnswer(answer, to: Operations.markCommit)
      return
    } catch let failure as any RequestFailure {
      failed = failure
    }
    try Task.checkCancellation()
    let againMs: Int
    switch failed.requestFailureCode {
    case .busRequest(.busTimeout):
      if timedOut || givenMs < eachMs { throw failed }
      timedOut = true
      againMs = 0
    case .transport(.error) where !unread:
      unread = true
      againMs = run.waits.commitAgainMs
    default:
      guard failed.isAskedAgain else { throw failed }
      againMs = run.waits.commitAgainMs
    }
    if spent() + Duration.milliseconds(againMs) >= time { throw failed }
    try await sleepMilliseconds(againMs, on: run.clock)
    // The sleep can end late.
    left = time - spent()
    if left <= .zero { throw failed }
  }
}
