(* TypeScript's loader writer (Loaders.writer Typescript) over the pinned
   Protocol: one module, a loader for each item of the catalog that a test
   names it by, each table read into the type TypeScript already has of it
   or, for a table it has none of, one written from its model; and a
   catalog two of whose declarations would share a name is refused. *)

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
  match Loaders.writer Typescript with
  | Some writer -> writer
  | None -> failwith "TypeScript's loader writer is not registered"

let strings = Alcotest.(list string)

let text =
  match writer.files catalog with
  | Ok [ file ] -> file.text
  | Ok files ->
      failwith
        (Printf.sprintf "%d modules written, not one" (List.length files))
  | Error errors ->
      failwith (String.concat "; " (List.map Decode.error_to_string errors))

let contains part =
  let n = String.length text and m = String.length part in
  let rec from i = i + m <= n && (String.sub text i m = part || from (i + 1)) in
  from 0

let table path =
  List.find
    (fun (t : Catalog.table) -> t.path = "specs/src/" ^ path)
    catalog.tables

let one_module () =
  match writer.files catalog with
  | Ok files ->
      Alcotest.check strings "the loader module"
        [ "typescript/protocol-data/src/protocol-data.ts" ]
        (List.map (fun (file : Output.file) -> file.path) files)
  | Error _ -> Alcotest.fail "the pinned catalog is refused"

let what_a_test_names () =
  let suite name =
    List.find (fun (s : Catalog.suite) -> s.name = name) catalog.suites
  and document bundle =
    List.find
      (fun (d : Catalog.document) -> d.bundle = bundle)
      catalog.documents
  in
  Alcotest.check strings "each kind of item, by its loader"
    [
      "protocolData.retryCases";
      "protocolData.schema";
      "protocolData.openapi";
      "protocolData.archivistOpenapi";
      "protocolData.sdkSuite";
      "protocolData.workerSuite";
    ]
    (List.map writer.reference
       [
         Table (table "retry/cases.json");
         Schema (List.hd catalog.schemas);
         Document (document "specs/openapi.json");
         Document (document "specs/archivist.openapi.json");
         Suite (suite "sdk");
         Suite (suite "worker");
       ])

let each_item_has_its_loader () =
  Alcotest.check strings "each table's loader, which takes the tree's root" []
    (List.filter_map
       (fun (t : Catalog.table) ->
         let reference = writer.reference (Table t) in
         let name =
           String.sub reference
             (String.length "protocolData.")
             (String.length reference - String.length "protocolData.")
         in
         if contains ("export function " ^ name ^ "(root: string)") then None
         else Some t.path)
       catalog.tables);
  Alcotest.check strings "each schema, by its $id" []
    (List.filter_map
       (fun (s : Catalog.schema) ->
         if contains ("'" ^ s.id ^ "'") then None else Some s.id)
       catalog.schemas)

let read_into_its_type () =
  Alcotest.(check bool)
    "a carried table is its tables type" true
    (contains
       "export function archivistLayout(root: string): \
        tables['ArchivistLayout']");
  Alcotest.(check bool)
    "a rooted table is its component's type, read by its required shape" true
    (contains
       "export function errorsCodes(root: string): \
        components['schemas']['ErrorsCodes']"
    && contains "ref: 'ErrorsCodes'");
  Alcotest.(check bool)
    "an untyped table's type is written for it, named for the table" true
    (contains "export function retryCases(root: string): RetryCasesTable"
    && contains "export type RetryCasesTable =");
  Alcotest.(check bool)
    "client/timing.json's type is the table's, not the client's timing" true
    (contains "export function clientTiming(root: string): ClientTimingTable"
    && not (contains "export type ClientTiming ="))

let collisions_refused () =
  let first = List.hd catalog.tables in
  match writer.files { catalog with tables = first :: catalog.tables } with
  | Ok _ -> Alcotest.fail "a table twice is written"
  | Error errors ->
      Alcotest.(check bool)
        "the name two declarations share" true
        (List.exists
           (fun e ->
             let said = Decode.error_to_string e in
             let part = "names two of the loader module's declarations" in
             let n = String.length said and m = String.length part in
             let rec from i =
               i + m <= n && (String.sub said i m = part || from (i + 1))
             in
             from 0)
           errors)

let () =
  Alcotest.run "typescript_loaders"
    [
      ( "module",
        [
          case "one module, in core" one_module;
          case "what a test names an item by" what_a_test_names;
          case "a loader for each item" each_item_has_its_loader;
          case "two declarations of one name are refused" collisions_refused;
        ] );
      ("types", [ case "each table read into its type" read_into_its_type ]);
    ]
