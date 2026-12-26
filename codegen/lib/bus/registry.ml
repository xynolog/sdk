(* The bus registry as every language's bus files read it: one record of each
   channel, every fact the registry states of it with the two the generator
   derives of it, held to the bus's rules, which its decoder's types cannot
   state. Every refusal names the registry's entry; see
   protocol/contract/EVENT-BUS.md for the rules. *)

module R = Tables.Bus_registry

let file = "bus/registry.json"

(* What a subscriber is promised about a frame on a channel when its stream
   drops (protocol/contract/TRANSPORT-CONTRACT.md § Delivery). *)
type delivery = Positioned | Correlated | Passing

(* What a channel carries, as each language names its type. *)
type carried = Component of string | Response of string | Nothing

(* A channel's place on the registry's axes, each absent where the registry
   gives the channel none: an operation's channels have no kind and no
   audience, and an in-process channel neither. Only a request or a command
   has an effect, as they ask the knowledge base to act: a reply and an event
   report what has already happened, and an in-process channel never reaches
   the gateway. *)
type kind = Command | Event
type audience = Everyone | Scoped | Declared
type effect_ = Writes | Reads

(* What the registry states of a stored event of the record: the component
   schema of its payload, whether it is carried enriched, and the stream it is
   recorded in: what the stream is of, and the member of the event that says
   which one, where the record has more than one of the kind. *)
type stored_event = { payload : string; enriched : bool; stream : R.stream }

(* What a channel's payload is: a component schema, a [{ response }] whose
   response is one, a stored event of the record, or nothing a schema states,
   void or empty. *)
type shape =
  | Schema of { component : string }
  | Envelope of { component : string }
  | Stored_event of stored_event
  | Void
  | Empty

(* Every fact the registry states of one channel, with the two the generator
   derives of it: how it is delivered, and the stamps its payload declares. *)
type channel = {
  name : string;
  shape : shape;
  validate : string option;
      (* The component schema the gateway validates a payload emitted on it
         against: none where it validates none. *)
  kind : kind option;
  audience : audience option;
  effect_ : effect_ option;
  in_process : bool;
  may_emit : May_emit.t;
      (* Who may emit it through the gateway's /bus/emit, as Protocol's
         May_emit derives it of mayEmit, the operations' replies and the
         in-process channels. *)
  instrument : bool;
      (* Whether its emitter may say what they did it with, in the member
         the registry's instrument.field names. *)
  delivery : delivery option; (* Absent on a channel that never crosses. *)
  stamps : string list;
      (* The stamps the schema of what it carries declares: its properties
         whose names begin with "_". *)
  docs : R.docs;
  schema_docs : R.docs;
}

type t = {
  registry : R.t;
  channels : channel list;  (** In channelOrder.eventMap's order. *)
  channel : string -> channel;
  reply_names : (string * string list) list;
      (* Each operation's request, with what its result states beside its
         response, in the order the result's schema requires them. *)
  failure_names : (string * string list) list;
      (* Each operation's request, with what its failure states again from it
         beside the error, in the order the failure's schema requires them. *)
  limits : R.operations_item * R.operations_item list;
      (* The operations named <flow>:limits-requested, which all ask and
         answer the same. *)
  user_field : string;  (** {!User_stamp.field}. *)
}

(* Prose as the registry states it, in no language's shape: paragraphs, each
   a text or a list of items, every text one line of words that a writer lays
   out for its own language. *)
let paragraph : R.event_name_item -> Text.paragraph = function
  | String words -> Words words
  | Object { items } -> Items items

let prose = List.map paragraph

(* What the registry says of the channel itself, for what names the channel in
   a language: each [Doc] of its docs. The sections, the comments, the gaps and
   the trailing notes are of a listing of the channels one to a line. *)
let about (c : channel) =
  List.filter_map
    (fun (block : R.lead_item) ->
      match block with
      | Doc { doc } -> Some (prose doc)
      | String | Section _ | Comment _ -> None)
    (c.docs.lead @ c.schema_docs.lead)

(* The stored form of an event of the record, which carries it. *)
let stored_event_component ~enriched =
  if enriched then "EnrichedResourceEvent" else "StoredEventResponse"

let carried : shape -> carried = function
  | Schema { component } -> Component component
  | Envelope { component } -> Response component
  | Stored_event { enriched; _ } -> Component (stored_event_component ~enriched)
  | Void | Empty -> Nothing

let indexed list = List.mapi (fun i x -> (i, x)) list
let components = "components/schemas/"

(* A component schema, by the name the registry gives it. *)
let component (spec : Spec.t) name =
  List.assoc_opt (components ^ name ^ ".json") spec.schemas

exception Problem of string

let problem fmt = Printf.ksprintf (fun message -> raise (Problem message)) fmt

let named component name =
  match component name with
  | Some schema -> schema
  | None -> problem "names the schema %s, which Protocol does not have" name

(* The name of the component schema a payload's schema refers to. *)
let referred ids (reference : Decode.reference) =
  match Decode.names ids reference with
  | Some (file, "") when Filename.dirname file ^ "/" = components ->
      Filename.remove_extension (Filename.basename file)
  | _ ->
      problem "a payload schema refers to %S, which names no component schema"
        reference.target

(* The stamps [schema], the component [of_] or a schema within it, declares:
   the properties of what it merges to ([Normalize]), and a union's, on which
   its members must agree: a stamp is kept or dropped before a frame is read,
   so before it is known which member the frame is. A schema that refers to a
   component is read as that component. *)
let stamps ~ids component ~of_ (schema : Schema.t) =
  let rec stamped ~of_ (schema : Schema.t) =
    match schema with
    | Boolean_schema _ -> []
    | Schema { ref_ = Some reference; _ } ->
        let name = referred ids reference in
        stamped ~of_:name (named component name)
    | Schema _ -> (
        match
          Normalize.normalize ids
            ~find:(fun r -> Ok (named component (referred ids r)))
            schema
        with
        | Error message -> problem "%s: %s" of_ message
        | Ok s ->
            let union members =
              match
                List.map
                  (fun member ->
                    List.sort_uniq String.compare (stamped ~of_ member))
                  (Option.value members ~default:[])
              with
              | [] -> []
              | first :: rest when List.for_all (( = ) first) rest -> first
              | each ->
                  problem
                    "%s: its members do not declare the same stamps (%s), and \
                     a stamp is kept or dropped before it is known which \
                     member a frame is"
                    of_
                    (String.concat "; "
                       (List.map
                          (fun one -> "[" ^ String.concat ", " one ^ "]")
                          each))
            in
            List.filter
              (fun name -> String.starts_with ~prefix:"_" name)
              (List.map fst (Option.value s.properties ~default:[]))
            @ union s.one_of @ union s.any_of)
  in
  stamped ~of_ schema

let required (schema : Schema.t) =
  match schema with
  | Boolean_schema _ -> []
  | Schema s -> Option.value s.required ~default:[]

let properties (schema : Schema.t) =
  match schema with
  | Boolean_schema _ -> []
  | Schema s -> List.map fst (Option.value s.properties ~default:[])

let composition (schema : Schema.t) =
  match schema with
  | Boolean_schema _ -> None
  | Schema s ->
      List.find_map
        (fun (keyword, present) -> if present then Some keyword else None)
        [
          ("$ref", Option.is_some s.ref_);
          ("allOf", Option.is_some s.all_of);
          ("anyOf", Option.is_some s.any_of);
          ("oneOf", Option.is_some s.one_of);
        ]

(* What an operation's result states beside its response: the properties its
   schema requires, which must be properties of the request, since whoever
   answers takes each from it. *)
let reply_names component channel (o : R.operations_item) =
  let names =
    match (channel o.result).shape with
    | Schema { component = name } ->
        let schema = named component name in
        (match composition schema with
        | Some keyword ->
            problem
              "%s carries %s, which is composed with %s: what it requires is \
               not read from its own required"
              o.result name keyword
        | None -> ());
        List.filter (fun name -> name <> "response") (required schema)
    | Envelope _ | Empty | Void -> []
    | Stored_event _ ->
        problem
          "%s is the reply to %s and is a stored event, which states no \
           response to name anything beside"
          o.result o.request
  in
  (if names <> [] then
     let stated =
       match (channel o.request).shape with
       | Schema { component = schema } -> properties (named component schema)
       | Envelope _ | Stored_event _ | Void | Empty -> []
     in
     match List.find_opt (fun name -> not (List.mem name stated)) names with
     | Some unstated ->
         problem "%s names %S beside its response, which %s does not state"
           o.result unstated o.request
     | None -> ());
  names

(* What an operation's failure states again from its request beside the error:
   what its schema requires beyond CommandError's. The schema is CommandError,
   or all of CommandError and one object of its own, and each name it requires
   is one its request requires, since whoever answers a request takes each
   from it, a request refused in place of one among them (EVENT-BUS.md § the
   handler's side). *)
let failure_names ~ids component channel (o : R.operations_item) =
  let command_error = "CommandError" in
  let names =
    match (channel o.failure).shape with
    | Schema { component } when component = command_error -> []
    | Schema { component = name } -> (
        match named component name with
        | Schema.Schema
            { all_of = Some [ Schema.Schema { ref_ = Some error; _ }; own ]; _ }
          when referred ids error = command_error -> (
            match composition own with
            | Some keyword ->
                problem
                  "%s carries %s, whose own members are composed with %s: what \
                   it requires is not read from its own required"
                  o.failure name keyword
            | None -> required own)
        | _ ->
            problem
              "%s carries %s, which is neither %s nor all of %s and one object \
               of its own"
              o.failure name command_error command_error)
    | Envelope _ | Empty | Void | Stored_event _ ->
        problem "%s is the failure of %s and carries no %s" o.failure o.request
          command_error
  in
  (if names <> [] then
     let requires =
       match (channel o.request).shape with
       | Schema { component = schema } -> required (named component schema)
       | Envelope _ | Stored_event _ | Void | Empty -> []
     in
     match List.find_opt (fun name -> not (List.mem name requires)) names with
     | Some unrequired ->
         problem "%s names %S beside its error, which %s does not require"
           o.failure unrequired o.request
     | None -> ());
  names

(* What every shape of channel states alike. *)
let name : R.channels_item -> string = function
  | Schema { channel; _ }
  | Envelope { channel; _ }
  | Stored_event { channel; _ }
  | Void { channel; _ }
  | Empty { channel; _ } ->
      channel

let validate : R.channels_item -> string option = function
  | Schema { validate; _ }
  | Envelope { validate; _ }
  | Stored_event { validate; _ }
  | Void { validate; _ }
  | Empty { validate; _ } ->
      validate

let docs : R.channels_item -> R.docs * R.docs = function
  | Schema { docs; schema_docs; _ }
  | Envelope { docs; schema_docs; _ }
  | Stored_event { docs; schema_docs; _ }
  | Void { docs; schema_docs; _ }
  | Empty { docs; schema_docs; _ } ->
      (docs, schema_docs)

let shape : R.channels_item -> shape = function
  | Schema { schema; _ } -> Schema { component = schema }
  | Envelope { schema; _ } -> Envelope { component = schema }
  | Stored_event { payload; enriched; stream; _ } ->
      Stored_event { payload; enriched = Option.is_some enriched; stream }
  | Void _ -> Void
  | Empty _ -> Empty

(* The place a channel holds on one axis of the registry, of [values], each a
   place and the channels that hold it: none where it holds none. Protocol's
   reader gives a channel one place on an axis at most. *)
let place values ch =
  List.find_map
    (fun (value, list) -> if List.mem ch list then Some value else None)
    values

(* Each channel's record, in channelOrder.eventMap's order: [stamps name]
   gives the stamps of the component schema [name]. Delivery is derived
   here, not stated by the registry: an operation's replies are correlated,
   its request passes; a recorded event on a resource's scope is positioned;
   every other channel that crosses passes, and one that never crosses has
   none. *)
let records ~stamps (reg : R.t) =
  let by_name = Hashtbl.create 256 in
  List.iter (fun c -> Hashtbl.replace by_name (name c) c) reg.channels;
  let requests =
    List.map (fun (o : R.operations_item) -> o.request) reg.operations
  and replies =
    List.concat_map
      (fun (o : R.operations_item) -> [ o.result; o.failure ])
      reg.operations
  in
  List.map
    (fun (i, name) ->
      let c = Hashtbl.find by_name name in
      let shape = shape c
      and audience =
        place
          [
            (Everyone, reg.audience.everyone);
            (Scoped, reg.audience.scoped);
            (Declared, reg.audience.declared);
          ]
          name
      and docs, schema_docs = docs c in
      {
        name;
        shape;
        validate = validate c;
        kind =
          place [ (Command, reg.kind.command); (Event, reg.kind.event) ] name;
        audience;
        effect_ =
          place
            [ (Writes, reg.effect_.writes); (Reads, reg.effect_.reads) ]
            name;
        in_process = List.mem name reg.in_process.channels;
        may_emit = May_emit.of_channel reg name;
        instrument = List.mem name reg.instrument.takes;
        delivery =
          (if List.mem name replies then Some Correlated
           else if List.mem name requests then Some Passing
           else
             match (audience, shape) with
             | Some Scoped, Stored_event _ -> Some Positioned
             | Some (Everyone | Scoped | Declared), _ -> Some Passing
             | None, _ -> None);
        stamps =
          (match carried shape with
          | Component component -> stamps ~at:i component
          | Response _ | Nothing -> []);
        docs;
        schema_docs;
      })
    (indexed reg.channel_order.event_map)

(* [component name] is the component schema the registry names [name]. *)
let derive ~ids ~component ~user_field (reg : R.t) =
  let problems = ref [] in
  let refuse pointer message =
    problems := { Decode.file; pointer; message } :: !problems
  in
  let attempt pointer f default =
    match f () with
    | value -> value
    | exception Problem message ->
        refuse pointer message;
        default
  in
  match
    List.filter_map
      (fun (i, c) ->
        if List.mem (name c) reg.channel_order.event_map then None
        else
          Some
            {
              Decode.file;
              pointer = Printf.sprintf "/channels/%d" i;
              message =
                Printf.sprintf
                  "channel %S has no place in channelOrder.eventMap, whose \
                   order every SDK lists the channels in"
                  (name c);
            })
      (indexed reg.channels)
  with
  | _ :: _ as unplaced -> Error unplaced
  | [] -> (
      let channels =
        records reg ~stamps:(fun ~at of_ ->
            attempt
              (Printf.sprintf "/channelOrder/eventMap/%d" at)
              (fun () ->
                List.sort_uniq String.compare
                  (stamps ~ids component ~of_ (named component of_)))
              [])
      in
      let channel =
        let by_name = Hashtbl.create 256 in
        List.iter (fun c -> Hashtbl.replace by_name c.name c) channels;
        Hashtbl.find by_name
      in
      let reply_names =
        List.mapi
          (fun i (o : R.operations_item) ->
            ( o.request,
              attempt
                (Printf.sprintf "/operations/%d" i)
                (fun () -> reply_names component channel o)
                [] ))
          reg.operations
      in
      let failure_names =
        List.mapi
          (fun i (o : R.operations_item) ->
            ( o.request,
              attempt
                (Printf.sprintf "/operations/%d" i)
                (fun () -> failure_names ~ids component channel o)
                [] ))
          reg.operations
      in
      let limits =
        List.filter
          (fun (o : R.operations_item) ->
            String.ends_with ~suffix:":limits-requested" o.request)
          reg.operations
      in
      let shape (o : R.operations_item) =
        List.map
          (fun ch -> carried (channel ch).shape)
          [ o.request; o.result; o.failure ]
      in
      let limits_problem message =
        [ { Decode.file; pointer = "/operations"; message } ]
      in
      (* An SDK sends every request it has an operation for. *)
      List.iteri
        (fun i (o : R.operations_item) ->
          if (channel o.request).may_emit = Nobody then
            refuse
              (Printf.sprintf "/operations/%d/request" i)
              (Printf.sprintf
                 "is %s, which mayEmit lets nobody emit, so nobody could ask"
                 o.request))
        reg.operations;
      let mismatched =
        match limits with
        | [] -> limits_problem "no operation is named <flow>:limits-requested"
        | first :: rest ->
            if List.for_all (fun o -> shape o = shape first) rest then []
            else
              limits_problem
                ("the limits operations do not all ask and answer the same: "
                ^ String.concat ", "
                    (List.map (fun (o : R.operations_item) -> o.request) limits)
                )
      in
      match (limits, List.rev !problems @ mismatched) with
      | first :: rest, [] ->
          Ok
            {
              registry = reg;
              channels;
              channel;
              reply_names;
              failure_names;
              limits = (first, rest);
              user_field;
            }
      | _, problems -> Error problems)

(* The records in the order channelOrder.schemas lists the channels, for an
   SDK that lists apart what the gateway validates each channel's payload
   against. *)
let in_schemas_order (bus : t) =
  List.map bus.channel bus.registry.channel_order.schemas

(* The stored event [c] carries, where [c] is a channel of the record. *)
let recorded_event (c : channel) =
  match c.shape with
  | Stored_event event -> Some event
  | Schema _ | Envelope _ | Void | Empty -> None

(* The channels of the record, in channelOrder.eventMap's order, each named
   for the event it carries: every event the event log holds. *)
let recorded (bus : t) =
  List.filter_map
    (fun (c : channel) ->
      Option.map (fun event -> (c.name, event)) (recorded_event c))
    bus.channels

(* The sets of channels an SDK names, each by what a channel's record holds:
   [broadcast], what is sent to everyone; [bridged], those a full client hears
   on no scope, which are the broadcasts and every operation's replies;
   [resource_scoped], those a resource's scope carries; [persisted], those of
   the record; [enriched], those of them published with the annotation the
   event changed; and [in_no_resource], those of them whose event is in no
   resource's stream. *)
let broadcast (c : channel) = c.audience = Some Everyone
let bridged (c : channel) = c.delivery = Some Correlated || broadcast c
let resource_scoped (c : channel) = c.audience = Some Scoped
let persisted (c : channel) = Option.is_some (recorded_event c)

let recorded_where holds (c : channel) =
  Option.fold ~none:false ~some:holds (recorded_event c)

let enriched = recorded_where (fun event -> event.enriched)
let in_no_resource = recorded_where (fun event -> event.stream.kind <> Resource)

(* The names of the channels whose record [holds], in the table's order. *)
let names_of (bus : t) holds =
  List.filter_map
    (fun (c : channel) -> if holds c then Some c.name else None)
    bus.channels

(* The registry Protocol's [spec] states, and the stamp its UserId kind
   names. *)
let of_spec (spec : Spec.t) =
  Result.bind (User_stamp.field spec.tables.identifiers_kinds)
    (fun user_field ->
      derive ~ids:spec.ids ~component:(component spec) ~user_field
        spec.tables.bus_registry)
