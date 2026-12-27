import Foundation

/// A job a worker holds. Each member of its `record` is the held job's own: `job.jobId` is
/// `job.record.jobId`. `start`, `commit`, `complete` and `fail` each say the `instrument` they are
/// given, what the worker did it with, and the job keeps none of one call for the next
/// (WORKER-CONTRACT L9).
@dynamicMemberLookup
public protocol HeldJob: Sendable {
  /// The job as its claim handed it.
  var record: HeldJobRecord { get }
  var attempt: Int { get }
  var annotationId: AnnotationId? { get }
  /// The trace its claim's reply was delivered in (WORKER-CONTRACT T1): the trace the reply was
  /// sent under, or, for one sent under none, its transport's `bus.recv:job:claimed` span's when
  /// the installed tracer records it. A reply its transport delivered in none gives the job a fresh
  /// trace of its own, begun through no tracer, unsampled (`-00`). Every message the job sends is
  /// sent in it, whatever trace the code sending it is in: as a child of the active span when that
  /// span is of this trace, so a worker's own spans for the job hold what it sends, and else as a
  /// child of this carrier.
  var trace: TraceCarrier { get }
  var cancelled: Watched<Bool> { get }
  var settled: Bool { get async }
  func start(instrument: [Instrument]?) async throws
  func progress(_ progress: JobProgress) async throws
  func checkpoint(_ checkpoint: JobCheckpoint) async throws
  /// Sends `annotations`, a batch that cites the job, to the record, and returns once the record
  /// has answered that it holds them. An empty batch sends nothing.
  ///
  /// The record's refusal fails the commit at once. Where no answer comes, or one that cannot be
  /// read, the same batch is sent again, for up to twice `ClaimOptions.markCommitTimeoutMs`
  /// (WORKER-CONTRACT A5): an annotation is recorded once, by its `id`. A commit that is over fails
  /// as its last sending did, and the record may hold the batch all the same.
  ///
  /// One that still waits when the job is settled, or when its worker stops, fails then as
  /// `busClosed` (WORKER-CONTRACT L10). To abandon one, cancel its task. Neither sends it again.
  func commit(resourceId: ResourceId, annotations: [Annotation], instrument: [Instrument]?)
    async throws
  func fail(_ message: String, failure: JobFailure?, instrument: [Instrument]?) async throws
  func cancel(_ reached: JobReached?) async throws
}

extension HeldJob {
  public subscript<Member>(dynamicMember member: KeyPath<HeldJobRecord, Member>) -> Member {
    record[keyPath: member]
  }
  public func start() async throws { try await start(instrument: nil) }
  public func commit(resourceId: ResourceId, annotations: [Annotation]) async throws {
    try await commit(resourceId: resourceId, annotations: annotations, instrument: nil)
  }
  public func fail(_ message: String, failure: JobFailure?) async throws {
    try await fail(message, failure: failure, instrument: nil)
  }
}

public protocol HeldMarkJob: HeldJob {
  /// Its params as the worker read them, `MarkJobParams`, without what the dispatcher adds
  /// (WORKER-CONTRACT R3): read them here, not from `record.params`.
  var description: MarkJobParams { get }
  func complete(_ result: MarkJobResult, instrument: [Instrument]?) async throws
}

extension HeldMarkJob {
  public func complete(_ result: MarkJobResult) async throws {
    try await complete(result, instrument: nil)
  }
}

public protocol HeldYieldJob: HeldJob {
  /// Its params as the worker read them, `YieldJobParams`, which say what it yields, without what the
  /// dispatcher adds (WORKER-CONTRACT R3): read them here, not from `record.params`.
  var description: YieldJobParams { get }
  func complete(_ result: YieldJobResult, instrument: [Instrument]?) async throws
}

extension HeldYieldJob {
  public func complete(_ result: YieldJobResult) async throws {
    try await complete(result, instrument: nil)
  }
}

/// Say `payload` on `channel`, a job's message, over `transport` in the job's trace `trace`
/// (``jobSendingTrace(_:)``).
func sayAsJob<Payload>(
  _ channel: Channel<Payload>, _ payload: Payload, over transport: any Transport,
  in trace: TraceCarrier
) async throws {
  _ = try await transport.emit(
    channel: channel.name, payload: wirePayload(payload), scope: nil, correlationId: nil,
    trace: jobSendingTrace(trace))
}

protocol WorkerLease: HeldJob, AnyObject {
  func signalCancellation() async
}

actor HeldWork<Result: Sendable, Description: Sendable>: WorkerLease {
  nonisolated let record: HeldJobRecord
  nonisolated let description: Description
  /// What a `yield` job yields, which its `job:start` says and no message after it does.
  nonisolated let yields: JobYield?
  nonisolated var attempt: Int { attemptAfter(retryCount: record.retryCount) }
  nonisolated let annotationId: AnnotationId?
  nonisolated let trace: TraceCarrier
  nonisolated let cancelled = Watched(false)
  private(set) var settled = false

  private let transport: any Transport
  private weak var owner: Claims?
  private let options: ClaimOptions
  private let clock: any Clock<Duration>
  private var begun = false
  private var operating = false
  private var waiters: [CheckedContinuation<Void, Never>] = []
  /// The commits that wait for the record. The job's settling ends each.
  private var committing: [UUID: Task<Void, any Error>] = [:]

  init(
    record: JobRunning, description: Description, yields: JobYield?,
    annotationId: AnnotationId?, trace: TraceCarrier, transport: any Transport, owner: Claims,
    options: ClaimOptions, clock: any Clock<Duration>
  ) {
    let metadata = record.metadata
    self.record = HeldJobRecord(
      jobId: metadata.id, jobType: metadata.type, resourceId: record.params.resourceId,
      params: record.params, completedUnits: metadata.completedUnits ?? [],
      unitCursors: metadata.unitCursors ?? [:], retryCount: metadata.retryCount,
      maxRetries: metadata.maxRetries)
    self.description = description
    self.yields = yields
    self.annotationId = annotationId
    self.transport = transport
    self.owner = owner
    self.options = options
    self.clock = clock
    self.trace = trace
  }

  deinit {
    cancelled.finish()
  }

  func signalCancellation() {
    if !settled { cancelled.set(true) }
  }

  private func enter() async {
    if operating {
      await withCheckedContinuation { waiters.append($0) }
    } else {
      operating = true
    }
  }

  private func leave() {
    if waiters.isEmpty {
      operating = false
    } else {
      waiters.removeFirst().resume()
    }
  }

  private func requireUnsettled() throws {
    try Task.checkCancellation()
    if settled {
      throw BusRequestError(.busRejected, "Job \(record.jobId.value) is already settled")
    }
  }

  func start(instrument: [Instrument]?) async throws {
    await enter()
    defer { leave() }
    try requireUnsettled()
    guard !begun else { throw BusRequestError(.busRejected, "Job start is its first message") }
    begun = true
    try await sayAsJob(
      Channels.jobStart,
      JobStartCommand(
        instrument: instrument, resourceId: record.resourceId, jobId: record.jobId,
        jobType: record.jobType, yields: yields, annotationId: annotationId,
        attempt: attempt), over: transport, in: trace)
  }

  func progress(_ progress: JobProgress) async throws {
    await enter()
    defer { leave() }
    try requireUnsettled()
    begun = true
    await owner?.active()
    var progress = progress
    if let annotationId { progress.annotationId = annotationId }
    try await sayAsJob(
      Channels.jobReportProgress,
      JobReportProgressCommand(
        resourceId: record.resourceId, jobId: record.jobId, jobType: record.jobType,
        attempt: attempt,
        annotationId: annotationId, percentage: progress.percentage, progress: progress),
      over: transport, in: trace)
  }

  func checkpoint(_ checkpoint: JobCheckpoint) async throws {
    await enter()
    defer { leave() }
    try requireUnsettled()
    begun = true
    await owner?.active()
    try await sayAsJob(
      Channels.jobCheckpoint,
      JobCheckpointCommand(
        jobId: record.jobId, completedUnits: checkpoint.completedUnits,
        unitCursors: checkpoint.unitCursors), over: transport, in: trace)
  }

  func commit(resourceId: ResourceId, annotations: [Annotation], instrument: [Instrument]?)
    async throws
  {
    let spent = stopwatch(clock)
    // It takes no turn among the job's messages (`enter`): a settle would wait behind it, which
    // WORKER-CONTRACT L10 forbids.
    try requireUnsettled()
    guard !annotations.isEmpty else { return }
    let batch = try wirePayload(
      MarkCommitCommand(
        instrument: instrument, jobId: record.jobId, resourceId: resourceId,
        annotations: annotations))
    let sendingTrace = jobSendingTrace(trace)
    let id = UUID()
    let establishing: Task<Void, any Error> = spawn {
      try await self.establish(batch, in: sendingTrace, spent: spent)
    }
    committing[id] = establishing
    defer { committing[id] = nil }
    do {
      try await withTaskCancellationHandler {
        try await establishing.value
      } onCancel: {
        establishing.cancel()
      }
    } catch is CancellationError where settled && !Task.isCancelled {
      let commit = Operations.markCommit.request.name
      throw BusRequestError(
        .busClosed, "Job \(record.jobId.value) was settled while \(commit) waited for the record")
    }
  }

  /// Sends `batch` until the record answers for it, or until twice `commitTimeoutMs` is `spent`
  /// since the commit's call (WORKER-CONTRACT A5). A commit that is over fails as its last sending
  /// did.
  private nonisolated func establish(
    _ batch: [String: JSONValue], in trace: TraceCarrier, spent: @Sendable () -> Duration
  ) async throws {
    let eachMs = options.commitTimeoutMs
    let time = Duration.milliseconds(eachMs) * 2
    var left = time - spent()
    var timedOut = false
    var unread = false
    while true {
      let givenMs = min(eachMs, max(0, wholeMilliseconds(left)))
      let failed: any RequestFailure
      do {
        let answer = try await resultOf(
          Operations.markCommit.request.name, batch, over: transport, timeoutMs: givenMs,
          clock: clock, trace: trace, enqueued: nil)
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
        againMs = options.commitAgainMs
      default:
        guard failed.isAskedAgain else { throw failed }
        againMs = options.commitAgainMs
      }
      if spent() + Duration.milliseconds(againMs) >= time { throw failed }
      try await sleepMilliseconds(againMs, on: clock)
      // The sleep can end late.
      left = time - spent()
      if left <= .zero { throw failed }
    }
  }

  private func settle<Payload>(
    _ channel: Channel<Payload>, _ payload: Payload, completed: Bool = false
  ) async throws {
    try requireUnsettled()
    settled = true
    for commit in committing.values { commit.cancel() }
    do {
      try await sayAsJob(channel, payload, over: transport, in: trace)
    } catch {
      await release(completed: completed)
      throw error
    }
    await release(completed: completed)
  }

  private func release(completed: Bool) async {
    cancelled.finish()
    await owner?.released(self, completed: completed)
  }

  func fail(_ message: String, failure: JobFailure?, instrument: [Instrument]?) async throws {
    await enter()
    defer { leave() }
    try await settle(
      Channels.jobFail,
      JobFailCommand(
        instrument: instrument, resourceId: record.resourceId, jobId: record.jobId,
        jobType: record.jobType, attempt: attempt, annotationId: annotationId, error: message,
        completedUnits: failure?.completedUnits, unitCursors: failure?.unitCursors,
        failureClass: failure?.failureClass,
        willRetry: willRetryAfter(
          retryCount: record.retryCount, maxRetries: record.maxRetries,
          failureClass: failure?.failureClass)))
  }

  func cancel(_ reached: JobReached? = nil) async throws {
    await enter()
    defer { leave() }
    try await settle(
      Channels.jobCancel,
      JobCancelCommand(
        resourceId: record.resourceId, jobId: record.jobId, jobType: record.jobType,
        annotationId: annotationId,
        completedUnits: reached?.completedUnits, unitCursors: reached?.unitCursors))
  }
}

extension HeldWork: HeldMarkJob where Result == MarkJobResult, Description == MarkJobParams {
  func complete(_ result: MarkJobResult, instrument: [Instrument]?) async throws {
    await enter()
    defer { leave() }
    try await settle(
      Channels.jobComplete,
      .markJobCompleteCommand(
        MarkJobCompleteCommand(
          instrument: instrument, resourceId: record.resourceId, jobId: record.jobId,
          attempt: attempt, result: result)),
      completed: true)
  }
}

extension HeldWork: HeldYieldJob
where Result == YieldJobResult, Description == YieldJobParams {
  func complete(_ result: YieldJobResult, instrument: [Instrument]?) async throws {
    await enter()
    defer { leave() }
    try await settle(
      Channels.jobComplete,
      .yieldJobCompleteCommand(
        YieldJobCompleteCommand(
          instrument: instrument, resourceId: record.resourceId, jobId: record.jobId,
          attempt: attempt, annotationId: annotationId, result: result)),
      completed: true)
  }
}
