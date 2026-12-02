import Foundation
import OpenTelemetryApi
import OpenTelemetrySdk
import Testing

@testable import Xynolog

/// The tests that install a tracer or a propagator in the process, or hold to what is installed,
/// one at a time: what one of them installs, every test in the process runs under.
@Suite(.serialized) struct InstalledTelemetry {}

private let replyTraceId = "0af7651916cd43dd8448eb211c80319c"

/// The trace a claim's reply arrived in, with its sampled flag `flags`.
private func replyTrace(_ flags: String) -> TraceCarrier {
  TraceCarrier(traceparent: "00-\(replyTraceId)-b7ad6b7169203331-\(flags)")
}

/// The trace id and the flags of `trace`.
private func idAndFlags(_ trace: TraceCarrier) -> (id: Substring, flags: Substring) {
  let parts = trace.traceparent.split(separator: "-")
  return (parts[1], parts[3])
}

/// The trace a claim's reply sent under `trace` is received in, and so the trace the job it hands
/// over sends its messages in: its `bus.recv:job:claimed` span's, begun while `ambient` is the
/// active span.
private func jobTraceBegun(in trace: TraceCarrier?, under ambient: any Span) -> TraceCarrier {
  OpenTelemetry.instance.contextProvider.withActiveSpan(ambient) {
    wireTrace(
      receivedSpan(channel: Operations.jobClaim.result.name, scope: nil, sentUnder: trace))
  }
}

/// A span of the worker's own code, outside any job, in a fresh unsampled trace.
private func workersSpan() -> any Span {
  DefaultTracer.instance.spanBuilder(spanName: "the worker's code").setNoParent().startSpan()
}

private func installDefaultTelemetry() {
  OpenTelemetry.registerTracerProvider(tracerProvider: DefaultTracerProvider.instance)
  OpenTelemetry.registerPropagators(
    textPropagators: [W3CTraceContextPropagator()], baggagePropagator: W3CBaggagePropagator())
}

extension InstalledTelemetry {
  // WORKER-CONTRACT T1: with no tracer installed, a job whose reply carried no trace begins a fresh
  // one, unsampled (`-00`), whose ids OpenTelemetry draws from the system's random generator
  // (TraceId.random, SpanId.random). It is no other job's, and not the active span's.
  @Test func aTracelessJobBeginsAnUnsampledFreshTraceWithNoTracerInstalled() {
    let ambient = workersSpan()
    let first = idAndFlags(jobTraceBegun(in: nil, under: ambient))
    let second = idAndFlags(jobTraceBegun(in: nil, under: ambient))
    #expect(first.flags == "00")
    #expect(second.flags == "00")
    #expect(first.id != second.id, "two traceless jobs share one trace")
    #expect(
      first.id != Substring(ambient.context.traceId.hexString),
      "a job ran in the active span's trace")
    #expect(first.id != Substring(TraceId.invalid.hexString))
  }

  // WORKER-CONTRACT T1: with a tracer installed, a job whose reply carried no trace begins its
  // fresh trace through that tracer, so its sampler says whether it is sampled, and a trace the
  // sampler drops is still a fresh one, not the active span's.
  @Test func aTracelessJobsFreshTraceIsSampledAsTheInstalledTracersSamplerSays() {
    for (sampler, flags) in [(Samplers.alwaysOn, "01"), (Samplers.alwaysOff, "00")] {
      let traces = TracerProviderBuilder().with(sampler: sampler).build()
      OpenTelemetry.registerTracerProvider(tracerProvider: traces)
      defer {
        traces.shutdown()
        installDefaultTelemetry()
      }
      let ambient = workersSpan()
      let fresh = idAndFlags(jobTraceBegun(in: nil, under: ambient))
      #expect(fresh.flags == Substring(flags), "\(sampler.description)")
      #expect(
        fresh.id != Substring(ambient.context.traceId.hexString),
        "\(sampler.description): a job ran in the active span's trace")
    }
  }

  // Protocol's telemetry table: the span a frame is received in is `bus.recv:{channel}`, a
  // consumer span naming its channel, the root of a fresh trace when it was sent under none.
  @Test func aFrameSentUnderNoTraceIsReceivedInARootRecvSpan() throws {
    let traces = TracerProviderBuilder().build()
    OpenTelemetry.registerTracerProvider(tracerProvider: traces)
    defer {
      traces.shutdown()
      installDefaultTelemetry()
    }
    let span = try #require(
      receivedSpan(channel: Operations.jobClaim.result.name, scope: nil, sentUnder: nil)
        as? any ReadableSpan)
    defer { span.end() }
    let data = span.toSpanData()
    #expect(data.name == "bus.recv:job:claimed")
    #expect(data.kind == .consumer)
    #expect(data.attributes[attributeBusChannel] == .string(Operations.jobClaim.result.name))
    #expect(data.parentSpanId == nil, "a frame sent under no trace is received in a root")
  }

  // WORKER-CONTRACT T1: the span a claim's reply is received in, and so the job's trace, is a child
  // of the trace the reply was sent under, read as the wire carries it, W3C's `traceparent`, under
  // a propagator that reads none, and whether the installed tracer's sampler records the span or
  // drops it.
  @Test func aRepliesRecvSpanIsAChildOfItsTraceWhateverPropagatorAndSamplerAreInstalled() {
    let traces = TracerProviderBuilder().build()
    OpenTelemetry.registerTracerProvider(tracerProvider: traces)
    OpenTelemetry.registerPropagators(
      textPropagators: [B3Propagator()], baggagePropagator: W3CBaggagePropagator())
    defer {
      traces.shutdown()
      installDefaultTelemetry()
    }
    for flags in ["01", "00"] {
      let job = idAndFlags(jobTraceBegun(in: replyTrace(flags), under: workersSpan()))
      #expect(job.id == Substring(replyTraceId), "a reply sampled \(flags)")
      #expect(job.flags == Substring(flags))
    }
  }
}
