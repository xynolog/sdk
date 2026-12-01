import Foundation
import OpenTelemetryApi
import Synchronization

/// A job a worker holds. Each member of its `record` is the held job's own: `job.jobId` is
/// `job.record.jobId`.
@dynamicMemberLookup
public protocol HeldJob: Sendable {
  /// The job as its claim handed it.
  var record: HeldJobRecord { get }
  var attempt: Int { get }
  var annotationId: AnnotationId? { get }
  /// The trace its claim's reply arrived in, or, when that reply carried none, the fresh one the
  /// SDK began for the job as it read the reply (WORKER-CONTRACT T1).
  var trace: TraceCarrier? { get }
  var cancelled: Watched<Bool> { get }
  var settled: Bool { get async }
  func start() async throws
  func progress(_ progress: JobProgress) async throws
  func checkpoint(_ checkpoint: JobCheckpoint) async throws
  func commit(resourceId: ResourceId, annotations: [Annotation]) async throws
  func fail(_ message: String, failure: JobFailure?) async throws
  func cancel(_ reached: JobReached?) async throws
}

extension HeldJob {
  public subscript<Member>(dynamicMember member: KeyPath<HeldJobRecord, Member>) -> Member {
    record[keyPath: member]
  }
}

public protocol HeldMarkJob: HeldJob {
  func complete(_ result: MarkJobResult) async throws
}

public protocol HeldYieldJob: HeldJob {
  func complete(_ result: YieldJobResult) async throws
}

/// A claimed job's span, `job:<jobType>`, a child of the trace its claim's reply arrived in: every
/// message the job sends is sent in it (WORKER-CONTRACT T1). A reply that carried no trace leaves
/// the job a fresh trace of its own, begun here: never the trace of whatever span is active.
func jobSpan(jobId: JobId, jobType: JobType, trace: TraceCarrier?) -> any Span {
  let builder = OpenTelemetry.instance.tracerProvider.get(instrumentationName: "Xynolog")
    .spanBuilder(spanName: "job:\(jobType.rawValue)")
    .setAttribute(key: "job.id", value: jobId.value)
  if let trace,
    let parent = OpenTelemetry.instance.propagators.textMapPropagator.extract(
      carrier: propagated(trace), getter: TraceMap())
  {
    builder.setParent(parent)
  } else {
    builder.setNoParent()
  }
  return builder.startSpan()
}

/// Say `payload` on `channel`, a job's message, over `transport` in the job's trace `trace`.
func sayAsJob<Payload>(
  _ channel: Channel<Payload>, _ payload: Payload, over transport: any Transport,
  in trace: TraceCarrier?
) async throws {
  _ = try await transport.emit(
    channel: channel.name, payload: wirePayload(payload), scope: nil, correlationId: nil,
    trace: trace)
}

protocol WorkerLease: HeldJob, AnyObject {
  func signalCancellation() async
}

actor HeldWork<Result: Sendable>: WorkerLease {
  nonisolated let record: HeldJobRecord
  nonisolated var attempt: Int { attemptAfter(retryCount: record.retryCount) }
  nonisolated let annotationId: AnnotationId?
  nonisolated let trace: TraceCarrier?
  nonisolated let cancelled = Watched(false)
  private(set) var settled = false

  private let transport: any Transport
  private weak var owner: Claims?
  private let options: ClaimOptions
  private let clock: any Clock<Duration>
  private let span: Mutex<(any Span)?>
  private let workingTrace: TraceCarrier?
  private var begun = false
  private var operating = false
  private var waiters: [CheckedContinuation<Void, Never>] = []
  private var durability: DurabilityEvidence?

  init(
    record: JobRunning, annotationId: AnnotationId?, trace: TraceCarrier?,
    transport: any Transport, owner: Claims, options: ClaimOptions, clock: any Clock<Duration>
  ) {
    let metadata = record.metadata
    self.record = HeldJobRecord(
      jobId: metadata.id, jobType: metadata.type, resourceId: record.params.resourceId,
      params: record.params, completedUnits: metadata.completedUnits ?? [],
      unitCursors: metadata.unitCursors ?? [:], retryCount: metadata.retryCount,
      maxRetries: metadata.maxRetries)
    self.annotationId = annotationId
    self.transport = transport
    self.owner = owner
    self.options = options
    self.clock = clock
    let span = jobSpan(jobId: metadata.id, jobType: metadata.type, trace: trace)
    workingTrace = carried(traceCarrier(span))
    // A job whose reply carried no trace states the fresh one its span began.
    self.trace = trace ?? workingTrace
    self.span = Mutex(span)
  }

  deinit {
    endSpan()
    cancelled.finish()
  }

  private nonisolated func endSpan() {
    span.withLock {
      $0?.end()
      $0 = nil
    }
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

  func start() async throws {
    await enter()
    defer { leave() }
    try requireUnsettled()
    guard !begun else { throw BusRequestError(.busRejected, "Job start is its first message") }
    begun = true
    try await sayAsJob(
      Channels.jobStart,
      JobStartCommand(
        resourceId: record.resourceId, jobId: record.jobId, jobType: record.jobType,
        annotationId: annotationId,
        attempt: attempt), over: transport, in: workingTrace)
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
      over: transport, in: workingTrace)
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
        unitCursors: checkpoint.unitCursors), over: transport, in: workingTrace)
  }

  func commit(resourceId: ResourceId, annotations: [Annotation]) async throws {
    await enter()
    defer { leave() }
    try requireUnsettled()
    guard let last = annotations.last else { return }
    do {
      _ = try await resultOf(
        Operations.markCommit.request.name,
        wirePayload(
          MarkCommitCommand(jobId: record.jobId, resourceId: resourceId, annotations: annotations)),
        over: transport, timeoutMs: options.commitTimeoutMs, clock: clock, trace: workingTrace,
        enqueued: nil)
      observed(.acknowledged)
    } catch let timeout as BusRequestError where timeout.reason == .busTimeout {
      do {
        _ = try await resultOf(
          Operations.browseAnnotationRequested.request.name,
          wirePayload(BrowseAnnotationRequest(resourceId: resourceId, annotationId: last.id)),
          over: transport, timeoutMs: options.commitTimeoutMs, clock: clock, trace: workingTrace,
          enqueued: nil)
        observed(.probeConfirmed)
      } catch {
        let reason = (error as? BusRequestError)?.reason
        observed(
          reason == .busRejected || reason == .busNotFound ? .probeRefused : .probeUnreachable)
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
      try await sayAsJob(channel, payload, over: transport, in: workingTrace)
    } catch {
      await release(completed: completed)
      throw error
    }
    await release(completed: completed)
  }

  private func release(completed: Bool) async {
    endSpan()
    cancelled.finish()
    await owner?.released(self, completed: completed)
  }

  func fail(_ message: String, failure: JobFailure? = nil) async throws {
    await enter()
    defer { leave() }
    let notEstablished = durability.flatMap { weakness($0) == 2 ? $0 : nil }
    try await settle(
      Channels.jobFail,
      JobFailCommand(
        resourceId: record.resourceId, jobId: record.jobId, jobType: record.jobType,
        attempt: attempt, annotationId: annotationId, error: message,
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

extension HeldWork: HeldMarkJob where Result == MarkJobResult {
  func complete(_ result: MarkJobResult) async throws {
    await enter()
    defer { leave() }
    try await settle(
      Channels.jobComplete,
      .markJobCompleteCommand(
        MarkJobCompleteCommand(
          resourceId: record.resourceId, jobId: record.jobId, attempt: attempt, result: result,
          durability: durability)),
      completed: true)
  }
}

extension HeldWork: HeldYieldJob where Result == YieldJobResult {
  func complete(_ result: YieldJobResult) async throws {
    await enter()
    defer { leave() }
    try await settle(
      Channels.jobComplete,
      .yieldJobCompleteCommand(
        YieldJobCompleteCommand(
          resourceId: record.resourceId, jobId: record.jobId, attempt: attempt,
          annotationId: annotationId,
          result: result, durability: durability)),
      completed: true)
  }
}
