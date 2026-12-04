(* Go: go/schematexts/texts_gen.go, the package schematexts. *)

module G = Go_syntax

let path = "go/schematexts/texts_gen.go"

let text (t : Model.t) =
  let q s = G.Quoted s in
  let map pairs =
    G.lines
      ~of_:(G.Map (G.Named "string", G.Named "string"))
      ~spacing:Spaced
      (List.map (fun (key, value) -> G.element ~key:(q key) (q value)) pairs)
  in
  let var name about value =
    G.Var (G.spec ~doc:(G.prose (name ^ ": " ^ about)) name value)
  in
  let const name about value =
    G.Const (G.spec ~doc:(G.prose (name ^ ": " ^ about)) name (q value))
  in
  G.text
    {
      header =
        G.verbatim
          ("Code generated from " ^ Model.from_
         ^ " — DO NOT EDIT.\n\nRegenerate: make generate ("
         ^ Banner.writer __FILE__ ^ ")");
      package = "schematexts";
      imports = [];
      decls =
        [
          const "GatewayOpenAPI" Model.about_gateway t.gateway_openapi;
          const "ArchivistOpenAPI" Model.about_archivist t.archivist_openapi;
          const "ServiceSchemas" Model.about_services t.service_schemas;
          var "ControlSchemas" Model.about_control (map t.control_schemas);
          var "StackSchemas" Model.about_stack (map t.stack_schemas);
          var "StackKindSchemas" Model.about_stack_kinds (map t.stack_kinds);
        ];
    }

let file t = { Output.path; text = text t }
