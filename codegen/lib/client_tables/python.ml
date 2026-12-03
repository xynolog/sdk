(* A clients' table as the Python SDK carries it: the table, read as its
   schema's model, as the services' tables are read. The retry rules
   (xynolog._retry_rules) are xynolog.retry's own; each service role's group
   (xynolog.service_groups) is a caller's to read. *)

module P = Python_syntax

let file ~at:(path, name) ~table ~json =
  let model = Python_types.table_model table in
  {
    Output.path = path;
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
                ~value:(P.List (P.items [ P.item (P.Str name) ]));
              P.assign name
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
