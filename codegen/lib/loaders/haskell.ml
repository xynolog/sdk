(* Haskell's loader writer: module Xynolog.ProtocolData of the xynolog
   package, which a test of this repository's or of a product's imports
   qualified as ProtocolData to read Protocol's printed tree, laid at the
   root it names. For each table, a function that reads it as its type:
   Xynolog.Types', where Roots gives the table one ([Catalog.typed]) or
   Xynolog.Tables carries it ([Haskell_sdk.Carried_tables]), else one this
   module declares from the table's model ([Haskell_sdk.Table_models]). For
   each schema, by its $id, each OpenAPI document, bundled, and each suite of
   the corpus, the JSON as it is. Beside them the lists of what it has: every
   table, with its loader's read of it written back as JSON and the file as
   JSON, and every schema's $id. Each reads through Xynolog.Internal.PrintedTree, which reads
   a file of the tree as it is printed and fails, naming the file, where the
   tree is not laid as the model says. *)

module H = Haskell_syntax
module Models = Haskell_sdk.Models
module Table_models = Haskell_sdk.Table_models
module Carried_tables = Haskell_sdk.Carried_tables

let modu = "ProtocolData"
let module_name = "Xynolog." ^ modu
let lower_camel name = String.uncapitalize_ascii (Text.pascal name)

(* A document's name: its bundle's, which names the area of a service's
   own. *)
let document_name (document : Catalog.document) =
  lower_camel (Filename.remove_extension (Filename.basename document.bundle))

let loader : Catalog.item -> string = function
  | Table table -> lower_camel table.model.model_name
  | Schema _ -> "schema"
  | Document document -> document_name document
  | Suite suite -> suite.name ^ "Suite"

let reference item = modu ^ "." ^ loader item

(* The type Xynolog.Types has of [table], where it has one. *)
let sdk_type (table : Catalog.table) =
  match table.typed with
  | Carried name | Rooted name -> Some name
  | From_model when List.mem table.model.path Carried_tables.client_tables ->
      Some (Carried_tables.name table.model.path)
  | From_model -> None

let table_type (table : Catalog.table) =
  match sdk_type table with
  | Some name -> H.T_name ("Types." ^ name)
  | None -> H.T_name (Table_models.name ~model:table.model.model_name "t")

let reads t = H.T_fun (T_name "FilePath", T_apply ("IO", [ t ]))
let load path = H.Apply (Name "load", [ Name "root"; Str path ])

let read_from_root ~about name t body =
  H.Value
    {
      about;
      name;
      type_ = reads t;
      clauses = [ { patterns = [ Var "root" ]; body } ];
    }

let table_loader (table : Catalog.table) =
  read_from_root
    ~about:[ "The table " ^ table.path ^ " of the tree laid at root." ]
    (loader (Table table)) (table_type table) (load table.path)

let tables_list (catalog : Catalog.t) =
  [
    H.record "Table" ~constructor:"Table"
      ~about:
        [
          "A table of Protocol's: its file in the tree; its loader's read of \
           it from the tree laid at a root, written back as JSON; and the file \
           as JSON, as the tree states it.";
        ]
      [
        ("tablePath", T_name "FilePath");
        ("tableRead", reads (T_name "Value"));
        ("tableStated", reads (T_name "Value"));
      ];
    H.value "tables"
      ~about:[ "Every table of Protocol's, in its model's order." ]
      (T_list (T_name "Table"))
      (List
         (List.map
            (fun (table : Catalog.table) ->
              H.Apply
                ( Name "Table",
                  [
                    Str table.path;
                    Compose
                      ( Apply (Name "fmap", [ Name "toJSON" ]),
                        Name (loader (Table table)) );
                    Apply (Name "flip", [ Name "load"; Str table.path ]);
                  ] ))
            catalog.tables));
  ]

let schemas (catalog : Catalog.t) =
  [
    H.value "schemaIds"
      ~about:[ "Every schema's $id, in its files' order." ]
      (T_list (T_name "Text"))
      (List (List.map (fun (s : Catalog.schema) -> H.Str s.id) catalog.schemas));
    H.Private
      (H.value "schemaFiles"
         (T_apply ("Map.Map", [ T_name "Text"; T_name "FilePath" ]))
         (Apply
            ( Name "Map.fromList",
              [
                List
                  (List.map
                     (fun (s : Catalog.schema) ->
                       H.Tuple [ Str s.id; Str s.path ])
                     catalog.schemas);
              ] )));
    H.Value
      {
        about =
          [
            "The schema whose $id is schemaId, of the tree laid at root, as \
             its JSON. Protocol states no schema of any other $id than \
             schemaIds names.";
          ];
        name = "schema";
        type_ =
          T_fun
            ( T_name "FilePath",
              T_fun (T_name "Text", T_apply ("IO", [ T_name "Value" ])) );
        clauses =
          [
            {
              patterns = [ Var "root"; Var "schemaId" ];
              body =
                Apply
                  ( Name "maybe",
                    [
                      Apply
                        ( Name "ioError",
                          [
                            Apply
                              ( Name "userError",
                                [
                                  Infix
                                    ( Str "no schema's $id is ",
                                      [
                                        ( "++",
                                          Apply
                                            (Name "show", [ Name "schemaId" ])
                                        );
                                      ] );
                                ] );
                          ] );
                      Apply (Name "load", [ Name "root" ]);
                      Apply
                        ( Name "Map.lookup",
                          [ Name "schemaId"; Name "schemaFiles" ] );
                    ] );
            };
          ];
      };
  ]

let document_loader (document : Catalog.document) =
  read_from_root
    ~about:
      [
        "The OpenAPI document " ^ document.path ^ ", bundled as one file, "
        ^ document.bundle ^ ", of the tree laid at root, as its JSON.";
      ]
    (loader (Document document))
    (T_name "Value") (load document.bundle)

let corpus_case =
  H.record "CorpusCase" ~constructor:"CorpusCase" ~deriving:[ "Eq"; "Show" ]
    ~about:
      [ "A case of a suite of the conformance corpus: its name, and its JSON." ]
    [ ("corpusCaseName", T_name "Text"); ("corpusCaseJson", T_name "Value") ]

let suite_loader (suite : Catalog.suite) =
  read_from_root
    ~about:
      [
        "Every case of the corpus's " ^ suite.name
        ^ " suite, of the tree laid at root: its layers' in their order, each \
           layer's by name.";
      ]
    (loader (Suite suite)) (T_list (T_name "CorpusCase"))
    (Apply
       ( Name "sequence",
         [
           List
             (List.map
                (fun (c : Catalog.case) ->
                  H.Infix
                    ( Apply (Name "CorpusCase", [ Str c.name ]),
                      [ ("<$>", load c.path) ] ))
                suite.cases);
         ] ))

(* Each name [decls] declare, by namespace: its types, its constructors, and
   its values, the fields of its records among them. *)
let declared decls =
  let rec of_decl = function
    | H.Private d -> of_decl d
    | Data { name; constructors; _ } ->
        ( [ name ],
          List.map (fun (c : H.constructor) -> c.constructor) constructors,
          List.concat_map
            (fun (c : H.constructor) ->
              match c.fields with
              | Named fields -> List.map fst fields
              | Positional _ -> [])
            constructors )
    | Record { name; constructor; fields; _ } ->
        ([ name ], [ constructor ], List.map fst fields)
    | Value { name; _ } -> ([], [], [ name ])
    | Values { values; _ } -> ([], [], List.map fst values)
    | Instance _ -> ([], [], [])
    | (Newtype _ | Gadt _ | Reexport _ | Alias _ | Class _) as d ->
        invalid_arg
          ("Haskell loaders: no rule names what this declares: "
          ^ String.concat "\n" (H.decl d))
  in
  List.fold_left
    (fun (types, constructors, values) d ->
      let t, c, v = of_decl d in
      (types @ t, constructors @ c, values @ v))
    ([], [], []) decls

(* The names declared more than once among [names]. *)
let repeated names =
  List.sort_uniq String.compare
    (List.filter
       (fun name -> List.length (List.filter (( = ) name) names) > 1)
       names)

let refused file message = { Decode.file; pointer = ""; message }

let files (catalog : Catalog.t) =
  let typed =
    List.filter_map
      (fun (table : Catalog.table) ->
        match sdk_type table with
        | Some _ -> None
        | None ->
            Some
              (Result.map_error (refused table.path)
                 (Table_models.decls table.model)))
      catalog.tables
  in
  match
    List.partition_map (function Ok d -> Left d | Error e -> Right e) typed
  with
  | types, [] -> (
      let body =
        List.concat types @ tables_list catalog
        @ List.map table_loader catalog.tables
        @ schemas catalog
        @ List.map document_loader catalog.documents
        @ (corpus_case :: List.map suite_loader catalog.suites)
      in
      let path = H.path ~under:"generated" module_name in
      let types, constructors, values = declared body in
      match
        List.concat_map
          (fun (namespace, names) ->
            List.map
              (fun name ->
                refused path (namespace ^ " " ^ name ^ " is declared twice"))
              (repeated names))
          [
            ("the type", types);
            ("the constructor", constructors);
            ("the value", values);
          ]
      with
      | [] ->
          let used = H.uses body in
          let tree =
            List.filter
              (fun name -> List.mem name used.values)
              [ "load"; "constant"; "statedConstant"; "onlyMembers" ]
          in
          Ok
            [
              H.file ~under:"generated"
                {
                  banner =
                    Banner.lines ~from_:"the catalog of Protocol's printed tree"
                      __FILE__;
                  extensions = [ "OverloadedStrings" ];
                  name = module_name;
                  imports =
                    Models.imports body []
                    @ [
                        H.import "Xynolog.Internal.PrintedTree"
                          ~items:(List.map (fun n -> H.Plain n) tree);
                        H.import "Xynolog.Types" ~qualified:"Types";
                      ];
                  body;
                };
            ]
      | twice -> Error twice)
  | _, refusals -> Error refusals

let writer : Writer.t option = Some { files; reference }
