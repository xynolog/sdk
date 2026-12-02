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

/// The trace the job a claim's reply sent under `trace` hands over sends its messages in, the reply
/// received while `ambient` is the active span: the trace the HTTP transport delivers it in, from
/// its one `bus.recv:job:claimed` span, or, when it delivers it in none, the job's fresh trace, as
/// the worker takes it.
private func jobTraceBegun(in trace: TraceCarrier?, under ambient: any Span) -> TraceCarrier {
  OpenTelemetry.instance.contextProvider.withActiveSpan(ambient) {
    let received = receivedSpan(
      channel: Operations.jobClaim.result.name, scope: nil, sentUnder: trace)
    defer { received.end() }
    return deliveredTrace(received, sentUnder: trace) ?? freshTrace()
  }
}

/// A span of the worker's own code, outside any job, in a fresh unsampled trace.
private func workersSpan() -> any Span {
  DefaultTracer.instance.spanBuilder(spanName: "the worker's code").setNoParent().startSpan()
}

/// The process's telemetry as OpenTelemetry's defaults leave it: no tracer, and W3C's propagators.
func installDefaultTelemetry() {
  OpenTelemetry.registerTracerProvider(tracerProvider: DefaultTracerProvider.instance)
  OpenTelemetry.registerPropagators(
    textPropagators: [W3CTraceContextPropagator()], baggagePropagator: W3CBaggagePropagator())
}

extension InstalledTelemetry {
  // WORKER-CONTRACT T1: with no tracer installed, a job whose reply carried no trace is in a fresh
  // one, begun through no tracer, unsampled (`-00`), whose ids are drawn from the system's secure
  // random source. It is no other job's, and not the active span's.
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

  // WORKER-CONTRACT T1: with a tracer installed, a job whose reply carried no trace is in the trace
  // its reply's recv span roots when the sampler records that span, sampled; when the sampler drops
  // it, the job is in a fresh trace begun through no tracer, unsampled. Neither is the active
  // span's.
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

  // EVENT-BUS § Trace context on a relayed frame: the trace of the span its caller is in, which a
  // bus's emit and request carry, and the headers a request carries it in, are what W3C trace
  // context writes of the span's own context, whatever propagator the process installed: none, or
  // one that writes none (B3's). A span begun in a carried trace is its child.
  @Test func theActiveSpansTraceIsWrittenAsW3CWhateverPropagatorIsInstalled() {
    let traces = TracerProviderBuilder().build()
    OpenTelemetry.registerTracerProvider(tracerProvider: traces)
    defer {
      traces.shutdown()
      installDefaultTelemetry()
    }
    let reply = replyTrace("01")
    let propagators: [[any TextMapPropagator]] = [[], [B3Propagator()]]
    for installed in propagators {
      OpenTelemetry.registerPropagators(
        textPropagators: installed, baggagePropagator: W3CBaggagePropagator())
      let span = transportSpan(
        .busEmitChannel, channel: Channels.beckonSparkle.name, parent: propagated(reply))
      defer { span.end() }
      #expect(span.context.traceId.hexString == replyTraceId, "\(installed)")
      #expect(span.context.spanId.hexString != "b7ad6b7169203331", "\(installed)")
      let written = wireTrace(span.context)
      #expect(
        written.traceparent.hasPrefix("00-\(replyTraceId)-\(span.context.spanId.hexString)-"),
        "\(installed)")
      #expect(
        OpenTelemetry.instance.contextProvider.withActiveSpan(span) { activeTrace() } == written,
        "\(installed)")
      #expect(carried(traceCarrier(span)) == written, "\(installed)")
    }
  }

  // An app continues a trace it holds, a frame's or a held job's: a span it begins inside
  // `continuing` is a child of the carried trace, read as W3C trace context whatever propagator the
  // process installed, none or one that reads none (B3's), whatever span was active around it.
  // With no trace, or one W3C trace context does not read, the span is the active span's child.
  @Test func aSpanContinuingACarriedTraceIsItsChildWhateverPropagatorIsInstalled() async throws {
    let traces = TracerProviderBuilder().build()
    OpenTelemetry.registerTracerProvider(tracerProvider: traces)
    defer {
      traces.shutdown()
      installDefaultTelemetry()
    }
    let propagators: [[any TextMapPropagator]] = [[], [B3Propagator()]]
    for installed in propagators {
      OpenTelemetry.registerPropagators(
        textPropagators: installed, baggagePropagator: W3CBaggagePropagator())
      let ambient = appsTracer().spanBuilder(spanName: "the app's own").setNoParent().startSpan()
      defer { ambient.end() }

      let work = await appsWork(continuing: replyTrace("01"), under: ambient)
      let continued = try #require(work as? any ReadableSpan).toSpanData()
      #expect(continued.traceId.hexString == replyTraceId, "\(installed)")
      #expect(continued.parentSpanId?.hexString == "b7ad6b7169203331", "\(installed)")

      let unread: [TraceCarrier?] = [nil, TraceCarrier(traceparent: "not a traceparent")]
      for trace in unread {
        let ownWork = await appsWork(continuing: trace, under: ambient)
        let own = try #require(ownWork as? any ReadableSpan).toSpanData()
        #expect(own.traceId == ambient.context.traceId, "\(installed) \(String(describing: trace))")
        #expect(own.parentSpanId == ambient.context.spanId, "\(installed)")
      }
    }
  }
}

/// The tracer an application begins its own spans with, from the installed provider.
private func appsTracer() -> any Tracer {
  OpenTelemetry.instance.tracerProvider.get(instrumentationName: "the app")
}

/// The span an application begins inside `continuing(trace)` while `ambient` is the active span,
/// ended.
private func appsWork(
  continuing trace: TraceCarrier?, under ambient: any Span
) async -> any Span {
  let work = await OpenTelemetry.instance.contextProvider.withActiveSpan(ambient) {
    await continuing(trace) { appsTracer().spanBuilder(spanName: "the app's work").startSpan() }
  }
  work.end()
  return work
}
