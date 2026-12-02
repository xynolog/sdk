// Generated from protocol/specs/src/service-telemetry/log-lines.json; do not edit.
// Regenerate: make generate (codegen/lib/bus/log_lines.ml)
import Foundation

/// What a bus log line says was done: each of the table's ops.
enum BusOp: String, Sendable, CaseIterable {
  case emit = "EMIT"
  case recv = "RECV"
  case sse = "SSE"
  case put = "PUT"
  case get = "GET"
  case linger = "LINGER"
}

/// What may follow a bus log line's head, in the table's order: each part's placeholder, which the part's text holds in braces after its label.
enum BusPart: String, Sendable, CaseIterable {
  case scope = "scope"
  case correlationId = "correlationId"
  case traceId = "traceId"
}
