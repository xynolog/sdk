(* The retry rules as the Rust SDK keeps them (rust/sdk/src/generated/
   retry_rules.rs, which retry.rs includes): a RetryRule constant per rule,
   named as the table names it, and RETRY_RULES, every one of them. *)

module R = Rust_syntax

let path = "rust/sdk/src/generated/retry_rules.rs"

let option f = function
  | None -> R.Path [ "None" ]
  | Some v -> R.Call (R.Path [ "Some" ], [ f v ])

let slice f values = R.Ref_of (R.Array (List.map f values))
let constant_name (r : Rules.t) = String.uppercase_ascii r.name

let rule (r : Rules.t) =
  R.Const
    {
      doc = [ Rules.about r ];
      attrs = [];
      vis = Pub;
      name = constant_name r;
      ty = R.named "RetryRule";
      value =
        R.Struct
          ( [ "RetryRule" ],
            [
              ("name", R.Str r.name);
              ("statuses", slice (fun n -> R.Int n) r.statuses);
              ("status_from", option (fun n -> R.Int n) r.status_from);
              ( "idempotent_methods",
                option (slice (fun m -> R.Str m)) r.idempotent_methods );
              ("no_response", R.Bool r.no_response);
            ],
            None );
    }

let file rules =
  {
    Output.path;
    text =
      R.text
        ~header:
          (Banner.lines ~from_:"protocol/specs/src/retry/rules.json" __FILE__)
        (List.map rule rules
        @ [
            R.Const
              {
                doc = [ "Every rule of retry/rules.json." ];
                attrs = [];
                vis = Pub;
                name = "RETRY_RULES";
                ty =
                  R.Array_of
                    (R.Ref (None, R.named "RetryRule"), List.length rules);
                value =
                  R.Array
                    (List.map
                       (fun r -> R.Ref_of (R.Path [ constant_name r ]))
                       rules);
              };
          ]);
  }
