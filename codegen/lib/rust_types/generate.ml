(* Rust types from Protocol's schemas as [Typing] reads them: a struct per
   object, an enum per string enumeration, an untagged enum per union, a
   newtype per schema whose value is a text, a number, a list or a map, a
   type of its own per kind of id, a field per member, optional where the
   schema does not require it. It spells what [Typing] decides, and refuses
   a form Rust has no spelling for, so a schema that grows a new shape stops
   the run rather than generating something wrong.

   Every type written for a schema of the generation names that schema
   ([Schema::NAME]), so code that needs a type's schema
   takes it from the type, and a type with none does not compile there. A
   type with no wire form ([Typing.has_wire_form]) names none, and serde
   neither reads nor writes it. The SDK's own error is an
   [Arc<dyn Error + Send + Sync>], as each observer of a failure shares it,
   a read-once stream is a [BoxStream] of [Bytes], and bytes opened afresh
   are a struct of what opens them as that stream and their length, or,
   where the host may hold them, an enum of that, [Produced], and [Held], a
   file's path.

   A union is written untagged, and decoded by what each member admits as
   [Typing] states it (its [MEMBERS], which types.rs's [union!] reads): a
   value is the one member that admits it, or, none admitting it, the one its
   kind and the values it states name, refused for what is wrong with it as
   that member. A generic union is the exception: an enum serde reads by the
   property it is told apart by ([tagged]). A union whose members only a
   pattern tells apart is refused,
   since nothing reads a pattern there. A member's one value of a property
   its union is told apart by is its own to state: [new] sets it and takes
   the rest. A union told apart so that
   a generation names ([accessors]) says which value of the string
   enumeration the property names its member states, and a member's value
   that is none of the enumeration's is refused. What the schema says that a
   type cannot (a pattern, a length, a bound) is the validators' to hold at
   the boundary, before a value is decoded. A kind of id is the exception:
   its pattern is written as the rule its only constructor holds a value to
   (rust/sdk/src/types.rs's [Rule]), and decoding goes through that
   constructor, so a value of the type has always passed its rule. *)

module R = Rust_syntax
module T = Typing

let refuse = Definitions.refuse
let empty_object = "EmptyObject"

(* The names the SDK's own code gives what every generation shares
   (rust/sdk/src/types.rs): no schema may have one. *)
let invalid_identifier = "InvalidIdentifier"
let schema_trait = "Schema"

let own_names =
  [
    invalid_identifier;
    schema_trait;
    "Rule";
    "Signature";
    "Kind";
    "Literal";
    "Found";
  ]

let ty name = R.Named ([ name ], [])
let string_ty = ty "String"
let generic name args = R.Named ([ name ], args)
let path segments = R.Path segments
let lines text = String.split_on_char '\n' text

(* A description as doc lines, as Rust's [str::lines] reads it. *)
let doc_of description =
  match description with
  | None -> []
  | Some d ->
      let d =
        if String.ends_with ~suffix:"\n" d then
          String.sub d 0 (String.length d - 1)
        else d
      in
      List.map
        (fun l ->
          if String.ends_with ~suffix:"\r" l then
            String.sub l 0 (String.length l - 1)
          else l)
        (lines d)

let describe description = doc_of description

(* An integer's type: the narrowest its bounds allow of [u16], [u64] and
   [i64]. *)
let integer ~minimum ~maximum =
  let int = function
    | Some f when Float.is_integer f -> Some (int_of_float f)
    | _ -> None
  in
  match (int minimum, int maximum) with
  | Some min, Some max when min >= 0 && max <= 65535 -> "u16"
  | Some min, _ when min >= 0 -> "u64"
  | _ -> "i64"

let integer_ty ~minimum ~maximum = ty (integer ~minimum ~maximum)

let derive paths =
  R.List
    ( [ "derive" ],
      List.map
        (fun p ->
          R.Word (String.split_on_char ':' p |> List.filter (( <> ) "")))
        paths )

let serde metas = R.List ([ "serde" ], metas)

(* Whether a type, that of [what], holds a JSON number. A number is written
   by rust/sdk/src/json_number.rs, which writes one alone, in an [Option] and
   in a [Vec]; held in anything else it would be written as serde writes an
   [f64], so it is refused. *)
let rec holds_number what = function
  | R.Named ([ "f64" ], []) -> true
  | R.Named ([ ("Option" | "Vec") ], [ held ]) -> holds_number what held
  | R.Named (_, args) ->
      if List.exists (holds_number what) args then
        refuse "%s: a number in what json_number does not write" what;
      false
  | _ -> false

let number_writer = "crate::json_number::write"

(* The attribute that writes the numbers a field of type [t] holds: a whole
   one below 2^53 as an integer, as every Xynolog SDK writes it, and any
   other as serde writes an [f64]. *)
let numbers_written what t =
  if holds_number what t then
    [ serde [ R.Name_value ("serialize_with", R.Str number_writer) ] ]
  else []

(* [items] a blank line apart, but for calls of the type macros, which are
   one block of lines. *)
let rec blank_between = function
  | [] -> []
  | (R.Macro_item _ as call) :: (R.Macro_item _ :: _ as rest) ->
      call :: blank_between rest
  | item :: rest -> item :: R.Blank :: blank_between rest

let impl ?(generics = []) ?trait_ for_ items =
  R.Impl { generics; trait_; for_; items }

(* A kind of id's pattern as the rule a value is held to: anchored at both
   ends, text every value begins with, and then one set of characters a
   stated number of times. Any other pattern is refused rather than link a
   regular-expression engine into every client for a few rules. *)
module Rule = struct
  type t = {
    prefix : string;
    admitted : (Uchar.t * Uchar.t) list;
        (** The code points admitted after the prefix, as ranges: [\S] is every
            one but Ecma_classes.white_space, ECMA-262's. *)
    least : int;
    most : int option;
  }

  let point c = Uchar.of_char c

  let set text =
    if
      text = ""
      || text.[0] = '^'
      || String.exists (fun c -> c = '\\' || c = '[' || c = '\'') text
    then None
    else
      let n = String.length text in
      let rec go at acc =
        if at >= n then Some (List.rev acc)
        else if at + 2 < n && text.[at + 1] = '-' then
          go (at + 3) ((point text.[at], point text.[at + 2]) :: acc)
        else go (at + 1) ((point text.[at], point text.[at]) :: acc)
      in
      go 0 []

  let of_pattern pattern =
    let ( let* ) = Option.bind in
    let n = String.length pattern in
    let* body =
      if n >= 2 && pattern.[0] = '^' && pattern.[n - 1] = '$' then
        Some (String.sub pattern 1 (n - 2))
      else None
    in
    let* set_at =
      match (String.index_opt body '[', String.index_opt body '\\') with
      | Some a, Some b -> Some (min a b)
      | Some a, None | None, Some a -> Some a
      | None, None -> None
    in
    let prefix = String.sub body 0 set_at in
    let rest = String.sub body set_at (String.length body - set_at) in
    if String.exists (fun c -> String.contains ".|?*+(){}^$]" c) prefix then
      None
    else
      let* admitted, times =
        if String.starts_with ~prefix:"\\S" rest then
          Some
            ( List.map
                (fun (low, high) -> (Uchar.of_int low, Uchar.of_int high))
                (Ecma_classes.complement Ecma_classes.white_space),
              String.sub rest 2 (String.length rest - 2) )
        else if String.starts_with ~prefix:"[" rest then
          let* close = String.index_opt rest ']' in
          let* chars = set (String.sub rest 1 (close - 1)) in
          Some
            (chars, String.sub rest (close + 1) (String.length rest - close - 1))
        else None
      in
      let* least, most =
        match times with
        | "+" -> Some (1, None)
        | "*" -> Some (0, None)
        | _ -> (
            let m = String.length times in
            let* bounds =
              if m >= 2 && times.[0] = '{' && times.[m - 1] = '}' then
                Some (String.sub times 1 (m - 2))
              else None
            in
            match String.index_opt bounds ',' with
            | Some comma -> (
                let* least = int_of_string_opt (String.sub bounds 0 comma) in
                match
                  String.sub bounds (comma + 1)
                    (String.length bounds - comma - 1)
                with
                | "" -> Some (least, None)
                | most ->
                    let* most = int_of_string_opt most in
                    Some (least, Some most))
            | None ->
                let* exactly = int_of_string_opt bounds in
                Some (exactly, Some exactly))
      in
      Some { prefix; admitted; least; most }

  let expr r =
    R.Struct
      ( [ "Rule" ],
        [
          ("prefix", R.Str r.prefix);
          ( "admitted",
            R.Ref_of
              (R.Array
                 (List.map
                    (fun (a, b) -> R.Tuple [ R.Char a; R.Char b ])
                    r.admitted)) );
          ("least", R.Int r.least);
          ( "most",
            match r.most with
            | None -> R.p "None"
            | Some m -> R.call "Some" [ R.Int m ] );
        ],
        None )
end

type state = {
  typing : T.t;
  accessors : string list;
      (** The unions told apart by a property whose crate reads it: each is
          given a [pub(crate)] method, named as the property is, saying which
          value of the string enumeration the property names its member states.
      *)
  written : (string, R.item list) Hashtbl.t;
      (** Every type written, by name, so a schema reached twice is written
          once. *)
  held : string list;
      (** The schemas the Required table holds a value to, by their names. *)
}

(* A value a schema states, as types.rs's [Literal] holds it. *)
let literal (l : Schema.literal) =
  match l with
  | Schema.String_literal s -> R.call "Literal::Text" [ R.Str s ]
  | Schema.Int_literal n -> R.call "Literal::Integer" [ R.Int n ]
  | Schema.Bool_literal b -> R.call "Literal::Boolean" [ R.Bool b ]

let literals ls = R.Ref_of (R.Array (List.map literal ls))
let words ws = R.Ref_of (R.Array (List.map (fun w -> R.Str w) ws))
let stated = function Some e -> R.call "Some" [ e ] | None -> R.p "None"

(* What a member of a union admits, as types.rs's [Signature] holds it. *)
let signature (s : T.signature) =
  let kind =
    match s.kind with
    | T.Text_kind -> "Text"
    | T.Integer_kind -> "Integer"
    | T.Number_kind -> "Number"
    | T.Boolean_kind -> "Boolean"
    | T.List_kind -> "List"
    | T.Object_kind -> "Object"
    | T.Null_kind -> "Null"
    | T.Any_kind -> "Any"
  in
  R.Struct
    ( [ "Signature" ],
      [
        ("kind", R.p ("Kind::" ^ kind));
        ("required", words s.required);
        ("allowed", stated (Option.map words s.allowed));
        ( "fixed",
          R.Ref_of
            (R.Array
               (List.map
                  (fun (p, vs) -> R.Tuple [ R.Str p; literals vs ])
                  s.fixed)) );
        ("values", stated (Option.map literals s.values));
      ],
      None )

let shape what = refuse "%s: a schema shape the generator does not know" what

(* The SDK's own error, as every observer of a failure shares it. *)
let sdk_error =
  R.named
    ~args:[ R.Dyn [ R.named "std::error::Error"; ty "Send"; ty "Sync" ] ]
    "std::sync::Arc"

(* Bytes read once, in order, as they arrive: each piece, or the transport's
   failure. *)
let stream =
  R.named
    ~args:
      [
        R.Lifetime "'static";
        generic "Result"
          [ R.named "bytes::Bytes"; R.named "crate::errors::TransportError" ];
      ]
    "futures_core::stream::BoxStream"

(* [name] of [parameters], each passed as itself. *)
let of_parameters name (parameters : T.parameter list) =
  generic name (List.map (fun (p : T.parameter) -> ty p.name) parameters)

(* Type parameters, each unbounded: Rust bounds a type parameter by a trait,
   and the schema a value of one always is, is no trait. *)
let type_params (parameters : T.parameter list) =
  List.map (fun (p : T.parameter) -> R.Type_param (p.name, [])) parameters

(* [name] where a type refers to it, declared: never a generic one, which no
   schema refers to without its arguments. *)
let rec named st name =
  declare_named st name;
  if (st.typing.find name).parameters <> [] then
    refuse "%s is generic, and named with no type arguments" name;
  ty name

and declare_named st name =
  if not (Hashtbl.mem st.written name) then (
    let d = st.typing.find name in
    Hashtbl.replace st.written name [];
    let wire = T.has_wire_form st.typing (T.Named name) in
    let items =
      declaration st name ~parameters:d.parameters ~wire d.form
        (describe d.node_description)
    in
    let items =
      if not wire then items
      else
        let calls_before =
          match List.rev items with
          | R.Blank :: (R.Macro_item _ :: _ as before) -> List.rev before
          | _ -> items
        in
        calls_before
        @
        match d.parameters with
        | [] ->
            R.Macro_item ("schema", [ R.p name ])
            ::
            (if List.mem name st.held then
               [ R.Macro_item ("held", [ R.p name ]) ]
             else [])
        | parameters ->
            impl ~generics:(type_params parameters)
              ~trait_:(R.named "crate::types::Schema")
              (of_parameters name parameters)
              [
                R.I_const
                  {
                    doc = [];
                    vis = Private;
                    name = "NAME";
                    ty = R.static_str;
                    value = Some (R.Str name);
                  };
              ]
            :: R.Blank
            ::
            (if List.mem name st.held then
               [
                 impl ~generics:(type_params parameters)
                   ~trait_:(R.named "crate::required::Held")
                   (of_parameters name parameters)
                   [
                     R.I_fn
                       (R.fn_ "fault_in"
                          ~params:
                            [
                              R.Param
                                ( "value",
                                  R.Mut_ref (R.named "serde_json::Value") );
                            ]
                          ~ret:(generic "Option" [ ty "Fault" ])
                          [
                            R.Tail
                              (R.Call
                                 ( path [ "crate"; "required"; "fault_of" ],
                                   [
                                     R.Call
                                       ( path [ "crate"; "required"; "schema" ],
                                         [ R.Str name ] );
                                     R.p "value";
                                   ] ));
                          ]);
                   ];
                 R.Blank;
               ]
             else [])
    in
    Hashtbl.replace st.written name items)

(* A type of its own written in place, declared by the name [Typing] gives
   it. *)
and declared st (i : T.inline) =
  Hashtbl.replace st.written i.name
    (declaration st i.name ~parameters:i.parameters
       ~wire:(T.has_wire_form st.typing (T.Inline i))
       i.form
       (describe i.node_description));
  of_parameters i.name i.parameters

and empty st =
  if not (Hashtbl.mem st.written empty_object) then
    Hashtbl.replace st.written empty_object
      [
        R.Struct_def
          {
            doc = [ "An object with no properties." ];
            attrs =
              [
                derive
                  [
                    "Debug";
                    "Clone";
                    "Copy";
                    "PartialEq";
                    "Eq";
                    "Default";
                    "serde::Deserialize";
                    "serde::Serialize";
                  ];
                serde [ R.Word [ "deny_unknown_fields" ] ];
              ];
            vis = Pub;
            name = empty_object;
            generics = [];
            body = Fields [];
          };
      ];
  ty empty_object

(* The Rust type of a value of [ty], [what] holding it. *)
and type_of st what (ty_ : T.ty) =
  match ty_ with
  | T.Named name -> named st name
  | T.Parameter p -> ty p.name
  | T.Sdk_error -> sdk_error
  | T.Stream -> stream
  | T.Source _ -> refuse "%s: a source of bytes written in place" what
  | T.Any -> R.named "serde_json::Value"
  | T.Nullable inner -> type_of st what inner
  | T.Inline i -> in_place st what i
  | T.Scalar (T.Text { binary = true; _ }) -> R.named "bytes::Bytes"
  | T.Scalar (T.Text _) -> string_ty
  | T.Scalar (T.Code [ vocabulary ]) ->
      R.named ("crate::errors::" ^ snd (Code_names.named vocabulary))
  | T.Scalar (T.Code vocabularies) ->
      refuse
        "%s: a code of several vocabularies (%s), which this writer does not \
         write"
        what
        (String.concat ", " vocabularies)
  | T.Scalar T.Boolean -> ty "bool"
  | T.Scalar T.Number -> ty "f64"
  | T.Scalar (T.Integer { minimum; maximum }) -> integer_ty ~minimum ~maximum
  | T.Null -> refuse "%s: null alone" what
  | T.List items -> generic "Vec" [ type_of st what items ]
  | T.Nothing -> shape what

and in_place st what (i : T.inline) =
  match (i.form, i.composition) with
  | _, Some _ | T.Record _, None -> declared st i
  | T.Union u, None ->
      if Deviations.text_union u then string_ty else declared st i
  | T.Enum { base = Some _; _ }, None -> declared st i
  | T.Empty _, None when Deviations.closed_empty_named i.form -> declared st i
  | (T.Empty _ as form), None when T.holds_none form -> empty st
  | T.Empty _, None ->
      R.named ~args:[ string_ty; R.named "serde_json::Value" ] "serde_json::Map"
  | T.Map { key; value }, None -> map_of st what key value
  | (T.Enum { base = None; _ } | T.Alias _ | T.Identifier _ | T.Json), None ->
      shape what

and declaration st name ~parameters ~wire (form : T.form) doc =
  (* A schema whose value is a value of another type
     ([Typing.holds_another]) is a type of its own that holds it, so a value
     of it is held to its own schema, which the table must state; one that is
     never JSON, a read-once stream, states nothing to hold it to, and is the
     type it names. *)
  let holding held =
    if not (List.mem name st.held) then
      refuse
        "%s holds a value of another type, and the table holds no value to it"
        name
    else if List.mem name (T.keys st.typing) then
      refuse "%s holds a value of another type, and keys a map" name
    else newtype name held doc
  in
  let alias held = [ R.Type_alias { doc; vis = Pub; name; ty = held } ] in
  match form with
  | T.Record { members; rest } ->
      structure st name ~parameters ~wire members rest doc
  | T.Union u when parameters <> [] -> tagged st name ~parameters ~wire u doc
  | _ when parameters <> [] ->
      refuse "%s: a generic schema other than a struct of members" name
  | T.Union u -> union_declaration st name u doc
  | T.Enum { base = Some (T.Text _); values; docs } ->
      enumeration name
        (List.map
           (function
             | Schema.String_literal v -> v
             | _ -> refuse "%s: an enum value is not a string" name)
           values)
        docs doc
  | T.Enum
      {
        base = Some (T.Integer { minimum; maximum });
        values = [ Schema.Int_literal n ];
        _;
      } ->
      constant name (integer ~minimum ~maximum) (R.Int n) doc
  | T.Enum { base = Some T.Boolean; values = [ Schema.Bool_literal b ]; _ } ->
      constant name "bool" (R.Bool b) doc
  | T.Enum _ ->
      refuse
        "%s: only an enumeration of strings, or one integer or boolean, is \
         generated"
        name
  | T.Identifier { pattern } -> identifier name pattern doc
  | form when Option.is_some (T.several_vocabularies form) ->
      several_codes name (Option.get (T.several_vocabularies form)) doc
  | T.Alias held when T.holds_another st.typing name ->
      holding (type_of st name held)
  | T.Map { key; value } when T.holds_another st.typing name ->
      holding (map_of st name key value)
  | T.Alias ((T.Scalar _ | T.List _ | T.Stream) as held) when not wire ->
      alias (type_of st name held)
  | T.Map { key; value } when not wire -> alias (map_of st name key value)
  | T.Map _ -> refuse "%s: a map that holds no value of another type" name
  | T.Alias (T.Source { held }) -> source st name ~held doc
  | T.Empty { rest; _ } -> structure st name ~parameters:[] ~wire [] rest doc
  | T.Alias _ | T.Json -> shape name

(* Bytes an upload sends. Produced bytes are what opens them afresh for
   each sending, each opening the generation's one stream of bytes, released
   when it is dropped, and their length when it is stated. Where its schema
   says the host may hold them, they are the one or the other: produced, or
   held, the path of a file the host holds, which the SDK opens and reads for
   each sending. A function is neither shown nor compared, so it derives
   Clone alone, which its holders share. *)
and source st name ~held doc =
  let opened =
    match
      List.filter
        (fun n ->
          match (st.typing.find n).form with
          | T.Alias T.Stream -> true
          | _ -> false)
        st.typing.names
    with
    | [ stream ] -> named st stream
    | streams ->
        refuse "%s: its openings are the one stream of bytes, and %d are" name
          (List.length streams)
  in
  let produced ~vis =
    [
      R.field ~vis
        ~doc:
          [
            "Opens the bytes from the first: each call gives a stream of its \
             own.";
          ]
        "open"
        (R.named
           ~args:
             [ R.Dyn [ R.Fn_trait ([], Some opened); ty "Send"; ty "Sync" ] ]
           "std::sync::Arc");
      R.field ~vis
        ~doc:[ "How many bytes each opening gives, when it is known." ]
        "length"
        (generic "Option" [ ty "u64" ]);
    ]
  in
  let attrs = [ derive [ "Clone" ] ] in
  if held then
    [
      R.Enum
        {
          doc;
          attrs;
          vis = Pub;
          name;
          generics = [];
          variants =
            [
              R.variant
                ~doc:
                  [
                    "Bytes the host holds: the file at this path, which the \
                     SDK opens and reads, from the first byte, each time they \
                     are sent. Their length is its size as the upload begins.";
                  ]
                ~body:(R.Tuple_fields [ R.named "std::path::PathBuf" ])
                "Held";
              R.variant
                ~doc:
                  [
                    "Bytes the SDK opens and reads, from the first byte, each \
                     time they are sent.";
                  ]
                ~body:(R.Fields (produced ~vis:R.Private))
                "Produced";
            ];
        };
    ]
  else
    [
      R.Struct_def
        {
          doc;
          attrs;
          vis = Pub;
          name;
          generics = [];
          body = Fields (produced ~vis:R.Pub);
        };
    ]

(* A type of its own that holds a value of [held], written and read as that
   value: ordered as a kind of id is where its value is text, an integer, a
   boolean or bytes, so one can key a map. *)
and newtype name held doc =
  if holds_number name held then
    refuse
      "%s: a number held as a type of its own, which json_number does not write"
      name;
  let copied =
    match held with
    | R.Named ([ ("u16" | "u64" | "i64" | "bool") ], []) -> [ "Copy" ]
    | _ -> []
  in
  let ordered =
    match held with
    | R.Named
        ( ( [ ("String" | "u16" | "u64" | "i64" | "bool") ]
          | [ "bytes"; "Bytes" ] ),
          [] ) ->
        [ "PartialOrd"; "Ord" ]
    | _ -> []
  in
  [
    R.Struct_def
      {
        doc;
        attrs =
          [
            derive
              ([ "Debug"; "Clone" ] @ copied @ [ "PartialEq" ] @ ordered
              @ [ "serde::Deserialize"; "serde::Serialize" ]);
            serde
              (match held with
              | R.Named ([ "bytes"; "Bytes" ], []) ->
                  (* Bytes are held in JSON as their text, which
                     binary_text.rs reads and writes. *)
                  [
                    R.Name_value ("try_from", R.Str "String");
                    R.Name_value ("into", R.Str "String");
                  ]
              | _ -> [ R.Word [ "transparent" ] ]);
          ];
        vis = Pub;
        name;
        generics = [];
        body = Newtype held;
      };
    R.Blank;
  ]

(* A map, each of its keys a [key] (text, where it says none), of what
   [value] admits. *)
and map_of st what key value =
  R.named
    ~args:
      [
        (match key with
        | Some key -> type_of st (what ^ ".key") key
        | None -> string_ty);
        type_of st what value;
      ]
    "std::collections::BTreeMap"

(* A schema of one integer or boolean: a type of no value of its own, which
   types.rs's [constant!] writes as that one and reads from it alone. *)
and constant name kind value doc =
  [
    R.Unit_struct
      {
        doc;
        attrs =
          [
            derive
              [
                "Debug";
                "Clone";
                "Copy";
                "Default";
                "PartialEq";
                "Eq";
                "PartialOrd";
                "Ord";
                "Hash";
              ];
          ];
        vis = Pub;
        name;
      };
    R.Blank;
    R.Macro_item ("constant", [ R.p name; R.p kind; value ]);
  ]

and enumeration name values docs doc =
  let variants = List.map (fun v -> (v, Naming.variant v)) values in
  List.iteri
    (fun i (_, variant) ->
      if
        List.exists
          (fun (_, v) -> v = variant)
          (List.filteri (fun j _ -> j < i) variants)
      then
        refuse "%s: two enum values would both be the variant %s" name variant)
    variants;
  blank_between
    [
      R.Enum
        {
          doc;
          attrs =
            [
              derive
                [
                  "Debug";
                  "Clone";
                  "Copy";
                  "PartialEq";
                  "Eq";
                  "PartialOrd";
                  "Ord";
                  "Hash";
                  "serde::Deserialize";
                  "serde::Serialize";
                ];
            ];
          vis = Pub;
          name;
          generics = [];
          variants =
            List.mapi
              (fun i (value, variant) ->
                R.variant
                  ~doc:
                    (match docs with
                    | Some docs -> doc_of (Some (List.nth docs i))
                    | None -> [])
                  ~attrs:[ serde [ R.Name_value ("rename", R.Str value) ] ]
                  variant)
              variants;
        };
      impl (ty name)
        [
          R.I_fn
            (R.fn_
               ~doc:[ "The value as the wire spells it." ]
               ~vis:Pub ~const:true "as_str" ~params:[ R.Self_ref ]
               ~ret:R.static_str
               [
                 R.Tail
                   (R.Match
                      ( R.p "self",
                        List.map
                          (fun (value, variant) ->
                            (path [ name; variant ], R.Str value))
                          variants ));
               ]);
        ];
    ]

(* A code of several vocabularies: a variant per vocabulary, named after it,
   holding that vocabulary's code (crate::errors), and made from any of them.
   It reads and writes as the code's text: the vocabularies share no code,
   which Protocol's compiler holds, so the text is one variant's alone. *)
and several_codes name vocabularies doc =
  let members =
    List.map
      (fun vocabulary ->
        ( Text.pascal vocabulary,
          R.named ("crate::errors::" ^ snd (Code_names.named vocabulary)) ))
      vocabularies
  in
  blank_between
    ([
       R.Enum
         {
           doc;
           attrs =
             [
               derive
                 [
                   "Debug";
                   "Clone";
                   "Copy";
                   "PartialEq";
                   "Eq";
                   "Hash";
                   "serde::Deserialize";
                   "serde::Serialize";
                 ];
               serde [ R.Word [ "untagged" ] ];
             ];
           vis = Pub;
           name;
           generics = [];
           variants =
             List.map
               (fun (variant, code) ->
                 R.variant ~body:(R.Tuple_fields [ code ]) variant)
               members;
         };
       impl (ty name)
         [
           R.I_fn
             (R.fn_
                ~doc:[ "The code as every SDK reports it." ]
                ~vis:Pub ~const:true "as_str" ~params:[ R.Self_value ]
                ~ret:R.static_str
                [
                  R.Tail
                    (R.Match
                       ( R.p "self",
                         List.map
                           (fun (variant, _) ->
                             ( R.Call (path [ name; variant ], [ R.p "code" ]),
                               R.Method (R.p "code", "as_str", []) ))
                           members ));
                ]);
         ];
     ]
    @ List.map
        (fun (variant, code) ->
          impl ~trait_:(generic "From" [ code ]) (ty name)
            [
              R.I_fn
                (R.fn_ "from"
                   ~params:[ R.Param ("code", code) ]
                   ~ret:(ty name)
                   [ R.Tail (R.Call (path [ name; variant ], [ R.p "code" ])) ]);
            ])
        members)

(* A kind of id: a string no code can make but through [new], which holds it
   to the schema's pattern. Decoding goes through [new] too, so an id a peer
   sent is held to the same rule as one a caller made. *)
and identifier name pattern doc =
  let pattern =
    match pattern with
    | Some p -> p
    | None -> refuse "%s: a kind of id states no pattern" name
  in
  let rule =
    match Rule.of_pattern pattern with
    | Some r -> r
    | None ->
        refuse "%s: a pattern the generator cannot write as a rule: %s" name
          pattern
  in
  let self_name = ty name in
  let result = generic "Result" [ self_name; ty invalid_identifier ] in
  let as_ref_body = [ R.Tail (R.Ref_of (R.Field (R.p "self", "0"))) ] in
  let try_from trait_ assoc param_ty =
    impl ~trait_ self_name
      [
        R.I_type (assoc, ty invalid_identifier);
        R.I_blank;
        R.I_fn
          (R.fn_
             (if assoc = "Err" then "from_str" else "try_from")
             ~params:[ R.Param ("value", param_ty) ]
             ~ret:result
             [ R.Tail (R.Call (path [ name; "new" ], [ R.p "value" ])) ]);
      ]
  in
  let eq other_ty other =
    impl
      ~trait_:(generic "PartialEq" [ other_ty ])
      self_name
      [
        R.I_fn
          (R.fn_ "eq"
             ~params:[ R.Self_ref; R.Param ("other", R.Ref (None, other_ty)) ]
             ~ret:(ty "bool")
             [ R.Tail (R.Binary (R.Field (R.p "self", "0"), "==", other)) ]);
      ]
  in
  blank_between
    [
      R.Struct_def
        {
          doc;
          attrs =
            [
              derive
                [
                  "Debug";
                  "Clone";
                  "PartialEq";
                  "Eq";
                  "PartialOrd";
                  "Ord";
                  "Hash";
                  "serde::Deserialize";
                  "serde::Serialize";
                ];
              serde
                [
                  R.Name_value ("try_from", R.Str "String");
                  R.Name_value ("into", R.Str "String");
                ];
            ];
          vis = Pub;
          name;
          generics = [];
          body = Tuple_fields [ string_ty ];
        };
      impl self_name
        [
          R.I_const
            {
              doc = [ "The rule a value is held to, as the spec writes it." ];
              vis = Pub;
              name = "PATTERN";
              ty = R.static_str;
              value = Some (R.Str pattern);
            };
          R.I_blank;
          R.I_const
            {
              doc = [ "The pattern as the rule `new` holds a value to." ];
              vis = Private;
              name = "RULE";
              ty = ty "Rule";
              value = Some (Rule.expr rule);
            };
          R.I_blank;
          R.I_fn
            (R.fn_
               ~doc:
                 [
                   Printf.sprintf "`value` as a `%s`, or that it is not one."
                     name;
                 ]
               ~vis:Pub "new"
               ~params:
                 [
                   R.Param ("value", R.Impl_of [ generic "Into" [ string_ty ] ]);
                 ]
               ~ret:result
               [
                 R.Let ("value", R.Method (R.p "value", "into", []));
                 R.Tail
                   (R.If
                      ( R.Method
                          ( path [ name; "RULE" ],
                            "admits",
                            [ R.Ref_of (R.p "value") ] ),
                        [
                          R.Tail
                            (R.call "Ok"
                               [ R.Call (path [ name ], [ R.p "value" ]) ]);
                        ],
                        [
                          R.Tail
                            (R.call "Err"
                               [
                                 R.Struct
                                   ( [ invalid_identifier ],
                                     [
                                       ("kind", R.Str name);
                                       ("pattern", path [ name; "PATTERN" ]);
                                       ("value", R.p "value");
                                     ],
                                     None );
                               ]);
                        ] ));
               ]);
          R.I_blank;
          R.I_fn
            (R.fn_ ~vis:Pub "as_str" ~params:[ R.Self_ref ] ~ret:R.str_ty
               as_ref_body);
        ];
      impl
        ~trait_:(R.named "std::fmt::Display")
        self_name
        [
          R.I_fn
            (R.fn_ "fmt"
               ~params:
                 [
                   R.Self_ref;
                   R.Param
                     ( "f",
                       R.Mut_ref
                         (R.named ~args:[ R.Lifetime "'_" ]
                            "std::fmt::Formatter") );
                 ]
               ~ret:(R.named "std::fmt::Result")
               [
                 R.Tail
                   (R.Method
                      ( R.p "f",
                        "write_str",
                        [ R.Ref_of (R.Field (R.p "self", "0")) ] ));
               ]);
        ];
      impl
        ~trait_:(R.named "std::ops::Deref")
        self_name
        [
          R.I_type ("Target", ty "str");
          R.I_blank;
          R.I_fn
            (R.fn_ "deref" ~params:[ R.Self_ref ] ~ret:R.str_ty as_ref_body);
        ];
      impl
        ~trait_:(generic "AsRef" [ ty "str" ])
        self_name
        [
          R.I_fn
            (R.fn_ "as_ref" ~params:[ R.Self_ref ] ~ret:R.str_ty as_ref_body);
        ];
      try_from (R.named "std::str::FromStr") "Err" R.str_ty;
      try_from (generic "TryFrom" [ string_ty ]) "Error" string_ty;
      impl
        ~trait_:(generic "From" [ self_name ])
        string_ty
        [
          R.I_fn
            (R.fn_ "from"
               ~params:[ R.Param ("id", self_name) ]
               ~ret:string_ty
               [ R.Tail (R.Field (R.p "id", "0")) ]);
        ];
      eq (ty "str") (R.p "other");
      eq (R.Ref (None, ty "str")) (R.Deref (R.p "other"));
    ]

(* A struct of [members]: read and written by serde where it has a wire form
   ([wire]), and of what each of them has ([unwritten]) where it has none. *)
and structure st name ~parameters:generic_parameters ~wire
    (members : T.member list) (rest : T.rest) doc =
  let self = of_parameters name generic_parameters in
  let generics = type_params generic_parameters in
  let fields = List.map (fun (m : T.member) -> R.snake m.wire) members in
  List.iteri
    (fun i f ->
      if List.mem f (List.filteri (fun j _ -> j < i) fields) then
        refuse "%s: two properties are named %s in Rust" name f)
    fields;
  let closed = rest = T.Closed in
  let open_ =
    match rest with
    | T.Open -> true
    | T.Closed | T.Unstated -> false
    | T.Of _ ->
        refuse
          "%s: properties beside additionalProperties of a schema, which the \
           generator does not know"
          name
  in
  let parameters = ref []
  and set = ref []
  and optional = ref 0
  and single_valued = ref 0 in
  let add_param p = parameters := !parameters @ [ p ] in
  let add_set s = set := !set @ [ s ] in
  let option t = generic "Option" [ t ] in
  let skip = R.Name_value ("skip_serializing_if", R.Str "Option::is_none") in
  let rust_fields =
    List.map
      (fun (m : T.member) ->
        let property = m.wire in
        let rust_type = type_of st (name ^ "." ^ property) m.ty in
        let field = R.snake property in
        let renamed =
          if wire && field <> property then
            [ serde [ R.Name_value ("rename", R.Str property) ] ]
          else []
        in
        let numbers =
          if wire then numbers_written (name ^ "." ^ property) rust_type else []
        in
        let nullable = match m.ty with T.Nullable _ -> true | _ -> false in
        let is_required = m.required in
        let make attrs t =
          R.field
            ~doc:(describe m.node_description)
            ~attrs:(renamed @ numbers @ attrs)
            field t
        in
        let type_name () =
          match rust_type with
          | R.Named ([ t ], []) -> t
          | _ -> refuse "%s.%s: one value of no type of its own" name property
        in
        match m.fixed with
        | _ when is_required && nullable ->
            add_param (R.Param (field, option rust_type));
            add_set (field, R.p field);
            make [] (option rust_type)
        | Some (Schema.String_literal value) when is_required ->
            (* A property that admits one value says which member of a union
               this is. It is the type's to state, not its maker's. *)
            incr single_valued;
            add_set (field, path [ type_name (); Naming.variant value ]);
            make [] rust_type
        | Some (Schema.Int_literal _ | Schema.Bool_literal _) when is_required
          ->
            incr single_valued;
            add_set (field, R.p (type_name ()));
            make [] rust_type
        | _ when is_required && rust_type = string_ty ->
            add_param
              (R.Param (field, R.Impl_of [ generic "Into" [ string_ty ] ]));
            add_set (field, R.Method (R.p field, "into", []));
            make [] rust_type
        | _ when is_required ->
            add_param (R.Param (field, rust_type));
            add_set (field, R.p field);
            make [] rust_type
        | _ ->
            incr optional;
            add_set (field, R.p "None");
            make
              (if wire then [ serde [ R.Word [ "default" ]; skip ] ] else [])
              (option rust_type))
      members
  in
  if open_ && not wire then
    refuse "%s keeps the members its schema does not name, and is no JSON" name;
  let rest =
    if open_ then
      [
        R.field
          ~doc:[ "Every property the schema does not name, as it came." ]
          ~attrs:[ serde [ R.Word [ "flatten" ] ] ]
          "rest"
          (R.named
             ~args:[ string_ty; R.named "serde_json::Value" ]
             "serde_json::Map");
      ]
    else []
  in
  let declared =
    R.Struct_def
      {
        doc;
        attrs =
          (if not wire then unwritten st (T.Named name)
           else
             derive
               ([ "Debug"; "Clone"; "PartialEq" ]
               @ (if !parameters = [] && !single_valued = 0 then [ "Default" ]
                  else [])
               @ [ "serde::Deserialize"; "serde::Serialize" ])
             ::
             (if closed then [ serde [ R.Word [ "deny_unknown_fields" ] ] ]
              else []));
        vis = Pub;
        name;
        generics;
        body = Fields (rust_fields @ rest);
      }
  in
  (* A struct that must state some properties and may leave others out is
     made from the ones it must state, and so is one with a property that
     admits a single value, which [new] states for it. One whose every
     property is the caller's to give says everything by name when it is
     written out, and one that is all optional has nothing to be made from:
     neither has a constructor, and one that is all optional is its
     [Default]. *)
  if (!parameters <> [] && !optional > 0) || !single_valued > 0 then (
    if open_ then add_set ("rest", R.call "serde_json::Map::new" []);
    let default =
      if !parameters = [] then
        [
          impl ~generics ~trait_:(ty "Default") self
            [
              R.I_fn
                (R.fn_ "default" ~ret:(ty "Self")
                   [ R.Tail (R.call "Self::new" []) ]);
            ];
        ]
      else []
    in
    blank_between
      ([ declared ] @ default
      @ [
          impl ~generics self
            [
              R.I_fn
                (R.fn_
                   ~doc:
                     [
                       Printf.sprintf
                         "The `%s` that states %s and nothing else." name
                         (if !parameters = [] then "what it must" else "these");
                     ]
                   ~attrs:
                     (if List.length !parameters > 7 then
                        [
                          R.List
                            ( [ "allow" ],
                              [ R.Word [ "clippy"; "too_many_arguments" ] ] );
                        ]
                      else [])
                   ~vis:Pub "new" ~params:!parameters ~ret:(ty "Self")
                   [ R.Tail (R.Struct ([ "Self" ], !set, None)) ]);
            ];
        ]))
  else [ declared; R.Blank ]

(* What a type with no wire form derives: what each value it holds has. A
   stream is read once, so neither shown nor copied; the SDK's own error is
   both, shared, and compared by nothing. *)
and unwritten st (ty_ : T.ty) =
  let rec streams seen = function
    | [] -> false
    | T.Stream :: _ -> true
    | T.Named n :: rest when not (List.mem n seen) ->
        streams (n :: seen) (T.leaves (st.typing.find n) @ rest)
    | T.Inline i :: rest ->
        streams seen
          (T.leaves
             {
               name = i.name;
               parameters = i.parameters;
               description = None;
               node_description = None;
               form = i.form;
               composition = i.composition;
             }
          @ rest)
    | _ :: rest -> streams seen rest
  in
  if streams [] [ ty_ ] then [] else [ derive [ "Debug"; "Clone" ] ]

(* A generic union: an enum of a variant per member, each an object written
   in place that states its one value of the property the union is told
   apart by, which is the variant's, and the rest of its members as the
   variant's fields. Where it has a wire form serde reads and writes it by
   that property; [union!] reads a member by what it admits, which no type
   parameter states. *)
and tagged st name ~parameters ~wire (u : T.union) doc =
  let property, tags =
    match u.tag with
    | Some { property; values } ->
        ( property,
          List.map
            (function
              | [ tag ] -> tag
              | _ ->
                  refuse
                    "%s: a member of a generic union states no one value of \
                     `%s`"
                    name property)
            values )
    | None -> refuse "%s: a generic union told apart by no property" name
  in
  let field (m : T.member) =
    let rust_type = type_of st (name ^ "." ^ m.wire) m.ty in
    let field = R.snake m.wire in
    let renamed =
      if wire && field <> m.wire then
        [ serde [ R.Name_value ("rename", R.Str m.wire) ] ]
      else []
    in
    let numbers =
      if wire then numbers_written (name ^ "." ^ m.wire) rust_type else []
    in
    let skipped =
      if wire && not m.required then
        [
          serde
            [
              R.Word [ "default" ];
              R.Name_value ("skip_serializing_if", R.Str "Option::is_none");
            ];
        ]
      else []
    in
    let nullable = match m.ty with T.Nullable _ -> true | _ -> false in
    let optional = (not m.required) || nullable in
    R.field ~vis:Private
      ~doc:(describe m.node_description)
      ~attrs:(renamed @ numbers @ skipped)
      field
      (if optional then generic "Option" [ rust_type ] else rust_type)
  in
  let variants =
    List.map2
      (fun (b : T.branch) tag ->
        match b.ty with
        | T.Inline
            ({ form = T.Record { members; rest }; composition = None; _ } as i)
          ->
            if wire && rest <> T.Closed then
              refuse
                "%s: its member %s may hold members its schema does not name"
                name b.variant;
            let fields =
              List.filter_map
                (fun (m : T.member) ->
                  if m.wire = property then None else Some (field m))
                members
            in
            R.variant
              ~doc:(describe i.node_description)
              ~attrs:
                (if wire then [ serde [ R.Name_value ("rename", R.Str tag) ] ]
                 else [])
              ?body:(if fields = [] then None else Some (R.Fields fields))
              b.variant
        | _ ->
            refuse
              "%s: its member %s is no object written in place, which each \
               member of a generic union is"
              name b.variant)
      u.branches tags
  in
  [
    R.Enum
      {
        doc;
        attrs =
          (if not wire then unwritten st (T.Named name)
           else
             [
               derive
                 [
                   "Debug";
                   "Clone";
                   "PartialEq";
                   "serde::Deserialize";
                   "serde::Serialize";
                 ];
               serde
                 [
                   R.Name_value ("tag", R.Str property);
                   R.Word [ "deny_unknown_fields" ];
                 ];
             ]);
        vis = Pub;
        name;
        generics = type_params parameters;
        variants;
      };
    R.Blank;
  ]

and union_declaration st name (u : T.union) doc =
  let variants =
    List.map
      (fun (b : T.branch) ->
        ( b.variant,
          match b.ty with
          | T.Scalar (T.Integer _) -> ty "i64"
          | member -> type_of st name member ))
      u.branches
  in
  List.iter
    (fun (variant, t) ->
      if holds_number (name ^ "::" ^ variant) t then
        refuse
          "%s::%s: a number a member of a union holds, which json_number does \
           not write"
          name variant)
    variants;
  let enum =
    R.Enum
      {
        doc;
        attrs =
          [
            derive [ "Debug"; "Clone"; "PartialEq"; "serde::Serialize" ];
            serde [ R.Word [ "untagged" ] ];
          ];
        vis = Pub;
        name;
        generics = [];
        variants =
          List.map
            (fun (v, t) -> R.variant ~body:(R.Tuple_fields [ t ]) v)
            variants;
      }
  in
  (match T.apart_by_pattern_only u with
  | Some (a, b) ->
      refuse
        "%s: its members %s and %s are told apart only by a pattern, which the \
         Rust SDK does not read"
        name a b
  | None -> ());
  let members = "MEMBERS" in
  if List.mem_assoc members variants then
    refuse "%s: its member %s takes the name of its signatures" name members;
  let signatures =
    let all_static t = R.Ref (Some "'static", R.Slice t) in
    impl (ty name)
      [
        R.I_const
          {
            doc =
              [
                "What each of its members admits, in the order of its variants.";
              ];
            vis = Pub;
            name = members;
            ty = all_static (all_static (ty "Signature"));
            value =
              Some
                (R.Ref_of
                   (R.Array
                      (List.map
                         (fun (b : T.branch) ->
                           R.Ref_of (R.Array (List.map signature b.signature)))
                         u.branches)));
          };
      ]
  in
  let deserialize =
    R.Macro_item ("union", R.p name :: List.map (fun (v, _) -> R.p v) variants)
  in
  let accessor =
    if not (List.mem name st.accessors) then []
    else
      match u.tag with
      | Some { property; values }
        when List.for_all (fun v -> List.length v = 1) values ->
          [
            discriminator_accessor st name property (List.map List.hd values)
              variants;
          ]
      | _ ->
          refuse
            "%s: an accessor of the property its members are told apart by is \
             asked for, and its members do not each state one value of it"
            name
  in
  (* A member that is a schema of its own is the union it belongs to,
     wherever the union is wanted. A member that is text or a list is not:
     nothing says which union a [String] was meant for. *)
  let froms =
    List.concat
      (List.map2
         (fun (b : T.branch) (variant, rust_type) ->
           match b.ty with
           | T.Named _ when not (T.admits_only_text b) ->
               [
                 R.Macro_item
                   ( "member",
                     [
                       R.Call
                         ( path [ name; variant ],
                           [ R.p (R.type_text rust_type) ] );
                     ] );
               ]
           | _ -> [])
         u.branches variants)
  in
  blank_between ([ enum; signatures; deserialize ] @ accessor @ froms)

(* The method saying which value of the string enumeration [property] names
   a value of the union [name] states: its member's own. *)
and discriminator_accessor st name property tags variants =
  let vocabulary = Text.pascal property in
  let values =
    let none () =
      refuse "%s: told apart by `%s`, which names no string enumeration %s" name
        property vocabulary
    in
    if not (st.typing.defined vocabulary) then none ()
    else
      match (st.typing.find vocabulary).form with
      | T.Enum { base = Some (T.Text _); values; _ } -> values
      | _ -> none ()
  in
  let returned = named st vocabulary in
  let arms =
    List.map2
      (fun tag (variant, _) ->
        if not (List.mem (Schema.String_literal tag) values) then
          refuse "%s: a member states the `%s` `%s`, which is no %s" name
            property tag vocabulary;
        ( R.Call (path [ name; variant ], [ R.Wild ]),
          path [ vocabulary; Naming.variant tag ] ))
      tags variants
  in
  impl (ty name)
    [
      R.I_fn
        (R.fn_
           ~doc:
             [
               Printf.sprintf
                 "The `%s` this value states: the one its member is told apart \
                  by."
                 property;
             ]
           ~vis:Pub_crate ~const:true (R.snake property) ~params:[ R.Self_ref ]
           ~ret:returned
           [ R.Tail (R.Match (R.p "self", arms)) ]);
    ]

(* The items of a generation's types, every type in the order of its name. *)
let run (typing : T.t) ~accessors ~held =
  List.iter
    (fun own ->
      if typing.defined own then
        refuse "%s is a schema's name, and the SDK's own" own)
    own_names;
  let st = { typing; accessors; written = Hashtbl.create 512; held } in
  List.iter (declare_named st) typing.names;
  let names =
    List.sort String.compare
      (Hashtbl.fold (fun n _ acc -> n :: acc) st.written [])
  in
  (st, names)

(* The types written whose every member is [Eq] and [Hash], so that a value
   of one can key a map: none reaches an [f64]. Found as the greatest set
   that holds of itself, since types reach one another in cycles. A type
   parameter is [Eq] and [Hash] where its argument is, which the derive
   bounds it by. *)
let hashable st names =
  let parameters generics =
    List.filter_map
      (function R.Type_param (p, _) -> Some p | R.Lifetime_param _ -> None)
      generics
  in
  (* What [name] holds, and its type parameters. *)
  let declared name =
    List.find_map
      (function
        | R.Struct_def { name = n; generics; body = Fields fields; _ }
          when n = name ->
            Some
              (parameters generics, List.map (fun (f : R.field) -> f.ty) fields)
        | R.Struct_def { name = n; generics; body = Tuple_fields tys; _ }
          when n = name ->
            Some (parameters generics, tys)
        | R.Struct_def { name = n; body = Newtype ty; _ } when n = name ->
            Some ([], [ ty ])
        | R.Enum { name = n; generics; variants; _ } when n = name ->
            Some
              ( parameters generics,
                List.concat_map
                  (fun (v : R.variant) ->
                    match v.body with
                    | None -> []
                    | Some (R.Tuple_fields tys) -> tys
                    | Some (R.Newtype ty) -> [ ty ]
                    | Some (R.Fields fields) ->
                        List.map (fun (f : R.field) -> f.ty) fields)
                  variants )
        | R.Type_alias { name = n; ty; _ } when n = name -> Some ([], [ ty ])
        | _ -> None)
      (Hashtbl.find st.written name)
  in
  let held =
    List.filter_map
      (fun name -> Option.map (fun d -> (name, d)) (declared name))
      names
  in
  let excluded = Hashtbl.create 64 in
  let rec admits ~params = function
    | R.Named ([ "f64" ], []) -> false
    | R.Named ([ p ], []) when List.mem p params -> true
    | R.Named ([ name ], args) when Hashtbl.mem st.written name ->
        (not (Hashtbl.mem excluded name)) && List.for_all (admits ~params) args
    (* An error code, which [Error_codes.Rust] derives Eq and Hash of. *)
    | R.Named ([ "crate"; "errors"; _ ], []) -> true
    (* The SDK's own error and a stream, which are neither. *)
    | R.Named
        ( ([ "std"; "sync"; "Arc" ] | [ "futures_core"; "stream"; "BoxStream" ]),
          _ ) ->
        false
    | R.Named
        ( ( [
              ( "String" | "bool" | "u16" | "u64" | "i64" | "Vec" | "Option"
              | "Box" );
            ]
          | [ "bytes"; "Bytes" ]
          | [ "std"; "path"; "PathBuf" ]
          | [ "std"; "collections"; "BTreeMap" ]
          | [ "serde_json"; ("Map" | "Value") ] ),
          args ) ->
        List.for_all (admits ~params) args
    | R.Named (segments, _) ->
        refuse "%s: a type whose Eq and Hash the generator does not know"
          (String.concat "::" segments)
    | _ -> refuse "a member type whose Eq and Hash the generator does not know"
  in
  let rec settle () =
    let dropped =
      List.filter
        (fun (name, (params, tys)) ->
          (not (Hashtbl.mem excluded name))
          && not (List.for_all (admits ~params) tys))
        held
    in
    List.iter (fun (name, _) -> Hashtbl.replace excluded name ()) dropped;
    if dropped <> [] then settle ()
  in
  settle ();
  fun name -> List.mem_assoc name held && not (Hashtbl.mem excluded name)

(* A derive list with [Eq] and [Hash] beside [PartialEq], each unless it has
   it. *)
let with_eq_hash attrs =
  List.map
    (function
      | R.List ([ "derive" ], words)
        when List.mem (R.Word [ "PartialEq" ]) words ->
          let lacking =
            List.filter
              (fun w -> not (List.mem w words))
              [ R.Word [ "Eq" ]; R.Word [ "Hash" ] ]
          in
          R.List
            ( [ "derive" ],
              List.concat_map
                (fun w ->
                  if w = R.Word [ "PartialEq" ] then w :: lacking else [ w ])
                words )
      | meta -> meta)
    attrs

let items typing ~accessors ~held =
  let st, names = run typing ~accessors ~held in
  let hashable = hashable st names in
  List.iter
    (fun name ->
      Hashtbl.replace st.written name
        (List.map
           (function
             | R.Struct_def d when hashable d.name ->
                 R.Struct_def { d with attrs = with_eq_hash d.attrs }
             | R.Enum d when hashable d.name ->
                 R.Enum { d with attrs = with_eq_hash d.attrs }
             | item -> item)
           (Hashtbl.find st.written name)))
    names;
  let rec dedupe = function
    | R.Blank :: (R.Blank :: _ as rest) -> dedupe rest
    | x :: rest -> x :: dedupe rest
    | [] -> []
  in
  dedupe
    (List.concat_map (fun n -> Hashtbl.find st.written n @ [ R.Blank ]) names)
