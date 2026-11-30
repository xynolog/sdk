(* The retry rules as the Go SDK carries them (go/retry_gen.go): the table, a
   value of package api's type of its schema, RetryRules, read from its JSON
   as the services' tables are, which retry.go's rules ask. *)

module G = Go_syntax

let file ~table ~json =
  let model = Go_types.table_model table in
  {
    Output.path = "go/retry_gen.go";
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
                           "retryRules is protocol/specs/src/%s, read as \
                            api.%s."
                           table model))
                   "retryRules"
                   (G.Call
                      ( G.Instance
                          ( G.Name "protocoltable.Read",
                            [ G.Named ("api." ^ model) ] ),
                        [ G.Quoted json ] )));
            ];
        };
  }
