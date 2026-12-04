(* OCaml: ocaml/sdk/lib/schema_texts.ml, the library's Schema_texts. A text
   by its [$id] is a pair of an association list, in the order the texts are
   derived. *)

module O = Ocaml_syntax

let path = "ocaml/sdk/lib/schema_texts.ml"

let file (t : Model.t) =
  let about s = String.capitalize_ascii s in
  let str name doc value = O.let_ name (O.string value) ~about:(about doc) in
  let table name doc pairs =
    O.let_ name ~about:(about doc)
      ~type_:
        (O.type_ "list"
           ~args:[ O.type_tuple [ O.type_ "string"; O.type_ "string" ] ])
      (O.list
         (List.map (fun (k, v) -> O.tuple [ O.string k; O.string v ]) pairs))
  in
  O.implementation ~path
    ~banner:(Banner.ocaml ~from_:Model.from_ __FILE__)
    [
      str "gateway_openapi" Model.about_gateway t.gateway_openapi;
      str "archivist_openapi" Model.about_archivist t.archivist_openapi;
      str "service_schemas" Model.about_services t.service_schemas;
      table "control_schemas" Model.about_control t.control_schemas;
      table "stack_schemas" Model.about_stack t.stack_schemas;
      table "stack_kind_schemas" Model.about_stack_kinds t.stack_kinds;
    ]
