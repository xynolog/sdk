(* The retry rules as the Go SDK keeps them (go/retry_gen.go): each rule's
   sets as the values of a RetryRule, whose Retryable (go/retry.go) asks
   them. A member the rule does not state is left out. *)

module G = Go_syntax

let path = "go/retry_gen.go"

let ints values =
  G.inline ~of_:(G.Slice (G.Named "int"))
    (List.map (fun n -> G.item (G.Int n)) values)

let strings values =
  G.inline ~of_:(G.Slice (G.Named "string"))
    (List.map (fun s -> G.item (G.Quoted s)) values)

let rule_name name = "RetryRule" ^ String.capitalize_ascii name

let rule (r : Rules.t) =
  let stated =
    List.filter_map Fun.id
      [
        Some (G.keyed "Name" (G.Quoted r.name));
        Some (G.keyed "Statuses" (ints r.statuses));
        Option.map
          (fun from ->
            G.keyed "StatusFrom" (G.Call (G.Name "new", [ G.Int from ])))
          r.status_from;
        Option.map
          (fun methods -> G.keyed "IdempotentMethods" (strings methods))
          r.idempotent_methods;
        (if r.no_response then Some (G.keyed "NoResponse" (G.Name "true"))
         else None);
      ]
  in
  G.spec
    ~doc:
      (G.prose
         (Printf.sprintf "%s is the %s rule of retry/rules.json."
            (rule_name r.name) r.name))
    (rule_name r.name)
    (G.inline ~of_:(G.Named "RetryRule") stated)

let file rules =
  let rules = List.map rule rules in
  {
    Output.path;
    text =
      G.text
        {
          header =
            G.verbatim
              ("Code generated from protocol/specs/src/retry/rules.json — DO \
                NOT EDIT.\n\n\
                Regenerate: make generate (" ^ Banner.writer __FILE__ ^ ")");
          package = "xynolog";
          imports = [];
          decls =
            [
              G.Vars { doc = []; spacing = Spaced; specs = rules };
              G.Func
                {
                  doc = G.prose "RetryRules is every rule of retry/rules.json.";
                  receiver = None;
                  name = "RetryRules";
                  params = [];
                  results = G.Unnamed [ G.Slice (G.Named "RetryRule") ];
                  body =
                    G.One_line
                      (G.Return
                         [
                           G.inline ~of_:(G.Slice (G.Named "RetryRule"))
                             (List.map
                                (fun (s : G.spec) -> G.item (G.Name s.name))
                                rules);
                         ]);
                };
            ];
        };
  }
