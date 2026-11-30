open Eio.Std
module B = Bus_registry
module S = Subscription
module H = Http_wire
module J = Yojson.Safe.Util

type release = unit -> unit
type failure_code = Job of Error_codes.Job.t | Request of Request_code.t

let failure_code = function
  | Job code -> Error_codes.Job.code code
  | Request code -> Request_code.code code

type failure = {
  code : failure_code;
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

let make ?(timing = Client_timing.client_defaults) ~sw ~clock ~subscription
    ~http ~client_id ~correlation_id () =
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
  | Error { route = Some route; member; reason } when job_channel route.channel
    ->
      dispatch route.channel
        (Error
           {
             Records.Job_event_refused_data.channel = route.channel;
             member;
             reason;
           })
  | _ -> ()

let send t ~correlation_id channel payload =
  ignore
    (H.emit t.http ~client_id:t.client_id ~correlation_id channel
       (Yojson.Safe.to_string payload))

let request t operation payload =
  let correlation_id = t.correlation_id () in
  let send () = send t ~correlation_id (B.request operation) payload in
  try
    match
      S.request t.subscription ~timeout_ms:t.timing.bus_request_timeout_ms
        ~correlation_id operation ~send
    with
    | Ok (S.Result value) ->
        Ok (Yojson.Safe.from_string (B.encode value) |> field "response")
    | Ok (S.Failure value) -> Error (Request_code.Bus (H.bus_failure value))
    | Error S.Timeout ->
        Error (Request_code.Bus Error_codes.Bus_request.Timeout)
    | Error S.Transport_closed ->
        Error (Request_code.Bus Error_codes.Bus_request.Closed)
    | Error S.Unsubscribed ->
        Error (Request_code.Bus Error_codes.Bus_request.Unsubscribed)
    | Error S.Unrecognized_failure ->
        Error (Request_code.Bus Error_codes.Bus_request.Rejected)
    | Error _ -> Error (Request_code.Transport Error_codes.Transport.Error)
  with H.Failed failure -> Error (Request_code.Transport failure.code)

let start_open t ~command ~resource ?stall_ms ~completion ~on_report ~on_failure
    ~on_close () =
  let verb : Enums.Job_type.t =
    match (command : Records.Job_create_command.t) with
    | MarkJobCreateCommand _ -> Mark
    | YieldJobCreateCommand _ -> Yield
  in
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
  let fail code payload =
    let failure_class =
      match field "failureClass" payload with
      | `String value -> Enums.Failure_class.of_string value
      | _ -> None
    in
    let message =
      match field "error" payload with
      | `String message -> Some message
      | _ -> None
    in
    on_failure { code; message; failure_class };
    finish ()
  in
  (* A value of the job's as [descriptor] reads it, handed to [read]; one that
     does not read so fails the delegation, saying [unread]. *)
  let decoded descriptor ~unread value read =
    match Models.decode descriptor (Yojson.Safe.to_string value) with
    | Ok model -> read model
    | Error _ ->
        on_failure
          {
            code = Request (Request_code.Transport Error_codes.Transport.Error);
            message = Some unread;
            failure_class = None;
          };
        finish ()
  in
  let unread = "A report of the job's does not read as its schema states." in
  let complete payload =
    decoded completion
      ~unread:"The job's completion is not the delegated verb's." payload
      (fun data ->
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
            else fail (Job Error_codes.Job.Failed) payload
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
          let payload =
            Yojson.Safe.from_string
              (Yojson.Raw.to_string
                 (Records.Job_create_command.to_json command))
          in
          match request t B.Operations.job_create payload with
          | Error code -> if not !finished then fail (Request code) (`Assoc [])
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
              let safe value =
                Yojson.Safe.from_string (Yojson.Raw.to_string value)
              in
              let cancel =
                safe (Records.Job_cancel_request.to_json { job_id = id })
              in
              let status_request =
                safe (Records.Job_status_request.to_json { job_id = id })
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
                        fail (Job Error_codes.Job.Stalled) (`Assoc []))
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
                               ( value,
                                 Models.decode Models.job_status_response
                                   (Yojson.Safe.to_string value) ))
                             status
                         with
                        | Ok (value, Ok response) -> (
                            match
                              (Records.Job_status_response.of_model response)
                                .status
                            with
                            | Complete ->
                                complete
                                  (`Assoc
                                     [
                                       ("jobId", text id);
                                       ( "jobType",
                                         text (Enums.Job_type.to_string verb) );
                                       ( "resourceId",
                                         text
                                           (Identifiers.Resource_id.to_string
                                              resource) );
                                     ])
                            | Failed -> fail (Job Error_codes.Job.Failed) value
                            | Cancelled ->
                                fail (Job Error_codes.Job.Cancelled) value
                            | Pending | Running -> ())
                        | Ok (_, Error _) | Error _ -> ());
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
        code = Request (Request_code.Bus Error_codes.Bus_request.Closed);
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
