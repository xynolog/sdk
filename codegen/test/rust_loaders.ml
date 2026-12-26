(* Rust's typed loaders (xynolog_protocol_data) of the pinned Protocol: a
   table Roots gives a type (the catalog's [typed]) is read as the type
   types.rs declares by that name, and every other table as the type its
   loader declares beside it, so no table has two types. *)

open Xynolog_codegen
module Catalog = Loaders.Catalog
module R = Rust_syntax

let case name test = Alcotest.test_case name `Quick test

let failed errors =
  List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
  exit 1

let protocol =
  match Pinned.protocol with
  | Ok protocol -> protocol
  | Error errors -> failed errors

let catalog = Catalog.of_protocol protocol
let path = "rust/protocol-data/src/generated/protocol_data.rs"

let written =
  match Loaders.files ~root:".." protocol with
  | Error errors -> failed errors
  | Ok files -> (
      match List.find_opt (fun (f : Output.file) -> f.path = path) files with
      | Some file -> String.split_on_char '\n' file.text
      | None -> failwith (path ^ " is not written"))

(* Every type types.rs declares, by name. *)
let declared =
  match Required.derive protocol.spec with
  | Error errors -> failed errors
  | Ok derivation ->
      List.filter_map
        (function
          | R.Struct_def { name; _ }
          | R.Unit_struct { name; _ }
          | R.Enum { name; _ }
          | R.Type_alias { name; _ } ->
              Some name
          | _ -> None)
        (Rust_types.items protocol.spec ~held:(List.map fst derivation.shapes))

(* The type the loader of [table] reads it as, as its doc says. *)
let read_as (table : Catalog.table) =
  let doc = Printf.sprintf "/// `%s`, read as `" table.path in
  List.find_map
    (fun line ->
      if String.starts_with ~prefix:doc line then
        let rest =
          String.sub line (String.length doc)
            (String.length line - String.length doc)
        in
        Some (String.sub rest 0 (String.index rest '`'))
      else None)
    written

(* The type the catalog says Roots gives [table], if any. *)
let given (table : Catalog.table) =
  match table.typed with
  | Carried name | Rooted name -> Some name
  | From_model -> None

let each_table_is_read_as_its_one_type () =
  let wrong =
    List.filter_map
      (fun (table : Catalog.table) ->
        let expected =
          match given table with
          | Some name -> "types::" ^ name
          | None -> Definitions.stem table.model.schema
        in
        match read_as table with
        | Some ty when ty = expected -> None
        | Some ty ->
            Some
              (Printf.sprintf "%s: read as %s, not %s" table.path ty expected)
        | None -> Some (table.path ^ ": no loader reads it"))
      catalog.tables
  in
  Alcotest.(check (list string))
    "each table, as types.rs's type where Roots gives it one" [] wrong

let each_type_roots_gives_is_declared () =
  Alcotest.(check (list string))
    "each type Roots gives a table, which types.rs declares" []
    (List.filter_map
       (fun table ->
         match given table with
         | Some name when not (List.mem name declared) ->
             Some (table.path ^ ": types.rs declares no " ^ name)
         | _ -> None)
       catalog.tables)

let () =
  Alcotest.run "rust_loaders"
    [
      ( "tables",
        [
          case "each table is read as its one type"
            each_table_is_read_as_its_one_type;
          case "each type Roots gives is declared"
            each_type_roots_gives_is_declared;
        ] );
    ]
