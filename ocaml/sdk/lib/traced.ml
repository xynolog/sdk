(* The trace [span] is in, as W3C Trace Context: none when it is no valid
   span. *)
let carrier span : Records.Trace_carrier.t option =
  let module Otel = Opentelemetry in
  let context = Otel.Span.to_span_ctx span in
  if Otel.Span_ctx.is_valid context then
    Some
      {
        traceparent =
          Bytes.to_string (Otel.Span_ctx.to_w3c_trace_context context);
        tracestate =
          (match Otel.Span_ctx.trace_state context with
          | "" -> None
          | stated -> Some stated);
      }
  else None

(* The trace the ambient span is in, which a request that has no span of its
   own is sent in. *)
let ambient () = Option.bind (Opentelemetry.Ambient_span.get ()) carrier

(* A span begun through the OpenTelemetry tracer the process installed, so
   that the installed sampler decides it: with no parent when [root], and under
   the ambient span otherwise. [f] runs in the span, handed the trace it is in,
   the span's context as W3C Trace Context, unsampled when the sampler dropped
   the span, and none when no tracer is installed; and [recorded], whether the
   tracer records the span. *)
let within ~root (name, kind) attributes f =
  let module Otel = Opentelemetry in
  if Otel.Tracer.enabled (Otel.Trace_provider.get ()) then
    let begun () =
      Otel.Trace_provider.with_
        ~kind:
          (match kind with
          | Telemetry.Client -> Otel.Span_kind.Span_kind_client
          | Producer -> Span_kind_producer
          | Consumer -> Span_kind_consumer)
        ~attrs:
          (List.map
             (fun (key, value) ->
               ( key,
                 match value with
                 | Telemetry.String text -> `String text
                 | Int number -> `Int number
                 | Bool flag -> `Bool flag ))
             attributes)
        name
        (fun span -> f ~recorded:(Otel.Span.is_recording span) (carrier span))
    in
    if root then
      Opentelemetry_ambient_context.with_key_unbound Otel.Span.k_ambient begun
    else begun ()
  else f ~recorded:false None

(* Whether the ambient span is a valid span of the trace [trace] states: one
   of its trace id. *)
let ambient_in (trace : Records.Trace_carrier.t) =
  let module Otel = Opentelemetry in
  match
    ( Otel.Ambient_span.get (),
      Otel.Span_ctx.of_w3c_trace_context (Bytes.of_string trace.traceparent) )
  with
  | Some span, Ok stated ->
      Otel.Span_ctx.is_valid (Otel.Span.to_span_ctx span)
      && Otel.Trace_id.compare (Otel.Span.trace_id span)
           (Otel.Span_ctx.trace_id stated)
         = 0
  | _ -> false

(* The headers a request sent in [trace] carries. *)
let headers (trace : Records.Trace_carrier.t) =
  match Records.Trace_carrier.to_json trace with
  | `Assoc members ->
      List.filter_map
        (function header, `String value -> Some (header, value) | _ -> None)
        members
  | _ -> []
