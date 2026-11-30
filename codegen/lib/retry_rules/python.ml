(* The retry rules as the Python SDK carries them (xynolog._retry_rules,
   which xynolog.retry asks): the table, read as its schema's model,
   RetryRules, as the services' tables are read. *)

module P = Python_syntax

let file ~table ~json =
  let model = Python_types.table_model table in
  {
    Output.path = "python/sdk/src/xynolog/_retry_rules.py";
    text =
      P.text
        {
          header =
            Banner.python_lines ~from_:("protocol/specs/src/" ^ table) __FILE__;
          doc =
            Wrapped
              (Printf.sprintf "protocol/specs/src/%s, read as `%s`." table model);
          imports =
            [
              [ P.From ("typing", [ "Final" ]) ];
              [ P.From ("xynolog.types", [ model ]) ];
            ];
          body =
            [
              P.assign "__all__"
                ~value:(P.List (P.items [ P.item (P.Str "RULES") ]));
              P.assign "RULES"
                ~annotation:(P.sub "Final" [ P.item (P.Name model) ])
                ~value:
                  (P.Call
                     ( P.Name (model ^ ".model_validate_json"),
                       P.items
                         [
                           P.item
                             (P.Joined
                                (Python_types.pieces 80
                                   (Python_types.ascii_json json)));
                         ] ));
            ];
        };
  }
