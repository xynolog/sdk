open Eio.Std
module B = Bus_registry
module S = Subscription
module H = Http_wire
module J = Yojson.Safe.Util

type release = unit -> unit

type failure = {
  code : Error_codes.Delegation_failure_code.t;
  message : string option;
  failure_class : Enums.Failure_class.t option;
}

type listener = {
  receive :
    string -> (Yojson.Safe.t, Records.Job_event_refused_data.t) result -> unit;
  finish : unit -> unit;
}

type t = {
  sw : Switch.t;
  clock : Clock.t;
  subscription : Subscription.t;
  http : Http_wire.t;
  client_id : string;
  correlation_id : unit -> string;
  timing : Client_timing.client;
  listeners : (int, listener) Hashtbl.t;
  mutable closed : bool;
  mutable next : int;
}

let make ~timing ~sw ~clock ~subscription ~http ~client_id ~correlation_id () =
  {
    sw;
    clock;
    subscription;
    http;
    client_id;
    correlation_id;
    timing;
    listeners = Hashtbl.create 4;
    closed = false;
    next = 0;
  }

let text value = `String value
let field = J.member
let string key value = J.to_string (field key value)

let job_signals =
  let open B.Channels in
  [
    B.Channel job_report_progress;
    B.Channel job_complete;
    B.Channel job_fail;
    B.Channel job_conclude;
  ]

let job_channel channel =
  List.exists (fun (B.Channel value) -> B.name value = channel) job_signals

let on_frame t event =
  let dispatch channel signal =
    Hashtbl.to_seq_values t.listeners
    |> List.of_seq
    |> List.iter (fun listener -> listener.receive channel signal)
  in
  match Wire_stream.normalized event with
  | Ok (Wire_stream.Frame { route; payload = Ok value; _ })
    when job_channel route.channel ->
      dispatch route.channel (Ok (Yojson.Safe.from_string (B.encode value)))
  | Error (Wire_stream.Refused refusal) when job_channel refusal.channel ->
      dispatch refusal.channel
        (Error
           {
             Records.Job_event_refused_data.channel = refusal.channel;
             member = refusal.member;
             reason = refusal.reason;
           })
  | _ -> ()

let send t ~correlation_id channel payload =
  ignore
    (H.emit t.http ~client_id:t.client_id ~correlation_id channel
       (Yojson.Raw.to_string payload))

let request t operation payload =
  let correlation_id = t.correlation_id () in
  let send () = send t ~correlation_id (B.request operation) payload in
  try
    S.request t.subscription ~timeout_ms:t.timing.bus_request_timeout_ms
      ~correlation_id operation ~send
    |> Request_outcome.of_reply
    |> Result.map (fun value ->
        Yojson.Safe.from_string (B.encode value) |> field "response")
  with H.Failed failure -> Error (Request_outcome.of_http failure)

let safe value = Yojson.Safe.from_string (Yojson.Raw.to_string value)

let metadata : Records.Job.t -> Records.Job_metadata.t = function
  | JobPending { metadata; _ }
  | JobRunning { metadata; _ }
  | JobComplete { metadata; _ }
  | JobFailed { metadata; _ }
  | JobCancelled { metadata; _ } ->
      metadata

(* The completion a complete job stands for: that job's, of its type, about the
   resource its params name, with the result its worker reported. A job
   completed without a result is stored with an empty one, which stands for
   none. A job whose result is another verb's stands for no completion; read as
   the delegated verb's completion, another verb's job does not read. *)
let learned (job : Records.Job_complete.t) =
  let resource_id = job.params.resource_id in
  let job_id = job.metadata.id in
  (* The result as [verb] holds one: none, or [Some None] for no result. *)
  let held verb =
    match job.result with
    | JobResult result -> Option.map Option.some (verb result)
    | Empty _ -> Some None
  in
  match job.metadata.type_ with
  | Mark ->
      held (function
        | Records.Job_result.MarkJobDone done_ ->
            Some (Records.Mark_job_result.MarkJobDone done_)
        | JobDeclined declined -> Some (JobDeclined declined)
        | YieldJobDone _ -> None)
      |> Option.map (fun result ->
          Records.Job_complete_command.MarkJobCompleteCommand
            {
              field_user_id = None;
              instrument = None;
              resource_id;
              job_id;
              job_type = Mark;
              attempt = None;
              result;
              durability = None;
            })
  | Yield ->
      held (function
        | Records.Job_result.YieldJobDone done_ ->
            Some (Records.Yield_job_result.YieldJobDone done_)
        | JobDeclined declined -> Some (JobDeclined declined)
        | MarkJobDone _ -> None)
      |> Option.map (fun result ->
          Records.Job_complete_command.YieldJobCompleteCommand
            {
              field_user_id = None;
              instrument = None;
              resource_id;
              job_id;
              job_type = Yield;
              attempt = None;
              annotation_id = None;
              result;
              durability = None;
            })

let start_open t ~command ?stall_ms ~completion ~on_report ~on_failure ~on_close
    () =
  let listener = t.next in
  t.next <- listener + 1;
  let pending = Queue.create () in
  let job_id = ref None in
  let finished = ref false in
  let after moment milliseconds =
    Option.value
      (Mtime.add_span moment Mtime.Span.(max 1 milliseconds * ms))
      ~default:Mtime.max_stamp
  in
  let last_seen = ref (Clock.monotonic_now t.clock) in
  (* When the job's status is asked for next. None from a setback to the next
     attempt's first word: the attempt that died is not asked about. *)
  let next_ask = ref (Some (after !last_seen t.timing.job_silence_ms)) in
  let heard = Eio.Condition.create () in

  let stopped, stop = Promise.create () in
  let finish () =
    if not !finished then (
      finished := true;
      Hashtbl.remove t.listeners listener;
      Fun.protect ~finally:(fun () -> Promise.resolve stop ()) on_close)
  in
  let fail code ~message ~failure_class =
    on_failure { code; message; failure_class };
    finish ()
  in
  let failed ~error ~failure_class =
    fail (`Job Error_codes.Job.Failed) ~message:(Some error) ~failure_class
  in
  let cancelled () =
    fail (`Job Error_codes.Job.Cancelled) ~message:None ~failure_class:None
  in
  let fail_request (failure : Request_failure.t) =
    on_failure
      {
        code = (failure.code :> Error_codes.Delegation_failure_code.t);
        message = Some failure.message;
        failure_class = None;
      };
    finish ()
  in
  (* What the job said that the follower cannot read as the job's fails the
     delegation, saying [unread]. *)
  let refuse unread =
    on_failure
      {
        code = `Transport Error_codes.Transport.Error;
        message = Some unread;
        failure_class = None;
      };
    finish ()
  in
  (* A value of the job's as [descriptor] reads it, handed to [read]; one that
     does not read so is refused, saying [unread]. *)
  let decoded descriptor ~unread value read =
    match
      Models.read descriptor
        (Yojson.Raw.from_string (Yojson.Safe.to_string value))
    with
    | Ok model -> read model
    | Error _ -> refuse unread
  in
  let unread = "A report of the job's does not read as its schema states." in
  let completion_unread = "The job's completion is not the delegated verb's." in
  let complete payload =
    decoded completion ~unread:completion_unread payload (fun data ->
        on_report (Records.Job_event.Complete { data });
        finish ())
  in
  (* What a job:fail says: a setback when the queue will try the job again, and
     otherwise its end. One that does not say reads as its end: a follower that
     ends early is seen, one that never ends is not. *)
  let fail_heard payload =
    decoded Models.job_fail_command ~unread payload (fun data ->
        let said = Records.Job_fail_command.of_model data in
        if said.will_retry = Some true then (
          next_ask := None;
          on_report (Failed { data }))
        else failed ~error:said.error ~failure_class:said.failure_class)
  in
  let conclude_heard payload =
    decoded Models.job_conclusion ~unread payload (fun conclusion ->
        match Records.Job_conclusion.of_model conclusion with
        | CancelledJobConclusion _ -> cancelled ()
        | FailedJobConclusion _ ->
            (* It is a job:fail that states more, which reading it as one
               leaves behind. *)
            fail_heard payload)
  in
  (* The job [id] as its status answers it: the end it came to, or nothing
     yet. *)
  let status_heard id answer =
    decoded Models.job ~unread answer (fun model ->
        let job = Records.Job.of_model model in
        if (metadata job).id <> id then
          refuse "The status is not the followed job's."
        else
          match job with
          | JobComplete completed -> (
              match learned completed with
              | Some completion ->
                  complete
                    (safe (Records.Job_complete_command.to_json completion))
              | None -> refuse completion_unread)
          | JobFailed { error; failure_class; _ } ->
              failed ~error ~failure_class
          | JobCancelled _ -> cancelled ()
          | JobPending _ | JobRunning _ -> ())
  in
  let receive channel signal =
    if not !finished then
      match (!job_id, signal) with
      | None, _ -> Queue.add (channel, signal) pending
      | Some _, Error data -> on_report (Refused { data })
      | Some id, Ok (`Assoc fields as payload)
        when field "jobId" payload = text id ->
          let payload = `Assoc (List.remove_assoc "_roles" fields) in
          last_seen := Clock.monotonic_now t.clock;
          Eio.Condition.broadcast heard;
          let is signal = channel = B.name signal in
          if is B.Channels.job_report_progress then (
            next_ask := Some (after !last_seen t.timing.job_silence_ms);
            match field "progress" payload with
            | `Null -> ()
            | progress ->
                decoded Models.job_progress ~unread progress (fun data ->
                    on_report (Progress { data })))
          else if is B.Channels.job_complete then complete payload
          else if is B.Channels.job_fail then fail_heard payload
          else if is B.Channels.job_conclude then conclude_heard payload
      | _ -> ()
  in

  Hashtbl.add t.listeners listener { receive; finish };
  Fiber.fork_daemon ~sw:t.sw (fun () ->
      Fiber.first
        (fun () ->
          match request t B.Operations.job_create (Models.json command) with
          | Error failure -> if not !finished then fail_request failure
          | Ok created when not !finished ->
              let id = string "jobId" created in
              job_id := Some id;
              last_seen := Clock.monotonic_now t.clock;
              next_ask := Some (after !last_seen t.timing.job_silence_ms);
              decoded Models.job_created_result_response ~unread created
                (fun data -> on_report (Created { data }));
              Queue.iter
                (fun (channel, signal) -> receive channel signal)
                pending;
              Queue.clear pending;
              let cancel =
                Records.Job_cancel_request.to_json
                  { field_user_id = None; job_id = id }
              in
              let status_request =
                Records.Job_status_request.to_json { job_id = id }
              in
              let reached deadline =
                not
                  (Mtime.is_later deadline ~than:(Clock.monotonic_now t.clock))
              in
              (* Only the job's own frames move [last_seen], so no ask for its
                 status, answered or not, puts this end off. *)
              let rec give_up_after stall_ms =
                let deadline = after !last_seen stall_ms in
                if not (reached deadline) then (
                  Clock.sleep_until t.clock deadline;
                  give_up_after stall_ms)
                else if not !finished then (
                  (try
                     ignore
                       (send t ~correlation_id:(t.correlation_id ())
                          B.Channels.job_cancel_requested cancel)
                   with H.Failed _ -> ());
                  if not !finished then
                    fail (`Job Error_codes.Job.Stalled) ~message:None
                      ~failure_class:None)
              in
              let await_word () = Eio.Condition.await_no_mutex heard in
              let rec ask_while_silent () =
                if not !finished then (
                  (match !next_ask with
                  | None -> await_word ()
                  | Some moment when not (reached moment) ->
                      Fiber.first await_word (fun () ->
                          Clock.sleep_until t.clock moment)
                  | Some _ ->
                      let seen_before = !last_seen in
                      let status =
                        request t B.Operations.job_status_requested
                          status_request
                      in
                      if not !finished then (
                        (match status with
                        | Ok answer -> status_heard id answer
                        | Error failure ->
                            if
                              not (Retry.retryable Follow ~code:failure.code ())
                            then fail_request failure);
                        if Mtime.equal !last_seen seen_before then
                          next_ask :=
                            Some
                              (after
                                 (Clock.monotonic_now t.clock)
                                 t.timing.job_status_poll_ms)));
                  ask_while_silent ())
              in
              Fiber.first ask_while_silent (fun () ->
                  match stall_ms with
                  | None -> Promise.await stopped
                  | Some stall_ms -> give_up_after stall_ms)
          | Ok _ -> ())
        (fun () -> Promise.await stopped);
      `Stop_daemon);
  finish

let start t ~command ?stall_ms ~completion ~on_report ~on_failure ~on_close () =
  if t.closed then (
    on_failure
      {
        code = `Bus_request Error_codes.Bus_request.Closed;
        message = None;
        failure_class = None;
      };
    on_close ();
    Fun.id)
  else
    start_open t ~command ?stall_ms ~completion ~on_report ~on_failure ~on_close
      ()

let close t =
  t.closed <- true;
  Hashtbl.to_seq_values t.listeners
  |> List.of_seq
  |> List.iter (fun listener -> listener.finish ())

let reports read on_report : _ Records.Job_event.t -> unit = function
  | Complete { data } ->
      on_report (Records.Job_event.Complete { data = read data })
  | Created { data } -> on_report (Created { data })
  | Progress { data } -> on_report (Progress { data })
  | Failed { data } -> on_report (Failed { data })
  | Refused { data } -> on_report (Refused { data })

let command command =
  match Records.Job_create_command.to_model command with
  | Ok model -> model
  | Error _ -> invalid_arg "a job's create command out of its range"
