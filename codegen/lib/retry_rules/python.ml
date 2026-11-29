(* The retry rules as the Python SDK keeps them (xynolog.retry_rules): a
   RetryRule (xynolog.retry) per rule, named as the table names it, and
   RETRY_RULES, every one of them by its name. *)

module P = Python_syntax

let path = "python/sdk/src/xynolog/retry_rules.py"
let constant_name (r : Rules.t) = String.uppercase_ascii r.name
let none = P.Name "None"

let rule (r : Rules.t) =
  P.assign ~annotation:(P.Name "Final")
    ~value:
      (P.call "RetryRule"
         [
           P.keyword "name" (P.Str r.name);
           P.keyword "statuses"
             (P.tuple (List.map (fun n -> P.item (P.Int n)) r.statuses));
           P.keyword "status_from"
             (Option.fold ~none ~some:(fun n -> P.Int n) r.status_from);
           P.keyword "idempotent_methods"
             (Option.fold ~none ~some:P.strings r.idempotent_methods);
           P.keyword "no_response"
             (P.Name (if r.no_response then "True" else "False"));
         ])
    ~doc:(P.As_is (Rules.about r))
    (constant_name r)

let file rules =
  let names = List.map constant_name rules in
  {
    Output.path;
    text =
      P.text
        {
          header =
            Banner.python_lines ~from_:"protocol/specs/src/retry/rules.json"
              __FILE__;
          doc =
            As_is "Each retry rule of `protocol/specs/src/retry/rules.json`.";
          imports =
            [
              [
                P.From ("collections.abc", [ "Mapping" ]);
                P.From ("types", [ "MappingProxyType" ]);
                P.From ("typing", [ "Final" ]);
              ];
              [ P.From ("xynolog.retry", [ "RetryRule" ]) ];
            ];
          body =
            P.assign "__all__"
              ~value:
                (P.List
                   (P.items
                      (List.map
                         (fun n -> P.item (P.Str n))
                         (List.sort compare ("RETRY_RULES" :: names)))))
            :: List.map rule rules
            @ [
                P.assign
                  ~annotation:
                    (P.sub "Final"
                       [
                         P.item
                           (P.sub "Mapping"
                              [
                                P.item (P.Name "str");
                                P.item (P.Name "RetryRule");
                              ]);
                       ])
                  ~value:
                    (P.call "MappingProxyType"
                       [
                         P.item
                           (P.Dict
                              (P.items
                                 (List.map
                                    (fun (r : Rules.t) ->
                                      P.entry (P.Str r.name)
                                        (P.Name (constant_name r)))
                                    rules)));
                       ])
                  ~doc:(P.As_is "Every rule of retry/rules.json, by its name.")
                  "RETRY_RULES";
              ];
        };
  }
