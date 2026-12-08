import Foundation
import OpenTelemetryApi
import Testing

@testable import Xynolog

// Cases of protocol/conformance that the sdk CI never runs against the drivers, read here from
// their suites by name and run against the SDK itself.

/// A conformance case: its steps, and what its `let`s bind, with the names the harness binds
/// before it starts (each resource, and the person signed in).
private struct BoundCase {
  let steps: [[String: JSONValue]]
  let names: [String: JSONValue]

  /// The case of `suite` named `name`.
  init(_ name: String, of suite: [ProtocolData.CorpusCase]) throws {
    guard let stated = suite.first(where: { $0.name == name }) else {
      throw ShapeFailure.shape("the suite has no case \(name)")
    }
    steps = try required(stated.json.object, "steps").array.map { try $0.object }
    var names: [String: JSONValue] = [
      "r1": .string("r1"), "r2": .string("r2"),
      "client": .string("did:web:example.org:users:client"),
    ]
    for step in steps {
      for (name, bound) in try step["let"]?.object ?? [:] {
        names[name] = try resolvedInCase(bound, names: names)
      }
    }
    self.names = names
  }

  func bound(_ name: String) throws -> JSONValue {
    guard let value = names[name] else { throw ShapeFailure.shape("the case binds no \(name)") }
    return value
  }

  /// The `with` of each step that drives `operation`, in order.
  func driven(_ operation: String) -> [[String: JSONValue]] {
    steps.compactMap { step in
      guard step["driver"] == .string(operation), case .object(let with)? = step["with"] else {
        return nil
      }
      return with
    }
  }

  /// The channel and payload of each message the gateway is to be sent on one of `channels`, in
  /// order, resolved.
  func sent(on channels: Set<String>) throws -> [Call] {
    try steps.compactMap { step -> Call? in
      guard step["wire"] == .string("POST /bus/emit"), let body = try step["body"]?.object,
        case .string(let channel)? = body["channel"], channels.contains(channel),
        let raw = body["payload"], let payload = try resolvedInCase(raw, names: names)
      else { return nil }
      return Call(via: "emit", name: channel, payload: try payload.object)
    }
  }
}

private func nonePending() -> BusRequestError {
  BusRequestError(.busNonePending, "No pending job matches")
}

/// The params of the job the case binds as `job`, read as `Params` without what the dispatcher
/// adds to them (`JobParams`' own members).
private func theirParams<Params: Decodable>(
  _ type: Params.Type, _ boundCase: BoundCase, _ job: String
) throws -> Params {
  let params = try decoded(JobParams.self, required(boundCase.bound(job).object, "params"))
  return try decoded(type, .object(params.rest))
}

/// The trace id of `trace`.
private func traceId(_ trace: TraceCarrier) -> Substring {
  trace.traceparent.split(separator: "-")[1]
}

// worker/anchored-job, WORKER-CONTRACT L1 and L2: a yield job whose context is focused on an
// annotation names it on its start, its progress and the progress record it carries, and its
// settling.
@Test func anAnchoredJobNamesItsAnnotationOnEachLifecycleMessageAsItsCaseSays() async throws {
  let anchored = try BoundCase("anchored-job", of: ProtocolData.workerSuite(Checkout.tree))
  let reply = JSONValue.object(["response": try anchored.bound("job")])
  let probe = ProbeTransport(channels: jobClaimChannels)
  let answered = Watched(false)
  probe.handle { _, _ in
    if answered.value { throw nonePending() }
    answered.set(true)
    return try reply.object
  }
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let claims = client.job.claim(
    ClaimOptions(accepts: try decoded([JobFilter].self, anchored.bound("accepts"))))
  let reading = Task {
    var jobs = claims.makeAsyncIterator()
    return await jobs.next()
  }
  let job = try #require(try await withinTestDeadline { await reading.value })
  #expect(job.annotationId?.value == "ann-7")
  // WORKER-CONTRACT R3: the held job gives its params as the worker read them, without what the
  // dispatcher adds.
  let generation = try #require(job as? any HeldYieldJob)
  #expect(generation.description == (try theirParams(GenerationJobParams.self, anchored, "job")))
  try await job.start()
  for with in anchored.driven("progress") {
    try await job.progress(JobProgress(percentage: try number(required(with, "percentage"))))
  }
  for with in anchored.driven("fail") {
    try await job.fail(
      try required(with, "error").text,
      failure: JobFailure(
        completedUnits: nil, unitCursors: nil,
        failureClass: try decoded(FailureClass.self, required(with, "failureClass"))))
  }
  let lifecycle: Set<String> = [
    Channels.jobStart.name, Channels.jobReportProgress.name, Channels.jobFail.name,
  ]
  let expected = try anchored.sent(on: lifecycle)
  #expect(expected.count == 3, "the case states a start, a progress and a failure")
  #expect(probe.calls.filter { $0.via == "emit" && lifecycle.contains($0.name) } == expected)
  await claims.stop()
}

// worker/job-trace-traceless, WORKER-CONTRACT T1: a job whose reply carried no trace has a fresh
// one of its own, begun where the SDK reads the reply, which the held job states. Every message it
// sends, the SDK's own failure for params that are not its job type's among them, is in that one
// trace, which is no other job's and not the trace of what the worker's code was doing.
@Test func aJobHandedOverInNoTraceSendsEachMessageInAFreshTraceOfItsOwn() async throws {
  let traceless = try BoundCase(
    "job-trace-traceless", of: ProtocolData.workerSuite(Checkout.tree))
  let replies = try ["untitled", "job2"].map {
    JSONValue.object(["response": try traceless.bound($0)])
  }
  let probe = ProbeTransport(channels: jobClaimChannels)
  let answered = Watched(0)
  probe.handle { _, _ in
    let next = answered.value
    guard next < replies.count else { throw nonePending() }
    answered.set(next + 1)
    return try replies[next].object
  }
  let client = try await XynologClient(transport: probe, timing: ClientTiming())
  defer { client.dispose() }
  let ambient = OpenTelemetry.instance.tracerProvider.get(instrumentationName: "worker")
    .spanBuilder(spanName: "the worker's code").startSpan()
  defer { ambient.end() }
  let accepts = try decoded([JobFilter].self, traceless.bound("accepts"))
  // The worker's code claims, and reads the job it is handed, inside a span of its own.
  let (claims, job) = try await OpenTelemetry.instance.contextProvider.withActiveSpan(ambient) {
    let claims = client.job.claim(ClaimOptions(accepts: accepts))
    let reading = Task {
      var jobs = claims.makeAsyncIterator()
      return await jobs.next()
    }
    return (claims, try #require(try await withinTestDeadline { await reading.value }))
  }
  #expect(job.jobId.value == "job-2")
  let mark = try #require(job as? any HeldMarkJob)
  #expect(mark.description == (try theirParams(MarkJobParams.self, traceless, "job2")))
  try await mark.start()
  for with in traceless.driven("complete") {
    try await mark.complete(try decoded(MarkJobResult.self, required(with, "result")))
  }
  await claims.stop()
  let sent = zip(probe.calls.filter { $0.via == "emit" }, probe.traces).filter {
    $0.0.name.hasPrefix("job:")
  }
  var traces: [String: Set<Substring>] = [:]
  for (call, emitted) in sent {
    let job = try required(call.payload, "jobId").text
    let trace = emitted.trace.map(traceId)
    #expect(trace != nil, "\(call.name) of \(job) was sent in no trace")
    if let trace { traces[job, default: []].insert(trace) }
  }
  #expect(Set(traces.keys) == ["job-1", "job-2"])
  #expect(traces.values.allSatisfy { $0.count == 1 }, "a job's messages in more than one trace")
  #expect(traces["job-1"] != traces["job-2"], "two jobs handed over in no trace share one trace")
  let ambientTrace = Substring(ambient.context.traceId.hexString)
  #expect(
    traces.values.allSatisfy { !$0.contains(ambientTrace) }, "a job ran in the worker's trace")
  #expect(traces["job-2"] == [traceId(job.trace)], "the held job states its trace")
}

// sdk/wire/job-cancel-outcomes, JOBS.md § job:cancel-requested: a cancellation the dispatcher did
// not act on resolves with `cancelled: false`; one its store failed, answered with a message and
// no code, is rejected as errors/codes.json's busRequest says of a failure that states none.
@Test func eachCancelOutcomeSettlesAsItsCaseSays() throws {
  let outcomes = try BoundCase("job-cancel-outcomes", of: ProtocolData.sdkSuite(Checkout.tree))
  let descriptor = try #require(wireOperations[Operations.jobCancelRequested.request.name])
  var answer: (channel: String, payload: [String: JSONValue])?
  var settled = 0
  for step in outcomes.steps {
    if step["backend"] == .string("emit"), let with = try step["with"]?.object {
      answer = (
        try required(with, "channel").text,
        try #require(try resolvedInCase(required(with, "payload"), names: outcomes.names)).object
      )
    }
    guard step["settles"] != nil, case (let channel, let payload)? = answer else { continue }
    settled += 1
    if let returns = step["returns"] {
      #expect(channel == descriptor.result)
      let read = try payloadAsRead(
        declared(payload, stamps: descriptor.resultStamps), on: descriptor.result)
      #expect(JSONValue.object(try descriptor.response(read)) == returns)
    } else {
      #expect(channel == descriptor.failure)
      let failure = projectFailure(
        payload, on: descriptor.failure, stamps: descriptor.failureStamps)
      let code = try required(required(step, "fails").object, "code").text
      #expect((failure as? any RequestFailure)?.requestFailureCode.code == code)
    }
  }
  #expect(settled == 2, "the case settles a declined and a failed cancellation")
}
