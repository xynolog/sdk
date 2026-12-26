type route = {
  channel : string;
  correlation_id : string option;
  scope : Identifiers.Resource_id.t option;
}

type frame =
  | Frame : {
      id : string option;
      route : route;
      channel : 'a Bus_registry.channel;
      trace : Records.Trace_carrier.t option;
      source : Yojson.Safe.t;
      payload : ('a Bus_registry.decoded, Bus_registry.decode_error) result;
    }
      -> frame

type refusal =
  | Invalid_frame of {
      id : string option;
      route : route option;
      payload : Yojson.Safe.t option;
      fault : Models.decode_error;
    }
  | Unknown_channel of {
      id : string option;
      route : route;
      payload : Yojson.Safe.t;
    }

let channels =
  List.to_seq Bus_registry.channels
  |> Seq.map (fun (Bus_registry.Channel channel as packed) ->
      (Bus_registry.name channel, packed))
  |> Hashtbl.of_seq

let string = function
  | `Stringlit literal -> (
      match Yojson.Safe.from_string literal with
      | `String value when value <> "" -> Some value
      | _ -> None)
  | _ -> None

let scope value =
  Option.bind (string value) (fun value ->
      Result.to_option (Identifiers.Resource_id.of_string value))

let safe raw = Yojson.Safe.from_string (Yojson.Raw.to_string raw)

(* The way to the first number [value] holds, in the order its line holds
   them, whose text rounds past the greatest finite double to an infinity,
   which no SDK holds (I-JSON, RFC 7493 § 2.2): [way] and the names of the
   members it is within, joined by dots, an array adding no step. *)
let rec past_double way : Yojson.Raw.t -> string option = function
  | `Intlit literal | `Floatlit literal ->
      if Float.is_finite (float_of_string literal) then None else Some way
  | `List values -> List.find_map (past_double way) values
  | `Assoc members ->
      List.find_map
        (fun (name, value) -> past_double (way ^ "." ^ name) value)
        members
  | `Null | `Bool _ | `Stringlit _ -> None

let recover source =
  match Json_scan.strict ~past_double_held:true source with
  | Ok (`Assoc fields) -> (
      let get key read = Option.bind (List.assoc_opt key fields) read in
      let payload =
        Option.bind (List.assoc_opt Gateway_http.Bus_frame.payload fields)
          (fun raw ->
            match past_double Gateway_http.Bus_frame.payload raw with
            | None -> Some (safe raw)
            | Some _ -> None)
      in
      let valid_scope =
        match List.assoc_opt Gateway_http.Bus_frame.scope fields with
        | None -> Some None
        | Some value -> Option.map Option.some (scope value)
      in
      match (get Gateway_http.Bus_frame.channel string, valid_scope) with
      | Some channel, Some scope ->
          ( Some
              {
                channel;
                scope;
                correlation_id =
                  get Gateway_http.Bus_frame.correlation_id string;
              },
            payload )
      | _ -> (None, payload))
  | _ -> (None, None)

let take_trace fields =
  let trace =
    Option.bind (List.assoc_opt Bus_registry.trace_field fields) (fun carrier ->
        match Models.read Models.trace_carrier carrier with
        | Error _ -> None
        | Ok model ->
            Result.to_option
              (Records.Trace_carrier.of_json
                 (Yojson.Safe.from_string (Models.encode model))))
  in
  ( `Assoc (List.filter (fun (key, _) -> key <> Bus_registry.trace_field) fields),
    trace )

let untraced = function
  | `Assoc fields -> `Assoc (List.remove_assoc Bus_registry.trace_field fields)
  | source -> source

let read_frame source =
  match Json_scan.strict ~past_double_held:true source with
  | Error message -> Error (Models.Invalid_json message)
  | Ok json ->
      Result.map_error
        (fun fault -> Models.Invalid_payload fault)
        (Models.read Models.bus_frame json)

let decode id source =
  match read_frame source with
  | Error fault ->
      let route, payload = recover source in
      Error (Invalid_frame { id; route; payload; fault })
  | Ok model -> (
      let fields = Records.Bus_frame.of_model model in
      let route =
        {
          channel = fields.channel;
          correlation_id = fields.correlation_id;
          scope =
            Option.bind fields.scope (fun value ->
                Result.to_option (Identifiers.Resource_id.of_string value));
        }
      in
      match
        past_double Gateway_http.Bus_frame.payload (`Assoc fields.payload)
      with
      | Some member ->
          Error
            (Invalid_frame
               {
                 id;
                 route = Some route;
                 payload = None;
                 fault =
                   Models.Invalid_payload
                     { member; reason = Enums.Frame_refusal_reason.Malformed };
               })
      | None -> (
          let source = safe (`Assoc fields.payload) in
          match Hashtbl.find_opt channels route.channel with
          | None -> Error (Unknown_channel { id; route; payload = source })
          | Some (Bus_registry.Channel channel) ->
              let raw, trace = take_trace fields.payload in
              let payload =
                Bus_registry.decode_received channel (Yojson.Raw.to_string raw)
              in
              Ok (Frame { id; route; channel; trace; source; payload })))

let field line =
  match String.index_opt line ':' with
  | None -> (line, "")
  | Some index ->
      let first = index + 1 in
      let first =
        if first < String.length line && line.[first] = ' ' then first + 1
        else first
      in
      ( String.sub line 0 index,
        String.sub line first (String.length line - first) )

let read reader =
  let rec next event id data =
    match Eio.Buf_read.line reader with
    | exception End_of_file -> None
    | "" ->
        if event = Some Bus_registry.stream_event && data <> [] then
          Some (decode id (String.concat "\n" (List.rev data)))
        else next None None []
    | line -> (
        match field line with
        | "event", value -> next (Some value) id data
        | "id", value -> next event (Some value) data
        | "data", value -> next event id (value :: data)
        | _ -> next event id data)
  in
  next None None []

type emit_error =
  | Not_emittable
  | Invalid_payload of Bus_registry.decode_error
  | Invalid_envelope of Models.decode_error

let encode_emit ?scope ?client_id ?correlation_id channel source =
  match
    ((Bus_registry.facts channel).may_emit, Bus_registry.decode channel source)
  with
  | Nobody, _ -> Error Not_emittable
  | (Anyone | Role _), Error fault -> Error (Invalid_payload fault)
  | (Anyone | Role _), Ok payload -> (
      match
        Records.Bus_emit_request.to_model
          {
            channel = Bus_registry.name channel;
            payload = Record_reader.fields_of (Bus_registry.json payload);
            scope = Option.map Identifiers.Resource_id.to_string scope;
            client_id;
            correlation_id;
          }
      with
      | Ok model ->
          Ok
            (Yojson.Raw.to_string
               (Record_reader.json_numbers Record_reader.json_number
                  (Models.json model)))
      | Error fault -> Error (Invalid_envelope fault))

type refused = Refused of Records.Frame_refusal.t | Not_a_frame of Fault.t

let refusal (route : route) payload member reason : Records.Frame_refusal.t =
  {
    channel = route.channel;
    member;
    reason;
    payload;
    scope = route.scope;
    correlation_id = route.correlation_id;
  }

let refused route payload member reason =
  Refused (refusal route payload member reason)

let payload_refused route source fault =
  let member, reason =
    match fault with
    | Bus_registry.Invalid_json _ ->
        (Gateway_http.Bus_frame.payload, Enums.Frame_refusal_reason.Malformed)
    | Invalid_payload { member = ""; reason } ->
        (Gateway_http.Bus_frame.payload, reason)
    | Invalid_payload { member; reason } ->
        (Gateway_http.Bus_frame.payload ^ "." ^ member, reason)
  in
  refusal route (Some source) member reason

let normalized = function
  | Ok (Frame { route; source; payload = Error fault; _ }) ->
      Error (Refused (payload_refused route source fault))
  | Ok frame -> Ok frame
  | Error (Invalid_frame { route; payload; fault; _ }) -> (
      let fault = Refusals.fault_of fault in
      match route with
      | None -> Error (Not_a_frame fault)
      | Some route -> Error (refused route payload fault.member fault.reason))
  | Error (Unknown_channel { route; payload; _ }) ->
      Error
        (refused route (Some payload) Gateway_http.Bus_frame.channel Malformed)

let refusal_message = function
  | Not_a_frame fault ->
      "the stream carried what is not a frame: " ^ Refusals.said fault
  | Refused refusal ->
      "a frame on " ^ refusal.channel ^ " is not that channel's: "
      ^ Refusals.said { member = refusal.member; reason = refusal.reason }
