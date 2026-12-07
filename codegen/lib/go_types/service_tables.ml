(* The tables the services keep to, as the Go SDK carries them
   (go/servicetables/tables_gen.go): each of [Roots.service_tables] a value of
   package api's type of its own schema, read from the table's JSON as
   protocol/specs/src holds it. *)

module G = Go_syntax

let path = "go/servicetables/tables_gen.go"

let text (protocol : Protocol.t) ~table_model =
  let tables = Roots.service_tables protocol.spec in
  let json table = Yojson.Safe.to_string (Protocol.json protocol table) in
  G.text
    {
      header =
        G.verbatim
          ("Code generated from the services' tables of protocol/specs/src — \
            DO NOT EDIT.\n\n\
            Regenerate: make generate (" ^ Banner.writer __FILE__ ^ ")");
      package = "servicetables";
      imports =
        [
          [
            "github.com/xynolog/sdk/go/api";
            "github.com/xynolog/sdk/go/internal/protocoltable";
          ];
        ];
      decls =
        [
          G.Vars
            {
              doc = [];
              spacing = Spaced;
              specs =
                List.map
                  (fun table ->
                    let model = table_model table in
                    G.spec
                      ~doc:
                        (G.prose
                           (Printf.sprintf
                              "%s is protocol/specs/src/%s, read as api.%s."
                              model table model))
                      model
                      (G.Call
                         ( G.Instance
                             ( G.Name "protocoltable.Read",
                               [ G.Named ("api." ^ model) ] ),
                           [ G.Quoted (json table) ] )))
                  tables;
            };
        ];
    }

let file protocol ~table_model =
  { Output.path; text = text protocol ~table_model }
