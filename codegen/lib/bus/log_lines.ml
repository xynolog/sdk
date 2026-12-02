(* The parts of a bus log line (service-telemetry/log-lines.json, [bus]), as
   each SDK's bus log names them: each part's placeholder, a closed type of its
   text, in the table's order. Every SDK writes a line from the table itself;
   these are what its own code names of it. Its ops are the table schema's
   enum, which each SDK's types carry. *)

module T = Tables.Service_telemetry_log_lines

let file = "service-telemetry/log-lines.json"
let from_ = "protocol/specs/src/" ^ file

(* Each part's placeholder, in order. *)
type vocabulary = string list

let about_parts =
  "What may follow a bus log line's head, in the table's order: each part's \
   placeholder, which the part's text holds in braces after its label."

let error pointer message = { Decode.file; pointer; message }

let is_word = function
  | 'A' .. 'Z' | 'a' .. 'z' | '0' .. '9' -> true
  | _ -> false

(* [ scope={scope}] names [scope]: a part's text is its label, then its one
   placeholder, last. *)
let placeholder (p : T.parts_item) =
  let text = p.text in
  match String.index_opt text '{' with
  | Some at when at > 0 && String.ends_with ~suffix:"}" text ->
      let name = String.sub text (at + 1) (String.length text - at - 2) in
      if name <> "" && String.for_all is_word name then Some name else None
  | _ -> None

let occurrences ~of_ text = List.length (Text.split ~sub:of_ text) - 1
let camel text = String.uncapitalize_ascii (Text.pascal text)

let distinct pointer what names =
  if
    List.length (List.sort_uniq String.compare (List.map Text.pascal names))
    <> List.length names
  then Error [ error pointer (what ^ " would name two members alike") ]
  else Ok names

let vocabulary (t : T.t) =
  let bus = t.bus in
  let head =
    if
      occurrences ~of_:"{op}" bus.line = 1
      && occurrences ~of_:"{channel}" bus.line = 1
      && occurrences ~of_:"{" bus.line = 2
    then []
    else [ error "/bus/line" "is not a head of one {op} and one {channel}" ]
  in
  let parts =
    List.mapi
      (fun i p ->
        match placeholder p with
        | Some name -> Ok name
        | None ->
            Error
              (error
                 (Printf.sprintf "/bus/parts/%d/text" i)
                 "is not a label and then one {placeholder}"))
      bus.parts
  in
  let refused =
    head @ List.filter_map (function Error e -> Some e | Ok _ -> None) parts
  in
  if refused <> [] then Error refused
  else
    distinct "/bus/parts" "the parts' placeholders"
      (List.filter_map Result.to_option parts)

(* ---- Go: go/buslogline_gen.go ---- *)

let go v =
  let module G = Go_syntax in
  let closed type_name about values =
    let constant value = type_name ^ Text.pascal value in
    [
      G.Type
        {
          params = [];
          doc = G.prose (type_name ^ ": " ^ about);
          name = type_name;
          def = G.Is (G.Named "string");
        };
      G.Consts
        {
          doc = [];
          spacing = Packed;
          specs =
            List.map
              (fun value ->
                G.spec ~type_:(G.Named type_name) (constant value)
                  (G.Quoted value))
              values;
        };
    ]
  in
  {
    Output.path = "go/buslogline_gen.go";
    text =
      G.text
        {
          header =
            G.verbatim
              ("Code generated from " ^ from_
             ^ " — DO NOT EDIT.\n\nRegenerate: make generate ("
             ^ Banner.writer __FILE__ ^ ")");
          package = "xynolog";
          imports = [];
          decls =
            closed "busPart" about_parts v
            @ [
                G.Var
                  (G.spec
                     ~doc:
                       (G.prose "busParts: every busPart, in the table's order.")
                     "busParts"
                     (G.inline ~of_:(G.Slice (G.Named "busPart"))
                        (List.map
                           (fun p ->
                             G.item (G.Name ("busPart" ^ Text.pascal p)))
                           v)));
              ];
        };
  }

(* ---- TypeScript: typescript/core/src/bus-log-line.ts ---- *)

let typescript v =
  let module S = Typescript_syntax in
  let closed values_name type_name about values =
    [
      S.const values_name ~as_const:true ~about:[ Doc about ] (S.strings values);
      S.type_alias type_name
        (T_index (T_paren (T_typeof values_name), T_name "number"));
    ]
  in
  {
    Output.path = "typescript/core/src/bus-log-line.ts";
    text =
      S.text
        {
          banner = Banner.typescript_lines ~authority:[ from_ ] __FILE__;
          body = closed "BUS_PARTS" "BusPart" about_parts v;
        };
  }

(* ---- Python: python/sdk/src/xynolog/_bus_log_line.py ---- *)

let python v =
  let module P = Python_syntax in
  let literal values =
    P.sub "Literal" (List.map (fun value -> P.item (P.Str value)) values)
  in
  {
    Output.path = "python/sdk/src/xynolog/_bus_log_line.py";
    text =
      P.text
        {
          header = Banner.python_lines ~from_ __FILE__;
          doc = As_is "The parts of a bus log line.";
          imports = [ [ P.From ("typing", [ "Final"; "Literal" ]) ] ];
          body =
            [
              P.assign "__all__"
                ~value:
                  (P.List
                     (P.items
                        (List.map
                           (fun n -> P.item (P.Str n))
                           [ "BUS_PARTS"; "BusPart" ])));
              P.alias "BusPart" ~doc:(As_is about_parts) (literal v);
              P.assign
                ~annotation:
                  (P.sub "Final"
                     [
                       P.item
                         (P.sub "tuple"
                            [ P.item (P.Name "BusPart"); P.item P.Ellipsis ]);
                     ])
                ~value:(P.strings v)
                ~doc:(As_is "Every BusPart, in the table's order.") "BUS_PARTS";
            ];
        };
  }

(* ---- Rust: rust/sdk/src/generated/bus_log_line.rs ---- *)

let rust v =
  let module R = Rust_syntax in
  let derive =
    R.List
      ( [ "derive" ],
        List.map
          (fun d -> R.Word [ d ])
          [ "Debug"; "Clone"; "Copy"; "PartialEq"; "Eq"; "Hash" ] )
  in
  (* With [ALL], every one in the table's order, which a line's writer walks. *)
  let closed name about values =
    let variant value = Text.pascal value in
    let all =
      R.I_const
        {
          doc = [ "Every one, in the table's order." ];
          vis = Pub;
          name = "ALL";
          ty = R.Array_of (R.named name, List.length values);
          value =
            Some
              (R.Array
                 (List.map
                    (fun value -> R.p (name ^ "::" ^ variant value))
                    values));
        }
    in
    [
      R.Enum
        {
          doc = [ about ];
          attrs = [ derive ];
          vis = Pub;
          name;
          generics = [];
          variants = List.map (fun value -> R.variant (variant value)) values;
        };
      R.Blank;
      R.Impl
        {
          generics = [];
          trait_ = None;
          for_ = R.named name;
          items =
            [
              all;
              R.I_blank;
              R.I_fn
                (R.fn_
                   ~doc:[ "Its text, as the table writes it." ]
                   ~vis:Pub ~const:true "text" ~params:[ R.Self_value ]
                   ~ret:R.static_str
                   [
                     R.Tail
                       (R.Match
                          ( R.p "self",
                            List.map
                              (fun value ->
                                (R.p (name ^ "::" ^ variant value), R.Str value))
                              values ));
                   ]);
            ];
        };
    ]
  in
  {
    Output.path = "rust/sdk/src/generated/bus_log_line.rs";
    text =
      R.text
        ~header:(Banner.lines ~from_ __FILE__)
        (closed "BusPart" about_parts v);
  }

(* ---- Kotlin: xynolog/bus/BusLogLine.kt ---- *)

let kotlin v =
  let module K = Kotlin_syntax in
  let closed name about values =
    K.class_ ~about:(K.Doc about) ~visibility:K.Internal
      ~constructor:
        (K.constructor
           [
             K.param ~about:(K.Doc "Its text, as the table writes it.")
               ~binding:(K.Bound { visibility = K.Public; mutable_ = false })
               "text" (K.Type "String");
           ])
      ~entries:
        (List.map
           (fun value -> K.entry ~args:[ K.Str value ] (Text.pascal value))
           values)
      K.Enum_class name
  in
  Kotlin_sdk.table ~from_:file __FILE__ ~package:"xynolog.bus"
    ~name:"BusLogLine" ~imports:[]
    [ closed "BusPart" about_parts v ]

(* ---- C#: csharp/sdk/src/Xynolog/Generated/BusLogLine.g.cs ---- *)

let csharp v =
  let module C = Csharp_syntax in
  let closed name values =
    C.Enum
      {
        attributes =
          [ { C.name = "global::Xynolog.Serialization.WireEnum"; args = [] } ];
        modifiers = [ Internal ];
        name;
        members =
          List.map
            (fun value ->
              ( None,
                [
                  {
                    C.name =
                      "global::System.Text.Json.Serialization.JsonStringEnumMemberName";
                    args = [ Str value ];
                  };
                ],
                Text.pascal value ))
            values;
      }
  in
  {
    Output.path = "csharp/sdk/src/Xynolog/Generated/BusLogLine.g.cs";
    text =
      C.text
        {
          header = Banner.lines ~from_ __FILE__;
          nullable = true;
          usings = [];
          namespace = "Xynolog.Http";
          decls = [ closed "BusPart" v ];
        };
  }

(* ---- Haskell: Xynolog.Internal.Generated.BusLogLine, which the Haskell
   SDK's group writes, as it writes every generated module ---- *)

let haskell v =
  let module H = Haskell_syntax in
  let closed name about values =
    let constructor value = name ^ Text.pascal value in
    [
      H.data ~about:[ about ]
        ~deriving:[ "Bounded"; "Enum"; "Eq"; "Show" ]
        name
        (List.map (fun value -> H.constructor (constructor value)) values);
      H.Value
        {
          about = [ "Its text, as the table writes it." ];
          name = String.uncapitalize_ascii name ^ "Text";
          type_ = T_fun (T_name name, T_name "Text");
          clauses =
            List.map
              (fun value ->
                {
                  H.patterns = [ H.Constructor (constructor value, []) ];
                  body = H.Str value;
                })
              values;
        };
    ]
  in
  {
    H.banner = Banner.lines ~from_ __FILE__;
    extensions = [ "OverloadedStrings" ];
    name = "Xynolog.Internal.Generated.BusLogLine";
    imports = [ H.import "Data.Text" ~items:[ Plain "Text" ] ];
    body = closed "BusPart" about_parts v;
  }

(* ---- Swift: swift/sdk/Sources/Xynolog/Generated/BusLogLine.swift ---- *)

let swift v =
  let module S = Swift_syntax in
  let closed name about values =
    ( S.Blank,
      {
        S.doc = [ about ];
        modifiers = [];
        body =
          S.Enum
            {
              name;
              generics = [];
              inherits =
                [ S.Named "String"; S.Named "Sendable"; S.Named "CaseIterable" ];
              layout = S.Lines;
              members =
                List.map
                  (fun value ->
                    {
                      S.doc = [];
                      modifiers = [];
                      body =
                        S.Case
                          { name = camel value; value = S.Raw (S.String value) };
                    })
                  values;
            };
      } )
  in
  {
    Output.path = "swift/sdk/Sources/Xynolog/Generated/BusLogLine.swift";
    text =
      S.print
        {
          banner = Banner.lines ~from_ __FILE__;
          imports = [ { S.module_ = "Foundation"; testable = false } ];
          decls = [ closed "BusPart" about_parts v ];
        };
  }

(* ---- OCaml: ocaml/sdk/lib/bus_log_line.ml ---- *)

let ocaml v =
  let module O = Ocaml_syntax in
  let constructor value =
    String.capitalize_ascii (Text.snake (Text.pascal value))
  in
  let closed name values =
    [
      O.type_item
        (O.type_declaration name
           (O.Variant
              (List.map (fun value -> O.constructor (constructor value)) values)));
      O.let_ (name ^ "_text")
        (O.function_
           (List.map
              (fun value ->
                O.case
                  (O.Pattern.construct (constructor value))
                  (O.string value))
              values));
    ]
  in
  O.implementation ~path:"ocaml/sdk/lib/bus_log_line.ml"
    ~banner:(Banner.ocaml ~from_ __FILE__)
    (closed "part" v
    @ [
        O.let_ "parts"
          (O.list (List.map (fun p -> O.construct (constructor p)) v));
      ])

let files (t : T.t) =
  Result.map
    (fun v ->
      [
        go v;
        typescript v;
        python v;
        rust v;
        kotlin v;
        csharp v;
        swift v;
        ocaml v;
      ])
    (vocabulary t)
