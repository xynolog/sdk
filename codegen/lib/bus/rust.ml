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

(* Each channel's attributes, each of its record: where it sits relative to
   the hub, emitted toward it (the channels with an effect: the requests and
   the commands), never on the wire, or delivered from it (every other);
   whether the record keeps it, its shape; whether emitting it changes the
   knowledge base, its effect; how it is delivered; and who may emit it
   through the gateway, as Protocol's May_emit decides. *)
let attributes (bus : Registry.t) =
  let copy =
    R.List
      ( [ "derive" ],
        List.map
          (fun d -> R.Word [ d ])
          [ "Debug"; "Clone"; "Copy"; "PartialEq"; "Eq" ] )
  in
  let enum name doc variants =
    R.Enum
      {
        doc = [ doc ];
        attrs = [ copy ];
        vis = Pub;
        name;
        generics = [];
        variants = List.map (fun (v, d) -> R.variant ~doc:[ d ] v) variants;
      }
  in
  let direction (c : Registry.channel) =
    match (c.effect_, c.in_process) with
    | Some _, _ -> "Outbound"
    | None, true -> "InProcess"
    | None, false -> "Inbound"
  in
  let delivery : Registry.delivery -> string = function
    | Positioned -> "Positioned"
    | Correlated -> "Correlated"
    | Passing -> "Passing"
  in
  let option f = function
    | Some v -> R.Call (R.p "Some", [ f v ])
    | None -> R.p "None"
  in
  let may_emit = function
    | May_emit.Anyone -> R.p "MayEmit::Anyone"
    | May_emit.Role role -> R.Call (R.p "MayEmit::Role", [ R.Str role ])
    | May_emit.Nobody -> R.p "MayEmit::Nobody"
  in
  [
    enum "ChannelDirection" "Where a channel sits relative to the hub."
      [
        ("Outbound", "Emitted toward it: an operation's request, or a command.");
        ("Inbound", "Delivered from it: a reply, or an event of an audience.");
        ("InProcess", "Never on the wire.");
      ];
    R.Blank;
    enum "ChannelDelivery"
      "What a subscriber is promised about a frame on a channel when its \
       stream drops (protocol/contract/TRANSPORT-CONTRACT.md § Delivery)."
      [
        ( "Positioned",
          "A recorded event on its resource's scope: what a subscriber missed \
           is sent again." );
        ( "Correlated",
          "The reply to a request, routed to the client that asked, and sent \
           again while it is retained." );
        ("Passing", "Every other frame. Nothing replays it.");
      ];
    R.Blank;
    R.Enum
      {
        doc =
          [
            "Who may emit a channel through the gateway's `POST /bus/emit` \
             (protocol/contract/RBAC.md § Who may emit a channel).";
          ];
        attrs = [ copy ];
        vis = Pub;
        name = "MayEmit";
        generics = [];
        variants =
          [
            R.variant ~doc:[ "Any principal." ] "Anyone";
            R.variant
              ~doc:[ "A principal whose token carries this role." ]
              ~body:(R.Tuple_fields [ R.static_str ]) "Role";
            R.variant
              ~doc:
                [
                  "No principal: the channel never leaves a process, or the \
                   gateway publishes it itself.";
                ]
              "Nobody";
          ];
      };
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
                             R.Bool
                               (match c.shape with
                               | Stored_event _ -> true
                               | Schema _ | Envelope _ | Void | Empty -> false)
                           );
                           ( "direction",
                             R.p ("ChannelDirection::" ^ direction c) );
                           ( "writes",
                             option
                               (fun effect_ ->
                                 R.Bool (effect_ = Registry.Writes))
                               c.effect_ );
                           ( "delivery",
                             option
                               (fun d -> R.p ("ChannelDelivery::" ^ delivery d))
                               c.delivery );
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
                 (strings
                    (List.filter_map
                       (fun (c : Registry.channel) ->
                         match c.shape with
                         | Stored_event _ -> Some c.name
                         | Schema _ | Envelope _ | Void | Empty -> None)
                       bus.channels));
               constant ~doc:[ reg.trace.meaning ] "TRACE_FIELD" R.str_ty
                 (R.Str reg.trace.field);
               constant ~doc:[ User_stamp.about ] "USER_FIELD" R.str_ty
                 (R.Str bus.user_field);
             ]
            @ attributes bus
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
