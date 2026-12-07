(* Go's typed loaders (go/protocoldata) of the pinned Protocol: a loader for
   each item of the catalog, named as the census looks for it, and each
   table read as one type: package api's, where api declares the table's
   type, else one protocoldata writes from the table's model, of a name api
   declares none of. *)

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
  match Loaders.writer Go with
  | Some writer -> writer
  | None -> failwith "Go's loader writer is not registered"

let files =
  match writer.files catalog with
  | Ok files -> files
  | Error errors ->
      List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
      exit 1

let text path =
  match List.find_opt (fun (f : Output.file) -> f.path = path) files with
  | Some f -> f.text
  | None -> failwith (path ^ " is not written")

(* Each loader the file declares, with the type it returns:
   [func LoadX(root string) T {]. *)
let loaders =
  String.split_on_char '\n' (text "go/protocoldata/loaders_gen.go")
  |> List.filter_map (fun line ->
      match String.split_on_char '(' line with
      | declared :: _ when String.starts_with ~prefix:"func Load" declared -> (
          let name = String.sub declared 5 (String.length declared - 5) in
          match String.split_on_char ')' line with
          | _ :: rest :: _ ->
              Some (name, String.trim (List.hd (String.split_on_char '{' rest)))
          | _ -> None)
      | _ -> None)

let unqualified reference =
  match String.split_on_char '.' reference with
  | [ "protocoldata"; name ] -> name
  | _ -> failwith (reference ^ " is no name of package protocoldata")

let strings = Alcotest.(list string)

let each_reference_is_a_loader () =
  let items =
    List.map (fun t -> Catalog.Table t) catalog.tables
    @ List.map (fun s -> Catalog.Schema s) catalog.schemas
    @ List.map (fun d -> Catalog.Document d) catalog.documents
    @ List.map (fun s -> Catalog.Suite s) catalog.suites
  in
  Alcotest.check strings "every item's reference, a loader the file declares"
    []
    (List.filter_map
       (fun item ->
         let name = unqualified (writer.reference item) in
         if List.mem_assoc name loaders then None else Some name)
       items
    |> List.sort_uniq compare)

let one_type_per_table () =
  let declared = List.map fst (Go_types.declared protocol.spec) in
  let returned =
    List.map
      (fun t -> List.assoc (unqualified (writer.reference (Table t))) loaders)
      catalog.tables
  in
  let of_api, of_its_own =
    List.partition (String.starts_with ~prefix:"api.") returned
  in
  Alcotest.(check int) "tables read as package api's types" 42
    (List.length of_api);
  Alcotest.(check int) "tables read as types of protocoldata's own" 67
    (List.length of_its_own);
  Alcotest.check strings "each api type, one api declares" []
    (List.filter
       (fun t ->
         not (List.mem (String.sub t 4 (String.length t - 4)) declared))
       of_api);
  Alcotest.check strings "each of protocoldata's, a name api declares none of"
    [] (List.filter (fun t -> List.mem t declared) of_its_own)

let () =
  Alcotest.run "go_loaders"
    [
      ( "loaders",
        [
          case "each item's reference is a loader" each_reference_is_a_loader;
          case "one type per table" one_type_per_table;
        ] );
    ]
