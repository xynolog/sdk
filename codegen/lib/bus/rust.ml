(* The bus as the Rust SDK reads it: the operations and what their replies
   state (rust/sdk/src/bus.rs), and the channels (rust/sdk/src/channels.rs):
   which a client hears globally, which a resource's scope carries and which
   carry the events of the record, the trace's field, a type per channel
   naming its payload's, each operation's request tied to its replies, and
   what each channel's payload must be; and every channel's reader of what it
   carries, for the corpus walk. *)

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

let channel_items (c : Registry.channel) =
  let marker = marker c.name in
  let payload, _ = carried c in
  let delivered =
    if c.audience = Some Registry.Scoped then "Scoped" else "Unscoped"
  in
  [
    R.Unit_struct
      { attrs = []; doc = [ "`" ^ c.name ^ "`" ]; vis = Pub; name = marker };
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
            R.I_const
              {
                doc = [];
                vis = Private;
                name = "STAMPS";
                ty = static_strs;
                value = Some (strings c.stamps);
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

(* A fact that is one of a few words, as the Rust enum of them: [variant]
   gives each word's variant and what the variant says. *)
type 'word words = {
  type_ : string;
  about : string;
  words : 'word list;
  variant : 'word -> string * string;
}

let words_enum w =
  enum ~doc:w.about w.type_
    (List.map
       (fun word ->
         let name, doc = w.variant word in
         R.variant ~doc:[ doc ] name)
       w.words)

let word w value = R.p (w.type_ ^ "::" ^ fst (w.variant value))

let stream =
  {
    type_ = "RecordStream";
    about = "What the stream of the record that an event is in is of.";
    words = [ Reg.Resource; Vocabulary; Principal; Conversation ];
    variant =
      (function
      | Reg.Resource -> ("Resource", "One resource: its own stream.")
      | Vocabulary -> ("Vocabulary", "The knowledge base's vocabulary.")
      | Principal -> ("Principal", "One principal: its own stream.")
      | Conversation -> ("Conversation", "One conversation: its own stream."));
  }

let kind =
  {
    type_ = "ChannelKind";
    about = "What a channel that crosses the wire outside any operation is for.";
    words = [ Registry.Command; Event ];
    variant =
      (function
      | Registry.Command ->
          ("Command", "A directive to the one handler that owns it. No reply.")
      | Event -> ("Event", "A fact, announced after it happened. No reply."));
  }

let audience =
  {
    type_ = "ChannelAudience";
    about =
      "Who receives a channel that crosses the wire outside any operation.";
    words = [ Registry.Everyone; Scoped; Declared ];
    variant =
      (function
      | Registry.Everyone -> ("Everyone", "Every full client.")
      | Scoped -> ("Scoped", "The clients that hold its resource's scope.")
      | Declared ->
          ( "Declared",
            "Only a client that names it: a worker, a service or the gateway."
          ));
  }

let effect_ =
  {
    type_ = "ChannelEffect";
    about = "What emitting a channel does to the knowledge base.";
    words = [ Registry.Writes; Reads ];
    variant =
      (function
      | Registry.Writes -> ("Writes", "It changes it.")
      | Reads -> ("Reads", "It only asks it something."));
  }

let delivery =
  {
    type_ = "ChannelDelivery";
    about =
      "What a subscriber is promised about a frame on a channel when its \
       stream drops (protocol/contract/TRANSPORT-CONTRACT.md § Delivery).";
    words = [ Registry.Positioned; Correlated; Passing ];
    variant =
      (function
      | Registry.Positioned ->
          ( "Positioned",
            "A recorded event on its resource's scope: what a subscriber \
             missed is sent again." )
      | Correlated ->
          ( "Correlated",
            "The reply to a request, routed to the client that asked, and sent \
             again while it is retained." )
      | Passing -> ("Passing", "Every other frame. Nothing replays it."));
  }

let may_emit_enum =
  enum
    ~doc:
      "Who may emit a channel through the gateway's `POST /bus/emit` \
       (protocol/contract/RBAC.md § Who may emit a channel)."
    "MayEmit"
    [
      R.variant ~doc:[ "Any principal." ] "Anyone";
      R.variant
        ~doc:[ "A principal whose token carries this role." ]
        ~body:(R.Tuple_fields [ R.static_str ]) "Role";
      R.variant
        ~doc:
          [
            "No principal: the channel never leaves a process, or the gateway \
             publishes it itself.";
          ]
        "Nobody";
    ]

let may_emit = function
  | May_emit.Anyone -> R.p "MayEmit::Anyone"
  | May_emit.Role role -> R.Call (R.p "MayEmit::Role", [ R.Str role ])
  | May_emit.Nobody -> R.p "MayEmit::Nobody"

let shape_enum =
  let field = R.field ~vis:Private in
  enum
    ~doc:
      "What a channel's payload is. A component is a schema of Protocol's, \
       whose type `crate::types` has under the same name."
    "ChannelShape"
    [
      R.variant ~doc:[ "A component." ]
        ~body:(R.Fields [ field "component" R.static_str ])
        "Schema";
      R.variant
        ~doc:[ "An object whose `response` is a component (`Response`)." ]
        ~body:(R.Fields [ field "component" R.static_str ])
        "Envelope";
      R.variant
        ~doc:[ "A stored event: the channel carries an event of the record." ]
        ~body:
          (R.Fields
             [
               field
                 ~doc:[ "The component of the event's own payload." ]
                 "payload" R.static_str;
               field
                 ~doc:
                   [
                     "Whether it is delivered with the annotation it changed, \
                      as it then stands.";
                   ]
                 "enriched" (R.named "bool");
               field "stream" (R.named stream.type_);
             ])
        "StoredEvent";
      R.variant ~doc:[ "Nothing." ] "Void";
      R.variant ~doc:[ "An empty object." ] "Empty";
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

  let shape : Registry.shape -> R.expr =
    let of_ variant fields =
      R.Struct ([ "ChannelShape"; variant ], fields, None)
    in
    function
    | Schema { component } -> of_ "Schema" [ ("component", R.Str component) ]
    | Envelope { component } ->
        of_ "Envelope" [ ("component", R.Str component) ]
    | Stored_event { payload; enriched; stream = of_what } ->
        of_ "StoredEvent"
          [
            ("payload", R.Str payload);
            ("enriched", R.Bool enriched);
            ("stream", word stream of_what);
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
       (* The headings and remarks that divide the registry's channels where
            they are listed one to a line under them. No Rust file lists them
            so. *)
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

let facts_struct =
  let maybe type_ = R.named ~args:[ type_ ] "Option" in
  R.Struct_def
    {
      doc =
        [
          "The facts of a channel: what Protocol's bus registry states of it, \
           how it is delivered, and the stamps its payload declares.";
        ];
      attrs = [ copy ];
      vis = Pub;
      name = "ChannelFacts";
      generics = [];
      body =
        R.Fields
          [
            R.field ~doc:[ "What its payload is." ] "shape"
              (R.named "ChannelShape");
            R.field
              ~doc:
                [
                  "The component the gateway validates a payload emitted on it \
                   against; absent where it validates none.";
                ]
              "validate" (maybe R.static_str);
            R.field
              ~doc:
                [
                  "Absent on an operation's channel, and on one that never \
                   crosses the wire.";
                ]
              "kind"
              (maybe (R.named kind.type_));
            R.field
              ~doc:
                [
                  "Absent on an operation's channel, and on one that never \
                   crosses the wire.";
                ]
              "audience"
              (maybe (R.named audience.type_));
            R.field
              ~doc:[ "Absent on every channel but a request and a command." ]
              "effect"
              (maybe (R.named effect_.type_));
            R.field
              ~doc:[ "Whether it never crosses the wire." ]
              "in_process" (R.named "bool");
            R.field
              ~doc:
                [
                  "Who may emit it through the gateway, as the registry's \
                   `mayEmit` decides.";
                ]
              "may_emit" (R.named "MayEmit");
            R.field
              ~doc:
                [
                  "Whether what is emitted on it may say what it was done \
                   with, in its `instrument`.";
                ]
              "instrument" (R.named "bool");
            R.field
              ~doc:[ "Absent exactly when the channel never crosses the wire." ]
              "delivery"
              (maybe (R.named delivery.type_));
            R.field
              ~doc:
                [
                  "The stamps a gateway puts on a payload (`_userId`, \
                   `_roles`) that its payload's schema declares. Any other is \
                   the bus's, not the payload's, and is left out of what a \
                   reader is given.";
                ]
              "stamps" static_strs;
          ];
    }

let facts (bus : Registry.t) =
  [
    shape_enum;
    R.Blank;
    words_enum stream;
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
    facts_struct;
    R.Blank;
    constant
      ~doc:[ "Each channel's facts, by its name, in the registry's order." ]
      "CHANNEL_FACTS"
      (R.Ref (None, R.Slice (R.Tuple_of [ R.str_ty; R.named "ChannelFacts" ])))
      (R.Ref_of (R.Array (List.map Facts.row bus.channels)));
  ]

(* Each channel's attributes, each of its record: where it sits relative to
   the hub, emitted toward it (the channels with an effect: the requests and
   the commands), never on the wire, or delivered from it (every other);
   whether the record keeps it, its shape; whether emitting it changes the
   knowledge base, its effect; how it is delivered; and who may emit it
   through the gateway, as Protocol's May_emit decides. *)
let attributes (bus : Registry.t) =
  let direction (c : Registry.channel) =
    match (c.effect_, c.in_process) with
    | Some _, _ -> "Outbound"
    | None, true -> "InProcess"
    | None, false -> "Inbound"
  in
  [
    enum ~doc:"Where a channel sits relative to the hub." "ChannelDirection"
      [
        R.variant
          ~doc:[ "Emitted toward it: an operation's request, or a command." ]
          "Outbound";
        R.variant
          ~doc:[ "Delivered from it: a reply, or an event of an audience." ]
          "Inbound";
        R.variant ~doc:[ "Never on the wire." ] "InProcess";
      ];
    R.Blank;
    R.Struct_def
      {
        doc = [ "A channel's attributes." ];
        attrs = [ copy ];
        vis = Pub;
        name = "ChannelAttributes";
        generics = [];
        body =
          R.Fields
            [
              R.field
                ~doc:[ "The event log keeps it: it is an event of the record." ]
                "recorded" (R.named "bool");
              R.field "direction" (R.named "ChannelDirection");
              R.field
                ~doc:
                  [
                    "Whether emitting it changes the knowledge base, or only \
                     asks it something; absent on a channel nobody emits.";
                  ]
                "writes"
                (R.named ~args:[ R.named "bool" ] "Option");
              R.field
                ~doc:
                  [ "Absent exactly when the channel never crosses the wire." ]
                "delivery"
                (R.named ~args:[ R.named "ChannelDelivery" ] "Option");
              R.field
                ~doc:
                  [
                    "Who may emit it through the gateway, as the registry's \
                     `mayEmit` decides.";
                  ]
                "may_emit" (R.named "MayEmit");
            ];
      };
    R.Blank;
    constant
      ~doc:[ "Each channel's attributes, by its name." ]
      "CHANNEL_ATTRIBUTES"
      (R.Ref
         (None, R.Slice (R.Tuple_of [ R.str_ty; R.named "ChannelAttributes" ])))
      (R.Ref_of
         (R.Array
            (List.map
               (fun (c : Registry.channel) ->
                 R.Tuple
                   [
                     R.Str c.name;
                     R.Struct
                       ( [ "ChannelAttributes" ],
                         [
                           ( "recorded",
                             R.Bool (Option.is_some (Registry.recorded_event c))
                           );
                           ( "direction",
                             R.p ("ChannelDirection::" ^ direction c) );
                           ( "writes",
                             option
                               (fun effect_ ->
                                 R.Bool (effect_ = Registry.Writes))
                               c.effect_ );
                           ("delivery", option (word delivery) c.delivery);
                           ("may_emit", may_emit c.may_emit);
                         ],
                         None );
                   ])
               bus.channels)));
    R.Blank;
    constant
      ~doc:
        [
          "Each channel, by its name, and the component schema the gateway \
           validates a payload emitted on it against: none where it validates \
           none.";
        ]
      "CHANNEL_SCHEMAS"
      (R.Ref
         ( None,
           R.Slice
             (R.Tuple_of [ R.str_ty; R.named ~args:[ R.str_ty ] "Option" ]) ))
      (R.Ref_of
         (R.Array
            (List.map
               (fun (c : Registry.channel) ->
                 R.Tuple [ R.Str c.name; option (fun s -> R.Str s) c.validate ])
               (Registry.in_schemas_order bus))));
  ]

let channels (bus : Registry.t) =
  let reg = bus.registry in
  let bridged =
    List.concat_map
      (fun (o : Reg.operations_item) -> [ o.result; o.failure ])
      reg.operations
    @ reg.audience.everyone
  in
  let markers =
    List.map
      (fun (c : Registry.channel) -> (marker c.name, c.name))
      bus.channels
  in
  let refusals =
    List.filter_map
      (fun ch ->
        if List.mem ch bridged then
          Some
            {
              Decode.file = Registry.file;
              pointer = "/audience/scoped";
              message =
                ch
                ^ " is delivered both globally and per scope: a client would \
                   be given it twice";
            }
        else None)
      reg.audience.scoped
    @ List.filter_map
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
                 "BRIDGED_CHANNELS" str_slice (strings bridged);
               constant
                 ~doc:
                   [
                     "The channels a resource's scope carries: what holding a \
                      resource adds to a client's stream.";
                   ]
                 "RESOURCE_SCOPED_CHANNELS" str_slice
                 (strings reg.audience.scoped);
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
                 (strings (List.map fst (Registry.recorded bus)));
               constant ~doc:[ reg.trace.meaning ] "TRACE_FIELD" R.str_ty
                 (R.Str reg.trace.field);
               constant ~doc:[ User_stamp.about ] "USER_FIELD" R.str_ty
                 (R.Str bus.user_field);
             ]
            @ facts bus @ [ R.Blank ] @ attributes bus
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
                R.Fn
                  (R.fn_
                     ~doc:
                       [
                         "The stamps each channel's payload type declares \
                          (`Channel::STAMPS`), by\n\
                          the channel's name.";
                       ]
                     ~vis:Pub_crate "payload_stamps"
                     ~params:[ R.Param ("channel", R.str_ty) ]
                     ~ret:static_strs
                     [
                       R.Tail
                         (R.Match
                            ( R.p "channel",
                              by_name (fun c ->
                                  R.Qualified
                                    ( R.named (marker c.name),
                                      R.named "Channel",
                                      [ "STAMPS" ] )) ));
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
