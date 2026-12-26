(* C#'s loader writer: Xynolog.Tests.ProtocolData, in the SDK's test project
   (Generated/ProtocolData/ProtocolData.g.cs), which no package holds, from
   the catalog. A method of the tree's root for each table, which reads the
   table as its type: the one Xynolog.Types has of the table's schema, where
   it has one, and otherwise the one this writer declares of the table's
   model, in Xynolog.Tests (Csharp_sdk.Table_models), a file of them per table.
   [Schema], which reads a schema by its [$id]; a method for each OpenAPI
   document, which reads its bundle; and one for each suite of the
   conformance corpus, which reads each of its cases, by its name. Each reads
   through ProtocolTree, which is written by hand. Beside them the lists of
   what it has: every table, with its method, and every schema's [$id]. A
   test reads an item as ProtocolData.<Member>. Registered here, and nowhere
   else, it makes coverage_census.exe refuse each hand-written read of the
   printed tree under csharp/, and hold the tests Case_coverage names for C#
   to reading through it. *)

module C = Csharp_syntax
module Table_models = Csharp_sdk.Table_models

let class_ = "ProtocolData"
let directory = "csharp/sdk/tests/Xynolog.Tests/Generated/ProtocolData/"
let protocol_tree = "global::" ^ Table_models.namespace ^ ".ProtocolTree."
let json = C.T "global::System.Text.Json.JsonElement"
let collections = "global::System.Collections.Generic."
let list t = C.Generic (collections ^ "IReadOnlyList", [ t ])

(* The record each table of [Tables] is, and each case of a suite. *)
let listed_table = "Table"
let corpus_case = "CorpusCase"

(* An item's member of the class. *)
let member : Catalog.item -> string = function
  | Table table -> Text.pascal table.model.model_name
  | Schema _ -> "Schema"
  | Document document ->
      Text.pascal
        (String.map
           (function '.' | '-' -> '_' | c -> c)
           (Filename.remove_extension (Filename.basename document.bundle)))
  | Suite suite -> Text.pascal suite.name ^ "Suite"

let reference item = class_ ^ "." ^ member item

(* The type a table is read as. *)
let table_type (table : Catalog.table) =
  match table.typed with
  | Carried name | Rooted name -> C.T ("global::Xynolog.Types." ^ name)
  | From_model -> C.T (Table_models.qualified ~model:table.model.model_name "t")

let root : C.param = { by = `Value; type_ = T "string"; name = "root" }

let method_ ~doc ~returns ?(params = [ root ]) name value =
  C.Documented
    ( doc,
      C.Method
        {
          modifiers = [ Public; Static ];
          returns;
          name;
          params;
          body = Arrow value;
        } )

let load_json file =
  C.Call (Name (protocol_tree ^ "LoadJson"), [], [ Arg (Name "root"); Arg file ])

let table_method (table : Catalog.table) =
  let type_ = table_type table in
  method_ (member (Table table)) ~returns:type_
    ~doc:(table.path ^ " of the tree laid at root, as its type.")
    (C.Call
       ( Name (protocol_tree ^ "Load"),
         [ type_ ],
         [ Arg (Name "root"); Arg (Str table.path) ] ))

let schema_method (catalog : Catalog.t) =
  method_ "Schema" ~returns:json
    ~params:[ root; { by = `Value; type_ = T "string"; name = "id" } ]
    ~doc:"The schema whose $id is id, of the tree laid at root, as its JSON."
    (load_json
       (C.Switch
          ( Name "id",
            List.map
              (fun (s : Catalog.schema) -> (C.Value (Str s.id), C.Str s.path))
              catalog.schemas
            @ [
                ( C.Discard,
                  C.Throw
                    (New
                       {
                         type_ = Some (T "global::System.ArgumentException");
                         args =
                           Some
                             [
                               Arg
                                 (Str "Protocol states no schema of this $id.");
                               Arg (Nameof "id");
                             ];
                         init = None;
                       }) );
              ] )))

let document_method (document : Catalog.document) =
  method_
    (member (Document document))
    ~returns:json
    ~doc:
      (document.path
     ^ ", bundled as one file, of the tree laid at root, as its JSON.")
    (load_json (Str document.bundle))

let suite_method (suite : Catalog.suite) =
  method_ (member (Suite suite)) ~returns:(list (T corpus_case))
    ~doc:
      ("Each case of the conformance corpus's " ^ suite.name
     ^ " suite, of the tree laid at root, by its name, as its JSON.")
    (C.Collection
       (List.map
          (fun (c : Catalog.case) ->
            C.New
              {
                type_ = None;
                args = Some [ Arg (Str c.name); Arg (load_json (Str c.path)) ];
                init = None;
              })
          suite.cases))

let listed ~doc ~type_ name values =
  C.Documented
    ( doc,
      C.Property
        {
          attributes = [];
          modifiers = [ Public; Static ];
          type_ = list type_;
          name;
          accessors = [ Get ];
          value = Some (C.Collection values);
        } )

let record ~doc name params =
  C.Documented
    ( doc,
      C.Nested
        (Type
           {
             attributes = [];
             modifiers = [ Public; Sealed ];
             kind = Record;
             name;
             generics = [];
             params =
               Some
                 (List.map
                    (fun (type_, name) : C.param ->
                      { by = `Value; type_; name })
                    params);
             base = None;
             body = None;
           }) )

let protocol_data (catalog : Catalog.t) =
  let tables = List.map table_method catalog.tables in
  let members =
    List.map (fun t -> member (Table t)) catalog.tables
    @ List.map (fun d -> member (Document d)) catalog.documents
    @ List.map (fun s -> member (Suite s)) catalog.suites
    @ [ "Schema"; "SchemaIds"; "Tables"; listed_table; corpus_case ]
  in
  Table_models.distinct "member" class_ members;
  C.Type
    {
      attributes = [];
      modifiers = [ Public; Static ];
      kind = Class;
      name = class_;
      generics = [];
      params = None;
      base = None;
      body =
        Some
          ( Spaced,
            tables
            @ [ schema_method catalog ]
            @ List.map document_method catalog.documents
            @ List.map suite_method catalog.suites
            @ [
                listed ~type_:(T listed_table) "Tables"
                  ~doc:"Every table of the tree, by its file, with its method."
                  (List.map
                     (fun (t : Catalog.table) ->
                       C.New
                         {
                           type_ = None;
                           args =
                             Some
                               [
                                 Arg (Str t.path); Arg (Name (member (Table t)));
                               ];
                           init = None;
                         })
                     catalog.tables);
                listed ~type_:(T "string") "SchemaIds"
                  ~doc:"The $id of every schema of the tree."
                  (List.map
                     (fun (s : Catalog.schema) -> C.Str s.id)
                     catalog.schemas);
                record listed_table
                  ~doc:
                    "A table of the tree: its file, and the method that reads \
                     it."
                  [
                    (T "string", "File");
                    ( C.Generic
                        ("global::System.Func", [ T "string"; T "object" ]),
                      "Load" );
                  ];
                record corpus_case
                  ~doc:
                    "A case of the conformance corpus: its name and its JSON."
                  [ (T "string", "Name"); (json, "Json") ];
              ] );
    }

let file ~from_ ~nullable path decls =
  {
    Output.path;
    text =
      C.text
        {
          header = Banner.lines ~from_ __FILE__;
          nullable;
          usings = [];
          namespace = Table_models.namespace;
          decls;
        };
  }

let table_file (table : Catalog.table) =
  match table.typed with
  | Carried _ | Rooted _ -> Ok None
  | From_model -> (
      match Table_models.declarations table.model with
      | Error message -> Error message
      | Ok decls -> (
          match
            file ~nullable:true
              ~from_:("the model of " ^ table.path)
              (directory
              ^ Table_models.name ~model:table.model.model_name "t"
              ^ ".g.cs")
              decls
          with
          | written -> Ok (Some written)
          | exception Invalid_argument message -> Error message))

let files (catalog : Catalog.t) =
  let written, refused =
    List.partition_map
      (fun (table : Catalog.table) ->
        match table_file table with
        | Ok file -> Left file
        | Error message ->
            Right { Decode.file = table.model.path; pointer = ""; message })
      catalog.tables
  in
  match refused with
  | _ :: _ -> Error refused
  | [] -> (
      match
        file ~nullable:false
          ~from_:
            "the tree Protocol prints: its tables, schemas, OpenAPI documents \
             and conformance corpus"
          (directory ^ class_ ^ ".g.cs")
          [ protocol_data catalog ]
        :: List.filter_map Fun.id written
      with
      | files -> Ok files
      | exception (Csharp_sdk.Models.Refused message | Invalid_argument message)
        ->
          Error [ { Decode.file = ""; pointer = ""; message } ])

let writer : Writer.t option = Some { files; reference }
