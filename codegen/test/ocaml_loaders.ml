(* OCaml's typed loaders (Protocol_data) of the pinned Protocol: one
   module, in the SDK's tests, a function of the tree's root for each item
   of the catalog, named as the census looks for it, and each table read as
   its one type: the module the SDK carries it as, where the catalog says it
   carries one, the record Records reads, where its schema is rooted, and
   else a module of Protocol_data's own, of its model's types. The module is
   refused where it would declare a value twice, or a module that hides one
   it reads. Xynolog gives each client table by its module's name, so a test
   reads a client table's fields: which ones it gives is held to Roots. *)

open Xynolog_codegen
module Catalog = Loaders.Catalog

let case name test = Alcotest.test_case name `Quick test

let protocol =
  match Pinned.protocol with
  | Ok protocol -> protocol
  | Error errors ->
      List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
      exit 1

let catalog = Catalog.of_protocol protocol

let writer =
  match Loaders.writer Ocaml with
  | Some writer -> writer
  | None -> failwith "OCaml's loader writer is not registered"

let path = "ocaml/sdk/test/protocol_data/protocol_data.ml"
let strings = Alcotest.(list string)

let module_ =
  match writer.files catalog with
  | Ok [ file ] -> file
  | Ok files -> Alcotest.failf "%d files, not one" (List.length files)
  | Error errors ->
      List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
      exit 1

(* The module's text as one line, each run of white space one space. *)
let flat =
  String.concat " "
    (List.filter
       (fun word -> word <> "")
       (String.split_on_char ' '
          (String.map (function '\n' | '\t' -> ' ' | c -> c) module_.text)))

let has part =
  let n = String.length part in
  let rec at i =
    i + n <= String.length flat && (String.sub flat i n = part || at (i + 1))
  in
  at 0

let function_of item =
  let prefix = "Protocol_data." in
  let reference = writer.reference item in
  if String.starts_with ~prefix reference then
    String.sub reference (String.length prefix)
      (String.length reference - String.length prefix)
  else Alcotest.failf "%s is not in Protocol_data" reference

let items =
  List.map (fun t -> Catalog.Table t) catalog.tables
  @ List.map (fun s -> Catalog.Schema s) catalog.schemas
  @ List.map (fun d -> Catalog.Document d) catalog.documents
  @ List.map (fun s -> Catalog.Suite s) catalog.suites

let one_module () = Alcotest.(check string) "its path" path module_.path

(* Each loader is a function of the root: [let f root], or a suite's
   [let f : string -> ...]. *)
let each_reference_is_a_loader () =
  Alcotest.check strings "references to no loader of the module" []
    (List.sort_uniq compare
       (List.filter_map
          (fun item ->
            let f = function_of item in
            if
              has (" let " ^ f ^ " root ") || has (" let " ^ f ^ " : string -> ")
            then None
            else Some f)
          items))

let each_table_as_its_type () =
  Alcotest.check strings "tables read as another type, or as a second one" []
    (List.filter_map
       (fun (table : Catalog.table) ->
         let f = function_of (Table table) in
         let own = String.capitalize_ascii table.model.model_name in
         let declares = has ("module " ^ own ^ " = struct") in
         let reads =
           match table.typed with
           | Carried _ ->
               (not declares)
               && has
                    (Printf.sprintf
                       "let %s root = Printed_tree.decoded root %S \
                        %s%s.t_of_json"
                       f table.path
                       (if List.mem table.model.path Roots.client_tables then ""
                        else "Service_tables.")
                       own)
           | Rooted name ->
               (not declares)
               && has
                    (Printf.sprintf "let %s root = Records.%s.of_model" f
                       (Ocaml_sdk.Enums.module_name name))
           | From_model ->
               declares
               && has
                    (Printf.sprintf
                       "let %s root = Printed_tree.decoded root %S %s.t_of_json"
                       f table.path own)
         in
         if reads then None else Some table.path)
       catalog.tables)

let refused_at catalog =
  match writer.files catalog with
  | Ok _ -> Alcotest.fail "the module was written"
  | Error errors ->
      Alcotest.check strings "the module refused" [ path ]
        (List.sort_uniq compare
           (List.map (fun (e : Decode.error) -> e.file) errors))

let own_table () =
  match
    List.find_opt
      (fun (t : Catalog.table) -> t.typed = From_model)
      catalog.tables
  with
  | Some table -> table
  | None -> Alcotest.fail "no table the module declares a module of"

let a_value_declared_twice_is_refused () =
  let table = own_table () in
  refused_at { catalog with tables = table :: catalog.tables }

let a_module_hiding_one_it_reads_is_refused () =
  let table = own_table () in
  List.iter
    (fun name ->
      refused_at
        {
          catalog with
          tables =
            { table with model = { table.model with model_name = name } }
            :: List.filter (fun t -> t != table) catalog.tables;
        })
    [ "records"; "printed_tree" ]

(* xynolog.ml's own aliases, written by hand: one for each client table. *)
let client_tables_by_name () =
  Alcotest.check strings "the client tables Xynolog gives by name"
    [ "control/service-groups.json"; "retry/rules.json" ]
    (List.sort compare Roots.client_tables)

let () =
  Alcotest.run "ocaml_loaders"
    [
      ( "module",
        [
          case "one module, in the SDK's tests" one_module;
          case "each item's reference is a loader of it"
            each_reference_is_a_loader;
          case "each table, as its one type" each_table_as_its_type;
          case "a value declared twice is refused"
            a_value_declared_twice_is_refused;
          case "a module that hides one it reads is refused"
            a_module_hiding_one_it_reads_is_refused;
        ] );
      ("Xynolog", [ case "each client table, by name" client_tables_by_name ]);
    ]
