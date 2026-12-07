(* Generated from protocol/specs/src/control/ErrorData.json; do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

let schema : Yojson.Safe.t =
  `Assoc
    [
      ("$schema", `String "https://json-schema.org/draft/2020-12/schema");
      ("$id", `String "https://xynolog.org/protocol/ErrorData.json");
      ("title", `String "ErrorData");
      ( "description",
        `String
          "The data of a control error: the launcher's code for the failure, \
           one of definitions/tables/errors/codes.ml's control group, and what \
           a client can act on. A request's failure is never only a message." );
      ("type", `String "object");
      ( "properties",
        `Assoc
          [
            ( "code",
              `Assoc
                [
                  ( "description",
                    `String
                      "Why the request failed: a code of the control group of \
                       definitions/tables/errors/codes.ml." );
                  ("type", `String "string");
                  ("x-xynolog-codes", `List [ `String "control" ]);
                ] );
            ( "retryable",
              `Assoc
                [
                  ( "description",
                    `String
                      "Whether the same request can succeed sent again \
                       unchanged, once something outside it changes: a start \
                       finishes, a runtime is installed, a stack comes up." );
                  ("type", `String "boolean");
                ] );
            ( "fields",
              `Assoc
                [
                  ( "description",
                    `String
                      "For params the contract refuses: each fault, where it \
                       is." );
                  ("type", `String "array");
                  ( "items",
                    `Assoc
                      [
                        ( "$ref",
                          `String "https://xynolog.org/protocol/FieldFault.json"
                        );
                      ] );
                ] );
            ( "choices",
              `Assoc
                [
                  ( "description",
                    `String
                      "For control.target-required and \
                       control.target-ambiguous: each target the request could \
                       have meant, to send again with one." );
                  ("type", `String "array");
                  ( "items",
                    `Assoc
                      [
                        ( "$ref",
                          `String "https://xynolog.org/protocol/Target.json" );
                      ] );
                ] );
            ( "supported",
              `Assoc
                [
                  ( "description",
                    `String
                      "For control.unsupported-api-version: each version this \
                       launcher speaks." );
                  ("type", `String "array");
                  ("items", `Assoc [ ("type", `String "string") ]);
                ] );
            ( "mayStillRun",
              `Assoc
                [
                  ( "description",
                    `String
                      "For a cancelled stack.start: whether services the start \
                       launched may still be running. The launcher stops \
                       waiting, and stops nothing." );
                  ("type", `String "boolean");
                ] );
          ] );
      ("required", `List [ `String "code"; `String "retryable" ]);
      ("additionalProperties", `Bool false);
    ]
