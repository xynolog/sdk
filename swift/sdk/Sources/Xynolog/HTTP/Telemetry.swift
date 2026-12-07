import Foundation
import OpenTelemetryApi

struct TraceMap: Getter, Setter {
  func get(carrier: [String: String], key: String) -> [String]? { carrier[key].map { [$0] } }
  func set(carrier: inout [String: String], key: String, value: String) { carrier[key] = value }
}
/// `role`'s span, begun by the installed tracer. With `parent`, a trace as the wire carries one,
/// it is a child of the trace `parent` holds, read as W3C's `traceparent` whatever propagator the
/// process installed, or the root of a fresh trace when it holds none; without, a child of the
/// active span. A span the tracer does not record is in the trace it was asked to join, and in
/// none when it was asked to join none: it carries no trace to the gateway, as nothing recorded it.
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
  // when none is active, whatever parent it was given (SpanBuilderSdk.prepareSpan), and its noop
  // tracer gives a span with no parent fresh random ids (PropagatedSpanBuilder.startSpan). The span
  // it does not record is begun again, unrecorded, in the context it was asked to join, or in the
  // invalid context when that is none.
  let joined: SpanContext? =
    switch under {
    case .some(let parent): parent
    case .none: OpenTelemetry.instance.contextProvider.activeSpan?.context
    }
  return spanBuilder(
    role, channel: channel, scope: scope, attributes: attributes, from: DefaultTracer.instance
  ).setParent(joined ?? noTrace).startSpan()
}

/// The context of a span in no trace: W3C trace context writes nothing of it.
private let noTrace = SpanContext.create(
  traceId: TraceId.invalid, spanId: SpanId.invalid, traceFlags: TraceFlags(),
  traceState: TraceState())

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

/// The context a trace as the wire carries one names, read as W3C trace context whatever
/// propagator the process installed: none when its `traceparent` names no valid trace. The SDK
/// reads it itself and hands OpenTelemetry only the ids it read, as OpenTelemetry's own reader
/// stops the process on a `traceparent` whose version is not hex.
private func sentContext(_ carried: [String: String]) -> SpanContext? {
  guard let parent = carried["traceparent"].flatMap(TraceParent.init) else { return nil }
  return SpanContext.createFromRemoteParent(
    traceId: parent.traceId, spanId: parent.spanId, traceFlags: parent.flags,
    traceState: carried["tracestate"].flatMap(traceState) ?? TraceState())
}

/// A `traceparent` as W3C trace context reads one (Trace Context § 3.2): two lowercase hex digits
/// of version, never `ff`, then a trace id of 32, a parent id of 16 and flags of 2, each field
/// lowercase hex of its exact length after a `-`, and neither id all zero. Version `00` has those
/// four fields alone; a higher version is read as `00` for them, and anything it carries after its
/// flags begins with `-`.
private struct TraceParent {
  let traceId: TraceId
  let spanId: SpanId
  let flags: TraceFlags

  init?(_ text: String) {
    let wire = Array(text.utf8)
    let dash = UInt8(ascii: "-")
    guard wire.count >= 55, wire[2] == dash, wire[35] == dash, wire[52] == dash,
      let version = lowercaseHex(wire[0..<2]), version != 0xff,
      version == 0 ? wire.count == 55 : wire.count == 55 || wire[55] == dash,
      let traceHi = lowercaseHex(wire[3..<19]), let traceLo = lowercaseHex(wire[19..<35]),
      let span = lowercaseHex(wire[36..<52]), let flags = lowercaseHex(wire[53..<55]),
      traceHi != 0 || traceLo != 0, span != 0
    else { return nil }
    traceId = TraceId(idHi: traceHi, idLo: traceLo)
    spanId = SpanId(id: span)
    self.flags = TraceFlags(fromByte: UInt8(truncatingIfNeeded: flags))
  }
}

/// The number at most 16 lowercase hex `digits` write: none when any is not one.
private func lowercaseHex(_ digits: ArraySlice<UInt8>) -> UInt64? {
  var value: UInt64 = 0
  for digit in digits {
    switch digit {
    case UInt8(ascii: "0")...UInt8(ascii: "9"):
      value = value << 4 | UInt64(digit - UInt8(ascii: "0"))
    case UInt8(ascii: "a")...UInt8(ascii: "f"):
      value = value << 4 | UInt64(digit - UInt8(ascii: "a") + 10)
    default: return nil
    }
  }
  return value
}

/// A `tracestate` as W3C trace context reads one (Trace Context § 3.3): at most 32 list members,
/// each a key and a value, no key twice, apart by commas and optional white space, empty members
/// skipped. One that does not parse is none, discarded whole, and never touches the
/// `traceparent`.
private func traceState(_ text: String) -> TraceState? {
  let key = #/[a-z][a-z0-9_*/-]{0,255}|[a-z0-9][a-z0-9_*/-]{0,240}@[a-z][a-z0-9_*/-]{0,13}/#
  let value = #/[\x20-\x2B\x2D-\x3C\x3E-\x7E]{0,255}[\x21-\x2B\x2D-\x3C\x3E-\x7E]/#
  var entries: [TraceState.Entry] = []
  for listed in text.split(separator: ",", omittingEmptySubsequences: false) {
    let member = listed.trimmingCharacters(in: CharacterSet(charactersIn: " \t"))
    if member.isEmpty { continue }
    guard let equals = member.firstIndex(of: "=") else { return nil }
    let named = member[..<equals]
    let said = member[member.index(after: equals)...]
    guard named.wholeMatch(of: key) != nil, said.wholeMatch(of: value) != nil,
      !entries.contains(where: { $0.key == named }),
      let entry = TraceState.Entry(key: String(named), value: String(said))
    else { return nil }
    entries.append(entry)
  }
  return TraceState(entries: entries)
}

/// Run `body` in the trace `trace` names: a span begun in it continues that trace, as the work done
/// for a frame continues the trace it was delivered in (`ReceivedFrame.trace`), and a held job's
/// the trace it states (`HeldJob.trace`). `trace` is read as W3C's `traceparent` and `tracestate`,
/// whatever propagator the process installed, or none. It begins no span of its own. With no
/// trace, or one W3C trace context does not read, `body` runs in the context it was called in.
public func continuing<T>(
  _ trace: TraceCarrier?, _ body: () async throws -> T
) async rethrows -> T {
  guard let parent = trace.flatMap({ sentContext(propagated($0)) }) else {
    return try await body()
  }
  let held = DefaultTracer.instance.spanBuilder(spanName: "").setParent(parent).startSpan()
  return try await OpenTelemetry.instance.contextProvider.withActiveSpan(held, body)
}

/// Marks the arrival of a frame received on `channel`, sent under `sentUnder`, and delivers it:
/// `deliver` runs with the trace the frame is delivered in (``deliveredTrace(_:)``),
/// inside its `bus.recv:{channel}` span (``receivedSpan(channel:scope:sentUnder:)``), which ends
/// when `deliver` returns. The HTTP transport receives every frame through it, and the testing
/// kit's transport every frame it carries, so a frame arrives through either as it does over the
/// wire.
package func arriving<T>(
  channel: String, scope: ResourceId?, sentUnder: TraceCarrier?,
  _ deliver: (TraceCarrier?) throws -> T
) rethrows -> T {
  let received = receivedSpan(channel: channel, scope: scope, sentUnder: sentUnder)
  defer { received.end() }
  return try deliver(deliveredTrace(received))
}

/// The span of a frame received on `channel`, Protocol's `bus.recv:{channel}`: a child of the trace
/// it was sent under, or, when it was sent under none, the root of a trace of its own, never a
/// child of the active span.
func receivedSpan(channel: String, scope: ResourceId?, sentUnder: TraceCarrier?) -> any Span {
  transportSpan(
    .busRecvChannel, channel: channel, scope: scope, parent: sentUnder.map(propagated) ?? [:])
}

/// The trace a frame received in `received` is delivered in, which the work done for it continues
/// (Protocol's `Delivered.trace`): the span's. It is the span's own when the installed tracer
/// records it; else the trace the frame was sent under, when that names one; else none, as a trace
/// nothing recorded has nothing to join (``transportSpan(_:channel:scope:attributes:parent:)``).
func deliveredTrace(_ received: any Span) -> TraceCarrier? {
  carried(traceCarrier(received))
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

/// The trace a held job whose trace is `job` sends a message in (WORKER-CONTRACT T1): always the
/// job's. The active span's, when it is of the job's trace, the same trace id, so a span the
/// worker began for the job is the parent of what is sent in it; else, with a span of another
/// trace active or none, the job's carrier itself.
func jobSendingTrace(_ job: TraceCarrier) -> TraceCarrier {
  guard let active = activeTrace(),
    let activeTraceId = sentContext(propagated(active))?.traceId,
    activeTraceId == sentContext(propagated(job))?.traceId
  else { return job }
  return active
}

/// The trace `context` names, written as the wire carries a trace, W3C's `traceparent` and
/// `tracestate`, whatever propagator the process installed. A fresh trace's ids are never all zero:
/// a context of none is a caller that breaks that.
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
  init(_ resource: ResourceId) {
    span = transportSpan(
      .contentGet,
      attributes: [
        attributeResourceId: .string(resource.value), attributeContentStream: .bool(true),
      ])
  }
  func headers() -> [String: String] { traceCarrier(span) }
  func end() { span.end() }
}
