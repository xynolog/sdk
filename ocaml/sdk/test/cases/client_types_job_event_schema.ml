(* Generated from protocol/specs/src/client/types/JobEvent.json. Do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

let schema : Yojson.Safe.t =
  `Assoc
    [
      ("$schema", `String "https://json-schema.org/draft/2020-12/schema");
      ("$id", `String "https://xynolog.org/protocol/JobEvent.json");
      ("title", `String "JobEvent");
      ( "description",
        `String
          "What a delegation reports as its job goes, told apart by `kind`, \
           JobEventKind's: the queue's naming of the job first, then its \
           progress, each failure the queue will try again, and each frame of \
           the job's that was refused, and last its completion. A failure the \
           queue will not try again is no event: the delegation ends with it, \
           as an error (contract/JOBS.md). Each operation that delegates \
           completes with its own verb's completion, a C, a branch of \
           JobCompleteCommand." );
      ("x-xynolog-typeParameters", `List [ `String "C" ]);
      ( "oneOf",
        `List
          [
            `Assoc
              [
                ("type", `String "object");
                ("description", `String "The queue took the job.");
                ( "properties",
                  `Assoc
                    [
                      ( "kind",
                        `Assoc
                          [
                            ("type", `String "string");
                            ("enum", `List [ `String "created" ]);
                          ] );
                      ( "data",
                        `Assoc
                          [
                            ( "$ref",
                              `String
                                "https://xynolog.org/protocol/JobCreatedResultResponse.json"
                            );
                          ] );
                    ] );
                ("required", `List [ `String "kind"; `String "data" ]);
                ("additionalProperties", `Bool false);
              ];
            `Assoc
              [
                ("type", `String "object");
                ("description", `String "The job's progress.");
                ( "properties",
                  `Assoc
                    [
                      ( "kind",
                        `Assoc
                          [
                            ("type", `String "string");
                            ("enum", `List [ `String "progress" ]);
                          ] );
                      ( "data",
                        `Assoc
                          [
                            ( "$ref",
                              `String
                                "https://xynolog.org/protocol/JobProgress.json"
                            );
                          ] );
                    ] );
                ("required", `List [ `String "kind"; `String "data" ]);
                ("additionalProperties", `Bool false);
              ];
            `Assoc
              [
                ("type", `String "object");
                ( "description",
                  `String
                    "The job failed, and the queue will try it again: its \
                     job:fail says `willRetry`. Any other failure ends the \
                     delegation instead, as job.failed (contract/JOBS.md)." );
                ( "properties",
                  `Assoc
                    [
                      ( "kind",
                        `Assoc
                          [
                            ("type", `String "string");
                            ("enum", `List [ `String "failed" ]);
                          ] );
                      ( "data",
                        `Assoc
                          [
                            ( "$ref",
                              `String
                                "https://xynolog.org/protocol/JobFailCommand.json"
                            );
                          ] );
                    ] );
                ("required", `List [ `String "kind"; `String "data" ]);
                ("additionalProperties", `Bool false);
              ];
            `Assoc
              [
                ("type", `String "object");
                ( "description",
                  `String
                    "A frame of the job's was refused: its channel, the member \
                     at fault, and why." );
                ( "properties",
                  `Assoc
                    [
                      ( "kind",
                        `Assoc
                          [
                            ("type", `String "string");
                            ("enum", `List [ `String "refused" ]);
                          ] );
                      ( "data",
                        `Assoc
                          [
                            ("type", `String "object");
                            ( "properties",
                              `Assoc
                                [
                                  ( "channel",
                                    `Assoc
                                      [
                                        ( "$ref",
                                          `String
                                            "https://xynolog.org/protocol/FrameRefusal.json#/properties/channel"
                                        );
                                        ( "description",
                                          `String
                                            "The channel the frame came on." );
                                      ] );
                                  ( "member",
                                    `Assoc
                                      [
                                        ( "$ref",
                                          `String
                                            "https://xynolog.org/protocol/FrameRefusal.json#/properties/member"
                                        );
                                        ( "description",
                                          `String
                                            "The member at fault, named by its \
                                             way from the frame." );
                                      ] );
                                  ( "reason",
                                    `Assoc
                                      [
                                        ( "$ref",
                                          `String
                                            "https://xynolog.org/protocol/FrameRefusal.json#/properties/reason"
                                        );
                                      ] );
                                ] );
                            ( "required",
                              `List
                                [
                                  `String "channel";
                                  `String "member";
                                  `String "reason";
                                ] );
                            ("additionalProperties", `Bool false);
                          ] );
                    ] );
                ("required", `List [ `String "kind"; `String "data" ]);
                ("additionalProperties", `Bool false);
              ];
            `Assoc
              [
                ("type", `String "object");
                ("description", `String "The job completed.");
                ( "properties",
                  `Assoc
                    [
                      ( "kind",
                        `Assoc
                          [
                            ("type", `String "string");
                            ("enum", `List [ `String "complete" ]);
                          ] );
                      ( "data",
                        `Assoc
                          [
                            ( "$ref",
                              `String
                                "https://xynolog.org/protocol/JobCompleteCommand.json"
                            );
                            ("x-xynolog-typeParameter", `String "C");
                            ( "description",
                              `String
                                "The completion, a C: the delegating verb's \
                                 own branch of JobCompleteCommand." );
                          ] );
                    ] );
                ("required", `List [ `String "kind"; `String "data" ]);
                ("additionalProperties", `Bool false);
              ];
          ] );
      ("discriminator", `Assoc [ ("propertyName", `String "kind") ]);
    ]
