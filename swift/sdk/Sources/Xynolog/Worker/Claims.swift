import Foundation
import OpenTelemetryApi
import Synchronization

/// Each wait a claiming keeps: the one its options name, else client/timing.json's of that name.
extension ClaimOptions {
  var claimTimeoutMs: Int { jobClaimTimeoutMs ?? Timings.jobClaimTimeoutMs }
  var stallMs: Int { heldJobStallMs ?? Timings.heldJobStallMs }
  var stallCheckMs: Int { max(1, heldJobStallCheckMs ?? Timings.heldJobStallCheckMs) }
  var commitTimeoutMs: Int { markCommitTimeoutMs ?? Timings.markCommitTimeoutMs }
}

extension ClaimRefusal: Error {}

/// A span of time in whole milliseconds, a part of one dropped.
func wholeMilliseconds(_ span: Duration) -> Int {
  let (seconds, attoseconds) = span.components
  return Int(seconds) * 1000 + Int(attoseconds / 1_000_000_000_000_000)
}

public func jobMatchesFilter(_ filter: JSONValue, job: JSONValue) -> Bool {
  guard case .object = filter else { return false }
  return jobStates(filter, actual: job)
}

private func jobStates(_ expected: JSONValue, actual: JSONValue) -> Bool {
  if case .object(let fields) = expected {
    guard case .object(let object) = actual else { return false }
    return fields.allSatisfy { key, value in
      guard let observed = object[key] else { return false }
      return jobStates(value, actual: observed)
    }
  }
  return expected == actual
}

/// Which attempt a job claimed after `retryCount` retries is, 1-based.
func attemptAfter(retryCount: Int) -> Int { retryCount + 1 }

public func willRetryAfter(retryCount: Int, maxRetries: Int, failureClass: FailureClass?) -> Bool {
  guard retryCount < maxRetries else { return false }
  switch failureClass {
  case nil, .transient: return true
  case .deterministic, .withheld: return false
  }
}

/// What the `job:fail` of a claimed job whose params are not its job type's says of them.
private struct NotItsParams: Error {
  let error: String
}

/// `sent` as `Params`, the schema of a job of `jobType`, or refused with what that job's `job:fail`
/// says of its first fault.
private func params<Params: Held & Decodable>(
  _ type: Params.Type, _ sent: JSONValue, of jobType: JobType
) throws(NotItsParams) -> Params {
  do throws(Fault) {
    return try readAs(type, sent)
  } catch {
    throw NotItsParams(
      error:
        "the params of a `\(jobType.rawValue)` job are not `\(String(describing: type))`'s: \(error.said)"
    )
  }
}

/// A claimed job's params read as its job type's schema, with what the dispatcher adds left out
/// (WORKER-CONTRACT R3): the held job's `description`.
private enum ReadParams {
  case mark(MarkJobParams)
  case yield(GenerationJobParams)

  init(of record: JobRunning) throws(NotItsParams) {
    let sent = JSONValue.object(record.params.rest)
    switch record.metadata.type {
    case .mark: self = .mark(try params(MarkJobParams.self, sent, of: .mark))
    case .yield: self = .yield(try params(GenerationJobParams.self, sent, of: .yield))
    }
  }
}

/// The annotation a `yield` job is anchored to: the one its context is focused on. One focused on
/// a resource is anchored to none, and so is a `mark` job.
private func anchor(of generation: GenerationJobParams) -> AnnotationId? {
  guard case .annotation(let focus) = generation.context.focus else { return nil }
  return focus.annotation.id
}

/// Claims wake when the stream opens, a matching announcement arrives, or the held job settles.
public actor Claims: AsyncSequence {
  public typealias Element = any HeldJob
  private let transport: any Transport
  private let options: ClaimOptions
  private let clock: any Clock<Duration>
  private let command: JobClaimCommand
  private let filters: [JSONValue]
  private let stream: AsyncStream<any HeldJob>
  private let jobs: AsyncStream<any HeldJob>.Continuation
  private let refusals = Broadcast<ClaimRefusal>(keepingForFirst: true)
  private let stalls = Broadcast<HeldJobStall>(keepingForFirst: true)
  private var currentVitals = WorkerVitals(
    lastQueuedEventAt: nil, lastClaimAt: nil, lastFinishedAt: nil, lastActivityAt: nil,
    activeJob: nil, jobsCompleted: 0)
  public var vitals: WorkerVitals { currentVitals }

  /// What `engine`, claiming with these claims, says of itself to a worker's health endpoint: the
  /// engine, the jobs the claims accept, and their vitals.
  public func health(of engine: Engine) -> WorkerEngineHealth {
    Self.health(currentVitals, of: engine, jobs: options.accepts)
  }

  static func health(_ vitals: WorkerVitals, of engine: Engine, jobs: [JobFilter])
    -> WorkerEngineHealth
  {
    WorkerEngineHealth(
      engine: engine, jobs: jobs,
      lastQueuedEventAt: vitals.lastQueuedEventAt, lastClaimAt: vitals.lastClaimAt,
      lastFinishedAt: vitals.lastFinishedAt, lastActivityAt: vitals.lastActivityAt,
      activeJob: vitals.activeJob, jobsCompleted: vitals.jobsCompleted)
  }

  private let iterated = Mutex(false)
  private var readers: [Task<Void, Never>] = []
  private var claimTask: Task<Void, Never>?
  private var held: (any WorkerLease)?
  private var wakeOwed = false
  private var open = false
  private var stopped = false
  private var stopping: Task<Void, Never>?
  private var sinceActivity: (@Sendable () -> Duration)?
  private var stallReported = false

  init(
    options: ClaimOptions, transport: any Transport, lifetime: Lifetime, clock: any Clock<Duration>
  ) {
    self.command = JobClaimCommand(accepts: options.accepts)
    self.filters = options.accepts.compactMap { filter in
      (try? wirePayload(filter)).map(JSONValue.object)
    }
    self.transport = transport
    self.options = options
    self.clock = clock
    (self.stream, self.jobs) = AsyncStream.makeStream()
    lifetime.onEnd { [weak self] in spawn { await self?.abandon() } }
  }

  deinit {
    for reader in readers { reader.cancel() }
    claimTask?.cancel()
    jobs.finish()
    refusals.finish()
    stalls.finish()
  }

  public struct AsyncIterator: AsyncIteratorProtocol {
    fileprivate let owner: Claims?
    fileprivate var reader: AsyncStream<any HeldJob>.Iterator?
    public mutating func next() async -> (any HeldJob)? {
      guard let owner, !Task.isCancelled else { return nil }
      await owner.begin()
      return await reader?.next()
    }
  }

  public nonisolated func makeAsyncIterator() -> AsyncIterator {
    let first = iterated.withLock { taken in
      if taken { return false }
      taken = true
      return true
    }
    return AsyncIterator(
      owner: first ? self : nil, reader: first ? stream.makeAsyncIterator() : nil)
  }

  /// Each claim that was refused for a reason other than nothing pending. The first listener is
  /// given first the latest `Timings.errorsKeptForFirstReaderCount` refused before it listened;
  /// one who comes after the claims have ended, nothing.
  public nonisolated func refused() -> Events<ClaimRefusal> { refusals.listen() }

  /// Each held job that showed no activity for longer than `ClaimOptions.heldJobStallMs`, once for each
  /// job. The first listener is given first the latest `Timings.errorsKeptForFirstReaderCount`
  /// stalled before it listened; one who comes after the claims have ended, nothing.
  public nonisolated func stalled() -> Events<HeldJobStall> { stalls.listen() }

  private func begin() async {
    guard readers.isEmpty, !stopped else { return }
    let transport = transport
    let options = options
    let clock = clock
    readers.append(
      spawn { [weak self] in
        do {
          let frames = try await transport.frames([
            Channels.jobQueued.name, Channels.jobCancelRequested.name,
          ])
          defer { frames.dispose() }
          await self?.listenToState()
          for try await carried in frames { await self?.hear(carried) }
        } catch {
          if !Task.isCancelled { await self?.refuse(error) }
        }
        if !Task.isCancelled { await self?.abandon() }
      })
    readers.append(
      spawn { [weak self] in
        while !Task.isCancelled {
          do { try await sleepMilliseconds(options.stallCheckMs, on: clock) } catch { return }
          await self?.checkStall()
        }
      })
  }

  private func listenToState() {
    guard !stopped else { return }
    let transport = transport
    readers.append(
      spawn { [weak self] in
        for await state in transport.state {
          if Task.isCancelled { return }
          await self?.connection(state)
        }
      })
  }

  private func connection(_ state: ConnectionState) {
    let previous = open
    open = state == .open
    if open, !previous { pull() }
    if state == .closed { abandon() }
  }

  private func hear(_ carried: Carried) async {
    guard !stopped else { return }
    if carried.channel == Channels.jobQueued.name {
      currentVitals.lastQueuedEventAt = dateTime(Date())
      let wakes =
        switch carried {
        case .frame(let frame):
          filters.contains(where: { jobMatchesFilter($0, job: .object(frame.payload)) })
        // No filter can be compared with what cannot be read: a refused announcement counts as one
        // that matches.
        case .refused: true
        }
      if wakes { pull() }
    } else if case .frame(let frame) = carried, case .string(let id) = frame.payload["jobId"],
      let held, held.jobId.value == id
    {
      await held.signalCancellation()
    }
  }

  private func pull() {
    guard !stopped, open, held == nil else { return }
    if claimTask != nil {
      wakeOwed = true
      return
    }
    wakeOwed = false
    let transport = transport
    let command = command
    let options = options
    let clock = clock
    claimTask = spawn { [weak self] in
      do {
        let frame = try await resultOf(
          Operations.jobClaim.request.name, wirePayload(command), over: transport,
          timeoutMs: options.claimTimeoutMs, clock: clock, trace: nil, enqueued: nil)
        let claimed = Operations.jobClaim.result
        let answer: JobClaimedResult
        do throws(Fault) {
          answer = try Xynolog.held(
            JobClaimedResult.self, frame.payload, on: claimed.name, stamps: claimed.stamps)
        } catch {
          throw TransportError(.error, notTheChannels(claimed.name, error))
        }
        await self?.take(answer.response, trace: frame.trace ?? receivedUntraced(claimed.name))
      } catch {
        if !Task.isCancelled { await self?.refuse(error) }
      }
      await self?.claimFinished()
    }
  }

  /// Hold the job a claim was answered with, in the trace the reply was received in. One whose
  /// params are not its job type's is failed here and never run (WORKER-CONTRACT R3): params that
  /// are wrong are wrong at every attempt.
  private func take(_ record: JobRunning, trace: TraceCarrier) async {
    let read: ReadParams
    do throws(NotItsParams) {
      read = try ReadParams(of: record)
    } catch {
      await failUnrun(record, error, trace: trace)
      return
    }
    let job: any WorkerLease
    switch read {
    case .mark(let description):
      job = HeldWork<MarkJobResult, MarkJobParams>(
        record: record, description: description, annotationId: nil, trace: trace,
        transport: transport, owner: self, options: options, clock: clock)
    case .yield(let description):
      job = HeldWork<YieldJobResult, GenerationJobParams>(
        record: record, description: description, annotationId: anchor(of: description),
        trace: trace, transport: transport, owner: self, options: options, clock: clock)
    }
    if stopped {
      try? await job.fail("The worker stopped while it held the job", failure: nil)
      return
    }
    held = job
    let now = dateTime(Date())
    currentVitals.lastClaimAt = now
    currentVitals.activeJob = WorkerActiveJob(jobId: job.jobId, type: job.jobType, since: now)
    active()
    stallReported = false
    wakeOwed = false
    jobs.yield(job)
  }

  /// Settle at once a job that is never run, in the trace its claim's reply was received in, and
  /// claim again.
  private func failUnrun(_ record: JobRunning, _ refused: NotItsParams, trace: TraceCarrier)
    async
  {
    let metadata = record.metadata
    let failureClass = FailureClass.deterministic
    let failed = JobFailCommand(
      resourceId: record.params.resourceId, jobId: metadata.id, jobType: metadata.type,
      attempt: attemptAfter(retryCount: metadata.retryCount), error: refused.error,
      failureClass: failureClass,
      willRetry: willRetryAfter(
        retryCount: metadata.retryCount, maxRetries: metadata.maxRetries,
        failureClass: failureClass))
    try? await sayAsJob(Channels.jobFail, failed, over: transport, in: trace)
    pull()
  }

  private func refuse(_ error: any Error) {
    guard !stopped else { return }
    let code = (error as? BusRequestError)?.reason
    if code != .busNonePending {
      refusals.yield(ClaimRefusal(code: code, message: String(describing: error)))
    }
  }

  private func claimFinished() {
    claimTask = nil
    if wakeOwed { pull() }
  }

  func active() {
    sinceActivity = stopwatch(clock)
    currentVitals.lastActivityAt = dateTime(Date())
  }

  func released(_ job: any WorkerLease, completed: Bool) {
    guard held === job else { return }
    held = nil
    active()
    currentVitals.lastFinishedAt = currentVitals.lastActivityAt
    currentVitals.activeJob = nil
    if completed { currentVitals.jobsCompleted += 1 }
    pull()
  }

  private func checkStall() {
    guard !stopped, !stallReported, let job = currentVitals.activeJob, let sinceActivity,
      let lastActivityAt = currentVitals.lastActivityAt
    else { return }
    let silence = sinceActivity()
    if silence > .milliseconds(options.stallMs) {
      stallReported = true
      stalls.yield(
        HeldJobStall(
          jobId: job.jobId, jobType: job.type, heldSince: job.since,
          lastActivityAt: lastActivityAt, silentForMs: wholeMilliseconds(silence),
          thresholdMs: options.stallMs))
    }
  }

  public func stop() async {
    if let stopping {
      await stopping.value
      abandon()
      return
    }
    guard !stopped else { return }
    stopped = true
    let job = held
    let pending = claimTask
    let finish = spawn {
      if let job {
        try? await job.fail("The worker stopped while it held the job", failure: nil)
      }
      await pending?.value
    }
    stopping = finish
    await finish.value
    abandon()
  }

  private func abandon() {
    stopped = true
    for reader in readers { reader.cancel() }
    readers.removeAll()
    claimTask?.cancel()
    claimTask = nil
    held = nil
    currentVitals.activeJob = nil
    jobs.finish()
    refusals.finish()
    stalls.finish()
  }
}

/// The trace a held job whose claim's reply its transport delivered on `channel` in none states
/// (WORKER-CONTRACT T1): a `bus.recv:{channel}` span's, with no parent, the root of a trace of its
/// own, as the installed tracer samples it; or, when no tracer is installed or its sampler drops
/// the span, a fresh trace no tracer began, unsampled (`-00`), its ids drawn from the system's
/// random generator. The HTTP transport delivers a reply in none when it was sent under none and
/// its own recv span is not recorded; a transport of the caller's own, or the testing kit's, may
/// deliver any so.
private func receivedUntraced(_ channel: String) -> TraceCarrier {
  let received = receivedSpan(channel: channel, scope: nil, sentUnder: nil)
  defer { received.end() }
  return wireTrace(received)
}
