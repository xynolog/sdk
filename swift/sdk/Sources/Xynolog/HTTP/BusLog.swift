import Foundation

func shownOnBus(_ value: JSONValue) -> JSONValue {
  switch value {
  case .object(let object):
    .object(
      object.reduce(into: [:]) { result, item in
        result[item.key] =
          credentialNames.contains(item.key) ? .string("[withheld]") : shownOnBus(item.value)
      })
  case .array(let values): .array(values.map(shownOnBus))
  default: value
  }
}
/// The bus log: with XYNOLOG_BUS_LOG set, a line on standard error for each frame the transport
/// sends or receives, each read of content and each upload, in the form of
/// protocol/specs/src/service-telemetry/log-lines.json's `bus`.
struct BusLog {
  private static let enabled =
    ProcessInfo.processInfo.environment[ServiceEnvironmentVariable.xynologBusLog].map {
      !$0.isEmpty
    } ?? false
  private static let table = serviceTelemetryLogLines.bus
  /// Each of the table's parts, in its order, with the one `BusPart` its text holds.
  private static let parts = table.parts.map { row in
    guard let part = BusPart.allCases.first(where: { row.text.contains("{\($0.rawValue)}") })
    else {
      preconditionFailure("The bus log's part \(row.text) holds no BusPart")
    }
    return (part, row)
  }

  /// The table's head of a line: `op`, and the frame's channel, or `content` for an upload or a
  /// read of content.
  private static func head(_ op: ServiceTelemetryLogLinesBusOpsItem, channel: String) -> String {
    table.line.replacingOccurrences(of: "{op}", with: op.rawValue)
      .replacingOccurrences(of: "{channel}", with: channel)
  }
  /// The line of one frame sent or received, or of one read or upload of content: its head, each
  /// part there is one of, and the payload as it is shown; nil for a payload that is not JSON.
  static func text(
    _ op: ServiceTelemetryLogLinesBusOpsItem, channel: String, payload: [String: JSONValue],
    scope: ResourceId?, correlationID: String?, traceparent: String?
  ) -> String? {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    guard let data = try? numbersRuled(encoder.encode(shownOnBus(.object(payload)))) else {
      return nil
    }
    var line = head(op, channel: channel)
    for (part, row) in parts {
      let value: String? =
        switch part {
        case .scope: scope?.value
        case .correlationId: correlationID
        // A traceparent's second field is the trace's id.
        case .traceId:
          traceparent.flatMap { $0.split(separator: "-").dropFirst().first.map(String.init) }
        }
      guard let value, !value.isEmpty else { continue }
      let shown = row.characters.map { String(value.prefix($0)) } ?? value
      line += row.text.replacingOccurrences(of: "{\(part.rawValue)}", with: shown)
    }
    return line + " " + String(decoding: data, as: UTF8.self)
  }
  static func line(
    _ op: ServiceTelemetryLogLinesBusOpsItem, channel: String, payload: [String: JSONValue],
    scope: ResourceId?, correlationID: String?, traceparent: String?
  ) {
    guard enabled,
      let line = text(
        op, channel: channel, payload: payload, scope: scope, correlationID: correlationID,
        traceparent: traceparent)
    else { return }
    write(line)
  }
  /// Writes the line of a frame a connection a handoff retired delivered, after the line of its
  /// receipt: its head, and the table's note in place of the parts and the payload.
  static func linger(channel: String) {
    guard enabled else { return }
    write(head(.linger, channel: channel) + " " + table.lingerNote)
  }
  private static func write(_ line: String) {
    FileHandle.standardError.write(Data((line + "\n").utf8))
  }
}
