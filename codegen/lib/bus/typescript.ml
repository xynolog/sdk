(* The TypeScript bus authority, in typescript/core/src:

   bus-protocol.ts        EventMap and TRACE_FIELD
   persisted-events.ts    the persisted-event catalog
   bus-operations.ts      BUS_OPERATIONS, REPLY_NAMES and LIMITS_OPERATIONS
   bridged-channels.ts    the channels a full client hears, the broadcasts
                          among them, and those a resource's scope carries
   bus-classification.ts  CHANNEL_FACTS *)

module R = Tables.Bus_registry
module T = Typescript_syntax

let banner =
  Banner.lines
    ~from_:
      "protocol/specs/src/bus/registry.json (channels, payloads, operations)"
    __FILE__
  @ [
      "Go counterpart: codegen/lib/bus/go.ml → go/bus";
      "";
      "Payload schemas themselves live in the OpenAPI components; the registry";
      "names which one each channel carries, and every payload type here is";
      "derived from that. Add or change a channel THERE.";
    ]

let str text = T.T_str text
let word text = T.Str text
let channel_key channel = T.Quoted channel

(* How a section heads a part of a listing: the event map's between two
   rules of [=], a schema's or an operation's on one rule of [─]. *)
type heading = Banner | Rule

let section heading title : T.comment list =
  match heading with
  | Banner ->
      let rule = T.Line (String.make 72 '=') in
      [ rule; Line_prose [ Words title ]; rule ]
  | Rule ->
      let head = "── " ^ title ^ " " in
      let rule = max 3 (64 - Text.length head) in
      [ Line (head ^ String.concat "" (List.init rule (fun _ -> "─"))) ]

(* What the registry writes before an entry, as comments. *)
let lead heading (docs : R.docs) =
  List.concat_map
    (fun (block : R.lead_item) ->
      match block with
      | String -> [ T.Gap ]
      | Section { section = title } -> section heading title
      | Comment { comment } -> [ Line_prose (Registry.prose comment) ]
      | Doc { doc } -> [ Doc_prose (Registry.prose doc) ])
    docs.lead

(* What the registry writes before a channel in a listing of them, and last what
   it says of the channel itself. *)
let channel_lead (c : Registry.channel) =
  let listing =
    List.filter
      (fun (block : R.lead_item) ->
        match block with
        | Doc _ -> false
        | String | Section _ | Comment _ -> true)
      c.docs.lead
  in
  lead Banner { c.docs with lead = listing }
  @
  match List.concat (Registry.about c) with
  | [] -> []
  | said -> [ T.Doc_prose said ]

(* Each operation with its lead and trailing note. *)
let with_docs make =
  List.map (fun (o : R.operations_item) ->
      make ~about:(lead Rule o.docs) ~trailing:o.docs.trailing o)

let schemas = T.T_index (T_name "components", str "schemas")
let component_name = T.T_keyof schemas

let satisfies_channels value =
  T.T_generic ("Record", [ T_name "EventName"; value ])

let channel_list ?(about = []) name channels ~of_ =
  T.const name ~about ~as_const:true
    ~satisfies:(T_readonly (T_array (T_name of_)))
    (T.array (List.map word channels))

let payload_type (c : Registry.channel) : T.type_ =
  match c.shape with
  | Schema { component } -> T.schema component
  | Envelope { component } ->
      T_object (Inline, [ T.member (Ident "response") (T.schema component) ])
  | Stored_event { enriched; _ } ->
      T_generic
        ( (if enriched then "EnrichedEvent" else "StoredEvent"),
          [ T_generic ("EventOfType", [ str c.name ]) ] )
  | Void -> T_name "void"
  | Empty -> T_generic ("Record", [ T_name "string"; T_name "never" ])

let protocol (bus : Registry.t) =
  let reg = bus.registry in
  let mapped ?(layout = T.Rows) key in_ value =
    T.T_mapped { layout; readonly = false; key; in_; value }
  in
  T.text
    {
      banner;
      body =
        [
          T.Comment
            [
              Block
                [
                  "Bus Protocol";
                  "";
                  "The complete EventMap for the RxJS EventBus. Every channel \
                   name and";
                  "its payload type is defined here — domain events, commands, \
                   reads,";
                  "results, SSE stream payloads, and UI events. What TypeScript";
                  "narrows in a payload is bus-refinements.ts's.";
                  "";
                  "Organized by flow (verb), then by category within each flow.";
                ];
            ];
          T.Adjacent
            [
              T.import ~type_only:true [ "components" ] "./types";
              T.import ~type_only:true
                [ "EnrichedEvent"; "StoredEvent" ]
                "./event-base";
              T.import ~type_only:true
                [ "EventOfType"; "PersistedEventType" ]
                "./persisted-events";
              T.import ~type_only:true [ "ChannelRefinements" ]
                "./bus-refinements";
            ];
          T.type_alias "StatedEventMap"
            ~about:[ Doc "Each channel's payload as the registry states it." ]
            (T_object
               ( Rows,
                 List.map
                   (fun (c : Registry.channel) ->
                     T.member ~about:(channel_lead c) ~trailing:c.docs.trailing
                       (channel_key c.name) (payload_type c))
                   bus.channels ));
          T.type_alias "EventMap"
            ~about:
              [
                Block
                  [
                    "The unified EventMap — every channel on the EventBus: \
                     each channel's";
                    "stated payload, or its refinement where \
                     bus-refinements.ts narrows it.";
                    "";
                    "Convention:";
                    "- Domain events (past tense): StoredEvent<Interface> — \
                     branded types";
                    "- Annotation-mutating events: EnrichedEvent<Interface> — \
                     the stored event";
                    "  plus the annotation the EventStore attaches before \
                     publishing";
                    "- Commands/reads/results/UI: OpenAPI schema refs — plain \
                     strings";
                    "- void: UI-only signals with no payload";
                  ];
              ]
            (mapped "K" (T_keyof (T_name "StatedEventMap"))
               (T_conditional
                  {
                    layout = Inline;
                    check = T_name "K";
                    extends = T_keyof (T_name "ChannelRefinements");
                    then_ = T_index (T_name "ChannelRefinements", T_name "K");
                    else_ = T_index (T_name "StatedEventMap", T_name "K");
                  }));
          T.type_alias "EventName"
            ~about:
              [
                Block
                  [
                    "Any valid channel name on the EventBus — `keyof \
                     EventMap`, the root channel";
                    "type. A name being valid says neither who may emit on it \
                     nor who hears it,";
                    "and confusing the three is a silent-failure trap:";
                    "";
                    "- `CHANNEL_FACTS[channel].mayEmit` \
                     (bus-classification.ts) is who may emit it.";
                    "  The gateway refuses an emit from anyone else.";
                    "- `BridgedChannel` (bridged-channels.ts) is what a full \
                     client's transport";
                    "  subscribes to.";
                    "";
                    "`Bus.request` takes no reply channels: it looks them up \
                     in `BUS_OPERATIONS`,";
                    "where each is a `BridgedChannel`, and refuses a request \
                     whose replies its";
                    "transport is not subscribed to, as `bus.unsubscribed`.";
                  ];
              ]
            (T_keyof (T_name "EventMap"));
          channel_list "ENRICHED_EVENT_TYPES"
            ~about:[ Doc_prose (Registry.prose reg.docs.enriched_events) ]
            ~of_:"PersistedEventType"
            (Registry.names_of bus Registry.enriched);
          T.type_alias "EnrichedEventType"
            (T_index (T_typeof "ENRICHED_EVENT_TYPES", T_name "number"));
          T.const "TRACE_FIELD" ~about:[ Doc reg.trace.meaning ]
            (word reg.trace.field);
          T.const "USER_FIELD" ~about:[ Doc User_stamp.about ]
            (word bus.user_field);
        ];
    }

(* The catalog is the channels of the record, in their order: the payload
   each names, and which are in no resource's stream. *)
let persisted (bus : Registry.t) =
  let catalog_k = T.T_index (T_name "PersistedEventCatalog", T_name "K") in
  let event members =
    T.T_intersection [ T_name "EventBase"; T_object (Inline, members) ]
  in
  T.text
    {
      banner;
      body =
        [
          T.Comment
            [
              Block
                [
                  "Persisted Events";
                  "";
                  "The event types that get appended to the JSONL event log, \
                   each with its";
                  "payload. The PersistedEvent union derives from this catalog.";
                ];
            ];
          T.Adjacent
            [
              T.import ~type_only:true [ "components"; "ResourceId" ] "./types";
              T.import ~type_only:true [ "EventBase" ] "./event-base";
            ];
          T.type_alias "PersistedEventCatalog" ~export:false
            ~about:
              [
                Doc
                  "Each persisted event type and the payload the registry \
                   states it carries.";
              ]
            (T_object
               ( Rows,
                 List.filter_map
                   (fun (c : Registry.channel) ->
                     match c.shape with
                     | Stored_event { payload; _ } ->
                         Some (T.member (channel_key c.name) (T.schema payload))
                     | Schema _ | Envelope _ | Void | Empty -> None)
                   bus.channels ));
          T.type_alias "EventTypeOfNoResource" ~export:false
            ~about:
              [
                Doc
                  "The persisted event types in no resource's stream, which \
                   have no resourceId.";
              ]
            (T_union
               (List.map str (Registry.names_of bus Registry.in_no_resource)));
          T.type_alias "EventOfType"
            ~about:
              [
                Doc
                  "Extract the concrete persisted event type for a given type \
                   string.";
              ]
            ~params:
              [
                {
                  param = "K";
                  bound = Some (T_keyof (T_name "PersistedEventCatalog"));
                };
              ]
            (T_conditional
               {
                 layout = Rows;
                 check = T_name "K";
                 extends = T_name "EventTypeOfNoResource";
                 then_ =
                   event
                     [
                       T.member (Ident "type") (T_name "K");
                       T.member (Ident "payload") catalog_k;
                     ];
                 else_ =
                   event
                     [
                       T.member (Ident "type") (T_name "K");
                       T.member (Ident "resourceId") (T_name "ResourceId");
                       T.member (Ident "payload") catalog_k;
                     ];
               });
          T.type_alias "PersistedEvent"
            ~about:
              [
                Doc
                  "The union of all persisted event types. Discriminated on \
                   `type`.";
              ]
            (T_index
               ( T_mapped
                   {
                     layout = Rows;
                     readonly = false;
                     key = "K";
                     in_ = T_keyof (T_name "PersistedEventCatalog");
                     value = T_generic ("EventOfType", [ T_name "K" ]);
                   },
                 T_keyof (T_name "PersistedEventCatalog") ));
          T.type_alias "PersistedEventType"
            (T_index (T_name "PersistedEvent", str "type"));
          channel_list "PERSISTED_EVENT_TYPES"
            ~about:
              [
                Doc
                  "Every persisted event type, for code that enumerates them \
                   at runtime.";
              ]
            ~of_:"PersistedEventType"
            (Registry.names_of bus Registry.persisted);
          T.type_alias "EventInput"
            ~about:
              [
                Doc
                  "Input type for appendEvent — PersistedEvent without \
                   id/timestamp (assigned at persistence time).";
              ]
            (T_generic
               ( "Omit",
                 [
                   T_name "PersistedEvent";
                   T_union [ str "id"; str "timestamp" ];
                 ] ));
        ];
    }

let operations (bus : Registry.t) =
  let reg = bus.registry in
  let bus_operations = T.T_typeof "BUS_OPERATIONS" in
  T.text
    {
      banner;
      body =
        [
          T.Adjacent
            [
              T.import ~type_only:true
                [ "EventMap"; "EventName" ]
                "./bus-protocol";
              T.import ~type_only:true [ "BridgedChannel" ] "./bridged-channels";
            ];
          T.Interface
            {
              about =
                [
                  Block
                    [
                      "BUS_OPERATIONS — the request/reply operations registry.";
                      "";
                      "Each entry declares ONE operation as a triple, so its \
                       three facts are";
                      "stated together rather than maintained independently \
                       across call sites:";
                      "  - the request channel (the key),";
                      "  - the `result` channel (success reply),";
                      "  - and the `failure` channel.";
                      "";
                      "Each reply is a `BridgedChannel`: a full client is \
                       always subscribed to it, so";
                      "\"a reply channel no client hears\" is not \
                       representable.";
                    ];
                ];
              export = true;
              name = "BusOperationSpec";
              members =
                [
                  T.member (Ident "result") (T_name "BridgedChannel");
                  T.member (Ident "failure") (T_name "BridgedChannel");
                ];
            };
          T.const "BUS_OPERATIONS" ~as_const:true
            ~satisfies:
              (T_generic
                 ( "Partial",
                   [
                     T_generic
                       ( "Record",
                         [ T_name "EventName"; T_name "BusOperationSpec" ] );
                   ] ))
            (T.rows
               (with_docs
                  (fun ~about ~trailing (o : R.operations_item) ->
                    T.entry ~about ~trailing (channel_key o.request)
                      (Object
                         {
                           layout = Inline;
                           entries =
                             [
                               T.entry (Ident "result") (word o.result);
                               T.entry (Ident "failure") (word o.failure);
                             ];
                         }))
                  reg.operations));
          T.type_alias "BusOperationKey"
            ~about:
              [
                Doc
                  "The request-channel key of a registered operation — what \
                   `Bus.request` takes.";
              ]
            (T_keyof bus_operations);
          T.const "REPLY_NAMES" ~as_const:true
            ~about:
              [
                Block
                  [
                    "REPLY_NAMES — what each operation's reply states beside \
                     its `response`.";
                    "";
                    "A reply names what it answers for by stating a property \
                     of its request";
                    "again: the annotation or the resource a context was \
                     gathered for, the";
                    "reference a search was for. Whoever answers takes each \
                     from the request.";
                    "Most replies name nothing.";
                    "";
                    "Each list is what the reply's component schema requires, \
                     without";
                    "`response`. The generator refuses a name the request's \
                     schema does not";
                    "state, and the `satisfies` below holds each to the \
                     TypeScript types of both";
                    "payloads.";
                  ];
              ]
            ~satisfies:
              (T_mapped
                 {
                   layout = Rows;
                   readonly = true;
                   key = "Op";
                   in_ = T_name "BusOperationKey";
                   value =
                     T_readonly
                       (T_array
                          (T_paren
                             (T_intersection
                                [
                                  T_keyof
                                    (T_index (T_name "EventMap", T_name "Op"));
                                  T_keyof
                                    (T_index
                                       ( T_name "EventMap",
                                         T_intersection
                                           [
                                             T_index
                                               ( T_index
                                                   ( T_paren bus_operations,
                                                     T_name "Op" ),
                                                 str "result" );
                                             T_name "EventName";
                                           ] ));
                                ])));
                 })
            (T.rows
               (List.map
                  (fun (request, names) ->
                    T.entry (channel_key request) (T.strings names))
                  bus.reply_names));
          T.const "FAILURE_NAMES" ~as_const:true
            ~about:
              [
                Block
                  [
                    "FAILURE_NAMES — what each operation's failure states \
                     again from its request,";
                    "beside the error.";
                    "";
                    "A failure names what failed by stating a member of its \
                     request again: the";
                    "directory a read was for, the reference a search was for. \
                     Whoever answers";
                    "(`Bus.answer`) takes each from the request, or from the \
                     payload of a request";
                    "it refused. Most failures name nothing.";
                    "";
                    "Each list is what the failure's component schema requires \
                     beyond";
                    "CommandError's. The generator refuses a name the \
                     request's schema does not";
                    "require, and the `satisfies` below holds each to the \
                     TypeScript types of both";
                    "payloads.";
                  ];
              ]
            ~satisfies:
              (T_mapped
                 {
                   layout = Rows;
                   readonly = true;
                   key = "Op";
                   in_ = T_name "BusOperationKey";
                   value =
                     T_readonly
                       (T_array
                          (T_paren
                             (T_intersection
                                [
                                  T_keyof
                                    (T_index (T_name "EventMap", T_name "Op"));
                                  T_keyof
                                    (T_index
                                       ( T_name "EventMap",
                                         T_intersection
                                           [
                                             T_index
                                               ( T_index
                                                   ( T_paren bus_operations,
                                                     T_name "Op" ),
                                                 str "failure" );
                                             T_name "EventName";
                                           ] ));
                                ])));
                 })
            (T.rows
               (List.map
                  (fun (request, names) ->
                    T.entry (channel_key request) (T.strings names))
                  bus.failure_names));
          channel_list "LIMITS_OPERATIONS"
            ~about:
              [
                Doc_prose
                  [
                    Words
                      "The operations that report the limits of the models a \
                       service holds credentials for.";
                  ];
              ]
            ~of_:"BusOperationKey"
            (let first, rest = bus.limits in
             List.map (fun (o : R.operations_item) -> o.request) (first :: rest));
          T.type_alias "LimitsOperation"
            (T_index (T_paren (T_typeof "LIMITS_OPERATIONS"), T_name "number"));
        ];
    }

let bridged (bus : Registry.t) =
  let reg = bus.registry in
  T.text
    {
      banner;
      body =
        [
          T.import ~type_only:true [ "EventName" ] "./bus-protocol";
          channel_list "BRIDGED_CHANNELS"
            ~about:
              [
                Doc_prose
                  [
                    Words
                      "What a full client's transport delivers into its bus \
                       through `bridgeInto`: every operation's result and \
                       failure, and every broadcast. Every `ITransport` is \
                       given the same set, over SSE or in process. It is what \
                       a client hears, not what it may emit. The channels a \
                       resource's scope carries are apart from it: a transport \
                       joins those by `subscribeToResource`.";
                  ];
              ]
            ~of_:"EventName"
            (Registry.names_of bus Registry.bridged);
          T.type_alias "BridgedChannel"
            ~about:
              [ Doc "A channel every full client's transport subscribes to." ]
            (T_index (T_paren (T_typeof "BRIDGED_CHANNELS"), T_name "number"));
          channel_list "BRIDGED_BROADCASTS"
            ~about:[ Doc_prose (Registry.prose reg.audience.doc) ]
            ~of_:"EventName"
            (Registry.names_of bus Registry.broadcast);
          channel_list "RESOURCE_SCOPED_CHANNELS"
            ~about:
              [
                Block
                  [
                    "The channels a client receives per RESOURCE SCOPE rather \
                     than globally —";
                    "what `subscribeToResource` joins. `audience: scoped` in \
                     the registry.";
                  ];
              ]
            ~of_:"EventName"
            (Registry.names_of bus Registry.resource_scoped);
          T.type_alias "ResourceScopedChannel"
            ~about:
              [
                Doc
                  "A channel a resource's scope carries. A read of one names \
                   its resource.";
              ]
            (T_index
               (T_paren (T_typeof "RESOURCE_SCOPED_CHANNELS"), T_name "number"));
          T.type_alias "UnscopedChannel"
            ~about:
              [ Doc "A channel of no resource's scope: every other channel." ]
            (T_generic
               ( "Exclude",
                 [ T_name "EventName"; T_name "ResourceScopedChannel" ] ));
        ];
    }

(* What TypeScript says of each channel: every fact of its record. *)

let said text = [ T.Doc_prose [ Words text ] ]

(* A fact that is one of a few values: the words the registry writes them in. *)
type 'value words = { type_ : string; axis : 'value Fact_words.axis }

let stream_kind = { type_ = "RecordStreamKind"; axis = Fact_words.stream_kind }
let kind = { type_ = "ChannelKind"; axis = Fact_words.kind }
let audience = { type_ = "ChannelAudience"; axis = Fact_words.audience }
let effect_ = { type_ = "ChannelEffect"; axis = Fact_words.effect_ }
let delivery = { type_ = "ChannelDelivery"; axis = Fact_words.delivery }

let words_type { type_; axis } =
  T.type_alias type_ ~about:(said axis.about)
    (T_cases
       (List.map
          (fun value ->
            let { Fact_words.wire; meaning } = axis.in_words value in
            T.case ~about:(said meaning) (str wire))
          axis.values))

let fact (name, type_, about) =
  T.member ~about:(said about) ~readonly:true (Ident name) type_

(* A fact whose cases may carry a value, each told apart by its [kind]. *)
let cases ~about name cases =
  T.type_alias name ~about:(said about)
    (T_cases
       (List.map
          (fun (case, about, values) ->
            T.case ~about:(said about)
              (match values with
              | [] ->
                  T_object
                    ( Inline,
                      [ T.member ~readonly:true (Ident "kind") (str case) ] )
              | _ ->
                  T_object
                    ( Rows,
                      T.member ~readonly:true (Ident "kind") (str case)
                      :: List.map fact values )))
          cases))

let or_null type_ = T.T_union [ type_; T_name "null" ]
let text = T.T_name "string"
let boolean = T.T_name "boolean"

let shape_cases =
  let open Fact_words.Shape in
  let component = ("component", component_name, "The component's name.") in
  cases ~about "ChannelShape"
    [
      ("schema", schema, [ component ]);
      ("envelope", envelope, [ component ]);
      ( "storedEvent",
        stored_event,
        let open Fact_words.Stored_event in
        [
          ("payload", component_name, payload);
          ("enriched", boolean, enriched);
          ("stream", T.T_name "RecordStream", stream);
        ] );
      ("void", void, []);
      ("empty", empty, []);
    ]

let may_emit_cases =
  let open Fact_words.Emitters in
  cases ~about "MayEmit"
    [
      ("anyone", anyone, []);
      ("role", role, [ ("role", text, "The role, as a token names it.") ]);
      ("nobody", nobody, []);
    ]

let interface ~about name facts =
  T.Interface
    { about = said about; export = true; name; members = List.map fact facts }

(* The writer's half of the census that codegen/test/groups.ml holds the
   record to Protocol's registry by, as Rust's [Facts] is: each pattern names
   every field of what it reads, and a field or a case the record gains fails
   this file's build until TypeScript prints it, or until it is bound to [_]
   with why TypeScript does not. *)
module Facts = struct
  [@@@ocaml.warning "@8@9@27"]

  let made fields =
    T.Object
      {
        layout = Inline;
        entries =
          List.map (fun (name, value) -> T.entry (Ident name) value) fields;
      }

  let case kind values = made (("kind", word kind) :: values)
  let option f = function Some value -> f value | None -> T.Null
  let one_of { axis; _ } value = word (axis.in_words value).Fact_words.wire

  let may_emit : May_emit.t -> T.expr = function
    | Anyone -> case "anyone" []
    | Role role -> case "role" [ ("role", word role) ]
    | Nobody -> case "nobody" []

  let shape : Registry.shape -> T.expr = function
    | Schema { component } -> case "schema" [ ("component", word component) ]
    | Envelope { component } ->
        case "envelope" [ ("component", word component) ]
    | Stored_event { payload; enriched; stream = { kind; named_by } } ->
        case "storedEvent"
          [
            ("payload", word payload);
            ("enriched", Bool enriched);
            ( "stream",
              made
                [
                  ("kind", one_of stream_kind kind);
                  ("namedBy", option word named_by);
                ] );
          ]
    | Void -> case "void" []
    | Empty -> case "empty" []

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
       (* StatedEventMap, a listing of the channels one to a line, has [docs],
            and what [schema_docs] says of the channel itself. The rest of
            [schema_docs] is of a listing of the channels' schemas, and no
            TypeScript file has one. *)
       } :
        Registry.channel) =
    T.entry (channel_key name)
      (made
         [
           ("shape", shape carries);
           ("validate", option word validate);
           ("kind", option (one_of kind) is);
           ("audience", option (one_of audience) hears);
           ("effect", option (one_of effect_) does);
           ("inProcess", Bool in_process);
           ("mayEmit", may_emit emitter);
           ("instrument", Bool instrument);
           ("delivery", option (one_of delivery) delivered);
           ("stamps", T.strings stamps);
         ])
end

let classification (bus : Registry.t) =
  let module W = Fact_words.Channel in
  let one_of (words : _ words) = or_null (T.T_name words.type_) in
  T.text
    {
      banner;
      body =
        [
          T.Adjacent
            [
              T.import ~type_only:true [ "components" ] "./types";
              T.import ~type_only:true [ "EventName" ] "./bus-protocol";
            ];
          interface
            ~about:(W.about ^ " What is absent is null.")
            "ChannelFacts"
            [
              ("shape", T.T_name "ChannelShape", W.shape);
              ("validate", or_null component_name, W.validate);
              ("kind", one_of kind, W.kind);
              ("audience", one_of audience, W.audience);
              ("effect", one_of effect_, W.effect_);
              ("inProcess", boolean, W.in_process);
              ("mayEmit", T.T_name "MayEmit", W.may_emit);
              ("instrument", boolean, W.instrument bus.registry);
              ("delivery", one_of delivery, W.delivery);
              ("stamps", T.T_readonly (T_array text), W.stamps bus.registry);
            ];
          shape_cases;
          interface ~about:Fact_words.Stream.about "RecordStream"
            [
              ("kind", T.T_name stream_kind.type_, Fact_words.Stream.kind);
              ("namedBy", or_null text, Fact_words.Stream.named_by);
            ];
          words_type stream_kind;
          words_type kind;
          words_type audience;
          words_type effect_;
          words_type delivery;
          may_emit_cases;
          T.const "CHANNEL_FACTS" ~as_const:true
            ~about:(said "Each channel's facts, by its name.")
            ~satisfies:(satisfies_channels (T_name "ChannelFacts"))
            (T.rows (List.map Facts.row bus.channels));
          T.const "STORED_EVENT_COMPONENTS" ~as_const:true
            ~about:
              (said
                 "The component schema of an event of the record as its \
                  channel carries it: as it is stored, and as it is where it \
                  is `enriched`.")
            ~satisfies:
              (T_generic
                 ( "Record",
                   [ T_union [ str "stored"; str "enriched" ]; component_name ]
                 ))
            (T.rows
               (List.map
                  (fun (name, enriched) ->
                    T.entry (Ident name)
                      (word (Registry.stored_event_component ~enriched)))
                  [ ("stored", false); ("enriched", true) ]));
        ];
    }

let files bus : Output.file list =
  let at name text = { Output.path = "typescript/core/src/" ^ name; text } in
  [
    at "bus-protocol.ts" (protocol bus);
    at "persisted-events.ts" (persisted bus);
    at "bus-operations.ts" (operations bus);
    at "bridged-channels.ts" (bridged bus);
    at "bus-classification.ts" (classification bus);
  ]
