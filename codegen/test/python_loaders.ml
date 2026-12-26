(* Python's loader writer, over the pinned Protocol's catalog: the one module
   it writes, the function each item's reference names, the type each table
   is read as, the member a variant is told apart by, and the name it will
   not declare twice. *)

open Xynolog_codegen
module Catalog = Loaders.Catalog
module M = Xynolog_protocol_model.Model

let case name test = Alcotest.test_case name `Quick test

let protocol =
  match Pinned.protocol with
  | Ok protocol -> protocol
  | Error errors ->
      List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
      exit 1

let catalog = Catalog.of_protocol protocol

let writer =
  match Loaders.writer Python with
  | Some writer -> writer
  | None -> failwith "Python registers no loader writer"

let strings = Alcotest.(list string)

let contains text sub =
  let n = String.length sub in
  let rec go i =
    i + n <= String.length text && (String.sub text i n = sub || go (i + 1))
  in
  go 0

let written catalog =
  match writer.files catalog with
  | Ok [ file ] -> file
  | Ok files -> Alcotest.failf "%d files, not one" (List.length files)
  | Error errors ->
      Alcotest.failf "refused: %s"
        (String.concat "; " (List.map Decode.error_to_string errors))

let module_ = written catalog

let items =
  List.map (fun t -> Catalog.Table t) catalog.tables
  @ List.map (fun s -> Catalog.Schema s) catalog.schemas
  @ List.map (fun d -> Catalog.Document d) catalog.documents
  @ List.map (fun s -> Catalog.Suite s) catalog.suites

let prefix = "xynolog_protocol_data."

let function_of item =
  let reference = writer.reference item in
  if String.starts_with ~prefix reference then
    String.sub reference (String.length prefix)
      (String.length reference - String.length prefix)
  else Alcotest.failf "%s is not in xynolog_protocol_data" reference

let one_module () =
  Alcotest.(check string)
    "its path" "python/protocol-data/src/xynolog_protocol_data/__init__.py"
    module_.path

let each_reference_names_a_function () =
  Alcotest.check strings "references to no function of the module" []
    (List.sort_uniq compare
       (List.filter_map
          (fun item ->
            let f = function_of item in
            if contains module_.text ("\ndef " ^ f ^ "(root: Path") then None
            else Some f)
          items))

let each_table_reads_as_its_type () =
  Alcotest.check strings "tables read as another type" []
    (List.filter_map
       (fun (table : Catalog.table) ->
         let name = table.model.model_name in
         let reads t =
           contains module_.text ("def " ^ name ^ "(root: Path) -> " ^ t ^ ":")
         in
         let declares t = contains module_.text ("\nclass " ^ t ^ "(") in
         let own = Text.pascal name ^ "Table" in
         match table.typed with
         | Carried t | Rooted t ->
             if reads t && not (declares t || declares own) then None
             else Some (name ^ " is not read as types.py's " ^ t)
         | From_model ->
             if reads own && declares own then None
             else Some (name ^ " is not read as its own " ^ own))
       catalog.tables)

let record name = M.Named name

let fixing pairs : M.dispatch =
  Object
    {
      required = List.map fst pairs;
      stated = List.map fst pairs;
      fixed = pairs;
    }

let tagged name pairs : M.case =
  {
    name;
    payload = record name;
    dispatch = fixing (List.map (fun (k, w) -> (k, `String w)) pairs);
  }

let tag = Alcotest.(option string)

let a_variant_is_told_apart_by_a_word_of_each_case_s_own () =
  Alcotest.check tag "each case's word its own" (Some "rule")
    (Python_types.model_tag
       [ tagged "a" [ ("rule", "a") ]; tagged "b" [ ("rule", "b") ] ]);
  Alcotest.check tag "the member whose words differ, of two each fixes"
    (Some "rule")
    (Python_types.model_tag
       [
         tagged "a" [ ("kind", "x"); ("rule", "a") ];
         tagged "b" [ ("kind", "x"); ("rule", "b") ];
       ]);
  Alcotest.check tag "two cases fix the same word" None
    (Python_types.model_tag
       [ tagged "a" [ ("rule", "a") ]; tagged "b" [ ("rule", "a") ] ]);
  Alcotest.check tag "a case fixes no word of the member" None
    (Python_types.model_tag
       [ tagged "a" [ ("rule", "a") ]; tagged "b" [ ("kind", "b") ] ]);
  Alcotest.check tag "a case told apart by its kind" None
    (Python_types.model_tag
       [
         tagged "a" [ ("rule", "a") ];
         { name = "b"; payload = String; dispatch = Kind [ "string" ] };
       ])

let a_type_declared_twice_is_refused () =
  match
    List.find_opt
      (fun (t : Catalog.table) -> t.typed = From_model)
      catalog.tables
  with
  | None -> Alcotest.fail "no table this module declares a type of"
  | Some table -> (
      match writer.files { catalog with tables = table :: catalog.tables } with
      | Ok _ -> Alcotest.fail "a table's types declared twice were written"
      | Error errors ->
          Alcotest.check strings "the module refused"
            [ "python/protocol-data/src/xynolog_protocol_data/__init__.py" ]
            (List.map (fun (e : Decode.error) -> e.file) errors))

let () =
  Alcotest.run "python_loaders"
    [
      ( "module",
        [
          case "one module, in the package only tests read" one_module;
          case "each item's reference names a function of it"
            each_reference_names_a_function;
          case "each table is read as types.py's type of it, else its own"
            each_table_reads_as_its_type;
        ] );
      ( "types",
        [
          case
            "a variant is told apart by a member each case fixes to a word of \
             its own"
            a_variant_is_told_apart_by_a_word_of_each_case_s_own;
          case "a type declared twice is refused"
            a_type_declared_twice_is_refused;
        ] );
    ]
