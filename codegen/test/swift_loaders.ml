(* Swift's typed loaders (enum ProtocolData of XynologProtocolData) of the
   pinned Protocol: a loader for each item of the catalog, named as the census
   looks for it, and each table read as the type the catalog says Roots gives
   it: the models', of that name, which Models.swift declares; else one
   ProtocolData declares, written from the table's model, of a name the models
   declare none of. *)

open Xynolog_codegen
module Catalog = Loaders.Catalog
module S = Swift_syntax

let case name test = Alcotest.test_case name `Quick test

let protocol =
  match Pinned.protocol with
  | Ok protocol -> protocol
  | Error errors ->
      List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
      exit 1

let catalog = Catalog.of_protocol protocol

let writer =
  match Loaders.writer Swift with
  | Some writer -> writer
  | None -> failwith "Swift's loader writer is not registered"

let files =
  match writer.files catalog with
  | Ok files -> files
  | Error errors ->
      List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
      exit 1

let directory = "swift/sdk/Tests/XynologProtocolData/Generated/"

let text path =
  match List.find_opt (fun (f : Output.file) -> f.path = path) files with
  | Some f -> f.text
  | None -> failwith (path ^ " is not written")

(* What follows each [mark] in [text], up to the first character of none of
   [stops], however the printer wrapped the line. *)
let after_each mark ~stops text =
  match Text.split ~sub:mark text with
  | [] | [ _ ] -> []
  | _ :: chunks ->
      List.map
        (fun chunk ->
          let ends =
            String.to_seq chunk
            |> Seq.mapi (fun i c -> (i, c))
            |> Seq.find (fun (_, c) -> String.contains stops c)
            |> Option.fold ~none:(String.length chunk) ~some:fst
          in
          (String.sub chunk 0 ends, chunk))
        chunks

(* Each loader ProtocolData declares, with the type it returns. *)
let loaders =
  after_each "public static func " ~stops:"("
    (text (directory ^ "ProtocolData.swift"))
  |> List.map (fun (name, rest) ->
      match after_each "-> " ~stops:" {\n" rest with
      | (returned, _) :: _ -> (name, returned)
      | [] -> failwith (name ^ " returns nothing"))

(* Each type ProtocolDataTables.swift declares. *)
let rendered =
  let tables = text (directory ^ "ProtocolDataTables.swift") in
  List.concat_map
    (fun mark -> List.map fst (after_each mark ~stops:": " tables))
    [ "public struct "; "public enum "; "public indirect enum " ]

(* Each type Models.swift declares at its top level. *)
let models =
  match Swift_sdk.swift_files protocol with
  | Error errors ->
      List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
      exit 1
  | Ok files ->
      (List.assoc Swift_sdk.models_path files).S.decls
      |> List.filter_map (fun (_, (d : S.decl)) ->
          match d.body with
          | S.Struct { name; _ } | Enum { name; _ } | Typealias { name; _ } ->
              Some name
          | _ -> None)

let strings = Alcotest.(list string)

let writes_two_files () =
  Alcotest.check strings "the files written"
    [ directory ^ "ProtocolData.swift"; directory ^ "ProtocolDataTables.swift" ]
    (List.map (fun (f : Output.file) -> f.path) files)

let unqualified reference =
  match String.split_on_char '.' reference with
  | [ "ProtocolData"; name ] -> name
  | _ -> failwith (reference ^ " is no member of ProtocolData")

let each_reference_is_a_loader () =
  let items =
    List.map (fun t -> Catalog.Table t) catalog.tables
    @ List.map (fun s -> Catalog.Schema s) catalog.schemas
    @ List.map (fun d -> Catalog.Document d) catalog.documents
    @ List.map (fun s -> Catalog.Suite s) catalog.suites
  in
  Alcotest.check strings
    "every item's reference, a loader ProtocolData declares" []
    (List.filter_map
       (fun item ->
         let name = unqualified (writer.reference item) in
         if List.mem_assoc name loaders then None else Some name)
       items
    |> List.sort_uniq compare)

let each_table_as_its_type () =
  Alcotest.check strings "each table, read as the type the catalog gives it" []
    (List.filter_map
       (fun (t : Catalog.table) ->
         let returned =
           List.assoc (unqualified (writer.reference (Table t))) loaders
         in
         let read_as_its_type =
           match t.typed with
           | Carried name | Rooted name ->
               returned = name && List.mem name models
               && not (List.mem name rendered)
           | From_model ->
               List.mem returned rendered && not (List.mem returned models)
         in
         if read_as_its_type then None else Some (t.path ^ ": " ^ returned))
       catalog.tables)

let a_name_declared_twice_is_refused () =
  Alcotest.check_raises "two declarations of one name"
    (Definitions.Refused "ProtocolData: two are named RetryCasesTable in Swift")
    (fun () ->
      Swift_sdk.Table_models.distinct "ProtocolData"
        [ "RetryCasesTable"; "RetryCasesRulesItem"; "RetryCasesTable" ])

let () =
  Alcotest.run "swift_loaders"
    [
      ( "loaders",
        [
          case "two files" writes_two_files;
          case "each item's reference is a loader" each_reference_is_a_loader;
          case "each table, as its type" each_table_as_its_type;
          case "a name declared twice is refused"
            a_name_declared_twice_is_refused;
        ] );
    ]
