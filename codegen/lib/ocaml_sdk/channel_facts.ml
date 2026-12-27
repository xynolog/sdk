(* What the OCaml SDK says of each channel of the bus: every fact of its
   record, and the types those facts are of. Bus_modules prints the types into
   Xynolog.Bus_registry, and each channel's facts into its value there. *)

module O = Ocaml_syntax
module Registry = Bus.Registry
module Words = Bus.Fact_words

let string = O.type_ "string"
let boolean = O.type_ "bool"
let option type_ = O.type_ "option" ~args:[ type_ ]
let list type_ = O.type_ "list" ~args:[ type_ ]
let facts = "channel_facts"

(* What the registry says of a channel, as the doc comment of its value: a
   paragraph is a paragraph of it, and an item of a list one of its own. *)
let about c =
  match
    List.concat_map
      (function Text.Words words -> [ words ] | Items items -> items)
      (List.concat (Registry.about c))
  with
  | [] -> None
  | paragraphs -> Some (String.concat "\n\n" paragraphs)

(* A fact that is one of a few values, as a variant of a constructor each. *)
type 'value words = { type_ : string; axis : 'value Words.axis }

let stream_kind = { type_ = "record_stream_kind"; axis = Words.stream_kind }
let kind = { type_ = "channel_kind"; axis = Words.kind }
let audience = { type_ = "channel_audience"; axis = Words.audience }
let effect_ = { type_ = "channel_effect"; axis = Words.effect_ }
let delivery = { type_ = "channel_delivery"; axis = Words.delivery }
let constructor = String.capitalize_ascii

(* The types, each with its doc comment and its fields' and constructors' own
   where they are [documented], as an interface has them and its
   implementation does not say again. *)
let types ~documented (bus : Registry.t) =
  let said text = if documented then Some text else None in
  let named facts = List.map (fun (fact, type_, _) -> (fact, type_)) facts in
  let documented facts =
    if documented then List.map (fun (fact, _, about) -> (fact, about)) facts
    else []
  in
  let words_type { type_; axis } =
    O.type_declaration ?about:(said axis.Words.about) type_
      (Variant
         (List.map
            (fun value ->
              let { Words.wire; meaning } = axis.in_words value in
              O.constructor ?about:(said meaning) (constructor wire))
            axis.values))
  in
  let structure ~about name facts =
    O.type_declaration ?about:(said about) ~documented:(documented facts) name
      (Record (named facts))
  in
  let one_of (words : _ words) = option (O.type_ words.type_) in
  let stream_type =
    let module W = Words.Stream in
    structure ~about:W.about "record_stream"
      [
        ("kind", O.type_ stream_kind.type_, W.kind);
        ("named_by", option string, W.named_by);
      ]
  in
  let shape_type =
    let module W = Words.Shape in
    let module E = Words.Stored_event in
    let carrying ~about name facts =
      O.record_constructor ?about:(said about) ~documented:(documented facts)
        name (named facts)
    in
    let of_component ~about name =
      O.record_constructor ?about:(said about) name [ ("component", string) ]
    in
    O.type_declaration ?about:(said W.about) "channel_shape"
      (Variant
         [
           of_component ~about:W.schema "Schema";
           of_component ~about:W.envelope "Envelope";
           carrying ~about:W.stored_event "Stored_event"
             [
               ("payload", string, E.payload);
               ("enriched", boolean, E.enriched);
               ("stream", O.type_ "record_stream", E.stream);
             ];
           O.constructor ?about:(said W.void) "Void";
           O.constructor ?about:(said W.empty) "Empty";
         ])
  in
  let may_emit_type =
    let module W = Words.Emitters in
    O.type_declaration ?about:(said W.about) "may_emit"
      (Variant
         [
           O.constructor ?about:(said W.anyone) "Anyone";
           O.constructor ?about:(said W.role) "Role" ~args:[ string ];
           O.constructor ?about:(said W.nobody) "Nobody";
         ])
  in
  let facts_type =
    let module W = Words.Channel in
    structure
      ~about:(W.about ^ " What is absent is None.")
      facts
      [
        ("shape", O.type_ "channel_shape", W.shape);
        ("validate", option string, W.validate);
        ("kind", one_of kind, W.kind);
        ("audience", one_of audience, W.audience);
        ("effect_", one_of effect_, W.effect_);
        ("in_process", boolean, W.in_process);
        ("may_emit", O.type_ "may_emit", W.may_emit);
        ("instrument", boolean, W.instrument bus.registry);
        ("delivery", one_of delivery, W.delivery);
        ("stamps", list string, W.stamps bus.registry);
      ]
  in
  [
    words_type stream_kind;
    stream_type;
    shape_type;
    words_type kind;
    words_type audience;
    words_type effect_;
    words_type delivery;
    may_emit_type;
    facts_type;
  ]

(* The writer's half of the census that codegen/test/groups.ml holds the
   record to Protocol's registry by, as Rust's [Facts] is: each pattern names
   every field of what it reads, and a field or a case the record gains fails
   this file's build until OCaml prints it, or until it is bound to [_] with
   why OCaml does not. *)
module Facts = struct
  [@@@ocaml.warning "@8@9@27"]

  let maybe f = function Some value -> O.some (f value) | None -> O.none

  let word { axis; _ } value =
    O.construct (constructor (axis.in_words value).Words.wire)

  let who_may_emit : May_emit.t -> Parsetree.expression = function
    | Anyone -> O.construct "Anyone"
    | Role role -> O.construct "Role" ~arg:(O.string role)
    | Nobody -> O.construct "Nobody"

  let carries : Registry.shape -> Parsetree.expression = function
    | Schema { component } ->
        O.construct "Schema"
          ~arg:(O.record [ ("component", O.string component) ])
    | Envelope { component } ->
        O.construct "Envelope"
          ~arg:(O.record [ ("component", O.string component) ])
    | Stored_event { payload; enriched; stream = { kind; named_by } } ->
        O.construct "Stored_event"
          ~arg:
            (O.record
               [
                 ("payload", O.string payload);
                 ("enriched", O.bool enriched);
                 ( "stream",
                   O.record
                     [
                       ("kind", word stream_kind kind);
                       ("named_by", maybe O.string named_by);
                     ] );
               ])
    | Void -> O.construct "Void"
    | Empty -> O.construct "Empty"

  (* A channel's name, and its facts. *)
  let of_channel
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
       (* What either says of the channel itself is on its value in
            [Channels]. The rest is of a listing of the channels one to a
            line, and no OCaml module has one. *)
       } :
        Registry.channel) =
    ( name,
      O.record
        [
          ("shape", carries shape);
          ("validate", maybe O.string validate);
          ("kind", maybe (word kind) is);
          ("audience", maybe (word audience) hears);
          ("effect_", maybe (word effect_) does);
          ("in_process", O.bool in_process);
          ("may_emit", who_may_emit may_emit);
          ("instrument", O.bool instrument);
          ("delivery", maybe (word delivery) delivered);
          ("stamps", O.list (List.map O.string stamps));
        ] )
end
