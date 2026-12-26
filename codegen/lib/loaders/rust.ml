(* Rust's loader writer: the crate xynolog-protocol-data
   (rust/protocol-data/src/lib.rs, which includes what this writes), which a
   test reads Protocol's printed tree through, as
   xynolog_protocol_data::<loader>.
   Registered here, and nowhere else, it makes coverage_census.exe refuse
   each hand-written read of the printed tree under rust/, and hold the tests
   Case_coverage names for Rust to reading through it.

   Each loader takes the tree's root and reads its file there with
   serde_json: a table as its type, a schema by its [$id] and an OpenAPI
   document as JSON, and a suite of the conformance corpus as its cases, each
   by name, as JSON. A table's type is the one the SDK's types declare
   (rust/sdk/src/generated/types.rs), by the name the catalog says Roots
   gives it, where Roots gives it one; else it is written here, from the
   table's model, a type for each of its declarations, named as types.rs
   names a schema's own: the table's after its schema, each other one the
   table's name and its own. The module lists
   every table, by its loader, every schema's [$id] and every case of each
   suite, as V7 of the loaders' plan asks. *)

module M = Xynolog_protocol_model.Model
module R = Rust_syntax
module G = Rust_types.Generate

let module_ = "protocol_data"
let path = "rust/protocol-data/src/generated/protocol_data.rs"

(* A document's loader: its file under specs/src, without its extension,
   each [/] an [_]. *)
let document_loader (document : Catalog.document) =
  let under = Repository.specs ^ "/" in
  if not (String.starts_with ~prefix:under document.path) then
    invalid_arg (document.path ^ " is not under " ^ Repository.specs);
  let file =
    String.sub document.path (String.length under)
      (String.length document.path - String.length under)
  in
  String.map (function '/' -> '_' | c -> c) (Filename.remove_extension file)

let loader : Catalog.item -> string = function
  | Table table -> table.model.model_name
  | Schema _ -> "schema"
  | Document document -> document_loader document
  | Suite suite -> suite.name ^ "_suite"

(* The name of the declaration [name] of the table whose type is [table]. *)
let declared ~table = function "t" -> table | name -> table ^ Text.pascal name
let derive = G.derive
let serde = G.serde

(* A type of no value of its own, [name], that is [value] alone: written as
   it, and read from it alone. A string is not written as types.rs writes an
   enumeration of one, whose variant is named for its value: a table states
   the empty string so. *)
let constant name (value : Yojson.Safe.t) =
  match value with
  | `String text ->
      [
        R.Enum
          {
            doc = [];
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
              ];
            vis = Pub;
            name;
            generics = [];
            variants =
              [
                R.variant
                  ~attrs:[ serde [ R.Name_value ("rename", R.Str text) ] ]
                  "Value";
              ];
          };
        R.Blank;
        G.impl (R.named name)
          [
            R.I_const
              {
                doc = [ "The one value it is." ];
                vis = Pub;
                name = "VALUE";
                ty = R.static_str;
                value = Some (R.Str text);
              };
          ];
        R.Blank;
      ]
  | `Bool b -> G.constant name "bool" (R.Bool b) [] @ [ R.Blank ]
  | `Int n -> G.constant name "i64" (R.Int n) [] @ [ R.Blank ]
  | other ->
      Definitions.refuse "%s: a constant of no type of its own: %s" name
        (Yojson.Safe.to_string other)

(* The Rust type of a value of [ty], in a declaration of the table [table]. A
   constant has a type of its own, [owner], which is written beside. *)
let rec type_of ~table ~owner (ty : M.ty) =
  match ty with
  | String | Reference -> (R.named "String", [])
  | Int -> (R.named "i64", [])
  | Float -> (R.named "f64", [])
  | Bool -> (R.named "bool", [])
  | Json | Json_schema -> (R.named "Value", [])
  | Constant value -> (R.named owner, constant owner value)
  | List item ->
      let item, items = type_of ~table ~owner item in
      (R.named ~args:[ item ] "Vec", items)
  | Map (key, value) ->
      let key, keys = type_of ~table ~owner key in
      let value, values = type_of ~table ~owner value in
      (R.named ~args:[ key; value ] "BTreeMap", keys @ values)
  | Nullable inner ->
      let inner, items = type_of ~table ~owner inner in
      (R.named ~args:[ inner ] "Option", items)
  | Named name -> (R.named (declared ~table name), [])

let record ~table name (fields : M.field list) =
  let rust_name = declared ~table name in
  let names = List.map (fun (f : M.field) -> R.snake f.key) fields in
  List.iteri
    (fun i name ->
      if List.mem name (List.filteri (fun j _ -> j < i) names) then
        Definitions.refuse "%s: two members are named %s in Rust" rust_name name)
    names;
  let written =
    List.map
      (fun (f : M.field) ->
        let field = R.snake f.key in
        let ty, items =
          type_of ~table ~owner:(rust_name ^ Text.pascal f.key) f.ty
        in
        let renamed =
          if field = f.key then []
          else [ serde [ R.Name_value ("rename", R.Str f.key) ] ]
        in
        let field =
          if f.required then
            match f.ty with
            | Nullable _ ->
                (* Read as stated: [null] is [None], and the member left out
                   is refused, where serde reads an [Option] left out as
                   [None]. *)
                R.field
                  ~attrs:
                    (renamed
                    @ [
                        serde
                          [
                            R.Name_value ("deserialize_with", R.Str "nullable");
                          ];
                      ])
                  field ty
            | _ -> R.field ~attrs:renamed field ty
          else
            match f.ty with
            | Nullable _ ->
                Definitions.refuse
                  "%s.%s: a member that may be left out and may be null, which \
                   one Option does not tell apart"
                  rust_name f.key
            | _ ->
                (* Read as stated when stated: a [null] the type admits (a
                   member of any JSON) is not the member left out, and one
                   it does not admit is refused. *)
                R.field
                  ~attrs:
                    (renamed
                    @ [
                        serde
                          [
                            R.Word [ "default" ];
                            R.Name_value ("deserialize_with", R.Str "stated");
                            R.Name_value
                              ("skip_serializing_if", R.Str "Option::is_none");
                          ];
                      ])
                  field
                  (R.named ~args:[ ty ] "Option")
        in
        (field, items))
      fields
  in
  List.concat_map snd written
  @ [
      R.Struct_def
        {
          doc = [];
          attrs =
            [
              derive
                [
                  "Debug";
                  "Clone";
                  "PartialEq";
                  "serde::Deserialize";
                  "serde::Serialize";
                ];
              serde [ R.Word [ "deny_unknown_fields" ] ];
            ];
          vis = Pub;
          name = rust_name;
          generics = [];
          body = Fields (List.map fst written);
        };
      R.Blank;
    ]

(* The kinds of JSON value a case the model tells apart by kind admits, as
   types.rs's [Kind] names them: a number's are an integer's too. *)
let kinds names =
  if List.mem "Number" names then [ "Number" ]
  else
    List.map
      (function
        | "String" -> "Text"
        | "Int" -> "Integer"
        | "Bool" -> "Boolean"
        | "Array" -> "List"
        | ("Object" | "Null") as kind -> kind
        | kind -> Definitions.refuse "a case of the model's kind %s" kind)
      names

let literal (value : Yojson.Safe.t) =
  match value with
  | `String s -> R.call "Literal::Text" [ R.Str s ]
  | `Int n -> R.call "Literal::Integer" [ R.Int n ]
  | `Bool b -> R.call "Literal::Boolean" [ R.Bool b ]
  | other ->
      Definitions.refuse "a fixed value of no literal: %s"
        (Yojson.Safe.to_string other)

let signature ~kind ~required ~allowed ~fixed =
  R.Struct
    ( [ "Signature" ],
      [
        ("kind", R.p ("Kind::" ^ kind));
        ("required", G.words required);
        ("allowed", G.stated (Option.map G.words allowed));
        ( "fixed",
          R.Ref_of
            (R.Array
               (List.map
                  (fun (member, value) ->
                    R.Tuple
                      [ R.Str member; R.Ref_of (R.Array [ literal value ]) ])
                  fixed)) );
        ("values", R.p "None");
      ],
      None )

(* What each case admits, as Protocol's decoder tells its cases apart
   (Decode.one_of): an object by the members it requires, states and fixes,
   any other value by its kind. *)
let signatures (case : M.case) =
  match case.dispatch with
  | Object { required; stated; fixed } ->
      [ signature ~kind:"Object" ~required ~allowed:(Some stated) ~fixed ]
  | Kind names ->
      List.map
        (fun kind -> signature ~kind ~required:[] ~allowed:None ~fixed:[])
        (kinds names)

(* A variant: an enum of a variant per case, each holding the case's payload
   (a constant's a type of its own), read as the one case whose signatures
   admit a value (types.rs's [union!]). *)
let variant ~table name (cases : M.case list) =
  let rust_name = declared ~table name in
  let arms =
    List.map
      (fun (case : M.case) ->
        let variant = Text.pascal case.name in
        let payload, items =
          type_of ~table ~owner:(rust_name ^ variant) case.payload
        in
        (variant, payload, items))
      cases
  in
  let variants = List.map (fun (v, _, _) -> v) arms in
  if List.length (List.sort_uniq compare variants) <> List.length variants then
    Definitions.refuse "%s: two cases are one variant in Rust" rust_name;
  let static t = R.Ref (Some "'static", R.Slice t) in
  List.concat_map (fun (_, _, items) -> items) arms
  @ [
      R.Enum
        {
          doc = [];
          attrs =
            [
              derive [ "Debug"; "Clone"; "PartialEq"; "serde::Serialize" ];
              serde [ R.Word [ "untagged" ] ];
            ];
          vis = Pub;
          name = rust_name;
          generics = [];
          variants =
            List.map
              (fun (v, payload, _) ->
                R.variant ~body:(R.Tuple_fields [ payload ]) v)
              arms;
        };
      R.Blank;
      G.impl (R.named rust_name)
        [
          R.I_const
            {
              doc =
                [
                  "What each of its members admits, in the order of its \
                   variants.";
                ];
              vis = Pub;
              name = "MEMBERS";
              ty = static (static (R.named "Signature"));
              value =
                Some
                  (R.Ref_of
                     (R.Array
                        (List.map
                           (fun case -> R.Ref_of (R.Array (signatures case)))
                           cases)));
            };
        ];
      R.Blank;
      R.Macro_item ("union", R.p rust_name :: List.map R.p variants);
      R.Blank;
    ]

let declaration ~table : M.decl -> R.item list = function
  | Record (name, fields) -> record ~table name fields
  | Enum (name, cases) ->
      G.enumeration (declared ~table name) (List.map snd cases) None []
  | Variant (name, cases) -> variant ~table name cases

let root = R.Param ("root", R.Ref (None, R.named "Path"))
let result ty = R.named ~args:[ ty; R.named "Error" ] "Result"

(* The loader [name] of the file [file], read as [ty]. *)
let reads ~doc name ty file =
  R.Fn
    (R.fn_ ~doc ~vis:Pub ~params:[ root ] ~ret:(result ty) name
       [ R.Tail (R.call "read" [ R.p "root"; R.Str file ]) ])

let table_items (table : Catalog.table) =
  let declarations, ty =
    match table.typed with
    | Carried name | Rooted name -> ([], R.Named ([ "types"; name ], []))
    | From_model ->
        let name = Definitions.stem table.model.schema in
        ( List.concat_map (declaration ~table:name) table.model.decls,
          R.named name )
  in
  declarations
  @ [
      reads
        ~doc:[ "`" ^ table.path ^ "`, read as `" ^ R.type_text ty ^ "`." ]
        (loader (Table table)) ty table.path;
      R.Blank;
    ]

let document_items (document : Catalog.document) =
  [
    reads
      ~doc:[ "The OpenAPI document `" ^ document.path ^ "`, as JSON." ]
      (loader (Document document))
      (R.named "Value") document.path;
    R.Blank;
  ]

let static_pairs = R.Ref (None, R.Slice (R.Tuple_of [ R.str_ty; R.str_ty ]))

let pairs entries =
  R.Ref_of
    (R.Array (List.map (fun (a, b) -> R.Tuple [ R.Str a; R.Str b ]) entries))

let suite_items (suite : Catalog.suite) =
  let cases = R.screaming (loader (Suite suite)) in
  [
    R.Const
      {
        doc =
          [
            "The " ^ suite.name ^ " suite's cases: each by name, and its file.";
          ];
        attrs = [];
        vis = Private;
        name = cases;
        ty = static_pairs;
        value =
          pairs
            (List.map
               (fun (case : Catalog.case) -> (case.name, case.path))
               suite.cases);
      };
    R.Blank;
    R.Fn
      (R.fn_
         ~doc:
           [
             "Every case of the conformance corpus's " ^ suite.name
             ^ " suite, by name, as JSON.";
           ]
         ~vis:Pub ~params:[ root ]
         ~ret:(result (R.named ~args:[ R.named "Case" ] "Vec"))
         (loader (Suite suite))
         [ R.Tail (R.call "suite" [ R.p "root"; R.p cases ]) ]);
    R.Blank;
  ]

let schema_items (schemas : Catalog.schema list) =
  [
    R.Const
      {
        doc = [ "Every schema: its `$id`, and its file." ];
        attrs = [];
        vis = Private;
        name = "SCHEMAS";
        ty = static_pairs;
        value =
          pairs
            (List.map
               (fun (schema : Catalog.schema) -> (schema.id, schema.path))
               schemas);
      };
    R.Blank;
  ]

(* Every table, by its loader, and each read as its type by that name. *)
let table_list (tables : Catalog.table list) =
  let names = List.map (fun table -> loader (Table table)) tables in
  [
    R.Const
      {
        doc = [ "Every table, by its loader's name." ];
        attrs = [];
        vis = Pub;
        name = "TABLES";
        ty = R.Ref (None, R.Slice R.str_ty);
        value = G.words names;
      };
    R.Blank;
    R.Fn
      (R.fn_
         ~doc:
           [
             "Whether the table `TABLES` names `table` reads as its type; none";
             "if it names no such table.";
           ]
         ~vis:Pub
         ~params:[ root; R.Param ("table", R.str_ty) ]
         ~ret:(R.named ~args:[ result (R.Tuple_of []) ] "Option")
         "table"
         [
           R.Tail
             (R.Match
                ( R.p "table",
                  List.map
                    (fun name ->
                      ( R.Str name,
                        R.call "Some"
                          [
                            R.Method
                              (R.call name [ R.p "root" ], "map", [ R.p "drop" ]);
                          ] ))
                    names
                  @ [ (R.Wild, R.p "None") ] ));
         ]);
  ]

let names_of items =
  List.filter_map
    (function
      | R.Struct_def { name; _ }
      | R.Unit_struct { name; _ }
      | R.Enum { name; _ } ->
          Some name
      | R.Fn { f_name; _ } -> Some f_name
      | R.Const { name; _ } -> Some name
      | _ -> None)
    items

let files (catalog : Catalog.t) =
  match
    let items =
      List.concat_map table_items catalog.tables
      @ List.concat_map document_items catalog.documents
      @ schema_items catalog.schemas
      @ List.concat_map suite_items catalog.suites
      @ table_list catalog.tables
    in
    let names = names_of items in
    (match
       List.find_opt
         (fun name -> List.length (List.filter (( = ) name) names) > 1)
         names
     with
    | Some name -> Definitions.refuse "protocol_data declares %s twice" name
    | None -> ());
    items
  with
  | items ->
      Ok
        [
          {
            Output.path;
            text =
              R.text
                ~header:
                  (Banner.lines
                     ~from_:
                       "Protocol's printed tree: its tables' models, its \
                        schemas, OpenAPI documents and conformance corpus"
                     __FILE__)
                items;
          };
        ]
  | exception Definitions.Refused message ->
      Error [ { Decode.file = path; pointer = ""; message } ]

let writer : Writer.t option =
  Some { files; reference = (fun item -> module_ ^ "::" ^ loader item) }
