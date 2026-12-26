(* OCaml's loader writer: Protocol_data, a library of the SDK's tests
   (ocaml/sdk/test/protocol_data/protocol_data.ml), which its archive leaves
   out, from the catalog. A function of the tree's root for each table, which
   reads the table as its type: the module the SDK carries it as, where Roots
   gives it one to carry ([Catalog.Carried], [Ocaml_sdk.Service_tables]), by
   the name Xynolog gives it, the record Records reads
   from its schema's model, where Roots roots its schema ([Rooted]), and
   otherwise a module of this one, of the types its model declares
   ([Ocaml_sdk.Table_module]), named as the table's model is. [schema], which
   reads a schema by its [$id]; a function for each OpenAPI document, which
   reads its bundle; and one for each suite of the conformance corpus, which
   reads each of its cases, by its name. Each reads through Printed_tree,
   beside it, which is written by hand. Beside them the lists of what it
   has: every table, with its loader's read of it written back as JSON and
   the file as JSON, and every schema's [$id]. A test names what it reads as
   Protocol_data.<function>. *)

module M = Xynolog_protocol_model.Model
module O = Ocaml_syntax
module Table_module = Ocaml_sdk.Table_module

let module_ = "Protocol_data"
let path = "ocaml/sdk/test/protocol_data/protocol_data.ml"

(* [file], a path from Protocol's root, from specs/src. *)
let in_specs file =
  let prefix = Repository.specs ^ "/" in
  if String.starts_with ~prefix file then
    String.sub file (String.length prefix)
      (String.length file - String.length prefix)
  else invalid_arg (file ^ " is not under " ^ prefix)

let loader : Catalog.item -> string = function
  | Table t -> t.model.model_name
  | Schema _ -> "schema"
  | Document d ->
      String.map
        (function '/' -> '_' | c -> c)
        (Filename.remove_extension (in_specs d.path))
  | Suite s -> s.name ^ "_suite"

let reference item = module_ ^ "." ^ loader item

let table_module (t : Catalog.table) =
  String.capitalize_ascii t.model.model_name

let client (t : Catalog.table) = List.mem t.model.path Roots.client_tables

(* The module that declares [table]'s type: this one's own, or the one the
   SDK carries it as, which Xynolog gives a client's table by its own name
   and any other through Service_tables. *)
let type_module (t : Catalog.table) =
  match t.typed with
  | Carried _ when not (client t) -> "Service_tables." ^ table_module t
  | Carried _ | Rooted _ | From_model -> table_module t

(* The modules this one names, which no module it declares may hide. *)
let named (catalog : Catalog.t) =
  [
    "Fault";
    "Fun";
    "List";
    "Models";
    "Option";
    "Printed_tree";
    "Records";
    "Result";
    "Service_tables";
    "Stdlib";
    "Table_codec";
    "Yojson";
  ]
  @ List.filter_map
      (fun (t : Catalog.table) ->
        match t.typed with
        | Carried _ when client t -> Some (table_module t)
        | Carried _ | Rooted _ | From_model -> None)
      catalog.tables

let var = O.ident
let root = var "root"

(* [table]'s loader, of the tree laid at [root], and what writes its value
   as JSON. *)
let read (t : Catalog.table) =
  match t.typed with
  | Carried _ | From_model ->
      ( O.call "Printed_tree.decoded"
          [ root; O.string t.path; var (type_module t ^ ".t_of_json") ],
        var (type_module t ^ ".t_json") )
  | Rooted name ->
      let records = "Records." ^ Ocaml_sdk.Enums.module_name name in
      ( O.call (records ^ ".of_model")
          [
            O.call "Printed_tree.modelled"
              [ root; O.string t.path; Ocaml_sdk.Records.descriptor name ];
          ],
        O.fun_
          [ O.Pattern.var "value" ]
          (O.call "Printed_tree.written"
             [ O.call (records ^ ".to_json") [ var "value" ] ]) )

let table_loader (t : Catalog.table) =
  O.let_ (loader (Table t)) (O.fun_ [ O.Pattern.var "root" ] (fst (read t)))

let tables_list (catalog : Catalog.t) =
  [
    O.type_item
      (O.type_declaration "table"
         (O.Record
            [
              ("path", O.type_ "string");
              ("read", O.arrow (O.type_ "string") (O.type_ "Yojson.Safe.t"));
              ("stated", O.arrow (O.type_ "string") (O.type_ "Yojson.Safe.t"));
            ]));
    O.let_ "tables"
      ~about:
        "Every table of Protocol's, in its model's order: its file in the \
         tree; its loader's read of it from the tree laid at a root, written \
         back as JSON; and the file as JSON, as the tree states it."
      ~type_:(O.type_ "list" ~args:[ O.type_ "table" ])
      (O.list
         (List.map
            (fun (t : Catalog.table) ->
              O.record
                [
                  ("path", O.string t.path);
                  ( "read",
                    O.fun_
                      [ O.Pattern.var "root" ]
                      (O.apply
                         (snd (read t))
                         [ O.call (loader (Table t)) [ root ] ]) );
                  ( "stated",
                    O.fun_
                      [ O.Pattern.var "root" ]
                      (O.call "Printed_tree.json" [ root; O.string t.path ]) );
                ])
            catalog.tables));
  ]

let schemas (catalog : Catalog.t) =
  [
    O.let_ "schema_ids" ~about:"Every schema's $id, in its files' order."
      ~type_:(O.type_ "list" ~args:[ O.type_ "string" ])
      (O.list
         (List.map (fun (s : Catalog.schema) -> O.string s.id) catalog.schemas));
    O.let_ "schema"
      ~about:
        "The schema whose $id is the second argument, of the tree laid at \
         root, as its JSON. Protocol states no schema of any other $id than \
         schema_ids names."
      (O.fun_
         [ O.Pattern.var "root"; O.Pattern.var "id" ]
         (O.call "Printed_tree.json"
            [
              root;
              O.match_ (var "id")
                (List.map
                   (fun (s : Catalog.schema) ->
                     O.case (O.Pattern.string s.id) (O.string s.path))
                   catalog.schemas
                @ [
                    O.case O.Pattern.any
                      (O.call "invalid_arg"
                         [
                           O.infix "^"
                             (O.string "no schema's $id is ")
                             (var "id");
                         ]);
                  ]);
            ]));
  ]

let document_loader (d : Catalog.document) =
  O.let_ (loader (Document d))
    ~about:
      ("The OpenAPI document " ^ d.path ^ ", bundled as one file, " ^ d.bundle
     ^ ", of the tree laid at root, as its JSON.")
    (O.fun_
       [ O.Pattern.var "root" ]
       (O.call "Printed_tree.json" [ root; O.string d.bundle ]))

let corpus_case =
  O.type_item
    (O.type_declaration "corpus_case"
       (O.Record
          [ ("name", O.type_ "string"); ("json", O.type_ "Yojson.Safe.t") ]))

let suite_loader (s : Catalog.suite) =
  O.let_ (loader (Suite s))
    ~about:
      ("Every case of the corpus's " ^ s.name
     ^ " suite, of the tree laid at root: its layers' in their order, each \
        layer's by name.")
    ~type_:
      (O.arrow (O.type_ "string")
         (O.type_ "list" ~args:[ O.type_ "corpus_case" ]))
    (O.fun_
       [ O.Pattern.var "root" ]
       (O.list
          (List.map
             (fun (c : Catalog.case) ->
               O.record
                 [
                   ("name", O.string c.name);
                   ("json", O.call "Printed_tree.json" [ root; O.string c.path ]);
                 ])
             s.cases)))

let refused message = { Decode.file = path; pointer = ""; message }

(* Each value this module declares, by its name. *)
let values (catalog : Catalog.t) =
  List.map (fun t -> loader (Table t)) catalog.tables
  @ [ "tables"; "schema_ids"; "schema" ]
  @ List.map (fun d -> loader (Document d)) catalog.documents
  @ List.map (fun s -> loader (Suite s)) catalog.suites

let files (catalog : Catalog.t) =
  let named = named catalog in
  let values = values catalog in
  let twice =
    List.sort_uniq String.compare
      (List.filter
         (fun name -> List.length (List.filter (( = ) name) values) > 1)
         values)
    |> List.map (fun name -> refused ("declares the value " ^ name ^ " twice"))
  in
  let modules =
    List.filter_map
      (fun (t : Catalog.table) ->
        match t.typed with
        | Carried _ | Rooted _ -> None
        | From_model ->
            Some
              (if List.mem (table_module t) named then
                 Error
                   (refused
                      ("the module of " ^ t.path ^ ", " ^ table_module t
                     ^ ", would hide the module of that name it reads"))
               else
                 Result.map
                   (O.module_ (table_module t))
                   (Table_module.items t.model)))
      catalog.tables
  in
  match
    List.partition_map (function Ok m -> Left m | Error e -> Right e) modules
  with
  | modules, [] when twice = [] ->
      Ok
        [
          O.implementation ~path
            ~banner:
              (Banner.ocaml ~from_:"the catalog of Protocol's printed tree"
                 __FILE__)
            (modules
            @ List.map table_loader catalog.tables
            @ tables_list catalog @ schemas catalog
            @ List.map document_loader catalog.documents
            @ (corpus_case :: List.map suite_loader catalog.suites));
        ]
  | _, refusals -> Error (twice @ refusals)

let writer : Writer.t option = Some { files; reference }
