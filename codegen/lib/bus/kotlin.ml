(* The bus as the Kotlin SDK reads it: the channels (xynolog.channels), each
   typed by the payload a frame on it carries, the sets of them a transport
   and a follower name, the facts of each and the trace field; the operations
   (xynolog.bus), each typed by its three channels. *)

module K = Kotlin_syntax
module R = Tables.Bus_registry
module Names = Kotlin_sdk.Names
module Types = Kotlin_sdk.Types

let generated = K.annotation "Generated"

(* A fact that is one of a few values, as an enum class. *)
type 'value words = { type_ : string; axis : 'value Fact_words.axis }

let stream_kind = { type_ = "RecordStreamKind"; axis = Fact_words.stream_kind }
let kind = { type_ = "ChannelKind"; axis = Fact_words.kind }
let audience = { type_ = "ChannelAudience"; axis = Fact_words.audience }
let effect_ = { type_ = "ChannelEffect"; axis = Fact_words.effect_ }
let delivery = { type_ = "ChannelDelivery"; axis = Fact_words.delivery }
let facts_type = "ChannelFacts"
let shape_type = "ChannelShape"
let stream_type = "RecordStream"
let may_emit_type = "MayEmit"

(* The types xynolog.channels declares beside the channels, which no
   component schema may share a name with. *)
let channel_types =
  [
    "Channel";
    "ScopedChannel";
    "Response";
    facts_type;
    shape_type;
    stream_type;
    may_emit_type;
    stream_kind.type_;
    kind.type_;
    audience.type_;
    effect_.type_;
    delivery.type_;
  ]

(* What a channel carries, in Kotlin: its type, that type's serializer, the
   types of xynolog.types it names (a component schema, or the generator's
   EmptyObject for a channel that carries nothing) and the types of
   xynolog.channels it names. *)
type carried = {
  type_ : K.type_;
  serializer : K.expr;
  components : string list;
  own : string list;
}

let serializer_of name = K.call (K.Member (K.Name name, "serializer")) []

let carried ~(types : Typing.t) (c : Registry.channel) =
  let component name =
    if List.mem name channel_types then
      Names.refuse
        "%s carries %s, which xynolog.channels names a type of its own" c.name
        name;
    if not (List.mem name types.names) then
      Names.refuse "%s carries %s, which is no component schema" c.name name
  in
  (match c.shape with
  | Stored_event { payload; _ } -> component payload
  | Schema _ | Envelope _ | Void | Empty -> ());
  match Registry.carried c.shape with
  | Component name ->
      component name;
      {
        type_ = K.Type name;
        serializer = serializer_of name;
        components = [ name ];
        own = [];
      }
  | Response name ->
      component name;
      {
        type_ = K.Generic ("Response", [ K.Type name ]);
        serializer =
          K.call
            (K.Member (K.Name "Response", "serializer"))
            [ serializer_of name ];
        components = [ name ];
        own = [ "Response" ];
      }
  | Nothing ->
      {
        type_ = K.Type Types.empty_object;
        serializer = serializer_of Types.empty_object;
        components = [ Types.empty_object ];
        own = [];
      }

let constant = Names.constant_name
let strings list = K.call (K.Name "listOf") (List.map (fun s -> K.Str s) list)

let imports ~types carried =
  List.sort_uniq String.compare
    (List.concat_map
       (fun c ->
         List.concat_map
           (fun n -> Types.imports_of types (K.Type n))
           c.components)
       carried)

(* What Kotlin says of each channel: every fact of its record. *)

let text = K.Type "String"

let words_type { type_; axis } =
  K.class_ ~about:(K.Doc axis.about) ~annotations:[ generated ]
    ~visibility:K.Public
    ~entries:
      (List.map
         (fun value ->
           let { Fact_words.wire; meaning } = axis.in_words value in
           K.entry ~about:(K.Doc meaning) (Text.pascal wire))
         axis.values)
    K.Enum_class type_

(* A data class of values, each a name, a type and what it is; or, of none,
   the one object there is of it. *)
let given ?supers ~about name values =
  let class_ =
    K.class_ ~about:(K.Doc about) ?supers ~annotations:[ generated ]
      ~visibility:K.Public
  in
  match values with
  | [] -> class_ K.Data_object name
  | _ ->
      class_
        ~constructor:
          (K.constructor
             (List.map
                (fun (name, type_, about) ->
                  K.param ~about:(K.Doc about)
                    ~binding:
                      (K.Bound { visibility = K.Public; mutable_ = false })
                    name type_)
                values))
        K.Data_class name

(* A fact whose cases may carry a value: a sealed interface, each case within
   it. *)
let cases ~about name cases =
  K.class_ ~about:(K.Doc about) ~annotations:[ generated ] ~visibility:K.Public
    ~members:
      (List.map
         (fun (case, about, values) ->
           given ~supers:[ K.super (K.Type name) ] ~about case values)
         cases)
    K.Sealed_interface name

let may_emit_cases =
  let open Fact_words.Emitters in
  cases ~about may_emit_type
    [
      ("Anyone", anyone, []);
      ("Role", role, [ ("role", text, "The role, as a token names it.") ]);
      ("Nobody", nobody, []);
    ]

let shape_cases =
  let open Fact_words.Shape in
  let component = ("component", text, "The component's name.") in
  cases
    ~about:(about ^ " Package xynolog.types has its type under the same name.")
    shape_type
    [
      ("Schema", schema, [ component ]);
      ("Envelope", envelope ^ " Its type is `Response`.", [ component ]);
      ( "StoredEvent",
        stored_event,
        let open Fact_words.Stored_event in
        [
          ("payload", text, payload);
          ("enriched", K.Type "Boolean", enriched);
          ("stream", K.Type stream_type, stream);
        ] );
      ("Void", void, []);
      ("Empty", empty, []);
    ]

let facts_types (bus : Registry.t) =
  let module W = Fact_words.Channel in
  let one_of (words : _ words) = K.Nullable (K.Type words.type_) in
  [
    given ~about:W.about facts_type
      [
        ("shape", K.Type shape_type, W.shape);
        ("validate", K.Nullable text, W.validate);
        ("kind", one_of kind, W.kind);
        ("audience", one_of audience, W.audience);
        ("effect", one_of effect_, W.effect_);
        ("inProcess", K.Type "Boolean", W.in_process);
        ("mayEmit", K.Type may_emit_type, W.may_emit);
        ("instrument", K.Type "Boolean", W.instrument bus.registry);
        ("delivery", one_of delivery, W.delivery);
        ("stamps", K.Generic ("List", [ text ]), W.stamps bus.registry);
      ];
    shape_cases;
    given ~about:Fact_words.Stream.about stream_type
      [
        ("kind", K.Type stream_kind.type_, Fact_words.Stream.kind);
        ("namedBy", K.Nullable text, Fact_words.Stream.named_by);
      ];
    words_type stream_kind;
    words_type kind;
    words_type audience;
    words_type effect_;
    words_type delivery;
    may_emit_cases;
  ]

(* The writer's half of the census that codegen/test/groups.ml holds the
   record to Protocol's registry by, as Rust's [Facts] is: each pattern names
   every field of what it reads, and a field or a case the record gains fails
   this file's build until Kotlin prints it, or until it is bound to [_] with
   why Kotlin does not. *)
module Facts = struct
  [@@@ocaml.warning "@8@9@27"]

  let option f = function Some value -> f value | None -> K.Null
  let string value = K.Str value

  let listed = function
    | [] -> K.call (K.Name "emptyList") []
    | list -> strings list

  let word { type_; axis } value =
    K.Name (type_ ^ "." ^ Text.pascal (axis.in_words value).Fact_words.wire)

  let may_emit : May_emit.t -> K.expr = function
    | Anyone -> K.Name (may_emit_type ^ ".Anyone")
    | Role role -> K.call (K.Name (may_emit_type ^ ".Role")) [ string role ]
    | Nobody -> K.Name (may_emit_type ^ ".Nobody")

  let shape : Registry.shape -> K.expr = function
    | Schema { component } ->
        K.call (K.Name (shape_type ^ ".Schema")) [ string component ]
    | Envelope { component } ->
        K.call (K.Name (shape_type ^ ".Envelope")) [ string component ]
    | Stored_event { payload; enriched; stream = { kind; named_by } } ->
        K.named_call
          (K.Name (shape_type ^ ".StoredEvent"))
          [
            ("payload", string payload);
            ("enriched", K.Bool enriched);
            ( "stream",
              K.call (K.Name stream_type)
                [ word stream_kind kind; option string named_by ] );
          ]
    | Void -> K.Name (shape_type ^ ".Void")
    | Empty -> K.Name (shape_type ^ ".Empty")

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
       (* What either says of the channel itself is on the channel's
            constant. The rest is of a listing of the channels one to a line,
            and no Kotlin file has one. *)
       } :
        Registry.channel) =
    K.Binary
      ( string name,
        K.To,
        K.named_call ~layout:K.Lines (K.Name facts_type)
          [
            ("shape", shape carries);
            ("validate", option string validate);
            ("kind", option (word kind) is);
            ("audience", option (word audience) hears);
            ("effect", option (word effect_) does);
            ("inProcess", K.Bool in_process);
            ("mayEmit", may_emit emitter);
            ("instrument", K.Bool instrument);
            ("delivery", option (word delivery) delivered);
            ("stamps", listed stamps);
          ] )
end

(* What the registry says of a channel itself, where it says anything, a
   member's depth in. *)
let about c : K.doc option =
  match List.concat (Registry.about c) with
  | [] -> None
  | said ->
      Some
        (K.Block
           (String.concat "\n" (Text.paragraphs ~lead:"     * " ~width:80 said)))

let channels_file ~types (bus : Registry.t) =
  let rows =
    List.map (fun (c : Registry.channel) -> (c, carried ~types c)) bus.channels
  in
  let member ((c : Registry.channel), carried) =
    let kind =
      if Registry.resource_scoped c then "ScopedChannel" else "Channel"
    in
    K.property ?about:(about c)
      ~annotations:[ K.annotation "JvmField" ]
      ~visibility:K.Public
      ~type_:(K.Generic (kind, [ carried.type_ ]))
      ~value:
        (K.Same_line (K.call (K.Name kind) [ K.Str c.name; carried.serializer ]))
      (constant c.name)
  in
  let names ?(visibility = K.Public) ~about name list =
    K.property ~about:(K.Doc about)
      ~annotations:(if visibility = K.Public then [ generated ] else [])
      ~visibility
      ~type_:(K.Generic ("List", [ text ]))
      ~value:(K.Same_line (strings list))
      name
  in
  Kotlin_sdk.table ~from_:Registry.file __FILE__ ~package:"xynolog.channels"
    ~name:"Channels"
    ~imports:("xynolog.Generated" :: imports ~types (List.map snd rows))
    ([
       K.property
         ~about:
           (K.Block
              "The field of a relayed frame's payload its trace rides in (the \
               bus registry's `trace`).")
         ~annotations:[ generated ] ~visibility:K.Public ~const:true ~type_:text
         ~value:(K.Same_line (K.Str bus.registry.trace.field)) "TRACE_FIELD";
       K.property ~about:(K.Block User_stamp.about) ~annotations:[ generated ]
         ~visibility:K.Internal ~const:true ~type_:text
         ~value:(K.Same_line (K.Str bus.user_field)) "USER_FIELD";
       K.class_
         ~about:
           (K.Doc
              "Every channel of the bus, by name, each typed by the payload a \
               frame on it carries; a channel a resource's scope carries is a \
               `ScopedChannel`.")
         ~annotations:[ generated ] ~visibility:K.Public
         ~members:(List.map member rows) K.Object "Channels";
       names ~about:"Every channel's name, in the registry's order."
         "CHANNEL_NAMES"
         (List.map (fun (c : Registry.channel) -> c.name) bus.channels);
       names
         ~about:
           "What a full client gives its transport to name on no scope: the \
            channels every client hears, and every operation's reply channels."
         "BRIDGED_CHANNELS"
         (Registry.names_of bus Registry.bridged);
       names ~about:"The channels a resource's scope carries."
         "RESOURCE_SCOPED_CHANNELS"
         (Registry.names_of bus Registry.resource_scoped);
       names ~visibility:K.Internal
         ~about:"The type of every event of the record." "PERSISTED"
         (Registry.names_of bus Registry.persisted);
     ]
    @ facts_types bus
    @ [
        K.property ~about:(K.Doc "Each channel's facts, by its name.")
          ~annotations:[ generated ] ~visibility:K.Public
          ~type_:(K.Generic ("Map", [ text; K.Type facts_type ]))
          ~value:
            (K.Same_line
               (K.call ~layout:K.Lines (K.Name "mapOf")
                  (List.map Facts.row bus.channels)))
          "CHANNEL_FACTS";
      ])

let operations_file ~types (bus : Registry.t) =
  let reg = bus.registry in
  let carried name = carried ~types (bus.channel name) in
  let channels (o : R.operations_item) =
    List.map carried [ o.request; o.result; o.failure ]
  in
  let operation_type o =
    K.Generic ("Operation", List.map (fun c -> c.type_) (channels o))
  in
  let channel name = K.Name ("Channels." ^ constant name) in
  let operation (o : R.operations_item) =
    K.Name ("Operations." ^ constant o.request)
  in
  let member (o : R.operations_item) =
    let listed = function
      | [] -> K.call (K.Name "emptyList") []
      | names -> strings names
    in
    let names = listed (List.assoc o.request bus.reply_names) in
    let failure_names = listed (List.assoc o.request bus.failure_names) in
    K.property
      ~annotations:[ K.annotation "JvmField" ]
      ~visibility:K.Public ~type_:(operation_type o)
      ~value:
        (K.Below
           (K.call (K.Name "Operation")
              [
                channel o.request;
                channel o.result;
                channel o.failure;
                names;
                failure_names;
              ]))
      (constant o.request)
  in
  let first, rest = bus.limits in
  let all = List.concat_map channels reg.operations in
  Kotlin_sdk.table ~from_:Registry.file __FILE__ ~package:"xynolog.bus"
    ~name:"Operations"
    ~imports:
      ([ "xynolog.Generated"; "xynolog.channels.Channels" ]
      @ List.map
          (fun n -> "xynolog.channels." ^ n)
          (List.sort_uniq String.compare (List.concat_map (fun c -> c.own) all))
      @ imports ~types all)
    [
      K.class_
        ~about:
          (K.Doc
             "Every operation of the registry, named for its request's \
              channel, each typed by what it sends and what each reply \
              carries.")
        ~annotations:[ generated ] ~visibility:K.Public
        ~members:(List.map member reg.operations)
        K.Object "Operations";
      K.property
        ~about:
          (K.Doc "Each operation of the registry, by its request's channel.")
        ~annotations:[ generated ] ~visibility:K.Public
        ~type_:
          (K.Generic
             ( "Map",
               [
                 K.Type "String";
                 K.Generic ("Operation", [ K.Star; K.Star; K.Star ]);
               ] ))
        ~value:
          (K.Same_line
             (K.call ~layout:K.Lines (K.Name "mapOf")
                (List.map
                   (fun (o : R.operations_item) ->
                     K.Binary (K.Str o.request, K.To, operation o))
                   reg.operations)))
        "OPERATIONS";
      K.property
        ~about:
          (K.Doc
             "The operations that report the limits of the models a service \
              holds credentials for.")
        ~annotations:[ generated ] ~visibility:K.Public
        ~type_:(K.Generic ("List", [ operation_type first ]))
        ~value:
          (K.Same_line
             (K.call (K.Name "listOf") (List.map operation (first :: rest))))
        "LIMITS_OPERATIONS";
    ]

let files ~types bus =
  Kotlin_sdk.written ~from_:Registry.file (fun () ->
      [ channels_file ~types bus; operations_file ~types bus ])
