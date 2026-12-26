(* What Swift says of each channel of the bus (channelFacts): every fact of
   its record, and the types those facts are of. *)

module S = Swift_syntax
module M = Models
module Registry = Bus.Registry
module Words = Bus.Fact_words

let doc = Text.wrapped ~lead:"/// " ~width:100
let paragraphs = Text.paragraphs ~lead:"  /// " ~width:100
let member_doc about = paragraphs [ Words about ]
let boolean = S.Named "Bool"

(* A fact that is one of a few values, as an enumeration. *)
type 'value words = { type_ : string; axis : 'value Words.axis }

let stream_kind = { type_ = "RecordStreamKind"; axis = Words.stream_kind }
let kind = { type_ = "ChannelKind"; axis = Words.kind }
let audience = { type_ = "ChannelAudience"; axis = Words.audience }
let effect_ = { type_ = "ChannelEffect"; axis = Words.effect_ }
let delivery = { type_ = "ChannelDelivery"; axis = Words.delivery }
let values = [ S.Named "Hashable"; S.Named "Sendable" ]

let enumeration ~about name cases =
  M.decl ~doc:(doc about) [ "public" ]
    (S.Enum
       {
         name;
         generics = [];
         inherits = values;
         layout = S.Lines;
         members =
           List.map
             (fun (case, about, value) ->
               M.decl ~doc:(paragraphs about) [] (S.Case { name = case; value }))
             cases;
       })

let words_type { type_; axis } =
  enumeration ~about:axis.about type_
    (List.map
       (fun value ->
         let { Words.wire; meaning } = axis.in_words value in
         (M.enum_case wire, [ Text.Words meaning ], S.Bare))
       axis.values)

let structure ~about name facts =
  M.decl ~doc:(doc about) [ "public" ]
    (S.Struct
       {
         name;
         generics = [];
         inherits = values;
         layout = S.Lines;
         members =
           List.map
             (fun (name, type_, about) ->
               M.decl ~doc:(member_doc about) [ "public" ]
                 (S.Property
                    { var = false; name; type_ = Some type_; value = None }))
             facts;
       })

let may_emit_type =
  let open Words.Emitters in
  enumeration ~about "MayEmit"
    [
      ("anyone", [ Words anyone ], S.Bare);
      ("role", [ Words role ], S.Associated [ (None, M.string_type) ]);
      ("nobody", [ Words nobody ], S.Bare);
    ]

let shape_type =
  let open Words.Shape in
  let component = S.Associated [ (Some "component", M.string_type) ] in
  enumeration
    ~about:(about ^ " Its type in Swift has the component's name.")
    "ChannelShape"
    [
      ("schema", [ Words schema ], component);
      ( "envelope",
        [ Words (envelope ^ " Its type is `ResponseEnvelope`.") ],
        component );
      ( "storedEvent",
        (let open Words.Stored_event in
         [
           Words stored_event;
           Items
             [
               "`payload`: " ^ payload;
               "`enriched`: " ^ enriched;
               "`stream`: " ^ stream;
             ];
         ]),
        S.Associated
          [
            (Some "payload", M.string_type);
            (Some "enriched", boolean);
            (Some "stream", S.Named "RecordStream");
          ] );
      ("void", [ Words void ], S.Bare);
      ("empty", [ Words empty ], S.Bare);
    ]

let types (bus : Registry.t) =
  let module W = Words.Channel in
  let one_of (words : _ words) = S.Optional (S.Named words.type_) in
  [
    structure
      ~about:(W.about ^ " What is absent is nil.")
      "ChannelFacts"
      [
        ("shape", S.Named "ChannelShape", W.shape);
        ("validate", S.Optional M.string_type, W.validate);
        ("kind", one_of kind, W.kind);
        ("audience", one_of audience, W.audience);
        ("effect", one_of effect_, W.effect_);
        ("inProcess", boolean, W.in_process);
        ("mayEmit", S.Named "MayEmit", W.may_emit);
        ("instrument", boolean, W.instrument bus.registry);
        ("delivery", one_of delivery, W.delivery);
        ("stamps", S.Generic ("Set", [ M.string_type ]), W.stamps bus.registry);
      ];
    shape_type;
    structure ~about:Words.Stream.about "RecordStream"
      [
        ("kind", S.Named stream_kind.type_, Words.Stream.kind);
        ("namedBy", S.Optional M.string_type, Words.Stream.named_by);
      ];
    words_type stream_kind;
    words_type kind;
    words_type audience;
    words_type effect_;
    words_type delivery;
    may_emit_type;
  ]

(* The writer's half of the census that codegen/test/groups.ml holds the
   record to Protocol's registry by, as Rust's [Facts] is: each pattern names
   every field of what it reads, and a field or a case the record gains fails
   this file's build until Swift prints it, or until it is bound to [_] with
   why Swift does not. *)
module Facts = struct
  [@@@ocaml.warning "@8@9@27"]

  let option f = function Some value -> f value | None -> S.Nil
  let string value = S.String value

  let word { axis; _ } value =
    S.Implicit_member (M.enum_case (axis.in_words value).Words.wire)

  let case name args = M.labelled (S.Implicit_member name) args

  let may_emit : May_emit.t -> S.expr = function
    | Anyone -> S.Implicit_member "anyone"
    | Role role -> case "role" [ { label = None; value = string role } ]
    | Nobody -> S.Implicit_member "nobody"

  let shape : Registry.shape -> S.expr = function
    | Schema { component } ->
        case "schema" [ M.arg "component" (string component) ]
    | Envelope { component } ->
        case "envelope" [ M.arg "component" (string component) ]
    | Stored_event { payload; enriched; stream = { kind; named_by } } ->
        case "storedEvent"
          [
            M.arg "payload" (string payload);
            M.arg "enriched" (S.Bool enriched);
            M.arg "stream"
              (M.labelled (M.name "RecordStream")
                 [
                   M.arg "kind" (word stream_kind kind);
                   M.arg "namedBy" (option string named_by);
                 ]);
          ]
    | Void -> S.Implicit_member "void"
    | Empty -> S.Implicit_member "empty"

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
       (* What either says of the channel itself is on its member of
            [Channels]. The rest is of a listing of the channels one to a
            line, and no Swift file has one. *)
       } :
        Registry.channel) =
    ( name,
      M.labelled (M.name "ChannelFacts")
        [
          M.arg "shape" (shape carries);
          M.arg "validate" (option string validate);
          M.arg "kind" (option (word kind) is);
          M.arg "audience" (option (word audience) hears);
          M.arg "effect" (option (word effect_) does);
          M.arg "inProcess" (S.Bool in_process);
          M.arg "mayEmit" (may_emit emitter);
          M.arg "instrument" (S.Bool instrument);
          M.arg "delivery" (option (word delivery) delivered);
          M.arg "stamps" (S.Array (S.Inline, List.map string stamps));
        ] )
end

(* A channel as a member of [Channels], typed by the [payload] a frame on it
   carries, with what the registry says of the channel itself. *)
let value (c : Registry.channel) ~payload =
  let type_ =
    if Registry.resource_scoped c then "ScopedChannel" else "Channel"
  in
  M.decl
    ~doc:(paragraphs (List.concat (Registry.about c)))
    [ "public"; "static" ]
    (S.Property
       {
         var = false;
         name = M.member_name c.name;
         type_ = Some (S.Generic (type_, [ payload ]));
         value =
           Some
             (M.labelled (S.Implicit_member "init")
                [ M.arg "name" (S.String c.name) ]);
       })
