(* The typed loaders' catalog (Loaders.Catalog) of the pinned Protocol: each
   item once, each by its path in the printed tree, each table with the type
   Roots gives it, and the files of the tree every path among them. *)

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
let strings = Alcotest.(list string)
let sorted = List.sort compare

let repeated paths =
  List.filter
    (fun path -> List.length (List.filter (String.equal path) paths) > 1)
    paths
  |> List.sort_uniq compare

let each_table_once () =
  let modelled =
    List.map
      (fun (model : Xynolog_protocol_model.Model.model) -> model.path)
      protocol.models.tables
  in
  Alcotest.check strings "each table no loader reads is one of the model" []
    (List.filter
       (fun table -> not (List.mem table modelled))
       Roots.unread_tables);
  Alcotest.check strings "each other table of the model, under specs/src"
    (sorted
       (List.filter_map
          (fun table ->
            if List.mem table Roots.unread_tables then None
            else Some ("specs/src/" ^ table))
          modelled))
    (sorted (List.map (fun (t : Catalog.table) -> t.path) catalog.tables));
  Alcotest.check strings "no table twice" []
    (repeated (List.map (fun (t : Catalog.table) -> t.path) catalog.tables));
  Alcotest.check strings "the case tables, which Case_coverage names"
    (sorted (List.map fst Case_coverage.tables))
    (sorted
       (List.filter_map
          (fun (t : Catalog.table) ->
            if Catalog.is_case_table t then Some t.model.path else None)
          catalog.tables))

let each_schema_by_its_id () =
  Alcotest.(check int)
    "each schema of the spec"
    (List.length protocol.spec.schemas)
    (List.length catalog.schemas);
  Alcotest.check strings "no $id twice" []
    (repeated (List.map (fun (s : Catalog.schema) -> s.id) catalog.schemas));
  Alcotest.check strings "each $id names its file" []
    (List.filter_map
       (fun (s : Catalog.schema) ->
         if s.id = Decode.base ^ Filename.basename s.path then None
         else Some (s.path ^ " is " ^ s.id))
       catalog.schemas)

let each_case_in_one_suite () =
  let cases =
    List.concat_map
      (fun (suite : Catalog.suite) ->
        List.map (fun (c : Catalog.case) -> (suite.name, c)) suite.cases)
      catalog.suites
  in
  Alcotest.check strings "the suites" [ "sdk"; "worker" ]
    (List.map (fun (suite : Catalog.suite) -> suite.name) catalog.suites);
  Alcotest.check strings "each case of the corpus"
    (sorted (List.map Corpus.file protocol.cases))
    (sorted (List.map (fun (_, (c : Catalog.case)) -> c.path) cases));
  Alcotest.check strings "each under its suite's directory" []
    (List.filter_map
       (fun (suite, (c : Catalog.case)) ->
         if String.starts_with ~prefix:("conformance/" ^ suite ^ "/") c.path
         then None
         else Some c.path)
       cases);
  Alcotest.check strings "no name twice in a suite" []
    (repeated
       (List.map
          (fun (suite, (c : Catalog.case)) -> suite ^ " " ^ c.name)
          cases))

let each_table_typed_as_roots_say () =
  let roots = Roots.all protocol.spec in
  Alcotest.check strings "the carried tables, as Roots names them"
    (sorted (Roots.carried_tables protocol.spec))
    (sorted
       (List.filter_map
          (fun (t : Catalog.table) ->
            match t.typed with
            | Carried _ -> Some t.model.path
            | Rooted _ | From_model -> None)
          catalog.tables));
  Alcotest.check strings "each rooted table by the root of its schema" []
    (List.filter_map
       (fun (t : Catalog.table) ->
         match t.typed with
         | Rooted name -> (
             match List.assoc_opt name roots with
             | Some (reference : Decode.reference)
               when reference.file = t.model.schema ->
                 None
             | Some _ | None -> Some (t.path ^ " is no root's " ^ name))
         | Carried _ | From_model -> None)
       catalog.tables);
  Alcotest.check strings "no case table has a type Roots gives" []
    (List.filter_map
       (fun (t : Catalog.table) ->
         match t.typed with
         | From_model -> None
         | Carried _ | Rooted _ ->
             if Catalog.is_case_table t then Some t.path else None)
       catalog.tables)

let typed_counts () =
  let count is =
    List.length
      (List.filter (fun (t : Catalog.table) -> is t.typed) catalog.tables)
  in
  Alcotest.(check (list int))
    "carried, rooted and from the model, at the pinned Protocol" [ 31; 16; 72 ]
    [
      count (function
        | Catalog.Carried _ -> true
        | Rooted _ | From_model -> false);
      count (function
        | Catalog.Rooted _ -> true
        | Carried _ | From_model -> false);
      count (function
        | Catalog.From_model -> true
        | Carried _ | Rooted _ -> false);
    ]

let every_path_a_file () =
  let paths =
    List.map (fun (t : Catalog.table) -> t.path) catalog.tables
    @ List.map (fun (s : Catalog.schema) -> s.path) catalog.schemas
    @ List.concat_map
        (fun (d : Catalog.document) -> [ d.path; d.bundle ])
        catalog.documents
    @ List.concat_map
        (fun (suite : Catalog.suite) ->
          List.map (fun (c : Catalog.case) -> c.path) suite.cases)
        catalog.suites
  in
  Alcotest.check strings "no file twice" [] (repeated catalog.files);
  Alcotest.check strings "each item's path is a file of the tree" []
    (List.filter (fun path -> not (List.mem path catalog.files)) paths)

let () =
  Alcotest.run "loaders_catalog"
    [
      ( "catalog",
        [
          case "each table once" each_table_once;
          case "each schema by its $id" each_schema_by_its_id;
          case "each case in one suite" each_case_in_one_suite;
          case "each table typed as Roots says" each_table_typed_as_roots_say;
          case "how many tables of each type" typed_counts;
          case "every path a file of the tree" every_path_a_file;
        ] );
    ]
