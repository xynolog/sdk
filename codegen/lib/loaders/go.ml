(* Go's loader writer: package protocoldata of the Go module
   (go/protocoldata), which a test of this repository's or of a product's
   imports to read Protocol's printed tree, laid at the root it names. For
   each table, a function that reads it as its schema's type: package api's,
   where the table is one api types (each carried table and each table Roots
   roots), else one of this package's, written from the table's model
   ([Go_types.Models]). For each schema, by its $id, each OpenAPI document,
   bundled, and each suite of the corpus, the JSON as it is. Beside them the
   lists of what it has: every table, with its loader, and every schema's
   $id. Each reads through internal/protocoltable, which reads a file of the
   tree strictly and fails loudly where the tree is not laid as the model
   says. *)

module G = Go_syntax
module Models = Go_types.Models

let package = "protocoldata"
let directory = "go/" ^ package
let tables_path = directory ^ "/tables_gen.go"
let loaders_path = directory ^ "/loaders_gen.go"
let api = "github.com/xynolog/sdk/go/api"
let protocoltable = "github.com/xynolog/sdk/go/internal/protocoltable"

(* The table's own type's name: its schema's, as package api names a
   carried table's. *)
let owner (table : Catalog.table) = Definitions.stem table.model.schema

(* Whether package api has [table]'s type: each table that is no case table
   and that Roots roots, and the client tables, which Roots does not root
   since every SDK carries them typed by their schemas. *)
let in_api (table : Catalog.table) =
  (not (Catalog.is_case_table table))
  && ((not (List.mem table.model.path Roots.unrooted_tables))
     || List.mem table.model.path Roots.client_tables)

let table_type table =
  if in_api table then G.Named ("api." ^ owner table) else G.Named (owner table)

(* A document's name: its bundle's, which names the area of a service's
   own. *)
let document_name (document : Catalog.document) =
  Text.pascal (Filename.remove_extension (Filename.basename document.bundle))

let loader : Catalog.item -> string = function
  | Table table -> "Load" ^ owner table
  | Schema _ -> "LoadSchema"
  | Document document -> "Load" ^ document_name document
  | Suite suite -> "Load" ^ Text.pascal suite.name ^ "Suite"

let reference item = package ^ "." ^ loader item
let json = G.Named "json.RawMessage"

let header from_ =
  G.verbatim
    ("Code generated from " ^ from_
   ^ " — DO NOT EDIT.\n\nRegenerate: make generate (" ^ Banner.writer __FILE__
   ^ ")")

(* protocoltable.Load of [path] as a [t], from root. *)
let load t path =
  G.Call
    ( G.Instance (G.Name "protocoltable.Load", [ t ]),
      [ G.Name "root"; G.Quoted path ] )

let root = [ ("root", G.Named "string") ]

let table_loader (table : Catalog.table) =
  G.func
    ~doc:
      (G.prose
         (Printf.sprintf "%s is %s of the tree laid at root."
            (loader (Table table)) table.path))
    ~params:root
    ~results:(G.Unnamed [ table_type table ])
    (loader (Table table))
    (G.Block [ G.Return [ load (table_type table) table.path ] ])

let tables_list (catalog : Catalog.t) =
  [
    G.Type
      {
        params = [];
        doc =
          G.prose
            "Table is a table of Protocol's: its type's name, and its loader, \
             which reads it as that type.";
        name = "Table";
        def =
          G.Struct
            {
              fields =
                [
                  {
                    G.doc = [];
                    names = [ "Name" ];
                    type_ = G.Named "string";
                    tag = None;
                  };
                  {
                    G.doc = [];
                    names = [ "Load" ];
                    type_ = G.Func_type ([ G.Named "string" ], [ G.Named "any" ]);
                    tag = None;
                  };
                ];
              spacing = Packed;
            };
      };
    G.Var
      (G.spec
         ~doc:
           (G.prose "Tables is every table of Protocol's, in its model's order.")
         "Tables"
         (G.lines ~of_:(G.Slice (G.Named "Table"))
            (List.map
               (fun (table : Catalog.table) ->
                 G.element
                   (G.inline
                      [
                        G.keyed "Name" (G.Quoted (owner table));
                        G.keyed "Load"
                          (G.call "protocoltable.Untyped"
                             [ G.Name (loader (Table table)) ]);
                      ]))
               catalog.tables)));
  ]

let schemas (catalog : Catalog.t) =
  [
    G.Var
      (G.spec
         ~doc:(G.prose "SchemaIDs is every schema's $id, in its files' order.")
         "SchemaIDs"
         (G.lines ~of_:(G.Slice (G.Named "string"))
            (List.map
               (fun (s : Catalog.schema) -> G.element (G.Quoted s.id))
               catalog.schemas)));
    G.Var
      (G.spec
         ~doc:(G.prose "schemaFiles is each schema's file, by its $id.")
         "schemaFiles"
         (G.lines
            ~of_:(G.Map (G.Named "string", G.Named "string"))
            (List.map
               (fun (s : Catalog.schema) ->
                 G.element ~key:(G.Quoted s.id) (G.Quoted s.path))
               catalog.schemas)));
    G.func
      ~doc:
        (G.prose
           "LoadSchema is the schema whose $id is id, of the tree laid at \
            root, as its JSON. Protocol states no schema of any other $id than \
            SchemaIDs names.")
      ~params:[ ("root", G.Named "string"); ("id", G.Named "string") ]
      ~results:(G.Unnamed [ json ]) "LoadSchema"
      (G.Block
         [
           G.Return
             [
               G.Call
                 ( G.Instance (G.Name "protocoltable.LoadNamed", [ json ]),
                   [ G.Name "root"; G.Name "schemaFiles"; G.Name "id" ] );
             ];
         ]);
  ]

let document_loader (document : Catalog.document) =
  G.func
    ~doc:
      (G.prose
         (Printf.sprintf
            "%s is the OpenAPI document %s, bundled as one file, %s, of the \
             tree laid at root, as its JSON."
            (loader (Document document))
            document.path document.bundle))
    ~params:root ~results:(G.Unnamed [ json ])
    (loader (Document document))
    (G.Block [ G.Return [ load json document.bundle ] ])

let corpus_case =
  G.Type
    {
      params = [];
      doc =
        G.prose
          "CorpusCase is a case of a suite of the conformance corpus: its \
           name, and its JSON.";
      name = "CorpusCase";
      def =
        G.Struct
          {
            fields =
              [
                {
                  G.doc = [];
                  names = [ "Name" ];
                  type_ = G.Named "string";
                  tag = None;
                };
                { G.doc = []; names = [ "JSON" ]; type_ = json; tag = None };
              ];
            spacing = Packed;
          };
    }

let suite_loader (suite : Catalog.suite) =
  G.func
    ~doc:
      (G.prose
         (Printf.sprintf
            "%s is every case of the corpus's %s suite, of the tree laid at \
             root: its layers' in their order, each layer's by name."
            (loader (Suite suite)) suite.name))
    ~params:root ~results:(G.Unnamed [ G.Slice (G.Named "CorpusCase") ])
    (loader (Suite suite))
    (G.Block
       [
         G.Return
           [
             G.lines ~of_:(G.Slice (G.Named "CorpusCase"))
               (List.map
                  (fun (c : Catalog.case) ->
                    G.element
                      (G.inline
                         [
                           G.keyed "Name" (G.Quoted c.name);
                           G.keyed "JSON" (load json c.path);
                         ]))
                  suite.cases);
           ];
       ])

(* Every name package protocoldata declares at its top level. *)
let declared decls =
  List.concat_map
    (function
      | G.Type { name; _ } -> [ name ]
      | Consts { specs; _ } | Vars { specs; _ } ->
          List.map (fun (s : G.spec) -> s.name) specs
      | Const s | Var s -> [ s.name ]
      | Func { receiver = None; name; _ } -> [ name ]
      | Func { receiver = Some _; _ } | Comment _ | Aliases _ | Adjacent _ -> [])
    decls

let files (catalog : Catalog.t) =
  let typed = List.filter (fun t -> not (in_api t)) catalog.tables in
  let types =
    List.concat_map
      (fun (t : Catalog.table) -> Models.decls ~owner:(owner t) t.model)
      typed
  in
  let loaders =
    tables_list catalog
    @ List.map table_loader catalog.tables
    @ schemas catalog
    @ List.map document_loader catalog.documents
    @ (corpus_case :: List.map suite_loader catalog.suites)
  in
  Models.distinct package (declared (types @ loaders));
  let used test import = if test then [ import ] else [] in
  Ok
    [
      {
        Output.path = tables_path;
        text =
          G.text
            {
              header =
                header
                  "the models of Protocol's tables that package api does not \
                   type";
              package;
              imports =
                [
                  used
                    (List.exists
                       (fun (t : Catalog.table) -> Models.holds_json t.model)
                       typed)
                    "encoding/json";
                  used
                    (List.exists
                       (fun (t : Catalog.table) -> Models.has_variant t.model)
                       typed)
                    protocoltable;
                ]
                |> List.filter (( <> ) []);
              decls = types;
            };
      };
      {
        Output.path = loaders_path;
        text =
          G.text
            {
              header = header "the catalog of Protocol's printed tree";
              package;
              imports = [ [ "encoding/json" ]; [ api; protocoltable ] ];
              decls = loaders;
            };
      };
    ]

let writer : Writer.t option = Some { files; reference }
