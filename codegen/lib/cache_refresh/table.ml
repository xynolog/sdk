(* The refresh table (protocol/specs/src/client/refresh.json) as every SDK
   writes it: its queries, what each one's cache holds, and what each trigger
   does to them, held to the registry, the gateway's API, how each trigger is
   delivered and the shape of each channel's events. *)

module T = Tables.Client_refresh
module Shape = Required.Shape

let file = "client/refresh.json"

(* What a query's cache holds, as each language names its type. *)
type value_type = Component of string | List of value_type | Text

type value = {
  component : string;
  members : string list; (* Within the component, outermost first. *)
  type_ : value_type;
}

type query = {
  name : string;
  docs : string;
  per : T.per option;
  persisted : bool;
  value : value;
}

type way = string list (* The names of the members it is within, and its own. *)

type row = {
  when_ : T.when_ option;
  reach : T.reach;
  names : (string * way option) list; (* Each of [named], in its order. *)
  carries : way option;
  refetches : string list;
  writes : string list;
  removes : string list;
}

type kind = Reopened | Unreadable | Channel of { scoped : bool }

type trigger = {
  name : string; (* A channel's, or what befalls the stream. *)
  kind : kind;
  docs : string; (* A split trigger's rows' docs, each behind its split. *)
  rows : row list;
}

type t = { queries : query list; triggers : trigger list }

(* A channel of the registry as the table reads its events. *)
type channel = {
  event : Shape.shape;
  payload : string option;
      (* A recorded event's payload component, which its envelope leaves
         open. *)
  enriched : bool;
  stream : Tables.Bus_registry.kind option;
      (* What the stream a recorded event is in is of. *)
  scoped : bool; (* A resource's scope carries it. *)
  passing : bool; (* Nothing replays a frame of it that a client missed. *)
}

type context = {
  requests : string list; (* The registry's operations' requests. *)
  reads : string list; (* Each GET of the gateway's API: "GET /template". *)
  channels : (string * channel) list;
  shapes : (string * Shape.shape) list;
  components : (string * string * Schema.t) list;
      (* Each component's name, its file and its schema. *)
  ids : Decode.ids; (* Each schema's [$id]: what a reference names. *)
}

(* What a query states, whatever it asks or reads: its name, what it is per,
   whether it is persisted, the schema of its value, and its docs. *)
let query_fields :
    T.queries_item -> string * T.per option * bool * Decode.reference * string =
  function
  | Asks { name; per; persisted; value = { ref }; docs; _ }
  | Reads { name; per; persisted; value = { ref }; docs; _ } ->
      (name, per, Option.is_some persisted, ref, docs)

(* What a row states, whatever it is on: a channel's frames, or the stream. *)
let trigger_of : T.refresh_item -> [ `On of string | `Stream of T.stream_stream ]
    = function
  | On { on; _ } -> `On on
  | Stream { stream; _ } -> `Stream stream

let trigger_name (r : T.refresh_item) =
  match trigger_of r with
  | `On on -> on
  | `Stream stream -> T.stream_stream_value stream

let when_of : T.refresh_item -> T.when_ option = function
  | On { when_; _ } -> when_
  | Stream _ -> None

let reach_of : T.refresh_item -> T.reach option = function
  | On { reach; _ } | Stream { reach; _ } -> reach

let names_of : T.refresh_item -> T.names option = function
  | On { names; _ } -> names
  | Stream _ -> None

(* What a row can say its event names, in the table's order: each by the
   table's word for it, with the component its way ends at and the way, where
   the row states one. Every writer writes what is here, so a name the table
   gains does not compile until it is: warning 9, of a record pattern that
   leaves a member out, is an error here. *)
let[@ocaml.warning "@9"] ways_of names =
  let { T.resource; annotation; conversation; run } =
    Option.value names
      ~default:
        {
          T.resource = None;
          annotation = None;
          conversation = None;
          run = None;
        }
  in
  [
    ("resource", "ResourceId", resource);
    ("annotation", "AnnotationId", annotation);
    ("conversation", "ConversationId", conversation);
    ("run", "RunId", run);
  ]

let named = List.map (fun (word, ends, _) -> (word, ends)) (ways_of None)

let carries_of : T.refresh_item -> string option = function
  | On { carries; _ } -> carries
  | Stream _ -> None

let refetches_of : T.refresh_item -> string list option = function
  | On { refetches; _ } | Stream { refetches; _ } -> refetches

let writes_of : T.refresh_item -> string list option = function
  | On { writes; _ } -> writes
  | Stream _ -> None

let removes_of : T.refresh_item -> string list option = function
  | On { removes; _ } -> removes
  | Stream _ -> None

let docs_of : T.refresh_item -> string = function
  | On { docs; _ } | Stream { docs; _ } -> docs

let reopened = T.stream_stream_value Reopened
let unreadable = T.stream_stream_value Unreadable

(* The gateway writes it itself, on the stream whose subscription it is
   about: it cannot be missed, though nothing replays it. *)
let resume_gap = "bus:resume-gap"
let all p text = String.for_all p text
let letter = function 'a' .. 'z' | 'A' .. 'Z' -> true | _ -> false

let query_name name =
  name <> ""
  && (match name.[0] with 'a' .. 'z' -> true | _ -> false)
  && all letter name

let way_part part =
  part <> ""
  && (match part.[0] with 'a' .. 'z' | 'A' .. 'Z' | '_' -> true | _ -> false)
  && all (function '0' .. '9' | '_' -> true | c -> letter c) part

(* A fragment naming members one within another: "/properties/a/properties/b"
   is [a; b]. *)
let members_of fragment =
  let rec go = function
    | [] -> Some []
    | "properties" :: name :: rest
      when name <> ""
           && all (function '0' .. '9' -> true | c -> letter c) name ->
        Option.map (fun names -> name :: names) (go rest)
    | _ -> None
  in
  match String.split_on_char '/' fragment with
  | [ "" ] -> Some []
  | "" :: parts -> go parts
  | _ -> None

(* What each of [shape]'s parts states its member [name] as: its own, and
   each its allOf's parts state. *)
let rec stated shapes (shape : Shape.shape) name =
  match shape with
  | Ref ref_ -> (
      match List.assoc_opt ref_ shapes with
      | Some shape -> stated shapes shape name
      | None -> [])
  | Shape body ->
      Option.to_list (List.assoc_opt name body.members)
      @ List.concat_map (fun part -> stated shapes part name) body.all_of

(* [shape]'s member [name], as [Normalize] merges an allOf: what its parts
   state it as, all of them when they state it differently. *)
let member_of shapes shape name =
  match List.sort_uniq compare (stated shapes shape name) with
  | [] -> None
  | [ member ] -> Some member
  | members -> Some (Shape.Shape { Shape.empty with all_of = members })

let derive context (table : T.t) =
  let refusals = ref [] in
  let refuse pointer message =
    refusals := { Decode.file; pointer; message } :: !refusals
  in
  let component_at (reference : Decode.reference) =
    let target, fragment = Decode.resolve context.ids reference in
    if fragment <> "" then None
    else
      List.find_map
        (fun (name, file, schema) ->
          if file = target then Some (name, schema) else None)
        context.components
  in
  let type_of : Schema.t -> value_type option =
    Schema.cata
      ~boolean:(fun _ -> None)
      ~schema:(function
        | { ref_ = Some reference; _ } ->
            Option.map
              (fun (name, _) -> Component name)
              (component_at reference)
        | { type_ = Some [ Array ]; items = Some item; _ } ->
            Option.map (fun t -> List t) item
        | { type_ = Some [ String ]; _ } -> Some Text
        | _ -> None)
  in
  let value ~persisted (reference : Decode.reference) =
    let refuse message =
      refuse reference.pointer
        (Printf.sprintf "names %s, %s" reference.target message)
    in
    let file, fragment = Decode.resolve context.ids reference in
    match
      List.find_opt
        (fun (_, component, _) -> component = file)
        context.components
    with
    | None ->
        refuse "which is no component";
        None
    | Some (component, _, schema) -> (
        match members_of fragment with
        | None ->
            refuse
              "which is neither a component nor a member within one, named \
               member by member (#/properties/...)";
            None
        | Some [] ->
            Some { component; members = []; type_ = Component component }
        | Some members ->
            let rec walk holder (schema : Schema.t) = function
              | [] -> None
              | member :: rest -> (
                  let body =
                    match schema with
                    | Schema body -> Some body
                    | Boolean_schema _ -> None
                  in
                  let properties =
                    Option.bind body (fun (body : Schema.schema) ->
                        body.properties)
                  in
                  match Option.bind properties (List.assoc_opt member) with
                  | None ->
                      refuse
                        (Printf.sprintf "and %s has no member %s" holder member);
                      None
                  | Some inner -> (
                      let required =
                        Option.bind body (fun (body : Schema.schema) ->
                            body.required)
                      in
                      if persisted && required <> Some [ member ] then
                        refuse
                          (Printf.sprintf
                             "and %s requires %s: a persisted query's value is \
                              a member only where it is all its holder \
                              requires"
                             holder
                             (match required with
                             | None | Some [] -> "nothing"
                             | Some names -> String.concat ", " names));
                      match rest with
                      | [] -> (
                          match type_of inner with
                          | Some t -> Some t
                          | None ->
                              refuse
                                "which is of no type the writers write: a \
                                 component, a list of one, or text";
                              None)
                      | _ ->
                          let holder, schema =
                            match inner with
                            | Schema { ref_ = Some r; _ } -> (
                                match component_at r with
                                | Some (name, schema) -> (name, schema)
                                | None -> (holder ^ "." ^ member, inner))
                            | _ -> (holder ^ "." ^ member, inner)
                          in
                          walk holder schema rest))
            in
            Option.map
              (fun type_ -> { component; members; type_ })
              (walk component schema members))
  in
  let seen = Hashtbl.create 16 in
  let queries =
    List.filter_map
      (fun (i, (q : T.queries_item)) ->
        let at = Printf.sprintf "/queries/%d" i in
        let name, per, persisted, reference, docs = query_fields q in
        if not (query_name name) then
          refuse (at ^ "/name")
            (Printf.sprintf
               "is %s, which is not a query's name: a lower-case letter, then \
                letters"
               (Text.quoted name));
        (match Hashtbl.find_opt seen name with
        | Some j ->
            refuse (at ^ "/name")
              (Printf.sprintf "is %s, which /queries/%d states already" name j)
        | None -> Hashtbl.replace seen name i);
        (match q with
        | Asks { asks = request; _ } ->
            if not (List.mem request context.requests) then
              refuse (at ^ "/asks")
                (Printf.sprintf "is %s, which is no operation of the registry"
                   (Text.quoted request))
        | Reads { reads = route; _ } ->
            if not (List.mem route context.reads) then
              refuse (at ^ "/reads")
                (Printf.sprintf "is %s, which is no GET of the gateway's API"
                   (Text.quoted route)));
        (match per with
        | Some (Filters | Resource_filters) when persisted ->
            refuse (at ^ "/persisted")
              "is true of a query per filters, which is not kept"
        | Some ((Conversation | Conversation_run) as per) when persisted ->
            refuse (at ^ "/persisted")
              (Printf.sprintf "is true of a query per %s, which is not kept"
                 (T.per_value per))
        | Some
            ( Resource | Annotation | Filters | Resource_filters | Conversation
            | Conversation_run )
        | None ->
            ());
        Option.map
          (fun value -> { name; docs; per; persisted; value })
          (value ~persisted reference))
      (List.mapi (fun i q -> (i, q)) table.queries)
  in
  let is_query name = Hashtbl.mem seen name in
  (* The component the way [text] ends at, in an event of [channel]. *)
  let way ~at ~on (channel : channel) text ~ends =
    let parts = String.split_on_char '.' text in
    if not (List.for_all way_part parts) then (
      refuse at
        (Printf.sprintf
           "is %s, which is no way to a member: the names of the members it is \
            within and its own, joined by dots"
           (Text.quoted text));
      None)
    else
      let rec walk shape passed = function
        | [] -> Some shape
        | name :: rest -> (
            let member =
              match (passed, channel.payload) with
              | [], Some payload when name = "payload" ->
                  Some (Shape.Ref payload)
              | _ -> member_of context.shapes shape name
            in
            match member with
            | Some member -> walk member (passed @ [ name ]) rest
            | None ->
                refuse at
                  (Printf.sprintf "is %s, and %s has no member %s" text
                     (match passed with
                     | [] -> on ^ "'s event"
                     | _ -> String.concat "." passed)
                     name);
                None)
      in
      Option.map
        (fun (shape : Shape.shape) ->
          match shape with
          | Ref name when name = ends -> parts
          | _ ->
              refuse at
                (Printf.sprintf "is %s, which ends at %s, not at %s" text
                   (match shape with
                   | Ref name -> name
                   | Shape _ -> "no component")
                   ends);
              parts)
        (walk channel.event [] parts)
  in
  let stated = Hashtbl.create 32 in
  let rows =
    List.filter_map
      (fun (i, (r : T.refresh_item)) ->
        let at = Printf.sprintf "/refresh/%d" i in
        let name = trigger_name r in
        let channel =
          match r with
          | On { on; _ } -> List.assoc_opt on context.channels
          | Stream _ -> None
        in
        (* A row that states no reach reaches its subject, as Node's
           generators read it; the table's own comment does not say. *)
        let reach : T.reach =
          match reach_of r with Some reach -> reach | None -> Subject
        in
        let kind =
          match (r, channel) with
          | Stream { stream = Reopened; _ }, _ -> Some Reopened
          | Stream { stream = Unreadable; _ }, _ -> Some Unreadable
          | On _, Some c -> Some (Channel { scoped = c.scoped })
          | On { on; _ }, None ->
              refuse (at ^ "/on")
                (Printf.sprintf "is %s, which is no channel of the registry"
                   (Text.quoted on));
              None
        in
        let no_event = match r with Stream _ -> true | On _ -> false in
        if no_event && reach <> Held then
          refuse at
            (Printf.sprintf
               "is of the stream %s, which is no event: it names no subject \
                and reaches what is held"
               name);
        (match when_of r with
        | Some _
          when not
                 (Option.fold ~none:false
                    ~some:(fun (c : channel) -> c.enriched)
                    channel) ->
            refuse (at ^ "/when")
              (Printf.sprintf
                 "splits %s, which the registry does not say is enriched" name)
        | _ -> ());
        Option.iter
          (fun (names : T.names) ->
            if reach = Held then
              refuse (at ^ "/names")
                "names a subject, on a row that reaches what is held";
            (match (names.resource, channel) with
            | ( Some _,
                Some
                  { stream = Some (Vocabulary | Principal | Conversation); _ } )
              ->
                refuse (at ^ "/names/resource")
                  (Printf.sprintf
                     "names a resource, and the registry says %s is in no \
                      resource's stream"
                     name)
            | _ -> ());
            (match (names.conversation, channel) with
            | ( Some _,
                Some { stream = Some (Resource | Vocabulary | Principal); _ } )
              ->
                refuse
                  (at ^ "/names/conversation")
                  (Printf.sprintf
                     "names a conversation, and the registry says %s is in no \
                      conversation's stream"
                     name)
            | _ -> ());
            if Option.is_some names.run && Option.is_none names.conversation
            then
              refuse (at ^ "/names/run")
                "names a run, and not the conversation it is of")
          (names_of r);
        let names =
          List.map
            (fun (word, ends, text) ->
              ( word,
                Option.bind text (fun text ->
                    Option.bind channel (fun c ->
                        way ~at:(at ^ "/names/" ^ word) ~on:name c text ~ends))
              ))
            (ways_of (names_of r))
        in
        let carries =
          Option.bind (carries_of r) (fun text ->
              Option.bind channel (fun c ->
                  way ~at:(at ^ "/carries") ~on:name c text ~ends:"Annotation"))
        in
        let list = Option.value ~default:[] in
        if Option.is_some (carries_of r) <> Option.is_some (writes_of r) then
          refuse at
            "writes what its event carries, so it states both writes and \
             carries, or neither";
        (match when_of r with
        | Some Enriched when Option.is_none (carries_of r) ->
            refuse (at ^ "/when")
              "is enriched, so it carries the value that makes it so"
        | Some Unenriched when Option.is_some (carries_of r) ->
            refuse (at ^ "/when") "is unenriched, so it carries nothing"
        | _ -> ());
        let key = (trigger_of r, when_of r) in
        (match Hashtbl.find_opt stated key with
        | Some j ->
            refuse at
              (Printf.sprintf
                 "is on %s%s again, which /refresh/%d states already" name
                 (match when_of r with
                 | Some Enriched -> " (enriched)"
                 | Some Unenriched -> " (unenriched)"
                 | None -> "")
                 j)
        | None -> Hashtbl.replace stated key i);
        let acted = Hashtbl.create 8 in
        List.iter
          (fun (act, queries) ->
            List.iteri
              (fun j query ->
                let at = Printf.sprintf "%s/%s/%d" at act j in
                if not (is_query query) then
                  refuse at (Printf.sprintf "is %s, which is no query" query)
                else if Hashtbl.mem acted query then
                  refuse at
                    (Printf.sprintf "is %s, which the row acts on already" query)
                else Hashtbl.replace acted query ())
              (list queries))
          [
            ("refetches", refetches_of r);
            ("writes", writes_of r);
            ("removes", removes_of r);
          ];
        if refetches_of r = None && writes_of r = None && removes_of r = None
        then
          refuse at
            "does nothing: it refetches, writes or removes a query at least";
        Option.map
          (fun kind ->
            ( i,
              r,
              kind,
              {
                when_ = when_of r;
                reach;
                names;
                carries;
                refetches = list (refetches_of r);
                writes = list (writes_of r);
                removes = list (removes_of r);
              } ))
          kind)
      (List.mapi (fun i r -> (i, r)) table.refresh)
  in
  let row_of trigger =
    List.find_opt
      (fun (_, (r : T.refresh_item), _, _) -> trigger_of r = trigger)
      rows
  in
  List.iter
    (fun stream ->
      if Option.is_none (row_of (`Stream stream)) then
        refuse "/refresh"
          ("has no row for the stream " ^ T.stream_stream_value stream))
    T.stream_stream_all;
  (* What a row may do follows from how its trigger is delivered
     (protocol/contract/TRANSPORT-CONTRACT.md § Delivery): a passing frame is
     lost while the stream is down, so a row it triggers only refetches, and
     reopened refetches the same, which repairs the miss. *)
  List.iter
    (fun (i, (r : T.refresh_item), _, row) ->
      match r with
      | On { on; _ } when on <> resume_gap -> (
          match List.assoc_opt on context.channels with
          | Some c when c.passing ->
              let at = Printf.sprintf "/refresh/%d" i in
              List.iter
                (fun (act, queries) ->
                  if queries <> [] then
                    refuse
                      (at ^ "/" ^ act)
                      (Printf.sprintf
                         "%s %s, and %s's frames are passing: one lost must \
                          leave the cache right"
                         act
                         (String.concat ", " queries)
                         on))
                [ ("writes", row.writes); ("removes", row.removes) ];
              Option.iter
                (fun (_, _, _, repairing) ->
                  match
                    List.filter
                      (fun q -> not (List.mem q repairing.refetches))
                      row.refetches
                  with
                  | [] -> ()
                  | unrepaired ->
                      let named = String.concat ", " unrepaired in
                      refuse (at ^ "/refetches")
                        (Printf.sprintf
                           "refetches %s, which nothing replays to a client \
                            whose stream was down: reopened must refetch %s \
                            too"
                           named named))
                (row_of (`Stream T.Reopened))
          | _ -> ())
      | _ -> ())
    rows;
  let triggers =
    List.filter_map
      (fun (i, (r : T.refresh_item), kind, _) ->
        match row_of (trigger_of r) with
        | Some (first, _, _, _) when first = i ->
            let mine =
              List.filter
                (fun (_, (s : T.refresh_item), _, _) ->
                  trigger_of s = trigger_of r)
                rows
            in
            let splits =
              List.sort_uniq compare
                (List.map
                   (fun (_, (s : T.refresh_item), _, _) -> when_of s)
                   mine)
            in
            if
              splits <> [ None ]
              && splits <> [ Some T.Enriched; Some Unenriched ]
            then
              refuse
                (Printf.sprintf "/refresh/%d" i)
                (Printf.sprintf
                   "splits %s, so it has a row for each of enriched and \
                    unenriched and no other"
                   (trigger_name r));
            let docs =
              match mine with
              | [ (_, (s : T.refresh_item), _, _) ] -> docs_of s
              | _ ->
                  String.concat " "
                    (List.map
                       (fun (_, (s : T.refresh_item), _, _) ->
                         (match when_of s with
                           | Some Enriched -> "enriched: "
                           | Some Unenriched -> "unenriched: "
                           | None -> "")
                         ^ docs_of s)
                       mine)
            in
            Some
              {
                name = trigger_name r;
                kind;
                docs;
                rows = List.map (fun (_, _, _, row) -> row) mine;
              }
        | _ -> None)
      rows
  in
  match List.rev !refusals with
  | [] -> Ok { queries; triggers }
  | refusals -> Error refusals
