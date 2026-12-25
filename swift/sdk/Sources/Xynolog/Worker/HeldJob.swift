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
  /// Its params as the worker read them, `GenerationJobParams`, without what the dispatcher adds
  /// (WORKER-CONTRACT R3): read them here, not from `record.params`.
  var description: GenerationJobParams { get }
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

/// The codes of a request its service refused: every one a failure reply gives but
/// `peer-unavailable`'s, the gateway's word that no service is connected to answer.
private let refusals = Set(
  CommandErrorCode.allCases.filter { $0 != .peerUnavailable }.map(busRequestCode(for:))
    + [unrecognizedBusFailure])

protocol WorkerLease: HeldJob, AnyObject {
  func signalCancellation() async
}

actor HeldWork<Result: Sendable, Description: Sendable>: WorkerLease {
  nonisolated let record: HeldJobRecord
  nonisolated let description: Description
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
  private var durability: DurabilityEvidence?

  init(
    record: JobRunning, description: Description, annotationId: AnnotationId?,
    trace: TraceCarrier, transport: any Transport, owner: Claims, options: ClaimOptions,
    clock: any Clock<Duration>
  ) {
    let metadata = record.metadata
    self.record = HeldJobRecord(
      jobId: metadata.id, jobType: metadata.type, resourceId: record.params.resourceId,
      params: record.params, completedUnits: metadata.completedUnits ?? [],
      unitCursors: metadata.unitCursors ?? [:], retryCount: metadata.retryCount,
      maxRetries: metadata.maxRetries)
    self.description = description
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
        jobType: record.jobType, annotationId: annotationId,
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
    await enter()
    defer { leave() }
    try requireUnsettled()
    guard let last = annotations.last else { return }
    let sendingTrace = jobSendingTrace(trace)
    do {
      _ = try await resultOf(
        Operations.markCommit.request.name,
        wirePayload(
          MarkCommitCommand(
            instrument: instrument, jobId: record.jobId, resourceId: resourceId,
            annotations: annotations)),
        over: transport, timeoutMs: options.commitTimeoutMs, clock: clock, trace: sendingTrace,
        enqueued: nil)
      observed(.acknowledged)
    } catch let timeout as BusRequestError where timeout.reason == .busTimeout {
      do {
        _ = try await resultOf(
          Operations.browseAnnotationRequested.request.name,
          wirePayload(BrowseAnnotationRequest(resourceId: resourceId, annotationId: last.id)),
          over: transport, timeoutMs: options.commitTimeoutMs, clock: clock, trace: sendingTrace,
          enqueued: nil)
        observed(.probeConfirmed)
      } catch let refusal as BusRequestError where refusals.contains(refusal.reason) {
        observed(.probeRefused)
        throw timeout
      } catch {
        observed(.probeUnreachable)
        throw timeout
      }
    }
  }

  private func observed(_ evidence: DurabilityEvidence) {
    if let durability, weakness(durability) >= weakness(evidence) { return }
    durability = evidence
  }

  private func weakness(_ evidence: DurabilityEvidence) -> Int {
    switch evidence {
    case .acknowledged: return 0
    case .probeConfirmed: return 1
    case .probeRefused, .probeUnreachable: return 2
    }
  }

  private func settle<Payload>(
    _ channel: Channel<Payload>, _ payload: Payload, completed: Bool = false
  ) async throws {
    try requireUnsettled()
    settled = true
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
    let notEstablished = durability.flatMap { weakness($0) == 2 ? $0 : nil }
    try await settle(
      Channels.jobFail,
      JobFailCommand(
        instrument: instrument, resourceId: record.resourceId, jobId: record.jobId,
        jobType: record.jobType, attempt: attempt, annotationId: annotationId, error: message,
        completedUnits: failure?.completedUnits, unitCursors: failure?.unitCursors,
        failureClass: failure?.failureClass,
        willRetry: willRetryAfter(
          retryCount: record.retryCount, maxRetries: record.maxRetries,
          failureClass: failure?.failureClass),
        durability: notEstablished))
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
          attempt: attempt, result: result, durability: durability)),
      completed: true)
  }
}

extension HeldWork: HeldYieldJob
where Result == YieldJobResult, Description == GenerationJobParams {
  func complete(_ result: YieldJobResult, instrument: [Instrument]?) async throws {
    await enter()
    defer { leave() }
    try await settle(
      Channels.jobComplete,
      .yieldJobCompleteCommand(
        YieldJobCompleteCommand(
          instrument: instrument, resourceId: record.resourceId, jobId: record.jobId,
          attempt: attempt, annotationId: annotationId,
          result: result, durability: durability)),
      completed: true)
  }
}
