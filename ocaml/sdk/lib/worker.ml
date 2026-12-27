module B = Bus_registry
module R = Records

type t = Worker_record.t

let make = Worker_record.make
let id (t : t) = t.id
let accepts (t : t) = t.accepts
let engine (t : t) = t.engine
let limits (t : t) = t.limits
let set_limits = Worker_record.set_limits

type description = Worker_record.description =
  | Mark of R.Mark_job_params.t
  | Yield of R.Yield_job_params.t

type held = Worker_record.held

include Held_job_members.Held_job_record.Make (struct
  type t = held

  let record (job : held) = job.holding.record
end)

let trace (job : held) = job.holding.trace
let description (job : held) = job.description
let cancelled (job : held) = fst job.holding.cancelled
let settled (job : held) = Holding.settled job.holding
let id_of job = Identifiers.Job_id.to_string (job_id job)

let already_settled job saying =
  Error
    {
      Request_failure.code = `Transport Error_codes.Transport.Error;
      message =
        "Job " ^ id_of job ^ " is already settled: it cannot say " ^ saying;
      status = None;
      cause = None;
    }

let closed message =
  Error
    {
      Request_failure.code = `Bus_request Error_codes.Bus_request.Closed;
      message;
      status = None;
      cause = None;
    }

(* What the job's messages go by: the client its worker is given to. *)
let by (job : held) saying =
  if settled job then already_settled job saying
  else
    match job.worker.given with
    | Some given -> Ok given
    | None ->
        closed
          ("Job " ^ id_of job
         ^ " is held by a worker that no client has: it cannot say " ^ saying)

(* Sends one of the job's messages that nobody answers. *)
let say job channel raw =
  Result.bind
    (by job (B.name channel))
    (fun { Worker_record.links; _ } ->
      let payload = B.encode (Links.held channel raw) in
      Worker_record.active job.worker links.clock;
      match
        Http_wire.emit links.http ~client_id:links.client_id
          ~trace:(Http_wire.Held (trace job))
          channel payload
      with
      | _ -> Ok ()
      | exception Http_wire.Failed failure ->
          Error (Request_outcome.of_http failure))

let progress job progress =
  say job B.Channels.job_report_progress
    (R.Job_report_progress_command.to_json
       {
         field_user_id = None;
         job_id = id_of job;
         attempt = attempt job;
         progress;
       })

let checkpoint job (reached : R.Job_checkpoint.t) =
  say job B.Channels.job_checkpoint
    (R.Job_checkpoint_command.to_json
       {
         field_user_id = None;
         job_id = id_of job;
         attempt = attempt job;
         completed_units = reached.completed_units;
         unit_cursors = Ending.cursors reached.unit_cursors;
       })

(* Sends a batch until the record answers for it, or until the commit's time is
   over: twice [timeout_ms] from [called], when the commit was called
   (WORKER-CONTRACT A5). [sent] makes one sending, a request of its own, given
   how long it may wait. A commit that is over fails as its last sending did. *)
let establish ~clock ~called ~timeout_ms ~again_ms sent =
  let after moment milliseconds =
    Mtime.add_span moment Mtime.Span.(max 0 milliseconds * ms)
    |> Option.value ~default:Mtime.max_stamp
  in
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

let commit (job : held) ?instrument resource annotations =
  let operation = B.Operations.mark_commit in
  let saying = B.name (B.request operation) in
  match (by job saying, annotations) with
  | Error failure, _ -> Error failure
  | Ok _, [] -> Ok ()
  | Ok { links; commit_timeout_ms; commit_again_ms; over; _ }, _ ->
      let batch =
        Links.held (B.request operation)
          (R.Mark_commit_command.to_json
             {
               field_user_id = None;
               instrument;
               job_id = Some (id_of job);
               attempt = Some (attempt job);
               resource_id = Identifiers.Resource_id.to_string resource;
               annotations;
             })
      in
      Worker_record.active job.worker links.clock;
      let ended () =
        closed
          ((if settled job then "The attempt was ended"
            else "The worker stopped")
          ^ " while " ^ saying ^ " of job " ^ id_of job
          ^ " waited for the record.")
      in
      let sent ~timeout_ms =
        (* A wait between two sendings can be over as the attempt is. *)
        if settled job || Eio.Promise.is_resolved over then ended ()
        else
          Links.request links ~timeout_ms
            ~trace:(Http_wire.Held (trace job))
            operation batch
      in
      Eio.Fiber.any
        [
          (fun () ->
            Eio.Promise.await (fst job.holding.over);
            ended ());
          (fun () ->
            Eio.Promise.await over;
            ended ());
          (fun () ->
            establish ~clock:links.clock
              ~called:(Clock.monotonic_now links.clock)
              ~timeout_ms:commit_timeout_ms ~again_ms:commit_again_ms sent);
        ]

(* Ends the attempt as [command] says. The worker's claims say it until it is
   answered, so that a caller that waits no longer takes nothing back. *)
let settle (job : held) command =
  let saying = B.name (B.request B.Operations.job_settle) in
  if settled job then already_settled job saying
  else
    match
      Holding.settle job.holding (Ending.make ~trace:(trace job) command)
    with
    | None -> already_settled job saying
    | Some answer -> (
        Worker_record.told_of_an_end job.worker job.holding;
        match Eio.Promise.await answer with
        | Some answer -> answer
        | None ->
            closed
              ("The client closed before the end of job " ^ id_of job
             ^ " was answered: the next one its worker is given to says it."))

let fail ?failure ?instrument (job : held) ~error =
  settle job
    (Ending.failed ?instrument ?failure
       (Holding.attempt job.holding)
       (Ending.error error))

let release ?reached ?instrument (job : held) =
  settle job
    (Ending.released ?instrument ?reached (Holding.attempt job.holding))

let complete_for verb (job : held) ?instrument result =
  if job_type job <> verb then
    invalid_arg
      ("a "
      ^ Enums.Job_type.to_string (job_type job)
      ^ " job completes with its own result");
  settle job
    (Ending.completed ?instrument (Holding.attempt job.holding) (Some result))

module Mark = struct
  let complete job ?instrument (result : R.Mark_job_result.t) =
    complete_for Enums.Job_type.Mark job ?instrument
      (match result with
      | MarkJobDone made -> R.Job_result.MarkJobDone made
      | JobDeclined declined -> JobDeclined declined)
end

module Yield = struct
  let complete job ?instrument (result : R.Yield_job_result.t) =
    complete_for Enums.Job_type.Yield job ?instrument
      (match result with
      | YieldJobDone made -> R.Job_result.YieldJobDone made
      | AnchoredTextJobDone made -> AnchoredTextJobDone made
      | JobDeclined declined -> JobDeclined declined)
end
