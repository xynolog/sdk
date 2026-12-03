(* Generated from protocol/specs/src/service-telemetry/log-lines.json; do not edit.
   Regenerate: make generate (codegen/lib/bus/log_lines.ml) *)

type part = Scope | Correlation_id | Trace_id

let part_text = function
  | Scope -> "scope"
  | Correlation_id -> "correlationId"
  | Trace_id -> "traceId"

let parts = [ Scope; Correlation_id; Trace_id ]
