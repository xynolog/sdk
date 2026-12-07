(* The C# types the loader writes of the pinned Protocol's tables
   (Csharp_sdk.Table_models), each of a table Roots gives no type: each named
   once in their namespace, and none, nor any case of a union among them, by
   the name Required.Held is handed (WireJson.SchemaOf), named as a schema of
   C#'s Required table, which holds a model to the schema of that name,
   whatever its namespace. *)

open Xynolog_codegen
module Catalog = Loaders.Catalog
module Table_models = Csharp_sdk.Table_models
module M = Xynolog_protocol_model.Model

let case name test = Alcotest.test_case name `Quick test

let failed errors =
  List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
  exit 1

let protocol =
  match Pinned.protocol with Ok protocol -> protocol | Error e -> failed e

let written =
  List.concat_map
    (fun (table : Catalog.table) ->
      match table.typed with
      | From_model ->
          List.map
            (fun decl -> (table.model.model_name, decl))
            table.model.decls
      | Carried _ | Rooted _ -> [])
    (Catalog.of_protocol protocol).tables

let declared =
  List.map
    (fun (model, decl) ->
      Table_models.name ~model (Table_models.decl_name decl))
    written

(* Each type's name and each union's cases', as Required.Held is handed
   them: a case's after its union's. *)
let held =
  List.concat_map
    (fun (model, (decl : M.decl)) ->
      let name = Table_models.name ~model (Table_models.decl_name decl) in
      match decl with
      | Record _ | Enum _ -> [ name ]
      | Variant (_, cases) ->
          name :: List.map (fun c -> name ^ Table_models.case_name c) cases)
    written

let required =
  match (Required.derive protocol.spec, Bus.Registry.of_spec protocol.spec) with
  | Error e, _ | _, Error e -> failed e
  | Ok derivation, Ok bus ->
      List.map fst derivation.shapes
      @ List.map fst (Bus.Csharp.made bus.channels)

let repeated names =
  List.filter
    (fun name -> List.length (List.filter (String.equal name) names) > 1)
    names
  |> List.sort_uniq compare

let strings = Alcotest.(list string)

let each_named_once () =
  Alcotest.(check bool) "the loader writes types" true (declared <> []);
  Alcotest.check strings "no name twice" [] (repeated declared)

let none_a_required_schema () =
  Alcotest.check strings "no name of the Required table" []
    (List.sort_uniq compare (List.filter (fun n -> List.mem n required) held))

let () =
  Alcotest.run "csharp_loaders"
    [
      ( "table types",
        [
          case "each named once" each_named_once;
          case "none a schema of the Required table" none_a_required_schema;
        ] );
    ]
