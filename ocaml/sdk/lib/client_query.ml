open Eio.Std
module B = Bus_registry
module J = Yojson.Safe.Util

let scoped_channels =
  List.filter (fun (B.Channel ch) -> B.audience ch = Some B.Scoped) B.channels

let limits_operations =
  List.filter
    (fun (B.Operation op) ->
      String.ends_with ~suffix:":limits-requested" (B.name (B.request op)))
    B.operations

let request ?(on_sent = ignore) ~timeout_ms bus http ~client_id ~key operation
    payload =
  let correlation_id = key () in
  let send () =
    ignore
      (Http_wire.emit http ~client_id ~correlation_id (B.request operation)
         (Strict_json.write payload));
    on_sent ()
  in
  try
    Subscription.request bus ~timeout_ms ~correlation_id operation ~send
    |> Request_outcome.of_reply
    |> Result.map (fun response ->
        J.member "response" (Yojson.Safe.from_string (B.encode response)))
  with Http_wire.Failed failure -> Error (Request_outcome.of_http failure)

let join_limits engines limits =
  let list = function `List values -> values | _ -> [] in
  let identity entry = J.member "engine" entry in
  let lookup engine =
    List.find_opt (fun limit -> identity limit = identity engine) limits
  in
  `List
    (List.map
       (fun engine ->
         match (engine, lookup engine) with
         | `Assoc fields, Some limit ->
             `Assoc (("limits", J.member "limits" limit) :: fields)
         | _ -> engine)
       (list engines))

type asked =
  | Annotations of Identifiers.Resource_id.t
  | Conversation of Identifiers.Conversation_id.t
  | Conversation_run of Identifiers.Conversation_id.t * Identifiers.Run_id.t
  | Operation of Bus_registry.packed_operation

(* What a live query's key asks: a resource's annotations, a conversation, a
   run over one, or one bus operation's answer. A name no query has, or a read
   of an id that does not read, asks nothing: the caller's misuse, refused
   where the query is made. *)
let asked (name, subject, argument) =
  let id of_string stated =
    Option.bind stated (fun id -> Result.to_option (of_string id))
  in
  let conversation () = id Identifiers.Conversation_id.of_string subject in
  match List.assoc_opt name Live_query.operations with
  | Some operation -> Some (Operation operation)
  | None when name = Live_facts.Query.annotations ->
      id Identifiers.Resource_id.of_string subject
      |> Option.map (fun id -> Annotations id)
  | None when name = Live_facts.Query.conversation ->
      Option.map (fun id -> Conversation id) (conversation ())
  | None when name = Live_facts.Query.conversation_run ->
      Option.bind (conversation ()) (fun conversation ->
          id Identifiers.Run_id.of_string argument
          |> Option.map (fun run -> Conversation_run (conversation, run)))
  | None -> None

let misused (name, subject, _) =
  "no live query asks " ^ name
  ^ Option.fold ~none:"" ~some:(fun id -> " of " ^ id) subject

(* Whether [name] asks for a page: its key's argument is the request it sends,
   and its value the whole answer. *)
let paged name =
  List.mem name
    Live_facts.Query.
      [ resources; matched_resources; referenced_by; conversations ]

let make ~(timing : Client_timing.client) ?restore ?save ~sw ~clock ~bus ~http
    ~client_id ~key () =
  let timeout_ms = timing.bus_request_timeout_ms in
  let content name read =
    match Strict_json.read (read ()) with
    | Ok answered -> Ok answered
    | Error message ->
        Request_outcome.unreadable
          ~fault:(Refusals.fault_of (Models.Invalid_json message))
          name
    | exception Http_wire.Failed failure ->
        Error (Request_outcome.of_http failure)
  in
  let load ((name, resource, argument) as query) =
    match asked query with
    | None -> invalid_arg (misused query)
    | Some (Annotations id) ->
        content name (fun () -> Http_wire.annotations http id)
    | Some (Conversation id) ->
        content name (fun () -> Http_wire.conversation http id)
    | Some (Conversation_run (id, run)) ->
        content name (fun () -> Http_wire.conversation_run http id run)
    | Some (Operation (B.Operation operation)) ->
        let field name = Option.map (fun value -> (name, `String value)) in
        let payload =
          match argument with
          | Some encoded when paged name -> Yojson.Safe.from_string encoded
          | _ ->
              `Assoc
                (List.filter_map Fun.id
                   [
                     field "resourceId" resource; field "annotationId" argument;
                   ])
        in
        let read ?on_sent () =
          request ?on_sent ~timeout_ms bus http ~client_id ~key operation
            payload
        in
        if name = Live_facts.Query.engines then (
          let answer = ref (Error Live_query.closed) in
          let limits = ref [] in
          let sent, mark_sent = Promise.create () in
          let ready () =
            if not (Promise.is_resolved sent) then Promise.resolve mark_sent ()
          in
          Fiber.both
            (fun () ->
              Fun.protect ~finally:ready (fun () ->
                  answer := read ~on_sent:ready ()))
            (fun () ->
              Promise.await sent;
              Fiber.all
                (List.map
                   (fun (B.Operation op) () ->
                     match
                       request ~timeout_ms bus http ~client_id ~key op
                         (`Assoc [])
                     with
                     | Ok response -> (
                         match J.member "limits" response with
                         | `List values -> limits := values @ !limits
                         | _ -> ())
                     | Error _ -> ())
                   limits_operations));
          Result.map
            (fun json -> join_limits (J.member "engines" json) !limits)
            !answer)
        else
          Result.map
            (fun json -> if paged name then json else J.member name json)
            (read ())
  in
  (* No resource's scope carries the events of a conversation. *)
  let hold ((_, id, _) as query) =
    match
      ( asked query,
        Option.bind id (fun id ->
            Result.to_option (Identifiers.Resource_id.of_string id)) )
    with
    | Some (Conversation _ | Conversation_run _), _ | _, None -> Fun.id
    | _, Some resource ->
        Subscription.hold_scope bus { resource; channels = scoped_channels }
  in
  Live_query.make ~window_ms:timing.invalidation_window_ms ?restore ?save ~sw
    ~clock ~load ~hold ()

let on_frame cache = function
  | Ok (Wire_stream.Frame { route; payload; _ }) ->
      let payload =
        Result.to_option payload
        |> Option.map (fun value -> Yojson.Safe.from_string (B.encode value))
      in
      Live_query.refetch cache ~on:route.channel ~payload
  | Error (Wire_stream.Invalid_frame { route = Some route; _ }) ->
      Live_query.refetch cache ~on:route.channel ~payload:None
  | _ -> ()
