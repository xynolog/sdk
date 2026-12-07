(* Haskell's typed loaders (module Xynolog.ProtocolData) of the pinned
   Protocol: one module, a function for each item of the catalog, named as the
   census looks for it, and each table read as its one type: Xynolog.Types',
   where the catalog says Roots gives the table one or Xynolog.Tables carries
   it, else one the module declares from the table's model; and the module
   refused where it would declare a name twice. *)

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
  match Loaders.writer Haskell with
  | Some writer -> writer
  | None -> failwith "Haskell's loader writer is not registered"

let path = "haskell/sdk/generated/Xynolog/ProtocolData.hs"
let strings = Alcotest.(list string)

let module_ =
  match writer.files catalog with
  | Ok [ file ] -> file
  | Ok files -> Alcotest.failf "%d files, not one" (List.length files)
  | Error errors ->
      List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
      exit 1

let lines = String.split_on_char '\n' module_.text

(* Each function the module declares, with its type: [f :: T]. *)
let signatures =
  List.filter_map
    (fun line ->
      match String.index_opt line ' ' with
      | Some i
        when i > 0
             && Char.lowercase_ascii line.[0] = line.[0]
             && String.length line > i + 4
             && String.sub line i 4 = " :: " ->
          Some
            ( String.sub line 0 i,
              String.sub line (i + 4) (String.length line - i - 4) )
      | _ -> None)
    lines

(* The types the module declares: [data T = ...]. *)
let types =
  List.filter_map
    (fun line ->
      match String.split_on_char ' ' line with
      | "data" :: name :: _ -> Some name
      | _ -> None)
    lines

let function_of item =
  let prefix = "ProtocolData." in
  let reference = writer.reference item in
  if String.starts_with ~prefix reference then
    String.sub reference (String.length prefix)
      (String.length reference - String.length prefix)
  else Alcotest.failf "%s is not in ProtocolData" reference

let items =
  List.map (fun t -> Catalog.Table t) catalog.tables
  @ List.map (fun s -> Catalog.Schema s) catalog.schemas
  @ List.map (fun d -> Catalog.Document d) catalog.documents
  @ List.map (fun s -> Catalog.Suite s) catalog.suites

let one_module () = Alcotest.(check string) "its path" path module_.path

let each_reference_is_a_loader () =
  Alcotest.check strings "references to no loader of the module" []
    (List.sort_uniq compare
       (List.filter_map
          (fun item ->
            let f = function_of item in
            match List.assoc_opt f signatures with
            | Some t when String.starts_with ~prefix:"FilePath -> " t -> None
            | _ -> Some f)
          items))

let each_table_as_its_type () =
  Alcotest.check strings "tables read as another type, or as a second one" []
    (List.filter_map
       (fun (table : Catalog.table) ->
         let returned = List.assoc (function_of (Table table)) signatures in
         let own = Text.pascal table.model.model_name ^ "Table" in
         let as_sdk name =
           returned = "FilePath -> IO Types." ^ name
           && not (List.mem name types || List.mem own types)
         in
         let read_as_its_type =
           match table.typed with
           | Carried name | Rooted name -> as_sdk name
           | From_model
             when List.mem table.model.path
                    Haskell_sdk.Carried_tables.client_tables ->
               as_sdk (Haskell_sdk.Carried_tables.name table.model.path)
           | From_model ->
               returned = "FilePath -> IO " ^ own && List.mem own types
         in
         if read_as_its_type then None else Some (table.path ^ ": " ^ returned))
       catalog.tables)

let a_name_declared_twice_is_refused () =
  match
    List.find_opt
      (fun (t : Catalog.table) ->
        t.typed = From_model
        && not (List.mem t.model.path Haskell_sdk.Carried_tables.client_tables))
      catalog.tables
  with
  | None -> Alcotest.fail "no table the module declares a type of"
  | Some table -> (
      match writer.files { catalog with tables = table :: catalog.tables } with
      | Ok _ -> Alcotest.fail "a table's types declared twice were written"
      | Error errors ->
          Alcotest.check strings "the module refused" [ path ]
            (List.sort_uniq compare
               (List.map (fun (e : Decode.error) -> e.file) errors)))

let () =
  Alcotest.run "haskell_loaders"
    [
      ( "module",
        [
          case "one module, in the package's generated sources" one_module;
          case "each item's reference is a loader of it"
            each_reference_is_a_loader;
          case "each table, as its one type" each_table_as_its_type;
          case "a name declared twice is refused"
            a_name_declared_twice_is_refused;
        ] );
    ]
