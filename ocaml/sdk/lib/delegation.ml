open Eio.Std
module B = Bus_registry
module R = Records

type release = unit -> unit

type failure = {
  code : Error_codes.Delegation_failure_code.t;
  message : string option;
  failure_class : Enums.Failure_class.t option;
}

(* What happens to a job followed, handled in order, one at a time. *)
type happening =
  | Created of (R.Job.t, Request_failure.t) result
  | Announced of R.Job_announcement.t option
      (** None for an announcement that was refused, which may have been of the
          job. *)
  | Stands of (R.Job.t, Request_failure.t) result
      (** What an ask for the job's status came to. *)
  | May_have_changed  (** Something may have been said of it unheard. *)
  | Closed

type job = { id : string; mutable revision : int }

let hear happened frame =
  let announce = B.name B.Channels.job_announce in
  match Wire_stream.normalized frame with
  | Ok (Wire_stream.Frame { route; payload = Ok payload; _ })
    when route.channel = announce ->
      happened
        (Announced
           (Result.to_option
              (Links.read Models.job_announcement R.Job_announcement.of_model
                 payload)))
  | Error (Wire_stream.Refused { channel; _ }) when channel = announce ->
      happened (Announced None)
  | _ -> ()

(* Tells of each opening of the stream after a drop, and not of a first one,
   which job:create waits for: nothing was said of the job before it. *)
let rec watch bus happened ~was_open from =
  match Subscription.await_state_change bus ~from with
  | Enums.Connection_state.Closed -> happened Closed
  | Enums.Connection_state.Open as opened ->
      if was_open then happened May_have_changed;
      watch bus happened ~was_open:true opened
  | state -> watch bus happened ~was_open state

let of_request (failure : Request_failure.t) =
  {
    code = (failure.code :> Error_codes.Delegation_failure_code.t);
    message = Some failure.message;
    failure_class = None;
  }

let create links ?asked_of job =
  let operation = B.Operations.job_create in
  Result.bind
    (Links.request links operation
       (Links.held (B.request operation) (Queued_job.asking ?asked_of job)))
    (fun (reply, _) ->
      Links.read Models.job_created_result
        (fun model -> (R.Job_created_result.of_model model).response)
        reply)

let status links id =
  let operation = B.Operations.job_status_requested in
  Result.bind
    (Links.request links operation
       (Links.held (B.request operation)
          (R.Job_status_request.to_json { job_id = id })))
    (fun (reply, _) ->
      Links.read Models.job_status_result
        (fun model -> (R.Job_status_result.of_model model).response)
        reply)

(* Follows the job that [creating] asks for, by what happens to it, until it
   has ended, giving each copy of it that is later than the one before. [over]
   is whether nobody hears of it any more. *)
let follow_job links ~sw ~happenings ~over ~creating ~on_report ~on_failure =
  let happened = Eio.Stream.add happenings in
  let in_background f =
    Fiber.fork_daemon ~sw (fun () ->
        f ();
        `Stop_daemon)
  in
  (* Whether something has come up that no ask was made for since. *)
  let may_have_changed = ref false in
  let asking = ref false in
  let again = State_task.make () in
  let ask job =
    may_have_changed := false;
    asking := true;
    State_task.cancel again;
    in_background (fun () -> happened (Stands (status links job.id)))
  in
  let ends_with failure =
    if not (over ()) then on_failure failure;
    `Ended
  in
  let take job (copy : R.Job.t) =
    let metadata = Queued_job.metadata copy in
    if metadata.id <> job.id || metadata.revision <= job.revision then `Goes_on
    else (
      job.revision <- metadata.revision;
      on_report copy;
      match copy with
      | JobPending _ | JobRunning _ -> `Goes_on
      | JobComplete _ -> `Ended
      | JobFailed { error = Job_error error; failure_class; _ } ->
          ends_with
            {
              code = `Job Error_codes.Job.Failed;
              message = Some error;
              failure_class;
            }
      | JobCancelled _ ->
          ends_with
            {
              code = `Job Error_codes.Job.Cancelled;
              message = Some "The job was cancelled";
              failure_class = None;
            })
  in
  let announced job (said : R.Job_announcement.t) =
    match said.job with
    | Some copy -> take job copy
    | None ->
        (* The queue let go of the job: an ask for its status fails, which ends
           this. *)
        if said.job_id = job.id then may_have_changed := true;
        `Goes_on
  in
  let rec all_announced job = function
    | [] -> `Goes_on
    | said :: rest -> (
        match announced job said with
        | `Ended -> `Ended
        | `Goes_on -> all_announced job rest)
  in
  let rec named job =
    if not (over ()) then (
      if !may_have_changed && not !asking then ask job;
      match
        match Eio.Stream.take happenings with
        | Created _ -> `Goes_on
        | Announced (Some said) -> announced job said
        | Announced None | May_have_changed ->
            may_have_changed := true;
            `Goes_on
        | Stands (Ok copy) ->
            asking := false;
            take job copy
        | Stands (Error { code; _ }) when Retry.retryable Follow ~code () ->
            asking := false;
            let { Links.clock; timing; _ } = links in
            let due = State_task.deadline clock timing.job_ask_again_ms in
            State_task.replace again ~sw (fun current ->
                Clock.sleep_until clock due;
                if current () then happened May_have_changed);
            `Goes_on
        | Stands (Error failure) ->
            (* Asking again cannot mend it: this ends with its code, and the job
               goes on. *)
            ends_with (of_request failure)
        | Closed ->
            ends_with
              (of_request
                 (Request_outcome.of_error Subscription.Transport_closed))
      with
      | `Ended -> ()
      | `Goes_on -> named job)
  in
  (* What is announced before the reply that names the job is given after it. *)
  let rec unnamed earlier =
    match Eio.Stream.take happenings with
    | Created (Error failure) -> ignore (ends_with (of_request failure))
    | Created (Ok first) -> (
        let job = { id = (Queued_job.metadata first).id; revision = 0 } in
        match take job first with
        | `Ended -> ()
        | `Goes_on -> (
            match all_announced job (List.rev earlier) with
            | `Ended -> ()
            | `Goes_on -> named job))
    | Announced (Some said) -> unnamed (said :: earlier)
    | Announced None | May_have_changed ->
        may_have_changed := true;
        unnamed earlier
    | Stands _ -> unnamed earlier
    | Closed ->
        ignore
          (ends_with
             (of_request
                (Request_outcome.of_error Subscription.Transport_closed)))
  in
  in_background (fun () -> happened (Created (creating ())));
  unnamed []

let follow (client : Client_core.t) ?asked_of job ~on_report ~on_failure
    ~on_close () =
  let links = client.links in
  let happenings = Eio.Stream.create max_int in
  let happened = Eio.Stream.add happenings in
  let released, release = Promise.create () in
  let over () = Promise.is_resolved released in
  let unlisten = Client_core.on_frame client (hear happened) in
  let finish () =
    if not (over ()) then (
      Promise.resolve release ();
      unlisten ();
      on_close ())
  in
  let state = Subscription.state links.bus in
  Fiber.fork_daemon ~sw:links.sw (fun () ->
      Fiber.any
        [
          (fun () -> Promise.await released);
          (fun () ->
            Switch.run @@ fun sw ->
            Fiber.fork_daemon ~sw (fun () ->
                watch links.bus happened
                  ~was_open:(state = Enums.Connection_state.Open)
                  state;
                `Stop_daemon);
            follow_job links ~sw ~happenings ~over
              ~creating:(fun () -> create links ?asked_of job)
              ~on_report ~on_failure);
        ];
      finish ();
      `Stop_daemon);
  finish
