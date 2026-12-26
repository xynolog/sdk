(* Python's loader writer: xynolog_protocol_data
   (python/protocol-data/src/xynolog_protocol_data/__init__.py), the package
   only tests read, from the catalog. A function of
   the tree's root for each table, which reads the table as its type: the one
   types.py declares of the table's schema, where it declares one, and
   otherwise the one this module declares of the table's model
   (Python_types.model_declaration), each declaration named for the table's
   model and then its own name, the table's own [Table]. [schema], which
   reads a schema by its [$id]; a function for each OpenAPI document, which
   reads its bundle; and one for each suite of the conformance corpus, which
   reads each of its cases by its name. Each reads through its package's
   _printed.py, which is written by hand. The module lists every table's function, every
   schema's [$id] and each suite's cases. A test names what it reads as
   xynolog_protocol_data.<function>. *)

module M = Xynolog_protocol_model.Model
module P = Python_syntax

let path = "python/protocol-data/src/xynolog_protocol_data/__init__.py"

(* [file], a path from Protocol's root, from specs/src. *)
let in_specs file =
  let prefix = Repository.specs ^ "/" in
  if String.starts_with ~prefix file then
    String.sub file (String.length prefix)
      (String.length file - String.length prefix)
  else invalid_arg (file ^ " is not under " ^ prefix)

let document_function (d : Catalog.document) =
  String.map
    (function '/' -> '_' | c -> c)
    (Filename.remove_extension (in_specs d.path))

let suite_function (s : Catalog.suite) = s.name ^ "_suite"
let schema_function_name = "schema"
let suite_files (s : Catalog.suite) = "_" ^ Text.upper_snake s.name ^ "_SUITE"
let suite_cases (s : Catalog.suite) = Text.upper_snake s.name ^ "_CASES"

let function_name (item : Catalog.item) =
  match item with
  | Table t -> t.model.model_name
  | Schema _ -> schema_function_name
  | Document d -> document_function d
  | Suite s -> suite_function s

(* The type types.py declares of [table]'s schema, if it declares one. *)
let declared (table : Catalog.table) =
  match table.typed with Carried n | Rooted n -> Some n | From_model -> None

(* The name this module gives the declaration [decl] of [table]'s model. *)
let declaration_name (table : Catalog.table) decl =
  Text.pascal table.model.model_name
  ^ if decl = "t" then "Table" else Text.pascal decl

let table_type table =
  match declared table with Some n -> n | None -> declaration_name table "t"

let decl_name : M.decl -> string = function
  | Record (n, _) | Enum (n, _) | Variant (n, _) -> n

let declarations (table : Catalog.table) =
  match declared table with
  | Some _ -> []
  | None ->
      List.map
        (fun decl ->
          ( declaration_name table (decl_name decl),
            Python_types.model_declaration ~named:(declaration_name table) decl
          ))
        table.model.decls

let root = { P.param = "root"; type_ = P.Name "Path"; default = None }

let def name ~params ~returns ~doc body =
  P.Def
    {
      is_async = false;
      name;
      self = false;
      params;
      keyword_only = [];
      returns;
      doc = Some (P.Wrapped doc);
      body = [ P.Return body ];
    }

let table_function (table : Catalog.table) =
  let t = table_type table in
  def table.model.model_name ~params:[ root ] ~returns:(P.Name t)
    ~doc:(Printf.sprintf "`%s`, read as `%s`." (in_specs table.path) t)
    (P.call "read_model"
       [ P.item (P.Name "root"); P.item (P.Str table.path); P.item (P.Name t) ])

let schema_function =
  def schema_function_name
    ~params:
      [ root; { P.param = "schema_id"; type_ = P.Name "str"; default = None } ]
    ~returns:(P.Name "JsonValue")
    ~doc:"The schema whose `$id` is `schema_id`, as the JSON it is."
    (P.call "read_json"
       [
         P.item (P.Name "root");
         P.item (P.sub "_SCHEMAS" [ P.item (P.Name "schema_id") ]);
       ])

let document_function_def (d : Catalog.document) =
  def (document_function d) ~params:[ root ] ~returns:(P.Name "JsonValue")
    ~doc:
      (Printf.sprintf "`%s`, bundled as one file, as the JSON it is."
         (in_specs d.path))
    (P.call "read_json" [ P.item (P.Name "root"); P.item (P.Str d.bundle) ])

let suite_function_def (s : Catalog.suite) =
  def (suite_function s) ~params:[ root ]
    ~returns:
      (P.sub "Mapping" [ P.item (P.Name "str"); P.item (P.Name "JsonValue") ])
    ~doc:
      (Printf.sprintf
         "Each case of the conformance corpus's `%s` suite, by its name, as \
          the JSON it is."
         s.name)
    (P.call "read_cases"
       [ P.item (P.Name "root"); P.item (P.Name (suite_files s)) ])

(* A constant mapping of [entries], each a key and its value. *)
let mapping ?about ~doc ~value_type name entries =
  P.assign ?about name
    ~annotation:
      (P.sub "Final"
         [
           P.item (P.sub "Mapping" [ P.item (P.Name "str"); P.item value_type ]);
         ])
    ~value:
      (P.call "MappingProxyType"
         [
           P.item
             (P.Dict
                (P.items ~magic:true
                   (List.map (fun (k, v) -> P.entry (P.Str k) v) entries)));
         ])
    ~doc:(P.Wrapped doc)

(* A tuple of the keys of the mapping [of_]. *)
let keys ~doc name of_ =
  P.assign name
    ~annotation:
      (P.sub "Final"
         [ P.item (P.sub "tuple" [ P.item (P.Name "str"); P.item P.Ellipsis ]) ])
    ~value:(P.call "tuple" [ P.item (P.Name of_) ])
    ~doc:(P.Wrapped doc)

(* Each name given twice, of [names]. *)
let repeated names =
  List.sort compare names
  |> List.fold_left
       (fun (previous, found) n ->
         (Some n, if previous = Some n then n :: found else found))
       (None, [])
  |> snd

let text (catalog : Catalog.t) =
  let tables = catalog.tables in
  let declared_types =
    List.sort_uniq compare (List.filter_map declared tables)
  in
  let decls = List.concat_map declarations tables in
  let written_types = List.map fst decls in
  (match repeated (declared_types @ written_types) with
  | [] -> ()
  | names ->
      Definitions.refuse "xynolog_protocol_data would declare %s twice"
        (String.concat ", " names));
  let read = List.concat_map (fun (_, d) -> Python_types.names_read d) decls in
  let used n = List.mem n read in
  let functions =
    List.map (fun (t : Catalog.table) -> t.model.model_name) tables
    @ [ schema_function_name ]
    @ List.map document_function catalog.documents
    @ List.map suite_function catalog.suites
  in
  let constants =
    [ "SCHEMA_IDS"; "TABLES" ] @ List.map suite_cases catalog.suites
  in
  P.text
    {
      header =
        Banner.python_lines
          ~from_:
            "the model of each table of protocol/specs/src, its schemas, its \
             OpenAPI documents and its conformance corpus"
          __FILE__;
      doc =
        Wrapped
          "Protocol's printed tree, read into xynolog's types: each table as \
           its type, each schema by its `$id` and each OpenAPI document as the \
           JSON it is, and each suite of the conformance corpus, its cases by \
           name. Each function reads the tree at `root`, where a test suite \
           lays it.";
      imports =
        [
          [ P.From ("__future__", [ "annotations" ]) ];
          [
            P.From ("collections.abc", [ "Callable"; "Mapping" ]);
            P.From ("pathlib", [ "Path" ]);
            P.From ("types", [ "MappingProxyType" ]);
            P.From
              ( "typing",
                List.filter
                  (fun n -> n = "Final" || used n)
                  [ "Annotated"; "Final"; "Literal" ] );
          ];
          [
            P.From
              ( "pydantic",
                List.filter
                  (fun n -> n = "JsonValue" || used n)
                  [ "Field"; "JsonValue" ] );
            P.From ("xynolog.model", [ "WireModel" ]);
            P.From ("xynolog.types", declared_types);
          ];
          [
            P.From
              ( "xynolog_protocol_data._printed",
                [ "read_cases"; "read_json"; "read_model" ] );
          ];
        ];
      body =
        [
          P.assign "__all__"
            ~value:
              (P.List
                 (P.items ~magic:true
                    (List.map
                       (fun n -> P.item (P.Str n))
                       (List.sort compare
                          (written_types @ functions @ constants)))));
        ]
        @ List.map snd decls
        @ [
            mapping "_SCHEMAS" ~value_type:(P.Name "str")
              ~doc:"Each schema's file, by its `$id`."
              (List.map
                 (fun (s : Catalog.schema) -> (s.id, P.Str s.path))
                 catalog.schemas);
            keys "SCHEMA_IDS" "_SCHEMAS" ~doc:"Every schema's `$id`.";
          ]
        @ List.concat_map
            (fun (s : Catalog.suite) ->
              [
                mapping (suite_files s) ~value_type:(P.Name "str")
                  ~doc:
                    (Printf.sprintf "Each file of the `%s` suite, by its case."
                       s.name)
                  (List.map
                     (fun (c : Catalog.case) -> (c.name, P.Str c.path))
                     s.cases);
                keys (suite_cases s) (suite_files s)
                  ~doc:
                    (Printf.sprintf "Every case of the `%s` suite, by name."
                       s.name);
              ])
            catalog.suites
        @ List.map table_function tables
        @ [ schema_function ]
        @ List.map document_function_def catalog.documents
        @ List.map suite_function_def catalog.suites
        @ [
            mapping "TABLES"
              ~value_type:
                (P.sub "Callable"
                   [
                     P.item (P.List (P.items [ P.item (P.Name "Path") ]));
                     P.item (P.Name "WireModel");
                   ])
              ~doc:"Every table's function, by the table's model's name."
              (List.map
                 (fun (t : Catalog.table) ->
                   (t.model.model_name, P.Name t.model.model_name))
                 tables);
          ];
    }

let files (catalog : Catalog.t) =
  match text catalog with
  | text -> Ok [ { Output.path; text } ]
  | exception Definitions.Refused message ->
      Error [ { Decode.file = path; pointer = ""; message } ]

let writer : Writer.t option =
  Some
    {
      files;
      reference = (fun item -> "xynolog_protocol_data." ^ function_name item);
    }
