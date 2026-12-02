import Foundation
import OpenTelemetryApi

struct TraceMap: Getter, Setter {
  func get(carrier: [String: String], key: String) -> [String]? { carrier[key].map { [$0] } }
  func set(carrier: inout [String: String], key: String, value: String) { carrier[key] = value }
}
/// `role`'s span, begun by the installed tracer. With `parent`, a trace as the wire carries one,
/// it is a child of the trace `parent` holds, read as W3C's `traceparent` whatever propagator the
/// process installed, or the root of a fresh trace when it holds none; without, a child of the
/// active span.
func transportSpan(
  _ role: TransportSpan, channel: String? = nil, scope: ResourceId? = nil,
  attributes: [String: AttributeValue] = [:], parent: [String: String]? = nil
) -> any Span {
  let under = parent.map(sentContext)
  let span = started(
    spanBuilder(
      role, channel: channel, scope: scope, attributes: attributes,
      from: OpenTelemetry.instance.tracerProvider.get(instrumentationName: "Xynolog")),
    under: under)
  if span.isRecording { return span }
  // OpenTelemetry's SDK gives a span its sampler drops the active span's context, or a fresh one
  // when none is active, whatever parent it was given (SpanBuilderSdk.prepareSpan). The span it
  // does not record is begun again, unrecorded, where it was asked to be.
  return started(
    spanBuilder(
      role, channel: channel, scope: scope, attributes: attributes, from: DefaultTracer.instance),
    under: under)
}

/// The span `builder` begins: when `under` is nil, a child of the active span; else a child of the
/// context it holds, or the root of a fresh trace when it holds none.
private func started(_ builder: any SpanBuilder, under: SpanContext??) -> any Span {
  switch under {
  case .some(.some(let parent)): builder.setParent(parent)
  case .some(.none): builder.setNoParent()
  case .none: break
  }
  return builder.startSpan()
}

/// The context a trace as the wire carries one names, read as W3C's `traceparent` whatever
/// propagator the process installed: none when it names no valid one.
private func sentContext(_ carried: [String: String]) -> SpanContext? {
  W3CTraceContextPropagator().extract(carrier: carried, getter: TraceMap())
}

/// The span of a frame received on `channel`, Protocol's `bus.recv:{channel}`: a child of the trace
/// it was sent under, or, when it was sent under none, the root of a trace of its own, never a
/// child of the active span.
func receivedSpan(channel: String, scope: ResourceId?, sentUnder: TraceCarrier?) -> any Span {
  transportSpan(
    .busRecvChannel, channel: channel, scope: scope, parent: sentUnder.map(propagated) ?? [:])
}

/// The trace a frame received in `received`, sent under `sentUnder`, is delivered in, which the
/// work done for it continues (Protocol's `Delivered.trace`): the span's when the installed tracer
/// records it; else the trace it was sent under, when that names one; else none, as a trace nothing
/// recorded has nothing to join. A span the tracer does not record is begun in the context it was
/// asked to be (``transportSpan(_:channel:scope:attributes:parent:)``), so it is in the trace the
/// frame was sent under, or in one no tracer began.
func deliveredTrace(_ received: any Span, sentUnder: TraceCarrier?) -> TraceCarrier? {
  if received.isRecording { return wireTrace(received.context) }
  guard let sentUnder, sentContext(propagated(sentUnder)) != nil else { return nil }
  return wireTrace(received.context)
}

/// The builder of `role`'s span from `tracer`, its name, kind and attributes as Protocol's
/// telemetry table states them.
func spanBuilder(
  _ role: TransportSpan, channel: String?, scope: ResourceId?,
  attributes: [String: AttributeValue], from tracer: any Tracer
) -> any SpanBuilder {
  guard let row = telemetrySpans.first(where: { $0.name == role.rawValue }),
    let kind = SpanKind(rawValue: row.kind)
  else {
    preconditionFailure("Unsupported telemetry span \(role)")
  }
  let name: String
  if let channel {
    name = role.rawValue.replacingOccurrences(of: "{channel}", with: channel)
  } else {
    precondition(!role.rawValue.contains("{channel}"), "A bus span needs its channel")
    name = role.rawValue
  }
  let builder = tracer.spanBuilder(spanName: name).setSpanKind(spanKind: kind)
  if let channel { builder.setAttribute(key: attributeBusChannel, value: channel) }
  if let scope { builder.setAttribute(key: attributeBusScope, value: scope.value) }
  for (key, value) in attributes { builder.setAttribute(key: key, value: value) }
  return builder
}

/// `carried`'s members by their wire names, as W3C trace context reads a carrier.
func propagated(_ carried: TraceCarrier) -> [String: String] {
  do {
    return try JSONDecoder().decode(
      [String: String].self, from: JSONEncoder().encode(carried))
  } catch {
    preconditionFailure("A TraceCarrier is members of text: \(error)")
  }
}

/// The trace W3C trace context's `fields` carry, as the wire states one: its `traceparent` and
/// `tracestate`, or none when it wrote no `traceparent`, as each SDK reads a trace to carry.
func carried(_ fields: [String: String]) -> TraceCarrier? {
  fields["traceparent"].map { TraceCarrier(traceparent: $0, tracestate: fields["tracestate"]) }
}

/// The trace of the span its caller is in, as the wire carries one: none when no span is active.
func activeTrace() -> TraceCarrier? {
  OpenTelemetry.instance.contextProvider.activeSpan.flatMap { carried(traceCarrier($0)) }
}

/// The trace `context` names, written as the wire carries a trace, W3C's `traceparent` and
/// `tracestate`, whatever propagator the process installed. A started span is in a valid trace, the
/// noop tracer's root among them, and a fresh trace's ids are never all zero: a context of none is
/// a tracer that breaks OpenTelemetry's contract.
func wireTrace(_ context: SpanContext) -> TraceCarrier {
  var fields: [String: String] = [:]
  W3CTraceContextPropagator().inject(spanContext: context, carrier: &fields, setter: TraceMap())
  guard let trace = carried(fields) else {
    preconditionFailure("A trace to carry names no valid one: \(context)")
  }
  return trace
}

/// A trace of its own, begun through no tracer and in no span, for a held job whose claim's reply
/// its transport delivered in none (WORKER-CONTRACT T1): a reply is received in at most one span,
/// its transport's, and one no tracer recorded leaves nothing for the job to join. Its trace id and
/// span id are drawn from the system's secure random source, each 64-bit word of them never zero,
/// so neither is all zero, and it is written unsampled (`-00`), as W3C's flag says only that the
/// caller may have recorded it and nothing did.
func freshTrace() -> TraceCarrier {
  var secret = SystemRandomNumberGenerator()
  func drawn() -> UInt64 { UInt64.random(in: 1 ... .max, using: &secret) }
  return wireTrace(
    SpanContext.create(
      traceId: TraceId(idHi: drawn(), idLo: drawn()), spanId: SpanId(id: drawn()),
      traceFlags: TraceFlags(), traceState: TraceState()))
}

/// The headers that carry the trace `span` is in to the gateway: W3C's `traceparent` and
/// `tracestate`, whatever propagator the process installed, as the gateway reads a trace.
func traceCarrier(_ span: any Span) -> [String: String] {
  var fields: [String: String] = [:]
  W3CTraceContextPropagator().inject(
    spanContext: span.context, carrier: &fields, setter: TraceMap())
  return fields
}

extension HttpTransport {
  func sent(channel: String, scope: ResourceId?) {
    if sentCounter == nil {
      sentCounter = OpenTelemetry.instance.meterProvider.get(name: "Xynolog").counterBuilder(
        name: TransportMetric.xynologBusSent.rawValue
      ).build()
    }
    var attributes: [String: AttributeValue] = [attributeBusChannel: .string(channel)]
    if let scope { attributes[attributeBusScope] = .string(scope.value) }
    sentCounter?.add(value: 1, attributes: attributes)
  }
}

actor StreamingReadTrace {
  private let span: any Span
  /// The id of the trace the read is in.
  nonisolated let traceID: String
  init(_ resource: ResourceId) {
    span = transportSpan(
      .contentGet,
      attributes: [
        attributeResourceId: .string(resource.value), attributeContentStream: .bool(true),
      ])
    traceID = span.context.traceId.hexString
  }
  func headers() -> [String: String] { traceCarrier(span) }
  func end() { span.end() }
}
