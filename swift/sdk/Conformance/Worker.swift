import AsyncHTTPClient
import Foundation
import OpenTelemetryApi
import Xynolog

actor WorkerDriver {
  static let operations: Set<String> = [
    "open", "close", "subscribe-resource", "claim", "limits", "progress", "checkpoint", "commit",
    "complete", "fail", "release", "vitals", "sync",
  ]
  static let immediate: Set<String> = ["claim", "vitals"]

  let output: Output
  let http: HTTPClient
  var client: XynologClient?
  var transport: HttpTransport?
  /// Ends the failures `transport` told, once it is disposed.
  var telling: AsyncStream<TransportError>.Continuation?
  /// The waits `open` named that its claims keep.
  var claimWaits = ClaimOptions()
  /// The worker made last, which outlives the client it was given to.
  var worker: Worker?
  var claims: Claims?
  /// The job the worker last came to hold, the span it is run in, and what says that it was
  /// claimed, and then that it was signalled.
  var held: (job: any HeldJob, span: any Span, said: Task<Void, Never>)?
  var scopes: [ResourceHold] = []
  var reporters: [Task<Void, Never>] = []

  init(output: Output, http: HTTPClient) {
    self.output = output
    self.http = http
  }

  private func open(_ args: [String: JSONValue]) async throws {
    // The client before it closes, and says nothing first.
    await closeClient()
    let (clientTiming, transportTiming, rest) = try timings(args.timingRows())
    var waits = ClaimOptions()
    try refuseUnheld(setting(&waits, ClaimOptions.timingRows, from: rest))
    claimWaits = waits
    var channels = jobClaimChannels
    if try args.optionalBool("commits") == true { channels += jobCommitChannels }
    let transport = HttpTransport(
      baseUrl: try args.text("baseUrl"), httpClient: http, token: try args.text("token"),
      channels: channels.sorted(), timing: transportTiming)
    let (failures, telling) = failuresTold(by: transport)
    do {
      client = try await XynologClient(transport: transport, timing: clientTiming)
    } catch {
      transport.dispose()
      throw error
    }
    self.transport = transport
    self.telling = telling
    let output = output
    reporters.append(
      Task {
        for await state in transport.state {
          await output.say(.state(ConformanceDriverLineState(state: state.rawValue)))
        }
      })
    reporters.append(
      Task {
        for await error in failures {
          await output.say(.errorStream(ConformanceDriverLineErrorStream(error: failure(error))))
        }
      })
  }

  private func closeClient() async {
    client?.dispose()
    telling?.finish()
    for reporter in reporters { await reporter.value }
    reporters.removeAll()
    scopes.removeAll()
    client = nil
    transport = nil
    telling = nil
    claims = nil
  }

  /// `job` as a claimed line reports it: its record, and its description as its verb's.
  private func heldJob(of job: any HeldJob) -> ConformanceHeldJob {
    let description: ConformanceHeldJobDescription
    switch job {
    case let mark as any HeldMarkJob: description = .markJobParams(mark.description)
    case let yielding as any HeldYieldJob: description = .yieldJobParams(yielding.description)
    default: preconditionFailure("a held job of no verb: \(type(of: job))")
    }
    let record = job.record
    return ConformanceHeldJob(
      jobId: record.jobId, jobType: record.jobType, resourceId: record.resourceId,
      params: record.params, attempt: record.attempt, completedUnits: record.completedUnits,
      unitCursors: record.unitCursors, retryCount: record.retryCount,
      maxRetries: record.maxRetries, description: description)
  }

  /// Hold `job`, and open the span it is run in, `job:{jobType}`, in the trace the job states.
  private func claimed(_ job: any HeldJob) async {
    let span = await begun(
      "job:\(job.jobType.rawValue)", kind: .consumer, continuing: job.trace,
      attributes: ["job.id": .string(job.jobId.value)])
    held?.span.end()
    let output = output
    let line = ConformanceDriverLineClaimed(claimed: heldJob(of: job))
    let (cancelled, jobId) = (job.cancelled, job.jobId.value)
    // The suite may say what to do with the job as soon as it has read that it is claimed, so nothing
    // is waited for between saying so and holding it.
    let said = Task {
      await output.say(.claimed(line))
      for await signal in cancelled where signal {
        await output.say(.signalled(ConformanceDriverLineSignalled(signalled: jobId)))
        break
      }
    }
    held = (job, span, said)
  }

  /// Claim for the worker `args` describe, or for the one made last where they name none.
  private func startClaims(_ args: [String: JSONValue]) throws {
    guard let client else { throw Misuse(description: "The worker is closed") }
    guard claims == nil else { throw Misuse(description: "The worker is already claiming") }
    if let accepts = try args.optional("accepts", as: [JobFilter].self) {
      worker = Worker(
        accepts: accepts, engine: try args.optional("engine", as: Engine.self),
        limits: try args.optional("limits", as: InferenceLimits.self))
    }
    let claims = client.job.claim(try made(), options: claimWaits)
    self.claims = claims
    let output = output
    let refused = claims.refused()
    reporters.append(
      Task {
        do {
          for try await error in refused {
            await output.say(
              .refused(
                ConformanceDriverLineRefused(
                  refused: ConformanceFailure(code: error.code?.rawValue, detail: error.message))))
          }
        } catch {}
      })
    let stalled = claims.stalled()
    reporters.append(
      Task {
        do {
          for try await stall in stalled {
            await output.say(.stalled(ConformanceDriverLineStalled(stalled: stall.jobId.value)))
          }
        } catch {}
      })
    reporters.append(
      Task { [weak self] in
        for await job in claims { await self?.claimed(job) }
      })
  }

  private func made() throws -> Worker {
    guard let worker else { throw Misuse(description: "The driver has made no worker") }
    return worker
  }

  /// Do `work` for the held job, in the span it is run in; or, given a W3C `traceparent` to
  /// continue, as the worker's code serving something else does it: in a span `elsewhere` of that
  /// trace.
  private func working<Answer: Sendable>(
    continuing traceparent: String?, _ work: @Sendable (any HeldJob) async throws -> Answer
  ) async throws -> Answer {
    guard let held else { throw Misuse(description: "The worker has held no job") }
    let job = held.job
    guard let traceparent else {
      return try await within(held.span.context) { try await work(job) }
    }
    let elsewhere = await begun(
      "elsewhere", kind: .internal, continuing: TraceCarrier(traceparent: traceparent))
    defer { elsewhere.end() }
    return try await within(elsewhere.context) { try await work(job) }
  }

  /// `working`, for the end of the held job's attempt, as the queue answers it: its span ends once
  /// that is done, however it went.
  private func ending(
    continuing traceparent: String?, _ end: @Sendable (any HeldJob) async throws -> JobReply
  ) async throws -> JSONValue {
    guard let span = held?.span else { throw Misuse(description: "The worker has held no job") }
    defer { span.end() }
    return try encoded(await working(continuing: traceparent, end))
  }

  private func vitals() throws -> JSONValue {
    guard let claims else { throw Misuse(description: "The worker is not claiming") }
    return try encoded(claims.vitals)
  }

  func run(_ op: String, args: [String: JSONValue]) async throws -> JSONValue {
    let traceparent = try args.optionalText("continuing")
    let instrument = try args.optional("instrument", as: [Instrument].self)
    switch op {
    case "open": try await open(args)
    case "close":
      await claims?.stop()
      if let held, held.job.settled { await held.said.value }
      await closeClient()
    case "claim": try startClaims(args)
    case "limits": try made().setLimits(args.decoded("limits", as: InferenceLimits.self))
    case "subscribe-resource":
      guard let transport else { throw Misuse(description: "The worker is closed") }
      let resource = try ResourceId(args.text("resource"))
      scopes.append(await transport.subscribeToResource(resource))
    case "progress":
      let progress = JobProgress(
        percentage: try args.decoded("percentage", as: Double.self),
        message: try args.optional("message", as: JobProgressMessage.self))
      try await working(continuing: traceparent) { try await $0.progress(progress) }
    case "checkpoint":
      let checkpoint = JobCheckpoint(
        completedUnits: try args.texts("completedUnits"),
        unitCursors: try args.optional("unitCursors", as: [String: UnitCursor].self))
      try await working(continuing: traceparent) { try await $0.checkpoint(checkpoint) }
    case "commit":
      let resourceId = try ResourceId(args.text("resourceId"))
      let annotations = try args.decoded("annotations", as: [Annotation].self)
      try await working(continuing: traceparent) {
        try await $0.commit(
          resourceId: resourceId, annotations: annotations, instrument: instrument)
      }
    case "complete":
      return try await ending(continuing: traceparent) { job in
        if let mark = job as? any HeldMarkJob {
          return try await mark.complete(
            args.decoded("result", as: MarkJobResult.self), instrument: instrument)
        } else if let yield = job as? any HeldYieldJob {
          return try await yield.complete(
            args.decoded("result", as: YieldJobResult.self), instrument: instrument)
        } else {
          throw Misuse(description: "The held job has no supported verb")
        }
      }
    case "fail":
      let message = try args.text("error")
      let failure = JobFailure(
        completedUnits: try args.optional("completedUnits", as: [String].self),
        unitCursors: try args.optional("unitCursors", as: [String: UnitCursor].self),
        failureClass: try args.optional("failureClass", as: FailureClass.self))
      return try await ending(continuing: traceparent) {
        try await $0.fail(message, failure: failure, instrument: instrument)
      }
    case "release":
      let reached = JobReached(
        completedUnits: try args.optional("completedUnits", as: [String].self),
        unitCursors: try args.optional("unitCursors", as: [String: UnitCursor].self))
      return try await ending(continuing: traceparent) {
        try await $0.release(reached, instrument: instrument)
      }
    case "vitals": return try vitals()
    case "sync": break
    default: throw Misuse(description: "Unknown worker operation \(op)")
    }
    return .null
  }

  func finish() async {
    // The end of input ends the driver as a worker that is killed ends: nothing more is said. The
    // client closes while the job is still held, so that letting go of the job says nothing either.
    client?.dispose()
    for reporter in reporters { reporter.cancel() }
    for reporter in reporters { await reporter.value }
    held?.said.cancel()
    held?.span.end()
    held = nil
  }
}
