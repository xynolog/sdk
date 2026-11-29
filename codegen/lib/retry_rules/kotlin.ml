(* The retry rules as the Kotlin SDK keeps them (xynolog.retry): a RetryRule
   per rule, named as the table names it, and RETRY_RULES, every one of them
   by its name. *)

module K = Kotlin_syntax

let constant_name (r : Rules.t) = String.uppercase_ascii r.name
let set_of values = K.call (K.Name "setOf") values

let rule (r : Rules.t) =
  K.property
    ~about:(K.Block (Rules.about r))
    ~annotations:[ K.annotation "Generated" ]
    ~visibility:K.Public ~type_:(K.Type "RetryRule")
    ~value:
      (K.Same_line
         (K.named_call (K.Name "RetryRule")
            [
              ("name", K.Str r.name);
              ("statuses", set_of (List.map (fun n -> K.Int n) r.statuses));
              ( "statusFrom",
                Option.fold ~none:K.Null ~some:(fun n -> K.Int n) r.status_from
              );
              ( "idempotentMethods",
                Option.fold ~none:K.Null
                  ~some:(fun methods ->
                    set_of (List.map (fun m -> K.Str m) methods))
                  r.idempotent_methods );
              ("noResponse", K.Bool r.no_response);
            ]))
    (constant_name r)

let file rules =
  Kotlin_sdk.table ~from_:"retry/rules.json" __FILE__ ~package:"xynolog.retry"
    ~name:"RetryRules" ~imports:[ "xynolog.Generated" ]
    (List.map rule rules
    @ [
        K.property
          ~about:(K.Block "Every rule of retry/rules.json, by its name.")
          ~annotations:[ K.annotation "Generated" ]
          ~visibility:K.Public
          ~type_:(K.Generic ("Map", [ K.Type "String"; K.Type "RetryRule" ]))
          ~value:
            (K.Same_line
               (K.call (K.Name "mapOf")
                  (List.map
                     (fun (r : Rules.t) ->
                       K.Binary (K.Str r.name, K.To, K.Name (constant_name r)))
                     rules)))
          "RETRY_RULES";
      ])
