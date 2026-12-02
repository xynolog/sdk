module T = Xynolog.Telemetry
module Otel = Opentelemetry

let text value = `String value

let number value =
  text (Int64.to_string (Int64.of_float (value *. 1_000_000_000.)))

let attributes pairs =
  `List
    (List.map
       (fun (key, value) ->
         let name, value =
           match value with
           | T.String value -> ("stringValue", text value)
           | T.Int value -> ("intValue", text (string_of_int value))
           | T.Bool value -> ("boolValue", `Bool value)
         in
         `Assoc [ ("key", text key); ("value", `Assoc [ (name, value) ]) ])
       pairs)

let otel_attributes pairs =
  `List
    (List.filter_map
       (fun (key, (value : Otel.Value.t)) ->
         Option.map
           (fun (name, value) ->
             `Assoc [ ("key", text key); ("value", `Assoc [ (name, value) ]) ])
           (match value with
           | `String value -> Some ("stringValue", text value)
           | `Int value -> Some ("intValue", text (string_of_int value))
           | `Bool value -> Some ("boolValue", `Bool value)
           | `Float value -> Some ("doubleValue", `Float value)
           | `None -> None))
       pairs)

(* A span the installed OpenTelemetry tracer recorded, as OTLP's JSON writes
   it: with its own ids and its parent's, which the SDK's sink does not
   know. *)
let otel_span (span : Otel.Span.t) =
  let kind =
    match Otel.Span.kind span with
    | Some Otel.Span_kind.Span_kind_internal -> 1
    | Some Span_kind_server -> 2
    | Some Span_kind_client -> 3
    | Some Span_kind_producer -> 4
    | Some Span_kind_consumer -> 5
    | Some Span_kind_unspecified | None -> 0
  in
  `Assoc
    ([
       ("traceId", text (Otel.Trace_id.to_hex (Otel.Span.trace_id span)));
       ("spanId", text (Otel.Span_id.to_hex (Otel.Span.id span)));
       ("name", text Otel.Proto.Trace.(span.name));
       ("kind", `Int kind);
       ( "startTimeUnixNano",
         text (Int64.to_string Otel.Proto.Trace.(span.start_time_unix_nano)) );
       ( "endTimeUnixNano",
         text (Int64.to_string Otel.Proto.Trace.(span.end_time_unix_nano)) );
       ("attributes", otel_attributes (Otel.Span.attrs span));
     ]
    @
    if Otel.Proto.Trace.span_has_parent_span_id span then
      [
        ( "parentSpanId",
          text
            (Otel.Span_id.to_hex
               (Otel.Span_id.of_bytes Otel.Proto.Trace.(span.parent_span_id)))
        );
      ]
    else [])

(* The SDK's telemetry sink, exporting to the OTLP receiver through [post];
   and, installed as the process's OpenTelemetry tracer, one whose sampler is
   the one OTEL_TRACES_SAMPLER names, so that a frame the SDK receives in a
   span of its own is delivered in it when the sampler records it. The sink
   exports a span only where that sampler would record it, so a sampler that
   drops every span leaves only the counters. *)
let make ~id ~post =
  let sampler = Otel.Trace_sampler.of_env () in
  let recorded = ref [] in
  Otel.Trace_sampler.set (Some sampler);
  Otel.Trace_provider.set
    {
      Otel.Tracer.emit =
        Otel.Emitter.make ~signal_name:"spans"
          ~emit:(fun spans -> recorded := List.rev_append spans !recorded)
          ();
      clock = (Otel.Trace_provider.get ()).clock;
    };
  let sampled () =
    fst
      (Otel.Trace_sampler.decide sampler ~parent:No_parent ~random:true
         ~trace_state:"" (Otel.Trace_id.create ()))
  in
  let spans = ref [] in
  let counters = ref [] in
  let telemetry : T.t =
    {
      span = (fun span -> if sampled () then spans := span :: !spans);
      increment = (fun point -> counters := point :: !counters);
    }
  in
  let span (value : T.span) =
    let kind =
      match value.kind with T.Client -> 3 | T.Producer -> 4 | T.Consumer -> 5
    in
    let trace_id =
      match value.trace with
      | Some (trace : Xynolog.Records.Trace_carrier.t)
        when String.length trace.traceparent = 55 ->
          String.sub trace.traceparent 3 32
      | _ -> id ()
    in
    `Assoc
      [
        ("traceId", text trace_id);
        ("spanId", text (String.sub (id ()) 0 16));
        ("name", text value.name);
        ("kind", `Int kind);
        ("startTimeUnixNano", number value.started);
        ("endTimeUnixNano", number value.ended);
        ("attributes", attributes value.attributes);
      ]
  in
  let metric (point : T.counter) =
    `Assoc
      [
        ("name", text point.name);
        ( "sum",
          `Assoc
            [
              ("aggregationTemporality", `Int 1);
              ("isMonotonic", `Bool true);
              ( "dataPoints",
                `List
                  [
                    `Assoc
                      [
                        ("timeUnixNano", number point.time);
                        ("asInt", text "1");
                        ("attributes", attributes point.attributes);
                      ];
                  ] );
            ] );
      ]
  in
  let export path resource scope items values =
    if values <> [] then
      post path
        (Yojson.Safe.to_string
           (`Assoc
              [
                ( resource,
                  `List
                    [
                      `Assoc
                        [ (scope, `List [ `Assoc [ (items, `List values) ] ]) ];
                    ] );
              ]))
  in
  let flush () =
    let pending_spans =
      List.rev_map span !spans @ List.rev_map otel_span !recorded
    in
    let pending_metrics = List.rev_map metric !counters in
    spans := [];
    recorded := [];
    counters := [];
    export "/v1/traces" "resourceSpans" "scopeSpans" "spans" pending_spans;
    export "/v1/metrics" "resourceMetrics" "scopeMetrics" "metrics"
      pending_metrics
  in
  (telemetry, flush)
