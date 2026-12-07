import AsyncHTTPClient
import Foundation
import OpenTelemetryApi
import Xynolog

extension Dictionary where Key == String, Value == JSONValue {
  fileprivate func decoded<T: Decodable>(_ key: String, as type: T.Type) throws -> T {
    guard let value = self[key] else { throw Misuse(description: "\(key) is required") }
    do {
      return try JSONDecoder().decode(type, from: JSONEncoder().encode(value))
    } catch {
      throw Misuse(description: "\(key) is invalid: \(error)")
    }
  }

  fileprivate func optional<T: Decodable>(_ key: String, as type: T.Type) throws -> T? {
    guard self[key] != nil else { return nil }
    return try decoded(key, as: type)
  }
}

actor WorkerDriver {
  static let operations: Set<String> = [
    "open", "close", "subscribe-resource", "claim", "start", "progress", "checkpoint", "commit",
    "complete", "fail", "cancel", "vitals", "sync",
  ]
  static let immediate: Set<String> = ["claim", "vitals"]

  let output: Output
  let http: HTTPClient
  var client: XynologClient?
  var transport: HttpTransport?
  /// Ends the failures `transport` told, once it is disposed.
  var telling: AsyncStream<TransportError>.Continuation?
  /// The waits `open` named that its claims keep.
  var claimWaits = ClaimOptions(accepts: [])
  var claims: Claims?
  /// The job the worker last came to hold, and the span it is run in.
  var held: (job: any HeldJob, span: any Span)?
  var scopes: [ResourceHold] = []
  var reporters: [Task<Void, Never>] = []

  init(output: Output, http: HTTPClient) {
    self.output = output
    self.http = http
  }

  private func open(_ args: [String: JSONValue]) async throws {
    guard client == nil else { throw Misuse(description: "The worker is already open") }
    // A worker case names only its transport's rows and the waits its claims keep
    // (conformance/worker/README.md).
    var transportTiming = TransportTiming()
    var waits = ClaimOptions(accepts: [])
    try refuseUnheld(
      setting(
        &waits, ClaimOptions.timingRows,
        from: setting(&transportTiming, TransportTiming.timingRows, from: args.timingRows())))
    claimWaits = waits
    var channels = jobClaimChannels
    if try args.optionalBool("commits") == true { channels += jobCommitChannels }
    let transport = HttpTransport(
      baseUrl: try args.text("baseUrl"), httpClient: http, token: try args.text("token"),
      channels: channels.sorted(), timing: transportTiming)
    let (failures, telling) = failuresTold(by: transport)
    do {
      client = try await XynologClient(transport: transport, timing: ClientTiming())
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

  /// `job` as a claimed line reports it: its record, and its description as its verb's.
  private func heldJob(of job: any HeldJob) -> ConformanceHeldJob {
    let description: ConformanceHeldJobDescription
    switch job {
    case let mark as any HeldMarkJob: description = .markJobParams(mark.description)
    case let yielding as any HeldYieldJob: description = .generationJobParams(yielding.description)
    default: preconditionFailure("a held job of no verb: \(type(of: job))")
    }
    let record = job.record
    return ConformanceHeldJob(
      jobId: record.jobId, jobType: record.jobType, resourceId: record.resourceId,
      params: record.params, completedUnits: record.completedUnits,
      unitCursors: record.unitCursors, retryCount: record.retryCount,
      maxRetries: record.maxRetries, description: description)
  }

  /// Hold `job`, and open the span it is run in, `job:{jobType}`, in the trace the job states.
  private func claimed(_ job: any HeldJob) async {
    let span = await begun(
      "job:\(job.jobType.rawValue)", kind: .consumer, continuing: job.trace,
      attributes: ["job.id": .string(job.jobId.value)])
    held?.span.end()
    held = (job, span)
    await output.say(.claimed(ConformanceDriverLineClaimed(claimed: heldJob(of: job))))
    let output = output
    reporters.append(
      Task {
        for await signal in job.cancelled where signal {
          await output.say(.signalled(ConformanceDriverLineSignalled(signalled: job.jobId.value)))
          break
        }
      })
  }

  /// The options a claim of what `args` accepts is given: those accepts, and the waits `open` named.
  private func claimOptions(_ args: [String: JSONValue]) throws -> ClaimOptions {
    var options = claimWaits
    do {
      options.accepts = try JSONDecoder().decode(
        [JobFilter].self, from: JSONEncoder().encode(args["accepts"]))
    } catch { throw Misuse(description: "The claim's accepts are invalid: \(error)") }
    return options
  }

  private func startClaims(_ options: ClaimOptions) throws {
    guard let client else { throw Misuse(description: "The worker is closed") }
    guard claims == nil else { throw Misuse(description: "The worker is already claiming") }
    let claims = client.job.claim(options)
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

  /// A span named `name`, begun in the trace `trace` names.
  private func begun(
    _ name: String, kind: SpanKind, continuing trace: TraceCarrier,
    attributes: [String: AttributeValue]
  ) async -> any Span {
    let stated = await continuing(trace) {
      OpenTelemetry.instance.contextProvider.activeSpan?.context
    }
    let opened = { (tracer: any Tracer) -> any Span in
      let opening = tracer.spanBuilder(spanName: name).setSpanKind(spanKind: kind)
      for (key, value) in attributes { opening.setAttribute(key: key, value: value) }
      if let stated { opening.setParent(stated) }
      return opening.startSpan()
    }
    let span = opened(
      OpenTelemetry.instance.tracerProvider.get(instrumentationName: "xynolog-conformance-driver"))
    // A span its sampler drops is given a fresh trace whatever parent it was given
    // (SpanBuilderSdk.prepareSpan), so one not recorded is opened again, unrecorded, in `trace`.
    return span.isRecording ? span : opened(DefaultTracer.instance)
  }

  /// Do `work` for the held job, in the span it is run in; or, given a W3C `traceparent` to
  /// continue, as the worker's code serving something else does it: in a span `elsewhere` of that
  /// trace.
  private func working(
    continuing traceparent: String?, _ work: @Sendable (any HeldJob) async throws -> Void
  ) async throws {
    guard let held else { throw Misuse(description: "The worker has held no job") }
    let job = held.job
    guard let traceparent else {
      try await within(held.span.context) { try await work(job) }
      return
    }
    let elsewhere = await begun(
      "elsewhere", kind: .internal, continuing: TraceCarrier(traceparent: traceparent),
      attributes: [:])
    defer { elsewhere.end() }
    try await within(elsewhere.context) { try await work(job) }
  }

  /// `working`, for the held job's settle: its span ends once that is done, however it went.
  private func settling(
    continuing traceparent: String?, _ settle: @Sendable (any HeldJob) async throws -> Void
  ) async throws {
    guard let span = held?.span else { throw Misuse(description: "The worker has held no job") }
    defer { span.end() }
    try await working(continuing: traceparent, settle)
  }

  private func vitals() async throws -> JSONValue {
    guard let claims else { throw Misuse(description: "The worker is not claiming") }
    return try encoded(await claims.vitals)
  }

  func run(_ op: String, args: [String: JSONValue]) async throws -> JSONValue {
    let traceparent = try args.optionalText("continuing")
    switch op {
    case "open": try await open(args)
    case "close":
      await claims?.stop()
      client?.dispose()
      telling?.finish()
      for reporter in reporters { await reporter.value }
      reporters.removeAll()
      scopes.removeAll()
    case "claim": try startClaims(claimOptions(args))
    case "subscribe-resource":
      guard let transport else { throw Misuse(description: "The worker is closed") }
      let resource = try ResourceId(args.text("resource"))
      scopes.append(await transport.subscribeToResource(resource))
    case "start": try await working(continuing: traceparent) { try await $0.start() }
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
        try await $0.commit(resourceId: resourceId, annotations: annotations)
      }
    case "complete":
      try await settling(continuing: traceparent) { job in
        if let mark = job as? any HeldMarkJob {
          try await mark.complete(args.decoded("result", as: MarkJobResult.self))
        } else if let yield = job as? any HeldYieldJob {
          try await yield.complete(args.decoded("result", as: YieldJobResult.self))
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
      try await settling(continuing: traceparent) { try await $0.fail(message, failure: failure) }
    case "cancel":
      let reached = JobReached(
        completedUnits: try args.optional("completedUnits", as: [String].self),
        unitCursors: try args.optional("unitCursors", as: [String: UnitCursor].self))
      try await settling(continuing: traceparent) { try await $0.cancel(reached) }
    case "vitals": return try await vitals()
    case "sync": break
    default: throw Misuse(description: "Unknown worker operation \(op)")
    }
    return .null
  }

  func finish() async {
    // EOF ends the driver without settling an owned job.
    client?.dispose()
    for reporter in reporters { reporter.cancel() }
    for reporter in reporters { await reporter.value }
    held?.span.end()
    held = nil
  }
}

/// Do `work` in the span whose context is `context`. A span is not `Sendable`, so the actor hands
/// over the context, and `work` is done under a span begun here to stand for it.
private func within(_ context: SpanContext, _ work: () async throws -> Void) async rethrows {
  let inSpan = DefaultTracer.instance.spanBuilder(spanName: "").setParent(context).startSpan()
  try await OpenTelemetry.instance.contextProvider.withActiveSpan(inSpan, work)
}
