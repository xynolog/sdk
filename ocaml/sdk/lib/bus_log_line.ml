(* Generated from protocol/specs/src/service-telemetry/log-lines.json. Do not edit.
   Regenerate: make generate (codegen/lib/bus/log_lines.ml) *)

type op = Emit | Recv | Sse | Put | Get | Linger

let op_text = function
  | Emit -> "EMIT"
  | Recv -> "RECV"
  | Sse -> "SSE"
  | Put -> "PUT"
  | Get -> "GET"
  | Linger -> "LINGER"

type part = Scope | Correlation_id | Trace_id

let part_text = function
  | Scope -> "scope"
  | Correlation_id -> "correlationId"
  | Trace_id -> "traceId"

let parts = [ Scope; Correlation_id; Trace_id ]
