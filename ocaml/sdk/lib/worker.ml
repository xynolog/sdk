module B = Bus_registry
module J = Yojson.Safe.Util

type phase = Claimed | Started | Settled

type description =
  | Mark of Records.Mark_job_params.t
  | Yield of Records.Yield_job_params.t

type held = {
  http : Http_wire.t;
  client_id : string;
  trace : Records.Trace_carrier.t;
  record : Records.Held_job_record.t;
  commit_timeout_ms : int;
  commit_again_ms : int;
  described : description option;
      (* None for a job whose params are not its job type's, which is failed
         and never handed out (WORKER-CONTRACT R3). *)
  lock : Eio.Mutex.t;
  on_activity : unit -> unit;
  on_settled : bool -> unit;
  settled : unit Eio.Promise.t * unit Eio.Promise.u;
  mutable commits_end : unit Eio.Promise.t * unit Eio.Promise.u;
      (* Resolved before a settle is sent, and when the worker stops: each
         commit that waits for the record ends (WORKER-CONTRACT L10). A new one
         then takes its place, for the commits of a job still held. *)
  mutable phase : phase;
  cancellation : bool State_value.t * bool State_value.writer;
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

(* Whether [job] has every member the filter states, at the same path and with
   the same value. What the filter leaves out is not compared. *)
let rec states filter (job : Yojson.Safe.t) =
  match (filter, job) with
  | `Assoc wanted, `Assoc held ->
      List.for_all
        (fun (name, value) ->
          Option.exists (states value) (List.assoc_opt name held))
        wanted
  | _ -> filter = job

let accepts ~filters ~announcement =
  List.exists (fun filter -> states filter announcement) (J.to_list filters)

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
      read Models.yield_job_params
      |> Result.map (fun params ->
          Yield (Records.Yield_job_params.of_model params))

(* What a yield job yields; none for a mark job. *)
let yields_of = function
  | Mark _ -> None
  | Yield (GenerationJobParams _) -> Some Enums.Job_yield.Resource
  | Yield (AnchoredTextJobParams _) -> Some Enums.Job_yield.Anchored_text

(* The annotation a job is anchored to: the one a generation's context is
   focused on. A generation focused on a resource is anchored to none, and so
   are a job for a text and a mark job. *)
let anchor_of = function
  | Mark _ | Yield (AnchoredTextJobParams _) -> None
  | Yield (GenerationJobParams params) -> (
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
               yields = Option.bind job.described yields_of;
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

let after moment milliseconds =
  Mtime.add_span moment Mtime.Span.(max 0 milliseconds * ms)
  |> Option.value ~default:Mtime.max_stamp

(* Sends a batch until the record answers for it, or until the commit's time is
   over: twice [timeout_ms] from [called], when the commit was called
   (WORKER-CONTRACT A5). [sent] makes one sending, a request of its own, given
   how long it may wait. A commit that is over fails as its last sending did. *)
let establish ~clock ~called ~timeout_ms ~again_ms sent =
  let ends = after called (2 * timeout_ms) in
  let over moment = Mtime.compare moment ends >= 0 in
  (* [at] is when the sending begins, which is before [ends]. *)
  let rec sending ~at ~timed_out ~unread =
    let left_ms = Mtime.Span.to_float_ns (Mtime.span at ends) /. 1e6 in
    let within = min timeout_ms (Float.to_int (Float.ceil left_ms)) in
    match sent ~timeout_ms:within with
    | Ok _ -> Ok ()
    | Error (failure : Request_failure.t) -> (
        let again ~wait_ms ~timed_out ~unread =
          let next = after (Clock.monotonic_now clock) wait_ms in
          if over next then Error failure
          else (
            Clock.sleep_until clock next;
            (* The wait can end late. *)
            let at = Clock.monotonic_now clock in
            if over at then Error failure else sending ~at ~timed_out ~unread)
        in
        match failure.code with
        | `Bus_request Error_codes.Bus_request.Timeout ->
            if timed_out || within < timeout_ms then Error failure
            else again ~wait_ms:0 ~timed_out:true ~unread
        | `Transport Error_codes.Transport.Error when not unread ->
            again ~wait_ms:again_ms ~timed_out ~unread:true
        | code when Retry.retryable Follow ~code () ->
            again ~wait_ms:again_ms ~timed_out ~unread
        | _ -> Error failure)
  in
  sending ~at:called ~timed_out:false ~unread:false

let end_commits job =
  let waiting = snd job.commits_end in
  job.commits_end <- Eio.Promise.create ();
  Eio.Promise.resolve waiting ()

(* What a commit fails with when it ends before the record answers it
   (WORKER-CONTRACT L10). *)
let ended job =
  Error
    {
      Request_failure.code = `Bus_request Error_codes.Bus_request.Closed;
      message =
        "Job " ^ id job ^ " was let go while a commit waited for the record.";
      status = None;
      cause = None;
    }

let commit job subscription ~correlation_id ?timeout_ms ?instrument ~resource
    ~annotations () =
  let timeout_ms = Option.value timeout_ms ~default:job.commit_timeout_ms in
  let clock = Subscription.clock subscription in
  let called = Clock.monotonic_now clock in
  (* The lock is let go before the commit waits: a settle takes it. *)
  let over =
    locked job (fun () ->
        if job.phase = Settled then
          invalid_arg ("Job " ^ id job ^ " is already settled: it cannot commit");
        fst job.commits_end)
  in
  match annotations with
  | [] -> Ok ()
  | _ ->
      let operation = B.Operations.mark_commit in
      let batch =
        let open Record_reader in
        let resource_id = Identifiers.Resource_id.to_string resource in
        write
          [
            ("resourceId", Some (json_string resource_id));
            ("jobId", Some (json_string (id job)));
            ("annotations", Some (json_list json_safe annotations));
            ( "instrument",
              Option.map (json_list Records.Instrument.to_json) instrument );
          ]
        |> Yojson.Raw.to_string
      in
      let sent ~timeout_ms =
        (* A wait between two sendings can be over as the job is let go. *)
        if Eio.Promise.is_resolved over then ended job
        else
          let correlation_id = correlation_id () in
          let send () =
            ignore
              (Http_wire.emit job.http ~client_id:job.client_id ~correlation_id
                 ~trace:(Http_wire.Held job.trace) (B.request operation) batch)
          in
          match
            Subscription.request subscription ~timeout_ms ~correlation_id
              operation ~send
          with
          | reply -> Request_outcome.of_reply reply
          | exception Http_wire.Failed failure ->
              Error (Request_outcome.of_http failure)
      in
      Eio.Fiber.first
        (fun () ->
          Eio.Promise.await over;
          ended job)
        (fun () ->
          establish ~clock ~called ~timeout_ms ~again_ms:job.commit_again_ms
            sent)

let settle job ~completed send =
  locked job (fun () ->
      if job.phase <> Settled then (
        end_commits job;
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
    ?(commit_timeout_ms = Client_timing.mark_commit_timeout_ms)
    ?(commit_again_ms = Client_timing.mark_commit_again_ms) ~accepts () =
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
                  commit_again_ms;
                  described;
                  lock = Eio.Mutex.create ();
                  on_activity;
                  on_settled;
                  settled = Eio.Promise.create ();
                  commits_end = Eio.Promise.create ();
                  phase = Claimed;
                  cancellation = State_value.make false;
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
         })
end
