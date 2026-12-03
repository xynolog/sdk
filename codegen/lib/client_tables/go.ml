(* A clients' table as the Go SDK carries it: a value of package api's type
   of its schema, read from its JSON as the services' tables are. The retry
   rules (go/retry_gen.go) are retry.go's own; each service role's group
   (go/service_groups_gen.go) is exported, for a caller to read. *)

module G = Go_syntax

let file ~at:(path, name) ~table ~json =
  let model = Go_types.table_model table in
  {
    Output.path;
    text =
      G.text
        {
          header =
            G.verbatim
              ("Code generated from protocol/specs/src/" ^ table
             ^ " — DO NOT EDIT.\n\nRegenerate: make generate ("
             ^ Banner.writer __FILE__ ^ ")");
          package = "xynolog";
          imports =
            [
              [
                "github.com/xynolog/sdk/go/api";
                "github.com/xynolog/sdk/go/internal/protocoltable";
              ];
            ];
          decls =
            [
              G.Var
                (G.spec
                   ~doc:
                     (G.prose
                        (Printf.sprintf
                           "%s is protocol/specs/src/%s, read as api.%s." name
                           table model))
                   name
                   (G.Call
                      ( G.Instance
                          ( G.Name "protocoltable.Read",
                            [ G.Named ("api." ^ model) ] ),
                        [ G.Quoted json ] )));
            ];
        };
  }
