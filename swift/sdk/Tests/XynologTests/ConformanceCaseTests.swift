import Foundation
import OpenTelemetryApi
import Testing
import XynologProtocolData

@testable import Xynolog

// Cases of protocol/conformance, read here from their suites by name and run against the SDK itself,
// over a transport that answers as the case's backend does.

/// A conformance case: its steps, and the names the harness binds before it starts (each resource,
/// and the person signed in) and as a worker says its id.
private struct StatedCase {
  let steps: [[String: JSONValue]]
  let names: [String: JSONValue] = [
    "r1": .string("res-1"), "r2": .string("res-2"), "worker": .string("a-worker"),
    "client": .string("did:web:example.org:users:client"),
  ]

  /// The case of `suite` named `name`.
  init(_ name: String, of suite: [ProtocolData.CorpusCase]) throws {
    guard let stated = suite.first(where: { $0.name == name }) else {
      throw ShapeFailure.shape("the suite has no case \(name)")
    }
    steps = try required(stated.json.object, "steps").array.map { try $0.object }
  }

  /// `stated` with what each name it is written with stands for.
  func resolved(_ stated: JSONValue) throws -> JSONValue {
    guard let value = try resolvedInCase(stated, names: names) else {
      throw ShapeFailure.shape("a name of \(stated) is bound by nothing")
    }
    return value
  }

  /// The answer of each claim that is given a job, in order.
  func claimed() throws -> [[String: JSONValue]] {
    try steps.compactMap { step in
      guard let with = try step["with"]?.object else { return nil }
      let frame: [String: JSONValue]
      switch step["backend"] {
      case .string("emit"): frame = with
      case .string("carry"): frame = try required(with, "frame").object
      default: return nil
      }
      guard frame["channel"] == .string(Operations.jobClaim.result.name) else { return nil }
      let response = try required(required(frame, "payload").object, "response")
      return try resolved(response).object
    }
  }

  /// What the jobs of the case say, as the gateway is to be sent it, in order. Of what is sent, its
  /// payload: a case binds the rest as the wire carries it, which no job decides.
  func said() throws -> [Call] {
    let vias = [
      Channels.jobReportProgress.name: "emit", Channels.jobCheckpoint.name: "emit",
      Operations.jobSettle.request.name: "request",
    ]
    return try steps.compactMap { step in
      guard step["wire"] == .string("POST /bus/emit"), let body = try step["body"]?.object,
        case .string(let channel)? = body["channel"], let via = vias[channel]
      else { return nil }
      return Call(
        via: via, name: channel, payload: try resolved(required(body, "payload")).object)
    }
  }
}

/// Runs a worker as the case of the worker suite named `name` drives it, and holds each job it holds
/// to what the case states of it. The jobs said what the case says they do, in the order it says it.
private func runWorker(as name: String, in world: WorkerWorld) async throws -> [any HeldJob] {
  let stated = try StatedCase(name, of: ProtocolData.workerSuite(Checkout.tree))
  for answer in try stated.claimed() { world.offer(reply: answer) }
  var claims: ReadClaims?
  var jobs: [any HeldJob] = []
  for step in stated.steps {
    if let claimed = try step["claimed"]?.object {
      let job = try #require(await claims?.next())
      jobs.append(job)
      try held(job, to: stated.resolved(.object(claimed)).object)
      continue
    }
    guard case .string(let driver)? = step["driver"] else { continue }
    let with = try stated.resolved(step["with"] ?? .object([:])).object
    switch driver {
    case "claim":
      claims = try world.claims(accepting: decoded([JobFilter].self, required(with, "accepts")))
    case "progress":
      try await #require(jobs.last).progress(decoded(JobProgress.self, .object(with)))
    case "checkpoint":
      try await #require(jobs.last).checkpoint(decoded(JobCheckpoint.self, .object(with)))
    case "complete":
      let instrument = try with["instrument"].map { try decoded([Instrument].self, $0) }
      let result = try required(with, "result")
      switch jobs.last {
      case let job as any HeldMarkJob:
        try await job.complete(decoded(MarkJobResult.self, result), instrument: instrument)
      case let job as any HeldYieldJob:
        try await job.complete(decoded(YieldJobResult.self, result), instrument: instrument)
      default: throw ShapeFailure.shape("\(name) completes no job it holds")
      }
    case "fail":
      try await #require(jobs.last).fail(
        required(with, "error").text,
        failure: JobFailure(
          failureClass: try with["failureClass"].map { try decoded(FailureClass.self, $0) }))
    case "open": break
    default: throw ShapeFailure.shape("\(name) drives a worker by \(driver)")
    }
  }
  await world.settle()
  let expected = try stated.said()
  #expect(expected.count > 1, "\(name) says how a job goes and ends")
  let channels = Set(expected.map(\.name))
  #expect(world.probe.calls.filter { channels.contains($0.name) } == expected, "\(name)")
  await claims?.claims.stop()
  return jobs
}

/// Holds `job` to what a case states of it: its record, and its params as its verb's schema reads
/// them, without what the dispatcher adds (WORKER-CONTRACT R3).
private func held(_ job: any HeldJob, to stated: [String: JSONValue]) throws {
  var record = stated
  let description = try required(record, "description")
  record["description"] = nil
  #expect(try job.record == decoded(HeldJobRecord.self, .object(record)))
  switch job {
  case let job as any HeldMarkJob:
    #expect(try job.description == decoded(MarkJobParams.self, description))
  case let job as any HeldYieldJob:
    #expect(try job.description == decoded(YieldJobParams.self, description))
  default: throw ShapeFailure.shape("the job is of no verb a worker takes")
  }
}

// The cases whose worker does a job of each kind to its end: a `mark` job, and a `yield` job of a
// resource and of a text.
@Test(arguments: ["lifecycle", "resource-job", "text-job"])
func aJobOfEachKindIsDescribedAndDoneAsItsCaseStates(name: String) async throws {
  try await onOneThread { thread in
    let world = try await WorkerWorld(on: thread)
    #expect(try await runWorker(as: name, in: world).count == 1)
  }
}

// worker/job-trace-traceless, WORKER-CONTRACT T1: a job whose reply carried no trace has a fresh
// one of its own, begun where the SDK reads the reply, which the held job states. Every message it
// sends, the SDK's own failure for params that are not its job type's among them, is in that one
// trace, which is no other job's and not the trace of what the worker's code was doing.
@Test func aJobHandedOverInNoTraceSendsEachMessageInAFreshTraceOfItsOwn() async throws {
  try await onOneThread { thread in
    let ambient = OpenTelemetry.instance.tracerProvider.get(instrumentationName: "worker")
      .spanBuilder(spanName: "the worker's code").startSpan()
    defer { ambient.end() }
    let world = try await WorkerWorld(on: thread)
    // The worker's code claims, reads the job it is handed and does it, inside a span of its own.
    let jobs = try await OpenTelemetry.instance.contextProvider.withActiveSpan(ambient) {
      try await runWorker(as: "job-trace-traceless", in: world)
    }
    let job = try #require(jobs.first)
    var sent = world.probe.calls.filter { $0.via == "emit" }.map(\.payload)
    sent += world.probe.calls.filter { $0.via == "request" }.map(\.payload)
    let carriers = (world.probe.traces + world.probe.requestTraces).map(\.trace)
    var traces: [String: Set<Substring>] = [:]
    for (payload, carrier) in zip(sent, carriers) {
      guard case .string(let id)? = payload["jobId"] else {
        #expect(carrier == nil, "what is no job's is sent in no trace")
        continue
      }
      let trace = try #require(carrier, "what \(id) said was sent in no trace")
      traces[id, default: []].insert(trace.traceparent.split(separator: "-")[1])
    }
    #expect(Set(traces.keys) == ["job-1", "job-2"])
    #expect(traces.values.allSatisfy { $0.count == 1 }, "a job's messages in more than one trace")
    #expect(traces["job-1"] != traces["job-2"], "two jobs handed over in no trace share one trace")
    let ambientTrace = Substring(ambient.context.traceId.hexString)
    #expect(
      traces.values.allSatisfy { !$0.contains(ambientTrace) }, "a job ran in the worker's trace")
    #expect(
      traces["job-2"] == [job.trace.traceparent.split(separator: "-")[1]],
      "the held job states its trace")
  }
}

// sdk/wire/job-cancel-outcomes, JOBS.md § job:cancel-requested: asking for a job that is over to be
// stopped resolves with `accepted: false` and the job; one its store failed, answered with a message
// and no code, is rejected as errors/codes.json's busRequest says of a failure that states none.
@Test func eachCancelOutcomeSettlesAsItsCaseSays() throws {
  let outcomes = try StatedCase("job-cancel-outcomes", of: ProtocolData.sdkSuite(Checkout.tree))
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
        payload, on: descriptor.result)
      #expect(JSONValue.object(try descriptor.response(read)) == returns)
    } else {
      #expect(channel == descriptor.failure)
      let failure = projectFailure(
        payload, on: descriptor.failure)
      let code = try required(required(step, "fails").object, "code").text
      #expect((failure as? any RequestFailure)?.requestFailureCode.code == code)
    }
  }
  #expect(settled == 2, "the case settles one that is over and one that failed")
}
