import Foundation
import Synchronization
import Testing

@testable import Xynolog
@testable import XynologTesting

/// The JSON object `text` states.
func stated(_ text: String) throws -> [String: JSONValue] {
  try JSONDecoder().decode([String: JSONValue].self, from: Data(text.utf8))
}

/// What becomes of a request a client makes.
enum Fate: Sendable {
  /// It is answered as its test's gateway answers it.
  case asUsual
  case refused(any RequestFailure)
  case answered([String: JSONValue])
  case never
  /// It is answered so much later, by the things as they are when it is made.
  case late(Int)
}

/// What becomes of each operation's next requests, in turn. The rest are answered as usual.
final class Fates: Sendable {
  private let left = Mutex<[String: [Fate]]>([:])
  private let clock: TestClock
  init(clock: TestClock) { self.clock = clock }

  func meet(_ operation: String, _ fates: [Fate]) {
    left.withLock { $0[operation, default: []] += fates }
  }

  /// What one request of `operation` comes to, where it is `usual`ly answered so.
  func meets(_ operation: String, _ usual: () throws -> [String: JSONValue]) async throws
    -> [String: JSONValue]
  {
    let fate = left.withLock { left in
      left[operation]?.isEmpty == false ? left[operation]?.removeFirst() : nil
    }
    switch fate {
    case nil, .asUsual: return try usual()
    case .refused(let failure): throw failure
    case .answered(let reply): return reply
    case .late(let ms):
      let reply = Result { try usual() }
      try await clock.sleep(for: .milliseconds(ms))
      return try reply.get()
    case .never:
      let never = SharedWait<Void>()
      try await withTaskCancellationHandler {
        try await withCheckedThrowingContinuation { never.install($0) }
      } onCancel: {
        never.resolve(.failure(CancellationError()))
      }
      throw CancellationError()
    }
  }
}

/// What answers a worker's requests: the queue, which gives each claim the next job it was offered,
/// says what is held, and ends what is ended; and the record, which acknowledges every commit.
private final class Peers: Sendable {
  private struct State: Sendable {
    /// What the next claims are answered with.
    var offered: [[String: JSONValue]] = []
    var held: [JobRunning] = []
    /// How each attempt's end was answered.
    var over: [JobId: JobReply] = [:]
  }
  private let state = Mutex(State())

  func offer(_ reply: [String: JSONValue]) { state.withLock { $0.offered.append(reply) } }
  /// What runs is `jobs`.
  func hold(_ jobs: [JobRunning]) { state.withLock { $0.held = jobs } }

  func answer(_ operation: String, _ payload: [String: JSONValue]) throws
    -> [String: JSONValue]
  {
    try state.withLock { state in
      switch operation {
      case Operations.jobRegisterWorkers.request.name:
        let held = try state.held.map {
          JobHeld(
            jobId: $0.metadata.id, worker: try #require($0.worker), attempt: $0.attempt)
        }
        return try wirePayload(
          JobRegisterWorkersResult(response: JobRegisterWorkersResultResponse(held: held)))
      case Operations.jobClaim.request.name:
        guard !state.offered.isEmpty else {
          throw BusRequestError(.busNonePending, "No pending job matches")
        }
        var reply = state.offered.removeFirst()
        // One that is no job is given as it is.
        if var claimed = try? decoded(JobClaimReply.self, .object(reply)) {
          claimed.job.worker = try decoded(JobClaimCommand.self, .object(payload)).worker
          state.held.removeAll { $0.metadata.id == claimed.job.metadata.id }
          state.held.append(claimed.job)
          reply = try wirePayload(claimed)
        }
        return ["response": .object(reply)]
      case Operations.jobSettle.request.name:
        let end = try decoded(JobSettleCommand.self, .object(payload))
        let id = try decoded(JobId.self, required(payload, "jobId"))
        // An end that was answered already is answered alike.
        if let at = state.held.firstIndex(where: { $0.metadata.id == id }) {
          state.over[id] = JobReply(
            accepted: true, job: try ended(state.held.remove(at: at), by: end))
        }
        return try wirePayload(JobSettleResult(response: try #require(state.over[id])))
      case Operations.jobStatusRequested.request.name:
        let asked = try decoded(JobStatusRequest.self, .object(payload))
        let job = try #require(state.held.first { $0.metadata.id == asked.jobId })
        return try jobStatusFixture(.jobRunning(job))
      case Operations.markCommit.request.name:
        let commit = try decoded(MarkCommitCommand.self, .object(payload))
        return try wirePayload(
          MarkCommitOk(
            response: MarkCommitOkResponse(
              persisted: commit.annotations.count, annotationIds: commit.annotations.map(\.id))))
      default: throw ShapeFailure.shape("Unscripted request: \(operation)")
      }
    }
  }
}

/// `job` as the queue has it once its attempt is ended by `end`.
func ended(_ job: JobRunning, by end: JobSettleCommand) throws -> Job {
  var metadata = job.metadata
  metadata.revision += 1
  let at = "2026-11-04T00:00:09Z"
  switch end {
  case .completedJobSettleCommand(let end):
    return .jobComplete(
      JobComplete(
        metadata: metadata, params: job.params, attempt: job.attempt, holder: job.holder,
        startedAt: job.startedAt, progress: job.progress, completedAt: at, result: end.result))
  case .failedJobSettleCommand(let end):
    return .jobFailed(
      JobFailed(
        metadata: metadata, params: job.params, attempt: job.attempt, holder: job.holder,
        startedAt: job.startedAt, progress: job.progress, completedAt: at, error: end.error,
        failureClass: end.failureClass))
  case .releasedJobSettleCommand:
    if let stop = job.cancelRequested {
      return .jobCancelled(
        JobCancelled(
          metadata: metadata, params: job.params, completedAt: at, cancelRequested: stop))
    }
    return .jobPending(
      JobPending(
        metadata: metadata, params: job.params,
        lastAttempt: JobLastAttempt(attempt: job.attempt, holder: job.holder, endedAt: at)))
  }
}

/// A client a worker is given to, and what answers it. Its time is the test's to move, and it runs
/// on the test's one thread, so `settle` lets everything run that is ready to.
final class WorkerWorld: Sendable {
  let clock = TestClock()
  let probe: ProbeTransport
  let client: XynologClient
  private let peers = Peers()
  private let fates: Fates
  private let thread: CaseExecutor

  init(on thread: CaseExecutor, channels: [String] = jobClaimChannels + jobCommitChannels)
    async throws
  {
    self.thread = thread
    fates = Fates(clock: clock)
    probe = ProbeTransport(channels: channels)
    probe.handle { [peers, fates] operation, payload in
      try await fates.meets(operation) { try peers.answer(operation, payload) }
    }
    client = try await XynologClient(transport: probe, timing: ClientTiming(), clock: clock)
  }

  /// The next claim is answered with `job`, and what it is made from.
  func offer(_ job: JobRunning, context: GatheredContext? = nil) throws {
    peers.offer(try wirePayload(JobClaimReply(job: job, context: context)))
  }
  /// The next claims are answered with a highlighting job each, of these ids.
  func offer(_ ids: String...) throws { for id in ids { try offer(jobRunningFixture(id)) } }
  func offer(reply: [String: JSONValue]) { peers.offer(reply) }
  /// What runs is `jobs`, whoever took them.
  func hold(_ jobs: JobRunning...) { peers.hold(jobs) }
  /// What becomes of the next requests of `operation`, in turn.
  func meet<Request, Answer, Failure>(
    _ operation: Xynolog.Operation<Request, Answer, Failure>, _ fates: Fate...
  ) { self.fates.meet(operation.request.name, fates) }

  /// Lets everything run that is ready to. Time stands still.
  func settle() async { await thread.settle() }
  /// `ms` pass, and whatever is due by then runs when it is due.
  func pass(_ ms: Int) async {
    await settle()
    let target = clock.now.advanced(by: .milliseconds(ms))
    while clock.wakeNext(through: target) { await settle() }
  }

  /// The queue says how `job` stands, to everyone.
  func announce(_ job: Job) async throws {
    probe.deliver(try announcementFixture(job))
    await settle()
  }
  func announce(_ payload: [String: JSONValue]) async {
    probe.deliver(.frame(ReceivedFrame(channel: Channels.jobAnnounce.name, payload: payload)))
    await settle()
  }

  /// The channels of everything sent so far, in order.
  var order: [String] { probe.calls.map(\.name) }
  func sent(_ channel: String) -> [[String: JSONValue]] {
    probe.calls.filter { $0.name == channel }.map(\.payload)
  }
  /// Every list of the client's workers sent so far, each claim, and each end of an attempt.
  var lists: [[String: JSONValue]] { sent(Operations.jobRegisterWorkers.request.name) }
  var claims: [[String: JSONValue]] { sent(Operations.jobClaim.request.name) }
  var ends: [[String: JSONValue]] { sent(Operations.jobSettle.request.name) }

  /// The claims of `worker` here.
  func claims(of worker: Worker, _ options: ClaimOptions = ClaimOptions()) -> ReadClaims {
    ReadClaims(client.job.claim(worker, options: options), settle: { await self.settle() })
  }
  /// The claims of a worker that takes `accepts`.
  func claims(accepting accepts: [JobFilter]? = nil, _ options: ClaimOptions = ClaimOptions())
    throws -> ReadClaims
  {
    claims(of: Worker(accepts: try accepts ?? everything()), options)
  }
}

/// A worker's claims as a test reads them: each job as it asks for it, and every refusal and stall
/// as it is reported.
final class ReadClaims: Sendable {
  let claims: Claims
  private let jobs: Claims.AsyncIterator
  private let settle: @Sendable () async -> Void
  private let heard = Mutex((refusals: [ClaimRefusal](), stalls: [HeldJobStall]()))

  init(_ claims: Claims, settle: @escaping @Sendable () async -> Void) {
    self.claims = claims
    self.settle = settle
    jobs = claims.makeAsyncIterator()
    let (refused, stalled) = (claims.refused(), claims.stalled())
    spawn { [weak self] in
      for try await refusal in refused { self?.heard.withLock { $0.refusals.append(refusal) } }
    }
    spawn { [weak self] in
      for try await stall in stalled { self?.heard.withLock { $0.stalls.append(stall) } }
    }
  }

  var refusals: [ClaimRefusal] { heard.withLock { $0.refusals } }
  var stalls: [HeldJobStall] { heard.withLock { $0.stalls } }

  /// Reads the claims, and lets everything run that is ready to: the job they hand out, or nil when
  /// they hand out none by then.
  func next() async -> (any HeldJob)? {
    let read = Mutex<(any HeldJob)?>(nil)
    let reading = spawn { [jobs] in
      let job = await jobs.next()
      read.withLock { $0 = job }
    }
    await settle()
    reading.cancel()
    await reading.value
    return read.withLock { $0 }
  }

  /// The job they hand out by then, which is `id`.
  func holds(_ id: String = "job-1", from place: SourceLocation = #_sourceLocation) async throws
    -> any HeldJob
  {
    let job = try #require(await next(), sourceLocation: place)
    #expect(job.jobId.value == id, sourceLocation: place)
    return job
  }

  /// The `mark` job they hand out by then, which is `id`.
  func holdsMark(_ id: String = "job-1", from place: SourceLocation = #_sourceLocation)
    async throws -> any HeldMarkJob
  {
    try #require(await holds(id, from: place) as? any HeldMarkJob, sourceLocation: place)
  }
}

func marks(_ motivation: String) throws -> JobFilter {
  try decoded(
    JobFilter.self,
    .object(["jobType": .string("mark"), "params": .object(["motivation": .string(motivation)])]))
}

/// What takes every `mark` job, and every `yield` job that makes a resource.
func everything() throws -> [JobFilter] {
  let motivations = ["highlighting", "commenting", "assessing", "linking", "tagging"]
  let resources = try decoded(
    JobFilter.self,
    .object(["jobType": .string("yield"), "params": .object(["yields": .string("resource")])]))
  return try motivations.map { try marks($0) } + [resources]
}

/// What a `mark` job reports that found `count`.
func found(_ count: Int) -> MarkJobResult { .markJobDone(MarkJobDone(found: count)) }

/// What the bus says while nobody who answers is connected.
let nobodyConnected = BusRequestError(.busPeerUnavailable, "nobody answers")

/// A call under way, and what it came to once it is over.
final class Pending<Value: Sendable>: Sendable {
  private let came: Watched<Result<Value, any Error>?>
  private let task: Task<Void, Never>
  init(_ call: @escaping @Sendable () async throws -> Value) {
    let came = Watched<Result<Value, any Error>?>(nil)
    self.came = came
    task = spawn {
      do { came.set(.success(try await call())) } catch { came.set(.failure(error)) }
    }
  }
  /// What it came to, or nil while it is under way.
  var outcome: Result<Value, any Error>? { came.value }
  /// What it failed with, or nil while it is under way and where it did not fail.
  var failure: (any Error)? {
    if case .failure(let error) = outcome { error } else { nil }
  }
  /// The code it failed under.
  var code: RequestFailureCode? { (failure as? any RequestFailure)?.requestFailureCode }
  func cancel() { task.cancel() }
}

/// A highlight of the whole of `resource`.
func highlightFixture(_ id: String, of resource: String = "res-1") throws -> Annotation {
  Annotation(
    id: try AnnotationId(id), motivation: .highlighting,
    target: .resourceId(try ResourceId(resource)), created: "2026-11-04T00:00:00Z")
}
