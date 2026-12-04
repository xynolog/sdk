(* Generated from protocol/specs/src/control/ErrorData.json; do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

let schema : Yojson.Safe.t =
  `Assoc
    [
      ("$schema", `String "https://json-schema.org/draft/2020-12/schema");
      ("$id", `String "https://xynolog.org/protocol/ErrorData.json");
      ("title", `String "ErrorData");
      ("type", `String "object");
      ( "description",
        `String
          "The data of a control error: the launcher's code for the failure, \
           one of specs/src/errors/codes.json's control group, and what a \
           client can act on. A request's failure is never only a message." );
      ( "properties",
        `Assoc
          [
            ( "code",
              `Assoc
                [
                  ("type", `String "string");
                  ("x-xynolog-codes", `List [ `String "control" ]);
                  ( "description",
                    `String
                      "Why the request failed: a code of the control group of \
                       specs/src/errors/codes.json." );
                ] );
            ( "retryable",
              `Assoc
                [
                  ("type", `String "boolean");
                  ( "description",
                    `String
                      "Whether the same request can succeed sent again \
                       unchanged, once something outside it changes: a start \
                       finishes, a runtime is installed, a stack comes up." );
                ] );
            ( "fields",
              `Assoc
                [
                  ("type", `String "array");
                  ( "items",
                    `Assoc
                      [
                        ( "$ref",
                          `String "https://xynolog.org/protocol/FieldFault.json"
                        );
                      ] );
                  ( "description",
                    `String
                      "For params the contract refuses: each fault, where it \
                       is." );
                ] );
            ( "choices",
              `Assoc
                [
                  ("type", `String "array");
                  ( "items",
                    `Assoc
                      [
                        ( "$ref",
                          `String "https://xynolog.org/protocol/Target.json" );
                      ] );
                  ( "description",
                    `String
                      "For control.target-required and \
                       control.target-ambiguous: each target the request could \
                       have meant, to send again with one." );
                ] );
            ( "supported",
              `Assoc
                [
                  ("type", `String "array");
                  ("items", `Assoc [ ("type", `String "string") ]);
                  ( "description",
                    `String
                      "For control.unsupported-api-version: each version this \
                       launcher speaks." );
                ] );
            ( "mayStillRun",
              `Assoc
                [
                  ("type", `String "boolean");
                  ( "description",
                    `String
                      "For a cancelled stack.start: whether services the start \
                       launched may still be running. The launcher stops \
                       waiting, and stops nothing." );
                ] );
          ] );
      ("required", `List [ `String "code"; `String "retryable" ]);
      ("additionalProperties", `Bool false);
    ]
