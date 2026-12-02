module Otel = Opentelemetry

(* Runs [f] with an OpenTelemetry tracer installed whose sampler is
   [sampler], handed what gives the spans the tracer has recorded. *)
let with_tracer sampler f =
  let recorded = ref [] in
  let tracer =
    {
      Otel.Tracer.emit =
        Otel.Emitter.make ~signal_name:"spans"
          ~emit:(fun spans -> recorded := !recorded @ spans)
          ();
      clock = (Otel.Trace_provider.get ()).clock;
    }
  in
  Fun.protect
    ~finally:(fun () ->
      Otel.Trace_provider.clear ();
      Otel.Trace_sampler.set None)
    (fun () ->
      Otel.Trace_provider.set tracer;
      Otel.Trace_sampler.set (Some sampler);
      f (fun () -> !recorded))

(* A recorded span's context as a W3C traceparent writes it, its flags left
   out. *)
let trace_of span =
  "00-"
  ^ Otel.Trace_id.to_hex (Otel.Span.trace_id span)
  ^ "-"
  ^ Otel.Span_id.to_hex (Otel.Span.id span)
