(* The bus as the Rust SDK reads it: the operations and what their replies
   state (rust/sdk/src/bus.rs), and the channels (rust/sdk/src/channels.rs):
   which a client hears globally, which a resource's scope carries and which
   carry the events of the record, the trace's field, the facts of each
   channel, a type per channel naming its payload's, each operation's request
   tied to its replies, and what each channel's payload must be; and every
   channel's reader of what it carries, for the corpus walk. *)

module R = Rust_syntax
module Reg = Tables.Bus_registry

let operations_path = "rust/sdk/src/generated/operations.rs"
let channels_path = "rust/sdk/src/generated/channels.rs"
let readers_path = "rust/sdk/src/generated/channel_readers.rs"
let header = Banner.lines ~from_:"protocol/specs/src/bus/registry.json"
let strings names = R.Ref_of (R.Array (List.map (fun n -> R.Str n) names))
let str_slice = R.Ref (None, R.Slice R.str_ty)
let static_strs = R.Ref (Some "'static", R.Slice R.static_str)

(* A channel's marker type, which names it in channels.rs. *)
let marker channel = Text.pascal channel

let constant ?(doc = []) name ty value =
  R.Const { doc; attrs = []; vis = Pub; name; ty; value }

let operations (bus : Registry.t) =
  let reg = bus.registry in
  {
    Output.path = operations_path;
    text =
      R.text ~header:(header __FILE__)
        [
          constant "OPERATIONS"
            (R.Ref (None, R.Slice (R.named "Operation")))
            (R.Ref_of
               (R.Array
                  (List.map
                     (fun (o : Reg.operations_item) ->
                       R.Struct
                         ( [ "Operation" ],
                           [
                             ("request", R.Str o.request);
                             ("result", R.Str o.result);
                             ("failure", R.Str o.failure);
                           ],
                           None ))
                     reg.operations)));
          constant
            ~doc:
              [
                "What an operation's reply states beside its `response`, by \
                 the request's channel: each a\n\
                 property of the request, which the reply states again. An \
                 operation that is not here states\n\
                 nothing beside it.";
              ]
            "REPLY_NAMES"
            (R.Ref (None, R.Slice (R.Tuple_of [ R.str_ty; str_slice ])))
            (R.Ref_of
               (R.Array
                  (List.filter_map
                     (fun (request, names) ->
                       if names = [] then None
                       else Some (R.Tuple [ R.Str request; strings names ]))
                     bus.reply_names)));
          constant
            ~doc:
              [
                "What an operation's failure states again from its request \
                 beside the error, by the request's\n\
                 channel: each a member the request requires, which \
                 `Bus::answer` takes from the request,\n\
                 or from the payload of a request it refused. An operation \
                 that is not here states nothing\n\
                 beside it.";
              ]
            "FAILURE_NAMES"
            (R.Ref (None, R.Slice (R.Tuple_of [ R.str_ty; str_slice ])))
            (R.Ref_of
               (R.Array
                  (List.filter_map
                     (fun (request, names) ->
                       if names = [] then None
                       else Some (R.Tuple [ R.Str request; strings names ]))
                     bus.failure_names)));
          constant
            ~doc:
              [
                "The operations that report the limits of the engines a \
                 service holds a client for.";
              ]
            "LIMITS_OPERATIONS" str_slice
            (strings
               (List.map
                  (fun (o : Reg.operations_item) -> o.request)
                  (fst bus.limits :: snd bus.limits)));
        ];
  }

(* A channel's type, its payload's type, and what its payload must be, by
   the channel's shape. *)
let reference name =
  R.Struct
    ( [ "Shape" ],
      [ ("reference", R.call "Some" [ R.Str name ]) ],
      Some (R.p "NONE") )

let object_kind = R.call "Some" [ R.Ref_of (R.Array [ R.p "Kind::Object" ]) ]

let carried (c : Registry.channel) =
  let component name = R.Named ([ "crate"; "types"; name ], []) in
  match Registry.carried c.shape with
  | Component name -> (component name, reference name)
  | Response schema ->
      ( R.Named ([ "Response" ], [ component schema ]),
        R.Struct
          ( [ "Shape" ],
            [
              ("kinds", object_kind);
              ("required", strings [ "response" ]);
              ( "members",
                R.Ref_of
                  (R.Array [ R.Tuple [ R.Str "response"; reference schema ] ])
              );
            ],
            Some (R.p "NONE") ) )
  | Nothing ->
      ( R.named "Empty",
        R.Struct ([ "Shape" ], [ ("kinds", object_kind) ], Some (R.p "NONE")) )

(* What the registry says of the channel itself, under its name: each [Doc] of
   its docs, a blank line before each. *)
let about_channel (c : Registry.channel) =
  List.concat_map
    (fun (block : Reg.lead_item) ->
      match block with
      | Doc { doc } ->
          "" :: Text.paragraphs ~lead:"/// " ~width:100 (Registry.prose doc)
      | String | Section _ | Comment _ -> [])
    (c.docs.lead @ c.schema_docs.lead)

let channel_items (c : Registry.channel) =
  let marker = marker c.name in
  let payload, _ = carried c in
  let delivered = if Registry.resource_scoped c then "Scoped" else "Unscoped" in
  [
    R.Unit_struct
      {
        attrs = [];
        doc = [ String.concat "\n" (("`" ^ c.name ^ "`") :: about_channel c) ];
        vis = Pub;
        name = marker;
      };
    R.Impl
      {
        generics = [];
        trait_ = Some (R.named "Channel");
        for_ = R.named marker;
        items =
          [
            R.I_const
              {
                doc = [];
                vis = Private;
                name = "NAME";
                ty = R.static_str;
                value = Some (R.Str c.name);
              };
            R.I_type ("Payload", payload);
          ];
      };
    R.Impl
      {
        generics = [];
        trait_ = Some (R.named delivered);
        for_ = R.named marker;
        items = [];
      };
  ]
  @
  match c.shape with
  | Stored_event { payload; _ } ->
      [
        R.Impl
          {
            generics = [];
            trait_ = Some (R.named "Recorded");
            for_ = R.named marker;
            items =
              [
                R.I_type ("Event", R.Named ([ "crate"; "types"; payload ], []));
                R.I_fn
                  (R.fn_ "event"
                     ~params:
                       [
                         R.Param
                           ( "stored",
                             R.Ref (None, R.Assoc [ "Self"; "Payload" ]) );
                       ]
                     ~ret:
                       (R.named "Result"
                          ~args:
                            [
                              R.Assoc [ "Self"; "Event" ];
                              R.named "serde_json::Error";
                            ])
                     [
                       R.Tail
                         (R.call "own"
                            [
                              R.p "Self::NAME";
                              R.Ref_of (R.Field (R.p "stored", "type"));
                              R.Ref_of (R.Field (R.p "stored", "id"));
                              R.Ref_of (R.Field (R.p "stored", "payload"));
                            ]);
                     ]);
              ];
          };
      ]
  | Schema _ | Envelope _ | Void | Empty -> []

let no_channel =
  R.Macro ("panic", [ R.Str "{other} is no channel of the registry" ])

(* What Rust says of each channel: every fact of its record. *)

let copy =
  R.List
    ( [ "derive" ],
      List.map
        (fun d -> R.Word [ d ])
        [ "Debug"; "Clone"; "Copy"; "PartialEq"; "Eq" ] )

let enum ~doc name variants =
  R.Enum
    {
      doc = [ doc ];
      attrs = [ copy ];
      vis = Pub;
      name;
      generics = [];
      variants;
    }

let option f = function
  | Some v -> R.Call (R.p "Some", [ f v ])
  | None -> R.p "None"

(* A fact that is one of a few values, as the Rust enum of them. *)
type 'value words = { type_ : string; axis : 'value Fact_words.axis }

let variant { axis; _ } value =
  let { Fact_words.wire; meaning } = axis.in_words value in
  (Text.pascal wire, meaning)

let words_enum w =
  enum ~doc:w.axis.about w.type_
    (List.map
       (fun value ->
         let name, meaning = variant w value in
         R.variant ~doc:[ meaning ] name)
       w.axis.values)

let word w value = R.p (w.type_ ^ "::" ^ fst (variant w value))
let stream_kind = { type_ = "RecordStreamKind"; axis = Fact_words.stream_kind }
let kind = { type_ = "ChannelKind"; axis = Fact_words.kind }
let audience = { type_ = "ChannelAudience"; axis = Fact_words.audience }
let effect_ = { type_ = "ChannelEffect"; axis = Fact_words.effect_ }
let delivery = { type_ = "ChannelDelivery"; axis = Fact_words.delivery }

let may_emit_enum =
  let open Fact_words.Emitters in
  enum ~doc:about "MayEmit"
    [
      R.variant ~doc:[ anyone ] "Anyone";
      R.variant ~doc:[ role ] ~body:(R.Tuple_fields [ R.static_str ]) "Role";
      R.variant ~doc:[ nobody ] "Nobody";
    ]

let shape_enum =
  let field = R.field ~vis:Private in
  let open Fact_words.Shape in
  enum
    ~doc:(about ^ " `crate::types` has its type under the same name.")
    "ChannelShape"
    [
      R.variant ~doc:[ schema ]
        ~body:(R.Fields [ field "component" R.static_str ])
        "Schema";
      R.variant
        ~doc:[ envelope ^ " Its type is `Response`." ]
        ~body:(R.Fields [ field "component" R.static_str ])
        "Envelope";
      R.variant ~doc:[ stored_event ]
        ~body:
          (R.Fields
             [
               field
                 ~doc:[ Fact_words.Stored_event.payload ]
                 "payload" R.static_str;
               field
                 ~doc:[ Fact_words.Stored_event.enriched ]
                 "enriched" (R.named "bool");
               field
                 ~doc:[ Fact_words.Stored_event.stream ]
                 "stream" (R.named "RecordStream");
             ])
        "StoredEvent";
      R.variant ~doc:[ void ] "Void";
      R.variant ~doc:[ empty ] "Empty";
    ]

(* The writer's half of the census that codegen/test/groups.ml holds the
   record to Protocol's registry by. Each pattern here names every field of
   what it reads, with no [_] for the rest, and warnings 8, 9 and 27 are
   errors, whatever the build's profile: a field or a shape the record gains
   fails this file's build until Rust prints it, or until it is bound to [_]
   with why Rust does not. [ChannelFacts] names the same fields, and the Rust
   compiler refuses a value of it that lacks one or has another. *)
module Facts = struct
  [@@@ocaml.warning "@8@9@27"]

  let may_emit : May_emit.t -> R.expr = function
    | Anyone -> R.p "MayEmit::Anyone"
    | Role role -> R.Call (R.p "MayEmit::Role", [ R.Str role ])
    | Nobody -> R.p "MayEmit::Nobody"

  let shape : Registry.shape -> R.expr =
    let of_ variant fields =
      R.Struct ([ "ChannelShape"; variant ], fields, None)
    in
    function
    | Schema { component } -> of_ "Schema" [ ("component", R.Str component) ]
    | Envelope { component } ->
        of_ "Envelope" [ ("component", R.Str component) ]
    | Stored_event { payload; enriched; stream = { kind; named_by } } ->
        of_ "StoredEvent"
          [
            ("payload", R.Str payload);
            ("enriched", R.Bool enriched);
            ( "stream",
              R.Struct
                ( [ "RecordStream" ],
                  [
                    ("kind", word stream_kind kind);
                    ("named_by", option (fun member -> R.Str member) named_by);
                  ],
                  None ) );
          ]
    | Void -> R.p "ChannelShape::Void"
    | Empty -> R.p "ChannelShape::Empty"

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
       (* A [Doc] of either is on the channel's type (about_channel). The
            sections, the comments, the gaps and the trailing notes are of a
            listing of the channels one to a line, and no Rust file has one. *)
       } :
        Registry.channel) =
    R.Tuple
      [
        R.Str name;
        R.Struct
          ( [ "ChannelFacts" ],
            [
              ("shape", shape carries);
              ("validate", option (fun schema -> R.Str schema) validate);
              ("kind", option (word kind) is);
              ("audience", option (word audience) hears);
              ("effect", option (word effect_) does);
              ("in_process", R.Bool in_process);
              ("may_emit", may_emit emitter);
              ("instrument", R.Bool instrument);
              ("delivery", option (word delivery) delivered);
              ("stamps", strings stamps);
            ],
            None );
      ]
end

let maybe type_ = R.named ~args:[ type_ ] "Option"

let record_struct ~doc name fields =
  R.Struct_def
    {
      doc = [ doc ];
      attrs = [ copy ];
      vis = Pub;
      name;
      generics = [];
      body =
        R.Fields
          (List.map
             (fun (name, type_, doc) -> R.field ~doc:[ doc ] name type_)
             fields);
    }

let stream_struct =
  let open Fact_words.Stream in
  record_struct ~doc:about "RecordStream"
    [
      ("kind", R.named stream_kind.type_, kind);
      ("named_by", maybe R.static_str, named_by);
    ]

let facts_struct registry =
  let module W = Fact_words.Channel in
  record_struct ~doc:W.about "ChannelFacts"
    [
      ("shape", R.named "ChannelShape", W.shape);
      ("validate", maybe R.static_str, W.validate);
      ("kind", maybe (R.named kind.type_), W.kind);
      ("audience", maybe (R.named audience.type_), W.audience);
      ("effect", maybe (R.named effect_.type_), W.effect_);
      ("in_process", R.named "bool", W.in_process);
      ("may_emit", R.named "MayEmit", W.may_emit);
      ("instrument", R.named "bool", W.instrument registry);
      ("delivery", maybe (R.named delivery.type_), W.delivery);
      ( "stamps",
        static_strs,
        W.stamps registry ^ " It is left out of what a reader is given." );
    ]

let facts (bus : Registry.t) =
  [
    shape_enum;
    R.Blank;
    stream_struct;
    R.Blank;
    words_enum stream_kind;
    R.Blank;
    words_enum kind;
    R.Blank;
    words_enum audience;
    R.Blank;
    words_enum effect_;
    R.Blank;
    words_enum delivery;
    R.Blank;
    may_emit_enum;
    R.Blank;
    facts_struct bus.registry;
    R.Blank;
    constant
      ~doc:[ "Each channel's facts, by its name, in the registry's order." ]
      "CHANNEL_FACTS"
      (R.Ref (None, R.Slice (R.Tuple_of [ R.str_ty; R.named "ChannelFacts" ])))
      (R.Ref_of (R.Array (List.map Facts.row bus.channels)));
  ]

(* The names of the channels whose record [holds], in the table's order. *)
let named (bus : Registry.t) holds =
  strings
    (List.filter_map
       (fun (c : Registry.channel) -> if holds c then Some c.name else None)
       bus.channels)

let channels (bus : Registry.t) =
  let reg = bus.registry in
  let markers =
    List.map
      (fun (c : Registry.channel) -> (marker c.name, c.name))
      bus.channels
  in
  let refusals =
    List.filter_map
      (fun (marker, ch) ->
        match
          List.find_opt (fun (m, other) -> m = marker && other <> ch) markers
        with
        | Some (_, other) ->
            Some
              {
                Decode.file = Registry.file;
                pointer = "/channels";
                message =
                  Printf.sprintf "%s and %s would both be the Rust type %s" ch
                    other marker;
              }
        | None -> None)
      markers
  in
  if refusals <> [] then Error refusals
  else
    let by_name f =
      List.map (fun (c : Registry.channel) -> (R.Str c.name, f c)) bus.channels
      @ [ (R.p "other", no_channel) ]
    in
    Ok
      {
        Output.path = channels_path;
        text =
          R.text ~header:(header __FILE__)
            ([
               constant
                 ~doc:
                   [
                     "The channels a full client hears globally, which it \
                      gives its transport: every operation's result and \
                      failure, and the events sent to every client.";
                   ]
                 "BRIDGED_CHANNELS" str_slice
                 (named bus Registry.bridged);
               constant
                 ~doc:
                   [
                     "The channels a resource's scope carries: what holding a \
                      resource adds to a client's stream.";
                   ]
                 "RESOURCE_SCOPED_CHANNELS" str_slice
                 (named bus Registry.resource_scoped);
               constant
                 ~doc:
                   [
                     "The channels of the events of the record, each named for \
                      the event it carries: every event the event log\n\
                      holds. A follower of the record receives each of them \
                      (protocol/contract/TRANSPORT-CONTRACT.md § What repairs\n\
                      a passing frame).";
                   ]
                 "PERSISTED_EVENT_TYPES" str_slice
                 (named bus Registry.persisted);
               constant ~doc:[ reg.trace.meaning ] "TRACE_FIELD" R.str_ty
                 (R.Str reg.trace.field);
               constant ~doc:[ User_stamp.about ] "USER_FIELD" R.str_ty
                 (R.Str bus.user_field);
             ]
            @ facts bus
            @ List.concat_map channel_items bus.channels
            @ List.map
                (fun (o : Reg.operations_item) ->
                  R.Impl
                    {
                      generics = [];
                      trait_ = Some (R.named "Request");
                      for_ = R.named (marker o.request);
                      items =
                        [
                          R.I_type ("Result", R.named (marker o.result));
                          R.I_type ("Failure", R.named (marker o.failure));
                        ];
                    })
                reg.operations
            @ [
                R.Fn
                  (R.fn_
                     ~doc:
                       [
                         "What a payload on each channel must be, by the \
                          channel's name, as\n\
                          `crate::required` holds a payload to it.";
                       ]
                     ~vis:Pub_crate "payload_shape"
                     ~params:[ R.Param ("channel", R.str_ty) ]
                     ~ret:
                       (R.Ref (Some "'static", R.named "crate::required::Shape"))
                     [
                       R.Use "crate::required::{Kind, NONE, Shape}";
                       R.Tail
                         (R.Match
                            ( R.p "channel",
                              by_name (fun c ->
                                  let _, shape = carried c in
                                  R.Ref_of shape) ));
                     ]);
              ]);
      }

(* Every channel's reader of what it carries, by the channel's name, in the
   registry's order, which the corpus walk
   (rust/sdk/src/channels/corpus_payloads.rs) includes and declares the
   readers of: a channel of the record reads the event a `record` step
   states, as its event's own payload, and every other a frame's payload, as
   its type. *)
let readers (bus : Registry.t) =
  {
    Output.path = readers_path;
    text =
      R.text ~header:(header __FILE__)
        [
          R.Const
            {
              doc =
                [
                  "Every channel's reader of what it carries, by the channel's \
                   name.";
                ];
              attrs = [];
              vis = Private;
              name = "READERS";
              ty =
                R.Ref (None, R.Slice (R.Tuple_of [ R.str_ty; R.named "Reader" ]));
              value =
                R.Ref_of
                  (R.Array
                     (List.map
                        (fun (c : Registry.channel) ->
                          R.Tuple
                            [
                              R.Str c.name;
                              (let variant, reader =
                                 match c.shape with
                                 | Stored_event _ -> ("Event", "event")
                                 | Schema _ | Envelope _ | Void | Empty ->
                                     ("Frame", "frame")
                               in
                               R.Call
                                 ( R.p ("Reader::" ^ variant),
                                   [
                                     R.Instance
                                       ( [ reader ],
                                         [
                                           R.named
                                             ("crate::channels::"
                                            ^ marker c.name);
                                         ] );
                                   ] ));
                            ])
                        bus.channels));
            };
        ];
  }

let files bus =
  Result.map
    (fun channels -> [ operations bus; channels; readers bus ])
    (channels bus)
