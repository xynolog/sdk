(* The Python SDK's bus vocabulary, in python/sdk/src/xynolog:

   channels.py    every channel, typed by its payload, the facts of each, and
                  the field a relayed frame's trace rides in
   operations.py  every request, with its two replies

   The payload classes are the OpenAPI schemas', in xynolog/types.py. A
   channel that carries a stored event names the type of the event's own
   payload too, from the entry's payload. *)

module R = Tables.Bus_registry
module P = Python_syntax

let header =
  Banner.python_lines ~from_:"protocol/specs/src/bus/registry.json" __FILE__

let is_lower_or_digit = function 'a' .. 'z' | '0' .. '9' -> true | _ -> false
let is_upper = function 'A' .. 'Z' -> true | _ -> false
let is_alnum c = is_lower_or_digit c || is_upper c

(* [emitRetry] is [EMIT_RETRY]; [mark:delegate-timeout] is
   [MARK_DELEGATE_TIMEOUT]. *)
let constant name =
  let out = Buffer.create (String.length name + 8) in
  String.iteri
    (fun i c ->
      if i > 0 && is_upper c && is_lower_or_digit name.[i - 1] then
        Buffer.add_char out '_';
      if is_alnum c then Buffer.add_char out (Char.uppercase_ascii c)
      else if i = 0 || is_alnum name.[i - 1] then Buffer.add_char out '_')
    name;
  Buffer.contents out

let type_of (carried : Registry.carried) =
  match carried with
  | Component schema -> P.Name schema
  | Response schema -> P.sub "Response" [ P.item (P.Name schema) ]
  | Nothing -> P.Name "Empty"

(* The schemas a channel's type names: for a stored event, the event's own
   payload's too. *)
let names (c : Registry.channel) =
  match (c.shape, Registry.carried c.shape) with
  | Stored_event { payload; _ }, Component event -> [ event; payload ]
  | _, (Component schema | Response schema) -> [ schema ]
  | _, Nothing -> []

let exported names =
  P.assign "__all__"
    ~value:
      (P.List (P.items ~magic:true (List.map (fun n -> P.item (P.Str n)) names)))

let final_tuple of_ =
  P.sub "Final"
    [ P.item (P.sub "tuple" [ P.item (P.Name of_); P.item P.Ellipsis ]) ]

let by_name ~about ~value_type names =
  P.assign ~about
    ~annotation:
      (P.sub "Final"
         [
           P.item
             (P.sub "Mapping"
                [ P.item (P.Name "str"); P.item (P.Name value_type) ]);
         ])
    ~value:
      (P.call "MappingProxyType"
         [
           P.item
             (P.Dict
                (P.items ~magic:true
                   (List.map
                      (fun name ->
                        P.entry (P.Str name) (P.Name (constant name)))
                      names)));
         ])

(* What Python says of each channel: every fact of its record. *)

(* Prose laid out as a docstring's: its paragraphs, and its items a line
   each. *)
let docstring paragraphs =
  P.As_is (String.concat "\n" (Text.paragraphs ~lead:"" ~width:96 paragraphs))

(* A fact that is one of a few values, as the Python [Literal] of them. *)
type 'value words = { type_ : string; axis : 'value Fact_words.axis }

let word { axis; _ } value = P.Str (axis.in_words value).Fact_words.wire

let words_alias w =
  P.alias w.type_
    (P.sub "Literal" (List.map (fun v -> P.item (word w v)) w.axis.values))
    ~doc:
      (docstring
         [
           Words w.axis.about;
           Items
             (List.map
                (fun value ->
                  let { Fact_words.wire; meaning } = w.axis.in_words value in
                  "`" ^ wire ^ "`: " ^ meaning)
                w.axis.values);
         ])

let stream_kind = { type_ = "RecordStreamKind"; axis = Fact_words.stream_kind }
let kind = { type_ = "ChannelKind"; axis = Fact_words.kind }
let audience = { type_ = "ChannelAudience"; axis = Fact_words.audience }
let effect_ = { type_ = "ChannelEffect"; axis = Fact_words.effect_ }
let delivery = { type_ = "ChannelDelivery"; axis = Fact_words.delivery }
let maybe type_ = P.Binary (type_, P.Or, P.Name "None")
let str = P.Name "str"
let bool = P.Name "bool"

let row_class ~doc name fields =
  P.frozen_dataclass name ~doc:(P.Wrapped doc)
    (List.map
       (fun (name, type_, doc) ->
         P.assign name ~annotation:type_ ~doc:(P.Wrapped doc))
       fields)

(* A fact whose cases may carry a value: a class for each, and their union. *)
let cases ~about name classes =
  List.map (fun (case, doc, fields) -> row_class ~doc case fields) classes
  @ [
      P.alias name ~doc:(P.Wrapped about)
        (match classes with
        | [] -> invalid_arg (name ^ " has no case")
        | (first, _, _) :: rest ->
            List.fold_left
              (fun union (case, _, _) -> P.Binary (union, P.Or, P.Name case))
              (P.Name first) rest);
    ]

let may_emit_cases =
  let open Fact_words.Emitters in
  cases ~about "MayEmit"
    [
      ("AnyoneMayEmit", anyone, []);
      ("RoleMayEmit", role, [ ("role", str, "The role, as a token names it.") ]);
      ("NobodyMayEmit", nobody, []);
    ]

let shape_cases =
  let open Fact_words.Shape in
  let component = ("component", str, "The component's name.") in
  cases
    ~about:(about ^ " `xynolog.types` has its type under the same name.")
    "ChannelShape"
    [
      ("SchemaShape", schema, [ component ]);
      ( "EnvelopeShape",
        envelope ^ " Its type is `xynolog.model.Response`.",
        [ component ] );
      ( "StoredEventShape",
        stored_event,
        let open Fact_words.Stored_event in
        [
          ("payload", str, payload);
          ("enriched", bool, enriched);
          ("stream", P.Name "RecordStream", stream);
        ] );
      ("VoidShape", void, []);
      ("EmptyShape", empty, []);
    ]

(* The writer's half of the census that codegen/test/groups.ml holds the
   record to Protocol's registry by, as Rust's [Facts] is: each pattern names
   every field of what it reads, and a field or a case the record gains fails
   this file's build until Python prints it, or until it is bound to [_] with
   why Python does not. *)
module Facts = struct
  [@@@ocaml.warning "@8@9@27"]

  let made class_ fields =
    P.call class_ (List.map (fun (name, value) -> P.keyword name value) fields)

  let flag value = P.Name (if value then "True" else "False")
  let option f = function Some value -> f value | None -> P.Name "None"
  let text value = P.Str value

  let may_emit : May_emit.t -> P.expr = function
    | Anyone -> made "AnyoneMayEmit" []
    | Role role -> made "RoleMayEmit" [ ("role", text role) ]
    | Nobody -> made "NobodyMayEmit" []

  let shape : Registry.shape -> P.expr = function
    | Schema { component } ->
        made "SchemaShape" [ ("component", text component) ]
    | Envelope { component } ->
        made "EnvelopeShape" [ ("component", text component) ]
    | Stored_event { payload; enriched; stream = { kind; named_by } } ->
        made "StoredEventShape"
          [
            ("payload", text payload);
            ("enriched", flag enriched);
            ( "stream",
              made "RecordStream"
                [
                  ("kind", word stream_kind kind);
                  ("named_by", option text named_by);
                ] );
          ]
    | Void -> made "VoidShape" []
    | Empty -> made "EmptyShape" []

  (* A channel's name, by which the table gives its facts, and those facts. *)
  let row
      ({
         name;
         shape = carries;
         validate;
         kind = is;
         audience = hears;
         effect_ = does;
         in_process;
         may_emit = emitter;
         instrument;
         delivery = delivered;
         stamps;
         docs = _;
         schema_docs = _;
       (* What either says of the channel itself is on the channel's constant.
            The rest is of a listing of the channels one to a line, and no
            Python file has one. *)
       } :
        Registry.channel) =
    P.entry (P.Str name)
      (made "ChannelFacts"
         [
           ("shape", shape carries);
           ("validate", option text validate);
           ("kind", option (word kind) is);
           ("audience", option (word audience) hears);
           ("effect", option (word effect_) does);
           ("in_process", flag in_process);
           ("may_emit", may_emit emitter);
           ("instrument", flag instrument);
           ("delivery", option (word delivery) delivered);
           ("stamps", P.strings stamps);
         ])
end

let facts_types (registry : R.t) =
  let module W = Fact_words.Channel in
  let one_of w = maybe (P.Name w.type_) in
  [ words_alias stream_kind ]
  @ [
      (let open Fact_words.Stream in
       row_class ~doc:about "RecordStream"
         [
           ("kind", P.Name stream_kind.type_, kind);
           ("named_by", maybe str, named_by);
         ]);
    ]
  @ shape_cases
  @ [
      words_alias kind;
      words_alias audience;
      words_alias effect_;
      words_alias delivery;
    ]
  @ may_emit_cases
  @ [
      row_class ~doc:W.about "ChannelFacts"
        [
          ("shape", P.Name "ChannelShape", W.shape);
          ("validate", maybe str, W.validate);
          ("kind", one_of kind, W.kind);
          ("audience", one_of audience, W.audience);
          ("effect", one_of effect_, W.effect_);
          ("in_process", bool, W.in_process);
          ("may_emit", P.Name "MayEmit", W.may_emit);
          ("instrument", bool, W.instrument registry);
          ("delivery", one_of delivery, W.delivery);
          ( "stamps",
            P.sub "tuple" [ P.item str; P.item P.Ellipsis ],
            W.stamps registry );
        ];
    ]

(* What a type of the facts is declared as, for the module's [__all__]. *)
let type_name : P.stmt -> string = function
  | Class { name; _ } | Alias { name; _ } -> name
  | _ -> invalid_arg "a type of a channel's facts is a class or an alias"

let facts_table (bus : Registry.t) =
  P.assign "CHANNEL_FACTS"
    ~about:
      [ Line "Each channel's facts, by its name, in the registry's order." ]
    ~annotation:
      (P.sub "Final"
         [
           P.item
             (P.sub "Mapping" [ P.item str; P.item (P.Name "ChannelFacts") ]);
         ])
    ~value:
      (P.call "MappingProxyType"
         [
           P.item
             (P.Dict (P.items ~magic:true (List.map Facts.row bus.channels)));
         ])

let channels (bus : Registry.t) =
  let reg = bus.registry in
  let declaration (c : Registry.channel) =
    let type_ = type_of (Registry.carried c.shape) in
    let name = P.item (P.Str c.name) in
    let call =
      match c.shape with
      | Stored_event { payload; _ } ->
          P.Call
            ( P.sub
                (if Registry.resource_scoped c then "ScopedChannel"
                 else "RecordedChannel")
                [ P.item type_; P.item (P.Name payload) ],
              P.items [ name; P.item type_; P.item (P.Name payload) ] )
      | Schema _ | Envelope _ | Void | Empty ->
          P.Call
            (P.sub "Channel" [ P.item type_ ], P.items [ name; P.item type_ ])
    in
    P.assign (constant c.name) ~annotation:(P.Name "Final") ~value:call
      ?doc:
        (match List.concat (Registry.about c) with
        | [] -> None
        | said -> Some (docstring said))
  in
  let all_names =
    List.map (fun (c : Registry.channel) -> c.name) bus.channels
  in
  let listed ~about name holds =
    P.assign ~about name
      ~annotation:(final_tuple "ChannelName")
      ~value:(P.strings ~magic:true (Registry.names_of bus holds))
  in
  P.text
    {
      header;
      doc =
        As_is
          "Every channel of the bus, typed by the payload it carries.\n\n\
           A constant names its channel and holds its payload's type, so a \
           function that\n\
           takes a `Channel[P]` and a `P` is refused another channel's payload \
           by a type\n\
           checker. The payload types are the protocol's own \
           (`xynolog.types`); which\n\
           belongs to which channel is the registry's to say, and is derived \
           here from\n\
           each channel's shape.\n\n\
           A channel a resource's scope carries is a `ScopedChannel[P, E]`, by \
           the\n\
           registry's `audience`: it is read for a resource, and a type \
           checker refuses\n\
           a read of one that names none.\n\n\
           A channel that carries events of the record carries the stored \
           event, and\n\
           names the type `E` of the event's own payload too, by the registry's\n\
           `payload`: a `ScopedChannel[P, E]`, or a `RecordedChannel[P, E]` \
           where\n\
           the event concerns the whole knowledge base. \
           `MARK_ADDED.event(stored)` is\n\
           an `AnnotationAddedPayload`, and a stored event of another type is \
           refused.\n";
      imports =
        [
          [
            P.From ("collections.abc", [ "Mapping" ]);
            P.From ("dataclasses", [ "dataclass" ]);
            P.From ("types", [ "MappingProxyType" ]);
            P.From ("typing", [ "Final"; "Literal"; "final" ]);
          ];
          [
            From
              ( "xynolog.channel",
                [ "AnyChannel"; "Channel"; "RecordedChannel"; "ScopedChannel" ]
              );
            From ("xynolog.model", [ "Empty"; "Response" ]);
            From
              ( "xynolog.types",
                List.sort_uniq String.compare
                  ("ChannelName" :: List.concat_map names bus.channels) );
          ];
        ];
      body =
        [
          exported
            ([
               "BRIDGED_CHANNELS";
               "CHANNELS";
               "CHANNEL_FACTS";
               "CHANNEL_NAMES";
               "CHANNEL_SCHEMAS";
               "PERSISTED_EVENT_TYPES";
               "RESOURCE_SCOPED_CHANNELS";
               "TRACE_FIELD";
               "USER_FIELD";
             ]
            @ List.sort String.compare (List.map type_name (facts_types reg))
            @ List.sort String.compare (List.map constant all_names));
          P.assign "CHANNEL_NAMES"
            ~annotation:(final_tuple "ChannelName")
            ~value:(P.strings ~magic:true all_names);
          P.Adjacent (List.map declaration bus.channels);
          by_name
            ~about:
              [
                Line
                  "Every channel, by its name: for code that is given a name \
                   and not a constant.";
              ]
            ~value_type:"AnyChannel" all_names "CHANNELS";
        ]
        @ facts_types reg
        @ [
            facts_table bus;
            P.assign
              ~about:
                [
                  Line
                    "Each channel, by its name, and the component schema the \
                     gateway validates a payload emitted on it against: None \
                     where it validates none.";
                ]
              ~annotation:
                (P.sub "Final"
                   [
                     P.item
                       (P.sub "Mapping"
                          [
                            P.item (P.Name "ChannelName");
                            P.item
                              (P.Binary (P.Name "str", P.Or, P.Name "None"));
                          ]);
                   ])
              ~value:
                (P.call "MappingProxyType"
                   [
                     P.item
                       (P.Dict
                          (P.items ~magic:true
                             (List.map
                                (fun (c : Registry.channel) ->
                                  P.entry (P.Str c.name)
                                    (match c.validate with
                                    | Some schema -> P.Str schema
                                    | None -> P.Name "None"))
                                (Registry.in_schemas_order bus))));
                   ])
              "CHANNEL_SCHEMAS";
            listed
              ~about:
                (P.verbatim
                   "The channels a client hears with no scope held, unless it \
                    names a narrower list: every\n\
                    operation's result and failure, and the events sent to \
                    every client.")
              "BRIDGED_CHANNELS" Registry.bridged;
            listed
              ~about:
                [
                  Line
                    "The channels a resource's scope carries: what holding a \
                     resource adds to a client's stream.";
                ]
              "RESOURCE_SCOPED_CHANNELS" Registry.resource_scoped;
            listed
              ~about:
                (P.verbatim
                   "The channels of the events of the record, each named for \
                    the event it carries: every event the event log\n\
                    holds. A follower of the record receives each of them \
                    (protocol/contract/TRANSPORT-CONTRACT.md § What repairs\n\
                    a passing frame).")
              "PERSISTED_EVENT_TYPES" Registry.persisted;
            P.assign
              ~about:[ Prose reg.trace.meaning ]
              "TRACE_FIELD" ~annotation:(P.Name "Final")
              ~value:(P.Str reg.trace.field);
            P.assign ~about:[ Prose User_stamp.about ] "USER_FIELD"
              ~annotation:(P.Name "Final") ~value:(P.Str bus.user_field);
          ];
    }

let operations (bus : Registry.t) =
  let reg = bus.registry in
  let first, rest = bus.limits in
  let operation (o : R.operations_item) =
    let channel name = P.Name ("channels." ^ constant name) in
    P.assign (constant o.request) ~annotation:(P.Name "Final")
      ~value:
        (P.call ~magic:true "Operation"
           [
             P.keyword "request" (channel o.request);
             P.keyword "result" (channel o.result);
             P.keyword "failure" (channel o.failure);
             P.keyword "failure_names"
               (P.tuple
                  (List.map
                     (fun name -> P.item (P.Str name))
                     (List.assoc o.request bus.failure_names)));
           ])
  in
  let requests =
    List.map (fun (o : R.operations_item) -> o.request) reg.operations
  in
  P.text
    {
      header;
      doc =
        As_is
          "Every request of the bus, with the two channels it is answered on.\n\n\
           An operation is named for its request channel. Its type says what \
           is sent and\n\
           what a reply carries, so a request is refused another operation's \
           payload, and\n\
           its answer is typed, by a type checker.\n";
      imports =
        [
          [
            P.From ("collections.abc", [ "Mapping" ]);
            P.From ("types", [ "MappingProxyType" ]);
            P.From ("typing", [ "Final" ]);
          ];
          [
            P.From ("xynolog", [ "channels" ]);
            P.From ("xynolog.channel", [ "AnyOperation"; "Operation" ]);
          ];
        ];
      body =
        [
          exported
            ([ "LIMITS_OPERATIONS"; "OPERATIONS" ]
            @ List.sort String.compare (List.map constant requests));
          P.Adjacent (List.map operation reg.operations);
          by_name
            ~about:
              [
                Line
                  "Every operation, by the name of its request channel: for \
                   code that is given a name and not a constant.";
              ]
            ~value_type:"AnyOperation" requests "OPERATIONS";
          P.assign
            ~about:
              (P.verbatim
                 "The operations that report the limits of the models a \
                  service holds credentials for: one per\n\
                  such service, each named `<flow>:limits-requested`. A new \
                  key holder's joins by being registered.")
            "LIMITS_OPERATIONS" ~annotation:(P.Name "Final")
            ~value:
              (P.tuple ~magic:true
                 (List.map
                    (fun (o : R.operations_item) ->
                      P.item (P.Name (constant o.request)))
                    (first :: rest)));
        ];
    }

(* Two channels whose Python constants are one would be one constant. *)
let collisions (bus : Registry.t) =
  let seen = Hashtbl.create 256 in
  List.filter_map
    (fun (c : Registry.channel) ->
      let python = constant c.name in
      match Hashtbl.find_opt seen python with
      | Some other ->
          Some
            {
              Decode.file = Registry.file;
              pointer = "/channels";
              message =
                Printf.sprintf "%S and %S would both be the Python constant %s"
                  other c.name python;
            }
      | None ->
          Hashtbl.replace seen python c.name;
          None)
    bus.channels

let files bus : (Output.file list, Decode.error list) result =
  match collisions bus with
  | _ :: _ as problems -> Error problems
  | [] ->
      let at name text =
        { Output.path = "python/sdk/src/xynolog/" ^ name; text }
      in
      Ok
        [ at "channels.py" (channels bus); at "operations.py" (operations bus) ]
