(* Generated from protocol/conformance/sdk/wire, protocol/conformance/sdk/live, protocol/conformance/worker/cases; do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

let cases : (string * Yojson.Safe.t) list =
  [
    ( "conformance/sdk/wire/attach-gate.json",
      `Assoc
        [
          ( "about",
            `String
              "a request is not sent before the stream that carries its reply \
               is open: it waits for the stream, inside its own deadline" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Requests; \
               contract/TRANSPORT-HTTP.md \194\167 Connection lifecycle; \
               specs/src/client/timing.json busRequestTimeoutMs" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "response",
                            `Assoc
                              [
                                ( "resource",
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "r");
                                      ("name", `String "r");
                                      ("representations", `List []);
                                    ] );
                                ("lastSequence", `Int 1);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "browse:resource-requested" ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "hold");
                    ("with", `Assoc [ ("wire", `String "POST /bus/subscribe") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("at", `String "arrival");
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                    ("as", `String "stream");
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked");
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc [ ("backend", `String "release") ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ("follows", `String "stream");
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("$var", `String "response") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "asked");
                    ( "returns",
                      `Assoc
                        [
                          ("response", `Assoc [ ("$var", `String "response") ]);
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/chunked-stream.json",
      `Assoc
        [
          ( "about",
            `String
              "a stream arriving a byte at a time, its lines, its blank lines \
               and its characters split across reads, delivers every frame \
               whole" );
          ( "source",
            `String
              "contract/TRANSPORT-HTTP.md \194\167 Wire framing and client \
               parser obligations" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "response",
                            `Assoc
                              [
                                ( "resource",
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "r");
                                      ( "name",
                                        `String
                                          "na\195\175ve \226\128\148 \
                                           \230\151\165\230\156\172\232\170\158 \
                                           \240\159\152\128" );
                                      ("representations", `List []);
                                    ] );
                                ("lastSequence", `Int 1);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "rechunk");
                    ("with", `Assoc [ ("bytes", `Int 1) ]);
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "browse:resource-requested" ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "beckon:focus";
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("at", `String "live");
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "beckon:focus";
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "listen");
                    ("with", `Assoc [ ("channel", `String "beckon:focus") ]);
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "beckon:focus");
                    ( "is",
                      `Assoc
                        [
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                                ( "_userId",
                                  `Assoc [ ("$var", `String "participant") ] );
                                ( "_roles",
                                  `Assoc
                                    [ ("$var", `String "participantRoles") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("$var", `String "response") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "asked");
                    ( "returns",
                      `Assoc
                        [
                          ("response", `Assoc [ ("$var", `String "response") ]);
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/content-read.json",
      `Assoc
        [
          ( "about",
            `String
              "a resource's bytes are read unchanged with their media type, \
               whole or as a stream; its description is what the gateway \
               answers; its annotations are what the gateway answers; its \
               anchored text is what the gateway answers, the text or that \
               there is none yet; a resource that is not there fails as \
               not-found; and a read of anchored text the gateway refuses \
               fails as a refused read of a description does" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Content and the \
               gateway's own operations; \
               specs/src/paths/get-resource-representation.json, \
               get-resource-json-ld.json, get-resource-annotations.json, \
               get-resource-anchored-text.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "graph",
                            `Assoc
                              [
                                ( "resource",
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "described");
                                      ("name", `String "Described");
                                      ("representations", `List []);
                                    ] );
                                ("annotations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "annotations",
                            `Assoc
                              [
                                ( "annotations",
                                  `List
                                    [
                                      `Assoc
                                        [
                                          ( "@context",
                                            `String
                                              "http://www.w3.org/ns/anno.jsonld"
                                          );
                                          ("type", `String "Annotation");
                                          ( "id",
                                            `Assoc [ ("$var", `String "a1") ] );
                                          ("motivation", `String "highlighting");
                                          ( "target",
                                            `Assoc
                                              [
                                                ( "source",
                                                  `Assoc
                                                    [ ("$var", `String "r1") ]
                                                );
                                              ] );
                                          ( "created",
                                            `String "2026-01-01T00:00:00.000Z"
                                          );
                                        ];
                                    ] );
                                ("total", `Int 1);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "anchored",
                            `Assoc
                              [
                                ("kind", `String "extracted");
                                ("method", `String "ocr");
                                ("pdfClass", `String "C");
                                ( "ocrConfidence",
                                  `Assoc
                                    [
                                      ("mean", `Float 91.5);
                                      ("lowConfidenceWords", `Int 1);
                                      ("totalWords", `Int 6);
                                    ] );
                                ("unreadPages", `List [ `Int 2 ]);
                                ( "text",
                                  `String
                                    "Ada Lovelace wrote the first program." );
                                ( "items",
                                  `List
                                    [
                                      `Assoc
                                        [
                                          ("start", `Int 0);
                                          ("end", `Int 19);
                                          ("page", `Int 1);
                                          ("x", `Int 72);
                                          ("y", `Int 700);
                                          ("width", `Int 190);
                                          ("height", `Int 12);
                                        ];
                                      `Assoc
                                        [
                                          ("start", `Int 19);
                                          ("end", `Int 37);
                                          ("page", `Int 1);
                                          ("x", `Int 72);
                                          ("y", `Int 680);
                                          ("width", `Int 180);
                                          ("height", `Int 12);
                                        ];
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "content");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("mediaType", `String "image/png");
                          ( "bytes",
                            `String
                              "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w=="
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "description");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("graph", `Assoc [ ("$var", `String "graph") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "annotations");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ( "annotations",
                            `Assoc [ ("$var", `String "annotations") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "anchored-text");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("answer", `Assoc [ ("$var", `String "anchored") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "anchored-text");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r3") ]);
                          ("answer", `Assoc [ ("kind", `String "not-yet") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "get");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                    ( "returns",
                      `Assoc
                        [
                          ("contentType", `String "image/png");
                          ( "bytes",
                            `String
                              "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w=="
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r1") ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "get-stream");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                    ( "returns",
                      `Assoc
                        [
                          ("contentType", `String "image/png");
                          ( "bytes",
                            `String
                              "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w=="
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}");
                    ("status", `Int 200);
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r1") ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "graph");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                    ("returns", `Assoc [ ("$var", `String "graph") ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}/jsonld");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("answer", `Assoc [ ("$var", `String "graph") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "annotations");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                    ("returns", `Assoc [ ("$var", `String "annotations") ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}/annotations");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("answer", `Assoc [ ("$var", `String "annotations") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "anchored-text");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                    ("returns", `Assoc [ ("$var", `String "anchored") ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}/anchored-text");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("answer", `Assoc [ ("$var", `String "anchored") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "anchored-text");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r3") ]) ]
                    );
                    ("returns", `Assoc [ ("kind", `String "not-yet") ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}/anchored-text");
                    ("status", `Int 200);
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r3") ]) ] );
                    ("answer", `Assoc [ ("kind", `String "not-yet") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "get");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r2") ]) ]
                    );
                    ( "fails",
                      `Assoc
                        [ ("code", `String "not-found"); ("status", `Int 404) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}");
                    ("status", `Int 404);
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r2") ]) ] );
                  ];
                `Assoc
                  [
                    ( "error",
                      `Assoc
                        [ ("code", `String "not-found"); ("status", `Int 404) ]
                    );
                  ];
                `Assoc
                  [
                    ("driver", `String "graph");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r2") ]) ]
                    );
                    ( "fails",
                      `Assoc
                        [ ("code", `String "not-found"); ("status", `Int 404) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}/jsonld");
                    ("status", `Int 404);
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r2") ]) ] );
                  ];
                `Assoc
                  [
                    ( "error",
                      `Assoc
                        [ ("code", `String "not-found"); ("status", `Int 404) ]
                    );
                  ];
                `Assoc
                  [
                    ("driver", `String "annotations");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r2") ]) ]
                    );
                    ( "fails",
                      `Assoc
                        [ ("code", `String "not-found"); ("status", `Int 404) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}/annotations");
                    ("status", `Int 404);
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r2") ]) ] );
                  ];
                `Assoc
                  [
                    ( "error",
                      `Assoc
                        [ ("code", `String "not-found"); ("status", `Int 404) ]
                    );
                  ];
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "GET /resources/{id}/anchored-text");
                          ("status", `Int 404);
                          ( "body",
                            `Assoc [ ("error", `String "Resource not found") ]
                          );
                          ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "anchored-text");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r2") ]) ]
                    );
                    ( "fails",
                      `Assoc
                        [ ("code", `String "not-found"); ("status", `Int 404) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}/anchored-text");
                    ("status", `Int 404);
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r2") ]) ] );
                  ];
                `Assoc
                  [
                    ( "error",
                      `Assoc
                        [ ("code", `String "not-found"); ("status", `Int 404) ]
                    );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/content-upload.json",
      `Assoc
        [
          ( "about",
            `String
              "an upload carries its bytes unchanged with each field under its \
               own name, and resolves with the id the gateway answers" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Content and the \
               gateway's own operations; specs/src/paths/upload-resource.json"
          );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "put");
                    ( "with",
                      `Assoc
                        [
                          ("name", `String "Every byte");
                          ("format", `String "image/png");
                          ("storageUri", `String "file://uploads/every-byte.png");
                          ( "bytes",
                            `String
                              "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w=="
                          );
                          ("language", `String "en");
                          ( "entityTypes",
                            `List [ `String "Person"; `String "Place" ] );
                          ("sourceResourceId", `String "res-source");
                          ("sourceAnnotationId", `String "ann-source");
                          ("generationPrompt", `String "a prompt");
                          ("jobId", `String "job-1");
                          ("isDraft", `Bool true);
                        ] );
                    ( "returns",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("status", `Int 202);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "answer",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "uploaded");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "uploaded") ]);
                          ( "bytes",
                            `String
                              "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w=="
                          );
                          ( "fields",
                            `Assoc
                              [
                                ("name", `String "Every byte");
                                ("format", `String "image/png");
                                ( "storageUri",
                                  `String "file://uploads/every-byte.png" );
                                ("language", `String "en");
                                ("entityTypes", `String "[\"Person\",\"Place\"]");
                                ("sourceResourceId", `String "res-source");
                                ("sourceAnnotationId", `String "ann-source");
                                ("generationPrompt", `String "a prompt");
                                ("jobId", `String "job-1");
                                ("isDraft", `String "true");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "get");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                    ( "returns",
                      `Assoc
                        [
                          ("contentType", `String "image/png");
                          ( "bytes",
                            `String
                              "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w=="
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}");
                    ("status", `Int 200);
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "uploaded") ]) ]
                    );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/dedup-window.json",
      `Assoc
        [
          ( "about",
            `String
              "a client remembers the ids of the last seenEventIdsCount events \
               it delivered: a new stream that replays that many events the \
               old one already carried delivers none of them a second time" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 The three classes; \
               contract/TRANSPORT-HTTP.md \194\167 Delivering a frame once; \
               specs/src/client/timing.json seenEventIdsCount" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "recordedAnnotation",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `Assoc [ ("$var", `String "a1") ]);
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:sparkle" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:sparkle" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "listen");
                    ("with", `Assoc [ ("channel", `String "mark:added") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "subscribe-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:sparkle" ]);
                          ( "scoped",
                            `List
                              [
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r1") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                              ] );
                          ("pendingReplies", `List []);
                        ] );
                    ("at", `String "live");
                  ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:added");
                          ("sequence", `Int 1);
                          ("live", `Bool true);
                          ( "payload",
                            `Assoc
                              [
                                ( "annotation",
                                  `Assoc
                                    [ ("$var", `String "recordedAnnotation") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "mark:added");
                    ( "is",
                      `Assoc
                        [
                          ("payload", `Assoc [ ("$var", `String "_") ]);
                          ("scope", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "hold");
                    ("with", `Assoc [ ("wire", `String "POST /bus/subscribe") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "subscribe-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r2") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("at", `String "arrival");
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:sparkle" ]);
                          ( "scoped",
                            `List
                              [
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r1") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                    ( "lastEventId",
                                      `Assoc
                                        [
                                          ( "$join",
                                            `List
                                              [
                                                `String "p-";
                                                `Assoc
                                                  [ ("$var", `String "r1") ];
                                                `String "-1";
                                              ] );
                                        ] );
                                  ];
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r2") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                              ] );
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:added");
                          ("sequence", `Int 2);
                          ("live", `Bool true);
                          ("count", `Int 512);
                          ( "payload",
                            `Assoc
                              [
                                ( "annotation",
                                  `Assoc
                                    [ ("$var", `String "recordedAnnotation") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc [ ("frames", `String "mark:added"); ("count", `Int 512) ];
                `Assoc [ ("backend", `String "release") ];
                `Assoc
                  [
                    ( "scopes",
                      `List
                        [
                          `Assoc [ ("$var", `String "r1") ];
                          `Assoc [ ("$var", `String "r2") ];
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:added");
                          ("sequence", `Int 514);
                          ("live", `Bool true);
                          ( "payload",
                            `Assoc
                              [
                                ( "annotation",
                                  `Assoc
                                    [ ("$var", `String "recordedAnnotation") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "mark:added");
                    ( "is",
                      `Assoc
                        [
                          ("payload", `Assoc [ ("$var", `String "_") ]);
                          ("scope", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                  ];
                `Assoc [ ("stays", `String "open") ];
              ] );
        ] );
    ( "conformance/sdk/wire/emit-answer-lost.json",
      `Assoc
        [
          ( "about",
            `String
              "a request's emit the gateway accepted, whose answer never \
               reached the client, is sent again inside emitRetry with the key \
               and the envelope it was first sent with; the gateway answers \
               the repeat as it answered the first, and the request resolves \
               with the response of its reply" );
          ( "source",
            `String
              "contract/TRANSPORT-HTTP.md \194\167 Emitting; \
               specs/src/paths/emit-on-bus.json; specs/src/client/timing.json \
               emitRetry" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "response",
                            `Assoc
                              [
                                ( "resource",
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "r");
                                      ("name", `String "r");
                                      ("representations", `List []);
                                    ] );
                                ("lastSequence", `Int 1);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "browse:resource-requested" ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ( "emitRetry",
                                  `Assoc
                                    [
                                      ("attempts", `Int 2);
                                      ("initialDelayMs", `Int 10);
                                      ("maxDelayMs", `Int 10);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "answer-lost");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /bus/emit"); ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "headers",
                      `Assoc
                        [
                          ( "Idempotency-Key",
                            `Assoc [ ("$fresh", `String "key") ] );
                        ] );
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                    ("answer", `Assoc [ ("$var", `String "accepted") ]);
                    ("as", `String "lost");
                  ];
                `Assoc [ ("closed", `String "lost") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "headers",
                      `Assoc
                        [
                          ("Idempotency-Key", `Assoc [ ("$var", `String "key") ]);
                        ] );
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                    ("answer", `Assoc [ ("$var", `String "accepted") ]);
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("$var", `String "response") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "asked");
                    ( "returns",
                      `Assoc
                        [
                          ("response", `Assoc [ ("$var", `String "response") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/emit-budget-renewed.json",
      `Assoc
        [
          ( "about",
            `String
              "an emit sent again with a renewed credential has an emitRetry \
               budget of its own: the attempts made before the renewal are not \
               counted against it, so an emit refused 503 on every attempt but \
               the one refused 401 is sent as many times as two budgets allow, \
               and fails as unavailable once the second is spent" );
          ( "source",
            `String
              "contract/TRANSPORT-HTTP.md \194\167 Emitting; \
               contract/TRANSPORT-CONTRACT.md \194\167 Emits; \
               specs/src/client/timing.json emitRetry" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ( "emitRetry",
                                  `Assoc
                                    [
                                      ("attempts", `Int 4);
                                      ("initialDelayMs", `Int 10);
                                      ("maxDelayMs", `Int 10);
                                    ] );
                              ] );
                          ( "renewals",
                            `List
                              [
                                `Assoc [ ("$var", `String "token2") ];
                                `String "never-asked";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /bus/emit");
                          ("status", `Int 503);
                          ( "body",
                            `Assoc
                              [
                                ( "error",
                                  `String
                                    "The signal plane's broker is not connected"
                                );
                              ] );
                          ("times", `Int 3);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /bus/emit");
                          ("status", `Int 401);
                          ( "headers",
                            `Assoc
                              [
                                ( "WWW-Authenticate",
                                  `String
                                    "Bearer error=\"invalid_token\", \
                                     resource_metadata=\"http://gateway.test/.well-known/oauth-protected-resource\""
                                );
                              ] );
                          ("body", `Assoc [ ("error", `String "Invalid token") ]);
                          ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /bus/emit");
                          ("status", `Int 503);
                          ( "body",
                            `Assoc
                              [
                                ( "error",
                                  `String
                                    "The signal plane's broker is not connected"
                                );
                              ] );
                          ("times", `Int 4);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                        ] );
                    ("as", `String "emitted");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 503);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 503);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 503);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 401);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 503);
                    ("token", `Assoc [ ("$var", `String "token2") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 503);
                    ("token", `Assoc [ ("$var", `String "token2") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 503);
                    ("token", `Assoc [ ("$var", `String "token2") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 503);
                    ("token", `Assoc [ ("$var", `String "token2") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "emitted");
                    ( "fails",
                      `Assoc
                        [
                          ("code", `String "unavailable"); ("status", `Int 503);
                        ] );
                  ];
                `Assoc
                  [
                    ( "error",
                      `Assoc
                        [
                          ("code", `String "unavailable"); ("status", `Int 503);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/emit-budget-spent.json",
      `Assoc
        [
          ( "about",
            `String
              "an emit refused by a limit on every attempt its budget allows \
               fails as rate-limited, each attempt having waited the last \
               refusal's Retry-After" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Emits; \
               contract/TRANSPORT-HTTP.md \194\167 Emitting; \
               specs/src/client/timing.json emitRetry" );
          ("planes", `List [ `String "in-process" ]);
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /bus/emit");
                          ("status", `Int 429);
                          ("retryAfter", `Int 1);
                          ( "body",
                            `Assoc
                              [
                                ( "error",
                                  `String
                                    "The principal's emits have used its bucket"
                                );
                                ("code", `String "emit-rate");
                              ] );
                          ("times", `Int 4);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                        ] );
                    ("as", `String "emitted");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 429);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                    ("as", `String "first");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 429);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                    ("waited", `String "first");
                    ("as", `String "second");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 429);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                    ("waited", `String "second");
                    ("as", `String "third");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 429);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                    ("waited", `String "third");
                  ];
                `Assoc
                  [
                    ("settles", `String "emitted");
                    ( "fails",
                      `Assoc
                        [
                          ("code", `String "rate-limited"); ("status", `Int 429);
                        ] );
                  ];
                `Assoc
                  [
                    ( "error",
                      `Assoc
                        [
                          ("code", `String "rate-limited"); ("status", `Int 429);
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/emit-counted.json",
      `Assoc
        [
          ( "about",
            `String
              "an emit carries its channel, payload and scope beside the \
               client's id, and resolves with the count of subscribers the \
               gateway reports" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Emits; \
               contract/TRANSPORT-HTTP.md \194\167 Emitting; BusEmitRequest, \
               BusEmitAccepted" );
          ("planes", `List [ `String "in-process" ]);
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ("scope", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:sparkle" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:sparkle" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("scope", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("returns", `Assoc [ ("subscribers", `Int 1) ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("scope", `Assoc [ ("$var", `String "r1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                    ("answer", `Assoc [ ("subscribers", `Int 1) ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-2");
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                              ] );
                          ("scope", `Assoc [ ("$var", `String "r2") ]);
                        ] );
                    ("returns", `Assoc [ ("subscribers", `Int 0) ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-2");
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                              ] );
                          ("scope", `Assoc [ ("$var", `String "r2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                    ("answer", `Assoc [ ("subscribers", `Int 0) ]);
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/emit-credential-limit-renewed.json",
      `Assoc
        [
          ( "about",
            `String
              "an emit refused 429 refusal-rate is a refused credential, not a \
               limit: it is sent again at once with the renewed token, not \
               after Retry-After with the refused one, and settles with \
               nothing reported" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 A refused credential; \
               specs/src/components/schemas/LimitRefusal.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                          ( "renewals",
                            `List
                              [
                                `Assoc [ ("$var", `String "token2") ];
                                `String "never-asked";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /bus/emit");
                          ("status", `Int 429);
                          ("retryAfter", `Int 1);
                          ( "body",
                            `Assoc
                              [
                                ( "error",
                                  `String
                                    "The requests this holder has had refused \
                                     have used their allowance" );
                                ("code", `String "refusal-rate");
                              ] );
                          ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                        ] );
                    ("as", `String "emitted");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 429);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ("token", `Assoc [ ("$var", `String "token2") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc [ ("settles", `String "emitted") ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/emit-credential-refused-twice.json",
      `Assoc
        [
          ( "about",
            `String
              "an emit whose renewed token is refused too fails as \
               unauthorized with the status it was answered, never as \
               rate-limited, is reported on the error stream, and is not sent \
               a third time" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 A refused credential; \
               specs/src/components/schemas/LimitRefusal.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                          ( "renewals",
                            `List
                              [
                                `Assoc [ ("$var", `String "token2") ];
                                `String "never-asked";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /bus/emit");
                          ("status", `Int 429);
                          ("retryAfter", `Int 1);
                          ( "body",
                            `Assoc
                              [
                                ( "error",
                                  `String
                                    "The requests this holder has had refused \
                                     have used their allowance" );
                                ("code", `String "refusal-rate");
                              ] );
                          ("times", `Int 2);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                        ] );
                    ( "fails",
                      `Assoc
                        [
                          ("code", `String "unauthorized"); ("status", `Int 429);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 429);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 429);
                    ("token", `Assoc [ ("$var", `String "token2") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ( "error",
                      `Assoc
                        [
                          ("code", `String "unauthorized"); ("status", `Int 429);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/emit-credential-renewed.json",
      `Assoc
        [
          ( "about",
            `String
              "an emit refused 401 asks the client's refresher once, is sent \
               again at once with the token it gives and the key it was first \
               sent with, and settles as if it had never been refused: nothing \
               is reported" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 A refused credential; \
               specs/src/components/schemas/LimitRefusal.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                          ( "renewals",
                            `List
                              [
                                `Assoc [ ("$var", `String "token2") ];
                                `String "never-asked";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /bus/emit");
                          ("status", `Int 401);
                          ( "headers",
                            `Assoc
                              [
                                ( "WWW-Authenticate",
                                  `String
                                    "Bearer error=\"invalid_token\", \
                                     resource_metadata=\"http://gateway.test/.well-known/oauth-protected-resource\""
                                );
                              ] );
                          ("body", `Assoc [ ("error", `String "Invalid token") ]);
                          ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                        ] );
                    ("as", `String "emitted");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 401);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "headers",
                      `Assoc
                        [
                          ( "Idempotency-Key",
                            `Assoc [ ("$fresh", `String "key") ] );
                        ] );
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ("token", `Assoc [ ("$var", `String "token2") ]);
                    ( "headers",
                      `Assoc
                        [
                          ("Idempotency-Key", `Assoc [ ("$var", `String "key") ]);
                        ] );
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc [ ("settles", `String "emitted") ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/emit-keyed.json",
      `Assoc
        [
          ( "about",
            `String
              "every emit carries an Idempotency-Key: one of its own, never \
               another emit's, and the same on each attempt made again inside \
               emitRetry" );
          ( "source",
            `String
              "contract/TRANSPORT-HTTP.md \194\167 Emitting; \
               specs/src/paths/emit-on-bus.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /bus/emit");
                          ("status", `Int 503);
                          ( "body",
                            `Assoc
                              [
                                ( "error",
                                  `String
                                    "The signal plane's broker is not connected"
                                );
                              ] );
                          ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                        ] );
                    ("as", `String "first");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 503);
                    ( "headers",
                      `Assoc
                        [
                          ( "Idempotency-Key",
                            `Assoc [ ("$fresh", `String "firstKey") ] );
                        ] );
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "headers",
                      `Assoc
                        [
                          ( "Idempotency-Key",
                            `Assoc [ ("$var", `String "firstKey") ] );
                        ] );
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc [ ("settles", `String "first") ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-2") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "headers",
                      `Assoc
                        [
                          ( "Idempotency-Key",
                            `Assoc [ ("$fresh", `String "secondKey") ] );
                        ] );
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/emit-rate-limited.json",
      `Assoc
        [
          ( "about",
            `String
              "an emit refused by a limit is sent again, no sooner than the \
               refusal's Retry-After, and then resolves as if it had never \
               been refused" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Emits; \
               contract/TRANSPORT-HTTP.md \194\167 Limits; \
               specs/src/client/timing.json emitRetry" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /bus/emit");
                          ("status", `Int 429);
                          ("retryAfter", `Int 1);
                          ( "body",
                            `Assoc
                              [
                                ( "error",
                                  `String
                                    "The principal's emits have used its bucket"
                                );
                                ("code", `String "emit-rate");
                              ] );
                          ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                        ] );
                    ("as", `String "emitted");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 429);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                    ("as", `String "refused");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                    ("waited", `String "refused");
                  ];
                `Assoc [ ("settles", `String "emitted") ];
              ] );
        ] );
    ( "conformance/sdk/wire/emit-refused.json",
      `Assoc
        [
          ( "about",
            `String
              "an emit the gateway refuses outright fails with that refusal's \
               code, is reported on the error stream, and is not sent again" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Emits; \
               contract/TRANSPORT-HTTP.md \194\167 Emitting; \
               specs/src/retry/rules.json; specs/src/errors/codes.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "browse:resource-requested" ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ( "correlationId",
                            `Assoc
                              [
                                ( "$join",
                                  `List
                                    [
                                      `String "claim-";
                                      `Assoc [ ("$var", `String "r1") ];
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ( "correlationId",
                            `Assoc
                              [
                                ( "$join",
                                  `List
                                    [
                                      `String "claim-";
                                      `Assoc [ ("$var", `String "r1") ];
                                    ] );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ( "correlationId",
                            `Assoc
                              [
                                ( "$join",
                                  `List
                                    [
                                      `String "claim-";
                                      `Assoc [ ("$var", `String "r1") ];
                                    ] );
                              ] );
                        ] );
                    ( "fails",
                      `Assoc
                        [ ("code", `String "conflict"); ("status", `Int 409) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 409);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ( "correlationId",
                            `Assoc
                              [
                                ( "$join",
                                  `List
                                    [
                                      `String "claim-";
                                      `Assoc [ ("$var", `String "r1") ];
                                    ] );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ( "error",
                      `Assoc
                        [ ("code", `String "conflict"); ("status", `Int 409) ]
                    );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/emit-uncounted.json",
      `Assoc
        [
          ( "about",
            `String
              "an emit the gateway could not count resolves with no count: an \
               absence stays an absence, never a zero" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Emits; BusEmitAccepted"
          );
          ("planes", `List [ `String "nats" ]);
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "beckon:focus" ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:sparkle" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:sparkle" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                        ] );
                    ("returns", `Assoc []);
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                    ("answer", `Assoc []);
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/failure-codes.json",
      `Assoc
        [
          ( "about",
            `String
              "a request answered on its failure channel fails with the client \
               code the failure's own code becomes; a failure stating no code, \
               or one the client does not know, is rejected; a failure that is \
               not its channel's, one with no words, is refused as `error`" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Requests; \
               specs/src/errors/codes.json busRequest; CommandError" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "browse:resource-requested" ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked1");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-failed");
                          ("correlationId", `Assoc [ ("$var", `String "cid1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "no such resource");
                                ("code", `String "not-found");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "asked1");
                    ("fails", `Assoc [ ("code", `String "bus.not-found") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked2");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-failed");
                          ("correlationId", `Assoc [ ("$var", `String "cid2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "nobody answers that");
                                ("code", `String "peer-unavailable");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "asked2");
                    ( "fails",
                      `Assoc [ ("code", `String "bus.peer-unavailable") ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked3");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid3") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-failed");
                          ("correlationId", `Assoc [ ("$var", `String "cid3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "not yours to ask");
                                ("code", `String "unauthorized");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "asked3");
                    ("fails", `Assoc [ ("code", `String "bus.unauthorized") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked4");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid4") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-failed");
                          ("correlationId", `Assoc [ ("$var", `String "cid4") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "nothing is pending");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "asked4");
                    ("fails", `Assoc [ ("code", `String "bus.none-pending") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked5");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid5") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-failed");
                          ("correlationId", `Assoc [ ("$var", `String "cid5") ]);
                          ( "payload",
                            `Assoc [ ("message", `String "it went wrong") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "asked5");
                    ("fails", `Assoc [ ("code", `String "bus.rejected") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked6");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid6") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-failed");
                          ("correlationId", `Assoc [ ("$var", `String "cid6") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "a code from the future");
                                ("code", `String "not-invented-yet");
                              ] );
                        ] );
                    ( "turnedAway",
                      `Assoc [ ("readWithout", `List [ `String "code" ]) ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "asked6");
                    ("fails", `Assoc [ ("code", `String "bus.rejected") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked7");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid7") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-failed");
                          ("correlationId", `Assoc [ ("$var", `String "cid7") ]);
                          ("payload", `Assoc [ ("code", `String "not-found") ]);
                        ] );
                    ("turnedAway", `String "refused");
                  ];
                `Assoc
                  [
                    ("settles", `String "asked7");
                    ("fails", `Assoc [ ("code", `String "error") ]);
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/frame-trace-dropped.json",
      `Assoc
        [
          ( "about",
            `String
              "a client whose tracer's sampler drops every span delivers a \
               frame sent in no trace in none, never in the ids of the span it \
               dropped, and a frame sent in a trace in that trace" );
          ( "source",
            `String
              "contract/EVENT-BUS.md \194\167 Trace context on a relayed \
               frame; specs/src/client/types/Delivered.json" );
          ("planes", `List [ `String "in-process" ]);
          ("telemetry", `String "dropped");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("at", `String "live");
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "listen");
                    ("with", `Assoc [ ("channel", `String "beckon:focus") ]);
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "beckon:focus");
                    ( "is",
                      `Assoc
                        [
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                                ( "_userId",
                                  `Assoc [ ("$var", `String "participant") ] );
                                ( "_roles",
                                  `Assoc
                                    [ ("$var", `String "participantRoles") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "carry");
                    ( "with",
                      `Assoc
                        [
                          ( "frame",
                            `Assoc
                              [
                                ("channel", `String "beckon:focus");
                                ( "payload",
                                  `Assoc
                                    [
                                      ("annotationId", `String "a-2");
                                      ("resourceId", `String "res-1");
                                      ( "_userId",
                                        `Assoc
                                          [ ("$var", `String "participant") ] );
                                      ( "_roles",
                                        `Assoc
                                          [
                                            ("$var", `String "participantRoles");
                                          ] );
                                      ( "_trace",
                                        `Assoc
                                          [
                                            ( "traceparent",
                                              `String
                                                "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"
                                            );
                                          ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "beckon:focus");
                    ( "is",
                      `Assoc
                        [
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-2");
                                ("resourceId", `String "res-1");
                                ( "_userId",
                                  `Assoc [ ("$var", `String "participant") ] );
                                ( "_roles",
                                  `Assoc
                                    [ ("$var", `String "participantRoles") ] );
                              ] );
                          ("trace", `Assoc [ ("$var", `String "_") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:sparkle");
                          ("payload", `Assoc [ ("annotationId", `String "a-3") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:sparkle");
                          ("payload", `Assoc [ ("annotationId", `String "a-3") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/frame-trace.json",
      `Assoc
        [
          ( "about",
            `String
              "a client with no tracer installed delivers a frame sent in no \
               trace in none, and a frame sent in a trace in that trace, its \
               context as it was sent" );
          ( "source",
            `String
              "contract/EVENT-BUS.md \194\167 Trace context on a relayed \
               frame; specs/src/client/types/Delivered.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("at", `String "live");
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "listen");
                    ("with", `Assoc [ ("channel", `String "beckon:focus") ]);
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "beckon:focus");
                    ( "is",
                      `Assoc
                        [
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                                ( "_userId",
                                  `Assoc [ ("$var", `String "participant") ] );
                                ( "_roles",
                                  `Assoc
                                    [ ("$var", `String "participantRoles") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "carry");
                    ( "with",
                      `Assoc
                        [
                          ( "frame",
                            `Assoc
                              [
                                ("channel", `String "beckon:focus");
                                ( "payload",
                                  `Assoc
                                    [
                                      ("annotationId", `String "a-2");
                                      ("resourceId", `String "res-1");
                                      ( "_userId",
                                        `Assoc
                                          [ ("$var", `String "participant") ] );
                                      ( "_roles",
                                        `Assoc
                                          [
                                            ("$var", `String "participantRoles");
                                          ] );
                                      ( "_trace",
                                        `Assoc
                                          [
                                            ( "traceparent",
                                              `String
                                                "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"
                                            );
                                          ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "beckon:focus");
                    ( "is",
                      `Assoc
                        [
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-2");
                                ("resourceId", `String "res-1");
                                ( "_userId",
                                  `Assoc [ ("$var", `String "participant") ] );
                                ( "_roles",
                                  `Assoc
                                    [ ("$var", `String "participantRoles") ] );
                              ] );
                          ( "trace",
                            `Assoc
                              [
                                ( "traceparent",
                                  `String
                                    "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"
                                );
                              ] );
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/gateway-operations.json",
      `Assoc
        [
          ( "about",
            `String
              "each gateway operation is one request to its own path, carrying \
               the client's token, and resolves with what the gateway answered"
          );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Content and the \
               gateway's own operations; specs/src/paths: get-health, \
               get-status, get-current-user, create-media-token, \
               get-protected-resource-metadata" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "content");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("mediaType", `String "image/png");
                          ( "bytes",
                            `String
                              "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w=="
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "health");
                    ("returns", `Assoc [ ("$var", `String "health") ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /api/health");
                    ("status", `Int 200);
                    ("answer", `Assoc [ ("$var", `String "health") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "status");
                    ("returns", `Assoc [ ("$var", `String "status") ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /api/status");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ("answer", `Assoc [ ("$var", `String "status") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "current-user");
                    ("returns", `Assoc [ ("$var", `String "user") ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /api/users/me");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ("answer", `Assoc [ ("$var", `String "user") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "protected-resource-metadata");
                    ("returns", `Assoc [ ("$var", `String "metadata") ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /.well-known/oauth-protected-resource");
                    ("status", `Int 200);
                    ("answer", `Assoc [ ("$var", `String "metadata") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "media-token");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                    ("returns", `Assoc [ ("$var", `String "media") ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /api/tokens/media");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("answer", `Assoc [ ("$var", `String "media") ]);
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/job-cancel-outcomes.json",
      `Assoc
        [
          ( "about",
            `String
              "a cancellation the dispatcher did not act on resolves with \
               `cancelled: false`, as one it acted on resolves with true; one \
               the dispatcher's store failed, answered with its message and no \
               code, is rejected" );
          ( "source",
            `String
              "contract/JOBS.md \194\167 job:cancel-requested; \
               specs/src/errors/codes.json busRequest" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "job:cancel-requested" ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "job:cancel-failed";
                                `String "job:cancel-ok";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-failed";
                                `String "job:cancel-ok";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "job:cancel-requested");
                          ("payload", `Assoc [ ("jobId", `String "job-1") ]);
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "declined");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:cancel-requested");
                          ("payload", `Assoc [ ("jobId", `String "job-1") ]);
                          ("correlationId", `Assoc [ ("$var", `String "cid1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:cancel-ok");
                          ("correlationId", `Assoc [ ("$var", `String "cid1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("cancelled", `Bool false) ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "declined");
                    ( "returns",
                      `Assoc
                        [ ("response", `Assoc [ ("cancelled", `Bool false) ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "job:cancel-requested");
                          ("payload", `Assoc [ ("jobId", `String "job-2") ]);
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "failed");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:cancel-requested");
                          ("payload", `Assoc [ ("jobId", `String "job-2") ]);
                          ("correlationId", `Assoc [ ("$var", `String "cid2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:cancel-failed");
                          ("correlationId", `Assoc [ ("$var", `String "cid2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "message",
                                  `String "the job store is unavailable" );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "failed");
                    ("fails", `Assoc [ ("code", `String "bus.rejected") ]);
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/job-create.json",
      `Assoc
        [
          ( "about",
            `String
              "creating a job resolves with the id the dispatcher gave it, and \
               a job the dispatcher refuses fails with that refusal rather \
               than passing in silence" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Requests; \
               contract/JOBS.md \194\167 job:create; \
               specs/src/bus/registry.json operations" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("jobType", `String "yield");
                                ( "params",
                                  `Assoc
                                    [
                                      ("title", `String "A generated page");
                                      ( "storageUri",
                                        `String "file://generated/a-page.md" );
                                      ( "entityTypes",
                                        `List [ `String "Unicorn" ] );
                                      ( "context",
                                        `Assoc
                                          [
                                            ( "focus",
                                              `Assoc
                                                [
                                                  ("kind", `String "resource");
                                                  ( "resource",
                                                    `Assoc
                                                      [
                                                        ( "@context",
                                                          `String
                                                            "https://schema.org/"
                                                        );
                                                        ( "@id",
                                                          `String "res-one" );
                                                        ("name", `String "one");
                                                        ( "representations",
                                                          `List [] );
                                                      ] );
                                                ] );
                                            ( "graph",
                                              `Assoc
                                                [
                                                  ("nodes", `List []);
                                                  ("edges", `List []);
                                                ] );
                                            ("metadata", `Assoc []);
                                          ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:create" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "job:create-failed";
                                `String "job:created";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:create-failed";
                                `String "job:created";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "job:create");
                          ("payload", `Assoc [ ("$var", `String "job") ]);
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "job1");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:create");
                          ("payload", `Assoc [ ("$var", `String "job") ]);
                          ( "correlationId",
                            `Assoc [ ("$var", `String "jobCid1") ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:created");
                          ( "correlationId",
                            `Assoc [ ("$var", `String "jobCid1") ] );
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("jobId", `String "job-1") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "job1");
                    ( "returns",
                      `Assoc
                        [ ("response", `Assoc [ ("jobId", `String "job-1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "job:create");
                          ("payload", `Assoc [ ("$var", `String "job") ]);
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "job2");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:create");
                          ("payload", `Assoc [ ("$var", `String "job") ]);
                          ( "correlationId",
                            `Assoc [ ("$var", `String "jobCid2") ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:create-failed");
                          ( "correlationId",
                            `Assoc [ ("$var", `String "jobCid2") ] );
                          ( "payload",
                            `Assoc
                              [
                                ( "message",
                                  `String "Entity type not registered: Unicorn"
                                );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "job2");
                    ("fails", `Assoc [ ("code", `String "bus.rejected") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "job:create");
                          ("payload", `Assoc [ ("$var", `String "job") ]);
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "job3");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:create");
                          ("payload", `Assoc [ ("$var", `String "job") ]);
                          ( "correlationId",
                            `Assoc [ ("$var", `String "jobCid3") ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:create-failed");
                          ( "correlationId",
                            `Assoc [ ("$var", `String "jobCid3") ] );
                          ( "payload",
                            `Assoc
                              [
                                ( "message",
                                  `String
                                    "No subscriber for \
                                     frame:entity-types-requested: the service \
                                     that answers it is not connected" );
                                ("code", `String "peer-unavailable");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "job3");
                    ( "fails",
                      `Assoc [ ("code", `String "bus.peer-unavailable") ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/outage.json",
      `Assoc
        [
          ( "about",
            `String
              "a stream that stays down becomes degraded, and opens again by \
               itself when the gateway returns; a dropped stream is a state, \
               never a failure on the error stream" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 State; \
               contract/TRANSPORT-HTTP.md \194\167 Connection lifecycle; \
               specs/src/client/timing.json degradedThresholdMs" );
          ("planes", `List [ `String "in-process" ]);
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc [ ("backend", `String "down") ];
                `Assoc [ ("state", `String "reconnecting") ];
                `Assoc [ ("state", `String "degraded") ];
                `Assoc [ ("backend", `String "up") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
              ] );
        ] );
    ( "conformance/sdk/wire/overlap-dedup.json",
      `Assoc
        [
          ( "about",
            `String
              "while a changed subscription is handed from the old stream to \
               the new, both carry a reply and the client delivers it once" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 The three classes; \
               contract/TRANSPORT-HTTP.md \194\167 Abort discipline, \194\167 \
               Delivering a frame once; specs/src/client/timing.json lingerMs"
          );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "response",
                            `Assoc
                              [
                                ( "resource",
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "r");
                                      ("name", `String "r");
                                      ("representations", `List []);
                                    ] );
                                ("lastSequence", `Int 1);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "browse:resource-requested" ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                    ("as", `String "old");
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "listen");
                    ( "with",
                      `Assoc [ ("channel", `String "browse:resource-result") ]
                    );
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "subscribe-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("at", `String "live");
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "scoped",
                            `List
                              [
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r1") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                              ] );
                          ( "pendingReplies",
                            `List [ `Assoc [ ("$var", `String "cid") ] ] );
                        ] );
                    ("as", `String "new");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("$var", `String "response") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("carried", `String "old");
                    ( "is",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("payload", `Assoc [ ("$var", `String "_") ]);
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("carried", `String "new");
                    ( "is",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("payload", `Assoc [ ("$var", `String "_") ]);
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "asked");
                    ( "returns",
                      `Assoc
                        [
                          ("response", `Assoc [ ("$var", `String "response") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "browse:resource-result");
                    ( "is",
                      `Assoc
                        [
                          ("payload", `Assoc [ ("$var", `String "_") ]);
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "again");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "cid2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("$var", `String "response") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "again");
                    ( "returns",
                      `Assoc
                        [
                          ("response", `Assoc [ ("$var", `String "response") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "browse:resource-result");
                    ( "is",
                      `Assoc
                        [
                          ("payload", `Assoc [ ("$var", `String "_") ]);
                          ("correlationId", `Assoc [ ("$var", `String "cid2") ]);
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/passing-across-drop.json",
      `Assoc
        [
          ( "about",
            `String
              "a frame with neither a position nor a correlationId that is \
               published while the stream is down is lost: the stream that \
               reopens does not carry it, and the client delivers what came \
               before and after" );
          ( "source",
            `String "contract/TRANSPORT-CONTRACT.md \194\167 The three classes"
          );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc [ ("lost", `String "ann-published-while-down") ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:sparkle" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:sparkle" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "listen");
                    ("with", `Assoc [ ("channel", `String "beckon:sparkle") ]);
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:sparkle");
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "a1") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "beckon:sparkle");
                    ( "is",
                      `Assoc
                        [
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "a1") ] );
                                ( "_userId",
                                  `Assoc [ ("$var", `String "participant") ] );
                                ( "_roles",
                                  `Assoc
                                    [ ("$var", `String "participantRoles") ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("backend", `String "down") ];
                `Assoc [ ("state", `String "reconnecting") ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:sparkle");
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "lost") ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("backend", `String "up") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:sparkle" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                    ("at", `String "live");
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:sparkle");
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "a2") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "beckon:sparkle");
                    ( "is",
                      `Assoc
                        [
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "a2") ] );
                                ( "_userId",
                                  `Assoc [ ("$var", `String "participant") ] );
                                ( "_roles",
                                  `Assoc
                                    [ ("$var", `String "participantRoles") ] );
                              ] );
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/passing-across-handoff.json",
      `Assoc
        [
          ( "about",
            `String
              "a frame with neither a position nor a correlationId that is \
               published while a changed subscription is handed from the old \
               stream to the new is carried by both under the one id it was \
               published with, and the client delivers it once. The connection \
               stays open throughout" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 The three classes; \
               contract/TRANSPORT-HTTP.md \194\167 Delivering a frame once; \
               specs/src/client/timing.json lingerMs" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:sparkle" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 5000);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:sparkle" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                    ("as", `String "old");
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "listen");
                    ("with", `Assoc [ ("channel", `String "beckon:sparkle") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "subscribe-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:sparkle" ]);
                          ( "scoped",
                            `List
                              [
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r1") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                              ] );
                          ("pendingReplies", `List []);
                        ] );
                    ("at", `String "live");
                    ("as", `String "new");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:sparkle");
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "a1") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("carried", `String "old");
                    ( "is",
                      `Assoc
                        [
                          ("channel", `String "beckon:sparkle");
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "a1") ] );
                                ( "_userId",
                                  `Assoc [ ("$var", `String "participant") ] );
                                ( "_roles",
                                  `Assoc
                                    [ ("$var", `String "participantRoles") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("carried", `String "new");
                    ( "is",
                      `Assoc
                        [
                          ("channel", `String "beckon:sparkle");
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "a1") ] );
                                ( "_userId",
                                  `Assoc [ ("$var", `String "participant") ] );
                                ( "_roles",
                                  `Assoc
                                    [ ("$var", `String "participantRoles") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "beckon:sparkle");
                    ( "is",
                      `Assoc
                        [
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "a1") ] );
                                ( "_userId",
                                  `Assoc [ ("$var", `String "participant") ] );
                                ( "_roles",
                                  `Assoc
                                    [ ("$var", `String "participantRoles") ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("stays", `String "open") ];
              ] );
        ] );
    ( "conformance/sdk/wire/pending-replies.json",
      `Assoc
        [
          ( "about",
            `String
              "a client that loses its stream while it awaits a reply names \
               that reply when it reopens, so the gateway redelivers it; once \
               the reply has settled it is named no more" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 The three classes; \
               contract/TRANSPORT-HTTP.md \194\167 Correlated-reply retention, \
               \194\167 Reconnect discipline" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "response",
                            `Assoc
                              [
                                ( "resource",
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "r");
                                      ("name", `String "r");
                                      ("representations", `List []);
                                    ] );
                                ("lastSequence", `Int 1);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "browse:resource-requested" ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc [ ("backend", `String "down") ];
                `Assoc [ ("state", `String "reconnecting") ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("$var", `String "response") ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("backend", `String "up") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ( "pendingReplies",
                            `List [ `Assoc [ ("$var", `String "cid") ] ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "asked");
                    ( "returns",
                      `Assoc
                        [
                          ("response", `Assoc [ ("$var", `String "response") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "subscribe-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "scoped",
                            `List
                              [
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r1") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                              ] );
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
              ] );
        ] );
    ( "conformance/sdk/wire/read-unanswered.json",
      `Assoc
        [
          ( "about",
            `String
              "a read whose connection closed with no answer is sent once \
               more, and resolves with what the gateway answers it; nothing is \
               reported" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Failures; \
               specs/src/client/timing.json requestRetryPauseMs" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "content");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("mediaType", `String "text/plain");
                          ("bytes", `String "c2VudCB0d2ljZSwgcmVhZCBvbmNl");
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "unanswered");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "GET /resources/{id}");
                          ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "get");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                    ( "returns",
                      `Assoc
                        [
                          ("contentType", `String "text/plain");
                          ("bytes", `String "c2VudCB0d2ljZSwgcmVhZCBvbmNl");
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}");
                    ("at", `String "arrival");
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r1") ]) ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}");
                    ("status", `Int 200);
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r1") ]) ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/request-abandoned-waiting.json",
      `Assoc
        [
          ( "about",
            `String
              "a request abandoned while it waits for its stream to open is \
               never sent" );
          ("source", `String "contract/TRANSPORT-CONTRACT.md \194\167 Requests");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "browse:resource-requested" ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "hold");
                    ("with", `Assoc [ ("wire", `String "POST /bus/subscribe") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("at", `String "arrival");
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked");
                  ];
                `Assoc [ ("abandon", `String "asked") ];
                `Assoc
                  [ ("settles", `String "asked"); ("abandoned", `Bool true) ];
                `Assoc [ ("backend", `String "release") ];
                `Assoc [ ("state", `String "open") ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/request-abandoned.json",
      `Assoc
        [
          ( "about",
            `String
              "a request its caller abandons reports nothing more: what it \
               sent stays sent, the client stops asking the gateway for its \
               reply, and a reply that comes anyway settles nothing" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Requests; \
               specs/src/client/timing.json busRequestTimeoutMs" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "response",
                            `Assoc
                              [
                                ( "resource",
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "r");
                                      ("name", `String "r");
                                      ("representations", `List []);
                                    ] );
                                ("lastSequence", `Int 1);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "browse:resource-requested" ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc [ ("abandon", `String "asked") ];
                `Assoc
                  [ ("settles", `String "asked"); ("abandoned", `Bool true) ];
                `Assoc [ ("backend", `String "cut") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("at", `String "live");
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                    ("as", `String "reopened");
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("$var", `String "response") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("carried", `String "reopened");
                    ( "is",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("payload", `Assoc [ ("$var", `String "_") ]);
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/request-closed.json",
      `Assoc
        [
          ( "about",
            `String
              "a request made of a client that has been closed fails as \
               closed, and nothing is sent" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Requests; \
               specs/src/errors/codes.json bus.closed" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc [ ("driver", `String "close") ];
                `Assoc [ ("state", `String "closed") ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 2000);
                        ] );
                    ("fails", `Assoc [ ("code", `String "bus.closed") ]);
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/request-credential-limit-refused-twice.json",
      `Assoc
        [
          ( "about",
            `String
              "one of the gateway's own operations refused 429 refusal-rate is \
               renewed, not waited out; refused again, it fails as \
               unauthorized with its 429, never as rate-limited, is reported, \
               and is not sent a third time" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 A refused credential; \
               specs/src/components/schemas/LimitRefusal.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                          ( "renewals",
                            `List
                              [
                                `Assoc [ ("$var", `String "token2") ];
                                `String "never-asked";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "GET /api/users/me");
                          ("status", `Int 429);
                          ("retryAfter", `Int 1);
                          ( "body",
                            `Assoc
                              [
                                ( "error",
                                  `String
                                    "The requests this holder has had refused \
                                     have used their allowance" );
                                ("code", `String "refusal-rate");
                              ] );
                          ("times", `Int 2);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "current-user");
                    ( "fails",
                      `Assoc
                        [
                          ("code", `String "unauthorized"); ("status", `Int 429);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /api/users/me");
                    ("status", `Int 429);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /api/users/me");
                    ("status", `Int 429);
                    ("token", `Assoc [ ("$var", `String "token2") ]);
                  ];
                `Assoc
                  [
                    ( "error",
                      `Assoc
                        [
                          ("code", `String "unauthorized"); ("status", `Int 429);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/request-credential-renewed.json",
      `Assoc
        [
          ( "about",
            `String
              "one of the gateway's own operations refused 401 asks the \
               client's refresher once, is sent again with the token it gives, \
               and answers as if it had never been refused: nothing is \
               reported" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 A refused credential; \
               specs/src/components/schemas/LimitRefusal.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                          ( "renewals",
                            `List
                              [
                                `Assoc [ ("$var", `String "token2") ];
                                `String "never-asked";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "GET /api/users/me");
                          ("status", `Int 401);
                          ( "headers",
                            `Assoc
                              [
                                ( "WWW-Authenticate",
                                  `String
                                    "Bearer error=\"invalid_token\", \
                                     resource_metadata=\"http://gateway.test/.well-known/oauth-protected-resource\""
                                );
                              ] );
                          ("body", `Assoc [ ("error", `String "Invalid token") ]);
                          ("times", `Int 1);
                        ] );
                  ];
                `Assoc [ ("driver", `String "current-user") ];
                `Assoc
                  [
                    ("wire", `String "GET /api/users/me");
                    ("status", `Int 401);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /api/users/me");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token2") ]);
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/request-reply.json",
      `Assoc
        [
          ( "about",
            `String
              "a request is one emit carrying a correlation id of the client's \
               making on its envelope, and resolves with the response of the \
               reply that carries the same id" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Requests; \
               specs/src/bus/registry.json operations" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "response",
                            `Assoc
                              [
                                ( "resource",
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "r");
                                      ("name", `String "r");
                                      ("representations", `List []);
                                    ] );
                                ("lastSequence", `Int 1);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "browse:resource-requested" ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("as", `String "asked");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "cid") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("$var", `String "response") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "asked");
                    ( "returns",
                      `Assoc
                        [
                          ("response", `Assoc [ ("$var", `String "response") ]);
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/request-timeout.json",
      `Assoc
        [
          ( "about",
            `String
              "a request nobody answers fails as a timeout when its time is \
               up, and the client stops asking the gateway for its reply" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Requests; \
               specs/src/errors/codes.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "browse:resource-requested" ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 300);
                        ] );
                    ("fails", `Assoc [ ("code", `String "bus.timeout") ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "_") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc [ ("backend", `String "cut") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
              ] );
        ] );
    ( "conformance/sdk/wire/request-unanswerable.json",
      `Assoc
        [
          ( "about",
            `String
              "a request no service is there to answer fails as \
               peer-unavailable, from the failure the gateway itself sends" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Requests; \
               contract/TRANSPORT-HTTP.md \194\167 POST /bus/emit; \
               specs/src/errors/codes.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ( "fails",
                      `Assoc [ ("code", `String "bus.peer-unavailable") ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "_") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                    ("answer", `Assoc [ ("subscribers", `Int 0) ]);
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/request-unsubscribed.json",
      `Assoc
        [
          ( "about",
            `String
              "a request whose reply channels the client's stream does not \
               carry fails at once as unsubscribed, and nothing is sent" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Requests; \
               specs/src/errors/codes.json bus.unsubscribed" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "request");
                    ( "with",
                      `Assoc
                        [
                          ("operation", `String "browse:resource-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                          ("timeoutMs", `Int 10000);
                        ] );
                    ("fails", `Assoc [ ("code", `String "bus.unsubscribed") ]);
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/resumption.json",
      `Assoc
        [
          ( "about",
            `String
              "a stream reopened after a drop resumes each scope from the last \
               persisted event the client delivered on it, a scope with none \
               carrying no watermark, and what was recorded meanwhile is \
               delivered once, in order" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 The three classes; \
               contract/TRANSPORT-HTTP.md \194\167 Event id and resumption" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "recordedAnnotation",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `Assoc [ ("$var", `String "a1") ]);
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:sparkle" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:sparkle" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "listen");
                    ("with", `Assoc [ ("channel", `String "mark:added") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "subscribe-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:sparkle" ]);
                          ( "scoped",
                            `List
                              [
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r1") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                              ] );
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "subscribe-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r2") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("at", `String "live");
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:sparkle" ]);
                          ( "scoped",
                            `List
                              [
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r1") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r2") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                              ] );
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:added");
                          ("sequence", `Int 1);
                          ("live", `Bool true);
                          ( "payload",
                            `Assoc
                              [
                                ( "annotation",
                                  `Assoc
                                    [ ("$var", `String "recordedAnnotation") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "mark:added");
                    ( "is",
                      `Assoc
                        [
                          ("payload", `Assoc [ ("$var", `String "_") ]);
                          ("scope", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:added");
                          ("sequence", `Int 2);
                          ("live", `Bool true);
                          ( "payload",
                            `Assoc
                              [
                                ( "annotation",
                                  `Assoc
                                    [ ("$var", `String "recordedAnnotation") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "mark:added");
                    ( "is",
                      `Assoc
                        [
                          ("payload", `Assoc [ ("$var", `String "_") ]);
                          ("scope", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                  ];
                `Assoc [ ("backend", `String "down") ];
                `Assoc [ ("state", `String "reconnecting") ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:added");
                          ("sequence", `Int 3);
                          ("live", `Bool false);
                          ( "payload",
                            `Assoc
                              [
                                ( "annotation",
                                  `Assoc
                                    [ ("$var", `String "recordedAnnotation") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:added");
                          ("sequence", `Int 4);
                          ("live", `Bool false);
                          ( "payload",
                            `Assoc
                              [
                                ( "annotation",
                                  `Assoc
                                    [ ("$var", `String "recordedAnnotation") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc [ ("backend", `String "up") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:sparkle" ]);
                          ( "scoped",
                            `List
                              [
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r1") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                    ( "lastEventId",
                                      `Assoc
                                        [
                                          ( "$join",
                                            `List
                                              [
                                                `String "p-";
                                                `Assoc
                                                  [ ("$var", `String "r1") ];
                                                `String "-2";
                                              ] );
                                        ] );
                                  ];
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r2") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                              ] );
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "mark:added");
                    ( "is",
                      `Assoc
                        [
                          ("payload", `Assoc [ ("$var", `String "_") ]);
                          ("scope", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "mark:added");
                    ( "is",
                      `Assoc
                        [
                          ("payload", `Assoc [ ("$var", `String "_") ]);
                          ("scope", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
              ] );
        ] );
    ( "conformance/sdk/wire/stream-credential-limit-renewed.json",
      `Assoc
        [
          ( "about",
            `String
              "a stream refused 429 refusal-rate is a refused credential: it \
               is reported as unauthorized with its 429, renewed, and opened \
               with the token it is given" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 A refused credential; \
               specs/src/components/schemas/LimitRefusal.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /bus/subscribe");
                          ("status", `Int 429);
                          ("retryAfter", `Int 1);
                          ( "body",
                            `Assoc
                              [
                                ( "error",
                                  `String
                                    "The requests this holder has had refused \
                                     have used their allowance" );
                                ("code", `String "refusal-rate");
                              ] );
                          ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                          ( "renewals",
                            `List
                              [
                                `Assoc [ ("$var", `String "token2") ];
                                `String "never-asked";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 429);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc
                  [
                    ( "error",
                      `Assoc
                        [
                          ("code", `String "unauthorized"); ("status", `Int 429);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token2") ]);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/stream-credential-renewed.json",
      `Assoc
        [
          ( "about",
            `String
              "a stream refused 401 is reported as unauthorized, asks the \
               client's refresher once, and opens with the token it gives" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 A refused credential; \
               specs/src/components/schemas/LimitRefusal.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /bus/subscribe");
                          ("status", `Int 401);
                          ( "headers",
                            `Assoc
                              [
                                ( "WWW-Authenticate",
                                  `String
                                    "Bearer error=\"invalid_token\", \
                                     resource_metadata=\"http://gateway.test/.well-known/oauth-protected-resource\""
                                );
                              ] );
                          ("body", `Assoc [ ("error", `String "Invalid token") ]);
                          ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                          ( "renewals",
                            `List
                              [
                                `Assoc [ ("$var", `String "token2") ];
                                `String "never-asked";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 401);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc
                  [
                    ( "error",
                      `Assoc
                        [
                          ("code", `String "unauthorized"); ("status", `Int 401);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token2") ]);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/stream-rate-limited.json",
      `Assoc
        [
          ( "about",
            `String
              "a stream refused by a limit is reported and opened again, no \
               sooner than the refusal's Retry-After" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Failures; \
               contract/TRANSPORT-HTTP.md \194\167 Limits, \194\167 Reconnect \
               discipline" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /bus/subscribe");
                          ("status", `Int 429);
                          ("retryAfter", `Int 1);
                          ( "body",
                            `Assoc
                              [
                                ( "error",
                                  `String
                                    "The principal holds as many streams as it \
                                     may" );
                                ("code", `String "streams");
                              ] );
                          ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 429);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                    ("as", `String "refused");
                  ];
                `Assoc
                  [
                    ( "error",
                      `Assoc
                        [
                          ("code", `String "rate-limited"); ("status", `Int 429);
                        ] );
                  ];
                `Assoc [ ("state", `String "reconnecting") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                    ("waited", `String "refused");
                  ];
                `Assoc [ ("state", `String "open") ];
              ] );
        ] );
    ( "conformance/sdk/wire/subscribe-matrix.json",
      `Assoc
        [
          ( "about",
            `String
              "the stream names the client's global channels and one entry per \
               resource it holds; a resource joins when its first holder takes \
               it and leaves when its last lets go; a changed subscription is \
               handed to a new stream, and the connection stays open \
               throughout" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Scopes; \
               contract/TRANSPORT-HTTP.md \194\167 Reconnect discipline; \
               BusSubscribeRequest" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "beckon:focus";
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "beckon:focus";
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "subscribe-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "beckon:focus";
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "scoped",
                            `List
                              [
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r1") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                              ] );
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "subscribe-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("driver", `String "subscribe-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r2") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "beckon:focus";
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "scoped",
                            `List
                              [
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r1") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r2") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                              ] );
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "release-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("driver", `String "subscribe-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r3") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "beckon:focus";
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "scoped",
                            `List
                              [
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r1") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r2") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r3") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                              ] );
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "release-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "beckon:focus";
                                `String "browse:resource-failed";
                                `String "browse:resource-result";
                              ] );
                          ( "scoped",
                            `List
                              [
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r2") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r3") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                              ] );
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("stays", `String "open") ];
              ] );
        ] );
    ( "conformance/sdk/wire/telemetry.json",
      `Assoc
        [
          ( "about",
            `String
              "a client that exports sends the spans and the count the SDK \
               telemetry table lists, each of its kind and carrying its \
               attributes, and nothing else under their names; and delivers a \
               frame sent in no trace in the trace of the bus.recv span it \
               recorded, and a frame sent in a trace in that trace" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Telemetry; \
               specs/src/sdk-telemetry/telemetry.json; contract/EVENT-BUS.md \
               \194\167 Trace context on a relayed frame" );
          ("planes", `List [ `String "in-process" ]);
          ("telemetry", `String "recorded");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "graph",
                            `Assoc
                              [
                                ( "resource",
                                  `Assoc
                                    [
                                      ("@context", `String "https://schema.org/");
                                      ("@id", `String "described");
                                      ("name", `String "Described");
                                      ("representations", `List []);
                                    ] );
                                ("annotations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "content");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("mediaType", `String "image/png");
                          ( "bytes",
                            `String
                              "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w=="
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "description");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("graph", `Assoc [ ("$var", `String "graph") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "annotations");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ( "annotations",
                            `Assoc
                              [ ("annotations", `List []); ("total", `Int 0) ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "anchored-text");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("answer", `Assoc [ ("kind", `String "no-map") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("at", `String "live");
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "listen");
                    ("with", `Assoc [ ("channel", `String "beckon:focus") ]);
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "beckon:focus");
                    ( "is",
                      `Assoc
                        [
                          ("payload", `Assoc [ ("$var", `String "_") ]);
                          ("trace", `Assoc [ ("$var", `String "_") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "carry");
                    ( "with",
                      `Assoc
                        [
                          ( "frame",
                            `Assoc
                              [
                                ("channel", `String "beckon:focus");
                                ( "payload",
                                  `Assoc
                                    [
                                      ("annotationId", `String "a-2");
                                      ("resourceId", `String "res-1");
                                      ( "_userId",
                                        `Assoc
                                          [ ("$var", `String "participant") ] );
                                      ( "_roles",
                                        `Assoc
                                          [
                                            ("$var", `String "participantRoles");
                                          ] );
                                      ( "_trace",
                                        `Assoc
                                          [
                                            ( "traceparent",
                                              `String
                                                "00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01"
                                            );
                                          ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("frame", `String "beckon:focus");
                    ( "is",
                      `Assoc
                        [
                          ("payload", `Assoc [ ("$var", `String "_") ]);
                          ("trace", `Assoc [ ("$var", `String "_") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:sparkle");
                          ("payload", `Assoc [ ("annotationId", `String "a-2") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:sparkle");
                          ("payload", `Assoc [ ("annotationId", `String "a-2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "put");
                    ( "with",
                      `Assoc
                        [
                          ("name", `String "Every byte");
                          ("format", `String "image/png");
                          ("storageUri", `String "file://uploads/telemetry.png");
                          ( "bytes",
                            `String
                              "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w=="
                          );
                        ] );
                    ( "returns",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "_") ]) ] );
                  ];
                `Assoc
                  [ ("wire", `String "POST /resources"); ("status", `Int 202) ];
                `Assoc
                  [
                    ("driver", `String "get");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}"); ("status", `Int 200);
                  ];
                `Assoc
                  [
                    ("driver", `String "get-stream");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}"); ("status", `Int 200);
                  ];
                `Assoc
                  [
                    ("driver", `String "graph");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}/jsonld");
                    ("status", `Int 200);
                  ];
                `Assoc
                  [
                    ("driver", `String "annotations");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}/annotations");
                    ("status", `Int 200);
                  ];
                `Assoc
                  [
                    ("driver", `String "anchored-text");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "GET /resources/{id}/anchored-text");
                    ("status", `Int 200);
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/unauthenticated.json",
      `Assoc
        [
          ( "about",
            `String
              "a stream refused as unauthorized is reported, and the refused \
               credential is not sent again: the client waits, and opens its \
               stream when it is given another" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 State; \
               contract/TRANSPORT-HTTP.md \194\167 Reconnect discipline" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("token", `String "not-a-token");
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 401);
                    ("token", `String "not-a-token");
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc
                  [
                    ( "error",
                      `Assoc
                        [
                          ("code", `String "unauthorized"); ("status", `Int 401);
                        ] );
                  ];
                `Assoc [ ("state", `String "unauthenticated") ];
                `Assoc [ ("quiet", `Int 400) ];
                `Assoc
                  [
                    ("driver", `String "set-token");
                    ( "with",
                      `Assoc [ ("token", `Assoc [ ("$var", `String "token") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ("payload", `Assoc [ ("resourceId", `String "res-1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/unreachable.json",
      `Assoc
        [
          ( "about",
            `String
              "with the gateway unreachable, an emit and a read each fail as \
               unavailable once their attempts are spent, and each is reported \
               on the error stream" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Failures; \
               specs/src/errors/codes.json transport; \
               specs/src/client/timing.json emitRetry" );
          ("planes", `List [ `String "in-process" ]);
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ( "emitRetry",
                                  `Assoc
                                    [
                                      ("attempts", `Int 2);
                                      ("initialDelayMs", `Int 10);
                                      ("maxDelayMs", `Int 10);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc [ ("backend", `String "down") ];
                `Assoc [ ("state", `String "reconnecting") ];
                `Assoc
                  [
                    ("driver", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "beckon:focus");
                          ( "payload",
                            `Assoc
                              [
                                ("annotationId", `String "a-1");
                                ("resourceId", `String "res-1");
                              ] );
                        ] );
                    ("fails", `Assoc [ ("code", `String "unavailable") ]);
                  ];
                `Assoc [ ("error", `Assoc [ ("code", `String "unavailable") ]) ];
                `Assoc
                  [
                    ("driver", `String "get");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                    ("fails", `Assoc [ ("code", `String "unavailable") ]);
                  ];
                `Assoc [ ("error", `Assoc [ ("code", `String "unavailable") ]) ];
              ] );
        ] );
    ( "conformance/sdk/wire/upload-answer-lost.json",
      `Assoc
        [
          ( "about",
            `String
              "an upload the gateway answered, whose answer never reached the \
               client, is sent once more with the key it was first sent with; \
               the repeat is answered with the resource the first made, and \
               the upload resolves with its id; nothing is reported" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Failures; \
               specs/src/retry/rules.json transport; \
               specs/src/paths/upload-resource.json; \
               specs/src/archivist/paths/store-resource.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "answer-lost");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /resources"); ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "put");
                    ( "with",
                      `Assoc
                        [
                          ("name", `String "Answered twice");
                          ("format", `String "text/plain");
                          ( "storageUri",
                            `String "file://uploads/answered-twice.txt" );
                          ( "bytes",
                            `String "YW5zd2VyZWQgdHdpY2UsIHJlY29yZGVkIG9uY2U="
                          );
                        ] );
                    ("as", `String "sent");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("status", `Int 202);
                    ( "headers",
                      `Assoc
                        [
                          ( "Idempotency-Key",
                            `Assoc [ ("$fresh", `String "key") ] );
                        ] );
                    ( "answer",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                    ("as", `String "lost");
                  ];
                `Assoc [ ("closed", `String "lost") ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("status", `Int 202);
                    ( "headers",
                      `Assoc
                        [
                          ("Idempotency-Key", `Assoc [ ("$var", `String "key") ]);
                        ] );
                    ( "answer",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "sent");
                    ( "returns",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "uploaded");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "uploaded") ]);
                          ( "bytes",
                            `String "YW5zd2VyZWQgdHdpY2UsIHJlY29yZGVkIG9uY2U="
                          );
                          ( "fields",
                            `Assoc
                              [
                                ("name", `String "Answered twice");
                                ("format", `String "text/plain");
                                ( "storageUri",
                                  `String "file://uploads/answered-twice.txt" );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/upload-cancelled.json",
      `Assoc
        [
          ( "about",
            `String
              "an upload its caller cancels before the gateway has answered \
               reports nothing more: its connection is closed, nothing is put \
               on the error stream, and it is not sent again" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Content and the \
               gateway's own operations" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "hold");
                    ("with", `Assoc [ ("wire", `String "POST /resources") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "upload");
                    ( "with",
                      `Assoc
                        [
                          ("name", `String "Every byte");
                          ("format", `String "image/png");
                          ("storageUri", `String "file://uploads/cancelled.png");
                          ( "bytes",
                            `String
                              "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w=="
                          );
                        ] );
                    ("as", `String "sent");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("at", `String "arrival");
                    ("as", `String "held");
                  ];
                `Assoc [ ("abandon", `String "sent") ];
                `Assoc
                  [ ("settles", `String "sent"); ("abandoned", `Bool true) ];
                `Assoc [ ("closed", `String "held") ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/upload-credential-renewed.json",
      `Assoc
        [
          ( "about",
            `String
              "an upload refused 401 asks the client's refresher once and is \
               sent again whole with the token it gives and the key it was \
               first sent with; it resolves as if never refused, and nothing \
               is reported" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 A refused credential, \
               \194\167 Content and the gateway's own operations" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                          ( "renewals",
                            `List
                              [
                                `Assoc [ ("$var", `String "token2") ];
                                `String "never-asked";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "refuse");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /resources");
                          ("status", `Int 401);
                          ( "headers",
                            `Assoc
                              [
                                ( "WWW-Authenticate",
                                  `String
                                    "Bearer error=\"invalid_token\", \
                                     resource_metadata=\"http://gateway.test/.well-known/oauth-protected-resource\""
                                );
                              ] );
                          ("body", `Assoc [ ("error", `String "Invalid token") ]);
                          ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "put");
                    ( "with",
                      `Assoc
                        [
                          ("name", `String "Renewed");
                          ("format", `String "text/plain");
                          ("storageUri", `String "file://uploads/renewed.txt");
                          ("bytes", `String "c2VudCB0d2ljZSwga2VwdCBvbmNl");
                        ] );
                    ( "returns",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("status", `Int 401);
                    ("token", `Assoc [ ("$var", `String "token") ]);
                    ( "headers",
                      `Assoc
                        [
                          ( "Idempotency-Key",
                            `Assoc [ ("$fresh", `String "key") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("status", `Int 202);
                    ("token", `Assoc [ ("$var", `String "token2") ]);
                    ( "headers",
                      `Assoc
                        [
                          ("Idempotency-Key", `Assoc [ ("$var", `String "key") ]);
                        ] );
                    ( "answer",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "uploaded");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "uploaded") ]);
                          ("bytes", `String "c2VudCB0d2ljZSwga2VwdCBvbmNl");
                          ( "fields",
                            `Assoc
                              [
                                ("name", `String "Renewed");
                                ("format", `String "text/plain");
                                ( "storageUri",
                                  `String "file://uploads/renewed.txt" );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/upload-held-resized.json",
      `Assoc
        [
          ( "about",
            `String
              "a held file whose size changed after the upload's first \
               sending, which went unanswered, fails the upload as error when \
               it is to be sent again: one upload has one length, the size the \
               file had when it began, so the client sends it no more and \
               reports the failure on the error stream" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Content and the \
               gateway's own operations; \
               specs/src/client/types/ByteSource.json; \
               specs/src/client/types/UploadProgress.json; \
               specs/src/paths/upload-resource.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "hold");
                    ("with", `Assoc [ ("wire", `String "POST /resources") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "upload-held");
                    ( "with",
                      `Assoc
                        [
                          ("file", `String "resized");
                          ("name", `String "Resized");
                          ("format", `String "text/plain");
                          ("storageUri", `String "file://uploads/resized.txt");
                          ( "bytes",
                            `String
                              "aGVsZCwgdGhlbiByZXNpemVkIHVuZGVyIGl0cyB1cGxvYWQ="
                          );
                        ] );
                    ("as", `String "sent");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("at", `String "arrival");
                    ( "headers",
                      `Assoc
                        [
                          ( "Idempotency-Key",
                            `Assoc [ ("$fresh", `String "key") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "resize-held");
                    ( "with",
                      `Assoc
                        [
                          ("file", `String "resized");
                          ( "bytes",
                            `String
                              "aGVsZCwgdGhlbiByZXNpemVkIHVuZGVyIGl0cyB1cGxvYWQsIGFuZCBsb25nZXIgZm9yIGl0"
                          );
                        ] );
                  ];
                `Assoc [ ("backend", `String "cut") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("settles", `String "sent");
                    ("fails", `Assoc [ ("code", `String "error") ]);
                  ];
                `Assoc [ ("error", `Assoc [ ("code", `String "error") ]) ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/upload-keyed.json",
      `Assoc
        [
          ( "about",
            `String
              "every upload carries an Idempotency-Key of its own, never \
               another upload's" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Content and the \
               gateway's own operations; specs/src/paths/upload-resource.json"
          );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "put");
                    ( "with",
                      `Assoc
                        [
                          ("name", `String "One");
                          ("format", `String "text/plain");
                          ("storageUri", `String "file://uploads/one.txt");
                          ("bytes", `String "b25lIHVwbG9hZA==");
                        ] );
                    ( "returns",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "one") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("status", `Int 202);
                    ( "headers",
                      `Assoc
                        [
                          ( "Idempotency-Key",
                            `Assoc [ ("$fresh", `String "oneKey") ] );
                        ] );
                    ( "answer",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "one") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("driver", `String "put");
                    ( "with",
                      `Assoc
                        [
                          ("name", `String "Another");
                          ("format", `String "text/plain");
                          ("storageUri", `String "file://uploads/another.txt");
                          ("bytes", `String "YW5vdGhlciB1cGxvYWQ=");
                        ] );
                    ( "returns",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "another") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("status", `Int 202);
                    ( "headers",
                      `Assoc
                        [
                          ( "Idempotency-Key",
                            `Assoc [ ("$fresh", `String "anotherKey") ] );
                        ] );
                    ( "answer",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "another") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/upload-progress.json",
      `Assoc
        [
          ( "about",
            `String
              "an upload reports its progress as it is sent: how much has gone \
               and how much there is, never less than it last said, and all of \
               it by the time the upload resolves" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Content and the \
               gateway's own operations; specs/src/paths/upload-resource.json"
          );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "upload");
                    ( "with",
                      `Assoc
                        [
                          ("name", `String "Every byte");
                          ("format", `String "image/png");
                          ("storageUri", `String "file://uploads/progress.png");
                          ( "bytes",
                            `String
                              "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8gISIjJCUmJygpKissLS4vMDEyMzQ1Njc4OTo7PD0+P0BBQkNERUZHSElKS0xNTk9QUVJTVFVWV1hZWltcXV5fYGFiY2RlZmdoaWprbG1ub3BxcnN0dXZ3eHl6e3x9fn+AgYKDhIWGh4iJiouMjY6PkJGSk5SVlpeYmZqbnJ2en6ChoqOkpaanqKmqq6ytrq+wsbKztLW2t7i5uru8vb6/wMHCw8TFxsfIycrLzM3Oz9DR0tPU1dbX2Nna29zd3t/g4eLj5OXm5+jp6uvs7e7v8PHy8/T19vf4+fr7/P3+/w=="
                          );
                        ] );
                    ("as", `String "sent");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("status", `Int 202);
                    ( "answer",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
                `Assoc [ ("progress", `String "sent") ];
                `Assoc
                  [
                    ("settles", `String "sent");
                    ( "returns",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/upload-unanswered.json",
      `Assoc
        [
          ( "about",
            `String
              "an upload whose connection closed with no answer is sent once \
               more, whole, with the key it was first sent with, and resolves \
               with the id the gateway answers; nothing is reported" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Failures; \
               specs/src/retry/rules.json transport; \
               specs/src/client/timing.json requestRetryPauseMs; \
               specs/src/paths/upload-resource.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "unanswered");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /resources"); ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "put");
                    ( "with",
                      `Assoc
                        [
                          ("name", `String "Sent once more");
                          ("format", `String "text/plain");
                          ( "storageUri",
                            `String "file://uploads/sent-once-more.txt" );
                          ( "bytes",
                            `String "c2VudCBvbmNlIG1vcmUsIHJlY29yZGVkIG9uY2U="
                          );
                        ] );
                    ("as", `String "sent");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("at", `String "arrival");
                    ( "headers",
                      `Assoc
                        [
                          ( "Idempotency-Key",
                            `Assoc [ ("$fresh", `String "key") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("status", `Int 202);
                    ( "headers",
                      `Assoc
                        [
                          ("Idempotency-Key", `Assoc [ ("$var", `String "key") ]);
                        ] );
                    ( "answer",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "sent");
                    ( "returns",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "uploaded");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "uploaded") ]);
                          ( "bytes",
                            `String "c2VudCBvbmNlIG1vcmUsIHJlY29yZGVkIG9uY2U="
                          );
                          ( "fields",
                            `Assoc
                              [
                                ("name", `String "Sent once more");
                                ("format", `String "text/plain");
                                ( "storageUri",
                                  `String "file://uploads/sent-once-more.txt" );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/wire/upload-unsized-progress.json",
      `Assoc
        [
          ( "about",
            `String
              "an upload whose source states no length reports how much has \
               gone and never how much there is, never less than it last said, \
               and all of it by the time the upload resolves" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Content and the \
               gateway's own operations; \
               specs/src/client/types/ByteSource.json; \
               specs/src/client/types/UploadProgress.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "upload-unsized");
                    ( "with",
                      `Assoc
                        [
                          ("name", `String "No length stated");
                          ("format", `String "text/plain");
                          ( "storageUri",
                            `String "file://uploads/no-length-stated.txt" );
                          ( "bytes",
                            `String
                              "bm8gbGVuZ3RoIHN0YXRlZCwgZXZlcnkgYnl0ZSBzZW50" );
                        ] );
                    ("as", `String "sent");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("status", `Int 202);
                    ( "answer",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
                `Assoc [ ("progress", `String "sent") ];
                `Assoc
                  [
                    ("settles", `String "sent");
                    ( "returns",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "uploaded");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "uploaded") ]);
                          ( "bytes",
                            `String
                              "bm8gbGVuZ3RoIHN0YXRlZCwgZXZlcnkgYnl0ZSBzZW50" );
                          ( "fields",
                            `Assoc
                              [
                                ("name", `String "No length stated");
                                ("format", `String "text/plain");
                                ( "storageUri",
                                  `String "file://uploads/no-length-stated.txt"
                                );
                              ] );
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/wire/upload-unsized-unanswered.json",
      `Assoc
        [
          ( "about",
            `String
              "an upload whose source states no length, and whose connection \
               closed with no answer, opens its source again and sends it once \
               more, whole, with the key it was first sent with, and resolves \
               with the id the gateway answers; nothing is reported" );
          ( "source",
            `String
              "contract/TRANSPORT-CONTRACT.md \194\167 Failures; \
               specs/src/client/types/ByteSource.json; \
               specs/src/retry/rules.json transport; \
               specs/src/client/timing.json requestRetryPauseMs; \
               specs/src/paths/upload-resource.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("channels", `List [ `String "beckon:focus" ]);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ("global", `List [ `String "beckon:focus" ]);
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("backend", `String "unanswered");
                    ( "with",
                      `Assoc
                        [
                          ("wire", `String "POST /resources"); ("times", `Int 1);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "upload-unsized");
                    ( "with",
                      `Assoc
                        [
                          ("name", `String "Opened again");
                          ("format", `String "text/plain");
                          ( "storageUri",
                            `String "file://uploads/opened-again.txt" );
                          ( "bytes",
                            `String
                              "b3BlbmVkIGFnYWluLCBzZW50IHdob2xlLCByZWNvcmRlZCBvbmNl"
                          );
                        ] );
                    ("as", `String "sent");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("at", `String "arrival");
                    ( "headers",
                      `Assoc
                        [
                          ( "Idempotency-Key",
                            `Assoc [ ("$fresh", `String "key") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /resources");
                    ("status", `Int 202);
                    ( "headers",
                      `Assoc
                        [
                          ("Idempotency-Key", `Assoc [ ("$var", `String "key") ]);
                        ] );
                    ( "answer",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "sent");
                    ( "returns",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "uploaded") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "uploaded");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "uploaded") ]);
                          ( "bytes",
                            `String
                              "b3BlbmVkIGFnYWluLCBzZW50IHdob2xlLCByZWNvcmRlZCBvbmNl"
                          );
                          ( "fields",
                            `Assoc
                              [
                                ("name", `String "Opened again");
                                ("format", `String "text/plain");
                                ( "storageUri",
                                  `String "file://uploads/opened-again.txt" );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/body-updated-appends.json",
      `Assoc
        [
          ( "about",
            `String
              "an event that carries an annotation a resource's annotation \
               list lacks adds it at the list's end; one that carries an \
               annotation the list holds replaces it where it is, and the list \
               keeps its length" );
          ( "source",
            `String
              "contract/CACHE-SEMANTICS.md B13b; specs/src/client/refresh.json \
               mark:body-updated" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "original",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `Assoc [ ("$var", `String "a1") ]);
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                          ( "updated",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `Assoc [ ("$var", `String "a1") ]);
                                ("motivation", `String "commenting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                          ( "added",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `Assoc [ ("$var", `String "a2") ]);
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "annotations");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ( "annotations",
                            `Assoc
                              [
                                ( "annotations",
                                  `List
                                    [ `Assoc [ ("$var", `String "original") ] ]
                                );
                                ("total", `Int 1);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "annotations");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "marks");
                  ];
                `Assoc
                  [
                    ("fetch", `String "GET /resources/{id}/annotations");
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r1") ]) ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "marks");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `List [ `Assoc [ ("$var", `String "original") ] ] );
                        ] );
                  ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r1") ] ]) ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:body-updated");
                          ("sequence", `Int 1);
                          ("live", `Bool true);
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "a2") ] );
                                ("operations", `List []);
                              ] );
                          ( "enriched",
                            `Assoc
                              [
                                ( "annotation",
                                  `Assoc [ ("$var", `String "added") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "marks");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `List
                              [
                                `Assoc [ ("$var", `String "original") ];
                                `Assoc [ ("$var", `String "added") ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:body-updated");
                          ("sequence", `Int 2);
                          ("live", `Bool true);
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "a1") ] );
                                ("operations", `List []);
                              ] );
                          ( "enriched",
                            `Assoc
                              [
                                ( "annotation",
                                  `Assoc [ ("$var", `String "updated") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "marks");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `List
                              [
                                `Assoc [ ("$var", `String "updated") ];
                                `Assoc [ ("$var", `String "added") ];
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ("holds", `String "marks");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `List
                              [
                                `Assoc [ ("$var", `String "updated") ];
                                `Assoc [ ("$var", `String "added") ];
                              ] );
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/live/closed-read.json",
      `Assoc
        [
          ( "about",
            `String
              "a one-shot read of a closed client fails as a request of a \
               closed bus does, with no request made (B16)" );
          ( "source",
            `String
              "contract/CACHE-SEMANTICS.md B16; specs/src/errors/codes.json \
               bus.closed" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc [ ("driver", `String "close") ];
                `Assoc
                  [
                    ("driver", `String "fresh");
                    ( "with",
                      `Assoc
                        [
                          ( "query",
                            `Assoc
                              [
                                ("query", `String "resource");
                                ("resource", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                        ] );
                    ("fails", `Assoc [ ("code", `String "bus.closed") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "fresh");
                    ( "with",
                      `Assoc
                        [
                          ("query", `Assoc [ ("query", `String "entityTypes") ]);
                        ] );
                    ("fails", `Assoc [ ("code", `String "bus.closed") ]);
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/closed-while-fetching.json",
      `Assoc
        [
          ( "about",
            `String
              "closing the client while a request is unanswered completes its \
               observer and reports no failure: the request died with the \
               client (B16)" );
          ("source", `String "contract/CACHE-SEMANTICS.md B16");
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc [ ("driver", `String "close") ];
                `Assoc [ ("completes", `String "a") ];
                `Assoc
                  [
                    ("holds", `String "a");
                    ("state", `Assoc [ ("status", `String "pending") ]);
                  ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r2") ]);
                        ] );
                    ("as", `String "b");
                  ];
                `Assoc [ ("completes", `String "b") ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/coalescing.json",
      `Assoc
        [
          ( "about",
            `String
              "events arriving together refresh an observed key at once for \
               the first, and once more, when the window closes, for all that \
               came inside it (B19)" );
          ( "source",
            `String
              "contract/CACHE-SEMANTICS.md B19; specs/src/client/timing.json \
               invalidationWindowMs" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 600);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "events");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:events-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:events-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("events", `List []);
                                      ("total", `Int 0);
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [ ("status", `String "ready"); ("value", `List []) ] );
                  ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r1") ] ]) ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:added");
                          ("sequence", `Int 1);
                          ("live", `Bool true);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:added");
                          ("sequence", `Int 2);
                          ("live", `Bool true);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:added");
                          ("sequence", `Int 3);
                          ("live", `Bool true);
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:events-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f2");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:events-result");
                          ("correlationId", `Assoc [ ("$var", `String "f2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("events", `List []);
                                      ("total", `Int 0);
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:events-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f3");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:events-result");
                          ("correlationId", `Assoc [ ("$var", `String "f3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "events",
                                        `List
                                          [
                                            `Assoc
                                              [
                                                ("id", `String "event-1");
                                                ("type", `String "mark:added");
                                                ( "timestamp",
                                                  `String
                                                    "2026-01-01T00:00:00.000Z"
                                                );
                                                ( "userId",
                                                  `Assoc
                                                    [
                                                      ("$var", `String "client");
                                                    ] );
                                                ( "resourceId",
                                                  `Assoc
                                                    [ ("$var", `String "r1") ]
                                                );
                                                ("version", `Int 1);
                                                ("payload", `Assoc []);
                                                ( "metadata",
                                                  `Assoc
                                                    [
                                                      ("sequenceNumber", `Int 1);
                                                    ] );
                                                ( "agent",
                                                  `Assoc
                                                    [
                                                      ("@type", `String "Person");
                                                      ( "@id",
                                                        `Assoc
                                                          [
                                                            ( "$var",
                                                              `String "client"
                                                            );
                                                          ] );
                                                    ] );
                                              ];
                                          ] );
                                      ("total", `Int 1);
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `List
                              [
                                `Assoc
                                  [
                                    ("id", `String "event-1");
                                    ("type", `String "mark:added");
                                    ( "timestamp",
                                      `String "2026-01-01T00:00:00.000Z" );
                                    ( "userId",
                                      `Assoc [ ("$var", `String "client") ] );
                                    ( "resourceId",
                                      `Assoc [ ("$var", `String "r1") ] );
                                    ("version", `Int 1);
                                    ("payload", `Assoc []);
                                    ( "metadata",
                                      `Assoc [ ("sequenceNumber", `Int 1) ] );
                                    ( "agent",
                                      `Assoc
                                        [
                                          ("@type", `String "Person");
                                          ( "@id",
                                            `Assoc
                                              [ ("$var", `String "client") ] );
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 900) ];
              ] );
        ] );
    ( "conformance/sdk/live/concurrent-observations.json",
      `Assoc
        [
          ( "about",
            `String
              "two observers that arrive at a key before it has a value cost \
               one request between them, and see the same value (B3)" );
          ("source", `String "contract/CACHE-SEMANTICS.md B3");
          ("tier", `String "fleet");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "one",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "one");
                                ("name", `String "one");
                                ("representations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "b");
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ("state", `Assoc [ ("status", `String "pending") ]);
                  ];
                `Assoc
                  [
                    ("reaches", `String "b");
                    ("state", `Assoc [ ("status", `String "pending") ]);
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "one") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "b");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/disposal.json",
      `Assoc
        [
          ( "about",
            `String
              "closing the client completes every observer's live query (B16)"
          );
          ("source", `String "contract/CACHE-SEMANTICS.md B16");
          ("tier", `String "fleet");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "one",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "one");
                                ("name", `String "one");
                                ("representations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "one") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("observe", `Assoc [ ("query", `String "entityTypes") ]);
                    ("as", `String "b");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:entity-types-requested");
                    ("as", `String "f2");
                  ];
                `Assoc
                  [
                    ("reaches", `String "b");
                    ("state", `Assoc [ ("status", `String "pending") ]);
                  ];
                `Assoc [ ("driver", `String "close") ];
                `Assoc [ ("completes", `String "a") ];
                `Assoc [ ("completes", `String "b") ];
                `Assoc [ ("state", `String "closed") ];
              ] );
        ] );
    ( "conformance/sdk/live/failed-is-a-state.json",
      `Assoc
        [
          ( "about",
            `String
              "when the retry fails too, a key with no value is failed: a \
               state its observers are given, on a stream that lives on; an \
               observer arriving starts over, and every observer of the key is \
               pending again, then ready (B15)" );
          ("source", `String "contract/CACHE-SEMANTICS.md B15");
          ("tier", `String "fleet");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "one",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "one");
                                ("name", `String "one");
                                ("representations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-failed");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc [ ("message", `String "it went wrong") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f2");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-failed");
                          ("correlationId", `Assoc [ ("$var", `String "f2") ]);
                          ( "payload",
                            `Assoc [ ("message", `String "it went wrong") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "failed");
                          ("error", `Assoc [ ("code", `String "bus.rejected") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "b");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f3");
                  ];
                `Assoc
                  [
                    ("holds", `String "a");
                    ("state", `Assoc [ ("status", `String "pending") ]);
                  ];
                `Assoc
                  [
                    ("holds", `String "b");
                    ("state", `Assoc [ ("status", `String "pending") ]);
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "one") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "b");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/first-observation.json",
      `Assoc
        [
          ( "about",
            `String
              "the first observer of a key sees it pending, costs exactly one \
               request, and sees the value that request is answered with (B1)"
          );
          ("source", `String "contract/CACHE-SEMANTICS.md B1");
          ("tier", `String "fleet");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "one",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "one");
                                ("name", `String "one");
                                ("representations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ("state", `Assoc [ ("status", `String "pending") ]);
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "one") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r1") ] ]) ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/first-open.json",
      `Assoc
        [
          ( "about",
            `String
              "observers that arrive before the stream has first opened wait \
               for it, and cost one request each when it does: the first open \
               is not a reopening, and nothing is asked for twice (B13)" );
          ( "source",
            `String
              "contract/CACHE-SEMANTICS.md B13; specs/src/client/refresh.json \
               reopened" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "hold");
                    ("with", `Assoc [ ("wire", `String "POST /bus/subscribe") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("observe", `Assoc [ ("query", `String "resources") ]);
                    ("as", `String "list");
                  ];
                `Assoc
                  [
                    ("observe", `Assoc [ ("query", `String "entityTypes") ]);
                    ("as", `String "types");
                  ];
                `Assoc
                  [
                    ("holds", `String "list");
                    ("state", `Assoc [ ("status", `String "pending") ]);
                  ];
                `Assoc [ ("backend", `String "release") ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "fetches",
                      `List
                        [
                          `Assoc
                            [
                              ("fetch", `String "browse:resources-requested");
                              ("payload", `Assoc []);
                              ("as", `String "f1");
                            ];
                          `Assoc
                            [
                              ("fetch", `String "browse:entity-types-requested");
                              ("as", `String "f2");
                            ];
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resources-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("resources", `List []);
                                      ("total", `Int 0);
                                      ("offset", `Int 0);
                                      ("limit", `Int 100);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:entity-types-result");
                          ("correlationId", `Assoc [ ("$var", `String "f2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("entityTypes", `List [ `String "Person" ]);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "list");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("resources", `List []);
                                ("total", `Int 0);
                                ("offset", `Int 0);
                                ("limit", `Int 100);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "types");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `List [ `String "Person" ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 400) ];
              ] );
        ] );
    ( "conformance/sdk/live/fresh.json",
      `Assoc
        [
          ( "about",
            `String
              "a one-shot read always asks: it costs a request though the key \
               has a value, gives its observers the new value too, shares one \
               request with a read made alongside it, and when it fails says \
               so, once, to its caller alone" );
          ( "source",
            `String
              "contract/CACHE-SEMANTICS.md \194\167 Two consumption paths, B14 \
               boundary 1" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "one",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "one");
                                ("name", `String "one");
                                ("representations", `List []);
                              ] );
                          ( "two",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "two");
                                ("name", `String "two");
                                ("representations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "one") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "fresh");
                    ( "with",
                      `Assoc
                        [
                          ( "query",
                            `Assoc
                              [
                                ("query", `String "resource");
                                ("resource", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                        ] );
                    ("as", `String "x");
                  ];
                `Assoc
                  [
                    ("driver", `String "fresh");
                    ( "with",
                      `Assoc
                        [
                          ( "query",
                            `Assoc
                              [
                                ("query", `String "resource");
                                ("resource", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                        ] );
                    ("as", `String "y");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f2");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "two") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "x");
                    ( "returns",
                      `Assoc [ ("value", `Assoc [ ("$var", `String "two") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("settles", `String "y");
                    ( "returns",
                      `Assoc [ ("value", `Assoc [ ("$var", `String "two") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "two") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "fresh");
                    ( "with",
                      `Assoc
                        [
                          ( "query",
                            `Assoc
                              [
                                ("query", `String "resource");
                                ("resource", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                        ] );
                    ("as", `String "z");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f3");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-failed");
                          ("correlationId", `Assoc [ ("$var", `String "f3") ]);
                          ( "payload",
                            `Assoc [ ("message", `String "it went wrong") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "z");
                    ("fails", `Assoc [ ("code", `String "bus.rejected") ]);
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ("holds", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "two") ]);
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/live/generation-retried.json",
      `Assoc
        [
          ( "about",
            `String
              "a generation's setback is not its end: a job:fail the queue \
               will try again is reported and followed past, as a mark job's \
               is; the follower does not ask for the status of the attempt \
               that died, the setback starts its stall deadline again, and the \
               next attempt's frames are the job's to their completion" );
          ( "source",
            `String
              "contract/JOBS.md \194\167 Following a job; \
               specs/src/client/timing.json jobSilenceMs" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "params",
                            `Assoc
                              [
                                ("title", `String "A summary");
                                ("storageUri", `String "file://a-summary.md");
                                ( "context",
                                  `Assoc
                                    [
                                      ( "focus",
                                        `Assoc
                                          [
                                            ("kind", `String "resource");
                                            ( "resource",
                                              `Assoc
                                                [
                                                  ( "@context",
                                                    `String
                                                      "https://schema.org/" );
                                                  ("@id", `String "res-one");
                                                  ("name", `String "one");
                                                  ("representations", `List []);
                                                ] );
                                          ] );
                                      ( "graph",
                                        `Assoc
                                          [
                                            ("nodes", `List []);
                                            ("edges", `List []);
                                          ] );
                                      ("metadata", `Assoc []);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "job:create";
                                `String "job:status-requested";
                                `String "job:cancel-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                                ("jobSilenceMs", `Int 1500);
                                ("jobStatusPollMs", `Int 60000);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "yieldDelegate");
                    ( "with",
                      `Assoc
                        [
                          ("observer", `String "job");
                          ("params", `Assoc [ ("$var", `String "params") ]);
                          ("stallDeadlineMs", `Int 2000);
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "job:create");
                    ( "payload",
                      `Assoc
                        [
                          ("jobType", `String "yield");
                          ("params", `Assoc [ ("$var", `String "params") ]);
                        ] );
                    ("as", `String "c1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:created");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("jobId", `String "job-1") ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 1200) ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `String "res-one");
                                ("jobId", `String "job-1");
                                ("jobType", `String "yield");
                                ("attempt", `Int 1);
                                ("error", `String "the model did not answer");
                                ("willRetry", `Bool true);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "failed");
                                ( "data",
                                  `Assoc
                                    [
                                      ( "_userId",
                                        `Assoc [ ("$var", `String "_") ] );
                                      ("resourceId", `String "res-one");
                                      ("jobId", `String "job-1");
                                      ("jobType", `String "yield");
                                      ("attempt", `Int 1);
                                      ( "error",
                                        `String "the model did not answer" );
                                      ("willRetry", `Bool true);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 1200) ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:report-progress");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `String "res-one");
                                ("jobId", `String "job-1");
                                ("jobType", `String "yield");
                                ("percentage", `Int 40);
                                ("progress", `Assoc [ ("percentage", `Int 40) ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "progress");
                                ("data", `Assoc [ ("percentage", `Int 40) ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `String "res-one");
                                ("jobId", `String "job-1");
                                ("jobType", `String "yield");
                                ("attempt", `Int 2);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "complete");
                                ( "data",
                                  `Assoc
                                    [
                                      ( "_userId",
                                        `Assoc [ ("$var", `String "_") ] );
                                      ("resourceId", `String "res-one");
                                      ("jobId", `String "job-1");
                                      ("jobType", `String "yield");
                                      ("attempt", `Int 2);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("completes", `String "job") ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/invalidate-empty-key.json",
      `Assoc
        [
          ( "about",
            `String
              "an invalidation the caller asks for, of a key nothing holds, \
               fetches it: an observer arriving afterwards is given the value \
               and costs nothing (B8)" );
          ("source", `String "contract/CACHE-SEMANTICS.md B8");
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "one",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "one");
                                ("name", `String "one");
                                ("representations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "invalidate");
                    ( "with",
                      `Assoc
                        [
                          ( "query",
                            `Assoc
                              [
                                ("query", `String "resource");
                                ("resource", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "one") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/invalidate-while-fetching.json",
      `Assoc
        [
          ( "about",
            `String
              "an invalidation while a request for the key is unanswered makes \
               a new request rather than waiting on the old; only the new \
               request's answer is written, and the old one's, coming later, \
               is not (B9)" );
          ("source", `String "contract/CACHE-SEMANTICS.md B9");
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "one",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "one");
                                ("name", `String "one");
                                ("representations", `List []);
                              ] );
                          ( "two",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "two");
                                ("name", `String "two");
                                ("representations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("driver", `String "invalidate");
                    ( "with",
                      `Assoc
                        [
                          ( "query",
                            `Assoc
                              [
                                ("query", `String "resource");
                                ("resource", `Assoc [ ("$var", `String "r1") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f2");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "two") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "two") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "one") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ("holds", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "two") ]);
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/live/invalidation.json",
      `Assoc
        [
          ( "about",
            `String
              "an event on an observed resource makes the client ask again for \
               what is observed, which keeps its value until the new one \
               arrives; what nobody has observed is not asked for, and an \
               event on a resource nobody observes never reaches the client \
               (B7)" );
          ( "source",
            `String
              "contract/CACHE-SEMANTICS.md B7; specs/src/client/refresh.json" );
          ("tier", `String "fleet");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "events");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:events-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:events-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("events", `List []);
                                      ("total", `Int 0);
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [ ("status", `String "ready"); ("value", `List []) ] );
                  ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r1") ] ]) ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:added");
                          ("sequence", `Int 1);
                          ("live", `Bool true);
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:events-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f2");
                  ];
                `Assoc
                  [
                    ("holds", `String "a");
                    ( "state",
                      `Assoc
                        [ ("status", `String "ready"); ("value", `List []) ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:events-result");
                          ("correlationId", `Assoc [ ("$var", `String "f2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "events",
                                        `List
                                          [
                                            `Assoc
                                              [
                                                ("id", `String "event-1");
                                                ("type", `String "mark:added");
                                                ( "timestamp",
                                                  `String
                                                    "2026-01-01T00:00:00.000Z"
                                                );
                                                ( "userId",
                                                  `Assoc
                                                    [
                                                      ("$var", `String "client");
                                                    ] );
                                                ( "resourceId",
                                                  `Assoc
                                                    [ ("$var", `String "r1") ]
                                                );
                                                ("version", `Int 1);
                                                ("payload", `Assoc []);
                                                ( "metadata",
                                                  `Assoc
                                                    [
                                                      ("sequenceNumber", `Int 1);
                                                    ] );
                                                ( "agent",
                                                  `Assoc
                                                    [
                                                      ("@type", `String "Person");
                                                      ( "@id",
                                                        `Assoc
                                                          [
                                                            ( "$var",
                                                              `String "client"
                                                            );
                                                          ] );
                                                    ] );
                                              ];
                                          ] );
                                      ("total", `Int 1);
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `List
                              [
                                `Assoc
                                  [
                                    ("id", `String "event-1");
                                    ("type", `String "mark:added");
                                    ( "timestamp",
                                      `String "2026-01-01T00:00:00.000Z" );
                                    ( "userId",
                                      `Assoc [ ("$var", `String "client") ] );
                                    ( "resourceId",
                                      `Assoc [ ("$var", `String "r1") ] );
                                    ("version", `Int 1);
                                    ("payload", `Assoc []);
                                    ( "metadata",
                                      `Assoc [ ("sequenceNumber", `Int 1) ] );
                                    ( "agent",
                                      `Assoc
                                        [
                                          ("@type", `String "Person");
                                          ( "@id",
                                            `Assoc
                                              [ ("$var", `String "client") ] );
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r2") ]);
                          ("channel", `String "mark:added");
                          ("sequence", `Int 1);
                          ("live", `Bool true);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 400) ];
              ] );
        ] );
    ( "conformance/sdk/live/job-across-drop.json",
      `Assoc
        [
          ( "about",
            `String
              "a job's end reaches the client that follows it as a passing \
               frame, which a dropped stream loses: the follower, hearing \
               nothing for jobSilenceMs, asks for the job's status and reports \
               the end it was not sent" );
          ( "source",
            `String
              "specs/src/client/timing.json jobSilenceMs, jobStatusPollMs; \
               contract/JOBS.md \194\167 job:status-requested" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "job:create";
                                `String "job:status-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                                ("jobSilenceMs", `Int 1500);
                                ("jobStatusPollMs", `Int 60000);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "markDelegate");
                    ( "with",
                      `Assoc
                        [
                          ("observer", `String "job");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "job:create");
                    ( "payload",
                      `Assoc
                        [
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                    ("as", `String "c1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:created");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("jobId", `String "job-1") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:report-progress");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("percentage", `Int 10);
                                ("progress", `Assoc [ ("percentage", `Int 10) ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "progress");
                                ("data", `Assoc [ ("percentage", `Int 10) ]);
                              ] );
                        ] );
                  ];
                `Assoc [ ("backend", `String "down") ];
                `Assoc [ ("state", `String "reconnecting") ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                              ] );
                        ] );
                  ];
                `Assoc [ ("backend", `String "up") ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("fetch", `String "job:status-requested");
                    ("payload", `Assoc [ ("jobId", `String "job-1") ]);
                    ("as", `String "s1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:status-result");
                          ("correlationId", `Assoc [ ("$var", `String "s1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("jobId", `String "job-1");
                                      ("type", `String "mark");
                                      ("status", `String "complete");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("result", `Assoc []);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "complete");
                                ( "data",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("jobId", `String "job-1");
                                      ("jobType", `String "mark");
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("completes", `String "job") ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/job-cancelled.json",
      `Assoc
        [
          ( "about",
            `String
              "a job somebody cancels: nothing announces a cancellation, so \
               its follower, hearing nothing for jobSilenceMs, asks for the \
               job's status, and a status of cancelled ends it, under the code \
               every SDK reports it by" );
          ( "source",
            `String
              "contract/JOBS.md \194\167 Following a job; \
               specs/src/client/timing.json jobSilenceMs, jobStatusPollMs; \
               specs/src/errors/codes.json job" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "job:create";
                                `String "job:status-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                                ("jobSilenceMs", `Int 500);
                                ("jobStatusPollMs", `Int 60000);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "markDelegate");
                    ( "with",
                      `Assoc
                        [
                          ("observer", `String "job");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "job:create");
                    ( "payload",
                      `Assoc
                        [
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                    ("as", `String "c1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:created");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("jobId", `String "job-1") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "job:status-requested");
                    ("payload", `Assoc [ ("jobId", `String "job-1") ]);
                    ("as", `String "s1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:status-result");
                          ("correlationId", `Assoc [ ("$var", `String "s1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("jobId", `String "job-1");
                                      ("type", `String "mark");
                                      ("status", `String "cancelled");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ( "completedAt",
                                        `String "2026-01-01T00:00:05.000Z" );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "failed");
                          ("error", `Assoc [ ("code", `String "job.cancelled") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/job-created.json",
      `Assoc
        [
          ( "about",
            `String
              "a follower names its job before anything else of it: the \
               queue's answer to job:create is its first event, ahead of a \
               frame of the job that reached the client before the reply did" );
          ("source", `String "contract/JOBS.md \194\167 Following a job");
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:create" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                                ("jobSilenceMs", `Int 60000);
                                ("jobStatusPollMs", `Int 60000);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "markDelegate");
                    ( "with",
                      `Assoc
                        [
                          ("observer", `String "job");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "job:create");
                    ( "payload",
                      `Assoc
                        [
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                    ("as", `String "c1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:report-progress");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("percentage", `Int 10);
                                ("progress", `Assoc [ ("percentage", `Int 10) ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:created");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("jobId", `String "job-1") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "created");
                                ("data", `Assoc [ ("jobId", `String "job-1") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "progress");
                                ("data", `Assoc [ ("percentage", `Int 10) ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "complete");
                                ( "data",
                                  `Assoc
                                    [
                                      ( "_userId",
                                        `Assoc [ ("$var", `String "_") ] );
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("jobId", `String "job-1");
                                      ("jobType", `String "mark");
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("completes", `String "job") ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/job-failed-unheard.json",
      `Assoc
        [
          ( "about",
            `String
              "a job that fails while nothing reaches the client that follows \
               it: the follower, hearing nothing for jobSilenceMs, asks for \
               the job's status, and a status of failed ends it as the frame \
               would have, under the code every SDK reports it by and with the \
               class the status states" );
          ( "source",
            `String
              "contract/JOBS.md \194\167 Following a job; \
               specs/src/client/timing.json jobSilenceMs, jobStatusPollMs; \
               specs/src/errors/codes.json job" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "job:create";
                                `String "job:status-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                                ("jobSilenceMs", `Int 500);
                                ("jobStatusPollMs", `Int 60000);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "markDelegate");
                    ( "with",
                      `Assoc
                        [
                          ("observer", `String "job");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "job:create");
                    ( "payload",
                      `Assoc
                        [
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                    ("as", `String "c1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:created");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("jobId", `String "job-1") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "job:status-requested");
                    ("payload", `Assoc [ ("jobId", `String "job-1") ]);
                    ("as", `String "s1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:status-result");
                          ("correlationId", `Assoc [ ("$var", `String "s1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("jobId", `String "job-1");
                                      ("type", `String "mark");
                                      ("status", `String "failed");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("error", `String "the worker gave up");
                                      ("failureClass", `String "withheld");
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "failed");
                          ( "error",
                            `Assoc
                              [
                                ("code", `String "job.failed");
                                ("failureClass", `String "withheld");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/job-failed.json",
      `Assoc
        [
          ( "about",
            `String
              "a job's failure reaches the client that follows it as a frame: \
               one the queue will try again is a setback the follower reports \
               and follows past, and it does not ask for the status of the \
               attempt that died however long the next takes to begin; one \
               that is final ends the follower as failed, under the code every \
               SDK reports it by and with the class its worker gave it" );
          ( "source",
            `String
              "contract/JOBS.md \194\167 Following a job; \
               specs/src/client/timing.json jobSilenceMs; \
               specs/src/errors/codes.json job" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "job:create";
                                `String "job:status-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                                ("jobSilenceMs", `Int 1000);
                                ("jobStatusPollMs", `Int 60000);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "markDelegate");
                    ( "with",
                      `Assoc
                        [
                          ("observer", `String "job");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "job:create");
                    ( "payload",
                      `Assoc
                        [
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                    ("as", `String "c1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:created");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("jobId", `String "job-1") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ("error", `String "the model did not answer");
                                ("willRetry", `Bool true);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "failed");
                                ( "data",
                                  `Assoc
                                    [
                                      ( "_userId",
                                        `Assoc [ ("$var", `String "_") ] );
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("jobId", `String "job-1");
                                      ("jobType", `String "mark");
                                      ("attempt", `Int 1);
                                      ( "error",
                                        `String "the model did not answer" );
                                      ("willRetry", `Bool true);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 2000) ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 2);
                                ("error", `String "the model did not answer");
                                ("failureClass", `String "deterministic");
                                ("willRetry", `Bool false);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "failed");
                          ( "error",
                            `Assoc
                              [
                                ("code", `String "job.failed");
                                ("failureClass", `String "deterministic");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/job-refused-completion.json",
      `Assoc
        [
          ( "about",
            `String
              "a job's completion that the follower's reading refuses is \
               reported as a refusal and is not taken for the end, nor for \
               word of the job: the follower, having heard nothing of the job \
               for jobSilenceMs, asks for its status and reports the end the \
               status states" );
          ( "source",
            `String
              "contract/JOBS.md \194\167 Following a job; \
               specs/src/client/timing.json jobSilenceMs, jobStatusPollMs; \
               specs/src/bus/frame-cases.json" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "job:create";
                                `String "job:status-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                                ("jobSilenceMs", `Int 1500);
                                ("jobStatusPollMs", `Int 60000);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "markDelegate");
                    ( "with",
                      `Assoc
                        [
                          ("observer", `String "job");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "job:create");
                    ( "payload",
                      `Assoc
                        [
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                    ("as", `String "c1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:created");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("jobId", `String "job-1") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "created");
                                ("data", `Assoc [ ("jobId", `String "job-1") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "carry");
                    ( "with",
                      `Assoc
                        [
                          ( "frame",
                            `Assoc
                              [
                                ("channel", `String "job:complete");
                                ( "payload",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("jobType", `String "mark");
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "refused");
                                ( "data",
                                  `Assoc
                                    [
                                      ("channel", `String "job:complete");
                                      ("member", `String "payload.jobId");
                                      ("reason", `String "lacks");
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "job:status-requested");
                    ("payload", `Assoc [ ("jobId", `String "job-1") ]);
                    ("as", `String "s1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:status-result");
                          ("correlationId", `Assoc [ ("$var", `String "s1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("jobId", `String "job-1");
                                      ("type", `String "mark");
                                      ("status", `String "complete");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("result", `Assoc []);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "complete");
                                ( "data",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("jobId", `String "job-1");
                                      ("jobType", `String "mark");
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("completes", `String "job") ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/job-refused-progress.json",
      `Assoc
        [
          ( "about",
            `String
              "a frame of a job's lifecycle that the follower's reading \
               refuses is reported, once the job has its id, as a refusal \
               naming the channel, the member and the reason, and the follower \
               goes on following: a later completion ends it" );
          ( "source",
            `String
              "contract/JOBS.md \194\167 Following a job; \
               specs/src/bus/frame-cases.json" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:create" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                                ("jobSilenceMs", `Int 60000);
                                ("jobStatusPollMs", `Int 60000);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "markDelegate");
                    ( "with",
                      `Assoc
                        [
                          ("observer", `String "job");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "job:create");
                    ( "payload",
                      `Assoc
                        [
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc [ ("motivation", `String "highlighting") ] );
                        ] );
                    ("as", `String "c1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:created");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("jobId", `String "job-1") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "created");
                                ("data", `Assoc [ ("jobId", `String "job-1") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "carry");
                    ( "with",
                      `Assoc
                        [
                          ( "frame",
                            `Assoc
                              [
                                ("channel", `String "job:report-progress");
                                ( "payload",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("jobType", `String "mark");
                                      ("percentage", `Int 10);
                                      ( "progress",
                                        `Assoc [ ("percentage", `Int 10) ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "refused");
                                ( "data",
                                  `Assoc
                                    [
                                      ("channel", `String "job:report-progress");
                                      ("member", `String "payload.jobId");
                                      ("reason", `String "lacks");
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "complete");
                                ( "data",
                                  `Assoc
                                    [
                                      ( "_userId",
                                        `Assoc [ ("$var", `String "_") ] );
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("jobId", `String "job-1");
                                      ("jobType", `String "mark");
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("completes", `String "job") ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/job-stalled.json",
      `Assoc
        [
          ( "about",
            `String
              "a generation that says nothing: its follower gives up on it \
               once its stall deadline has passed with nothing heard, asks for \
               that job to be cancelled, by its id and no other, and ends as \
               stalled under the code every SDK reports it by; a frame of the \
               job starts the deadline again, and the deadline the caller \
               stated is not sent to the knowledge base" );
          ( "source",
            `String
              "contract/JOBS.md \194\167 Following a job; \
               specs/src/errors/codes.json job" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "params",
                            `Assoc
                              [
                                ("title", `String "A summary");
                                ("storageUri", `String "file://a-summary.md");
                                ( "context",
                                  `Assoc
                                    [
                                      ( "focus",
                                        `Assoc
                                          [
                                            ("kind", `String "resource");
                                            ( "resource",
                                              `Assoc
                                                [
                                                  ( "@context",
                                                    `String
                                                      "https://schema.org/" );
                                                  ("@id", `String "res-one");
                                                  ("name", `String "one");
                                                  ("representations", `List []);
                                                ] );
                                          ] );
                                      ( "graph",
                                        `Assoc
                                          [
                                            ("nodes", `List []);
                                            ("edges", `List []);
                                          ] );
                                      ("metadata", `Assoc []);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "job:create";
                                `String "job:status-requested";
                                `String "job:cancel-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                                ("jobSilenceMs", `Int 60000);
                                ("jobStatusPollMs", `Int 60000);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "yieldDelegate");
                    ( "with",
                      `Assoc
                        [
                          ("observer", `String "job");
                          ("params", `Assoc [ ("$var", `String "params") ]);
                          ("stallDeadlineMs", `Int 2000);
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "job:create");
                    ( "payload",
                      `Assoc
                        [
                          ("jobType", `String "yield");
                          ("params", `Assoc [ ("$var", `String "params") ]);
                        ] );
                    ("as", `String "c1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:created");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("jobId", `String "job-1") ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 1200) ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:report-progress");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `String "res-one");
                                ("jobId", `String "job-1");
                                ("jobType", `String "yield");
                                ("percentage", `Int 10);
                                ("progress", `Assoc [ ("percentage", `Int 10) ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("kind", `String "progress");
                                ("data", `Assoc [ ("percentage", `Int 10) ]);
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 1200) ];
                `Assoc
                  [
                    ("fetch", `String "job:cancel-requested");
                    ("payload", `Assoc [ ("jobId", `String "job-1") ]);
                    ("as", `String "k1");
                  ];
                `Assoc
                  [
                    ("reaches", `String "job");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "failed");
                          ("error", `Assoc [ ("code", `String "job.stalled") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:cancel-ok");
                          ("correlationId", `Assoc [ ("$var", `String "k1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("cancelled", `Bool true) ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/keys-are-independent.json",
      `Assoc
        [
          ( "about",
            `String
              "one key failing leaves another untouched: each has its own \
               requests, its own retry and its own state (B10)" );
          ("source", `String "contract/CACHE-SEMANTICS.md B10");
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "two",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "two");
                                ("name", `String "two");
                                ("representations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r2") ]);
                        ] );
                    ("as", `String "b");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r2") ]) ] );
                    ("as", `String "g1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-failed");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc [ ("message", `String "it went wrong") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f2");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-failed");
                          ("correlationId", `Assoc [ ("$var", `String "f2") ]);
                          ( "payload",
                            `Assoc [ ("message", `String "it went wrong") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "failed");
                          ("error", `Assoc [ ("code", `String "bus.rejected") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("holds", `String "b");
                    ("state", `Assoc [ ("status", `String "pending") ]);
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "g1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "two") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "b");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "two") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("holds", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "failed");
                          ("error", `Assoc [ ("code", `String "bus.rejected") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/missed-while-down.json",
      `Assoc
        [
          ( "about",
            `String
              "what every client hears is lost while the stream is down, so a \
               client whose stream reopens after a drop asks again for what \
               those events feed and it holds: its lists of resources, the \
               resources themselves, the entity types and the tag schemas. \
               What a scope's own events feed it does not ask for, and a \
               stream handed over for a changed subscription costs no request \
               at all (B13)" );
          ( "source",
            `String
              "contract/CACHE-SEMANTICS.md B13; specs/src/client/refresh.json \
               reopened" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "one",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "one");
                                ("name", `String "one");
                                ("representations", `List []);
                              ] );
                          ( "two",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "two");
                                ("name", `String "two");
                                ("representations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("observe", `Assoc [ ("query", `String "resources") ]);
                    ("as", `String "list");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resources-requested");
                    ("payload", `Assoc []);
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resources-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("resources", `List []);
                                      ("total", `Int 0);
                                      ("offset", `Int 0);
                                      ("limit", `Int 100);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "list");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ("resources", `List []);
                                ("total", `Int 0);
                                ("offset", `Int 0);
                                ("limit", `Int 100);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("observe", `Assoc [ ("query", `String "entityTypes") ]);
                    ("as", `String "types");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:entity-types-requested");
                    ("as", `String "f2");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:entity-types-result");
                          ("correlationId", `Assoc [ ("$var", `String "f2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("entityTypes", `List [ `String "Person" ]);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "types");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `List [ `String "Person" ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("observe", `Assoc [ ("query", `String "tagSchemas") ]);
                    ("as", `String "schemas");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:tag-schemas-requested");
                    ("as", `String "f3");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:tag-schemas-result");
                          ("correlationId", `Assoc [ ("$var", `String "f3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("tagSchemas", `List []) ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "schemas");
                    ( "state",
                      `Assoc
                        [ ("status", `String "ready"); ("value", `List []) ] );
                  ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "res");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f4");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f4") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "one") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "res");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "events");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "marks");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:events-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f5");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:events-result");
                          ("correlationId", `Assoc [ ("$var", `String "f5") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("events", `List []);
                                      ("total", `Int 0);
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "marks");
                    ( "state",
                      `Assoc
                        [ ("status", `String "ready"); ("value", `List []) ] );
                  ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r1") ] ]) ];
                `Assoc [ ("backend", `String "down") ];
                `Assoc [ ("state", `String "reconnecting") ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r2") ]);
                          ("channel", `String "yield:created");
                          ("sequence", `Int 1);
                          ("live", `Bool true);
                          ("unscoped", `Bool true);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r2") ]);
                          ("channel", `String "frame:entity-type-added");
                          ("sequence", `Int 2);
                          ("live", `Bool true);
                          ("unscoped", `Bool true);
                        ] );
                  ];
                `Assoc [ ("backend", `String "up") ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "fetches",
                      `List
                        [
                          `Assoc
                            [
                              ("fetch", `String "browse:resources-requested");
                              ("payload", `Assoc []);
                              ("as", `String "g1");
                            ];
                          `Assoc
                            [
                              ("fetch", `String "browse:entity-types-requested");
                              ("as", `String "g2");
                            ];
                          `Assoc
                            [
                              ("fetch", `String "browse:tag-schemas-requested");
                              ("as", `String "g3");
                            ];
                          `Assoc
                            [
                              ("fetch", `String "browse:resource-requested");
                              ( "payload",
                                `Assoc
                                  [
                                    ( "resourceId",
                                      `Assoc [ ("$var", `String "r1") ] );
                                  ] );
                              ("as", `String "g4");
                            ];
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resources-result");
                          ("correlationId", `Assoc [ ("$var", `String "g1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resources",
                                        `List
                                          [ `Assoc [ ("$var", `String "two") ] ]
                                      );
                                      ("total", `Int 1);
                                      ("offset", `Int 0);
                                      ("limit", `Int 100);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:entity-types-result");
                          ("correlationId", `Assoc [ ("$var", `String "g2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "entityTypes",
                                        `List
                                          [ `String "Person"; `String "Place" ]
                                      );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:tag-schemas-result");
                          ("correlationId", `Assoc [ ("$var", `String "g3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("tagSchemas", `List []) ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "g4") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "one") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "list");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ( "resources",
                                  `List [ `Assoc [ ("$var", `String "two") ] ]
                                );
                                ("total", `Int 1);
                                ("offset", `Int 0);
                                ("limit", `Int 100);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "types");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `List [ `String "Person"; `String "Place" ]);
                        ] );
                  ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r1") ] ]) ];
                `Assoc [ ("quiet", `Int 400) ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "events");
                          ("resource", `Assoc [ ("$var", `String "r2") ]);
                        ] );
                    ("as", `String "others");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:events-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r2") ]) ] );
                    ("as", `String "h1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:events-result");
                          ("correlationId", `Assoc [ ("$var", `String "h1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("events", `List []);
                                      ("total", `Int 0);
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r2") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "others");
                    ( "state",
                      `Assoc
                        [ ("status", `String "ready"); ("value", `List []) ] );
                  ];
                `Assoc
                  [
                    ( "scopes",
                      `List
                        [
                          `Assoc [ ("$var", `String "r1") ];
                          `Assoc [ ("$var", `String "r2") ];
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 400) ];
                `Assoc
                  [
                    ("holds", `String "marks");
                    ( "state",
                      `Assoc
                        [ ("status", `String "ready"); ("value", `List []) ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/live/patch-while-fetching.json",
      `Assoc
        [
          ( "about",
            `String
              "an event that carries an annotation, heard while its resource's \
               annotation list is first asked for, is patched into what that \
               request answers: neither the answer nor the event is lost, and \
               nothing more is asked (B13b)" );
          ( "source",
            `String
              "contract/CACHE-SEMANTICS.md B13b; specs/src/client/refresh.json \
               mark:body-updated" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "original",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `Assoc [ ("$var", `String "a1") ]);
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                          ( "updated",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `Assoc [ ("$var", `String "a1") ]);
                                ("motivation", `String "commenting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                          ( "added",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `Assoc [ ("$var", `String "a2") ]);
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "annotations");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ( "annotations",
                            `Assoc
                              [
                                ( "annotations",
                                  `List
                                    [ `Assoc [ ("$var", `String "original") ] ]
                                );
                                ("total", `Int 1);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "annotation");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("annotation", `Assoc [ ("$var", `String "a1") ]);
                        ] );
                    ("as", `String "mark");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:annotation-requested");
                    ( "payload",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ("annotationId", `Assoc [ ("$var", `String "a1") ]);
                        ] );
                    ("as", `String "d1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:annotation-result");
                          ("correlationId", `Assoc [ ("$var", `String "d1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "annotation",
                                        `Assoc [ ("$var", `String "original") ]
                                      );
                                      ("resource", `Null);
                                      ("resolvedResource", `Null);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "mark");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "original") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "hold");
                    ( "with",
                      `Assoc
                        [ ("wire", `String "GET /resources/{id}/annotations") ]
                    );
                  ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "annotations");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "marks");
                  ];
                `Assoc
                  [
                    ("holds", `String "marks");
                    ("state", `Assoc [ ("status", `String "pending") ]);
                  ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r1") ] ]) ];
                `Assoc
                  [
                    ("backend", `String "annotations");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ( "annotations",
                            `Assoc
                              [
                                ( "annotations",
                                  `List
                                    [
                                      `Assoc [ ("$var", `String "original") ];
                                      `Assoc [ ("$var", `String "added") ];
                                    ] );
                                ("total", `Int 2);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:body-updated");
                          ("sequence", `Int 1);
                          ("live", `Bool true);
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "a1") ] );
                                ("operations", `List []);
                              ] );
                          ( "enriched",
                            `Assoc
                              [
                                ( "annotation",
                                  `Assoc [ ("$var", `String "updated") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "mark");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "updated") ]);
                        ] );
                  ];
                `Assoc [ ("backend", `String "release") ];
                `Assoc
                  [
                    ("fetch", `String "GET /resources/{id}/annotations");
                    ( "params",
                      `Assoc [ ("id", `Assoc [ ("$var", `String "r1") ]) ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "marks");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `List
                              [
                                `Assoc [ ("$var", `String "updated") ];
                                `Assoc [ ("$var", `String "added") ];
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ("holds", `String "marks");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `List
                              [
                                `Assoc [ ("$var", `String "updated") ];
                                `Assoc [ ("$var", `String "added") ];
                              ] );
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/live/reconnect.json",
      `Assoc
        [
          ( "about",
            `String
              "a stream that drops and reopens costs no request for what a \
               scope's own events feed: they are replayed from where the \
               client left off, and what it observes keeps its value (B13)" );
          ("source", `String "contract/CACHE-SEMANTICS.md B13");
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "events");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:events-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:events-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("events", `List []);
                                      ("total", `Int 0);
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [ ("status", `String "ready"); ("value", `List []) ] );
                  ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r1") ] ]) ];
                `Assoc [ ("backend", `String "cut") ];
                `Assoc [ ("state", `String "reconnecting") ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r1") ] ]) ];
                `Assoc [ ("quiet", `Int 400) ];
                `Assoc
                  [
                    ("holds", `String "a");
                    ( "state",
                      `Assoc
                        [ ("status", `String "ready"); ("value", `List []) ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/live/refresh-failure-keeps-value.json",
      `Assoc
        [
          ( "about",
            `String
              "a refresh that fails, and fails again on its one retry, leaves \
               the observer holding the value it had: a key with a value is \
               never failed (B6, B14)" );
          ("source", `String "contract/CACHE-SEMANTICS.md B6, B14");
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "events");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:events-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:events-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("events", `List []);
                                      ("total", `Int 0);
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [ ("status", `String "ready"); ("value", `List []) ] );
                  ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r1") ] ]) ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:added");
                          ("sequence", `Int 1);
                          ("live", `Bool true);
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:events-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f2");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:events-failed");
                          ("correlationId", `Assoc [ ("$var", `String "f2") ]);
                          ( "payload",
                            `Assoc [ ("message", `String "it went wrong") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:events-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f3");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:events-failed");
                          ("correlationId", `Assoc [ ("$var", `String "f3") ]);
                          ( "payload",
                            `Assoc [ ("message", `String "it went wrong") ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ("holds", `String "a");
                    ( "state",
                      `Assoc
                        [ ("status", `String "ready"); ("value", `List []) ] );
                  ];
              ] );
        ] );
    ( "conformance/sdk/live/rehydration.json",
      `Assoc
        [
          ( "about",
            `String
              "a client that persists its cache gives a returning observer the \
               value it had at once, never pending, and asks once more to make \
               sure of it (B17, B18)" );
          ("source", `String "contract/CACHE-SEMANTICS.md B17, B18");
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "one",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "one");
                                ("name", `String "one");
                                ("representations", `List []);
                              ] );
                          ( "two",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "two");
                                ("name", `String "two");
                                ("representations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                          ("persist", `Bool true);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "one") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc [ ("driver", `String "close") ];
                `Assoc [ ("completes", `String "a") ];
                `Assoc [ ("state", `String "closed") ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                          ("persist", `Bool true);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "b");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f2");
                  ];
                `Assoc
                  [
                    ("holds", `String "b");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "two") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "b");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "two") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/removed.json",
      `Assoc
        [
          ( "about",
            `String
              "an event saying an annotation is gone ends it: its observer is \
               told it is not found, with no request made; an observer \
               arriving later asks, and the service tells every observer the \
               same (B13a)" );
          ( "source",
            `String
              "contract/CACHE-SEMANTICS.md B13a; specs/src/client/refresh.json \
               mark:removed" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "annotation");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("annotation", `Assoc [ ("$var", `String "a1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:annotation-requested");
                    ( "payload",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ("annotationId", `Assoc [ ("$var", `String "a1") ]);
                        ] );
                    ("as", `String "d1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:annotation-result");
                          ("correlationId", `Assoc [ ("$var", `String "d1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "annotation",
                                        `Assoc
                                          [
                                            ( "@context",
                                              `String
                                                "http://www.w3.org/ns/anno.jsonld"
                                            );
                                            ("type", `String "Annotation");
                                            ( "id",
                                              `Assoc [ ("$var", `String "a1") ]
                                            );
                                            ( "motivation",
                                              `String "highlighting" );
                                            ( "target",
                                              `Assoc
                                                [
                                                  ( "source",
                                                    `Assoc
                                                      [ ("$var", `String "r1") ]
                                                  );
                                                ] );
                                            ( "created",
                                              `String "2026-01-01T00:00:00.000Z"
                                            );
                                          ] );
                                      ("resource", `Null);
                                      ("resolvedResource", `Null);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `Assoc [ ("$var", `String "a1") ]);
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r1") ] ]) ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:removed");
                          ("sequence", `Int 1);
                          ("live", `Bool true);
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "a1") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "failed");
                          ("error", `Assoc [ ("code", `String "bus.not-found") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "annotation");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("annotation", `Assoc [ ("$var", `String "a1") ]);
                        ] );
                    ("as", `String "b");
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ("state", `Assoc [ ("status", `String "pending") ]);
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:annotation-requested");
                    ( "payload",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ("annotationId", `Assoc [ ("$var", `String "a1") ]);
                        ] );
                    ("as", `String "d2");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:annotation-failed");
                          ("correlationId", `Assoc [ ("$var", `String "d2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "no such annotation");
                                ("code", `String "not-found");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:annotation-requested");
                    ( "payload",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ("annotationId", `Assoc [ ("$var", `String "a1") ]);
                        ] );
                    ("as", `String "d3");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:annotation-failed");
                          ("correlationId", `Assoc [ ("$var", `String "d3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "no such annotation");
                                ("code", `String "not-found");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "failed");
                          ("error", `Assoc [ ("code", `String "bus.not-found") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "b");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "failed");
                          ("error", `Assoc [ ("code", `String "bus.not-found") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/retry-once.json",
      `Assoc
        [
          ( "about",
            `String
              "a request that fails is made once more, and no more; the \
               observer waits through both and sees the value the second is \
               answered with (B14)" );
          ("source", `String "contract/CACHE-SEMANTICS.md B14");
          ("tier", `String "fleet");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "one",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "one");
                                ("name", `String "one");
                                ("representations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-failed");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc [ ("message", `String "it went wrong") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f2");
                  ];
                `Assoc
                  [
                    ("holds", `String "a");
                    ("state", `Assoc [ ("status", `String "pending") ]);
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "one") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/scope-by-observation.json",
      `Assoc
        [
          ( "about",
            `String
              "a resource's scope is on the stream while anything of that \
               resource is observed: it joins with the first observer, stays \
               while one remains, and leaves with the last" );
          ( "source",
            `String
              "contract/CACHE-SEMANTICS.md \194\167 Bus-event-driven \
               invalidation; contract/TRANSPORT-CONTRACT.md \194\167 Scopes" );
          ("tier", `String "fleet");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "one",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "one");
                                ("name", `String "one");
                                ("representations", `List []);
                              ] );
                          ( "two",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "two");
                                ("name", `String "two");
                                ("representations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "one") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r1") ] ]) ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "events");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "b");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:events-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f2");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:events-result");
                          ("correlationId", `Assoc [ ("$var", `String "f2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("events", `List []);
                                      ("total", `Int 0);
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "b");
                    ( "state",
                      `Assoc
                        [ ("status", `String "ready"); ("value", `List []) ] );
                  ];
                `Assoc [ ("leave", `String "a") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r2") ]);
                        ] );
                    ("as", `String "c");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r2") ]) ] );
                    ("as", `String "f3");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "two") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "scopes",
                      `List
                        [
                          `Assoc [ ("$var", `String "r1") ];
                          `Assoc [ ("$var", `String "r2") ];
                        ] );
                  ];
                `Assoc [ ("leave", `String "b") ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r2") ] ]) ];
                `Assoc [ ("leave", `String "c") ];
                `Assoc [ ("scopes", `List []) ];
              ] );
        ] );
    ( "conformance/sdk/live/second-observation.json",
      `Assoc
        [
          ( "about",
            `String
              "an observer arriving at a key that has its value is given it at \
               once, and costs no request (B2)" );
          ("source", `String "contract/CACHE-SEMANTICS.md B2");
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "one",
                            `Assoc
                              [
                                ("@context", `String "https://schema.org/");
                                ("@id", `String "one");
                                ("name", `String "one");
                                ("representations", `List []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:resource-requested");
                    ( "payload",
                      `Assoc
                        [ ("resourceId", `Assoc [ ("$var", `String "r1") ]) ] );
                    ("as", `String "f1");
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:resource-result");
                          ("correlationId", `Assoc [ ("$var", `String "f1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "resource",
                                        `Assoc [ ("$var", `String "one") ] );
                                      ("lastSequence", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "resource");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                        ] );
                    ("as", `String "b");
                  ];
                `Assoc
                  [
                    ("holds", `String "b");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ("value", `Assoc [ ("$var", `String "one") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/sdk/live/write-while-fetching.json",
      `Assoc
        [
          ( "about",
            `String
              "an event that carries an annotation writes it while the \
               annotation's first request is unanswered, and that request is \
               let go of: its answer, coming later, is not written, and \
               nothing more is asked (B13b, B9)" );
          ( "source",
            `String
              "contract/CACHE-SEMANTICS.md B13b; specs/src/client/refresh.json \
               mark:body-updated" );
          ("tier", `String "parity");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "browse:resource-requested";
                                `String "browse:annotation-requested";
                                `String "browse:events-requested";
                                `String "gather:referenced-by-requested";
                                `String "browse:resources-requested";
                                `String "browse:entity-types-requested";
                                `String "browse:tag-schemas-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("busRequestTimeoutMs", `Int 5000);
                                ("invalidationWindowMs", `Int 100);
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ( "observe",
                      `Assoc
                        [
                          ("query", `String "annotation");
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("annotation", `Assoc [ ("$var", `String "a1") ]);
                        ] );
                    ("as", `String "a");
                  ];
                `Assoc
                  [
                    ("fetch", `String "browse:annotation-requested");
                    ( "payload",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ("annotationId", `Assoc [ ("$var", `String "a1") ]);
                        ] );
                    ("as", `String "d1");
                  ];
                `Assoc
                  [ ("scopes", `List [ `Assoc [ ("$var", `String "r1") ] ]) ];
                `Assoc
                  [
                    ("backend", `String "record");
                    ( "with",
                      `Assoc
                        [
                          ("resource", `Assoc [ ("$var", `String "r1") ]);
                          ("channel", `String "mark:body-updated");
                          ("sequence", `Int 1);
                          ("live", `Bool true);
                          ( "payload",
                            `Assoc
                              [
                                ( "annotationId",
                                  `Assoc [ ("$var", `String "a1") ] );
                                ("operations", `List []);
                              ] );
                          ( "enriched",
                            `Assoc
                              [
                                ( "annotation",
                                  `Assoc
                                    [
                                      ( "@context",
                                        `String
                                          "http://www.w3.org/ns/anno.jsonld" );
                                      ("type", `String "Annotation");
                                      ("id", `Assoc [ ("$var", `String "a1") ]);
                                      ("motivation", `String "commenting");
                                      ( "target",
                                        `Assoc
                                          [
                                            ( "source",
                                              `Assoc [ ("$var", `String "r1") ]
                                            );
                                          ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("reaches", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `Assoc [ ("$var", `String "a1") ]);
                                ("motivation", `String "commenting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:annotation-result");
                          ("correlationId", `Assoc [ ("$var", `String "d1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "annotation",
                                        `Assoc
                                          [
                                            ( "@context",
                                              `String
                                                "http://www.w3.org/ns/anno.jsonld"
                                            );
                                            ("type", `String "Annotation");
                                            ( "id",
                                              `Assoc [ ("$var", `String "a1") ]
                                            );
                                            ( "motivation",
                                              `String "highlighting" );
                                            ( "target",
                                              `Assoc
                                                [
                                                  ( "source",
                                                    `Assoc
                                                      [ ("$var", `String "r1") ]
                                                  );
                                                ] );
                                            ( "created",
                                              `String "2026-01-01T00:00:00.000Z"
                                            );
                                          ] );
                                      ("resource", `Null);
                                      ("resolvedResource", `Null);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ("holds", `String "a");
                    ( "state",
                      `Assoc
                        [
                          ("status", `String "ready");
                          ( "value",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `Assoc [ ("$var", `String "a1") ]);
                                ("motivation", `String "commenting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
              ] );
        ] );
    ( "conformance/worker/cases/anchored-job.json",
      `Assoc
        [
          ( "about",
            `String
              "a job anchored to an annotation, a yield job whose context is \
               focused on one, names that annotation as annotationId on each \
               lifecycle message it sends: its job:start, its progress and its \
               settling" );
          ( "source",
            `String "contract/WORKER-CONTRACT.md \194\167 The lifecycle" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List [ `Assoc [ ("jobType", `String "yield") ] ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "anchor",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `String "ann-7");
                                ("motivation", `String "linking");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ( "selector",
                                        `Assoc
                                          [
                                            ("type", `String "TextQuoteSelector");
                                            ( "exact",
                                              `String
                                                "the words the reference is on"
                                            );
                                          ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("title", `String "The reference, written out");
                                ( "storageUri",
                                  `String "file://generated/anchored.md" );
                                ( "context",
                                  `Assoc
                                    [
                                      ( "focus",
                                        `Assoc
                                          [
                                            ("kind", `String "annotation");
                                            ( "annotation",
                                              `Assoc
                                                [ ("$var", `String "anchor") ]
                                            );
                                            ( "sourceResource",
                                              `Assoc
                                                [
                                                  ( "@context",
                                                    `String
                                                      "https://schema.org/" );
                                                  ( "@id",
                                                    `Assoc
                                                      [ ("$var", `String "r1") ]
                                                  );
                                                  ("name", `String "one");
                                                  ("representations", `List []);
                                                ] );
                                          ] );
                                      ( "graph",
                                        `Assoc
                                          [
                                            ("nodes", `List []);
                                            ("edges", `List []);
                                          ] );
                                      ("metadata", `Assoc []);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "yield");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ("params", `Assoc [ ("$var", `String "params") ]);
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "yield");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ("params", `Assoc [ ("$var", `String "params") ]);
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "yield");
                                ("annotationId", `String "ann-7");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "progress");
                    ("with", `Assoc [ ("percentage", `Int 40) ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:report-progress");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "yield");
                                ("annotationId", `String "ann-7");
                                ("attempt", `Int 1);
                                ("percentage", `Int 40);
                                ( "progress",
                                  `Assoc
                                    [
                                      ("percentage", `Int 40);
                                      ("annotationId", `String "ann-7");
                                    ] );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "fail");
                    ( "with",
                      `Assoc
                        [
                          ("error", `String "the model timed out");
                          ("failureClass", `String "transient");
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "yield");
                                ("annotationId", `String "ann-7");
                                ("attempt", `Int 1);
                                ("error", `String "the model timed out");
                                ("failureClass", `String "transient");
                                ("willRetry", `Bool true);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/announcement-while-held.json",
      `Assoc
        [
          ( "about",
            `String
              "an announcement that arrives while a job is held causes no \
               claim; the worker claims when it settles" );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Claiming");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:queued");
                          ( "payload",
                            `Assoc
                              [
                                ("jobId", `String "job-9");
                                ("jobType", `String "mark");
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("userId", `Assoc [ ("$var", `String "client") ]);
                                ( "params",
                                  `Assoc
                                    [ ("motivation", `String "highlighting") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ("driver", `String "complete");
                    ( "with",
                      `Assoc
                        [
                          ( "result",
                            `Assoc [ ("found", `Int 0); ("persisted", `Int 0) ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "result",
                                  `Assoc
                                    [ ("found", `Int 0); ("persisted", `Int 0) ]
                                );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/cancel.json",
      `Assoc
        [
          ( "about",
            `String
              "a cancellation that names the held job is signalled to the \
               work, and the worker settles with a cancel carrying the units \
               it finished; one that names another job is ignored" );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Cancellation");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:cancel-requested");
                          ("payload", `Assoc [ ("jobId", `String "job-7") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:cancel-requested");
                          ("payload", `Assoc [ ("jobId", `String "job-1") ]);
                        ] );
                  ];
                `Assoc [ ("signalled", `String "job-1") ];
                `Assoc
                  [
                    ("driver", `String "cancel");
                    ( "with",
                      `Assoc [ ("completedUnits", `List [ `String "Person" ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:cancel");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("completedUnits", `List [ `String "Person" ]);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/checkpoint-read.json",
      `Assoc
        [
          ( "about",
            `String
              "a claimed record's finished units and cursors are the \
               checkpoint earlier attempts left, a finished unit's cursor \
               among them, and a worker holds them as the record states them" );
          ( "source",
            `String "contract/WORKER-CONTRACT.md \194\167 The claimed record" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "cursors",
                            `Assoc
                              [
                                ( "Person",
                                  `Assoc
                                    [
                                      ("next", `Int 5000);
                                      ("size", `Int 900);
                                      ("found", `Int 9);
                                      ("emitted", `Int 7);
                                      ("errors", `Int 2);
                                    ] );
                                ( "Place",
                                  `Assoc
                                    [
                                      ("next", `Int 1200);
                                      ("size", `Int 800);
                                      ("found", `Int 4);
                                      ("emitted", `Int 3);
                                      ("errors", `Int 1);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 2);
                                      ("maxRetries", `Int 3);
                                      ( "completedUnits",
                                        `List [ `String "Person" ] );
                                      ( "unitCursors",
                                        `Assoc [ ("$var", `String "cursors") ]
                                      );
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List [ `String "Person" ]);
                          ("unitCursors", `Assoc [ ("$var", `String "cursors") ]);
                          ("retryCount", `Int 2);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/claim-on-announcement.json",
      `Assoc
        [
          ( "about",
            `String
              "an announcement that matches what a worker accepts makes an \
               idle worker claim, and one that matches none of it does not" );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Claiming");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:queued");
                          ( "payload",
                            `Assoc
                              [
                                ("jobId", `String "job-8");
                                ("jobType", `String "mark");
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("userId", `Assoc [ ("$var", `String "client") ]);
                                ( "params",
                                  `Assoc
                                    [
                                      ("motivation", `String "tagging");
                                      ("schemaId", `String "irac");
                                      ("categories", `List [ `String "Issue" ]);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:queued");
                          ( "payload",
                            `Assoc
                              [
                                ("jobId", `String "job-9");
                                ("jobType", `String "mark");
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("userId", `Assoc [ ("$var", `String "client") ]);
                                ( "params",
                                  `Assoc
                                    [ ("motivation", `String "highlighting") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/claim-on-refused-announcement.json",
      `Assoc
        [
          ( "about",
            `String
              "an announcement the worker's transport refuses is still one \
               received: it is stamped as heard, and, since no filter can be \
               compared with what cannot be read, it wakes the worker as a \
               matching one would, a claim when it holds nothing and one more \
               claim when it arrives while a claim is in flight" );
          ( "source",
            `String
              "contract/WORKER-CONTRACT.md \194\167 Claiming, \194\167 \
               Liveness; specs/src/bus/frame-cases.json" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "vitals");
                    ( "returns",
                      `Assoc
                        [
                          ("lastQueuedEventAt", `Null);
                          ("lastClaimAt", `Null);
                          ("lastFinishedAt", `Null);
                          ("lastActivityAt", `Null);
                          ("activeJob", `Null);
                          ("jobsCompleted", `Int 0);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "carry");
                    ( "with",
                      `Assoc
                        [
                          ( "frame",
                            `Assoc
                              [
                                ("channel", `String "job:queued");
                                ("payload", `String "job-8");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "vitals");
                    ( "returns",
                      `Assoc
                        [
                          ( "lastQueuedEventAt",
                            `Assoc [ ("$var", `String "heard") ] );
                          ("lastClaimAt", `Null);
                          ("lastFinishedAt", `Null);
                          ("lastActivityAt", `Null);
                          ("activeJob", `Null);
                          ("jobsCompleted", `Int 0);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "carry");
                    ( "with",
                      `Assoc
                        [
                          ( "frame",
                            `Assoc
                              [
                                ("channel", `String "job:queued");
                                ("payload", `String "job-9");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/worker/cases/claim-on-reopen.json",
      `Assoc
        [
          ( "about",
            `String "a worker whose stream drops claims when it is open again"
          );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Claiming");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("backend", `String "cut") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe"); ("status", `Int 200);
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/claim-on-start.json",
      `Assoc
        [
          ( "about",
            `String
              "a worker's stream names its claim's replies and the two \
               broadcasts it reads; once the stream is open it claims, with \
               what it accepts, and holds the job it is handed as the record \
               states it" );
          ( "source",
            `String
              "contract/WORKER-CONTRACT.md \194\167 The stream, \194\167 \
               Claiming, \194\167 The claimed record" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                                `Assoc [ ("jobType", `String "yield") ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 1);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                      ("density", `Int 3);
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                                ("density", `Int 3);
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 1);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/claim-timeout.json",
      `Assoc
        [
          ( "about",
            `String
              "a claim nobody answers is given up after the claim's timeout \
               and reported as a refusal; the worker claims again at its next \
               idle moment" );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Claiming");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("jobClaimTimeoutMs", `Int 300);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [ ("refused", `Assoc [ ("code", `String "bus.timeout") ]) ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:queued");
                          ( "payload",
                            `Assoc
                              [
                                ("jobId", `String "job-9");
                                ("jobType", `String "mark");
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("userId", `Assoc [ ("$var", `String "client") ]);
                                ( "params",
                                  `Assoc
                                    [ ("motivation", `String "highlighting") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/commit-ack-lost.json",
      `Assoc
        [
          ( "about",
            `String
              "when no acknowledgement arrives, the worker asks whether the \
               batch's last annotation is on the resource; answered with it, \
               the commit is established, and the job's completion says it was \
               established by asking" );
          ( "source",
            `String
              "contract/WORKER-CONTRACT.md \194\167 Committing annotations" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "first",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `String "ann-1");
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ( "selector",
                                        `Assoc
                                          [
                                            ("type", `String "TextQuoteSelector");
                                            ( "exact",
                                              `String
                                                "the words of annotation 1" );
                                          ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "last",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `String "ann-2");
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ( "selector",
                                        `Assoc
                                          [
                                            ("type", `String "TextQuoteSelector");
                                            ( "exact",
                                              `String
                                                "the words of annotation 2" );
                                          ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "job:claim";
                                `String "mark:commit";
                                `String "browse:annotation-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("commits", `Bool true);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("markCommitTimeoutMs", `Int 300);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:annotation-failed";
                                `String "browse:annotation-result";
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                                `String "mark:commit-failed";
                                `String "mark:commit-ok";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "commit");
                    ( "with",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "annotations",
                            `List
                              [
                                `Assoc [ ("$var", `String "first") ];
                                `Assoc [ ("$var", `String "last") ];
                              ] );
                        ] );
                    ("as", `String "commit");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "mark:commit");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ( "annotations",
                                  `List
                                    [
                                      `Assoc [ ("$var", `String "first") ];
                                      `Assoc [ ("$var", `String "last") ];
                                    ] );
                                ("jobId", `String "job-1");
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "m1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:annotation-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("annotationId", `String "ann-2");
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "p1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:annotation-result");
                          ("correlationId", `Assoc [ ("$var", `String "p1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ( "annotation",
                                        `Assoc [ ("$var", `String "last") ] );
                                      ("resource", `Null);
                                      ("resolvedResource", `Null);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("settles", `String "commit"); ("returns", `Null) ];
                `Assoc
                  [
                    ("driver", `String "complete");
                    ( "with",
                      `Assoc
                        [
                          ( "result",
                            `Assoc [ ("found", `Int 2); ("persisted", `Int 2) ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "result",
                                  `Assoc
                                    [ ("found", `Int 2); ("persisted", `Int 2) ]
                                );
                                ("durability", `String "probe-confirmed");
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/commit-acknowledged.json",
      `Assoc
        [
          ( "about",
            `String
              "a held job commits a batch, citing itself, and the commit is \
               established when the record acknowledges it and not before; the \
               job's completion says its commits were acknowledged" );
          ( "source",
            `String
              "contract/WORKER-CONTRACT.md \194\167 Committing annotations" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "first",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `String "ann-1");
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ( "selector",
                                        `Assoc
                                          [
                                            ("type", `String "TextQuoteSelector");
                                            ( "exact",
                                              `String
                                                "the words of annotation 1" );
                                          ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "last",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `String "ann-2");
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ( "selector",
                                        `Assoc
                                          [
                                            ("type", `String "TextQuoteSelector");
                                            ( "exact",
                                              `String
                                                "the words of annotation 2" );
                                          ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "job:claim"; `String "mark:commit" ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("commits", `Bool true);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:annotation-failed";
                                `String "browse:annotation-result";
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                                `String "mark:commit-failed";
                                `String "mark:commit-ok";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "commit");
                    ( "with",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "annotations",
                            `List
                              [
                                `Assoc [ ("$var", `String "first") ];
                                `Assoc [ ("$var", `String "last") ];
                              ] );
                        ] );
                    ("as", `String "commit");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "mark:commit");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ( "annotations",
                                  `List
                                    [
                                      `Assoc [ ("$var", `String "first") ];
                                      `Assoc [ ("$var", `String "last") ];
                                    ] );
                                ("jobId", `String "job-1");
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "m1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 150) ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "mark:commit-ok");
                          ("correlationId", `Assoc [ ("$var", `String "m1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("persisted", `Int 2);
                                      ( "annotationIds",
                                        `List
                                          [ `String "ann-1"; `String "ann-2" ]
                                      );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc [ ("settles", `String "commit"); ("returns", `Null) ];
                `Assoc
                  [
                    ("driver", `String "complete");
                    ( "with",
                      `Assoc
                        [
                          ( "result",
                            `Assoc [ ("found", `Int 2); ("persisted", `Int 2) ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "result",
                                  `Assoc
                                    [ ("found", `Int 2); ("persisted", `Int 2) ]
                                );
                                ("durability", `String "acknowledged");
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/commit-empty.json",
      `Assoc
        [
          ( "about",
            `String
              "a batch of no annotations is no commit: nothing is sent, and a \
               job that committed nothing says nothing of how its commits were \
               established" );
          ( "source",
            `String
              "contract/WORKER-CONTRACT.md \194\167 Committing annotations" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "job:claim"; `String "mark:commit" ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("commits", `Bool true);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:annotation-failed";
                                `String "browse:annotation-result";
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                                `String "mark:commit-failed";
                                `String "mark:commit-ok";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "commit");
                    ( "with",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ("annotations", `List []);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 150) ];
                `Assoc
                  [
                    ("driver", `String "complete");
                    ( "with",
                      `Assoc
                        [
                          ( "result",
                            `Assoc [ ("found", `Int 2); ("persisted", `Int 2) ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "result",
                                  `Assoc
                                    [ ("found", `Int 2); ("persisted", `Int 2) ]
                                );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/commit-probe-refused.json",
      `Assoc
        [
          ( "about",
            `String
              "an unacknowledged commit whose last annotation the record says \
               is not there is not established: the commit fails as its \
               unanswered request did, and the job's failure says what was \
               observed" );
          ( "source",
            `String
              "contract/WORKER-CONTRACT.md \194\167 Committing annotations" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "first",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `String "ann-1");
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ( "selector",
                                        `Assoc
                                          [
                                            ("type", `String "TextQuoteSelector");
                                            ( "exact",
                                              `String
                                                "the words of annotation 1" );
                                          ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "last",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `String "ann-2");
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ( "selector",
                                        `Assoc
                                          [
                                            ("type", `String "TextQuoteSelector");
                                            ( "exact",
                                              `String
                                                "the words of annotation 2" );
                                          ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "job:claim";
                                `String "mark:commit";
                                `String "browse:annotation-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("commits", `Bool true);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("markCommitTimeoutMs", `Int 300);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:annotation-failed";
                                `String "browse:annotation-result";
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                                `String "mark:commit-failed";
                                `String "mark:commit-ok";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "commit");
                    ( "with",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "annotations",
                            `List
                              [
                                `Assoc [ ("$var", `String "first") ];
                                `Assoc [ ("$var", `String "last") ];
                              ] );
                        ] );
                    ("as", `String "commit");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "mark:commit");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ( "annotations",
                                  `List
                                    [
                                      `Assoc [ ("$var", `String "first") ];
                                      `Assoc [ ("$var", `String "last") ];
                                    ] );
                                ("jobId", `String "job-1");
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "m1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:annotation-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("annotationId", `String "ann-2");
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "p1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "browse:annotation-failed");
                          ("correlationId", `Assoc [ ("$var", `String "p1") ]);
                          ( "payload",
                            `Assoc
                              [ ("message", `String "Annotation not found") ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "commit");
                    ("fails", `Assoc [ ("code", `String "bus.timeout") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "fail");
                    ( "with",
                      `Assoc
                        [ ("error", `String "the commit was not established") ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "error",
                                  `String "the commit was not established" );
                                ("durability", `String "probe-refused");
                                ("willRetry", `Bool true);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/commit-probe-unreachable.json",
      `Assoc
        [
          ( "about",
            `String
              "an unacknowledged commit whose question nobody answers is not \
               established either, and that is said as its own observation: \
               not answered is not the same as answered no" );
          ( "source",
            `String
              "contract/WORKER-CONTRACT.md \194\167 Committing annotations" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "first",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `String "ann-1");
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ( "selector",
                                        `Assoc
                                          [
                                            ("type", `String "TextQuoteSelector");
                                            ( "exact",
                                              `String
                                                "the words of annotation 1" );
                                          ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "last",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `String "ann-2");
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ( "selector",
                                        `Assoc
                                          [
                                            ("type", `String "TextQuoteSelector");
                                            ( "exact",
                                              `String
                                                "the words of annotation 2" );
                                          ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List
                              [
                                `String "job:claim";
                                `String "mark:commit";
                                `String "browse:annotation-requested";
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("commits", `Bool true);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("markCommitTimeoutMs", `Int 300);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:annotation-failed";
                                `String "browse:annotation-result";
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                                `String "mark:commit-failed";
                                `String "mark:commit-ok";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "commit");
                    ( "with",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "annotations",
                            `List
                              [
                                `Assoc [ ("$var", `String "first") ];
                                `Assoc [ ("$var", `String "last") ];
                              ] );
                        ] );
                    ("as", `String "commit");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "mark:commit");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ( "annotations",
                                  `List
                                    [
                                      `Assoc [ ("$var", `String "first") ];
                                      `Assoc [ ("$var", `String "last") ];
                                    ] );
                                ("jobId", `String "job-1");
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "m1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "browse:annotation-requested");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("annotationId", `String "ann-2");
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "p1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "commit");
                    ("fails", `Assoc [ ("code", `String "bus.timeout") ]);
                  ];
                `Assoc
                  [
                    ("driver", `String "fail");
                    ( "with",
                      `Assoc
                        [ ("error", `String "the commit was not established") ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "error",
                                  `String "the commit was not established" );
                                ("durability", `String "probe-unreachable");
                                ("willRetry", `Bool true);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/commit-refused.json",
      `Assoc
        [
          ( "about",
            `String
              "a commit the record refuses fails with the record's reason; \
               nothing is asked, since the record has answered, and the job's \
               failure states no observation" );
          ( "source",
            `String
              "contract/WORKER-CONTRACT.md \194\167 Committing annotations" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "first",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `String "ann-1");
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ( "selector",
                                        `Assoc
                                          [
                                            ("type", `String "TextQuoteSelector");
                                            ( "exact",
                                              `String
                                                "the words of annotation 1" );
                                          ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "last",
                            `Assoc
                              [
                                ( "@context",
                                  `String "http://www.w3.org/ns/anno.jsonld" );
                                ("type", `String "Annotation");
                                ("id", `String "ann-2");
                                ("motivation", `String "highlighting");
                                ( "target",
                                  `Assoc
                                    [
                                      ( "source",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ( "selector",
                                        `Assoc
                                          [
                                            ("type", `String "TextQuoteSelector");
                                            ( "exact",
                                              `String
                                                "the words of annotation 2" );
                                          ] );
                                    ] );
                                ("created", `String "2026-01-01T00:00:00.000Z");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc
                        [
                          ( "channels",
                            `List [ `String "job:claim"; `String "mark:commit" ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ("commits", `Bool true);
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "browse:annotation-failed";
                                `String "browse:annotation-result";
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                                `String "mark:commit-failed";
                                `String "mark:commit-ok";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "commit");
                    ( "with",
                      `Assoc
                        [
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "annotations",
                            `List
                              [
                                `Assoc [ ("$var", `String "first") ];
                                `Assoc [ ("$var", `String "last") ];
                              ] );
                        ] );
                    ("as", `String "commit");
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "mark:commit");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ( "annotations",
                                  `List
                                    [
                                      `Assoc [ ("$var", `String "first") ];
                                      `Assoc [ ("$var", `String "last") ];
                                    ] );
                                ("jobId", `String "job-1");
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "m1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "mark:commit-failed");
                          ("correlationId", `Assoc [ ("$var", `String "m1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "message",
                                  `String "the record could not append" );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("settles", `String "commit");
                    ("fails", `Assoc [ ("code", `String "bus.rejected") ]);
                  ];
                `Assoc [ ("quiet", `Int 150) ];
                `Assoc
                  [
                    ("driver", `String "fail");
                    ( "with",
                      `Assoc
                        [ ("error", `String "the record could not append") ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ("error", `String "the record could not append");
                                ("willRetry", `Bool true);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/fail-final.json",
      `Assoc
        [
          ( "about",
            `String
              "a failure says it will not be retried when it is deterministic \
               or withheld, whatever budget is left, and when the record's \
               budget is spent" );
          ( "source",
            `String "contract/WORKER-CONTRACT.md \194\167 The lifecycle" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "spent",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-2");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 3);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "withheld",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-3");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 1);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "fail");
                    ( "with",
                      `Assoc
                        [
                          ("error", `String "the resource has no text");
                          ("failureClass", `String "deterministic");
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ("error", `String "the resource has no text");
                                ("failureClass", `String "deterministic");
                                ("willRetry", `Bool false);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("$var", `String "spent") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-2");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ("params", `Assoc [ ("$var", `String "_") ]);
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 3);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "fail");
                    ("with", `Assoc [ ("error", `String "the model timed out") ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-2");
                                ("jobType", `String "mark");
                                ("attempt", `Int 4);
                                ("error", `String "the model timed out");
                                ("willRetry", `Bool false);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("$var", `String "withheld") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-3");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ("params", `Assoc [ ("$var", `String "_") ]);
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 1);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "fail");
                    ( "with",
                      `Assoc
                        [
                          ( "error",
                            `String "The provider withheld its answer: refusal"
                          );
                          ("failureClass", `String "withheld");
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-3");
                                ("jobType", `String "mark");
                                ("attempt", `Int 2);
                                ( "error",
                                  `String
                                    "The provider withheld its answer: refusal"
                                );
                                ("failureClass", `String "withheld");
                                ("willRetry", `Bool false);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c4") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c4") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/fail-will-retry.json",
      `Assoc
        [
          ( "about",
            `String
              "a failure carries its error, its class and its checkpoint, and \
               says it will be retried while the record's budget has room and \
               the failure is not deterministic" );
          ( "source",
            `String "contract/WORKER-CONTRACT.md \194\167 The lifecycle" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "fail");
                    ( "with",
                      `Assoc
                        [
                          ("error", `String "the model timed out");
                          ("failureClass", `String "transient");
                          ("completedUnits", `List [ `String "Person" ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ("error", `String "the model timed out");
                                ("completedUnits", `List [ `String "Person" ]);
                                ("failureClass", `String "transient");
                                ("willRetry", `Bool true);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/handover.json",
      `Assoc
        [
          ( "about",
            `String
              "a stream that hands over to a new connection without closing \
               has not opened again, and causes no claim" );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Claiming");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("lingerMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "subscribe-resource");
                    ( "with",
                      `Assoc [ ("resource", `Assoc [ ("$var", `String "r1") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ("at", `String "live");
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ( "scoped",
                            `List
                              [
                                `Assoc
                                  [
                                    ("scope", `Assoc [ ("$var", `String "r1") ]);
                                    ( "channels",
                                      `Assoc
                                        [
                                          ( "$var",
                                            `String "resourceScopedChannels" );
                                        ] );
                                  ];
                              ] );
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("stays", `String "open") ];
                `Assoc [ ("quiet", `Int 400) ];
              ] );
        ] );
    ( "conformance/worker/cases/job-trace-dropped.json",
      `Assoc
        [
          ( "about",
            `String
              "a held job states a trace even where the tracer's sampler drops \
               every span: each job whose reply carried no trace sends its \
               messages in a fresh trace of its own, unsampled, which is no \
               other job's, and the worker exports no span" );
          ( "source",
            `String
              "contract/WORKER-CONTRACT.md \194\167 Traces; \
               contract/EVENT-BUS.md \194\167 Trace context on a relayed frame"
          );
          ("telemetry", `String "dropped");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job1",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job2",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-2");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r2") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "carry");
                    ( "with",
                      `Assoc
                        [
                          ( "frame",
                            `Assoc
                              [
                                ("channel", `String "job:claimed");
                                ( "correlationId",
                                  `Assoc [ ("$var", `String "c1") ] );
                                ( "payload",
                                  `Assoc
                                    [
                                      ( "response",
                                        `Assoc [ ("$var", `String "job1") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "complete");
                    ( "with",
                      `Assoc
                        [
                          ( "result",
                            `Assoc [ ("found", `Int 9); ("persisted", `Int 7) ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "result",
                                  `Assoc
                                    [ ("found", `Int 9); ("persisted", `Int 7) ]
                                );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "carry");
                    ( "with",
                      `Assoc
                        [
                          ( "frame",
                            `Assoc
                              [
                                ("channel", `String "job:claimed");
                                ( "correlationId",
                                  `Assoc [ ("$var", `String "c2") ] );
                                ( "payload",
                                  `Assoc
                                    [
                                      ( "response",
                                        `Assoc [ ("$var", `String "job2") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-2");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("jobId", `String "job-2");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "complete");
                    ( "with",
                      `Assoc
                        [
                          ( "result",
                            `Assoc [ ("found", `Int 2); ("persisted", `Int 2) ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("jobId", `String "job-2");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "result",
                                  `Assoc
                                    [ ("found", `Int 2); ("persisted", `Int 2) ]
                                );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/job-trace-traceless.json",
      `Assoc
        [
          ( "about",
            `String
              "a job whose reply carried no trace has a trace of its own all \
               the same: every message it sends, the job:fail the SDK makes \
               for params that are not its job type's among them, is sent in \
               one trace, which is no claim's and no other job's" );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Traces");
          ("telemetry", `String "recorded");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                                `Assoc [ ("jobType", `String "yield") ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "untitled",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "yield");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ( "storageUri",
                                        `String "file://generated/one.md" );
                                      ( "context",
                                        `Assoc
                                          [
                                            ( "focus",
                                              `Assoc
                                                [
                                                  ("kind", `String "resource");
                                                  ( "resource",
                                                    `Assoc
                                                      [
                                                        ( "@context",
                                                          `String
                                                            "https://schema.org/"
                                                        );
                                                        ( "@id",
                                                          `Assoc
                                                            [
                                                              ( "$var",
                                                                `String "r1" );
                                                            ] );
                                                        ("name", `String "one");
                                                        ( "representations",
                                                          `List [] );
                                                      ] );
                                                ] );
                                            ( "graph",
                                              `Assoc
                                                [
                                                  ("nodes", `List []);
                                                  ("edges", `List []);
                                                ] );
                                            ("metadata", `Assoc []);
                                          ] );
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job2",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-2");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r2") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "carry");
                    ( "with",
                      `Assoc
                        [
                          ( "frame",
                            `Assoc
                              [
                                ("channel", `String "job:claimed");
                                ( "correlationId",
                                  `Assoc [ ("$var", `String "c1") ] );
                                ( "payload",
                                  `Assoc
                                    [
                                      ( "response",
                                        `Assoc [ ("$var", `String "untitled") ]
                                      );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "yield");
                                ("attempt", `Int 1);
                                ( "error",
                                  `String
                                    "the params of a `yield` job are not \
                                     `GenerationJobParams`'s: it has no \
                                     `title`" );
                                ("failureClass", `String "deterministic");
                                ("willRetry", `Bool false);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "carry");
                    ( "with",
                      `Assoc
                        [
                          ( "frame",
                            `Assoc
                              [
                                ("channel", `String "job:claimed");
                                ( "correlationId",
                                  `Assoc [ ("$var", `String "c2") ] );
                                ( "payload",
                                  `Assoc
                                    [
                                      ( "response",
                                        `Assoc [ ("$var", `String "job2") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-2");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("jobId", `String "job-2");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "complete");
                    ( "with",
                      `Assoc
                        [
                          ( "result",
                            `Assoc [ ("found", `Int 9); ("persisted", `Int 7) ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("jobId", `String "job-2");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "result",
                                  `Assoc
                                    [ ("found", `Int 9); ("persisted", `Int 7) ]
                                );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/job-trace-untraced.json",
      `Assoc
        [
          ( "about",
            `String
              "a held job states a trace even where no tracer is installed: \
               each job whose reply carried no trace sends its messages in a \
               fresh trace of its own, unsampled, which is no other job's" );
          ( "source",
            `String
              "contract/WORKER-CONTRACT.md \194\167 Traces; \
               contract/EVENT-BUS.md \194\167 Trace context on a relayed frame"
          );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job1",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job2",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-2");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r2") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "carry");
                    ( "with",
                      `Assoc
                        [
                          ( "frame",
                            `Assoc
                              [
                                ("channel", `String "job:claimed");
                                ( "correlationId",
                                  `Assoc [ ("$var", `String "c1") ] );
                                ( "payload",
                                  `Assoc
                                    [
                                      ( "response",
                                        `Assoc [ ("$var", `String "job1") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "complete");
                    ( "with",
                      `Assoc
                        [
                          ( "result",
                            `Assoc [ ("found", `Int 9); ("persisted", `Int 7) ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "result",
                                  `Assoc
                                    [ ("found", `Int 9); ("persisted", `Int 7) ]
                                );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "carry");
                    ( "with",
                      `Assoc
                        [
                          ( "frame",
                            `Assoc
                              [
                                ("channel", `String "job:claimed");
                                ( "correlationId",
                                  `Assoc [ ("$var", `String "c2") ] );
                                ( "payload",
                                  `Assoc
                                    [
                                      ( "response",
                                        `Assoc [ ("$var", `String "job2") ] );
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-2");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("jobId", `String "job-2");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "complete");
                    ( "with",
                      `Assoc
                        [
                          ( "result",
                            `Assoc [ ("found", `Int 2); ("persisted", `Int 2) ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("jobId", `String "job-2");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "result",
                                  `Assoc
                                    [ ("found", `Int 2); ("persisted", `Int 2) ]
                                );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/job-trace.json",
      `Assoc
        [
          ( "about",
            `String
              "each job a worker runs has a trace of its own: no two of its \
               claims are in one trace, none is in the trace of a job it did \
               not hand over, and a job is run in the trace of the claim that \
               handed it over" );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Traces");
          ("telemetry", `String "recorded");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job1",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job2",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-2");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r2") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job1") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "complete");
                    ( "with",
                      `Assoc
                        [
                          ( "result",
                            `Assoc [ ("found", `Int 9); ("persisted", `Int 7) ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "result",
                                  `Assoc
                                    [ ("found", `Int 9); ("persisted", `Int 7) ]
                                );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job2") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-2");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("jobId", `String "job-2");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "fail");
                    ( "with",
                      `Assoc
                        [
                          ("error", `String "the model timed out");
                          ("failureClass", `String "transient");
                          ("completedUnits", `List [ `String "Person" ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("jobId", `String "job-2");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ("error", `String "the model timed out");
                                ("completedUnits", `List [ `String "Person" ]);
                                ("failureClass", `String "transient");
                                ("willRetry", `Bool true);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/lifecycle.json",
      `Assoc
        [
          ( "about",
            `String
              "a held job's lifecycle is one start, then progress and \
               checkpoints, then one completion that states the job's type and \
               its verb's result; every message is global and carries the \
               job's identity; after it the worker claims again" );
          ( "source",
            `String "contract/WORKER-CONTRACT.md \194\167 The lifecycle" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "progress");
                    ("with", `Assoc [ ("percentage", `Int 40) ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:report-progress");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ("percentage", `Int 40);
                                ("progress", `Assoc [ ("percentage", `Int 40) ]);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "checkpoint");
                    ( "with",
                      `Assoc
                        [
                          ("completedUnits", `List [ `String "Person" ]);
                          ( "unitCursors",
                            `Assoc
                              [
                                ( "Person",
                                  `Assoc
                                    [
                                      ("next", `Int 5000);
                                      ("size", `Int 900);
                                      ("found", `Int 9);
                                      ("emitted", `Int 7);
                                      ("errors", `Int 2);
                                    ] );
                                ( "Place",
                                  `Assoc
                                    [
                                      ("next", `Int 1200);
                                      ("size", `Int 800);
                                      ("found", `Int 4);
                                      ("emitted", `Int 3);
                                      ("errors", `Int 0);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:checkpoint");
                          ( "payload",
                            `Assoc
                              [
                                ("jobId", `String "job-1");
                                ("completedUnits", `List [ `String "Person" ]);
                                ( "unitCursors",
                                  `Assoc
                                    [
                                      ( "Person",
                                        `Assoc
                                          [
                                            ("next", `Int 5000);
                                            ("size", `Int 900);
                                            ("found", `Int 9);
                                            ("emitted", `Int 7);
                                            ("errors", `Int 2);
                                          ] );
                                      ( "Place",
                                        `Assoc
                                          [
                                            ("next", `Int 1200);
                                            ("size", `Int 800);
                                            ("found", `Int 4);
                                            ("emitted", `Int 3);
                                            ("errors", `Int 0);
                                          ] );
                                    ] );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "complete");
                    ( "with",
                      `Assoc
                        [
                          ( "result",
                            `Assoc [ ("found", `Int 9); ("persisted", `Int 7) ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "result",
                                  `Assoc
                                    [ ("found", `Int 9); ("persisted", `Int 7) ]
                                );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/malformed-params.json",
      `Assoc
        [
          ( "about",
            `String
              "a claimed job whose params are not its job type's is never run: \
               the worker emits no job:start, fails it at once as \
               deterministic with the params' first fault, and goes on \
               claiming" );
          ( "source",
            `String "contract/WORKER-CONTRACT.md \194\167 The claimed record" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                                `Assoc [ ("jobType", `String "yield") ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "untitled",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "yield");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ( "storageUri",
                                        `String "file://generated/one.md" );
                                      ( "context",
                                        `Assoc
                                          [
                                            ( "focus",
                                              `Assoc
                                                [
                                                  ("kind", `String "resource");
                                                  ( "resource",
                                                    `Assoc
                                                      [
                                                        ( "@context",
                                                          `String
                                                            "https://schema.org/"
                                                        );
                                                        ( "@id",
                                                          `Assoc
                                                            [
                                                              ( "$var",
                                                                `String "r1" );
                                                            ] );
                                                        ("name", `String "one");
                                                        ( "representations",
                                                          `List [] );
                                                      ] );
                                                ] );
                                            ( "graph",
                                              `Assoc
                                                [
                                                  ("nodes", `List []);
                                                  ("edges", `List []);
                                                ] );
                                            ("metadata", `Assoc []);
                                          ] );
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "wordy",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-2");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 1);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                      ("density", `String "many");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("$var", `String "untitled") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "yield");
                                ("attempt", `Int 1);
                                ( "error",
                                  `String
                                    "the params of a `yield` job are not \
                                     `GenerationJobParams`'s: it has no \
                                     `title`" );
                                ("failureClass", `String "deterministic");
                                ("willRetry", `Bool false);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc [ ("$var", `String "wordy") ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-2");
                                ("jobType", `String "mark");
                                ("attempt", `Int 2);
                                ( "error",
                                  `String
                                    "the params of a `mark` job are not \
                                     `MarkJobParams`'s: its `density` is \
                                     malformed" );
                                ("failureClass", `String "deterministic");
                                ("willRetry", `Bool false);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/malformed-reply.json",
      `Assoc
        [
          ( "about",
            `String
              "a reply to a claim that names no job is refused where it \
               arrives, never held, and the worker goes on claiming" );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Claiming");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "response",
                                  `Assoc
                                    [
                                      ("status", `String "running");
                                      ( "params",
                                        `Assoc
                                          [
                                            ( "resourceId",
                                              `Assoc [ ("$var", `String "r1") ]
                                            );
                                          ] );
                                    ] );
                              ] );
                        ] );
                    ("turnedAway", `String "refused");
                  ];
                `Assoc [ ("refused", `Assoc []) ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:queued");
                          ( "payload",
                            `Assoc
                              [
                                ("jobId", `String "job-9");
                                ("jobType", `String "mark");
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("userId", `Assoc [ ("$var", `String "client") ]);
                                ( "params",
                                  `Assoc
                                    [ ("motivation", `String "highlighting") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/none-pending.json",
      `Assoc
        [
          ( "about",
            `String
              "nothing pending is not a fault: the worker reports it to nobody \
               and claims no more until its next idle moment" );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Claiming");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("driver", `String "sync") ];
                `Assoc [ ("quiet", `Int 400) ];
              ] );
        ] );
    ( "conformance/worker/cases/one-claim-in-flight.json",
      `Assoc
        [
          ( "about",
            `String
              "one claim is in flight at a time: announcements that arrive \
               before it is answered earn one more claim between them, made \
               when it is answered with no job" );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Claiming");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:queued");
                          ( "payload",
                            `Assoc
                              [
                                ("jobId", `String "job-9");
                                ("jobType", `String "mark");
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("userId", `Assoc [ ("$var", `String "client") ]);
                                ( "params",
                                  `Assoc
                                    [ ("motivation", `String "highlighting") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:queued");
                          ( "payload",
                            `Assoc
                              [
                                ("jobId", `String "job-9");
                                ("jobType", `String "mark");
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("userId", `Assoc [ ("$var", `String "client") ]);
                                ( "params",
                                  `Assoc
                                    [ ("motivation", `String "highlighting") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 300) ];
              ] );
        ] );
    ( "conformance/worker/cases/refusal.json",
      `Assoc
        [
          ( "about",
            `String
              "a claim refused for any other reason is reported with its code, \
               and the worker claims no more until its next idle moment" );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Claiming");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ( "message",
                                  `String
                                    "job:claim refused: the caller is not a \
                                     worker for this knowledge base" );
                                ("code", `String "unauthorized");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("refused", `Assoc [ ("code", `String "bus.unauthorized") ]);
                  ];
                `Assoc [ ("quiet", `Int 400) ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:queued");
                          ( "payload",
                            `Assoc
                              [
                                ("jobId", `String "job-9");
                                ("jobType", `String "mark");
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("userId", `Assoc [ ("$var", `String "client") ]);
                                ( "params",
                                  `Assoc
                                    [ ("motivation", `String "highlighting") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/stall.json",
      `Assoc
        [
          ( "about",
            `String
              "a held job that shows no activity for the stall threshold is \
               reported as stalled, and one that keeps reporting is not; an \
               idle worker is never stalled" );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Liveness");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                                ("heldJobStallMs", `Int 600);
                                ("heldJobStallCheckMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 900) ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:queued");
                          ( "payload",
                            `Assoc
                              [
                                ("jobId", `String "job-9");
                                ("jobType", `String "mark");
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("userId", `Assoc [ ("$var", `String "client") ]);
                                ( "params",
                                  `Assoc
                                    [ ("motivation", `String "highlighting") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 350) ];
                `Assoc
                  [
                    ("driver", `String "progress");
                    ("with", `Assoc [ ("percentage", `Int 10) ]);
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:report-progress");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ("percentage", `Int 10);
                                ("progress", `Assoc [ ("percentage", `Int 10) ]);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 350) ];
                `Assoc [ ("stalled", `String "job-1") ];
              ] );
        ] );
    ( "conformance/worker/cases/stop-while-held.json",
      `Assoc
        [
          ( "about",
            `String
              "a worker that stops while it holds a job fails the job first, \
               stating no class, and says whether it will be retried from the \
               record's budget" );
          ( "source",
            `String "contract/WORKER-CONTRACT.md \194\167 The lifecycle" );
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 1);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 1);
                        ] );
                  ];
                `Assoc [ ("driver", `String "start") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:start");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc [ ("driver", `String "close") ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:fail");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ("error", `Assoc [ ("$var", `String "_") ]);
                                ("willRetry", `Bool true);
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
    ( "conformance/worker/cases/vitals.json",
      `Assoc
        [
          ( "about",
            `String
              "a worker can say when it last heard an announcement, claimed, \
               was active and settled, what it holds and since when, and how \
               many jobs it has completed" );
          ("source", `String "contract/WORKER-CONTRACT.md \194\167 Liveness");
          ( "steps",
            `List
              [
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "accepts",
                            `List
                              [
                                `Assoc
                                  [
                                    ("jobType", `String "mark");
                                    ( "params",
                                      `Assoc
                                        [
                                          ("motivation", `String "highlighting");
                                        ] );
                                  ];
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "let",
                      `Assoc
                        [
                          ( "job",
                            `Assoc
                              [
                                ("status", `String "running");
                                ( "metadata",
                                  `Assoc
                                    [
                                      ("id", `String "job-1");
                                      ("type", `String "mark");
                                      ( "userId",
                                        `Assoc [ ("$var", `String "client") ] );
                                      ( "created",
                                        `String "2026-01-01T00:00:00.000Z" );
                                      ("retryCount", `Int 0);
                                      ("maxRetries", `Int 3);
                                    ] );
                                ( "params",
                                  `Assoc
                                    [
                                      ( "resourceId",
                                        `Assoc [ ("$var", `String "r1") ] );
                                      ("motivation", `String "highlighting");
                                    ] );
                                ("startedAt", `String "2026-01-01T00:00:01.000Z");
                                ("progress", `Assoc []);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "listen");
                    ( "with",
                      `Assoc [ ("channels", `List [ `String "job:claim" ]) ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "open");
                    ( "with",
                      `Assoc
                        [
                          ( "timing",
                            `Assoc
                              [
                                ("reconnectMs", `Int 50);
                                ("lazyRemoveMs", `Int 50);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/subscribe");
                    ("status", `Int 200);
                    ( "body",
                      `Assoc
                        [
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                          ( "global",
                            `List
                              [
                                `String "job:cancel-requested";
                                `String "job:claim-failed";
                                `String "job:claimed";
                                `String "job:queued";
                              ] );
                          ("scoped", `List []);
                          ("pendingReplies", `List []);
                        ] );
                  ];
                `Assoc [ ("state", `String "open") ];
                `Assoc
                  [
                    ("driver", `String "claim");
                    ( "with",
                      `Assoc
                        [ ("accepts", `Assoc [ ("$var", `String "accepts") ]) ]
                    );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c1") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "vitals");
                    ( "returns",
                      `Assoc
                        [
                          ("lastQueuedEventAt", `Null);
                          ("lastClaimAt", `Null);
                          ("lastFinishedAt", `Null);
                          ("lastActivityAt", `Null);
                          ("activeJob", `Null);
                          ("jobsCompleted", `Int 0);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:queued");
                          ( "payload",
                            `Assoc
                              [
                                ("jobId", `String "job-8");
                                ("jobType", `String "mark");
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("userId", `Assoc [ ("$var", `String "client") ]);
                                ( "params",
                                  `Assoc
                                    [
                                      ("motivation", `String "tagging");
                                      ("schemaId", `String "irac");
                                      ("categories", `List [ `String "Issue" ]);
                                    ] );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:queued");
                          ( "payload",
                            `Assoc
                              [
                                ("jobId", `String "job-9");
                                ("jobType", `String "mark");
                                ("resourceId", `Assoc [ ("$var", `String "r2") ]);
                                ("userId", `Assoc [ ("$var", `String "client") ]);
                                ( "params",
                                  `Assoc
                                    [ ("motivation", `String "highlighting") ]
                                );
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claimed");
                          ("correlationId", `Assoc [ ("$var", `String "c2") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("response", `Assoc [ ("$var", `String "job") ]);
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ( "claimed",
                      `Assoc
                        [
                          ("jobId", `String "job-1");
                          ("jobType", `String "mark");
                          ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                          ( "params",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("motivation", `String "highlighting");
                              ] );
                          ("completedUnits", `List []);
                          ("unitCursors", `Assoc []);
                          ("retryCount", `Int 0);
                          ("maxRetries", `Int 3);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "vitals");
                    ( "returns",
                      `Assoc
                        [
                          ( "lastQueuedEventAt",
                            `Assoc [ ("$var", `String "heard") ] );
                          ( "lastClaimAt",
                            `Assoc [ ("$var", `String "claimedAt") ] );
                          ("lastFinishedAt", `Null);
                          ("lastActivityAt", `Assoc [ ("$var", `String "_") ]);
                          ( "activeJob",
                            `Assoc
                              [
                                ("jobId", `String "job-1");
                                ("type", `String "mark");
                                ("since", `Assoc [ ("$var", `String "_") ]);
                              ] );
                          ("jobsCompleted", `Int 0);
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "complete");
                    ( "with",
                      `Assoc
                        [
                          ( "result",
                            `Assoc [ ("found", `Int 0); ("persisted", `Int 0) ]
                          );
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:complete");
                          ( "payload",
                            `Assoc
                              [
                                ("resourceId", `Assoc [ ("$var", `String "r1") ]);
                                ("jobId", `String "job-1");
                                ("jobType", `String "mark");
                                ("attempt", `Int 1);
                                ( "result",
                                  `Assoc
                                    [ ("found", `Int 0); ("persisted", `Int 0) ]
                                );
                              ] );
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("wire", `String "POST /bus/emit");
                    ("status", `Int 202);
                    ( "body",
                      `Assoc
                        [
                          ("channel", `String "job:claim");
                          ( "payload",
                            `Assoc
                              [
                                ( "accepts",
                                  `Assoc [ ("$var", `String "accepts") ] );
                              ] );
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ("clientId", `Assoc [ ("$var", `String "clientId") ]);
                        ] );
                  ];
                `Assoc
                  [
                    ("backend", `String "emit");
                    ( "with",
                      `Assoc
                        [
                          ("channel", `String "job:claim-failed");
                          ("correlationId", `Assoc [ ("$var", `String "c3") ]);
                          ( "payload",
                            `Assoc
                              [
                                ("message", `String "No pending job matches");
                                ("code", `String "none-pending");
                              ] );
                        ] );
                  ];
                `Assoc
                  [
                    ("driver", `String "vitals");
                    ( "returns",
                      `Assoc
                        [
                          ( "lastQueuedEventAt",
                            `Assoc [ ("$var", `String "heard") ] );
                          ( "lastClaimAt",
                            `Assoc [ ("$var", `String "claimedAt") ] );
                          ("lastFinishedAt", `Assoc [ ("$var", `String "_") ]);
                          ("lastActivityAt", `Assoc [ ("$var", `String "_") ]);
                          ("activeJob", `Null);
                          ("jobsCompleted", `Int 1);
                        ] );
                  ];
                `Assoc [ ("quiet", `Int 200) ];
              ] );
        ] );
  ]
