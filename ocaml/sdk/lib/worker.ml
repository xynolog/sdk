module B = Bus_registry
module J = Yojson.Safe.Util

type phase = Claimed | Started | Settled

type held = {
  http : Http_wire.t;
  client_id : string;
  trace : Records.Trace_carrier.t;
  record : Records.Held_job_record.t;
  commit_timeout_ms : int;
  anchor : Identifiers.Annotation_id.t option;
  lock : Eio.Mutex.t;
  on_activity : unit -> unit;
  on_settled : bool -> unit;
  settled : unit Eio.Promise.t * unit Eio.Promise.u;
  mutable phase : phase;
  cancellation : bool State_value.t * bool State_value.writer;
  mutable durability : (int * Enums.Durability_evidence.t) option;
}

type claim =
  | Held of held
  | Failed
  | Empty
  | Refused of Records.Claim_refusal.t

include Held_job_members.Held_job_record.Make (struct
  type t = held

  let record job = job.record
end)

let text value = `String value
let trace job = job.trace
let id job = Identifiers.Job_id.to_string (job_id job)
let attempt job = retry_count job + 1

let accepts ~filters ~announcement =
  let verb = J.member "jobType" announcement in
  let job_type =
    match verb with
    | `String value -> Enums.Job_type.of_string value
    | _ -> None
  in
  let motivation value =
    match J.member "params" value with
    | `Assoc _ as params -> J.member "motivation" params
    | _ -> `Null
  in
  J.to_list filters
  |> List.exists (fun filter ->
      J.member "jobType" filter = verb
      &&
      match job_type with
      | Some Enums.Job_type.Yield -> true
      | Some Enums.Job_type.Mark ->
          let wanted = motivation filter in
          wanted <> `Null && wanted = motivation announcement
      | None -> false)

let annotation_id job = job.anchor
let resource job = Identifiers.Resource_id.to_string (resource_id job)

let anchor job =
  Option.map Identifiers.Annotation_id.to_string (annotation_id job)

let cursors =
  Option.map
    (List.map (fun (unit, cursor) ->
         (unit, Records.Unit_cursor.of_model cursor)))

let say job channel record =
  ignore
    (Http_wire.emit job.http ~client_id:job.client_id ~trace:job.trace channel
       (Yojson.Raw.to_string record));
  job.on_activity ()

let locked job f = Lock.exclusively ~protect:false job.lock f

let start job =
  locked job (fun () ->
      if job.phase = Claimed then (
        say job B.Channels.job_start
          (Records.Job_start_command.to_json
             {
               field_user_id = None;
               resource_id = resource job;
               job_id = id job;
               job_type = job_type job;
               annotation_id = anchor job;
               attempt = Some (attempt job);
             });
        job.phase <- Started))

let running job f = locked job (fun () -> if job.phase <> Settled then f ())

let progress job (progress : Records.Job_progress.t) =
  running job (fun () ->
      let annotation_id = anchor job in
      say job B.Channels.job_report_progress
        (Records.Job_report_progress_command.to_json
           {
             field_user_id = None;
             resource_id = resource job;
             job_id = id job;
             job_type = job_type job;
             attempt = Some (attempt job);
             annotation_id;
             percentage = progress.percentage;
             progress =
               Some
                 {
                   progress with
                   annotation_id =
                     (match annotation_id with
                     | None -> progress.annotation_id
                     | anchored -> anchored);
                 };
           }))

let checkpoint job (reached : Records.Job_checkpoint.t) =
  running job (fun () ->
      say job B.Channels.job_checkpoint
        (Records.Job_checkpoint_command.to_json
           {
             field_user_id = None;
             job_id = id job;
             completed_units = reached.completed_units;
             unit_cursors = cursors reached.unit_cursors;
           }))

let commit job subscription ~correlation_id ?timeout_ms ~resource ~annotations
    () =
  let timeout_ms = Option.value timeout_ms ~default:job.commit_timeout_ms in
  let request operation fields =
    let correlation_id = correlation_id () in
    let send () =
      ignore
        (Http_wire.emit job.http ~client_id:job.client_id ~correlation_id
           ~trace:job.trace (B.request operation)
           (Yojson.Safe.to_string (`Assoc fields)))
    in
    Subscription.request subscription ~timeout_ms ~correlation_id operation
      ~send
  in
  let record rank evidence =
    match job.durability with
    | Some (prior, _) when prior >= rank -> ()
    | _ -> job.durability <- Some (rank, evidence)
  in
  locked job (fun () ->
      if job.phase = Settled then
        invalid_arg ("Job " ^ id job ^ " is already settled: it cannot commit")
      else
        match List.rev annotations with
        | [] -> Ok ()
        | last :: _ -> (
            let resource =
              ("resourceId", text (Identifiers.Resource_id.to_string resource))
            in
            match
              request B.Operations.mark_commit
                [
                  resource;
                  ("jobId", text (id job));
                  ("annotations", `List annotations);
                ]
            with
            | exception Http_wire.Failed failure ->
                Error (Request_outcome.of_http failure)
            | Ok (Subscription.Result _) ->
                record 0 Enums.Durability_evidence.Acknowledged;
                Ok ()
            | Ok (Subscription.Failure payload) ->
                Error (Request_outcome.of_failure payload)
            | Error (Subscription.Timeout as unanswered) ->
                let evidence =
                  try
                    match
                      request B.Operations.browse_annotation_requested
                        [ resource; ("annotationId", J.member "id" last) ]
                    with
                    | Ok (Subscription.Result _) ->
                        (0, Enums.Durability_evidence.Probe_confirmed)
                    | Ok (Subscription.Failure _) ->
                        (1, Enums.Durability_evidence.Probe_refused)
                    | Error _ -> (2, Enums.Durability_evidence.Probe_unreachable)
                  with Http_wire.Failed _ ->
                    (2, Enums.Durability_evidence.Probe_unreachable)
                in
                let rank, label = evidence in
                record rank label;
                if rank = 0 then Ok ()
                else Error (Request_outcome.of_error unanswered)
            | Error error -> Error (Request_outcome.of_error error)))

let durability job = Option.map snd job.durability

let settle job ~completed send =
  locked job (fun () ->
      if job.phase <> Settled then (
        send ();
        job.phase <- Settled;
        Eio.Promise.resolve (snd job.settled) ();
        job.on_settled completed))

let cancel ?reached job =
  settle job ~completed:false (fun () ->
      say job B.Channels.job_cancel
        (Records.Job_cancel_command.to_json
           {
             field_user_id = None;
             resource_id = resource job;
             job_id = id job;
             job_type = job_type job;
             annotation_id = anchor job;
             completed_units =
               Option.bind reached (fun (reached : Records.Job_reached.t) ->
                   reached.completed_units);
             unit_cursors =
               Option.bind reached (fun (reached : Records.Job_reached.t) ->
                   cursors reached.unit_cursors);
           }))

let will_retry_after ~retry_count ~max_retries failure_class =
  retry_count < max_retries
  &&
  match failure_class with
  | Some (Enums.Failure_class.Deterministic | Enums.Failure_class.Withheld) ->
      false
  | _ -> true

let fail ?failure job ~error =
  let will_retry =
    will_retry_after ~retry_count:(retry_count job)
      ~max_retries:(max_retries job)
      (Option.bind failure (fun (failure : Records.Job_failure.t) ->
           failure.failure_class))
  in
  let reached read = Option.bind failure read in
  settle job ~completed:false (fun () ->
      say job B.Channels.job_fail
        (Records.Job_fail_command.to_json
           {
             field_user_id = None;
             resource_id = resource job;
             job_id = id job;
             job_type = job_type job;
             attempt = Some (attempt job);
             annotation_id = anchor job;
             error;
             completed_units =
               reached (fun (failure : Records.Job_failure.t) ->
                   failure.completed_units);
             unit_cursors =
               reached (fun (failure : Records.Job_failure.t) ->
                   cursors failure.unit_cursors);
             failure_class =
               reached (fun (failure : Records.Job_failure.t) ->
                   failure.failure_class);
             will_retry = Some will_retry;
             durability = durability job;
           }))

(* A claimed job's params read as its job type's schema, with what the
   dispatcher adds left out (WORKER-CONTRACT R3): the annotation the job is
   anchored to, the one a yield job's context is focused on, or what its
   job:fail says of the first fault. A yield job focused on a resource is
   anchored to none, and so is a mark job. *)
let anchor_of (record : Records.Held_job_record.t) =
  let sent =
    Yojson.Raw.to_string
      (`Assoc (Records.Job_params.of_model record.params).extra)
  in
  let read schema =
    Models.decode schema sent
    |> Result.map_error (fun error ->
        "the params of a `"
        ^ Enums.Job_type.to_string record.job_type
        ^ "` job are not `" ^ Models.name schema ^ "`'s: "
        ^ Refusals.said (Refusals.fault_of error))
  in
  match record.job_type with
  | Enums.Job_type.Mark ->
      read Models.mark_job_params |> Result.map (fun _ -> None)
  | Yield ->
      read Models.generation_job_params
      |> Result.map (fun generation ->
          match
            (Records.Generation_job_params.of_model generation).context.focus
          with
          | Records.Gathered_context_focus.Annotation focus -> (
              match Identifiers.Annotation_id.of_string focus.annotation.id with
              | Ok id -> Some id
              | Error _ ->
                  invalid_arg "a read annotation's id is an AnnotationId")
          | Resource _ -> None)

(* A trace nothing records: a W3C traceparent of a trace id and a span id
   drawn from the system's cryptographic source, never all zeros,
   unsampled. *)
let unrecorded_trace () =
  let rec nonzero bytes =
    let id = Mirage_crypto_rng_unix.getrandom bytes in
    if String.for_all (Char.equal '\000') id then nonzero bytes else id
  in
  let hex id =
    String.concat ""
      (List.map
         (fun byte -> Printf.sprintf "%02x" (Char.code byte))
         (List.of_seq (String.to_seq id)))
  in
  {
    Records.Trace_carrier.traceparent =
      String.concat "-" [ "00"; hex (nonzero 16); hex (nonzero 8); "00" ];
    tracestate = None;
  }

(* A trace begun for a job whose reply carried none (WORKER-CONTRACT T1).
   With an OpenTelemetry tracer installed, its root is the SDK's
   bus.recv:job:claimed span (sdk-telemetry/telemetry.json), begun through
   that tracer with no parent, the ambient span left out, so that the
   installed sampler decides it: a span it records gives the trace its
   context, and one it does not, or none installed, a trace nothing records,
   never the ambient span's. *)
let fresh_trace () =
  let module Otel = Opentelemetry in
  if Otel.Tracer.enabled (Otel.Trace_provider.get ()) then
    let prefix, kind = Telemetry_facts.bus_recv in
    let channel = B.name B.Channels.job_claimed in
    Opentelemetry_ambient_context.with_key_unbound Otel.Span.k_ambient
      (fun () ->
        Otel.Trace_provider.with_
          ~kind:
            (match kind with
            | Telemetry.Client -> Otel.Span_kind.Span_kind_client
            | Producer -> Span_kind_producer
            | Consumer -> Span_kind_consumer)
          ~attrs:[ (Telemetry_facts.attr_bus_channel, `String channel) ]
          (prefix ^ channel)
          (fun span ->
            let context = Otel.Span.to_span_ctx span in
            if Otel.Span.is_recording span && Otel.Span_ctx.is_valid context
            then
              {
                Records.Trace_carrier.traceparent =
                  Bytes.to_string (Otel.Span_ctx.to_w3c_trace_context context);
                tracestate =
                  (match Otel.Span_ctx.trace_state context with
                  | "" -> None
                  | stated -> Some stated);
              }
            else unrecorded_trace ()))
  else unrecorded_trace ()

let claim subscription http ~client_id ~correlation_id ?trace
    ?(on_activity = ignore) ?(on_settled = ignore)
    ?(timeout_ms = Client_timing.job_claim_timeout_ms)
    ?(commit_timeout_ms = Client_timing.mark_commit_timeout_ms) ~accepts () =
  let operation = B.Operations.job_claim in
  let send () =
    ignore
      (Http_wire.emit http ~client_id ~correlation_id ?trace
         (B.request operation)
         (Yojson.Safe.to_string (`Assoc [ ("accepts", accepts) ])))
  in
  (* A claim that failed is refused with the bus code it failed with, or none
     when its failure has none; nothing pending is no refusal. *)
  let unanswered (failure : Request_failure.t) =
    match failure.code with
    | `Bus_request Error_codes.Bus_request.None_pending -> Empty
    | `Bus_request code ->
        Refused { code = Some code; message = failure.message }
    | `Transport _ -> Refused { code = None; message = failure.message }
  in
  match
    Subscription.request subscription ~timeout_ms ~correlation_id operation
      ~send
  with
  | exception Http_wire.Failed failure ->
      unanswered (Request_outcome.of_http failure)
  | Error error -> unanswered (Request_outcome.of_error error)
  | Ok (Subscription.Failure payload) ->
      unanswered (Request_outcome.of_failure payload)
  | Ok (Subscription.Result { value = payload; trace = arrived }) -> (
      let refused () =
        Refused
          { code = None; message = "The claim's answer is not a held job." }
      in
      match
        J.member "response" (Yojson.Safe.from_string (B.encode payload))
      with
      | exception J.Type_error _ -> refused ()
      | response -> (
          let metadata = J.member "metadata" response in
          let params = J.member "params" response in
          (* Both appear on the metadata once an attempt has checkpointed.
             Absent, each is none. *)
          let stated name none =
            match J.member name metadata with `Null -> none | value -> value
          in
          match
            Records.Held_job_record.of_json
              (`Assoc
                 [
                   ("jobId", J.member "id" metadata);
                   ("jobType", J.member "type" metadata);
                   ("resourceId", J.member "resourceId" params);
                   ("params", params);
                   ("completedUnits", stated "completedUnits" (`List []));
                   ("unitCursors", stated "unitCursors" (`Assoc []));
                   ("retryCount", J.member "retryCount" metadata);
                   ("maxRetries", J.member "maxRetries" metadata);
                 ])
          with
          | exception J.Type_error _ -> refused ()
          | Error _ -> refused ()
          | Ok record -> (
              let job_trace =
                match arrived with
                | Some trace -> trace
                | None -> fresh_trace ()
              in
              let job anchor ~on_activity ~on_settled =
                {
                  http;
                  client_id;
                  trace = job_trace;
                  record;
                  commit_timeout_ms;
                  anchor;
                  lock = Eio.Mutex.create ();
                  on_activity;
                  on_settled;
                  settled = Eio.Promise.create ();
                  phase = Claimed;
                  cancellation = State_value.make false;
                  durability = None;
                }
              in
              match anchor_of record with
              | Ok anchor -> Held (job anchor ~on_activity ~on_settled)
              | Error error ->
                  (* A failure that is not sent is the dispatcher's sweep's to
                     conclude: the worker goes on claiming all the same. *)
                  (try
                     fail
                       (job None ~on_activity:ignore ~on_settled:ignore)
                       ~error
                       ~failure:
                         {
                           completed_units = None;
                           unit_cursors = None;
                           failure_class =
                             Some Enums.Failure_class.Deterministic;
                         }
                   with Http_wire.Failed _ -> ());
                  Failed)))

let default_stall_ms = Client_timing.held_job_stall_ms
let default_stall_check_ms = Client_timing.held_job_stall_check_ms
let await_settled job = Eio.Promise.await (fst job.settled)
let is_settled job = job.phase = Settled
let cancelled job = State_value.get (fst job.cancellation)
let notify_cancelled job = State_value.set (snd job.cancellation) true
let settled = is_settled

let complete_for verb job record =
  if job_type job <> verb then invalid_arg "result belongs to another job verb";
  settle job ~completed:true (fun () -> say job B.Channels.job_complete record)

module Mark = struct
  let complete job result =
    complete_for Enums.Job_type.Mark job
      (Records.Mark_job_complete_command.to_json
         {
           field_user_id = None;
           resource_id = resource job;
           job_id = id job;
           job_type = Mark;
           attempt = Some (attempt job);
           result = Some (Records.Mark_job_result.of_model result);
           durability = durability job;
         })
end

module Yield = struct
  let complete job result =
    complete_for Enums.Job_type.Yield job
      (Records.Yield_job_complete_command.to_json
         {
           field_user_id = None;
           resource_id = resource job;
           job_id = id job;
           job_type = Yield;
           attempt = Some (attempt job);
           annotation_id = anchor job;
           result = Some (Records.Yield_job_result.of_model result);
           durability = durability job;
         })
end
