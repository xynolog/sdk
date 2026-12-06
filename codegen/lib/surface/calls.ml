(* What each SDK writes from protocol/specs/src/client/surface.json
   ([Methods]): its namespaces' types, and its surface test's calls, every
   method called with a case's arguments, as the SDK takes its parameters. *)

let files ~root:_ ({ spec; _ } : Protocol.t) =
  Result.bind (Required.derive spec) @@ fun derivation ->
  match
    let methods = Methods.derive spec in
    let typing = Typing.of_spec spec ~tables:(Roots.service_tables spec) in
    let kinds =
      List.map
        (fun (k : Tables.Identifiers_kinds.kinds_item) -> k.schema)
        spec.tables.identifiers_kinds.kinds
    in
    [
      Typescript.file spec methods;
      Go.file spec methods;
      Csharp.file spec methods;
      Swift.file spec methods;
      Kotlin.file spec methods;
      Python_namespaces.file ~kinds typing spec methods;
      Python.file ~kinds typing methods;
      Rust.file ~kinds
        ~held:(Rust_types.held spec ~held:(List.map fst derivation.shapes))
        spec methods;
    ]
  with
  | files -> Ok files
  | exception Definitions.Refused message ->
      Error [ { Decode.file = Methods.file; pointer = ""; message } ]
