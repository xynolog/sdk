open Eio.Std
include Client_record

let connect ?(client_timing = Client_timing.client_defaults) ?transport_timing
    ?telemetry ?restore ?save ?persistence ~sw ~clock ~session ~client_id ~key
    ~call ~global ~on_event () =
  let kept =
    match (persistence, restore, save) with
    | Some persistence, None, None ->
        Some (persistence, Kept_cache.make persistence ~clock)
    | None, _, _ -> None
    | _ -> invalid_arg "choose either a cache persistence or individual hooks"
  in
  let restore =
    match kept with
    | Some (_, cache) -> Some (Kept_cache.restore cache)
    | None -> restore
  in
  let said = Kept_for_first_reader.make () in
  let report failure =
    Kept_for_first_reader.say said (Transport_failure failure)
  in
  let http =
    Http_wire.make ?timing:transport_timing ?telemetry ~clock ~session ~key
      ~on_error:report ~call ()
  in
  let follower = ref None in
  let live = ref None in
  let listeners = ref [] in
  let deliver frame =
    (match Wire_stream.normalized frame with
    | Error (Wire_stream.Not_a_frame _ as refused) ->
        report
          {
            Http_wire.code = Error_codes.Transport.Error;
            status = None;
            message = Wire_stream.refusal_message refused;
          }
    | _ -> ());
    List.iter (fun handler -> !handler frame) (List.rev !listeners);
    on_event frame
  in
  let connect =
    Subscription.authenticated
      ~credential:(fun () -> Session.credential session)
      ~renew:(Session.refresh_refused session)
      ~on_refused:(fun status ->
        report
          {
            Http_wire.code = Error_codes.Transport.Unauthorized;
            status = Some status;
            message = "The gateway refused the stream's credential";
          })
      (Http_wire.subscribe http)
  in
  let on_event frame =
    Option.iter
      (fun delegation -> Delegation.on_frame delegation frame)
      !follower;
    Option.iter (fun cache -> Client_query.on_frame cache frame) !live;
    deliver frame
  in
  let bus =
    Subscription.start ?timing:transport_timing ?telemetry
      ?positions:
        (Option.map
           (fun (persistence, _) ->
             Kept_places.load persistence.Storage_persister.storage
               (Storage_persister.last_event_id_key persistence))
           kept)
      ~sw ~clock ~client_id ~global ~scopes:[] ~connect ~on_event ()
  in
  let delegation =
    Delegation.make ~timing:client_timing ~sw ~clock ~subscription:bus ~http
      ~client_id ~correlation_id:key ()
  in
  follower := Some delegation;
  let save, flush_cache =
    match kept with
    | None -> (save, ignore)
    | Some (persistence, cache) ->
        let task = State_task.make () in
        (* protocol/contract/CACHE-SEMANTICS.md, B17: a storage's write
           returns or throws, and a write it refuses stays owed. *)
        let refused refusal =
          Kept_for_first_reader.say said
            (Own
               {
                 code = Error_codes.Session.Save_refused;
                 message =
                   "The storage refused a write of what the client keeps: "
                   ^ Printexc.to_string refusal;
               })
        in
        (* Where the stream was, while no kept query has a fetch in flight
           and no refetch is owed (session/stored.json,
           lastEventIdKeyPrefix): none otherwise. *)
        let places () =
          match !live with
          | Some queries
            when Live_query.quiet queries ~kept:(Kept_cache.keeps cache) ->
              Subscription.positions bus
          | _ -> []
        in
        (* Writes each kept query's document that owes a save, then, when
           every one was written, the places noted with them: so the places
           never lead what the queries keep. *)
        let flush places =
          if Kept_cache.owed cache then
            match Kept_cache.write cache with
            | [] -> (
                try
                  Kept_places.write persistence.Storage_persister.storage
                    (Storage_persister.last_event_id_key persistence)
                    places
                with
                | Eio.Cancel.Cancelled _ as cancelled -> raise cancelled
                | refusal -> refused refusal)
            | refusals -> List.iter refused refusals
        in
        let schedule ((name, _, _) as key) value =
          if Kept_cache.keeps cache name then (
            Kept_cache.note cache key value;
            let due =
              State_task.deadline clock Client_timing.save_debounce_ms
            in
            State_task.replace task ~sw (fun current ->
                Clock.sleep_until clock due;
                if current () then flush (places ())))
        in
        ( Some schedule,
          fun () ->
            (* Read once, before the queries are disposed. *)
            let places = places () in
            State_task.dispose task;
            flush places )
  in
  let cache =
    Client_query.make ~timing:client_timing ?restore ?save ~sw ~clock ~bus ~http
      ~client_id ~key ()
  in
  live := Some cache;
  Fiber.fork_daemon ~sw (fun () ->
      let rec monitor previous dropped =
        match Subscription.await_state_change bus ~from:previous with
        | Enums.Connection_state.Closed ->
            flush_cache ();
            Live_query.close cache;
            `Stop_daemon
        | Enums.Connection_state.Open ->
            if dropped then
              Live_query.refetch cache ~on:"reopened" ~payload:None;
            monitor Enums.Connection_state.Open false
        | state ->
            monitor state
              (dropped || state = Enums.Connection_state.Reconnecting)
      in
      monitor Enums.Connection_state.Initial false);
  {
    sw;
    clock;
    timing = client_timing;
    cache;
    flush_cache;
    session;
    http;
    bus;
    delegation;
    client_id;
    key;
    on_event = deliver;
    listeners;
    said;
  }

let clock t = t.clock
let switch t = t.sw
let client_id t = t.client_id
let next_key t = t.key ()
let session t = t.session
let http t = t.http
let subscription t = t.bus
let delegation t = t.delegation

let emit t ?scope ?correlation_id channel payload =
  Http_wire.emit t.http ~client_id:t.client_id ?scope ?correlation_id channel
    (Bus_registry.encode payload)

let request t ?(timeout_ms = t.timing.bus_request_timeout_ms)
    ?normalize_refusals operation payload =
  let correlation_id = t.key () in
  let send () =
    ignore (emit t ~correlation_id (Bus_registry.request operation) payload)
  in
  Subscription.request t.bus ~timeout_ms ?normalize_refusals ~correlation_id
    operation ~send

let errors t = Kept_for_first_reader.read t.said

let close t =
  t.listeners := [];
  Fun.protect
    ~finally:(fun () ->
      Fun.protect
        ~finally:(fun () -> Kept_for_first_reader.close t.said)
        (fun () ->
          Live_query.close t.cache;
          Fun.protect
            ~finally:(fun () -> Subscription.close t.bus)
            (fun () -> Delegation.close t.delegation)))
    t.flush_cache

let await_closed t = Subscription.await_closed t.bus

type error =
  | Transport of Subscription.request_error
  | Refused of Http_wire.request_code
  | Http of Http_wire.failure

let ask t operation payload =
  try
    match request t operation payload with
    | Ok (Subscription.Result reply) -> Ok reply
    | Ok (Subscription.Failure failure) ->
        Error (Refused (Http_wire.Bus (Http_wire.bus_failure failure)))
    | Error error -> Error (Transport error)
  with Http_wire.Failed failure -> Error (Http failure)

let publish t ?correlation_id channel payload =
  if Subscription.state t.bus <> Enums.Connection_state.Closed then
    t.on_event
      (Ok
         (Wire_stream.Frame
            {
              id = None;
              route =
                {
                  channel = Bus_registry.name channel;
                  scope = None;
                  correlation_id;
                };
              trace = None;
              channel;
              source = Yojson.Safe.from_string (Bus_registry.encode payload);
              payload = Ok payload;
            }))

let signal t ?scope channel payload = ignore (emit t ?scope channel payload)

let drive t ?scope channel payload =
  try
    let body = emit t ?scope channel payload in
    let value =
      match Yojson.Safe.from_string body with
      | `Assoc fields -> (
          match List.assoc_opt "subscribers" fields with
          | Some (`Int count) -> Some count
          | _ -> None)
      | _ -> None
    in
    Ok value
  with
  | Http_wire.Failed failure -> Error (Http failure)
  | Yojson.Json_error _ -> Ok None

type query = {
  cache : (Live_query.key, Yojson.Safe.t) Live_query.t;
  query_key : Live_query.key;
  shown : Yojson.Safe.t -> Yojson.Safe.t;
      (** What a reader sees of the value the cache holds: a resource's
          annotations, of the GetAnnotationsResponse kept; any other value as it
          is. *)
}

let query (t : t) query_key =
  match Client_query.asked query_key with
  | None -> invalid_arg (Client_query.misused query_key)
  | Some (Annotations _) ->
      {
        cache = t.cache;
        query_key;
        shown = Yojson.Safe.Util.member "annotations";
      }
  | Some (Operation _) -> { cache = t.cache; query_key; shown = Fun.id }

let observe query ~on_state ~on_close =
  Live_query.observe query.cache query.query_key ~on_close ~on_state:(function
    | Live_query.Ready value -> on_state (Live_query.Ready (query.shown value))
    | (Pending | Failed _) as state -> on_state state)

let fresh query =
  Result.map query.shown (Live_query.fresh query.cache query.query_key)

let invalidate query = Live_query.invalidate query.cache query.query_key

type unsubscribe = unit -> unit

let on_frame t receive : unsubscribe =
  let handler = ref receive in
  if Subscription.state t.bus <> Enums.Connection_state.Closed then
    t.listeners := handler :: !(t.listeners);
  fun () ->
    t.listeners := List.filter (fun other -> other != handler) !(t.listeners)

let on_channel t channel receive =
  on_frame t (function
    | Ok (Wire_stream.Frame { route; payload = Ok payload; _ })
      when route.channel = Bus_registry.name channel -> (
        match
          Bus_registry.decode_received channel (Bus_registry.encode payload)
        with
        | Ok value -> receive value
        | Error _ -> ())
    | _ -> ())

let content run =
  try Ok (run ()) with Http_wire.Failed failure -> Error (Http failure)
