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
  [ B.Channel job_report_progress; B.Channel job_complete; B.Channel job_fail ]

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

(* The completion a complete status stands for: the job it names, of its
   type, about [resource], which a status does not state, with the result its
   worker reported. A job completed without a result is stored with an empty
   one, which stands for none. A status whose result is another verb's stands
   for none; read as the delegated verb's completion, a status of another
   verb's job does not read. *)
let learned ~resource (status : Records.Job_status_response.t) =
  let resource_id = Identifiers.Resource_id.to_string resource in
  (* The result as [verb] holds one: none, or [Some None] for no result. *)
  let held verb =
    match status.result with
    | Some (JobResult result) -> Option.map Option.some (verb result)
    | Some (Empty _) | None -> Some None
  in
  match status.type_ with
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
              resource_id;
              job_id = status.job_id;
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
              resource_id;
              job_id = status.job_id;
              job_type = Yield;
              attempt = None;
              annotation_id = None;
              result;
              durability = None;
            })

let start_open t ~command ~resource ?stall_ms ~completion ~on_report ~on_failure
    ~on_close () =
  let listener = t.next in
  t.next <- listener + 1;
  let pending = Queue.create () in
  let job_id = ref None in
  let finished = ref false in
  let retrying = ref false in
  let polling = ref false in
  let last_seen = ref (Clock.monotonic_now t.clock) in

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
  (* A job's fail signal, its error and its class as it states them. *)
  let failed_by payload =
    fail (`Job Error_codes.Job.Failed)
      ~message:
        (match field "error" payload with
        | `String message -> Some message
        | _ -> None)
      ~failure_class:
        (match field "failureClass" payload with
        | `String value -> Enums.Failure_class.of_string value
        | _ -> None)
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
  let receive channel signal =
    if not !finished then
      match (!job_id, signal) with
      | None, _ -> Queue.add (channel, signal) pending
      | Some _, Error data -> on_report (Refused { data })
      | Some id, Ok (`Assoc fields as payload)
        when field "jobId" payload = text id ->
          let payload = `Assoc (List.remove_assoc "_roles" fields) in
          last_seen := Clock.monotonic_now t.clock;
          let is signal = channel = B.name signal in
          if is B.Channels.job_report_progress then (
            retrying := false;
            polling := false;
            match field "progress" payload with
            | `Null -> ()
            | progress ->
                decoded Models.job_progress ~unread progress (fun data ->
                    on_report (Progress { data })))
          else if is B.Channels.job_complete then complete payload
          else if is B.Channels.job_fail then
            if field "willRetry" payload = `Bool true then (
              retrying := true;
              decoded Models.job_fail_command ~unread payload (fun data ->
                  on_report (Failed { data })))
            else failed_by payload
      | _ -> ()
  in

  Hashtbl.add t.listeners listener { receive; finish };
  let span milliseconds = Mtime.Span.(max 1 milliseconds * ms) in
  let sleep until duration =
    Clock.sleep_until t.clock
      (Option.value (Mtime.add_span until duration) ~default:Mtime.max_stamp)
  in
  let stall = stall_ms in
  Fiber.fork_daemon ~sw:t.sw (fun () ->
      Fiber.first
        (fun () ->
          match request t B.Operations.job_create (Models.json command) with
          | Error failure -> if not !finished then fail_request failure
          | Ok created when not !finished ->
              let id = string "jobId" created in
              job_id := Some id;
              last_seen := Clock.monotonic_now t.clock;
              decoded Models.job_created_result_response ~unread created
                (fun data -> on_report (Created { data }));
              Queue.iter
                (fun (channel, signal) -> receive channel signal)
                pending;
              Queue.clear pending;
              let cancel = Records.Job_cancel_request.to_json { job_id = id } in
              let status_request =
                Records.Job_status_request.to_json { job_id = id }
              in
              let poll_delay () =
                if !retrying || !polling then t.timing.job_status_poll_ms
                else t.timing.job_silence_ms
              in
              let rec monitor () =
                if not !finished then (
                  let delay_ms = poll_delay () in
                  let timeout =
                    Option.fold ~none:delay_ms ~some:(min delay_ms) stall
                  in
                  sleep !last_seen (span timeout);
                  if not !finished then
                    let elapsed =
                      Mtime.span (Clock.monotonic_now t.clock) !last_seen
                    in
                    if
                      Option.fold ~none:false
                        ~some:(fun ms ->
                          Mtime.Span.compare elapsed (span ms) >= 0)
                        stall
                    then (
                      (try
                         ignore
                           (send t ~correlation_id:(t.correlation_id ())
                              B.Channels.job_cancel_requested cancel)
                       with H.Failed _ -> ());
                      if not !finished then
                        fail (`Job Error_codes.Job.Stalled) ~message:None
                          ~failure_class:None)
                    else if
                      Mtime.Span.compare elapsed (span (poll_delay ())) < 0
                    then monitor ()
                    else
                      let previous_activity = !last_seen in
                      let status =
                        request t B.Operations.job_status_requested
                          status_request
                      in
                      if not !finished then (
                        (match
                           Result.map
                             (fun value ->
                               Models.read Models.job_status_response
                                 (Yojson.Raw.from_string
                                    (Yojson.Safe.to_string value)))
                             status
                         with
                        | Ok (Ok response)
                          when (Records.Job_status_response.of_model response)
                                 .job_id <> id ->
                            refuse "The status is not the followed job's."
                        | Ok (Ok response) -> (
                            let status =
                              Records.Job_status_response.of_model response
                            in
                            match status.status with
                            | Complete -> (
                                match learned ~resource status with
                                | Some completion ->
                                    complete
                                      (safe
                                         (Records.Job_complete_command.to_json
                                            completion))
                                | None -> refuse completion_unread)
                            | Failed ->
                                fail (`Job Error_codes.Job.Failed)
                                  ~message:status.error
                                  ~failure_class:status.failure_class
                            | Cancelled ->
                                fail (`Job Error_codes.Job.Cancelled)
                                  ~message:status.error
                                  ~failure_class:status.failure_class
                            | Pending | Running -> ())
                        | Ok (Error _) -> ()
                        | Error failure ->
                            if
                              not (Retry.retryable Follow ~code:failure.code ())
                            then fail_request failure);
                        if Mtime.equal !last_seen previous_activity then (
                          last_seen := Clock.monotonic_now t.clock;
                          polling := true);
                        monitor ()))
              in
              monitor ()
          | Ok _ -> ())
        (fun () -> Promise.await stopped);
      `Stop_daemon);
  finish

let start t ~command ~resource ?stall_ms ~completion ~on_report ~on_failure
    ~on_close () =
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
    start_open t ~command ~resource ?stall_ms ~completion ~on_report ~on_failure
      ~on_close ()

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
