(* Kotlin's loader writer: the object xynolog.protocoldata.ProtocolData of
   the Kotlin SDK's package, which a test of this repository's or of a
   product's calls to read Protocol's printed tree, laid at the root it
   names. For each table, a function that reads it as its type: the one
   xynolog.types has of it, where Roots gives the table one
   ([Catalog.typed]) or the SDK carries it ([Service_tables.client_tables]);
   else the table's own, written from its model beside the object
   ([Models]), a file each. For each schema, by its $id, each OpenAPI
   document, bundled, and each suite of the corpus, the JSON as it is.
   Beside them the lists of what it has: every table, with how it reads, and
   every schema's $id. Each reads through the SDK's own reader of a printed
   file (xynolog/protocoldata/Printed.kt), which reads strictly and fails
   loudly where the tree is not laid as the model says. *)

module K = Kotlin_syntax
module Models = Kotlin_sdk.Models
module Names = Kotlin_sdk.Names
module Service_tables = Kotlin_sdk.Service_tables

let package = Models.package
let object_ = "ProtocolData"

let path name =
  "kotlin/sdk/src/generated/kotlin/"
  ^ String.map (function '.' -> '/' | c -> c) package
  ^ "/" ^ name ^ ".kt"

let generated = K.annotation "Generated"
let jvm_static = K.annotation "JvmStatic"
let jvm_field = K.annotation "JvmField"

(* The name [table]'s model's types are named after. *)
let owner (table : Catalog.table) = Names.pascal table.model.model_name

(* The type xynolog.types has of [table], where it has one. *)
let typed (table : Catalog.table) =
  match table.typed with
  | Carried name | Rooted name -> Some name
  | From_model ->
      if List.mem table.model.path Service_tables.client_tables then
        Some (Service_tables.type_of table.model.path)
      else None

(* The type [table] reads as, named in full where it is xynolog.types'. *)
let table_type (table : Catalog.table) =
  match typed table with
  | Some name -> "xynolog.types." ^ name
  | None -> Models.table ~owner:(owner table)

(* A document's name: its bundle's, which names the area of a service's
   own. *)
let document_name (document : Catalog.document) =
  Filename.remove_extension (Filename.basename document.bundle)

let member : Catalog.item -> string = function
  | Table table -> Names.property_name table.model.model_name
  | Schema _ -> "schema"
  | Document document -> Names.property_name (document_name document)
  | Suite suite -> suite.name ^ "Suite"

let reference item = object_ ^ "." ^ member item
let root = K.param "root" (K.Type "Path")
let json = K.Type "JsonElement"
let serializer type_ = K.call (K.Member (K.Name type_, "serializer")) []

let table_loader (table : Catalog.table) =
  K.function_
    ~about:
      (K.Doc
         (Printf.sprintf "%s of the tree laid at `root`, read as `%s`."
            table.path
            (Models.after_package (table_type table))))
    ~annotations:[ jvm_static ] ~visibility:K.Public ~params:[ root ]
    ~returns:(K.Type (table_type table))
    (member (Table table))
    (K.Same_line
       (K.call (K.Name "readTable")
          [ K.Name "root"; K.Str table.path; serializer (table_type table) ]))

let tables_list (catalog : Catalog.t) =
  K.property
    ~about:
      (K.Doc
         "Every table of Protocol's, in its model's order: its loader's name, \
          and how it reads.")
    ~annotations:[ generated; jvm_field ] ~visibility:K.Public
    ~type_:(K.Generic ("List", [ K.Generic ("Table", [ K.Star ]) ]))
    ~value:
      (K.Below
         (K.call ~layout:K.Lines (K.Name "listOf")
            (List.map
               (fun (table : Catalog.table) ->
                 K.call (K.Name "Table")
                   [
                     K.Str (member (Table table));
                     K.Str table.path;
                     serializer (table_type table);
                   ])
               catalog.tables)))
    "TABLES"

let schemas (catalog : Catalog.t) =
  [
    K.property ~about:(K.Doc "Every schema's `$id`, in its files' order.")
      ~annotations:[ generated; jvm_field ] ~visibility:K.Public
      ~type_:(K.Generic ("List", [ K.Type "String" ]))
      ~value:
        (K.Below
           (K.call ~layout:K.Lines (K.Name "listOf")
              (List.map
                 (fun (s : Catalog.schema) -> K.Str s.id)
                 catalog.schemas)))
      "SCHEMA_IDS";
    K.property ~about:(K.Doc "Each schema's file, by its `$id`.")
      ~visibility:K.Private
      ~type_:(K.Generic ("Map", [ K.Type "String"; K.Type "String" ]))
      ~value:
        (K.Below
           (K.call ~layout:K.Lines (K.Name "mapOf")
              (List.map
                 (fun (s : Catalog.schema) ->
                   K.Binary (K.Str s.id, K.To, K.Str s.path))
                 catalog.schemas)))
      "SCHEMA_FILES";
    K.function_
      ~about:
        (K.Doc
           "The schema whose `$id` is `id`, of the tree laid at `root`, as its \
            JSON. Protocol states no schema of any other `$id` than \
            `SCHEMA_IDS` names.")
      ~annotations:[ jvm_static ] ~visibility:K.Public
      ~params:[ root; K.param "id" (K.Type "String") ]
      ~returns:json "schema"
      (K.Same_line
         (K.call (K.Name "readJson")
            [
              K.Name "root";
              K.call
                (K.Member (K.Name "SCHEMA_FILES", "getValue"))
                [ K.Name "id" ];
            ]));
  ]

let document_loader (document : Catalog.document) =
  K.function_
    ~about:
      (K.Doc
         (Printf.sprintf
            "The OpenAPI document %s, bundled as one file, %s, of the tree \
             laid at `root`, as its JSON."
            document.path document.bundle))
    ~annotations:[ jvm_static ] ~visibility:K.Public ~params:[ root ]
    ~returns:json
    (member (Document document))
    (K.Same_line
       (K.call (K.Name "readJson") [ K.Name "root"; K.Str document.bundle ]))

let suite_loader (suite : Catalog.suite) =
  K.function_
    ~about:
      (K.Doc
         (Printf.sprintf
            "Every case of the corpus's %s suite, of the tree laid at `root`: \
             its layers' in their order, each layer's by name."
            suite.name))
    ~annotations:[ jvm_static ] ~visibility:K.Public ~params:[ root ]
    ~returns:(K.Generic ("List", [ K.Type "CorpusCase" ]))
    (member (Suite suite))
    (K.Below
       (K.call ~layout:K.Lines (K.Name "listOf")
          (List.map
             (fun (c : Catalog.case) ->
               K.call (K.Name "CorpusCase")
                 [
                   K.Str c.name;
                   K.call (K.Name "readJson") [ K.Name "root"; K.Str c.path ];
                 ])
             suite.cases)))

(* Every name ProtocolData declares, each once. *)
let distinct names =
  List.iteri
    (fun i n ->
      if List.mem n (List.filteri (fun j _ -> j < i) names) then
        Names.refuse "%s: two members are named %s" object_ n)
    names

let imports =
  [
    "java.nio.file.Path";
    "kotlinx.serialization.SerialName";
    "kotlinx.serialization.Serializable";
    "kotlinx.serialization.builtins.ListSerializer";
    "kotlinx.serialization.builtins.MapSerializer";
    "kotlinx.serialization.builtins.nullable";
    "kotlinx.serialization.builtins.serializer";
    "kotlinx.serialization.json.JsonElement";
    "xynolog.Generated";
    "xynolog.types.Kind";
    "xynolog.types.Literal";
    "xynolog.types.Signature";
    "xynolog.types.SignatureUnionSerializer";
    "xynolog.types.WireNumber";
    "xynolog.types.WireNumberSerializer";
    "xynolog.types.WrapperSerializer";
  ]

(* A file of [decls], opening with what it is written from, importing those
   of [imports] they name. *)
let file ~from_ name decls =
  let named = K.referenced decls in
  {
    Output.path = path name;
    text =
      K.text
        {
          banner = Banner.lines ~from_ __FILE__;
          file_annotations = [];
          package;
          imports =
            List.filter
              (fun i -> List.mem (Models.after_package i) named)
              imports;
          decls;
        };
  }

let loaders (catalog : Catalog.t) =
  let members =
    List.map table_loader catalog.tables
    @ [ tables_list catalog ]
    @ schemas catalog
    @ List.map document_loader catalog.documents
    @ List.map suite_loader catalog.suites
  in
  distinct
    (List.filter_map
       (function
         | K.Function { name; _ } | K.Property { name; _ } -> Some name
         | _ -> None)
       members);
  file ~from_:"the catalog of Protocol's printed tree" object_
    [
      K.class_
        ~about:
          (K.Doc
             "Protocol's printed tree, read: each table as its type, each \
              schema by its `$id`, each OpenAPI document and each suite of the \
              conformance corpus as its JSON, each from the tree laid at the \
              root it is given; and the lists of every table and every \
              schema's `$id`.")
        ~annotations:[ generated ] ~visibility:K.Public ~members K.Object
        object_;
    ]

let files (catalog : Catalog.t) =
  match
    let modelled =
      List.filter (fun table -> typed table = None) catalog.tables
    in
    let types =
      List.map
        (fun (table : Catalog.table) ->
          (table, Models.decls ~owner:(owner table) table.model))
        modelled
    in
    Models.distinct
      (object_
      :: List.concat_map (fun (_, decls) -> Models.declared decls) types);
    List.map
      (fun ((table : Catalog.table), decls) ->
        file
          ~from_:("the model of " ^ table.path)
          (Models.table ~owner:(owner table))
          decls)
      types
    @ [ loaders catalog ]
  with
  | files -> Ok files
  | exception Names.Refused message ->
      Error [ { Decode.file = "the loaders' catalog"; pointer = ""; message } ]

let writer : Writer.t option = Some { files; reference }
