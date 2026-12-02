open Eio.Std

type scope = {
  resource : Identifiers.Resource_id.t;
  channels : Bus_registry.packed_channel list;
}

type snapshot = {
  client_id : string;
  global : Bus_registry.packed_channel list;
  scoped : (scope * string option) list;
  pending_replies : string list;
}

type open_error = Retry | Retry_after of int | No_credential

type credential_error =
  | Connect_failed
  | Connect_retry_after of int
  | Credential_refused of int

let authenticated ~credential ~renew ~on_refused connect =
  let refused = ref [] in
  let replacement = ref None in
  let rec attempt ~sw snapshot bearer may_renew =
    match connect ~sw snapshot ~bearer with
    | Ok reader ->
        refused := [];
        replacement := None;
        Ok reader
    | Error Connect_failed -> Error Retry
    | Error (Connect_retry_after ms) -> Error (Retry_after ms)
    | Error (Credential_refused status) -> (
        refused := bearer :: !refused;
        on_refused status;
        if not may_renew then Error No_credential
        else
          match renew ~refused:bearer with
          | Some bearer when not (List.mem bearer !refused) ->
              replacement := Some bearer;
              attempt ~sw snapshot bearer false
          | _ -> Error No_credential)
  in
  fun ~sw snapshot ->
    match credential () with
    | Some bearer when not (List.mem bearer !refused) ->
        let fresh = !replacement <> Some bearer in
        if fresh then (
          refused := [];
          replacement := None);
        attempt ~sw snapshot bearer fresh
    | _ -> Error No_credential

type ('result, 'failure) reply =
  | Result of {
      value : 'result Bus_registry.decoded;
      trace : Records.Trace_carrier.t option;
    }
  | Failure of 'failure Bus_registry.decoded

type request_error =
  | Transport_closed
  | Timeout
  | Duplicate_id
  | Unsubscribed
  | Frame_refusal of Records.Frame_refusal.t

type t = {
  clock : Clock.t;
  timing : Client_timing.transport;
  telemetry : Telemetry.t option;
  client_id : string;
  global : Bus_registry.packed_channel list;
  scopes : (string, (unit ref * scope) list) Hashtbl.t;
  mutable scope_change : Mtime.t option;
  mutable scopes_changed : unit Promise.t * unit Promise.u;
  connect : sw:Switch.t -> snapshot -> (Eio.Buf_read.t, open_error) result;
  on_event : (Wire_stream.frame, Wire_stream.refusal) result -> unit;
  positions : (string, string) Hashtbl.t;
  seen : (string, unit) Hashtbl.t;
  recent : string Queue.t;
  pending :
    (string, (Wire_stream.frame, Wire_stream.refusal) result -> unit) Hashtbl.t;
  closing : unit Promise.t;
  close_now : unit Promise.u;
  closed : unit Promise.t;
  mutable state : Enums.Connection_state.t;
  mutable changed : unit Promise.t * unit Promise.u;
}

let names =
  List.map (fun (Bus_registry.Channel channel) -> Bus_registry.name channel)

let scope_key scope = Identifiers.Resource_id.to_string scope

let encode_subscription (snapshot : snapshot) =
  Result.map Models.encode
    (Records.Bus_subscribe_request.to_model
       {
         client_id = snapshot.client_id;
         global = Some (names snapshot.global);
         scoped =
           Some
             (List.map
                (fun (scope, last_event_id) ->
                  {
                    Records.Bus_subscribe_request_scoped_item.scope =
                      scope_key scope.resource;
                    channels = names scope.channels;
                    last_event_id;
                  })
                snapshot.scoped);
         pending_replies = Some snapshot.pending_replies;
       })

let scope_channels holds =
  List.concat_map (fun (_, scope) -> scope.channels) holds
  |> List.sort_uniq
       (fun (Bus_registry.Channel left) (Bus_registry.Channel right) ->
         String.compare (Bus_registry.name left) (Bus_registry.name right))

let snapshot t =
  {
    client_id = t.client_id;
    global = t.global;
    scoped =
      Hashtbl.to_seq t.scopes |> List.of_seq
      |> List.sort (fun (left, _) (right, _) -> String.compare left right)
      |> List.filter_map (fun (key, holds) ->
          match holds with
          | [] -> None
          | (_, scope) :: _ ->
              Some
                ( { scope with channels = scope_channels holds },
                  Hashtbl.find_opt t.positions key ));
    pending_replies =
      Hashtbl.to_seq_keys t.pending |> List.of_seq |> List.sort String.compare;
  }

let set_state t state =
  if t.state <> state then (
    t.state <- state;
    let _, wake = t.changed in
    t.changed <- Promise.create ();
    Promise.resolve wake ())

let state t = t.state

let rec await_state_change t ~from =
  if t.state <> from || t.state = Enums.Connection_state.Closed then t.state
  else (
    Promise.await (fst t.changed);
    await_state_change t ~from)

let close t =
  if not (Promise.is_resolved t.closing) then Promise.resolve t.close_now ()

let await_closed t = Promise.await t.closed

let after start milliseconds =
  let span =
    Mtime.Span.of_uint64_ns (Int64.of_float (milliseconds *. 1_000_000.))
  in
  match Mtime.add_span start span with
  | Some time -> time
  | None -> Mtime.max_stamp

let deadline t milliseconds = after (Clock.monotonic_now t.clock) milliseconds
let sleep t milliseconds = Clock.sleep_until t.clock (deadline t milliseconds)

let schedule_scope_change t ~addition =
  let delay =
    if addition then Client_timing.reconnect_debounce_ms
    else t.timing.lazy_remove_ms
  in
  let due = deadline t (float delay) in
  let due =
    match t.scope_change with
    | Some old when (not addition) && Mtime.compare old due < 0 -> old
    | _ -> due
  in
  t.scope_change <- Some due;
  let _, wake = t.scopes_changed in
  t.scopes_changed <- Promise.create ();
  Promise.resolve wake ()

let hold_scope t scope =
  let key = scope_key scope.resource in
  let current () = Option.value (Hashtbl.find_opt t.scopes key) ~default:[] in
  let token = ref () in
  let add = current () in
  let held = (token, scope) :: add in
  let changed left right =
    names (scope_channels left) <> names (scope_channels right)
  in
  if
    t.state <> Enums.Connection_state.Closed
    && not (Promise.is_resolved t.closing)
  then (
    Hashtbl.replace t.scopes key held;
    if changed add held then schedule_scope_change t ~addition:true);
  fun () ->
    let held = current () in
    let remaining = List.filter (fun (id, _) -> id != token) held in
    (match remaining with
    | [] -> Hashtbl.remove t.scopes key
    | _ -> Hashtbl.replace t.scopes key remaining);
    if t.state <> Enums.Connection_state.Closed && changed held remaining then
      schedule_scope_change t ~addition:false

let route = function
  | Ok (Wire_stream.Frame { route; _ }) -> Some route
  | Error (Wire_stream.Invalid_frame { route; _ }) -> route
  | Error (Wire_stream.Unknown_channel _) -> None

(* A PersistedEventId's sequence number: none for any other id, which is no
   place (protocol/specs/src/components/schemas/PersistedEventId.json). *)
let position id =
  match
    Models.read Models.persisted_event_id
      (`Stringlit (Yojson.Safe.to_string (`String id)))
  with
  | Error _ -> None
  | Ok _ ->
      let separator = String.rindex id '-' in
      Some
        (Z.of_string
           (String.sub id (separator + 1) (String.length id - separator - 1)))

let advance_position t scope id =
  let key = scope_key scope in
  match position id with
  | None -> ()
  | Some next ->
      let previous = Option.bind (Hashtbl.find_opt t.positions key) position in
      if
        Option.fold ~none:true
          ~some:(fun previous -> Z.gt next previous)
          previous
      then Hashtbl.replace t.positions key id

let first_delivery t = function
  | Ok (Wire_stream.Frame { id = Some id; _ }) ->
      if Hashtbl.mem t.seen id then false
      else (
        Hashtbl.add t.seen id ();
        Queue.add id t.recent;
        if Queue.length t.recent > t.timing.seen_event_ids_count then
          Hashtbl.remove t.seen (Queue.take t.recent);
        true)
  | _ -> true

(* After the handlers: a save that runs while one of them yields cannot write
   a place ahead of the refetch its event starts. *)
let note_position t = function
  | Ok (Wire_stream.Frame { id = Some id; route; channel; payload = Ok _; _ })
    -> (
      match (Bus_registry.delivery channel, route.scope) with
      | Some Bus_registry.Positioned, Some scope -> advance_position t scope id
      | _ -> ())
  | _ -> ()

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

(* The recv span of a job:claimed frame that carried no trace begins the
   job's trace (WORKER-CONTRACT T1): through the OpenTelemetry tracer the
   process installed, with no parent, the ambient span left out, so that the
   installed sampler decides it. A span it records gives the trace its
   context; one it does not, or no tracer installed, a trace nothing records,
   never the ambient span's. [f] runs in the span, handed the trace. *)
let begin_root (name, kind) attributes f =
  let module Otel = Opentelemetry in
  if Otel.Tracer.enabled (Otel.Trace_provider.get ()) then
    Opentelemetry_ambient_context.with_key_unbound Otel.Span.k_ambient
      (fun () ->
        Otel.Trace_provider.with_
          ~kind:
            (match kind with
            | Telemetry.Client -> Otel.Span_kind.Span_kind_client
            | Producer -> Span_kind_producer
            | Consumer -> Span_kind_consumer)
          ~attrs:
            (List.map
               (fun (key, value) ->
                 ( key,
                   match value with
                   | Telemetry.String text -> `String text
                   | Int number -> `Int number
                   | Bool flag -> `Bool flag ))
               attributes)
          name
          (fun span ->
            let context = Otel.Span.to_span_ctx span in
            f
              (if Otel.Span.is_recording span && Otel.Span_ctx.is_valid context
               then
                 {
                   Records.Trace_carrier.traceparent =
                     Bytes.to_string
                       (Otel.Span_ctx.to_w3c_trace_context context);
                   tracestate =
                     (match Otel.Span_ctx.trace_state context with
                     | "" -> None
                     | stated -> Some stated);
                 }
               else unrecorded_trace ())))
  else f (unrecorded_trace ())

(* Each frame is received in its bus.recv span, in the trace it was sent
   under. A job:claimed frame that carried none is received in a trace its
   recv span begins, and is delivered in it. *)
let dispatch t event =
  if first_delivery t event then
    let deliver event =
      (match Option.bind (route event) (fun route -> route.correlation_id) with
      | Some id ->
          Option.iter
            (fun receive -> receive event)
            (Hashtbl.find_opt t.pending id)
      | None -> ());
      t.on_event event;
      note_position t event
    in
    match event with
    | Ok (Wire_stream.Frame frame) when Result.is_ok frame.payload -> (
        let route = frame.route in
        let open Telemetry_facts in
        let prefix, kind = bus_recv in
        let span = (prefix ^ route.channel, kind) in
        let attributes =
          (attr_bus_channel, Telemetry.String route.channel)
          :: Option.to_list
               (Option.map
                  (fun scope ->
                    (attr_bus_scope, Telemetry.String (scope_key scope)))
                  route.scope)
        in
        let received trace event =
          Telemetry.around ?trace t.telemetry ~clock:t.clock span attributes
            (fun () -> deliver event)
        in
        match frame.trace with
        | None
          when route.channel
               = Bus_registry.name Bus_registry.Channels.job_claimed ->
            begin_root span attributes (fun trace ->
                received (Some trace)
                  (Ok (Wire_stream.Frame { frame with trace = Some trace })))
        | trace -> received trace event)
    | _ -> deliver event

let read_stream t ~retired input =
  let rec loop () =
    if Promise.is_resolved t.closing then ()
    else
      match Wire_stream.read input with
      | exception Eio.Io _ -> ()
      | None -> ()
      | Some event ->
          (match event with
          | Ok (Wire_stream.Frame { route; payload = Ok payload; trace; _ })
            when Bus_log.active () ->
              Bus_log.write Bus_log.Recv ~channel:route.channel
                ?correlation_id:route.correlation_id
                ?scope:
                  (Option.map Identifiers.Resource_id.to_string route.scope)
                ?trace:
                  (Option.bind trace (fun (trace : Records.Trace_carrier.t) ->
                       Bus_log.trace_id trace.traceparent))
                (Yojson.Safe.from_string (Bus_registry.encode payload));
              (* What closing a retired stream at once would have lost. *)
              if Promise.is_resolved retired then
                Bus_log.write_linger ~channel:route.channel
          | _ -> ());
          dispatch t event;
          loop ()
  in
  loop ()

let open_stream t sw snapshot =
  Fiber.first
    (fun () ->
      try t.connect ~sw snapshot with Eio.Io _ | End_of_file -> Error Retry)
    (fun () ->
      sleep t (float t.timing.stream_open_timeout_ms);
      Error Retry)

let scope_signature snapshot =
  List.map
    (fun (scope, _) -> (scope_key scope.resource, names scope.channels))
    snapshot.scoped

type stream = {
  scopes : (string * string list) list;
  ready : (unit, open_error) result Promise.t;
  ended : unit Promise.t;
  read : unit -> unit;
  retire : unit -> unit;
  stop : unit -> unit;
}

let spawn_stream t lifetime =
  t.scope_change <- None;
  let requested = snapshot t in
  let ready, opened = Promise.create () in
  let begin_read, read_now = Promise.create () in
  let retired, retire_now = Promise.create () in
  let stopping, stop_now = Promise.create () in
  let ended, mark_ended = Promise.create () in
  let resolve promise resolver =
    if not (Promise.is_resolved promise) then Promise.resolve resolver ()
  in
  Fiber.fork_daemon ~sw:lifetime (fun () ->
      Fun.protect
        ~finally:(fun () -> Promise.resolve mark_ended ())
        (fun () ->
          Fiber.first
            (fun () ->
              Switch.run @@ fun sw ->
              match open_stream t sw requested with
              | Error error -> Promise.resolve opened (Error error)
              | Ok input ->
                  Promise.resolve opened (Ok ());
                  Promise.await begin_read;
                  read_stream t ~retired input)
            (fun () -> Promise.await stopping));
      `Stop_daemon);
  {
    scopes = scope_signature requested;
    ready;
    ended;
    read = (fun () -> resolve begin_read read_now);
    retire = (fun () -> resolve retired retire_now);
    stop = (fun () -> resolve stopping stop_now);
  }

let rec await_scope_change t =
  let changed = fst t.scopes_changed in
  match t.scope_change with
  | None ->
      Promise.await changed;
      await_scope_change t
  | Some due -> (
      match
        Fiber.first
          (fun () ->
            Clock.sleep_until t.clock due;
            `Due)
          (fun () ->
            Promise.await changed;
            `Changed)
      with
      | `Due -> if t.scope_change <> Some due then await_scope_change t
      | `Changed -> await_scope_change t)

let run t =
  Switch.run @@ fun lifetime ->
  let recovered = ref None in
  let end_outage () =
    Option.iter (fun wake -> Promise.resolve wake ()) !recovered;
    recovered := None
  in
  let begin_outage () =
    if Option.is_none !recovered then (
      set_state t Enums.Connection_state.Reconnecting;
      let restored, restore = Promise.create () in
      recovered := Some restore;
      let degraded_at =
        deadline t (float Client_timing.degraded_threshold_ms)
      in
      Fiber.fork_daemon ~sw:lifetime (fun () ->
          Fiber.first
            (fun () ->
              Clock.sleep_until t.clock degraded_at;
              if not (Promise.is_resolved restored) then
                set_state t Enums.Connection_state.Degraded)
            (fun () -> Promise.await restored);
          `Stop_daemon))
  in
  let activate stream =
    end_outage ();
    set_state t Enums.Connection_state.Open;
    stream.read ()
  in
  let backoff ?(minimum = 0) step =
    let delay = float step *. (0.5 +. (Clock.jitter t.clock *. 0.5)) in
    sleep t (max (float minimum) delay);
    min (step * 2) Client_timing.max_reconnect_ms
  in
  let rec connect step =
    let stream = spawn_stream t lifetime in
    settle step stream
  and settle step stream =
    match Promise.await stream.ready with
    | Ok () ->
        activate stream;
        serve stream
    | Error No_credential ->
        end_outage ();
        set_state t Enums.Connection_state.Unauthenticated;
        sleep t (float t.timing.reconnect_ms);
        set_state t Enums.Connection_state.Connecting;
        connect t.timing.reconnect_ms
    | Error (Retry | Retry_after _) as error ->
        begin_outage ();
        let minimum =
          match error with Error (Retry_after ms) -> ms | _ -> 0
        in
        connect (backoff ~minimum step)
  and serve active =
    match
      Fiber.first
        (fun () ->
          Promise.await active.ended;
          `Dropped)
        (fun () ->
          await_scope_change t;
          `Replace)
    with
    | `Dropped ->
        begin_outage ();
        connect (backoff t.timing.reconnect_ms)
    | `Replace ->
        if active.scopes = scope_signature (snapshot t) then (
          t.scope_change <- None;
          serve active)
        else replace active
  and replace active =
    let candidate = spawn_stream t lifetime in
    match
      Fiber.first
        (fun () ->
          ignore (Promise.await candidate.ready);
          `Ready)
        (fun () ->
          Promise.await active.ended;
          `Dropped)
    with
    | `Dropped ->
        begin_outage ();
        settle t.timing.reconnect_ms candidate
    | `Ready -> (
        match Promise.await candidate.ready with
        | Error _ ->
            if Option.is_none t.scope_change then
              schedule_scope_change t ~addition:false;
            serve active
        | Ok () ->
            active.retire ();
            activate candidate;
            Fiber.fork_daemon ~sw:lifetime (fun () ->
                sleep t (float t.timing.linger_ms);
                active.stop ();
                `Stop_daemon);
            serve candidate)
  in
  set_state t Enums.Connection_state.Connecting;
  connect t.timing.reconnect_ms

let start ~timing ?telemetry ~sw ~clock ~client_id ~global ~scopes ~connect
    ~on_event () =
  let closing, close_now = Promise.create () in
  let closed, mark_closed = Promise.create () in
  let t =
    {
      clock;
      timing;
      telemetry;
      client_id;
      global;
      scopes = Hashtbl.create 8;
      scope_change = None;
      scopes_changed = Promise.create ();
      connect;
      on_event;
      positions = Hashtbl.create 8;
      seen = Hashtbl.create timing.seen_event_ids_count;
      recent = Queue.create ();
      pending = Hashtbl.create 8;
      closing;
      close_now;
      closed;
      state = Enums.Connection_state.Initial;
      changed = Promise.create ();
    }
  in
  List.iter
    (fun scope ->
      let key = scope_key scope.resource in
      let holds = Option.value (Hashtbl.find_opt t.scopes key) ~default:[] in
      Hashtbl.replace t.scopes key ((ref (), scope) :: holds))
    scopes;
  Fiber.fork_daemon ~sw (fun () ->
      Fun.protect
        ~finally:(fun () ->
          set_state t Enums.Connection_state.Closed;
          Promise.resolve mark_closed ())
        (fun () ->
          Fiber.first (fun () -> run t) (fun () -> Promise.await closing));
      `Stop_daemon);
  t

let rec await_open t =
  if Promise.is_resolved t.closing then Error Transport_closed
  else
    match t.state with
    | Enums.Connection_state.Open -> Ok ()
    | Enums.Connection_state.Closed -> Error Transport_closed
    | _ ->
        Promise.await (fst t.changed);
        await_open t

let request t ~timeout_ms ~correlation_id operation ~send =
  let result = Bus_registry.result operation in
  let failure = Bus_registry.failure operation in
  let result_name = Bus_registry.name result in
  let failure_name = Bus_registry.name failure in
  let globals = names t.global in
  let expires = deadline t (float (max 0 timeout_ms)) in
  let wait () =
    match await_open t with
    | Error error -> Error error
    | Ok () ->
        if Mtime.compare (Clock.monotonic_now t.clock) expires >= 0 then
          Error Timeout
        else if Hashtbl.mem t.pending correlation_id then Error Duplicate_id
        else
          let reply, settle = Promise.create () in
          let decode channel wrap route source payload =
            Bus_registry.decode_received channel (Bus_registry.encode payload)
            |> Result.map wrap
            |> Result.map_error (fun fault ->
                Frame_refusal (Wire_stream.payload_refused route source fault))
          in
          let receive event =
            if
              (not (Promise.is_resolved reply))
              && Mtime.compare (Clock.monotonic_now t.clock) expires < 0
            then (
              let matched =
                match Wire_stream.normalized event with
                | Error (Wire_stream.Refused refusal)
                  when refusal.channel = result_name
                       || refusal.channel = failure_name ->
                    Some (Error (Frame_refusal refusal))
                | Ok
                    (Wire_stream.Frame
                       { route; source; payload = Ok payload; trace; _ })
                  when route.channel = result_name ->
                    Some
                      (decode result
                         (fun value -> Result { value; trace })
                         route source payload)
                | Ok
                    (Wire_stream.Frame
                       { route; source; payload = Ok payload; _ })
                  when route.channel = failure_name ->
                    Some
                      (decode failure
                         (fun value -> Failure value)
                         route source payload)
                | _ -> None
              in
              Option.iter (Promise.resolve settle) matched;
              if Option.is_some matched then
                Hashtbl.remove t.pending correlation_id)
          in
          Hashtbl.add t.pending correlation_id receive;
          Fun.protect
            ~finally:(fun () ->
              match Hashtbl.find_opt t.pending correlation_id with
              | Some active when active == receive ->
                  Hashtbl.remove t.pending correlation_id
              | _ -> ())
            (fun () ->
              send ();
              Promise.await reply)
  in
  if t.state = Enums.Connection_state.Closed || Promise.is_resolved t.closing
  then Error Transport_closed
  else if not (List.mem result_name globals && List.mem failure_name globals)
  then Error Unsubscribed
  else
    Fiber.first
      (fun () ->
        Fiber.first wait (fun () ->
            Clock.sleep_until t.clock expires;
            Error Timeout))
      (fun () ->
        await_closed t;
        Error Transport_closed)

let positions t = Hashtbl.to_seq t.positions |> List.of_seq

let take_up_places t places =
  List.iter
    (fun (scope, id) ->
      if Option.is_some (position id) && not (Hashtbl.mem t.positions scope)
      then Hashtbl.add t.positions scope id)
    places
