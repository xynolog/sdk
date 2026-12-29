(* Swift's loader writer: enum ProtocolData of the package's target
   XynologProtocolData (swift/sdk/Tests/XynologProtocolData), which tests read
   Protocol's printed tree through, laid at the root they name. No product of
   the SDK's holds it, so no application builds it; the artifact bundle
   carries it as a package of its own. For each table, a function that reads
   it as its type: the models', where Roots gives the table one
   ([Catalog.typed]), else one ProtocolData declares, written from the table's
   model ([Swift_sdk.Table_models], ProtocolDataTables.swift). For each
   schema, by its $id, each OpenAPI document, bundled, and each suite of the
   corpus, the JSON as it is. Beside them the lists of what it has: every
   table, with its loader, and every schema's $id. Each reads through
   readPrinted (the target's PrintedTree.swift), which throws where the tree
   is not laid as the model says. *)

module S = Swift_syntax
module Models = Swift_sdk.Models
module Table_models = Swift_sdk.Table_models

let owner = "ProtocolData"
let directory = "swift/sdk/Tests/XynologProtocolData/Generated"
let loaders_path = directory ^ "/ProtocolData.swift"
let tables_path = directory ^ "/ProtocolDataTables.swift"

(* The type [table] reads as: the models' of the name Roots gives it, else
   the one ProtocolData declares of its model. *)
let table_type (table : Catalog.table) =
  match table.typed with
  | Carried name | Rooted name -> S.Named name
  | From_model -> S.Named (Table_models.name ~owner:table.model.model_name "t")

(* A document's name: its bundle's, which names the area of a service's
   own. *)
let document_name (document : Catalog.document) =
  Models.member_name
    (Filename.remove_extension (Filename.basename document.bundle))

let loader : Catalog.item -> string = function
  | Table table -> Models.member_name table.model.model_name
  | Schema _ -> "schema"
  | Document document -> document_name document
  | Suite suite -> Models.member_name suite.name ^ "Suite"

let reference item = owner ^ "." ^ loader item
let name = Models.name
let arg = Models.arg
let labelled = Models.labelled
let decl = Models.decl
let url = S.Named "URL"
let root = { S.label = Some "_"; name = "root"; type_ = url; default = None }

(* readPrinted of [path], from root. *)
let read path =
  S.Try
    (labelled (name "readPrinted")
       [ { label = None; value = name "root" }; { label = None; value = path } ])

let static_func ~doc ~params ~result n body =
  decl ~doc [ "public"; "static" ]
    (S.Func
       {
         name = n;
         generics = [];
         params;
         async = false;
         throws = true;
         result = Some result;
         body = Models.line_block body;
       })

let table_loader (table : Catalog.table) =
  static_func
    ~doc:[ table.path ^ " of the tree laid at `root`." ]
    ~params:[ root ] ~result:(table_type table) (loader (Table table))
    [ S.Return (Some (read (S.String table.path))) ]

let property ?(doc = []) modifiers n type_ value =
  decl ~doc modifiers
    (S.Property
       { var = false; name = n; type_ = Some type_; value = Some value })

let stored n type_ =
  decl [ "public" ]
    (S.Property { var = false; name = n; type_ = Some type_; value = None })

let table_struct =
  decl
    ~doc:
      [
        "A table of Protocol's: its file in the tree, and its loader, which \
         reads it as its type, which writes it back.";
      ]
    [ "public" ]
    (S.Struct
       {
         name = "Table";
         generics = [];
         inherits = [ S.Named "Sendable" ];
         layout = S.Lines;
         members =
           [
             stored "file" (S.Named "String");
             stored "load"
               (S.Function
                  {
                    sendable = true;
                    params = [ url ];
                    async_ = false;
                    throws = true;
                    result =
                      S.Any
                        (S.Composition
                           [ S.Named "Encodable"; S.Named "Sendable" ]);
                  });
           ];
       })

let tables_list (catalog : Catalog.t) =
  property
    ~doc:[ "Every table of Protocol's, in its model's order." ]
    [ "public"; "static" ] "tables" (S.Array_of (S.Named "Table"))
    (S.Array
       ( S.Lines,
         List.map
           (fun (table : Catalog.table) ->
             labelled (name "Table")
               [
                 arg "file" (S.String table.path);
                 arg "load" (Models.member (name owner) (loader (Table table)));
               ])
           catalog.tables ))

let schemas (catalog : Catalog.t) =
  [
    property
      ~doc:[ "Every schema's $id, in its files' order." ]
      [ "public"; "static" ] "schemaIds" (S.Array_of (S.Named "String"))
      (S.Array
         ( S.Lines,
           List.map (fun (s : Catalog.schema) -> S.String s.id) catalog.schemas
         ));
    property
      ~doc:[ "Each schema's file, by its $id." ]
      [ "static" ] "schemaFiles"
      (S.Dictionary_of (S.Named "String", S.Named "String"))
      (S.Dictionary
         ( S.Lines,
           List.map
             (fun (s : Catalog.schema) -> (S.String s.id, S.String s.path))
             catalog.schemas ));
    static_func
      ~doc:
        [
          "The schema whose $id is `id`, of the tree laid at `root`, as its \
           JSON. Protocol states";
          "no schema of any other $id than `schemaIds` names.";
        ]
      ~params:
        [
          root;
          {
            S.label = Some "_";
            name = "id";
            type_ = S.Named "String";
            default = None;
          };
        ]
      ~result:Models.json_value "schema"
      [
        S.Guard
          {
            conditions =
              [
                S.Let_bound
                  ( "file",
                    S.Subscript
                      ( name "schemaFiles",
                        [ { label = None; value = name "id" } ] ) );
              ];
            else_ =
              Models.inline_block
                [
                  S.Throw
                    (labelled (name "ProtocolDataFault")
                       [
                         arg "file" (name "id");
                         arg "fault"
                           (S.String "Protocol states no schema of this $id");
                       ]);
                ];
          };
        S.Return (Some (read (name "file")));
      ];
  ]

let document_loader (document : Catalog.document) =
  static_func
    ~doc:
      [
        "The OpenAPI document " ^ document.path ^ ", bundled as one file, "
        ^ document.bundle ^ ",";
        "of the tree laid at `root`, as its JSON.";
      ]
    ~params:[ root ] ~result:Models.json_value
    (loader (Document document))
    [ S.Return (Some (read (S.String document.bundle))) ]

let corpus_case =
  decl
    ~doc:
      [ "A case of a suite of the conformance corpus: its name, and its JSON." ]
    [ "public" ]
    (S.Struct
       {
         name = "CorpusCase";
         generics = [];
         inherits = [ S.Named "Sendable"; S.Named "Hashable" ];
         layout = S.Lines;
         members =
           [ stored "name" (S.Named "String"); stored "json" Models.json_value ];
       })

let suite_loader (suite : Catalog.suite) =
  static_func
    ~doc:
      [
        "Every case of the corpus's " ^ suite.name
        ^ " suite, of the tree laid at `root`: its layers' in";
        "their order, each layer's by name.";
      ]
    ~params:[ root ] ~result:(S.Array_of (S.Named "CorpusCase"))
    (loader (Suite suite))
    [
      S.Return
        (Some
           (S.Array
              ( S.Lines,
                List.map
                  (fun (c : Catalog.case) ->
                    labelled (name "CorpusCase")
                      [
                        arg "name" (S.String c.name);
                        arg "json" (read (S.String c.path));
                      ])
                  suite.cases )));
    ]

let banner from_ = Banner.lines ~from_ __FILE__

(* The types and the coding of the SDK's that the loaders read with, some of
   them its own alone. *)
let imports =
  [
    { S.module_ = "Foundation"; testable = false };
    { module_ = "Xynolog"; testable = true };
  ]

let files (catalog : Catalog.t) =
  match
    let modelled =
      List.filter
        (fun (t : Catalog.table) ->
          match t.typed with
          | Carried _ | Rooted _ -> false
          | From_model -> true)
        catalog.tables
    in
    let types =
      List.concat_map
        (fun (t : Catalog.table) -> Table_models.decls t.model)
        modelled
    in
    let loaders =
      [ table_struct; corpus_case ]
      @ List.map table_loader catalog.tables
      @ [ tables_list catalog ]
      @ schemas catalog
      @ List.map document_loader catalog.documents
      @ List.map suite_loader catalog.suites
    in
    Table_models.distinct owner
      (Table_models.declared types @ [ "Table"; "CorpusCase" ]);
    let extension members =
      decl []
        (S.Extension
           {
             name = owner;
             inherits = [];
             where_ = [];
             layout = S.Lines;
             members;
           })
    in
    [
      ( loaders_path,
        {
          S.banner = banner "the catalog of Protocol's printed tree";
          imports;
          decls =
            [
              ( S.Blank,
                decl
                  ~doc:
                    [
                      "Protocol's printed tree, read: each table as its type, \
                       each schema by its $id, each";
                      "OpenAPI document and each suite of the corpus as its \
                       JSON, of the tree laid at the root";
                      "a caller names.";
                    ]
                  [ "public" ]
                  (S.Enum
                     {
                       name = owner;
                       generics = [];
                       inherits = [ S.Named "Sendable" ];
                       layout = S.Lines;
                       members = loaders;
                     }) );
            ];
        } );
      ( tables_path,
        {
          S.banner =
            banner "the models of Protocol's tables that the models do not type";
          imports;
          decls = [ (S.Blank, extension types) ];
        } );
    ]
  with
  | files ->
      Ok
        (List.map
           (fun (path, file) -> { Output.path; text = S.print file })
           files)
  | exception Definitions.Refused message ->
      Error [ { Decode.file = "specs/src"; pointer = ""; message } ]

let writer : Writer.t option = Some { files; reference }
