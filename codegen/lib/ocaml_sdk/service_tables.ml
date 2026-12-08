(* The tables the OCaml SDK carries ([Roots.carried_tables]): each as a module
   of its library (ocaml/sdk/lib/<model>.ml), the types Protocol's compiler
   derives from its schema ([Places.schema_of], Model), what writes and reads
   each, and its value as them ([Table_module]). The tables the services keep to
   ([Roots.service_tables]), which the applications built on the SDK read, are
   also in [Service_tables] (ocaml/sdk/lib/service_tables.ml), each by its
   module's name, which [Xynolog] gives the applications. The clients' own
   ([Roots.client_tables]) [Xynolog] gives by their own modules' names, as
   Protocol_data reads them as their types. *)

module M = Xynolog_protocol_model.Model

let refusal file message = { Decode.file; pointer = ""; message }

let files (protocol : Protocol.t) =
  let spec = protocol.spec in
  match protocol.models with
  | { tables = models; harness = _ } ->
      let file path =
        match List.find_opt (fun (m : M.model) -> m.path = path) models with
        | None -> Error (refusal path "is no table Protocol's compiler models")
        | Some model ->
            Result.bind
              (Table_value.table model (Protocol.json protocol path))
              (Table_module.file
                 ~path:("ocaml/sdk/lib/" ^ model.model_name ^ ".ml")
                 model)
      in
      let written, refused =
        List.partition_map
          (fun path ->
            match file path with Ok f -> Left f | Error e -> Right e)
          (Roots.carried_tables spec)
      in
      let module_of path =
        let m = List.find (fun (m : M.model) -> m.path = path) models in
        String.capitalize_ascii m.model_name
      in
      let aliases =
        Ocaml_syntax.implementation ~path:"ocaml/sdk/lib/service_tables.ml"
          ~banner:
            (Banner.ocaml
               ~from_:"every table the services keep to (codegen/lib/roots.ml)"
               __FILE__)
          (List.map
             (fun path ->
               let m = module_of path in
               Ocaml_syntax.module_alias m m)
             (Roots.service_tables spec))
      in
      if refused = [] then Ok (written @ [ aliases ]) else Error refused
