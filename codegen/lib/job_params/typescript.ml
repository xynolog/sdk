(* The schema a claimed job's params are read as, by its job type, as the
   TypeScript SDK names it (typescript/sdk/src/job-params.ts): a constant of
   each job type's schema name, which a worker reads the params as. *)

module S = Typescript_syntax

let path = "typescript/sdk/src/job-params.ts"

let file (schemas : Model.t list) =
  {
    Output.path;
    text =
      S.text
        {
          banner =
            Banner.typescript_lines
              ~authority:[ "protocol/specs/src/" ^ Model.file ]
              __FILE__;
          body =
            [
              S.import ~type_only:true
                [ "components"; "JobType" ]
                "@xynolog/core";
              S.const
                ~about:
                  [
                    S.Doc
                      "The schema a job's params are its job type's by \
                       (WORKER-CONTRACT R3): the one JobCreateCommand's branch \
                       for the job type names its params by.";
                  ]
                ~as_const:true
                ~satisfies:
                  (S.T_generic
                     ( "Record",
                       [
                         S.T_name "JobType";
                         S.T_keyof
                           (S.T_index (S.T_name "components", S.T_str "schemas"));
                       ] ))
                "JOB_PARAMS_SCHEMAS"
                (S.rows
                   (List.map
                      (fun (m : Model.t) ->
                        S.entry (S.Ident m.job_type) (S.Str m.schema))
                      schemas));
            ];
        };
  }
