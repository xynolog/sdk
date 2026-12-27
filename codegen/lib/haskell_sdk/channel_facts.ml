(* What Haskell says of each channel of the bus: every fact of its record, by
   its name, and the types those facts are of. A module of its own, which
   Xynolog.Channels exports, so that what reads a payload by its channel's
   name, which that module imports, reads the stamps from it. *)

module H = Haskell_syntax
module Registry = Bus.Registry
module Words = Bus.Fact_words

let module_name = "Xynolog.Internal.Generated.ChannelFacts"
let table = "channelFacts"
let lines text = Text.wrapped ~lead:"-- | " ~width:100 text

(* What the registry says of a channel, as its constructor's doc comment. An
   item of a list is a paragraph of its own: Haddock's printer writes a list's
   mark as the character it is. *)
let about c =
  Text.paragraphs ~lead:"  -- | " ~width:100
    (List.concat_map
       (function
         | Text.Words words -> [ Text.Words words ]
         | Items items -> List.map (fun item -> Text.Words item) items)
       (List.concat (Registry.about c)))

let text = H.T_name "Text"
let boolean = H.T_name "Bool"
let maybe type_ = H.T_apply ("Maybe", [ type_ ])

(* A fact that is one of a few values, as a type of a constructor each, named
   as the models' enumerations name theirs. *)
type 'value words = { type_ : string; axis : 'value Words.axis }

let stream_kind = { type_ = "RecordStreamKind"; axis = Words.stream_kind }
let kind = { type_ = "ChannelKind"; axis = Words.kind }
let audience = { type_ = "ChannelAudience"; axis = Words.audience }
let effect_ = { type_ = "ChannelEffect"; axis = Words.effect_ }
let delivery = { type_ = "ChannelDelivery"; axis = Words.delivery }
let constructor type_ value = type_ ^ Text.pascal value

let words_type { type_; axis } =
  H.data ~about:(lines axis.about)
    ~deriving:[ "Bounded"; "Enum"; "Eq"; "Ord"; "Show" ]
    type_
    (List.map
       (fun value ->
         let { Words.wire; meaning } = axis.in_words value in
         H.constructor ~about:(lines meaning) (constructor type_ wire))
       axis.values)

let structure ~about name facts =
  let field fact = H.field name fact in
  H.record ~about:(lines about) ~constructor:name ~deriving:[ "Eq"; "Show" ]
    ~documented:
      (List.map (fun (fact, _, about) -> (field fact, lines about)) facts)
    name
    (List.map (fun (fact, type_, _) -> (field fact, type_)) facts)

let may_emit = "MayEmit"
let shape = "ChannelShape"
let stored_event = "StoredEventShape"
let stream = "RecordStream"
let facts = "ChannelFacts"

let may_emit_type =
  let module W = Words.Emitters in
  H.data ~about:(lines W.about) ~deriving:[ "Eq"; "Show" ] may_emit
    [
      H.constructor ~about:(lines W.anyone) (constructor may_emit "anyone");
      H.constructor ~about:(lines W.role) ~fields:[ text ]
        (constructor may_emit "role");
      H.constructor ~about:(lines W.nobody) (constructor may_emit "nobody");
    ]

let shape_type =
  let module W = Words.Shape in
  H.data
    ~about:
      (lines (W.about ^ " Its type in Xynolog.Types has the component's name."))
    ~deriving:[ "Eq"; "Show" ] shape
    [
      H.constructor ~about:(lines W.schema) ~fields:[ text ]
        (constructor shape "schema");
      H.constructor
        ~about:
          (lines
             (W.envelope
            ^ " Its type's name is the component's, with BusEnvelope after it."
             ))
        ~fields:[ text ]
        (constructor shape "envelope");
      H.constructor ~about:(lines W.stored_event)
        ~fields:[ H.T_name stored_event ]
        (constructor shape "storedEvent");
      H.constructor ~about:(lines W.void) (constructor shape "void");
      H.constructor ~about:(lines W.empty) (constructor shape "empty");
    ]

let types (bus : Registry.t) =
  let module W = Words.Channel in
  let module E = Words.Stored_event in
  let one_of (words : _ words) = maybe (H.T_name words.type_) in
  [
    structure
      ~about:(W.about ^ " What is absent is Nothing.")
      facts
      [
        ("shape", H.T_name shape, W.shape);
        ("validate", maybe text, W.validate);
        ("kind", one_of kind, W.kind);
        ("audience", one_of audience, W.audience);
        ("effect", one_of effect_, W.effect_);
        ("inProcess", boolean, W.in_process);
        ("mayEmit", H.T_name may_emit, W.may_emit);
        ("instrument", boolean, W.instrument bus.registry);
        ("delivery", one_of delivery, W.delivery);
        ("stamps", H.T_list text, W.stamps bus.registry);
      ];
    shape_type;
    structure ~about:Words.Shape.stored_event stored_event
      [
        ("payload", text, E.payload);
        ("enriched", boolean, E.enriched);
        ("stream", H.T_name stream, E.stream);
      ];
    structure ~about:Words.Stream.about stream
      [
        ("kind", H.T_name stream_kind.type_, Words.Stream.kind);
        ("namedBy", maybe text, Words.Stream.named_by);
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
   this file's build until Haskell prints it, or until it is bound to [_] with
   why Haskell does not. *)
module Facts = struct
  [@@@ocaml.warning "@8@9@27"]

  let option f = function
    | Some value -> H.Apply (Name "Just", [ f value ])
    | None -> Name "Nothing"

  let string value = H.Str value
  let bool value = H.Name (if value then "True" else "False")

  let word { type_; axis } value =
    H.Name (constructor type_ (axis.in_words value).Words.wire)

  let record name facts =
    H.Construct (name, List.map (fun (fact, e) -> (H.field name fact, e)) facts)

  let who_may_emit : May_emit.t -> H.expr = function
    | Anyone -> Name (constructor may_emit "anyone")
    | Role role -> Apply (Name (constructor may_emit "role"), [ string role ])
    | Nobody -> Name (constructor may_emit "nobody")

  let carries : Registry.shape -> H.expr = function
    | Schema { component } ->
        Apply (Name (constructor shape "schema"), [ string component ])
    | Envelope { component } ->
        Apply (Name (constructor shape "envelope"), [ string component ])
    | Stored_event { payload; enriched; stream = { kind; named_by } } ->
        Apply
          ( Name (constructor shape "storedEvent"),
            [
              record stored_event
                [
                  ("payload", string payload);
                  ("enriched", bool enriched);
                  ( "stream",
                    record stream
                      [
                        ("kind", word stream_kind kind);
                        ("namedBy", option string named_by);
                      ] );
                ];
            ] )
    | Void -> Name (constructor shape "void")
    | Empty -> Name (constructor shape "empty")

  (* A channel's name, by which the table gives its facts, and those facts. *)
  let row
      ({
         name;
         shape;
         validate;
         kind = is;
         audience = hears;
         effect_ = does;
         in_process;
         may_emit;
         instrument;
         delivery = delivered;
         stamps;
         docs = _;
         schema_docs = _;
       (* What either says of the channel itself is on its constructor of
            [Channel]. The rest is of a listing of the channels one to a
            line, and no Haskell module has one. *)
       } :
        Registry.channel) =
    H.Tuple
      [
        string name;
        record facts
          [
            ("shape", carries shape);
            ("validate", option string validate);
            ("kind", option (word kind) is);
            ("audience", option (word audience) hears);
            ("effect", option (word effect_) does);
            ("inProcess", bool in_process);
            ("mayEmit", who_may_emit may_emit);
            ("instrument", bool instrument);
            ("delivery", option (word delivery) delivered);
            ("stamps", List (List.map string stamps));
          ];
      ]
end

let file ~banner (bus : Registry.t) =
  {
    H.banner;
    extensions = [ "OverloadedStrings" ];
    name = module_name;
    imports =
      [
        H.import "Data.Map.Strict" ~qualified:"Map";
        H.import "Data.Text" ~items:[ Plain "Text" ];
      ];
    body =
      types bus
      @ [
          H.value
            ~about:[ "Every channel's facts, by its name." ]
            table
            (T_apply ("Map.Map", [ text; H.T_name facts ]))
            (Rows ("Map.fromList", List.map Facts.row bus.channels));
        ];
  }
