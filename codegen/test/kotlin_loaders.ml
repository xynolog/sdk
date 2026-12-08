(* Kotlin's typed loaders (xynolog.protocoldata.ProtocolData) of the pinned
   Protocol: a member for each item of the catalog, named as the census
   looks for it, and each table read as the type the catalog says Roots
   gives it: xynolog.types', of that name, which xynolog.types declares, as
   it is for a table the SDK carries; else one protocoldata writes from the
   table's model. Each type protocoldata writes is declared there once. *)

open Xynolog_codegen
module Catalog = Loaders.Catalog
module Service_tables = Kotlin_sdk.Service_tables

let case name test = Alcotest.test_case name `Quick test

let protocol =
  match Pinned.protocol with
  | Ok protocol -> protocol
  | Error errors ->
      List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
      exit 1

let catalog = Catalog.of_protocol protocol

let writer =
  match Loaders.writer Kotlin with
  | Some writer -> writer
  | None -> failwith "Kotlin's loader writer is not registered"

let files =
  match writer.files catalog with
  | Ok files -> files
  | Error errors ->
      List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
      exit 1

let directory = "kotlin/sdk/src/generated/kotlin/xynolog/protocoldata/"

let text path =
  match List.find_opt (fun (f : Output.file) -> f.path = path) files with
  | Some f -> f.text
  | None -> failwith (path ^ " is not written")

let lines text = String.split_on_char '\n' text

(* The word after [prefix] in [line], up to the first of [stops]. *)
let after ~prefix ~stops line =
  if String.starts_with ~prefix line then
    let rest =
      String.sub line (String.length prefix)
        (String.length line - String.length prefix)
    in
    let ends =
      List.filter_map (fun c -> String.index_opt rest c) stops
      |> List.fold_left min (String.length rest)
    in
    Some (String.sub rest 0 ends)
  else None

(* Each member ProtocolData declares, with what it is: a function's type
   after its parameters, a property's after its name. *)
let members =
  lines (text (directory ^ "ProtocolData.kt"))
  |> List.filter_map (fun line ->
      match after ~prefix:"    public fun " ~stops:[ '(' ] line with
      | Some name ->
          let returned =
            match Text.split ~sub:"): " line with
            | [ _; rest ] -> List.hd (Text.split ~sub:" =" rest)
            | _ -> ""
          in
          Some (name, returned)
      | None ->
          Option.map
            (fun name -> (name, ""))
            (after ~prefix:"    public val " ~stops:[ ':' ] line))

(* The names [files] under [root] declare at their top. *)
let top_level ~root files =
  List.concat_map
    (fun (f : Output.file) ->
      if String.starts_with ~prefix:root f.path then
        lines f.text
        |> List.filter_map (fun line ->
            List.find_map
              (fun prefix -> after ~prefix ~stops:[ '('; ' '; '<'; ':' ] line)
              [
                "public data class ";
                "public data object ";
                "public sealed interface ";
                "public enum class ";
                "public class ";
                "public object ";
                "internal object ";
              ])
      else [])
    files

let written = top_level ~root:directory files

(* The types xynolog.types declares. *)
let declared =
  match Kotlin_sdk.generate protocol.spec with
  | Ok generated ->
      top_level ~root:"kotlin/sdk/src/generated/kotlin/xynolog/types/" generated
  | Error message -> failwith message

let strings = Alcotest.(list string)

let unqualified reference =
  match String.split_on_char '.' reference with
  | [ "ProtocolData"; name ] -> name
  | _ -> failwith (reference ^ " is no member of ProtocolData")

let each_reference_is_a_member () =
  let items =
    List.map (fun t -> Catalog.Table t) catalog.tables
    @ List.map (fun s -> Catalog.Schema s) catalog.schemas
    @ List.map (fun d -> Catalog.Document d) catalog.documents
    @ List.map (fun s -> Catalog.Suite s) catalog.suites
  in
  Alcotest.check strings
    "every item's reference, a member ProtocolData declares" []
    (List.filter_map
       (fun item ->
         let name = unqualified (writer.reference item) in
         if List.mem_assoc name members then None else Some name)
       items
    |> List.sort_uniq compare)

let each_table_as_its_type () =
  Alcotest.check strings "each table, read as the type the catalog gives it" []
    (List.filter_map
       (fun (t : Catalog.table) ->
         let returned =
           List.assoc (unqualified (writer.reference (Table t))) members
         in
         let types name =
           returned = "xynolog.types." ^ name && List.mem name declared
         in
         let read_as_its_type =
           match t.typed with
           | Carried name | Rooted name -> types name
           | From_model when List.mem t.model.path Service_tables.client_tables
             ->
               types (Service_tables.type_of t.model.path)
           | From_model ->
               (not (String.contains returned '.')) && List.mem returned written
         in
         if read_as_its_type then None else Some (t.path ^ ": " ^ returned))
       catalog.tables)

let each_written_type_once () =
  Alcotest.check strings "each name protocoldata declares, declared once" []
    (List.filter
       (fun name -> List.length (List.filter (( = ) name) written) > 1)
       written
    |> List.sort_uniq compare)

let () =
  Alcotest.run "kotlin_loaders"
    [
      ( "loaders",
        [
          case "each item's reference is a member" each_reference_is_a_member;
          case "each table, as its type" each_table_as_its_type;
          case "each written type, declared once" each_written_type_once;
        ] );
    ]
