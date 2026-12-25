module B = Bus_registry
module J = Yojson.Safe.Util

type phase = Claimed | Started | Settled

type description =
  | Mark of Records.Mark_job_params.t
  | Yield of Records.Generation_job_params.t

type held = {
  http : Http_wire.t;
  client_id : string;
  trace : Records.Trace_carrier.t;
  record : Records.Held_job_record.t;
  commit_timeout_ms : int;
  described : description option;
      (* None for a job whose params are not its job type's, which is failed
         and never handed out (WORKER-CONTRACT R3). *)
  lock : Eio.Mutex.t;
  on_activity : unit -> unit;
  on_settled : bool -> unit;
  settled : unit Eio.Promise.t * unit Eio.Promise.u;
  mutable phase : phase;
  cancellation : bool State_value.t * bool State_value.writer;
  mutable durability : Enums.Durability_evidence.t option;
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

(* A claimed job's params read as its job type's schema, with what the
   dispatcher adds left out (WORKER-CONTRACT R3), or what its job:fail says
   of the first fault. *)
let described (record : Records.Held_job_record.t) =
  let sent = `Assoc (Records.Job_params.of_model record.params).extra in
  let read schema =
    Models.read schema sent
    |> Result.map_error (fun fault ->
        "the params of a `"
        ^ Enums.Job_type.to_string record.job_type
        ^ "` job are not `" ^ Models.name schema ^ "`'s: " ^ Refusals.said fault)
  in
  match record.job_type with
  | Enums.Job_type.Mark ->
      read Models.mark_job_params
      |> Result.map (fun params ->
          Mark (Records.Mark_job_params.of_model params))
  | Yield ->
      read Models.generation_job_params
      |> Result.map (fun params ->
          Yield (Records.Generation_job_params.of_model params))

(* The annotation a job is anchored to: the one a yield job's context is
   focused on. A yield job focused on a resource is anchored to none, and so
   is a mark job. *)
let anchor_of = function
  | Mark _ -> None
  | Yield params -> (
      match params.context.focus with
      | Records.Gathered_context_focus.Annotation focus -> (
          match Identifiers.Annotation_id.of_string focus.annotation.id with
          | Ok id -> Some id
          | Error _ -> invalid_arg "a read annotation's id is an AnnotationId")
      | Resource _ -> None)

let annotation_id job = Option.bind job.described anchor_of

let description job =
  match job.described with
  | Some description -> description
  | None ->
      invalid_arg "a job whose params are not its job type's is never held"

let resource job = Identifiers.Resource_id.to_string (resource_id job)

let anchor job =
  Option.map Identifiers.Annotation_id.to_string (annotation_id job)

let cursors =
  Option.map
    (List.map (fun (unit, cursor) ->
         (unit, Records.Unit_cursor.of_model cursor)))

let say job channel record =
  ignore
    (Http_wire.emit job.http ~client_id:job.client_id
       ~trace:(Http_wire.Held job.trace) channel
       (Yojson.Raw.to_string record));
  job.on_activity ()

let locked job f = Lock.exclusively ~protect:false job.lock f

let start job ?instrument () =
  locked job (fun () ->
      if job.phase = Claimed then (
        say job B.Channels.job_start
          (Records.Job_start_command.to_json
             {
               field_user_id = None;
               instrument;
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

(* How weak an observation of a commit is, as evidence that the batch is on the
   record (WORKER-CONTRACT A6). The two a commit is not established by are
   equally weak. *)
let weakness : Enums.Durability_evidence.t -> int = function
  | Acknowledged -> 0
  | Probe_confirmed -> 1
  | Probe_refused | Probe_unreachable -> 2

let establishes evidence =
  weakness evidence <= weakness Enums.Durability_evidence.Probe_confirmed

let commit job subscription ~correlation_id ?timeout_ms ?instrument ~resource
    ~annotations () =
  let timeout_ms = Option.value timeout_ms ~default:job.commit_timeout_ms in
  let request operation members =
    let correlation_id = correlation_id () in
    let send () =
      ignore
        (Http_wire.emit job.http ~client_id:job.client_id ~correlation_id
           ~trace:(Http_wire.Held job.trace) (B.request operation)
           (Yojson.Raw.to_string (Record_reader.write members)))
    in
    Subscription.request subscription ~timeout_ms ~correlation_id operation
      ~send
  in
  let observe evidence =
    match job.durability with
    | Some prior when weakness prior >= weakness evidence -> ()
    | _ -> job.durability <- Some evidence
  in
  locked job (fun () ->
      if job.phase = Settled then
        invalid_arg ("Job " ^ id job ^ " is already settled: it cannot commit")
      else
        match List.rev annotations with
        | [] -> Ok ()
        | last :: _ -> (
            let open Record_reader in
            let resource =
              ( "resourceId",
                Some (json_string (Identifiers.Resource_id.to_string resource))
              )
            in
            match
              request B.Operations.mark_commit
                [
                  resource;
                  ("jobId", Some (json_string (id job)));
                  ("annotations", Some (json_list json_safe annotations));
                  ( "instrument",
                    Option.map (json_list Records.Instrument.to_json) instrument
                  );
                ]
            with
            | exception Http_wire.Failed failure ->
                Error (Request_outcome.of_http failure)
            | Ok (Subscription.Result _) ->
                observe Enums.Durability_evidence.Acknowledged;
                Ok ()
            | Ok (Subscription.Failure payload) ->
                Error (Request_outcome.of_failure payload)
            | Error (Subscription.Timeout as unanswered) ->
                let evidence =
                  try
                    match
                      request B.Operations.browse_annotation_requested
                        [
                          resource;
                          ("annotationId", Some (json_safe (J.member "id" last)));
                        ]
                    with
                    | Ok (Subscription.Result _) ->
                        Enums.Durability_evidence.Probe_confirmed
                    | Ok (Subscription.Failure payload) -> (
                        (* A failure reply is an answer, and not the
                           annotation. Only peer-unavailable is no answer: it
                           is the gateway's word that no service is connected
                           to give one. *)
                        match Request_outcome.read_failure payload with
                        | Error_codes.Bus_request.Peer_unavailable, _ ->
                            Enums.Durability_evidence.Probe_unreachable
                        | _ -> Enums.Durability_evidence.Probe_refused)
                    | Error _ -> Enums.Durability_evidence.Probe_unreachable
                  with Http_wire.Failed _ ->
                    Enums.Durability_evidence.Probe_unreachable
                in
                observe evidence;
                if establishes evidence then Ok ()
                else Error (Request_outcome.of_error unanswered)
            | Error error -> Error (Request_outcome.of_error error)))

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

let fail ?failure ?instrument job ~error =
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
             instrument;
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
             (* Stated only when a commit was not established. *)
             durability =
               Option.bind job.durability (fun evidence ->
                   if establishes evidence then None else Some evidence);
           }))

(* The trace of a job whose job:claimed reply was delivered in none
   (WORKER-CONTRACT T1): a W3C traceparent of a trace id and a span id drawn
   from the system's cryptographic source, never all zeros, unsampled. *)
let fresh_trace () =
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

let claim subscription http ~client_id ~correlation_id ?trace
    ?(on_activity = ignore) ?(on_settled = ignore)
    ?(timeout_ms = Client_timing.job_claim_timeout_ms)
    ?(commit_timeout_ms = Client_timing.mark_commit_timeout_ms) ~accepts () =
  let operation = B.Operations.job_claim in
  let send () =
    ignore
      (Http_wire.emit http ~client_id ~correlation_id
         ?trace:(Option.map (fun claim -> Http_wire.Continuing claim) trace)
         (B.request operation)
         (Strict_json.write (`Assoc [ ("accepts", accepts) ])))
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
              let job described ~on_activity ~on_settled =
                {
                  http;
                  client_id;
                  trace = job_trace;
                  record;
                  commit_timeout_ms;
                  described;
                  lock = Eio.Mutex.create ();
                  on_activity;
                  on_settled;
                  settled = Eio.Promise.create ();
                  phase = Claimed;
                  cancellation = State_value.make false;
                  durability = None;
                }
              in
              match described record with
              | Ok description ->
                  Held (job (Some description) ~on_activity ~on_settled)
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
  let complete job ?instrument result =
    complete_for Enums.Job_type.Mark job
      (Records.Mark_job_complete_command.to_json
         {
           field_user_id = None;
           instrument;
           resource_id = resource job;
           job_id = id job;
           job_type = Mark;
           attempt = Some (attempt job);
           result = Some (Records.Mark_job_result.of_model result);
           durability = job.durability;
         })
end

module Yield = struct
  let complete job ?instrument result =
    complete_for Enums.Job_type.Yield job
      (Records.Yield_job_complete_command.to_json
         {
           field_user_id = None;
           instrument;
           resource_id = resource job;
           job_id = id job;
           job_type = Yield;
           attempt = Some (attempt job);
           annotation_id = anchor job;
           result = Some (Records.Yield_job_result.of_model result);
           durability = job.durability;
         })
end
