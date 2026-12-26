module B = Bus_registry
module R = Records

(* Each event of [channel] handed to [receive] as its record. The channel
   has read it as its schema, so it reads. *)
let heard channel descriptor of_model client receive =
  Client_core.on_channel client channel (fun payload ->
      match
        Client_core.read descriptor of_model
          (Yojson.Safe.from_string (B.encode payload))
      with
      | Ok event -> receive event
      | Error failure -> invalid_arg failure.message)

let queued client =
  heard B.Channels.job_queued Models.job_queued_event
    R.Job_queued_event.of_model client

let progress client =
  heard B.Channels.job_report_progress Models.job_report_progress_command
    R.Job_report_progress_command.of_model client

let complete client =
  heard B.Channels.job_complete Models.job_complete_command
    R.Job_complete_command.of_model client

let fail client =
  heard B.Channels.job_fail Models.job_fail_command R.Job_fail_command.of_model
    client

let conclude client =
  heard B.Channels.job_conclude Models.job_conclusion R.Job_conclusion.of_model
    client

(* A job as the queue has it after a change, or, with no job, the queue's
   letting go of one. *)
let announce client =
  heard B.Channels.job_announce Models.job_announcement
    R.Job_announcement.of_model client

let status client job =
  Client_core.answer client B.Operations.job_status_requested
    (R.Job_status_request.to_json { job_id = Identifiers.Job_id.to_string job })
    (Client_core.read Models.job_status_result (fun model ->
         (R.Job_status_result.of_model model).response))

let poll_until_complete client ?(options : R.Job_poll_options.t option)
    ?on_status job =
  let given read default = Option.value (Option.bind options read) ~default in
  let every_ms = given (fun o -> o.every_ms) Client_timing.job_poll_ms in
  let within_ms =
    given (fun o -> o.within_ms) Client_timing.job_poll_timeout_ms
  in
  let clock = Client_core.clock client in
  let after stamp milliseconds =
    Mtime.add_span stamp Mtime.Span.(max 0 milliseconds * ms)
    |> Option.value ~default:Mtime.max_stamp
  in
  let deadline = after (Clock.monotonic_now clock) within_ms in
  let timeout = Error (Request_outcome.of_error Subscription.Timeout) in
  let rec poll () =
    if Mtime.compare (Clock.monotonic_now clock) deadline >= 0 then timeout
    else
      match status client job with
      | Error _ as error -> error
      | Ok (held : R.Job.t) -> (
          Option.iter (fun on_status -> on_status held) on_status;
          match held with
          | JobComplete _ | JobFailed _ | JobCancelled _ -> Ok held
          | JobPending _ | JobRunning _ ->
              Clock.sleep_until clock
                (after (Clock.monotonic_now clock) (max 1 every_ms));
              poll ())
  in
  Eio.Fiber.first poll (fun () ->
      Clock.sleep_until clock deadline;
      timeout)

(* One page of the jobs the queue has, or of one resource's, oldest first: the
   open ones, and each that ended, for as long as the queue keeps it. A page
   begins [after] the [next] of the one before; an answer with no [next] is the
   last page, however many jobs it has. *)
let list client page =
  Client_core.answer client B.Operations.job_list_requested
    (R.Job_list_request.to_json page)
    (Client_core.read Models.job_list_result (fun model ->
         (R.Job_list_result.of_model model).response))

let cancel client job =
  Client_core.answer client B.Operations.job_cancel_requested
    (R.Job_cancel_request.to_json
       { field_user_id = None; job_id = Identifiers.Job_id.to_string job })
    (Client_core.read_member "response"
       (Client_core.read Models.job_cancel_result (fun model ->
            (R.Job_cancel_result.of_model model).cancelled)))

let claim client (options : R.Claim_options.t) =
  Claims.make client ?timeout_ms:options.job_claim_timeout_ms
    ?commit_timeout_ms:options.mark_commit_timeout_ms
    ?commit_again_ms:options.mark_commit_again_ms
    ?stall_ms:options.held_job_stall_ms
    ?stall_check_ms:options.held_job_stall_check_ms options.accepts
