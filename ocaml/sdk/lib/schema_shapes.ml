(* Generated from every schema Protocol roots (codegen/lib/roots.ml), each record its tables state, each client type every SDK generates, and the sign-in store's entry (protocol/specs/src/sign-in-store/SignIn.json), through codegen/lib/required/shape.ml; do not edit.
   Regenerate: make generate (codegen/lib/required/ocaml.ml) *)

open Schema_shape

let shape_0 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion" ];
    members = [ ("apiVersion", { any with reference = Some "ApiVersion" }) ];
    closed = Some [ "apiVersion" ];
  }

let shape_1 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "development"; "apiVersions"; "imageRegistry" ];
    members =
      [
        ( "apiVersions",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("built", { any with kinds = Some [ String ] });
        ( "commit",
          {
            any with
            kinds = Some [ String ];
            pattern = Some [ Step ([ (48, 57); (97, 102) ], 40, Some 40) ];
          } );
        ("development", { any with kinds = Some [ Boolean ] });
        ("imageRegistry", { any with kinds = Some [ String ] });
        ("version", { any with kinds = Some [ String ] });
      ];
    closed =
      Some
        [
          "apiVersions";
          "built";
          "commit";
          "development";
          "imageRegistry";
          "version";
        ];
  }

let shape_2 () = { any with kinds = Some [ String ]; min_length = Some 1 }

let shape_3 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "representation" ];
    members =
      [ ("representation", { any with reference = Some "Representation" }) ];
    held = Some [ "representation" ];
  }

let shape_4 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"source\"";
          `Stringlit "\"thumbnail\"";
          `Stringlit "\"preview\"";
          `Stringlit "\"optimized\"";
          `Stringlit "\"other\"";
        ];
  }

let shape_5 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "AgentPerson" };
        { any with reference = Some "AgentSoftware" };
      ];
    discriminator = Some ("@type", [ ("Person", 0); ("Software", 1) ]);
  }

let shape_6 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "@type"; "@id" ];
    members =
      [
        ("@id", { any with kinds = Some [ String ] });
        ( "@type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"Person\"" ];
          } );
        ("name", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "@id"; "@type"; "name" ];
  }

let shape_7 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "@type"; "@id" ];
    members =
      [
        ("@id", { any with kinds = Some [ String ] });
        ( "@type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"Software\"" ];
          } );
        ("name", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "@id"; "@type"; "name" ];
  }

let shape_8 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"unique-match\"";
          `Stringlit "\"context-recovered\"";
          `Stringlit "\"first-of-many\"";
          `Stringlit "\"fuzzy-match\"";
        ];
  }

let shape_9 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "x"; "y"; "width"; "height"; "top"; "right"; "bottom"; "left" ];
    members =
      [
        ("bottom", { any with kinds = Some [ Number ] });
        ("height", { any with kinds = Some [ Number ] });
        ("left", { any with kinds = Some [ Number ] });
        ("right", { any with kinds = Some [ Number ] });
        ("top", { any with kinds = Some [ Number ] });
        ("width", { any with kinds = Some [ Number ] });
        ("x", { any with kinds = Some [ Number ] });
        ("y", { any with kinds = Some [ Number ] });
      ];
    held =
      Some [ "bottom"; "height"; "left"; "right"; "top"; "width"; "x"; "y" ];
  }

let shape_10 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "text"; "items" ];
    members =
      [
        ( "items",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "PdfTextItem" };
          } );
        ("text", { any with kinds = Some [ String ] });
      ];
    held = Some [ "items"; "text" ];
  }

let shape_11 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "kind" ];
    members =
      [
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"not-yet\""; `Stringlit "\"no-map\"" ];
          } );
      ];
    held = Some [ "kind" ];
  }

let shape_12 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "ExtractedText" };
        { any with reference = Some "ExtractionDeclined" };
        { any with reference = Some "AnchoredTextAbsent" };
      ];
    discriminator =
      Some
        ( "kind",
          [ ("extracted", 0); ("declined", 1); ("not-yet", 2); ("no-map", 2) ]
        );
  }

let shape_13 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "format"; "rel"; "contentChecksum" ];
    members =
      [
        ( "attempt",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (49, 57) ], 1, Some 1); Step ([ (48, 57) ], 0, Some 15);
                ];
          } );
        ( "contentChecksum",
          {
            any with
            kinds = Some [ String ];
            pattern = Some [ Step ([ (48, 57); (97, 102) ], 64, Some 64) ];
          } );
        ( "format",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [ `Stringlit "\"application/vnd.xynolog.anchored-text+json\"" ];
          } );
        ("instrument", { any with kinds = Some [ String ] });
        ("jobId", { any with reference = Some "JobId" });
        ("language", { any with kinds = Some [ String ] });
        ( "rel",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"anchored-text\"" ];
          } );
        ( "replaces",
          {
            any with
            kinds = Some [ String ];
            pattern = Some [ Step ([ (48, 57); (97, 102) ], 64, Some 64) ];
          } );
      ];
    held =
      Some
        [
          "attempt";
          "contentChecksum";
          "format";
          "instrument";
          "jobId";
          "language";
          "rel";
          "replaces";
        ];
    not_all = [ [ "storageUri" ] ];
  }

let shape_14 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "anchoredText" ];
    members =
      [
        ( "anchoredText",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"added\"";
                  `Stringlit "\"other-media-type\"";
                  `Stringlit "\"already-there\"";
                  `Stringlit "\"content-unrecorded\"";
                ];
          } );
        ( "contentChecksum",
          {
            any with
            kinds = Some [ String ];
            pattern = Some [ Step ([ (48, 57); (97, 102) ], 64, Some 64) ];
          } );
      ];
    closed = Some [ "anchoredText"; "contentChecksum" ];
  }

let shape_15 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "yields"; "mediaType" ];
    members =
      [
        ("mediaType", { any with reference = Some "DerivedTextMediaType" });
        ( "replaces",
          {
            any with
            kinds = Some [ String ];
            pattern = Some [ Step ([ (48, 57); (97, 102) ], 64, Some 64) ];
          } );
        ( "yields",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"anchored-text\"" ];
          } );
      ];
    closed = Some [ "mediaType"; "replaces"; "yields" ];
  }

let shape_16 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "anchoredText" ];
    members =
      [
        ( "anchoredText",
          {
            any with
            kinds = Some [ String ];
            pattern = Some [ Step ([ (48, 57); (97, 102) ], 64, Some 64) ];
          } );
      ];
    closed = Some [ "anchoredText" ];
  }

let shape_17 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "AnchoredTextFields" };
        {
          any with
          kinds = Some [ Object ];
          required = [ "file" ];
          members = [ ("file", { any with reference = Some "Binary" }) ];
          held = Some [ "file" ];
        };
      ];
  }

let shape_18 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "@context"; "type"; "id"; "motivation"; "target"; "created" ];
    members =
      [
        ( "@context",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"http://www.w3.org/ns/anno.jsonld\"" ];
          } );
        ("body", { any with reference = Some "AnnotationBodies" });
        ("created", { any with kinds = Some [ String ] });
        ("creator", { any with reference = Some "Agent" });
        ("generator", { any with reference = Some "Agent" });
        ("id", { any with reference = Some "AnnotationId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("modified", { any with kinds = Some [ String ] });
        ("motivation", { any with reference = Some "Motivation" });
        ( "target",
          {
            any with
            kinds = Some [ Object; String ];
            variants =
              [
                { any with reference = Some "ResourceId" };
                { any with reference = Some "AnnotationTarget" };
              ];
          } );
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"Annotation\"" ];
          } );
        ("wasAttributedTo", { any with reference = Some "OneOrMoreAgents" });
      ];
    held =
      Some
        [
          "@context";
          "body";
          "created";
          "creator";
          "generator";
          "id";
          "instrument";
          "modified";
          "motivation";
          "target";
          "type";
          "wasAttributedTo";
        ];
  }

let shape_19 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotation" ];
    members =
      [
        ("annotation", { any with reference = Some "Annotation" });
        ("contentChecksum", { any with kinds = Some [ String ] });
        ("jobId", { any with reference = Some "JobId" });
      ];
    held = Some [ "annotation"; "contentChecksum"; "jobId" ];
  }

let shape_20 () =
  {
    any with
    kinds = Some [ Object; Array ];
    variants =
      [
        { any with reference = Some "AnnotationBody" };
        {
          any with
          kinds = Some [ Array ];
          min_items = Some 1;
          items = Some { any with reference = Some "AnnotationBody" };
        };
      ];
  }

let shape_21 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "TextualBody" };
        { any with reference = Some "SpecificResource" };
      ];
    discriminator =
      Some ("type", [ ("TextualBody", 0); ("SpecificResource", 1) ]);
  }

let shape_22 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotationId"; "operations" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ( "operations",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "BodyOperation" };
          } );
      ];
    held = Some [ "annotationId"; "operations" ];
  }

let shape_23 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step
            ([ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ], 1, Some 128);
        ];
  }

let shape_24 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "kind"; "id"; "target" ];
    members =
      [
        ("id", { any with reference = Some "AnnotationId" });
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"annotation\"" ];
          } );
        ( "resourceName",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ( "target",
          {
            any with
            kinds = Some [ Object ];
            required = [ "source"; "selector" ];
            members =
              [
                ( "selector",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "exact" ];
                    members =
                      [ ("exact", { any with kinds = Some [ String ] }) ];
                    held = Some [ "exact" ];
                  } );
                ("source", { any with reference = Some "ResourceId" });
              ];
            held = Some [ "selector"; "source" ];
          } );
      ];
    held = Some [ "id"; "kind"; "resourceName"; "target" ];
  }

let shape_25 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotationId" ];
    members = [ ("annotationId", { any with reference = Some "AnnotationId" }) ];
    held = Some [ "annotationId" ];
  }

let shape_26 () =
  {
    any with
    kinds = Some [ Object; Array ];
    variants =
      [
        { any with reference = Some "Selector" };
        {
          any with
          kinds = Some [ Array ];
          items = Some { any with reference = Some "Selector" };
        };
      ];
  }

let shape_27 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "source" ];
    members =
      [
        ("selector", { any with reference = Some "AnnotationSelector" });
        ("source", { any with reference = Some "ResourceId" });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"SpecificResource\"" ];
          } );
      ];
    held = Some [ "selector"; "source"; "type" ];
  }

let shape_28 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotations" ];
    members =
      [
        ( "annotations",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    closed = Some [ "annotations" ];
  }

let shape_29 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"control.xynolog.org/v1alpha1\"" ];
  }

let shape_30 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "gatewayUrl";
        "identity";
        "root";
        "stateHome";
        "engines";
        "port";
        "skipRebuild";
        "staging";
        "logLevel";
        "logFormat";
      ];
    members =
      [
        ("engines", { any with reference = Some "ArchivistEngines" });
        ("gatewayUrl", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("identity", { any with reference = Some "ServiceIdentity" });
        ("logFormat", { any with reference = Some "LogFormat" });
        ("logLevel", { any with reference = Some "LogLevel" });
        ( "port",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "65535";
          } );
        ("root", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("skipRebuild", { any with kinds = Some [ Boolean ] });
        ( "staging",
          {
            any with
            kinds = Some [ Object ];
            required = [ "flushMs"; "maxWaitMs" ];
            members =
              [
                ( "flushMs",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
                ( "maxWaitMs",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
              ];
            closed = Some [ "flushMs"; "maxWaitMs" ];
          } );
        ("stateHome", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed =
      Some
        [
          "engines";
          "gatewayUrl";
          "identity";
          "logFormat";
          "logLevel";
          "port";
          "root";
          "skipRebuild";
          "staging";
          "stateHome";
        ];
  }

let shape_31 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobs"; "actors" ];
    members =
      [
        ( "actors",
          {
            any with
            kinds = Some [ Object ];
            members =
              [
                ("gatherer", { any with reference = Some "Engine" });
                ("matcher", { any with reference = Some "Engine" });
              ];
            closed = Some [ "gatherer"; "matcher" ];
          } );
        ( "jobs",
          {
            any with
            kinds = Some [ Object ];
            members =
              [
                ( "mark",
                  {
                    any with
                    kinds = Some [ Object ];
                    members =
                      [
                        ("assessing", { any with reference = Some "Engine" });
                        ("commenting", { any with reference = Some "Engine" });
                        ("highlighting", { any with reference = Some "Engine" });
                        ("linking", { any with reference = Some "Engine" });
                        ("tagging", { any with reference = Some "Engine" });
                      ];
                    closed =
                      Some
                        [
                          "assessing";
                          "commenting";
                          "highlighting";
                          "linking";
                          "tagging";
                        ];
                  } );
                ( "yield",
                  {
                    any with
                    kinds = Some [ Object ];
                    members =
                      [ ("resource", { any with reference = Some "Engine" }) ];
                    closed = Some [ "resource" ];
                  } );
              ];
            closed = Some [ "mark"; "yield" ];
          } );
      ];
    closed = Some [ "actors"; "jobs" ];
  }

let shape_32 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "events"; "lastSequence" ];
    members =
      [
        ( "events",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "StoredEventResponse" };
          } );
        ( "lastSequence",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "events"; "lastSequence" ];
  }

let shape_33 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "status"; "actors" ];
    members =
      [
        ( "actors",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 3;
            max_items = Some 3;
            items =
              Some
                {
                  any with
                  kinds = Some [ String ];
                  enum =
                    Some
                      [
                        `Stringlit "\"stower\"";
                        `Stringlit "\"browser\"";
                        `Stringlit "\"cloneTokenManager\"";
                      ];
                };
          } );
        ( "status",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"ok\"" ];
          } );
      ];
    held = Some [ "actors"; "status" ];
  }

let shape_34 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "lastSequence" ];
    members =
      [
        ( "lastSequence",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ("name", { any with reference = Some "ArchivistStreamName" });
      ];
    closed = Some [ "lastSequence"; "name" ];
  }

let shape_35 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Group
            ( [
                [
                  Step ([ (114, 114) ], 1, Some 1);
                  Step ([ (101, 101) ], 1, Some 1);
                  Step ([ (115, 115) ], 1, Some 1);
                  Step ([ (111, 111) ], 1, Some 1);
                  Step ([ (117, 117) ], 1, Some 1);
                  Step ([ (114, 114) ], 1, Some 1);
                  Step ([ (99, 99) ], 1, Some 1);
                  Step ([ (101, 101) ], 1, Some 1);
                  Step ([ (115, 115) ], 1, Some 1);
                  Step ([ (47, 47) ], 1, Some 1);
                  Step
                    ( [ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ],
                      1,
                      Some 128 );
                ];
                [
                  Step ([ (118, 118) ], 1, Some 1);
                  Step ([ (111, 111) ], 1, Some 1);
                  Step ([ (99, 99) ], 1, Some 1);
                  Step ([ (97, 97) ], 1, Some 1);
                  Step ([ (98, 98) ], 1, Some 1);
                  Step ([ (117, 117) ], 1, Some 1);
                  Step ([ (108, 108) ], 1, Some 1);
                  Step ([ (97, 97) ], 1, Some 1);
                  Step ([ (114, 114) ], 1, Some 1);
                  Step ([ (121, 121) ], 1, Some 1);
                ];
                [
                  Step ([ (112, 112) ], 1, Some 1);
                  Step ([ (114, 114) ], 1, Some 1);
                  Step ([ (105, 105) ], 1, Some 1);
                  Step ([ (110, 110) ], 1, Some 1);
                  Step ([ (99, 99) ], 1, Some 1);
                  Step ([ (105, 105) ], 1, Some 1);
                  Step ([ (112, 112) ], 1, Some 1);
                  Step ([ (97, 97) ], 1, Some 1);
                  Step ([ (108, 108) ], 1, Some 1);
                  Step ([ (115, 115) ], 1, Some 1);
                  Step ([ (47, 47) ], 1, Some 1);
                  Step ([ (100, 100) ], 1, Some 1);
                  Step ([ (105, 105) ], 1, Some 1);
                  Step ([ (100, 100) ], 1, Some 1);
                  Step ([ (58, 58) ], 1, Some 1);
                  Step ([ (119, 119) ], 1, Some 1);
                  Step ([ (101, 101) ], 1, Some 1);
                  Step ([ (98, 98) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step ([ (58, 58) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step ([ (46, 46) ], 0, Some 2);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (65, 90);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (37, 37) ], 1, Some 1);
                                          Group
                                            ( [
                                                [
                                                  Step
                                                    ( [
                                                        (48, 49);
                                                        (56, 57);
                                                        (65, 70);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                  Step
                                                    ( [ (48, 57); (65, 70) ],
                                                      1,
                                                      Some 1 );
                                                ];
                                                [
                                                  Step ([ (50, 50) ], 1, Some 1);
                                                  Step
                                                    ( [
                                                        (48, 57);
                                                        (65, 67);
                                                        (70, 70);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                ];
                                                [
                                                  Step ([ (51, 51) ], 1, Some 1);
                                                  Step ([ (65, 70) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (52, 52) ], 1, Some 1);
                                                  Step ([ (48, 48) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (53, 53) ], 1, Some 1);
                                                  Step ([ (66, 69) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (54, 54) ], 1, Some 1);
                                                  Step ([ (48, 48) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (55, 55) ], 1, Some 1);
                                                  Step
                                                    ( [ (66, 68); (70, 70) ],
                                                      1,
                                                      Some 1 );
                                                ];
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [ Step ([ (46, 46) ], 3, Some 3) ];
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [
                                (45, 46); (48, 57); (65, 90); (95, 95); (97, 122);
                              ],
                              0,
                              None );
                          Group
                            ( [
                                [
                                  Step ([ (37, 37) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [ (48, 49); (56, 57); (65, 70) ],
                                              1,
                                              Some 1 );
                                          Step
                                            ([ (48, 57); (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (50, 50) ], 1, Some 1);
                                          Step
                                            ( [ (48, 57); (65, 67); (70, 70) ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (51, 51) ], 1, Some 1);
                                          Step ([ (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (52, 52) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (53, 53) ], 1, Some 1);
                                          Step ([ (66, 69) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (54, 54) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (55, 55) ], 1, Some 1);
                                          Step
                                            ([ (66, 68); (70, 70) ], 1, Some 1);
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [
                                        (45, 46);
                                        (48, 57);
                                        (65, 90);
                                        (95, 95);
                                        (97, 122);
                                      ],
                                      0,
                                      None );
                                ];
                              ],
                              0,
                              None );
                        ];
                      ],
                      1,
                      None );
                  Step ([ (58, 58) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step ([ (117, 117) ], 1, Some 1);
                          Step ([ (115, 115) ], 1, Some 1);
                          Step ([ (101, 101) ], 1, Some 1);
                          Step ([ (114, 114) ], 1, Some 1);
                          Step ([ (115, 115) ], 1, Some 1);
                        ];
                        [
                          Step ([ (97, 97) ], 1, Some 1);
                          Step ([ (103, 103) ], 1, Some 1);
                          Step ([ (101, 101) ], 1, Some 1);
                          Step ([ (110, 110) ], 1, Some 1);
                          Step ([ (116, 116) ], 1, Some 1);
                          Step ([ (115, 115) ], 1, Some 1);
                        ];
                      ],
                      1,
                      Some 1 );
                  Step ([ (58, 58) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step
                            ( [
                                (33, 33);
                                (39, 42);
                                (45, 46);
                                (48, 57);
                                (65, 90);
                                (95, 95);
                                (97, 122);
                                (126, 126);
                              ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step ([ (37, 37) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ([ (48, 49); (56, 57); (65, 70) ], 1, Some 1);
                                  Step ([ (48, 57); (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (50, 50) ], 1, Some 1);
                                  Step
                                    ( [ (48, 48); (50, 54); (66, 67); (70, 70) ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (51, 51) ], 1, Some 1);
                                  Step ([ (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (52, 52) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (53, 53) ], 1, Some 1);
                                  Step ([ (66, 69) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (54, 54) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (55, 55) ], 1, Some 1);
                                  Step ([ (66, 68); (70, 70) ], 1, Some 1);
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                      ],
                      1,
                      Some 1 );
                  Step
                    ( [
                        (33, 33);
                        (39, 42);
                        (45, 46);
                        (48, 57);
                        (65, 90);
                        (95, 95);
                        (97, 122);
                        (126, 126);
                      ],
                      0,
                      None );
                  Group
                    ( [
                        [
                          Step ([ (37, 37) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ([ (48, 49); (56, 57); (65, 70) ], 1, Some 1);
                                  Step ([ (48, 57); (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (50, 50) ], 1, Some 1);
                                  Step
                                    ( [ (48, 48); (50, 54); (66, 67); (70, 70) ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (51, 51) ], 1, Some 1);
                                  Step ([ (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (52, 52) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (53, 53) ], 1, Some 1);
                                  Step ([ (66, 69) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (54, 54) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (55, 55) ], 1, Some 1);
                                  Step ([ (66, 68); (70, 70) ], 1, Some 1);
                                ];
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [
                                (33, 33);
                                (39, 42);
                                (45, 46);
                                (48, 57);
                                (65, 90);
                                (95, 95);
                                (97, 122);
                                (126, 126);
                              ],
                              0,
                              None );
                        ];
                      ],
                      0,
                      None );
                ];
                [
                  Step ([ (99, 99) ], 1, Some 1);
                  Step ([ (111, 111) ], 1, Some 1);
                  Step ([ (110, 110) ], 1, Some 1);
                  Step ([ (118, 118) ], 1, Some 1);
                  Step ([ (101, 101) ], 1, Some 1);
                  Step ([ (114, 114) ], 1, Some 1);
                  Step ([ (115, 115) ], 1, Some 1);
                  Step ([ (97, 97) ], 1, Some 1);
                  Step ([ (116, 116) ], 1, Some 1);
                  Step ([ (105, 105) ], 1, Some 1);
                  Step ([ (111, 111) ], 1, Some 1);
                  Step ([ (110, 110) ], 1, Some 1);
                  Step ([ (115, 115) ], 1, Some 1);
                  Step ([ (47, 47) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step
                            ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                              1,
                              Some 2 );
                        ];
                        [
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (98, 98);
                                        (100, 109);
                                        (111, 111);
                                        (113, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      2,
                                      Some 2 );
                                ];
                                [
                                  Step ([ (97, 97) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 116);
                                                (118, 122);
                                              ],
                                              1,
                                              Some 1 );
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (117, 117) ], 1, Some 1);
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 119);
                                                (121, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (99, 99) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 110);
                                                (112, 122);
                                              ],
                                              1,
                                              Some 1 );
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (111, 111) ], 1, Some 1);
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 109);
                                                (111, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (110, 110) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 116);
                                                (118, 122);
                                              ],
                                              1,
                                              Some 1 );
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (117, 117) ], 1, Some 1);
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 107);
                                                (109, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (112, 112) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 113);
                                                (115, 122);
                                              ],
                                              1,
                                              Some 1 );
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (114, 114) ], 1, Some 1);
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 109);
                                                (111, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 98);
                                        (100, 107);
                                        (109, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      3,
                                      Some 3 );
                                ];
                                [
                                  Step ([ (99, 99) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 110);
                                                (112, 122);
                                              ],
                                              1,
                                              Some 1 );
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              2,
                                              Some 2 );
                                        ];
                                        [
                                          Step ([ (111, 111) ], 1, Some 1);
                                          Group
                                            ( [
                                                [
                                                  Step
                                                    ( [
                                                        (45, 45);
                                                        (48, 57);
                                                        (95, 95);
                                                        (97, 108);
                                                        (110, 122);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                  Step
                                                    ( [
                                                        (45, 45);
                                                        (48, 57);
                                                        (95, 95);
                                                        (97, 122);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                ];
                                                [
                                                  Step
                                                    ([ (109, 109) ], 1, Some 1);
                                                  Step
                                                    ( [
                                                        (45, 45);
                                                        (48, 48);
                                                        (95, 95);
                                                        (97, 122);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                ];
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (108, 108) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 111);
                                                (113, 122);
                                              ],
                                              1,
                                              Some 1 );
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              2,
                                              Some 2 );
                                        ];
                                        [
                                          Step ([ (112, 112) ], 1, Some 1);
                                          Group
                                            ( [
                                                [
                                                  Step
                                                    ( [
                                                        (45, 45);
                                                        (48, 57);
                                                        (95, 95);
                                                        (97, 115);
                                                        (117, 122);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                  Step
                                                    ( [
                                                        (45, 45);
                                                        (48, 57);
                                                        (95, 95);
                                                        (97, 122);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                ];
                                                [
                                                  Step
                                                    ([ (116, 116) ], 1, Some 1);
                                                  Step
                                                    ( [
                                                        (45, 45);
                                                        (95, 95);
                                                        (97, 122);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                ];
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step
                            ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                              5,
                              Some 128 );
                        ];
                      ],
                      1,
                      Some 1 );
                ];
              ],
              1,
              Some 1 );
        ];
  }

let shape_36 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "streams" ];
    members =
      [
        ( "streams",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ArchivistStream" };
          } );
      ];
    closed = Some [ "streams" ];
  }

let shape_37 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "motivation" ];
    members =
      [
        ("density", { any with kinds = Some [ Number ] });
        ("instructions", { any with kinds = Some [ String ] });
        ("language", { any with kinds = Some [ String ] });
        ( "motivation",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"assessing\"" ];
          } );
        ("sourceLanguage", { any with kinds = Some [ String ] });
        ( "tone",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"analytical\"";
                  `Stringlit "\"critical\"";
                  `Stringlit "\"balanced\"";
                  `Stringlit "\"constructive\"";
                ];
          } );
      ];
    closed =
      Some
        [
          "density";
          "instructions";
          "language";
          "motivation";
          "sourceLanguage";
          "tone";
        ];
  }

let shape_38 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "payload" ];
    members =
      [
        ("payload", { any with reference = Some "JobAssignedPayload" });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"job:assigned\"" ];
          } );
      ];
    closed = Some [ "payload"; "type" ];
  }

let shape_39 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "StoredEventResponse" };
        {
          any with
          kinds = Some [ Object ];
          required = [ "agent" ];
          members = [ ("agent", { any with reference = Some "Agent" }) ];
          held = Some [ "agent" ];
        };
      ];
  }

let shape_40 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("runtime", { any with reference = Some "Runtime" });
        ("target", { any with reference = Some "Target" });
      ];
    closed = Some [ "apiVersion"; "runtime"; "target" ];
  }

let shape_41 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "key"; "who"; "issuer" ];
    members =
      [
        ("issuer", { any with kinds = Some [ String ] });
        ("key", { any with kinds = Some [ String ] });
        ("who", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "issuer"; "key"; "who" ];
  }

let shape_42 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("runtime", { any with reference = Some "Runtime" });
        ("target", { any with reference = Some "Target" });
      ];
    closed = Some [ "apiVersion"; "runtime"; "target" ];
  }

let shape_43 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "wasSignedIn"; "revoked" ];
    members =
      [
        ("key", { any with kinds = Some [ String ] });
        ("revoked", { any with kinds = Some [ Boolean ] });
        ("wasSignedIn", { any with kinds = Some [ Boolean ] });
      ];
    closed = Some [ "key"; "revoked"; "wasSignedIn" ];
  }

let shape_44 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "annotationId"; "resourceId" ];
  }

let shape_45 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotationId" ];
    members =
      [
        ( "annotationId",
          {
            any with
            kinds = Some [ String; Null ];
            variants =
              [
                { any with kinds = Some [ Null ] };
                { any with reference = Some "AnnotationId" };
              ];
          } );
      ];
    held = Some [ "annotationId" ];
  }

let shape_46 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotationId" ];
    members = [ ("annotationId", { any with reference = Some "AnnotationId" }) ];
    held = Some [ "annotationId" ];
  }

let shape_47 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "target"; "redirectUri" ];
    members =
      [
        ("expectedDid", { any with reference = Some "KbDid" });
        ("expectedName", { any with kinds = Some [ String ] });
        ("kbId", { any with kinds = Some [ String ] });
        ("redirectUri", { any with kinds = Some [ String ] });
        ("target", { any with reference = Some "HttpEndpoint" });
      ];
    closed =
      Some [ "expectedDid"; "expectedName"; "kbId"; "redirectUri"; "target" ];
  }

let shape_48 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Group
            ( [
                [ Step ([ (43, 43); (47, 57); (65, 90); (97, 122) ], 4, Some 4) ];
              ],
              0,
              None );
          Group
            ( [
                [
                  Step ([ (43, 43); (47, 57); (65, 90); (97, 122) ], 1, Some 1);
                  Step
                    ([ (65, 65); (81, 81); (103, 103); (119, 119) ], 1, Some 1);
                  Step ([ (61, 61) ], 1, Some 1);
                  Step ([ (61, 61) ], 1, Some 1);
                ];
                [
                  Step ([ (43, 43); (47, 57); (65, 90); (97, 122) ], 2, Some 2);
                  Step
                    ( [
                        (48, 48);
                        (52, 52);
                        (56, 56);
                        (65, 65);
                        (69, 69);
                        (73, 73);
                        (77, 77);
                        (81, 81);
                        (85, 85);
                        (89, 89);
                        (99, 99);
                        (103, 103);
                        (107, 107);
                        (111, 111);
                        (115, 115);
                        (119, 119);
                      ],
                      1,
                      Some 1 );
                  Step ([ (61, 61) ], 1, Some 1);
                ];
              ],
              0,
              Some 1 );
        ];
  }

let shape_49 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "op" ];
    members =
      [
        ("item", { any with reference = Some "AnnotationBody" });
        ("newItem", { any with reference = Some "AnnotationBody" });
        ("oldItem", { any with reference = Some "AnnotationBody" });
        ( "op",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"add\"";
                  `Stringlit "\"remove\"";
                  `Stringlit "\"replace\"";
                ];
          } );
      ];
    held = Some [ "item"; "newItem"; "oldItem"; "op" ];
  }

let shape_50 () = { any with kinds = Some [ Object ] }

let shape_51 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotationId"; "resourceId"; "defaultTitle"; "entityTypes" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("defaultTitle", { any with kinds = Some [ String ] });
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "annotationId"; "defaultTitle"; "entityTypes"; "resourceId" ];
  }

let shape_52 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotationId"; "resourceId"; "operations" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("annotationId", { any with reference = Some "AnnotationId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ( "operations",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "BindBodyOperation" };
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held =
      Some
        [ "_userId"; "annotationId"; "instrument"; "operations"; "resourceId" ];
  }

let shape_53 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "BodyOperationAdd" };
        { any with reference = Some "BodyOperationRemove" };
        { any with reference = Some "BodyOperationReplace" };
      ];
  }

let shape_54 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "op"; "item" ];
    members =
      [
        ("item", { any with reference = Some "AnnotationBody" });
        ( "op",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"add\"" ];
          } );
      ];
    held = Some [ "item"; "op" ];
  }

let shape_55 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "op"; "item" ];
    members =
      [
        ("item", { any with reference = Some "AnnotationBody" });
        ( "op",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"remove\"" ];
          } );
      ];
    held = Some [ "item"; "op" ];
  }

let shape_56 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "op"; "oldItem"; "newItem" ];
    members =
      [
        ("newItem", { any with reference = Some "AnnotationBody" });
        ("oldItem", { any with reference = Some "AnnotationBody" });
        ( "op",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"replace\"" ];
          } );
      ];
    held = Some [ "newItem"; "oldItem"; "op" ];
  }

let shape_57 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"assessing\"";
          `Stringlit "\"bookmarking\"";
          `Stringlit "\"classifying\"";
          `Stringlit "\"commenting\"";
          `Stringlit "\"describing\"";
          `Stringlit "\"editing\"";
          `Stringlit "\"highlighting\"";
          `Stringlit "\"identifying\"";
          `Stringlit "\"linking\"";
          `Stringlit "\"moderating\"";
          `Stringlit "\"questioning\"";
          `Stringlit "\"replying\"";
          `Stringlit "\"tagging\"";
        ];
  }

let shape_58 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "annotationId" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "annotationId"; "resourceId" ];
  }

let shape_59 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [
        ( "response",
          { any with reference = Some "GetAnnotationHistoryResponse" } );
      ];
    held = Some [ "response" ];
  }

let shape_60 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "annotationId" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "annotationId"; "resourceId" ];
  }

let shape_61 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [ ("response", { any with reference = Some "GetAnnotationResponse" }) ];
    held = Some [ "response" ];
  }

let shape_62 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotationId" ];
    members =
      [
        ("anchorRect", { any with reference = Some "AnchorRect" });
        ("annotationId", { any with reference = Some "AnnotationId" });
      ];
    held = Some [ "anchorRect"; "annotationId" ];
  }

let shape_63 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ( "conversationIds",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 200;
            items = Some { any with reference = Some "ConversationId" };
          } );
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "200";
          } );
        ( "offset",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "conversationIds"; "limit"; "offset" ];
  }

let shape_64 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [
        ("response", { any with reference = Some "ListConversationsResponse" });
      ];
    held = Some [ "response" ];
  }

let shape_65 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "CommandError" };
        {
          any with
          kinds = Some [ Object ];
          required = [ "path" ];
          members = [ ("path", { any with kinds = Some [ String ] }) ];
          held = Some [ "path" ];
        };
      ];
  }

let shape_66 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "path" ];
    members =
      [
        ("path", { any with kinds = Some [ String ] });
        ( "sort",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"name\"";
                  `Stringlit "\"mtime\"";
                  `Stringlit "\"annotationCount\"";
                ];
          } );
      ];
    held = Some [ "path"; "sort" ];
  }

let shape_67 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [
        ( "response",
          { any with reference = Some "BrowseDirectoryResultResponse" } );
      ];
    held = Some [ "response" ];
  }

let shape_68 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "path"; "entries" ];
    members =
      [
        ( "entries",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "DirectoryEntry" };
          } );
        ("path", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "entries"; "path" ];
  }

let shape_69 () = { any with kinds = Some [ Object ] }

let shape_70 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [
        ( "response",
          {
            any with
            kinds = Some [ Object ];
            required = [ "engines" ];
            members =
              [
                ( "engines",
                  {
                    any with
                    kinds = Some [ Array ];
                    items = Some { any with reference = Some "EngineEntry" };
                  } );
              ];
            held = Some [ "engines" ];
          } );
      ];
    held = Some [ "response" ];
  }

let shape_71 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "entityType" ];
    members = [ ("entityType", { any with kinds = Some [ String ] }) ];
    held = Some [ "entityType" ];
  }

let shape_72 () = { any with kinds = Some [ Object ] }

let shape_73 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [ ("response", { any with reference = Some "GetEntityTypesResponse" }) ];
    held = Some [ "response" ];
  }

let shape_74 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId" ];
    members =
      [
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
        ("type", { any with kinds = Some [ String ] });
        ("userId", { any with reference = Some "UserId" });
      ];
    held = Some [ "limit"; "resourceId"; "type"; "userId" ];
  }

let shape_75 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [ ("response", { any with reference = Some "GetEventsResponse" }) ];
    held = Some [ "response" ];
  }

let shape_76 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "url" ];
    members =
      [
        ("resourceId", { any with reference = Some "ResourceId" });
        ("url", { any with kinds = Some [ String ] });
      ];
    held = Some [ "resourceId"; "url" ];
  }

let shape_77 () = { any with kinds = Some [ Object ] }

let shape_78 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members = [ ("response", { any with reference = Some "KbDescription" }) ];
    held = Some [ "response" ];
  }

let shape_79 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "href" ];
    members =
      [
        ("href", { any with kinds = Some [ String ] });
        ("label", { any with kinds = Some [ String ] });
      ];
    held = Some [ "href"; "label" ];
  }

let shape_80 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "panel" ];
    members =
      [
        ("anchorRect", { any with reference = Some "AnchorRect" });
        ("motivation", { any with reference = Some "Motivation" });
        ("panel", { any with kinds = Some [ String ] });
        ("scrollToAnnotationId", { any with reference = Some "AnnotationId" });
      ];
    held = Some [ "anchorRect"; "motivation"; "panel"; "scrollToAnnotationId" ];
  }

let shape_81 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "panel" ];
    members = [ ("panel", { any with kinds = Some [ String ] }) ];
    held = Some [ "panel" ];
  }

let shape_82 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ( "dids",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 500;
            items = Some { any with reference = Some "UserId" };
          } );
      ];
    closed = Some [ "dids" ];
  }

let shape_83 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [
        ( "response",
          {
            any with
            kinds = Some [ Object ];
            required = [ "profiles" ];
            members =
              [
                ( "profiles",
                  {
                    any with
                    kinds = Some [ Array ];
                    items = Some { any with reference = Some "Agent" };
                  } );
              ];
            closed = Some [ "profiles" ];
          } );
      ];
    held = Some [ "response" ];
  }

let shape_84 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId" ];
    members = [ ("resourceId", { any with reference = Some "ResourceId" }) ];
    held = Some [ "resourceId" ];
  }

let shape_85 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId" ];
    members = [ ("resourceId", { any with reference = Some "ResourceId" }) ];
    held = Some [ "resourceId" ];
  }

let shape_86 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "oldIndex"; "newIndex" ];
    members =
      [
        ( "newIndex",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "oldIndex",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "newIndex"; "oldIndex" ];
  }

let shape_87 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId" ];
    members = [ ("resourceId", { any with reference = Some "ResourceId" }) ];
    held = Some [ "resourceId" ];
  }

let shape_88 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [
        ( "response",
          {
            any with
            kinds = Some [ Object ];
            required = [ "resource"; "lastSequence" ];
            members =
              [
                ( "lastSequence",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
                ("resource", { any with reference = Some "ResourceDescriptor" });
              ];
            closed = Some [ "lastSequence"; "resource" ];
          } );
      ];
    held = Some [ "response" ];
  }

let shape_89 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId" ];
    members = [ ("resourceId", { any with reference = Some "ResourceId" }) ];
    held = Some [ "resourceId" ];
  }

let shape_90 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ("archived", { any with kinds = Some [ Boolean ] });
        ("entityType", { any with kinds = Some [ String ] });
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ("madeForConversation", { any with kinds = Some [ Boolean ] });
        ( "offset",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held =
      Some
        [ "archived"; "entityType"; "limit"; "madeForConversation"; "offset" ];
  }

let shape_91 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [ ("response", { any with reference = Some "ListResourcesResponse" }) ];
    held = Some [ "response" ];
  }

let shape_92 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "path" ];
    members =
      [
        ("path", { any with kinds = Some [ String ] });
        ("reason", { any with kinds = Some [ String ] });
      ];
    held = Some [ "path"; "reason" ];
  }

let shape_93 () = { any with kinds = Some [ Object ] }

let shape_94 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [ ("response", { any with reference = Some "GetTagSchemasResponse" }) ];
    held = Some [ "response" ];
  }

let shape_95 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ( "subscribers",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "subscribers" ];
  }

let shape_96 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "channel"; "payload" ];
    members =
      [
        ("channel", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("clientId", { any with kinds = Some [ String ] });
        ( "correlationId",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ("payload", { any with kinds = Some [ Object ] });
        ("scope", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "channel"; "clientId"; "correlationId"; "payload"; "scope" ];
  }

let shape_97 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "event"; "id"; "data" ];
    members =
      [
        ("data", { any with reference = Some "BusFrame" });
        ( "event",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"bus-event\"" ];
          } );
        ( "id",
          {
            any with
            kinds = Some [ String ];
            variants =
              [
                { any with reference = Some "PersistedEventId" };
                { any with reference = Some "ReplyEventId" };
                { any with reference = Some "EphemeralEventId" };
              ];
          } );
      ];
    closed = Some [ "data"; "event"; "id" ];
  }

let shape_98 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "channel"; "payload" ];
    members =
      [
        ("channel", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "correlationId",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ("payload", { any with kinds = Some [ Object ] });
        ("scope", { any with reference = Some "ResourceId" });
      ];
    closed = Some [ "channel"; "correlationId"; "payload"; "scope" ];
  }

let shape_99 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "event"; "data" ];
    members =
      [
        ("data", { any with kinds = Some [ String ]; max_length = Some 0 });
        ( "event",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"ping\"" ];
          } );
      ];
    closed = Some [ "data"; "event" ];
  }

let shape_100 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "scope"; "reason" ];
    members =
      [
        ("lastSeenId", { any with kinds = Some [ String ] });
        ( "metadata",
          {
            any with
            kinds = Some [ Object ];
            required = [ "sequenceNumber" ];
            members =
              [
                ( "sequenceNumber",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "0";
                    maximum = Some "9007199254740991";
                  } );
              ];
            closed = Some [ "sequenceNumber" ];
          } );
        ( "reason",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"no-last-event-id\"";
                  `Stringlit "\"unparseable-last-event-id\"";
                  `Stringlit "\"scope-mismatch\"";
                  `Stringlit "\"retention-exceeded\"";
                  `Stringlit "\"query-error\"";
                ];
          } );
        ("scope", { any with reference = Some "ResourceId" });
      ];
    closed = Some [ "lastSeenId"; "metadata"; "reason"; "scope" ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          required = [ "metadata" ];
          members =
            [
              ( "reason",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"no-last-event-id\"" ];
                } );
            ];
          held = Some [ "reason" ];
          not_all = [ [ "lastSeenId" ] ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "lastSeenId" ];
          members =
            [
              ( "reason",
                {
                  any with
                  kinds = Some [ String ];
                  enum =
                    Some
                      [
                        `Stringlit "\"unparseable-last-event-id\"";
                        `Stringlit "\"scope-mismatch\"";
                        `Stringlit "\"retention-exceeded\"";
                      ];
                } );
            ];
          held = Some [ "reason" ];
          not_all = [ [ "metadata" ] ];
        };
        {
          any with
          kinds = Some [ Object ];
          members =
            [
              ( "reason",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"query-error\"" ];
                } );
            ];
          held = Some [ "reason" ];
          not_all = [ [ "metadata" ] ];
        };
      ];
  }

let shape_101 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "BusEventMessage" };
        { any with reference = Some "BusPingMessage" };
      ];
  }

let shape_102 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "clientId" ];
    members =
      [
        ("clientId", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "global",
          {
            any with
            kinds = Some [ Array ];
            items =
              Some { any with kinds = Some [ String ]; min_length = Some 1 };
          } );
        ( "pendingReplies",
          {
            any with
            kinds = Some [ Array ];
            max_items = Some 256;
            items =
              Some { any with kinds = Some [ String ]; min_length = Some 1 };
          } );
        ( "scoped",
          {
            any with
            kinds = Some [ Array ];
            max_items = Some 512;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "scope"; "channels" ];
                  members =
                    [
                      ( "channels",
                        {
                          any with
                          kinds = Some [ Array ];
                          min_items = Some 1;
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ String ];
                                min_length = Some 1;
                              };
                        } );
                      ("lastEventId", { any with kinds = Some [ String ] });
                      ("scope", { any with reference = Some "ResourceId" });
                    ];
                  closed = Some [ "channels"; "lastEventId"; "scope" ];
                };
          } );
      ];
    closed = Some [ "clientId"; "global"; "pendingReplies"; "scoped" ];
  }

let shape_103 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"pending\"";
          `Stringlit "\"ready\"";
          `Stringlit "\"failed\"";
        ];
  }

let shape_104 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step
            ([ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ], 1, Some 128);
        ];
  }

let shape_105 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "payload" ];
    members =
      [
        ("payload", { any with reference = Some "JobCancelAcceptedPayload" });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"job:cancel-accepted\"" ];
          } );
      ];
    closed = Some [ "payload"; "type" ];
  }

let shape_106 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "requestId" ];
    members =
      [
        ("reason", { any with kinds = Some [ String ] });
        ("requestId", { any with reference = Some "RequestId" });
      ];
    closed = Some [ "reason"; "requestId" ];
  }

let shape_107 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "payload" ];
    members =
      [
        ("payload", { any with reference = Some "JobCancelledPayload" });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"job:cancelled\"" ];
          } );
      ];
    closed = Some [ "payload"; "type" ];
  }

let shape_108 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"yield:created\"";
          `Stringlit "\"yield:cloned\"";
          `Stringlit "\"yield:updated\"";
          `Stringlit "\"yield:moved\"";
          `Stringlit "\"yield:representation-added\"";
          `Stringlit "\"yield:representation-removed\"";
          `Stringlit "\"yield:turn-added\"";
          `Stringlit "\"yield:create\"";
          `Stringlit "\"yield:clone-persist\"";
          `Stringlit "\"yield:update\"";
          `Stringlit "\"yield:clone\"";
          `Stringlit "\"yield:clone-token-requested\"";
          `Stringlit "\"yield:clone-resource-requested\"";
          `Stringlit "\"yield:clone-create\"";
          `Stringlit "\"yield:create-ok\"";
          `Stringlit "\"yield:create-failed\"";
          `Stringlit "\"yield:clone-persist-ok\"";
          `Stringlit "\"yield:clone-persist-failed\"";
          `Stringlit "\"yield:update-ok\"";
          `Stringlit "\"yield:update-failed\"";
          `Stringlit "\"yield:clone-token-generated\"";
          `Stringlit "\"yield:clone-token-failed\"";
          `Stringlit "\"yield:clone-resource-result\"";
          `Stringlit "\"yield:clone-resource-failed\"";
          `Stringlit "\"yield:clone-created\"";
          `Stringlit "\"yield:clone-create-failed\"";
          `Stringlit "\"yield:add-turn\"";
          `Stringlit "\"yield:add-turn-ok\"";
          `Stringlit "\"yield:add-turn-failed\"";
          `Stringlit "\"mark:added\"";
          `Stringlit "\"mark:removed\"";
          `Stringlit "\"mark:body-updated\"";
          `Stringlit "\"mark:entity-tag-added\"";
          `Stringlit "\"mark:entity-tag-removed\"";
          `Stringlit "\"mark:archived\"";
          `Stringlit "\"mark:unarchived\"";
          `Stringlit "\"mark:conversation-named\"";
          `Stringlit "\"mark:create-request\"";
          `Stringlit "\"mark:delete\"";
          `Stringlit "\"mark:update-body\"";
          `Stringlit "\"mark:archive\"";
          `Stringlit "\"mark:unarchive\"";
          `Stringlit "\"mark:update-entity-types\"";
          `Stringlit "\"mark:create-ok\"";
          `Stringlit "\"mark:create-failed\"";
          `Stringlit "\"mark:commit\"";
          `Stringlit "\"mark:commit-ok\"";
          `Stringlit "\"mark:commit-failed\"";
          `Stringlit "\"mark:delete-ok\"";
          `Stringlit "\"mark:delete-failed\"";
          `Stringlit "\"mark:archive-ok\"";
          `Stringlit "\"mark:archive-failed\"";
          `Stringlit "\"mark:unarchive-ok\"";
          `Stringlit "\"mark:unarchive-failed\"";
          `Stringlit "\"mark:update-entity-types-ok\"";
          `Stringlit "\"mark:update-entity-types-failed\"";
          `Stringlit "\"mark:name-conversation\"";
          `Stringlit "\"mark:name-conversation-ok\"";
          `Stringlit "\"mark:name-conversation-failed\"";
          `Stringlit "\"mark:body-update-failed\"";
          `Stringlit "\"mark:requested\"";
          `Stringlit "\"mark:submit\"";
          `Stringlit "\"mark:create-error\"";
          `Stringlit "\"mark:delete-error\"";
          `Stringlit "\"bind:body-error\"";
          `Stringlit "\"frame:entity-type-added\"";
          `Stringlit "\"frame:tag-schema-added\"";
          `Stringlit "\"frame:add-entity-type\"";
          `Stringlit "\"frame:add-tag-schema\"";
          `Stringlit "\"frame:entity-type-add-ok\"";
          `Stringlit "\"frame:entity-type-add-failed\"";
          `Stringlit "\"frame:tag-schema-add-ok\"";
          `Stringlit "\"frame:tag-schema-add-failed\"";
          `Stringlit "\"principal:profiled\"";
          `Stringlit "\"principal:profile\"";
          `Stringlit "\"bind:initiate\"";
          `Stringlit "\"bind:update-body\"";
          `Stringlit "\"bind:body-updated\"";
          `Stringlit "\"bind:body-update-failed\"";
          `Stringlit "\"match:search-requested\"";
          `Stringlit "\"match:search-results\"";
          `Stringlit "\"match:search-failed\"";
          `Stringlit "\"match:resources-requested\"";
          `Stringlit "\"match:resources-result\"";
          `Stringlit "\"match:resources-failed\"";
          `Stringlit "\"match:limits-requested\"";
          `Stringlit "\"match:limits-result\"";
          `Stringlit "\"match:limits-failed\"";
          `Stringlit "\"gather:requested\"";
          `Stringlit "\"gather:complete\"";
          `Stringlit "\"gather:failed\"";
          `Stringlit "\"gather:resource-requested\"";
          `Stringlit "\"gather:resource-complete\"";
          `Stringlit "\"gather:resource-failed\"";
          `Stringlit "\"gather:summary-requested\"";
          `Stringlit "\"gather:summary-result\"";
          `Stringlit "\"gather:summary-failed\"";
          `Stringlit "\"gather:referenced-by-requested\"";
          `Stringlit "\"gather:referenced-by-result\"";
          `Stringlit "\"gather:referenced-by-failed\"";
          `Stringlit "\"gather:limits-requested\"";
          `Stringlit "\"gather:limits-result\"";
          `Stringlit "\"gather:limits-failed\"";
          `Stringlit "\"browse:resource-requested\"";
          `Stringlit "\"browse:resource-result\"";
          `Stringlit "\"browse:resource-failed\"";
          `Stringlit "\"browse:resources-requested\"";
          `Stringlit "\"browse:resources-result\"";
          `Stringlit "\"browse:resources-failed\"";
          `Stringlit "\"browse:annotation-requested\"";
          `Stringlit "\"browse:annotation-result\"";
          `Stringlit "\"browse:annotation-failed\"";
          `Stringlit "\"browse:events-requested\"";
          `Stringlit "\"browse:events-result\"";
          `Stringlit "\"browse:events-failed\"";
          `Stringlit "\"browse:annotation-history-requested\"";
          `Stringlit "\"browse:annotation-history-result\"";
          `Stringlit "\"browse:annotation-history-failed\"";
          `Stringlit "\"browse:entity-types-requested\"";
          `Stringlit "\"browse:entity-types-result\"";
          `Stringlit "\"browse:entity-types-failed\"";
          `Stringlit "\"browse:tag-schemas-requested\"";
          `Stringlit "\"browse:tag-schemas-result\"";
          `Stringlit "\"browse:tag-schemas-failed\"";
          `Stringlit "\"browse:engines-requested\"";
          `Stringlit "\"browse:engines-result\"";
          `Stringlit "\"browse:engines-failed\"";
          `Stringlit "\"browse:profiles-requested\"";
          `Stringlit "\"browse:profiles-result\"";
          `Stringlit "\"browse:profiles-failed\"";
          `Stringlit "\"browse:kb-requested\"";
          `Stringlit "\"browse:kb-result\"";
          `Stringlit "\"browse:kb-failed\"";
          `Stringlit "\"browse:directory-requested\"";
          `Stringlit "\"browse:directory-result\"";
          `Stringlit "\"browse:directory-failed\"";
          `Stringlit "\"browse:conversations-requested\"";
          `Stringlit "\"browse:conversations-result\"";
          `Stringlit "\"browse:conversations-failed\"";
          `Stringlit "\"browse:click\"";
          `Stringlit "\"browse:resource-open\"";
          `Stringlit "\"browse:resource-viewed\"";
          `Stringlit "\"browse:entity-type-clicked\"";
          `Stringlit "\"panel:toggle\"";
          `Stringlit "\"panel:open\"";
          `Stringlit "\"panel:close\"";
          `Stringlit "\"shell:sidebar-toggle\"";
          `Stringlit "\"tabs:close\"";
          `Stringlit "\"tabs:reorder\"";
          `Stringlit "\"nav:link-clicked\"";
          `Stringlit "\"nav:push\"";
          `Stringlit "\"nav:external\"";
          `Stringlit "\"beckon:hover\"";
          `Stringlit "\"beckon:focus\"";
          `Stringlit "\"beckon:sparkle\"";
          `Stringlit "\"job:assigned\"";
          `Stringlit "\"job:cancel-accepted\"";
          `Stringlit "\"job:released\"";
          `Stringlit "\"job:completed\"";
          `Stringlit "\"job:failed\"";
          `Stringlit "\"job:cancelled\"";
          `Stringlit "\"job:append\"";
          `Stringlit "\"job:append-ok\"";
          `Stringlit "\"job:append-failed\"";
          `Stringlit "\"job:report-progress\"";
          `Stringlit "\"job:checkpoint\"";
          `Stringlit "\"job:announce\"";
          `Stringlit "\"job:status-requested\"";
          `Stringlit "\"job:list-requested\"";
          `Stringlit "\"job:create\"";
          `Stringlit "\"job:ask\"";
          `Stringlit "\"job:take\"";
          `Stringlit "\"job:claim\"";
          `Stringlit "\"job:settle\"";
          `Stringlit "\"job:cancel-requested\"";
          `Stringlit "\"job:register-workers\"";
          `Stringlit "\"job:workers-requested\"";
          `Stringlit "\"job:status-result\"";
          `Stringlit "\"job:status-failed\"";
          `Stringlit "\"job:list-result\"";
          `Stringlit "\"job:list-failed\"";
          `Stringlit "\"job:created\"";
          `Stringlit "\"job:create-failed\"";
          `Stringlit "\"job:ask-ok\"";
          `Stringlit "\"job:ask-failed\"";
          `Stringlit "\"job:take-ok\"";
          `Stringlit "\"job:take-failed\"";
          `Stringlit "\"job:claimed\"";
          `Stringlit "\"job:claim-failed\"";
          `Stringlit "\"job:settle-ok\"";
          `Stringlit "\"job:settle-failed\"";
          `Stringlit "\"job:cancel-ok\"";
          `Stringlit "\"job:cancel-failed\"";
          `Stringlit "\"job:register-workers-ok\"";
          `Stringlit "\"job:register-workers-failed\"";
          `Stringlit "\"job:workers-result\"";
          `Stringlit "\"job:workers-failed\"";
          `Stringlit "\"conversation:run-started\"";
          `Stringlit "\"conversation:tools-called\"";
          `Stringlit "\"conversation:tool-returned\"";
          `Stringlit "\"conversation:run-ended\"";
          `Stringlit "\"conversation:start-run\"";
          `Stringlit "\"conversation:start-run-ok\"";
          `Stringlit "\"conversation:start-run-failed\"";
          `Stringlit "\"conversation:call-tools\"";
          `Stringlit "\"conversation:call-tools-ok\"";
          `Stringlit "\"conversation:call-tools-failed\"";
          `Stringlit "\"conversation:return-tool\"";
          `Stringlit "\"conversation:return-tool-ok\"";
          `Stringlit "\"conversation:return-tool-failed\"";
          `Stringlit "\"conversation:end-run\"";
          `Stringlit "\"conversation:end-run-ok\"";
          `Stringlit "\"conversation:end-run-failed\"";
          `Stringlit "\"weave:applied\"";
          `Stringlit "\"smelt:settled\"";
          `Stringlit "\"weave:rebuild\"";
          `Stringlit "\"weave:rebuild-ok\"";
          `Stringlit "\"weave:rebuild-failed\"";
          `Stringlit "\"settings:theme-changed\"";
          `Stringlit "\"settings:line-numbers-toggled\"";
          `Stringlit "\"settings:locale-changed\"";
          `Stringlit "\"settings:hover-delay-changed\"";
          `Stringlit "\"bus:resume-gap\"";
          `Stringlit "\"session:joined\"";
          `Stringlit "\"session:left\"";
        ];
  }

let shape_109 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ( "heldJobStallCheckMs",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "heldJobStallMs",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "jobClaimTimeoutMs",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "markCommitAgainMs",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "markCommitTimeoutMs",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    closed =
      Some
        [
          "heldJobStallCheckMs";
          "heldJobStallMs";
          "jobClaimTimeoutMs";
          "markCommitAgainMs";
          "markCommitTimeoutMs";
        ];
  }

let shape_110 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "code"; "message" ];
    members =
      [
        ( "code",
          {
            any with
            kinds = Some [ String; Null ];
            variants =
              [
                { any with kinds = Some [ Null ] };
                {
                  any with
                  kinds = Some [ String ];
                  enum =
                    Some
                      [
                        `Stringlit "\"bus.timeout\"";
                        `Stringlit "\"bus.rejected\"";
                        `Stringlit "\"bus.closed\"";
                        `Stringlit "\"bus.not-found\"";
                        `Stringlit "\"bus.unsubscribed\"";
                        `Stringlit "\"bus.peer-unavailable\"";
                        `Stringlit "\"bus.not-registered\"";
                        `Stringlit "\"bus.none-pending\"";
                      ];
                };
              ];
          } );
        ("message", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "code"; "message" ];
  }

let shape_111 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "$comment"; "states" ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "states",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "state"; "meaning"; "moves" ];
                  members =
                    [
                      ( "meaning",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                      ( "moves",
                        {
                          any with
                          kinds = Some [ Array ];
                          items =
                            Some { any with reference = Some "ConnectionState" };
                        } );
                      ("state", { any with reference = Some "ConnectionState" });
                    ];
                  closed = Some [ "meaning"; "moves"; "state" ];
                };
          } );
      ];
    closed = Some [ "$comment"; "states" ];
  }

let shape_112 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "$comment"; "defaults" ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "defaults",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "method"; "parameter"; "value"; "docs" ];
                  members =
                    [
                      ( "docs",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                      ( "method",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (97, 122) ], 1, Some 1);
                                Step ([ (65, 90); (97, 122) ], 0, None);
                                Step ([ (46, 46) ], 1, Some 1);
                                Step ([ (97, 122) ], 1, Some 1);
                                Step ([ (65, 90); (97, 122) ], 0, None);
                              ];
                        } );
                      ( "option",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                      ( "parameter",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                      ( "schema",
                        {
                          any with
                          kinds = Some [ Object ];
                          variants =
                            [
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "$ref" ];
                                members =
                                  [
                                    ( "$ref",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (104, 104) ], 1, Some 1);
                                              Step ([ (116, 116) ], 1, Some 1);
                                              Step ([ (116, 116) ], 1, Some 1);
                                              Step ([ (112, 112) ], 1, Some 1);
                                              Step ([ (115, 115) ], 1, Some 1);
                                              Step ([ (58, 58) ], 1, Some 1);
                                              Step ([ (47, 47) ], 1, Some 1);
                                              Step ([ (47, 47) ], 1, Some 1);
                                              Step ([ (120, 120) ], 1, Some 1);
                                              Step ([ (121, 121) ], 1, Some 1);
                                              Step ([ (110, 110) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (108, 108) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (103, 103) ], 1, Some 1);
                                              Step ([ (46, 46) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (114, 114) ], 1, Some 1);
                                              Step ([ (103, 103) ], 1, Some 1);
                                              Step ([ (47, 47) ], 1, Some 1);
                                              Step ([ (112, 112) ], 1, Some 1);
                                              Step ([ (114, 114) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (116, 116) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (99, 99) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (108, 108) ], 1, Some 1);
                                              Step ([ (47, 47) ], 1, Some 1);
                                              Step ([ (65, 90) ], 1, Some 1);
                                              Step
                                                ( [ (65, 90); (97, 122) ],
                                                  0,
                                                  None );
                                              Step ([ (46, 46) ], 1, Some 1);
                                              Step ([ (106, 106) ], 1, Some 1);
                                              Step ([ (115, 115) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (110, 110) ], 1, Some 1);
                                              Group
                                                ( [
                                                    [
                                                      Step
                                                        ([ (35, 35) ], 1, Some 1);
                                                      Group
                                                        ( [
                                                            [
                                                              Step
                                                                ( [ (47, 47) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (112, 112) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (114, 114) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (111, 111) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (112, 112) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (101, 101) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (114, 114) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (116, 116) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (105, 105) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (101, 101) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (115, 115) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (47, 47) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (97, 122) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [
                                                                    (65, 90);
                                                                    (97, 122);
                                                                  ],
                                                                  0,
                                                                  None );
                                                            ];
                                                          ],
                                                          1,
                                                          None );
                                                    ];
                                                  ],
                                                  0,
                                                  Some 1 );
                                            ];
                                      } );
                                    ( "typeArguments",
                                      {
                                        any with
                                        kinds = Some [ Object ];
                                        values =
                                          Some
                                            {
                                              any with
                                              kinds = Some [ Object ];
                                              variants =
                                                [
                                                  {
                                                    any with
                                                    kinds = Some [ Object ];
                                                    required =
                                                      [ "typeParameter" ];
                                                    members =
                                                      [
                                                        ( "typeParameter",
                                                          {
                                                            any with
                                                            kinds =
                                                              Some [ String ];
                                                            pattern =
                                                              Some
                                                                [
                                                                  Step
                                                                    ( [
                                                                        (65, 90);
                                                                      ],
                                                                      1,
                                                                      Some 1 );
                                                                  Step
                                                                    ( [
                                                                        (65, 90);
                                                                        (97, 122);
                                                                      ],
                                                                      0,
                                                                      None );
                                                                ];
                                                          } );
                                                      ];
                                                    closed =
                                                      Some [ "typeParameter" ];
                                                  };
                                                  {
                                                    any with
                                                    kinds = Some [ Object ];
                                                    required = [ "decided" ];
                                                    members =
                                                      [
                                                        ( "decided",
                                                          {
                                                            any with
                                                            kinds =
                                                              Some [ Object ];
                                                            required =
                                                              [ "by"; "in" ];
                                                            members =
                                                              [
                                                                ( "by",
                                                                  {
                                                                    any with
                                                                    kinds =
                                                                      Some
                                                                        [
                                                                          Object;
                                                                        ];
                                                                    variants =
                                                                      [
                                                                        {
                                                                          any with
                                                                          kinds =
                                                                            Some
                                                                              [
                                                                                Object;
                                                                              ];
                                                                          required =
                                                                            [
                                                                              "member";
                                                                            ];
                                                                          members =
                                                                            [
                                                                              ( "member",
                                                                                {
                                                                                any
                                                                                with
                                                                                kinds =
                                                                                Some
                                                                                [
                                                                                String;
                                                                                ];
                                                                                min_length =
                                                                                Some
                                                                                1;
                                                                                }
                                                                              );
                                                                            ];
                                                                          closed =
                                                                            Some
                                                                              [
                                                                                "member";
                                                                              ];
                                                                        };
                                                                        {
                                                                          any with
                                                                          kinds =
                                                                            Some
                                                                              [
                                                                                Object;
                                                                              ];
                                                                          required =
                                                                            [
                                                                              "parameter";
                                                                            ];
                                                                          members =
                                                                            [
                                                                              ( "parameter",
                                                                                {
                                                                                any
                                                                                with
                                                                                kinds =
                                                                                Some
                                                                                [
                                                                                String;
                                                                                ];
                                                                                pattern =
                                                                                Some
                                                                                [
                                                                                Step
                                                                                ( 
                                                                                [
                                                                                ( 
                                                                                97,
                                                                                122
                                                                                );
                                                                                ],
                                                                                1,
                                                                                Some
                                                                                1
                                                                                );
                                                                                Step
                                                                                ( 
                                                                                [
                                                                                ( 
                                                                                65,
                                                                                90
                                                                                );
                                                                                ( 
                                                                                97,
                                                                                122
                                                                                );
                                                                                ],
                                                                                0,
                                                                                None
                                                                                );
                                                                                ];
                                                                                }
                                                                              );
                                                                            ];
                                                                          closed =
                                                                            Some
                                                                              [
                                                                                "parameter";
                                                                              ];
                                                                        };
                                                                      ];
                                                                  } );
                                                                ( "in",
                                                                  {
                                                                    any with
                                                                    kinds =
                                                                      Some
                                                                        [
                                                                          String;
                                                                        ];
                                                                    enum =
                                                                      Some
                                                                        [
                                                                          `Stringlit
                                                                            "\"takes\"";
                                                                          `Stringlit
                                                                            "\"channels\"";
                                                                          `Stringlit
                                                                            "\"request\"";
                                                                          `Stringlit
                                                                            "\"result\"";
                                                                        ];
                                                                  } );
                                                              ];
                                                            closed =
                                                              Some
                                                                [ "by"; "in" ];
                                                          } );
                                                      ];
                                                    closed = Some [ "decided" ];
                                                  };
                                                ];
                                            };
                                        min_members = Some 1;
                                      } );
                                  ];
                                closed = Some [ "$ref"; "typeArguments" ];
                              };
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "type"; "description" ];
                                members =
                                  [
                                    ( "description",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (0, 1114111) ], 0, None);
                                              Step
                                                ( [
                                                    (0, 8);
                                                    (14, 31);
                                                    (33, 159);
                                                    (161, 5759);
                                                    (5761, 8191);
                                                    (8203, 8231);
                                                    (8234, 8238);
                                                    (8240, 8286);
                                                    (8288, 12287);
                                                    (12289, 65278);
                                                    (65280, 1114111);
                                                  ],
                                                  1,
                                                  Some 1 );
                                              Step ([ (0, 1114111) ], 0, None);
                                            ];
                                      } );
                                    ( "format",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        enum =
                                          Some [ `Stringlit "\"date-time\"" ];
                                      } );
                                    ( "maximum",
                                      {
                                        any with
                                        kinds = Some [ Integer ];
                                        minimum = Some "-9007199254740991";
                                        maximum = Some "9007199254740991";
                                      } );
                                    ( "minimum",
                                      {
                                        any with
                                        kinds = Some [ Integer ];
                                        minimum = Some "-9007199254740991";
                                        maximum = Some "9007199254740991";
                                      } );
                                    ( "type",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        enum =
                                          Some
                                            [
                                              `Stringlit "\"integer\"";
                                              `Stringlit "\"string\"";
                                              `Stringlit "\"boolean\"";
                                            ];
                                      } );
                                  ];
                                closed =
                                  Some
                                    [
                                      "description";
                                      "format";
                                      "maximum";
                                      "minimum";
                                      "type";
                                    ];
                              };
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "typeParameter" ];
                                members =
                                  [
                                    ( "typeParameter",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (65, 90) ], 1, Some 1);
                                              Step
                                                ( [ (65, 90); (97, 122) ],
                                                  0,
                                                  None );
                                            ];
                                      } );
                                  ];
                                closed = Some [ "typeParameter" ];
                              };
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "decided" ];
                                members =
                                  [
                                    ( "decided",
                                      {
                                        any with
                                        kinds = Some [ Object ];
                                        required = [ "by"; "in" ];
                                        members =
                                          [
                                            ( "by",
                                              {
                                                any with
                                                kinds = Some [ Object ];
                                                variants =
                                                  [
                                                    {
                                                      any with
                                                      kinds = Some [ Object ];
                                                      required = [ "member" ];
                                                      members =
                                                        [
                                                          ( "member",
                                                            {
                                                              any with
                                                              kinds =
                                                                Some [ String ];
                                                              min_length =
                                                                Some 1;
                                                            } );
                                                        ];
                                                      closed = Some [ "member" ];
                                                    };
                                                    {
                                                      any with
                                                      kinds = Some [ Object ];
                                                      required = [ "parameter" ];
                                                      members =
                                                        [
                                                          ( "parameter",
                                                            {
                                                              any with
                                                              kinds =
                                                                Some [ String ];
                                                              pattern =
                                                                Some
                                                                  [
                                                                    Step
                                                                      ( [
                                                                          ( 97,
                                                                            122
                                                                          );
                                                                        ],
                                                                        1,
                                                                        Some 1
                                                                      );
                                                                    Step
                                                                      ( [
                                                                          ( 65,
                                                                            90
                                                                          );
                                                                          ( 97,
                                                                            122
                                                                          );
                                                                        ],
                                                                        0,
                                                                        None );
                                                                  ];
                                                            } );
                                                        ];
                                                      closed =
                                                        Some [ "parameter" ];
                                                    };
                                                  ];
                                              } );
                                            ( "in",
                                              {
                                                any with
                                                kinds = Some [ String ];
                                                enum =
                                                  Some
                                                    [
                                                      `Stringlit "\"takes\"";
                                                      `Stringlit "\"channels\"";
                                                      `Stringlit "\"request\"";
                                                      `Stringlit "\"result\"";
                                                    ];
                                              } );
                                          ];
                                        closed = Some [ "by"; "in" ];
                                      } );
                                  ];
                                closed = Some [ "decided" ];
                              };
                            ];
                        } );
                      ( "sends",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Group
                                  ( [
                                      [
                                        Step ([ (47, 47) ], 1, Some 1);
                                        Step ([ (65, 90); (97, 122) ], 1, None);
                                      ];
                                    ],
                                    1,
                                    None );
                              ];
                        } );
                    ];
                  closed =
                    Some
                      [
                        "docs";
                        "method";
                        "option";
                        "parameter";
                        "schema";
                        "sends";
                        "value";
                      ];
                };
          } );
      ];
    closed = Some [ "$comment"; "defaults" ];
  }

let shape_113 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "$comment"; "queries"; "refresh" ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "queries",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  variants =
                    [
                      {
                        any with
                        kinds = Some [ Object ];
                        required = [ "name"; "asks"; "value"; "docs" ];
                        members =
                          [
                            ( "asks",
                              {
                                any with
                                kinds = Some [ String ];
                                pattern =
                                  Some
                                    [
                                      Step ([ (97, 122) ], 1, None);
                                      Step ([ (58, 58) ], 1, Some 1);
                                      Step ([ (97, 122) ], 1, None);
                                      Group
                                        ( [
                                            [
                                              Step ([ (45, 45) ], 1, Some 1);
                                              Step ([ (97, 122) ], 1, None);
                                            ];
                                          ],
                                          0,
                                          None );
                                    ];
                              } );
                            ( "docs",
                              {
                                any with
                                kinds = Some [ String ];
                                min_length = Some 1;
                              } );
                            ( "name",
                              {
                                any with
                                kinds = Some [ String ];
                                pattern =
                                  Some
                                    [
                                      Step ([ (97, 122) ], 1, Some 1);
                                      Step ([ (65, 90); (97, 122) ], 0, None);
                                    ];
                              } );
                            ( "per",
                              {
                                any with
                                kinds = Some [ String ];
                                enum =
                                  Some
                                    [
                                      `Stringlit "\"resource\"";
                                      `Stringlit "\"annotation\"";
                                      `Stringlit "\"filters\"";
                                      `Stringlit "\"resource-filters\"";
                                      `Stringlit "\"conversation\"";
                                      `Stringlit "\"conversation-run\"";
                                    ];
                              } );
                            ( "persisted",
                              {
                                any with
                                kinds = Some [ Boolean ];
                                enum = Some [ `Bool true ];
                              } );
                            ( "value",
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "$ref" ];
                                members =
                                  [
                                    ( "$ref",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (104, 104) ], 1, Some 1);
                                              Step ([ (116, 116) ], 1, Some 1);
                                              Step ([ (116, 116) ], 1, Some 1);
                                              Step ([ (112, 112) ], 1, Some 1);
                                              Step ([ (115, 115) ], 1, Some 1);
                                              Step ([ (58, 58) ], 1, Some 1);
                                              Step ([ (47, 47) ], 1, Some 1);
                                              Step ([ (47, 47) ], 1, Some 1);
                                              Step ([ (120, 120) ], 1, Some 1);
                                              Step ([ (121, 121) ], 1, Some 1);
                                              Step ([ (110, 110) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (108, 108) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (103, 103) ], 1, Some 1);
                                              Step ([ (46, 46) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (114, 114) ], 1, Some 1);
                                              Step ([ (103, 103) ], 1, Some 1);
                                              Step ([ (47, 47) ], 1, Some 1);
                                              Step ([ (112, 112) ], 1, Some 1);
                                              Step ([ (114, 114) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (116, 116) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (99, 99) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (108, 108) ], 1, Some 1);
                                              Step ([ (47, 47) ], 1, Some 1);
                                              Step ([ (65, 90) ], 1, Some 1);
                                              Step
                                                ( [ (65, 90); (97, 122) ],
                                                  0,
                                                  None );
                                              Step ([ (46, 46) ], 1, Some 1);
                                              Step ([ (106, 106) ], 1, Some 1);
                                              Step ([ (115, 115) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (110, 110) ], 1, Some 1);
                                              Group
                                                ( [
                                                    [
                                                      Step
                                                        ([ (35, 35) ], 1, Some 1);
                                                      Group
                                                        ( [
                                                            [
                                                              Step
                                                                ( [ (47, 47) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (112, 112) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (114, 114) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (111, 111) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (112, 112) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (101, 101) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (114, 114) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (116, 116) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (105, 105) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (101, 101) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (115, 115) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (47, 47) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (97, 122) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [
                                                                    (65, 90);
                                                                    (97, 122);
                                                                  ],
                                                                  0,
                                                                  None );
                                                            ];
                                                          ],
                                                          1,
                                                          None );
                                                    ];
                                                  ],
                                                  0,
                                                  Some 1 );
                                            ];
                                      } );
                                  ];
                                closed = Some [ "$ref" ];
                              } );
                          ];
                        closed =
                          Some
                            [
                              "asks";
                              "docs";
                              "name";
                              "per";
                              "persisted";
                              "value";
                            ];
                      };
                      {
                        any with
                        kinds = Some [ Object ];
                        required = [ "name"; "reads"; "value"; "docs" ];
                        members =
                          [
                            ( "docs",
                              {
                                any with
                                kinds = Some [ String ];
                                min_length = Some 1;
                              } );
                            ( "name",
                              {
                                any with
                                kinds = Some [ String ];
                                pattern =
                                  Some
                                    [
                                      Step ([ (97, 122) ], 1, Some 1);
                                      Step ([ (65, 90); (97, 122) ], 0, None);
                                    ];
                              } );
                            ( "per",
                              {
                                any with
                                kinds = Some [ String ];
                                enum =
                                  Some
                                    [
                                      `Stringlit "\"resource\"";
                                      `Stringlit "\"annotation\"";
                                      `Stringlit "\"filters\"";
                                      `Stringlit "\"resource-filters\"";
                                      `Stringlit "\"conversation\"";
                                      `Stringlit "\"conversation-run\"";
                                    ];
                              } );
                            ( "persisted",
                              {
                                any with
                                kinds = Some [ Boolean ];
                                enum = Some [ `Bool true ];
                              } );
                            ( "reads",
                              {
                                any with
                                kinds = Some [ String ];
                                pattern =
                                  Some
                                    [
                                      Step ([ (71, 71) ], 1, Some 1);
                                      Step ([ (69, 69) ], 1, Some 1);
                                      Step ([ (84, 84) ], 1, Some 1);
                                      Step ([ (32, 32) ], 1, Some 1);
                                      Step ([ (47, 47) ], 1, Some 1);
                                      Step ([ (0, 31); (33, 1114111) ], 1, None);
                                    ];
                              } );
                            ( "value",
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "$ref" ];
                                members =
                                  [
                                    ( "$ref",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (104, 104) ], 1, Some 1);
                                              Step ([ (116, 116) ], 1, Some 1);
                                              Step ([ (116, 116) ], 1, Some 1);
                                              Step ([ (112, 112) ], 1, Some 1);
                                              Step ([ (115, 115) ], 1, Some 1);
                                              Step ([ (58, 58) ], 1, Some 1);
                                              Step ([ (47, 47) ], 1, Some 1);
                                              Step ([ (47, 47) ], 1, Some 1);
                                              Step ([ (120, 120) ], 1, Some 1);
                                              Step ([ (121, 121) ], 1, Some 1);
                                              Step ([ (110, 110) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (108, 108) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (103, 103) ], 1, Some 1);
                                              Step ([ (46, 46) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (114, 114) ], 1, Some 1);
                                              Step ([ (103, 103) ], 1, Some 1);
                                              Step ([ (47, 47) ], 1, Some 1);
                                              Step ([ (112, 112) ], 1, Some 1);
                                              Step ([ (114, 114) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (116, 116) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (99, 99) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (108, 108) ], 1, Some 1);
                                              Step ([ (47, 47) ], 1, Some 1);
                                              Step ([ (65, 90) ], 1, Some 1);
                                              Step
                                                ( [ (65, 90); (97, 122) ],
                                                  0,
                                                  None );
                                              Step ([ (46, 46) ], 1, Some 1);
                                              Step ([ (106, 106) ], 1, Some 1);
                                              Step ([ (115, 115) ], 1, Some 1);
                                              Step ([ (111, 111) ], 1, Some 1);
                                              Step ([ (110, 110) ], 1, Some 1);
                                              Group
                                                ( [
                                                    [
                                                      Step
                                                        ([ (35, 35) ], 1, Some 1);
                                                      Group
                                                        ( [
                                                            [
                                                              Step
                                                                ( [ (47, 47) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (112, 112) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (114, 114) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (111, 111) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (112, 112) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (101, 101) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (114, 114) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (116, 116) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (105, 105) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (101, 101) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (115, 115) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (47, 47) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [ (97, 122) ],
                                                                  1,
                                                                  Some 1 );
                                                              Step
                                                                ( [
                                                                    (65, 90);
                                                                    (97, 122);
                                                                  ],
                                                                  0,
                                                                  None );
                                                            ];
                                                          ],
                                                          1,
                                                          None );
                                                    ];
                                                  ],
                                                  0,
                                                  Some 1 );
                                            ];
                                      } );
                                  ];
                                closed = Some [ "$ref" ];
                              } );
                          ];
                        closed =
                          Some
                            [
                              "docs";
                              "name";
                              "per";
                              "persisted";
                              "reads";
                              "value";
                            ];
                      };
                    ];
                };
          } );
        ( "refresh",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  variants =
                    [
                      {
                        any with
                        kinds = Some [ Object ];
                        required = [ "on"; "docs" ];
                        members =
                          [
                            ( "carries",
                              {
                                any with
                                kinds = Some [ String ];
                                pattern =
                                  Some
                                    [
                                      Step ([ (97, 122) ], 1, Some 1);
                                      Step ([ (65, 90); (97, 122) ], 0, None);
                                      Group
                                        ( [
                                            [
                                              Step ([ (46, 46) ], 1, Some 1);
                                              Step ([ (97, 122) ], 1, Some 1);
                                              Step
                                                ( [ (65, 90); (97, 122) ],
                                                  0,
                                                  None );
                                            ];
                                          ],
                                          0,
                                          None );
                                    ];
                              } );
                            ( "docs",
                              {
                                any with
                                kinds = Some [ String ];
                                min_length = Some 1;
                              } );
                            ( "names",
                              {
                                any with
                                kinds = Some [ Object ];
                                members =
                                  [
                                    ( "annotation",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (97, 122) ], 1, Some 1);
                                              Step
                                                ( [ (65, 90); (97, 122) ],
                                                  0,
                                                  None );
                                              Group
                                                ( [
                                                    [
                                                      Step
                                                        ([ (46, 46) ], 1, Some 1);
                                                      Step
                                                        ( [ (97, 122) ],
                                                          1,
                                                          Some 1 );
                                                      Step
                                                        ( [ (65, 90); (97, 122) ],
                                                          0,
                                                          None );
                                                    ];
                                                  ],
                                                  0,
                                                  None );
                                            ];
                                      } );
                                    ( "conversation",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (97, 122) ], 1, Some 1);
                                              Step
                                                ( [ (65, 90); (97, 122) ],
                                                  0,
                                                  None );
                                              Group
                                                ( [
                                                    [
                                                      Step
                                                        ([ (46, 46) ], 1, Some 1);
                                                      Step
                                                        ( [ (97, 122) ],
                                                          1,
                                                          Some 1 );
                                                      Step
                                                        ( [ (65, 90); (97, 122) ],
                                                          0,
                                                          None );
                                                    ];
                                                  ],
                                                  0,
                                                  None );
                                            ];
                                      } );
                                    ( "resource",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (97, 122) ], 1, Some 1);
                                              Step
                                                ( [ (65, 90); (97, 122) ],
                                                  0,
                                                  None );
                                              Group
                                                ( [
                                                    [
                                                      Step
                                                        ([ (46, 46) ], 1, Some 1);
                                                      Step
                                                        ( [ (97, 122) ],
                                                          1,
                                                          Some 1 );
                                                      Step
                                                        ( [ (65, 90); (97, 122) ],
                                                          0,
                                                          None );
                                                    ];
                                                  ],
                                                  0,
                                                  None );
                                            ];
                                      } );
                                    ( "run",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (97, 122) ], 1, Some 1);
                                              Step
                                                ( [ (65, 90); (97, 122) ],
                                                  0,
                                                  None );
                                              Group
                                                ( [
                                                    [
                                                      Step
                                                        ([ (46, 46) ], 1, Some 1);
                                                      Step
                                                        ( [ (97, 122) ],
                                                          1,
                                                          Some 1 );
                                                      Step
                                                        ( [ (65, 90); (97, 122) ],
                                                          0,
                                                          None );
                                                    ];
                                                  ],
                                                  0,
                                                  None );
                                            ];
                                      } );
                                  ];
                                closed =
                                  Some
                                    [
                                      "annotation";
                                      "conversation";
                                      "resource";
                                      "run";
                                    ];
                              } );
                            ( "on",
                              {
                                any with
                                kinds = Some [ String ];
                                pattern =
                                  Some
                                    [
                                      Step ([ (97, 122) ], 1, None);
                                      Step ([ (58, 58) ], 1, Some 1);
                                      Step ([ (97, 122) ], 1, None);
                                      Group
                                        ( [
                                            [
                                              Step ([ (45, 45) ], 1, Some 1);
                                              Step ([ (97, 122) ], 1, None);
                                            ];
                                          ],
                                          0,
                                          None );
                                    ];
                              } );
                            ( "reach",
                              {
                                any with
                                kinds = Some [ String ];
                                enum =
                                  Some
                                    [
                                      `Stringlit "\"subject\"";
                                      `Stringlit "\"held\"";
                                    ];
                              } );
                            ( "refetches",
                              {
                                any with
                                kinds = Some [ Array ];
                                min_items = Some 1;
                                items =
                                  Some
                                    {
                                      any with
                                      kinds = Some [ String ];
                                      pattern =
                                        Some
                                          [
                                            Step ([ (97, 122) ], 1, Some 1);
                                            Step
                                              ([ (65, 90); (97, 122) ], 0, None);
                                          ];
                                    };
                              } );
                            ( "removes",
                              {
                                any with
                                kinds = Some [ Array ];
                                min_items = Some 1;
                                items =
                                  Some
                                    {
                                      any with
                                      kinds = Some [ String ];
                                      pattern =
                                        Some
                                          [
                                            Step ([ (97, 122) ], 1, Some 1);
                                            Step
                                              ([ (65, 90); (97, 122) ], 0, None);
                                          ];
                                    };
                              } );
                            ( "when",
                              {
                                any with
                                kinds = Some [ String ];
                                enum =
                                  Some
                                    [
                                      `Stringlit "\"enriched\"";
                                      `Stringlit "\"unenriched\"";
                                    ];
                              } );
                            ( "writes",
                              {
                                any with
                                kinds = Some [ Array ];
                                min_items = Some 1;
                                items =
                                  Some
                                    {
                                      any with
                                      kinds = Some [ String ];
                                      pattern =
                                        Some
                                          [
                                            Step ([ (97, 122) ], 1, Some 1);
                                            Step
                                              ([ (65, 90); (97, 122) ], 0, None);
                                          ];
                                    };
                              } );
                          ];
                        closed =
                          Some
                            [
                              "carries";
                              "docs";
                              "names";
                              "on";
                              "reach";
                              "refetches";
                              "removes";
                              "when";
                              "writes";
                            ];
                      };
                      {
                        any with
                        kinds = Some [ Object ];
                        required = [ "stream"; "docs" ];
                        members =
                          [
                            ( "docs",
                              {
                                any with
                                kinds = Some [ String ];
                                min_length = Some 1;
                              } );
                            ( "reach",
                              {
                                any with
                                kinds = Some [ String ];
                                enum =
                                  Some
                                    [
                                      `Stringlit "\"subject\"";
                                      `Stringlit "\"held\"";
                                    ];
                              } );
                            ( "refetches",
                              {
                                any with
                                kinds = Some [ Array ];
                                min_items = Some 1;
                                items =
                                  Some
                                    {
                                      any with
                                      kinds = Some [ String ];
                                      pattern =
                                        Some
                                          [
                                            Step ([ (97, 122) ], 1, Some 1);
                                            Step
                                              ([ (65, 90); (97, 122) ], 0, None);
                                          ];
                                    };
                              } );
                            ( "stream",
                              {
                                any with
                                kinds = Some [ String ];
                                enum =
                                  Some
                                    [
                                      `Stringlit "\"reopened\"";
                                      `Stringlit "\"unreadable\"";
                                    ];
                              } );
                          ];
                        closed = Some [ "docs"; "reach"; "refetches"; "stream" ];
                      };
                    ];
                };
          } );
      ];
    closed = Some [ "$comment"; "queries"; "refresh" ];
  }

let shape_114 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "grant_type"; "client_id"; "client_secret" ];
    members =
      [
        ("client_id", { any with kinds = Some [ String ] });
        ("client_secret", { any with kinds = Some [ String ] });
        ( "grant_type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"client_credentials\"" ];
          } );
      ];
    held = Some [ "client_id"; "client_secret"; "grant_type" ];
  }

let shape_115 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "$comment";
        "faultActions";
        "delayMs";
        "scheduleLength";
        "slack";
        "deliveryOps";
        "records";
      ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "delayMs",
          {
            any with
            kinds = Some [ Object ];
            required = [ "docs"; "minimum"; "maximum" ];
            members =
              [
                ( "docs",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
                ( "maximum",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "0";
                    maximum = Some "9007199254740991";
                  } );
                ( "minimum",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "0";
                    maximum = Some "9007199254740991";
                  } );
              ];
            closed = Some [ "docs"; "maximum"; "minimum" ];
          } );
        ( "deliveryOps",
          {
            any with
            kinds = Some [ Object ];
            required = [ "docs"; "ops" ];
            members =
              [
                ( "docs",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
                ( "ops",
                  {
                    any with
                    kinds = Some [ Array ];
                    min_items = Some 1;
                    items =
                      Some
                        {
                          any with
                          kinds = Some [ String ];
                          pattern = Some [ Step ([ (97, 122) ], 1, None) ];
                        };
                  } );
              ];
            closed = Some [ "docs"; "ops" ];
          } );
        ( "faultActions",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "name"; "kind"; "docs"; "holds" ];
                  members =
                    [
                      ( "docs",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                      ( "holds",
                        {
                          any with
                          kinds = Some [ Array ];
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ String ];
                                pattern =
                                  Some
                                    [
                                      Step ([ (97, 122) ], 1, Some 1);
                                      Step ([ (65, 90); (97, 122) ], 0, None);
                                    ];
                              };
                        } );
                      ( "kind",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (97, 122) ], 1, None);
                                Group
                                  ( [
                                      [
                                        Step ([ (45, 45) ], 1, Some 1);
                                        Step ([ (97, 122) ], 1, None);
                                      ];
                                    ],
                                    0,
                                    None );
                              ];
                        } );
                      ( "name",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (65, 90) ], 1, Some 1);
                                Step ([ (65, 90); (97, 122) ], 0, None);
                              ];
                        } );
                    ];
                  closed = Some [ "docs"; "holds"; "kind"; "name" ];
                };
          } );
        ( "records",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "name"; "docs"; "members" ];
                  members =
                    [
                      ( "docs",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                      ( "members",
                        {
                          any with
                          kinds = Some [ Array ];
                          min_items = Some 1;
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ String ];
                                pattern =
                                  Some
                                    [
                                      Step ([ (97, 122) ], 1, Some 1);
                                      Step ([ (65, 90); (97, 122) ], 0, None);
                                    ];
                              };
                        } );
                      ( "name",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (65, 90) ], 1, Some 1);
                                Step ([ (65, 90); (97, 122) ], 0, None);
                              ];
                        } );
                    ];
                  closed = Some [ "docs"; "members"; "name" ];
                };
          } );
        ( "scheduleLength",
          {
            any with
            kinds = Some [ Object ];
            required = [ "docs"; "minimum"; "maximum" ];
            members =
              [
                ( "docs",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
                ( "maximum",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "0";
                    maximum = Some "9007199254740991";
                  } );
                ( "minimum",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
              ];
            closed = Some [ "docs"; "maximum"; "minimum" ];
          } );
        ( "slack",
          {
            any with
            kinds = Some [ Object ];
            required = [ "docs"; "times" ];
            members =
              [
                ( "docs",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
                ( "times",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
              ];
            closed = Some [ "docs"; "times" ];
          } );
      ];
    closed =
      Some
        [
          "$comment";
          "delayMs";
          "deliveryOps";
          "faultActions";
          "records";
          "scheduleLength";
          "slack";
        ];
  }

let shape_116 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "token"; "expiresAt"; "resource" ];
    members =
      [
        ("expiresAt", { any with kinds = Some [ String ] });
        ("resource", { any with reference = Some "ResourceDescriptor" });
        ("token", { any with kinds = Some [ String ] });
      ];
    held = Some [ "expiresAt"; "resource"; "token" ];
  }

let shape_117 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "placement"; "repo"; "codespace"; "registered" ];
    members =
      [
        ("codespace", { any with kinds = Some [ String ] });
        ("codespaceState", { any with kinds = Some [ String ] });
        ("did", { any with reference = Some "KbDid" });
        ( "forwardPort",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ("forwarded", { any with kinds = Some [ Boolean ] });
        ( "placement",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"codespace\"" ];
          } );
        ("reachable", { any with kinds = Some [ Boolean ] });
        ("registered", { any with kinds = Some [ Boolean ] });
        ("repo", { any with kinds = Some [ String ] });
        ("siteName", { any with kinds = Some [ String ] });
      ];
    closed =
      Some
        [
          "codespace";
          "codespaceState";
          "did";
          "forwardPort";
          "forwarded";
          "placement";
          "reachable";
          "registered";
          "repo";
          "siteName";
        ];
  }

let shape_118 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "message" ];
    members =
      [
        ( "code",
          {
            any with
            kinds = Some [ String ];
            recognized =
              Some
                [
                  "peer-unavailable";
                  "not-found";
                  "not-registered";
                  "none-pending";
                ];
          } );
        ("details", { any with kinds = Some [ String ] });
        ("message", { any with kinds = Some [ String ] });
      ];
    held = Some [ "code"; "details"; "message" ];
  }

let shape_119 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "motivation" ];
    members =
      [
        ("density", { any with kinds = Some [ Number ] });
        ("instructions", { any with kinds = Some [ String ] });
        ("language", { any with kinds = Some [ String ] });
        ( "motivation",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"commenting\"" ];
          } );
        ("sourceLanguage", { any with kinds = Some [ String ] });
        ( "tone",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"scholarly\"";
                  `Stringlit "\"explanatory\"";
                  `Stringlit "\"conversational\"";
                  `Stringlit "\"technical\"";
                ];
          } );
      ];
    closed =
      Some
        [
          "density";
          "instructions";
          "language";
          "motivation";
          "sourceLanguage";
          "tone";
        ];
  }

let shape_120 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "payload" ];
    members =
      [
        ("payload", { any with reference = Some "JobCompletedPayload" });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"job:completed\"" ];
          } );
      ];
    closed = Some [ "payload"; "type" ];
  }

let shape_121 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "attempt"; "outcome" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("attempt", { any with reference = Some "JobAttempt" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ( "outcome",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"completed\"" ];
          } );
        ("result", { any with reference = Some "JobResult" });
      ];
    closed =
      Some [ "_userId"; "attempt"; "instrument"; "jobId"; "outcome"; "result" ];
  }

let shape_122 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "fetch"; "as" ];
    members =
      [
        ( "as",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (65, 90); (97, 122) ], 1, Some 1);
                  Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                ];
          } );
        ( "fetch",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (97, 122) ], 1, None);
                  Step ([ (58, 58) ], 1, Some 1);
                  Step ([ (45, 45); (97, 122) ], 1, None);
                ];
          } );
      ];
    closed = Some [ "as"; "fetch"; "payload" ];
  }

let shape_123 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "about"; "source"; "steps" ];
    members =
      [
        ("about", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "planes",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ String ];
                  enum =
                    Some [ `Stringlit "\"in-process\""; `Stringlit "\"nats\"" ];
                };
          } );
        ("source", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "steps",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with reference = Some "ConformanceStep" };
          } );
        ( "telemetry",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"recorded\""; `Stringlit "\"dropped\"" ];
          } );
        ( "tier",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"fleet\""; `Stringlit "\"parity\"" ];
          } );
      ];
    closed = Some [ "about"; "planes"; "source"; "steps"; "telemetry"; "tier" ];
  }

let shape_124 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          required = [ "ready" ];
          members =
            [
              ( "ready",
                {
                  any with
                  kinds = Some [ Boolean ];
                  enum = Some [ `Bool true ];
                } );
            ];
          closed = Some [ "ready" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "id"; "ok" ];
          members =
            [
              ( "id",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "1";
                  maximum = Some "9007199254740991";
                } );
            ];
          closed = Some [ "id"; "ok" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "id"; "error" ];
          members =
            [
              ("error", { any with reference = Some "ConformanceFailure" });
              ( "id",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "1";
                  maximum = Some "9007199254740991";
                } );
            ];
          closed = Some [ "error"; "id" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "id"; "abandoned" ];
          members =
            [
              ( "abandoned",
                {
                  any with
                  kinds = Some [ Boolean ];
                  enum = Some [ `Bool true ];
                } );
              ( "id",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "1";
                  maximum = Some "9007199254740991";
                } );
            ];
          closed = Some [ "abandoned"; "id" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "id"; "unsupported" ];
          members =
            [
              ( "id",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "1";
                  maximum = Some "9007199254740991";
                } );
              ( "unsupported",
                {
                  any with
                  kinds = Some [ Boolean ];
                  enum = Some [ `Bool true ];
                } );
            ];
          closed = Some [ "id"; "unsupported" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "id"; "misuse" ];
          members =
            [
              ( "id",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "1";
                  maximum = Some "9007199254740991";
                } );
              ("misuse", { any with kinds = Some [ String ] });
            ];
          closed = Some [ "id"; "misuse" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "state" ];
          members = [ ("state", { any with kinds = Some [ String ] }) ];
          closed = Some [ "state" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "frame" ];
          members =
            [
              ( "frame",
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "channel" ];
                  members =
                    [
                      ("channel", { any with kinds = Some [ String ] });
                      ("correlationId", { any with kinds = Some [ String ] });
                      ("scope", { any with reference = Some "ResourceId" });
                      ("trace", { any with reference = Some "TraceCarrier" });
                    ];
                  closed =
                    Some
                      [
                        "channel"; "correlationId"; "payload"; "scope"; "trace";
                      ];
                } );
            ];
          closed = Some [ "frame" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "error" ];
          members =
            [ ("error", { any with reference = Some "ConformanceFailure" }) ];
          closed = Some [ "error" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "progress" ];
          members =
            [
              ( "progress",
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "upload"; "bytesUploaded" ];
                  members =
                    [
                      ( "bytesUploaded",
                        {
                          any with
                          kinds = Some [ Integer ];
                          minimum = Some "0";
                          maximum = Some "9007199254740991";
                        } );
                      ( "totalBytes",
                        {
                          any with
                          kinds = Some [ Integer ];
                          minimum = Some "0";
                          maximum = Some "9007199254740991";
                        } );
                      ( "upload",
                        {
                          any with
                          kinds = Some [ Integer ];
                          minimum = Some "1";
                          maximum = Some "9007199254740991";
                        } );
                    ];
                  closed = Some [ "bytesUploaded"; "totalBytes"; "upload" ];
                } );
            ];
          closed = Some [ "progress" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "emission" ];
          members =
            [
              ( "emission",
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "observer"; "state" ];
                  members =
                    [
                      ("observer", { any with kinds = Some [ String ] });
                      ( "state",
                        {
                          any with
                          kinds = Some [ Object ];
                          variants =
                            [
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "status" ];
                                members =
                                  [
                                    ( "status",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        enum = Some [ `Stringlit "\"pending\"" ];
                                      } );
                                  ];
                                closed = Some [ "status" ];
                              };
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "status"; "value" ];
                                members =
                                  [
                                    ( "status",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        enum = Some [ `Stringlit "\"ready\"" ];
                                      } );
                                  ];
                                closed = Some [ "status"; "value" ];
                              };
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "status"; "error" ];
                                members =
                                  [
                                    ( "error",
                                      {
                                        any with
                                        reference = Some "ConformanceFailure";
                                      } );
                                    ( "status",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        enum = Some [ `Stringlit "\"failed\"" ];
                                      } );
                                  ];
                                closed = Some [ "error"; "status" ];
                              };
                            ];
                        } );
                    ];
                  closed = Some [ "observer"; "state" ];
                } );
            ];
          closed = Some [ "emission" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "completed" ];
          members = [ ("completed", { any with kinds = Some [ String ] }) ];
          closed = Some [ "completed" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "claimed" ];
          members =
            [ ("claimed", { any with reference = Some "ConformanceHeldJob" }) ];
          closed = Some [ "claimed" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "refused" ];
          members =
            [ ("refused", { any with reference = Some "ConformanceFailure" }) ];
          closed = Some [ "refused" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "signalled" ];
          members = [ ("signalled", { any with kinds = Some [ String ] }) ];
          closed = Some [ "signalled" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "stalled" ];
          members = [ ("stalled", { any with kinds = Some [ String ] }) ];
          closed = Some [ "stalled" ];
        };
      ];
  }

let shape_125 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "detail" ];
    members =
      [
        ("code", { any with kinds = Some [ String ] });
        ("detail", { any with kinds = Some [ String ] });
        ("failureClass", { any with reference = Some "FailureClass" });
        ("status", { any with reference = Some "HttpStatus" });
      ];
    closed = Some [ "code"; "detail"; "failureClass"; "status" ];
  }

let shape_126 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "jobId";
        "jobType";
        "resourceId";
        "params";
        "attempt";
        "completedUnits";
        "unitCursors";
        "retryCount";
        "maxRetries";
        "description";
      ];
    members =
      [
        ("attempt", { any with reference = Some "JobAttempt" });
        ( "completedUnits",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ( "description",
          {
            any with
            kinds = Some [ Object ];
            variants =
              [
                { any with reference = Some "MarkJobParams" };
                { any with reference = Some "YieldJobParams" };
              ];
          } );
        ("jobId", { any with reference = Some "JobId" });
        ("jobType", { any with reference = Some "JobType" });
        ( "maxRetries",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("params", { any with reference = Some "JobParams" });
        ("resourceId", { any with reference = Some "ResourceId" });
        ( "retryCount",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "unitCursors",
          {
            any with
            kinds = Some [ Object ];
            values = Some { any with reference = Some "UnitCursor" };
          } );
      ];
    closed =
      Some
        [
          "attempt";
          "completedUnits";
          "description";
          "jobId";
          "jobType";
          "maxRetries";
          "params";
          "resourceId";
          "retryCount";
          "unitCursors";
        ];
  }

let shape_127 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "fetch" ];
    members =
      [
        ( "fetch",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (71, 71) ], 1, Some 1);
                  Step ([ (69, 69) ], 1, Some 1);
                  Step ([ (84, 84) ], 1, Some 1);
                  Step ([ (32, 32) ], 1, Some 1);
                  Step ([ (47, 47) ], 1, Some 1);
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "status",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "100";
            maximum = Some "599";
          } );
      ];
    closed = Some [ "fetch"; "params"; "status" ];
  }

let shape_128 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "launcher"; "target"; "sdks" ];
    members =
      [
        ( "launcher",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some { any with kinds = Some [ String ]; min_length = Some 1 };
          } );
        ( "modelCatalogue",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ( "sdks",
          {
            any with
            kinds = Some [ Object ];
            values =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  members =
                    [
                      ( "exempt",
                        {
                          any with
                          kinds = Some [ Object ];
                          values =
                            Some
                              {
                                any with
                                kinds = Some [ String ];
                                min_length = Some 1;
                              };
                        } );
                      ( "live",
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "command"; "tier" ];
                          members =
                            [
                              ( "command",
                                {
                                  any with
                                  kinds = Some [ Array ];
                                  min_items = Some 1;
                                  items =
                                    Some
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        min_length = Some 1;
                                      };
                                } );
                              ( "tier",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  enum =
                                    Some
                                      [
                                        `Stringlit "\"fleet\"";
                                        `Stringlit "\"parity\"";
                                      ];
                                } );
                            ];
                          closed = Some [ "command"; "tier" ];
                        } );
                      ( "wire",
                        {
                          any with
                          kinds = Some [ Array ];
                          min_items = Some 1;
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ String ];
                                min_length = Some 1;
                              };
                        } );
                      ( "worker",
                        {
                          any with
                          kinds = Some [ Array ];
                          min_items = Some 1;
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ String ];
                                min_length = Some 1;
                              };
                        } );
                    ];
                  closed = Some [ "exempt"; "live"; "wire"; "worker" ];
                };
          } );
        ("target", { any with reference = Some "LocalTarget" });
      ];
    closed = Some [ "launcher"; "modelCatalogue"; "sdks"; "target" ];
  }

let shape_129 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          required = [ "let" ];
          members =
            [
              ("let", { any with kinds = Some [ Object ]; min_members = Some 1 });
            ];
          closed = Some [ "let" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "driver" ];
          members =
            [
              ( "as",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
              ( "driver",
                { any with kinds = Some [ String ]; min_length = Some 1 } );
              ("with", { any with kinds = Some [ Object ] });
            ];
          closed = Some [ "as"; "driver"; "fails"; "returns"; "with" ];
          not_all = [ [ "returns"; "fails" ] ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "abandon" ];
          members =
            [
              ( "abandon",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
            ];
          closed = Some [ "abandon" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "settles" ];
          members =
            [
              ( "abandoned",
                {
                  any with
                  kinds = Some [ Boolean ];
                  enum = Some [ `Bool true ];
                } );
              ( "settles",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
            ];
          closed = Some [ "abandoned"; "fails"; "returns"; "settles" ];
          not_all =
            [
              [ "returns"; "fails" ];
              [ "returns"; "abandoned" ];
              [ "fails"; "abandoned" ];
            ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "wire" ];
          members =
            [
              ( "as",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
              ( "at",
                {
                  any with
                  kinds = Some [ String ];
                  enum =
                    Some
                      [
                        `Stringlit "\"arrival\"";
                        `Stringlit "\"answer\"";
                        `Stringlit "\"live\"";
                      ];
                } );
              ( "follows",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
              ("headers", { any with kinds = Some [ Object ] });
              ("status", { any with reference = Some "HttpStatus" });
              ( "waited",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
              ( "wire",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Group
                          ( [
                              [
                                Step ([ (71, 71) ], 1, Some 1);
                                Step ([ (69, 69) ], 1, Some 1);
                                Step ([ (84, 84) ], 1, Some 1);
                              ];
                              [
                                Step ([ (80, 80) ], 1, Some 1);
                                Step ([ (79, 79) ], 1, Some 1);
                                Step ([ (83, 83) ], 1, Some 1);
                                Step ([ (84, 84) ], 1, Some 1);
                              ];
                              [
                                Step ([ (80, 80) ], 1, Some 1);
                                Step ([ (85, 85) ], 1, Some 1);
                                Step ([ (84, 84) ], 1, Some 1);
                              ];
                              [
                                Step ([ (68, 68) ], 1, Some 1);
                                Step ([ (69, 69) ], 1, Some 1);
                                Step ([ (76, 76) ], 1, Some 1);
                                Step ([ (69, 69) ], 1, Some 1);
                                Step ([ (84, 84) ], 1, Some 1);
                                Step ([ (69, 69) ], 1, Some 1);
                              ];
                              [
                                Step ([ (80, 80) ], 1, Some 1);
                                Step ([ (65, 65) ], 1, Some 1);
                                Step ([ (84, 84) ], 1, Some 1);
                                Step ([ (67, 67) ], 1, Some 1);
                                Step ([ (72, 72) ], 1, Some 1);
                              ];
                            ],
                            1,
                            Some 1 );
                        Step ([ (32, 32) ], 1, Some 1);
                        Step ([ (47, 47) ], 1, Some 1);
                        Step ([ (0, 1114111) ], 0, None);
                      ];
                } );
            ];
          closed =
            Some
              [
                "answer";
                "as";
                "at";
                "body";
                "follows";
                "headers";
                "params";
                "status";
                "token";
                "waited";
                "wire";
              ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "carried"; "is" ];
          members =
            [
              ( "carried",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
            ];
          closed = Some [ "carried"; "is" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "closed" ];
          members =
            [
              ( "closed",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
            ];
          closed = Some [ "closed" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "progress" ];
          members =
            [
              ( "progress",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
            ];
          closed = Some [ "progress" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "state" ];
          members =
            [ ("state", { any with reference = Some "ConnectionState" }) ];
          closed = Some [ "state" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "stays" ];
          members =
            [ ("stays", { any with reference = Some "ConnectionState" }) ];
          closed = Some [ "stays" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "frame"; "is" ];
          members =
            [
              ( "frame",
                { any with kinds = Some [ String ]; min_length = Some 1 } );
            ];
          closed = Some [ "frame"; "is" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "frames"; "count" ];
          members =
            [
              ( "count",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "1";
                  maximum = Some "9007199254740991";
                } );
              ( "frames",
                { any with kinds = Some [ String ]; min_length = Some 1 } );
            ];
          closed = Some [ "count"; "frames" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "error" ];
          closed = Some [ "error" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "backend" ];
          members =
            [
              ( "backend",
                {
                  any with
                  kinds = Some [ String ];
                  enum =
                    Some
                      [
                        `Stringlit "\"listen\"";
                        `Stringlit "\"emit\"";
                        `Stringlit "\"record\"";
                        `Stringlit "\"content\"";
                        `Stringlit "\"description\"";
                        `Stringlit "\"annotations\"";
                        `Stringlit "\"representation\"";
                        `Stringlit "\"conversation\"";
                        `Stringlit "\"conversation-run\"";
                        `Stringlit "\"uploaded\"";
                        `Stringlit "\"added\"";
                        `Stringlit "\"address-opened\"";
                        `Stringlit "\"refuse\"";
                        `Stringlit "\"unanswered\"";
                        `Stringlit "\"answer-lost\"";
                        `Stringlit "\"hold\"";
                        `Stringlit "\"release\"";
                        `Stringlit "\"rechunk\"";
                        `Stringlit "\"carry\"";
                        `Stringlit "\"cut\"";
                        `Stringlit "\"down\"";
                        `Stringlit "\"up\"";
                        `Stringlit "\"archivist\"";
                      ];
                } );
              ( "turnedAway",
                {
                  any with
                  kinds = Some [ Object; String ];
                  variants =
                    [
                      {
                        any with
                        kinds = Some [ String ];
                        enum = Some [ `Stringlit "\"refused\"" ];
                      };
                      {
                        any with
                        kinds = Some [ Object ];
                        required = [ "readWithout" ];
                        members =
                          [
                            ( "readWithout",
                              {
                                any with
                                kinds = Some [ Array ];
                                min_items = Some 1;
                                items =
                                  Some
                                    {
                                      any with
                                      kinds = Some [ String ];
                                      pattern =
                                        Some
                                          [
                                            Step
                                              ( [ (65, 90); (95, 95); (97, 122) ],
                                                1,
                                                Some 1 );
                                            Step
                                              ( [
                                                  (48, 57);
                                                  (65, 90);
                                                  (95, 95);
                                                  (97, 122);
                                                ],
                                                0,
                                                None );
                                            Group
                                              ( [
                                                  [
                                                    Step
                                                      ([ (46, 46) ], 1, Some 1);
                                                    Step
                                                      ( [
                                                          (65, 90);
                                                          (95, 95);
                                                          (97, 122);
                                                        ],
                                                        1,
                                                        Some 1 );
                                                    Step
                                                      ( [
                                                          (48, 57);
                                                          (65, 90);
                                                          (95, 95);
                                                          (97, 122);
                                                        ],
                                                        0,
                                                        None );
                                                  ];
                                                ],
                                                0,
                                                None );
                                          ];
                                    };
                              } );
                          ];
                        closed = Some [ "readWithout" ];
                      };
                    ];
                } );
              ("with", { any with kinds = Some [ Object ] });
            ];
          closed = Some [ "backend"; "turnedAway"; "with" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "quiet" ];
          members =
            [
              ( "quiet",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "1";
                  maximum = Some "9007199254740991";
                } );
            ];
          closed = Some [ "quiet" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "observe"; "as" ];
          members =
            [
              ( "as",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
              ( "observe",
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "query" ];
                  members =
                    [
                      ( "query",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                    ];
                  closed =
                    Some
                      [
                        "annotation";
                        "conversation";
                        "filters";
                        "query";
                        "resource";
                        "run";
                        "search";
                      ];
                } );
            ];
          closed = Some [ "as"; "observe" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "leave" ];
          members =
            [
              ( "leave",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
            ];
          closed = Some [ "leave" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "reaches"; "state" ];
          members =
            [
              ( "reaches",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
            ];
          closed = Some [ "reaches"; "state" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "holds"; "state" ];
          members =
            [
              ( "holds",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
            ];
          closed = Some [ "holds"; "state" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "completes" ];
          members =
            [
              ( "completes",
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (65, 90); (97, 122) ], 1, Some 1);
                        Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                      ];
                } );
            ];
          closed = Some [ "completes" ];
        };
        { any with reference = Some "ConformanceBusFetch" };
        { any with reference = Some "ConformanceHttpFetch" };
        {
          any with
          kinds = Some [ Object ];
          required = [ "fetches" ];
          members =
            [
              ( "fetches",
                {
                  any with
                  kinds = Some [ Array ];
                  min_items = Some 2;
                  items =
                    Some
                      {
                        any with
                        kinds = Some [ Object ];
                        variants =
                          [
                            { any with reference = Some "ConformanceBusFetch" };
                            { any with reference = Some "ConformanceHttpFetch" };
                          ];
                      };
                } );
            ];
          closed = Some [ "fetches" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "scopes" ];
          members = [ ("scopes", { any with kinds = Some [ Array ] }) ];
          closed = Some [ "scopes" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "claimed" ];
          closed = Some [ "claimed" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "refused" ];
          closed = Some [ "refused" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "signalled" ];
          closed = Some [ "signalled" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "stalled" ];
          closed = Some [ "stalled" ];
        };
      ];
  }

let shape_130 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "did"; "description" ];
    members =
      [
        ("description", { any with reference = Some "KbDescription" });
        ("did", { any with reference = Some "KbDid" });
      ];
    closed = Some [ "description"; "did" ];
  }

let shape_131 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"initial\"";
          `Stringlit "\"connecting\"";
          `Stringlit "\"open\"";
          `Stringlit "\"reconnecting\"";
          `Stringlit "\"degraded\"";
          `Stringlit "\"unauthenticated\"";
          `Stringlit "\"closed\"";
        ];
  }

let shape_132 () = { any with kinds = Some [ String ] }

let shape_133 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "summary"; "relevantFields"; "context" ];
    members =
      [
        ( "context",
          {
            any with
            kinds = Some [ Object ];
            required = [ "selected" ];
            members =
              [
                ("after", { any with kinds = Some [ String ] });
                ("before", { any with kinds = Some [ String ] });
                ("selected", { any with kinds = Some [ String ] });
              ];
            held = Some [ "after"; "before"; "selected" ];
          } );
        ( "relevantFields",
          {
            any with
            kinds = Some [ Object ];
            required = [ "resourceId"; "resourceName"; "entityTypes" ];
            members =
              [
                ( "entityTypes",
                  {
                    any with
                    kinds = Some [ Array ];
                    items = Some { any with kinds = Some [ String ] };
                  } );
                ("resourceId", { any with reference = Some "ResourceId" });
                ("resourceName", { any with kinds = Some [ String ] });
              ];
            closed = Some [ "entityTypes"; "resourceId"; "resourceName" ];
          } );
        ("summary", { any with kinds = Some [ String ] });
      ];
    held = Some [ "context"; "relevantFields"; "summary" ];
  }

let shape_134 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "$comment"; "commands" ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "commands",
          {
            any with
            kinds = Some [ Object ];
            values =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "parser"; "method"; "flags" ];
                  members =
                    [
                      ( "flags",
                        {
                          any with
                          kinds = Some [ Object ];
                          values =
                            Some
                              {
                                any with
                                kinds = Some [ Object ];
                                variants =
                                  [
                                    {
                                      any with
                                      kinds = Some [ Object ];
                                      required = [ "fields" ];
                                      members =
                                        [
                                          ( "fields",
                                            {
                                              any with
                                              kinds = Some [ Array ];
                                              min_items = Some 1;
                                              items =
                                                Some
                                                  {
                                                    any with
                                                    kinds = Some [ String ];
                                                    pattern =
                                                      Some
                                                        [
                                                          Step
                                                            ( [ (97, 122) ],
                                                              1,
                                                              Some 1 );
                                                          Step
                                                            ( [
                                                                (65, 90);
                                                                (97, 122);
                                                              ],
                                                              0,
                                                              None );
                                                          Group
                                                            ( [
                                                                [
                                                                  Step
                                                                    ( [
                                                                        (46, 46);
                                                                      ],
                                                                      1,
                                                                      Some 1 );
                                                                  Step
                                                                    ( [
                                                                        (97, 122);
                                                                      ],
                                                                      1,
                                                                      Some 1 );
                                                                  Step
                                                                    ( [
                                                                        (65, 90);
                                                                        (97, 122);
                                                                      ],
                                                                      0,
                                                                      None );
                                                                ];
                                                              ],
                                                              1,
                                                              None );
                                                        ];
                                                  };
                                            } );
                                          ( "notes",
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              min_length = Some 1;
                                            } );
                                        ];
                                      closed = Some [ "fields"; "notes" ];
                                    };
                                    {
                                      any with
                                      kinds = Some [ Object ];
                                      required = [ "method" ];
                                      members =
                                        [
                                          ( "method",
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              pattern =
                                                Some
                                                  [
                                                    Step
                                                      ([ (97, 122) ], 1, Some 1);
                                                    Step
                                                      ( [ (65, 90); (97, 122) ],
                                                        0,
                                                        None );
                                                    Group
                                                      ( [
                                                          [
                                                            Step
                                                              ( [ (46, 46) ],
                                                                1,
                                                                Some 1 );
                                                            Step
                                                              ( [ (97, 122) ],
                                                                1,
                                                                Some 1 );
                                                            Step
                                                              ( [
                                                                  (65, 90);
                                                                  (97, 122);
                                                                ],
                                                                0,
                                                                None );
                                                          ];
                                                        ],
                                                        1,
                                                        None );
                                                  ];
                                            } );
                                        ];
                                      closed = Some [ "method" ];
                                    };
                                    {
                                      any with
                                      kinds = Some [ Object ];
                                      required = [ "cliOnly" ];
                                      members =
                                        [
                                          ( "cliOnly",
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              min_length = Some 1;
                                            } );
                                        ];
                                      closed = Some [ "cliOnly" ];
                                    };
                                  ];
                              };
                        } );
                      ( "method",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (97, 122) ], 1, Some 1);
                                Step ([ (65, 90); (97, 122) ], 0, None);
                                Group
                                  ( [
                                      [
                                        Step ([ (46, 46) ], 1, Some 1);
                                        Step ([ (97, 122) ], 1, Some 1);
                                        Step ([ (65, 90); (97, 122) ], 0, None);
                                      ];
                                    ],
                                    1,
                                    None );
                              ];
                        } );
                      ( "parser",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some [ Step ([ (65, 90); (97, 122) ], 1, None) ];
                        } );
                      ( "positionals",
                        {
                          any with
                          kinds = Some [ Array ];
                          min_items = Some 1;
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ Object ];
                                variants =
                                  [
                                    {
                                      any with
                                      kinds = Some [ Object ];
                                      required = [ "name"; "fields" ];
                                      members =
                                        [
                                          ( "fields",
                                            {
                                              any with
                                              kinds = Some [ Array ];
                                              min_items = Some 1;
                                              items =
                                                Some
                                                  {
                                                    any with
                                                    kinds = Some [ String ];
                                                    pattern =
                                                      Some
                                                        [
                                                          Step
                                                            ( [ (97, 122) ],
                                                              1,
                                                              Some 1 );
                                                          Step
                                                            ( [
                                                                (65, 90);
                                                                (97, 122);
                                                              ],
                                                              0,
                                                              None );
                                                          Group
                                                            ( [
                                                                [
                                                                  Step
                                                                    ( [
                                                                        (46, 46);
                                                                      ],
                                                                      1,
                                                                      Some 1 );
                                                                  Step
                                                                    ( [
                                                                        (97, 122);
                                                                      ],
                                                                      1,
                                                                      Some 1 );
                                                                  Step
                                                                    ( [
                                                                        (65, 90);
                                                                        (97, 122);
                                                                      ],
                                                                      0,
                                                                      None );
                                                                ];
                                                              ],
                                                              1,
                                                              None );
                                                        ];
                                                  };
                                            } );
                                          ( "name",
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              min_length = Some 1;
                                            } );
                                        ];
                                      closed = Some [ "fields"; "name" ];
                                    };
                                    {
                                      any with
                                      kinds = Some [ Object ];
                                      required = [ "name"; "cliOnly" ];
                                      members =
                                        [
                                          ( "cliOnly",
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              min_length = Some 1;
                                            } );
                                          ( "name",
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              min_length = Some 1;
                                            } );
                                        ];
                                      closed = Some [ "cliOnly"; "name" ];
                                    };
                                  ];
                              };
                        } );
                    ];
                  closed = Some [ "flags"; "method"; "parser"; "positionals" ];
                };
          } );
      ];
    closed = Some [ "$comment"; "commands" ];
  }

let shape_135 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "$comment"; "codes" ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "codes",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "number"; "name"; "docs" ];
                  members =
                    [
                      ("data", { any with reference = Some "ErrorData" });
                      ( "docs",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (0, 1114111) ], 0, None);
                                Step
                                  ( [
                                      (0, 8);
                                      (14, 31);
                                      (33, 159);
                                      (161, 5759);
                                      (5761, 8191);
                                      (8203, 8231);
                                      (8234, 8238);
                                      (8240, 8286);
                                      (8288, 12287);
                                      (12289, 65278);
                                      (65280, 1114111);
                                    ],
                                    1,
                                    Some 1 );
                                Step ([ (0, 1114111) ], 0, None);
                              ];
                        } );
                      ( "name",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (97, 122) ], 1, None);
                                Group
                                  ( [
                                      [
                                        Step ([ (45, 45) ], 1, Some 1);
                                        Step ([ (97, 122) ], 1, None);
                                      ];
                                    ],
                                    0,
                                    None );
                              ];
                        } );
                      ( "number",
                        {
                          any with
                          kinds = Some [ Integer ];
                          minimum = Some "-9007199254740991";
                          maximum = Some "9007199254740991";
                        } );
                    ];
                  closed = Some [ "data"; "docs"; "name"; "number" ];
                };
          } );
      ];
    closed = Some [ "$comment"; "codes" ];
  }

let shape_136 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"client\""; `Stringlit "\"launcher\"" ];
  }

let shape_137 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversationId"; "title"; "turns"; "runs" ];
    members =
      [
        ("conversationId", { any with reference = Some "ConversationId" });
        ("name", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "runs",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ConversationRun" };
          } );
        ("title", { any with kinds = Some [ String ] });
        ( "turns",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with reference = Some "ConversationTurn" };
          } );
      ];
    closed = Some [ "conversationId"; "name"; "runs"; "title"; "turns" ];
  }

let shape_138 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversationId"; "runId"; "calls" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "calls",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with reference = Some "ToolCall" };
          } );
        ("conversationId", { any with reference = Some "ConversationId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("runId", { any with reference = Some "RunId" });
        ("said", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    held =
      Some
        [ "_userId"; "calls"; "conversationId"; "instrument"; "runId"; "said" ];
  }

let shape_139 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversationId"; "runId"; "outcome" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("conversationId", { any with reference = Some "ConversationId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("outcome", { any with reference = Some "RunEnd" });
        ("reason", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("runId", { any with reference = Some "RunId" });
      ];
    held =
      Some
        [
          "_userId";
          "conversationId";
          "instrument";
          "outcome";
          "reason";
          "runId";
        ];
  }

let shape_140 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Group
            ( [
                [ Step ([ (45, 45); (48, 57); (95, 95); (97, 122) ], 1, Some 2) ];
                [
                  Group
                    ( [
                        [
                          Step
                            ( [
                                (45, 45);
                                (48, 57);
                                (95, 95);
                                (98, 98);
                                (100, 109);
                                (111, 111);
                                (113, 122);
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                              2,
                              Some 2 );
                        ];
                        [
                          Step ([ (97, 97) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 116);
                                        (118, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (117, 117) ], 1, Some 1);
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 119);
                                        (121, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step ([ (99, 99) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 110);
                                        (112, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (111, 111) ], 1, Some 1);
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 109);
                                        (111, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step ([ (110, 110) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 116);
                                        (118, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (117, 117) ], 1, Some 1);
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 107);
                                        (109, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step ([ (112, 112) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 113);
                                        (115, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (114, 114) ], 1, Some 1);
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 109);
                                        (111, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                      ],
                      1,
                      Some 1 );
                ];
                [
                  Group
                    ( [
                        [
                          Step
                            ( [
                                (45, 45);
                                (48, 57);
                                (95, 95);
                                (97, 98);
                                (100, 107);
                                (109, 122);
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                              3,
                              Some 3 );
                        ];
                        [
                          Step ([ (99, 99) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 110);
                                        (112, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      2,
                                      Some 2 );
                                ];
                                [
                                  Step ([ (111, 111) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 108);
                                                (110, 122);
                                              ],
                                              1,
                                              Some 1 );
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (109, 109) ], 1, Some 1);
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 48);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step ([ (108, 108) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (95, 95);
                                        (97, 111);
                                        (113, 122);
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [ (45, 45); (48, 57); (95, 95); (97, 122) ],
                                      2,
                                      Some 2 );
                                ];
                                [
                                  Step ([ (112, 112) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 115);
                                                (117, 122);
                                              ],
                                              1,
                                              Some 1 );
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (116, 116) ], 1, Some 1);
                                          Step
                                            ( [ (45, 45); (95, 95); (97, 122) ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                      ],
                      1,
                      Some 1 );
                ];
                [
                  Step ([ (45, 45); (48, 57); (95, 95); (97, 122) ], 5, Some 128);
                ];
              ],
              1,
              Some 1 );
        ];
  }

let shape_141 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversationId"; "name" ];
    members =
      [
        ("conversationId", { any with reference = Some "ConversationId" });
        ("name", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    held = Some [ "conversationId"; "name" ];
  }

let shape_142 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "kind"; "conversationId" ];
    members =
      [
        ("conversationId", { any with reference = Some "ConversationId" });
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"conversation\"" ];
          } );
        ("title", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    held = Some [ "conversationId"; "kind"; "title" ];
  }

let shape_143 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversationId"; "runId"; "callId"; "outcome"; "told" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("callId", { any with reference = Some "CallId" });
        ("conversationId", { any with reference = Some "ConversationId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("outcome", { any with reference = Some "ToolCallOutcome" });
        ("runId", { any with reference = Some "RunId" });
        ("told", { any with kinds = Some [ String ] });
      ];
    held =
      Some
        [
          "_userId";
          "callId";
          "conversationId";
          "instrument";
          "outcome";
          "runId";
          "told";
        ];
  }

let shape_144 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "runId";
        "answersTurnId";
        "given";
        "shownFromTurnId";
        "by";
        "started";
        "state";
      ];
    members =
      [
        ("answersTurnId", { any with reference = Some "TurnId" });
        ("by", { any with reference = Some "Agent" });
        ("callsShownFromTurnId", { any with reference = Some "TurnId" });
        ("ended", { any with kinds = Some [ String ] });
        ( "given",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ResourceAtChecksum" };
          } );
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("reason", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("runId", { any with reference = Some "RunId" });
        ("shownFromTurnId", { any with reference = Some "TurnId" });
        ("started", { any with kinds = Some [ String ] });
        ("state", { any with reference = Some "ConversationRunState" });
      ];
    closed =
      Some
        [
          "answersTurnId";
          "by";
          "callsShownFromTurnId";
          "ended";
          "given";
          "instrument";
          "reason";
          "runId";
          "shownFromTurnId";
          "started";
          "state";
        ];
  }

let shape_145 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversationId"; "run"; "steps" ];
    members =
      [
        ("conversationId", { any with reference = Some "ConversationId" });
        ("run", { any with reference = Some "ConversationRun" });
        ( "steps",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ToolCallsMade" };
          } );
      ];
    closed = Some [ "conversationId"; "run"; "steps" ];
  }

let shape_146 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"open\"";
          `Stringlit "\"answered\"";
          `Stringlit "\"failed\"";
          `Stringlit "\"stopped\"";
        ];
  }

let shape_147 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "conversationId";
        "runId";
        "answersTurnId";
        "givenResourceIds";
        "shownFromTurnId";
      ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("answersTurnId", { any with reference = Some "TurnId" });
        ("callsShownFromTurnId", { any with reference = Some "TurnId" });
        ("conversationId", { any with reference = Some "ConversationId" });
        ( "givenResourceIds",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ResourceId" };
          } );
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("runId", { any with reference = Some "RunId" });
        ("shownFromTurnId", { any with reference = Some "TurnId" });
      ];
    held =
      Some
        [
          "_userId";
          "answersTurnId";
          "callsShownFromTurnId";
          "conversationId";
          "givenResourceIds";
          "instrument";
          "runId";
          "shownFromTurnId";
        ];
  }

let shape_148 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversationId"; "title"; "began"; "lastAddedTo"; "writers" ];
    members =
      [
        ("began", { any with kinds = Some [ String ] });
        ("conversationId", { any with reference = Some "ConversationId" });
        ("lastAddedTo", { any with kinds = Some [ String ] });
        ("title", { any with kinds = Some [ String ] });
        ( "writers",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with reference = Some "Agent" };
          } );
      ];
    closed =
      Some [ "began"; "conversationId"; "lastAddedTo"; "title"; "writers" ];
  }

let shape_149 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "turnId"; "message"; "by"; "added" ];
    members =
      [
        ("added", { any with kinds = Some [ String ] });
        ("by", { any with reference = Some "Agent" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("message", { any with reference = Some "ResourceAtChecksum" });
        ("priorTurnId", { any with reference = Some "TurnId" });
        ("runId", { any with reference = Some "RunId" });
        ("turnId", { any with reference = Some "TurnId" });
      ];
    closed =
      Some
        [
          "added";
          "by";
          "instrument";
          "message";
          "priorTurnId";
          "runId";
          "turnId";
        ];
  }

let shape_150 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "target"; "motivation" ];
    members =
      [
        ("body", { any with reference = Some "AnnotationBodies" });
        ("motivation", { any with reference = Some "Motivation" });
        ("target", { any with reference = Some "AnnotationTarget" });
      ];
    held = Some [ "body"; "motivation"; "target" ];
  }

let shape_151 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "token"; "name"; "content"; "storageUri" ];
    members =
      [
        ("archiveOriginal", { any with kinds = Some [ Boolean ] });
        ("content", { any with kinds = Some [ String ] });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ( "name",
          {
            any with
            kinds = Some [ String ];
            min_length = Some 1;
            max_length = Some 1024;
          } );
        ("storageUri", { any with kinds = Some [ String ] });
        ("token", { any with kinds = Some [ String ] });
      ];
    closed =
      Some
        [
          "archiveOriginal";
          "content";
          "instrument";
          "name";
          "storageUri";
          "token";
        ];
  }

let shape_152 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId" ];
    members = [ ("resourceId", { any with reference = Some "ResourceId" }) ];
    held = Some [ "resourceId" ];
  }

let shape_153 () = { any with kinds = Some [ String ]; min_length = Some 1 }

let shape_154 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"job.failed\"";
          `Stringlit "\"job.cancelled\"";
          `Stringlit "\"bus.timeout\"";
          `Stringlit "\"bus.rejected\"";
          `Stringlit "\"bus.closed\"";
          `Stringlit "\"bus.not-found\"";
          `Stringlit "\"bus.unsubscribed\"";
          `Stringlit "\"bus.peer-unavailable\"";
          `Stringlit "\"bus.not-registered\"";
          `Stringlit "\"bus.none-pending\"";
          `Stringlit "\"unauthorized\"";
          `Stringlit "\"forbidden\"";
          `Stringlit "\"not-found\"";
          `Stringlit "\"conflict\"";
          `Stringlit "\"bad-request\"";
          `Stringlit "\"unprocessable\"";
          `Stringlit "\"rate-limited\"";
          `Stringlit "\"unavailable\"";
          `Stringlit "\"error\"";
        ];
  }

let shape_155 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "payload" ];
    members =
      [
        ( "correlationId",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ("scope", { any with reference = Some "ResourceId" });
        ("trace", { any with reference = Some "TraceCarrier" });
        ("userId", { any with reference = Some "UserId" });
      ];
    closed = Some [ "correlationId"; "payload"; "scope"; "trace"; "userId" ];
  }

let shape_156 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "what"; "path"; "schema" ];
    members =
      [
        ("path", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "shardedBy",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"resourceId\""; `Stringlit "\"uri\"" ];
          } );
        ( "what",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
      ];
    closed = Some [ "path"; "schema"; "shardedBy"; "what" ];
  }

let shape_157 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"application/pdf\"" ];
  }

let shape_158 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "userCode"; "verificationUri"; "expiresIn" ];
    members =
      [
        ( "expiresIn",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("userCode", { any with kinds = Some [ String ] });
        ("verificationUri", { any with kinds = Some [ String ] });
        ("verificationUriComplete", { any with kinds = Some [ String ] });
      ];
    closed =
      Some
        [
          "expiresIn"; "userCode"; "verificationUri"; "verificationUriComplete";
        ];
  }

let shape_159 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "name"; "path"; "mtime" ];
    members =
      [
        ("mtime", { any with kinds = Some [ String ] });
        ("name", { any with kinds = Some [ String ] });
        ("path", { any with kinds = Some [ String ] });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"dir\"" ];
          } );
      ];
    closed = Some [ "mtime"; "name"; "path"; "type" ];
  }

let shape_160 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "FileEntry" };
        { any with reference = Some "DirEntry" };
      ];
    discriminator = Some ("type", [ ("file", 0); ("dir", 1) ]);
  }

let shape_161 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "host"; "port"; "placement"; "did"; "managedBy" ];
    members =
      [
        ("did", { any with reference = Some "KbDid" });
        ("host", { any with kinds = Some [ String ] });
        ("managedBy", { any with kinds = Some [ String ] });
        ("placement", { any with reference = Some "KbPlacement" });
        ( "port",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "65535";
          } );
        ("repo", { any with kinds = Some [ String ] });
        ("siteName", { any with kinds = Some [ String ] });
      ];
    held =
      Some
        [ "did"; "host"; "managedBy"; "placement"; "port"; "repo"; "siteName" ];
  }

let shape_162 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "kb";
        "gatewayUrl";
        "identity";
        "queue";
        "port";
        "timing";
        "logLevel";
        "logFormat";
      ];
    members =
      [
        ("gatewayUrl", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("identity", { any with reference = Some "ServiceIdentity" });
        ("kb", { any with reference = Some "KbIdentity" });
        ("logFormat", { any with reference = Some "LogFormat" });
        ("logLevel", { any with reference = Some "LogLevel" });
        ( "port",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "65535";
          } );
        ( "queue",
          {
            any with
            kinds = Some [ Object ];
            required = [ "servers" ];
            members =
              [
                ( "passwordEnv",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
                ( "servers",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
                ( "userEnv",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
              ];
            closed = Some [ "passwordEnv"; "servers"; "userEnv" ];
          } );
        ( "timing",
          {
            any with
            kinds = Some [ Object ];
            required =
              [
                "askAgainMs";
                "ackWaitMs";
                "retentionMs";
                "retentionSweepMs";
                "progressWriteIntervalMs";
                "bootDeadlineMs";
              ];
            members =
              [
                ( "ackWaitMs",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
                ( "askAgainMs",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
                ( "bootDeadlineMs",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
                ( "progressWriteIntervalMs",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
                ( "retentionMs",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
                ( "retentionSweepMs",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
              ];
            closed =
              Some
                [
                  "ackWaitMs";
                  "askAgainMs";
                  "bootDeadlineMs";
                  "progressWriteIntervalMs";
                  "retentionMs";
                  "retentionSweepMs";
                ];
          } );
      ];
    closed =
      Some
        [
          "gatewayUrl";
          "identity";
          "kb";
          "logFormat";
          "logLevel";
          "port";
          "queue";
          "timing";
        ];
  }

let shape_163 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "status"; "queue" ];
    members =
      [
        ( "queue",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"jetstream\"" ];
          } );
        ( "status",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"ok\"" ];
          } );
      ];
    closed = Some [ "queue"; "status" ];
  }

let shape_164 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "OllamaEmbeddingConfig" };
        { any with reference = Some "VoyageEmbeddingConfig" };
      ];
    discriminator = Some ("type", [ ("ollama", 0); ("voyage", 1) ]);
  }

let shape_165 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "provider"; "model" ];
    members =
      [
        ( "model",
          {
            any with
            kinds = Some [ String ];
            min_length = Some 1;
            max_length = Some 256;
          } );
        ("provider", { any with reference = Some "InferenceProvider" });
      ];
    closed = Some [ "model"; "provider" ];
  }

let shape_166 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "engine" ];
    members = [ ("engine", { any with reference = Some "Engine" }) ];
    closed = Some [ "engine" ];
  }

let shape_167 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "engine"; "limits" ];
    members =
      [
        ("engine", { any with reference = Some "Engine" });
        ("limits", { any with reference = Some "InferenceLimits" });
      ];
    closed = Some [ "engine"; "limits" ];
  }

let shape_168 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "engine" ];
    members =
      [
        ("engine", { any with reference = Some "Engine" });
        ("limits", { any with reference = Some "InferenceLimits" });
      ];
    closed = Some [ "engine"; "limits" ];
  }

let shape_169 () =
  {
    any with
    kinds = Some [ Array ];
    items = Some { any with reference = Some "EngineWithLimits" };
  }

let shape_170 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "StoredEventResponse" };
        {
          any with
          kinds = Some [ Object ];
          members =
            [ ("annotation", { any with reference = Some "Annotation" }) ];
          held = Some [ "annotation" ];
        };
      ];
  }

let shape_171 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "entityType" ];
    members = [ ("entityType", { any with kinds = Some [ String ] }) ];
    held = Some [ "entityType" ];
  }

let shape_172 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "entityType" ];
    members = [ ("entityType", { any with kinds = Some [ String ] }) ];
    held = Some [ "entityType" ];
  }

let shape_173 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "entityTypes" ];
    members =
      [
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
      ];
    closed = Some [ "entityTypes" ];
  }

let shape_174 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ( "correlationId",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ("scope", { any with reference = Some "ResourceId" });
      ];
    closed = Some [ "correlationId"; "scope" ];
  }

let shape_175 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step ([ (101, 101) ], 1, Some 1);
          Step ([ (45, 45) ], 1, Some 1);
          Step ([ (0, 57); (59, 1114111) ], 1, None);
        ];
  }

let shape_176 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "code"; "retryable" ];
    members =
      [
        ( "choices",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "Target" };
          } );
        ( "code",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"control.invalid-params\"";
                  `Stringlit "\"control.unsupported-api-version\"";
                  `Stringlit "\"control.invalid-request\"";
                  `Stringlit "\"control.invalid-service\"";
                  `Stringlit "\"control.invalid-value\"";
                  `Stringlit "\"control.unknown-setting\"";
                  `Stringlit "\"control.unknown-worker\"";
                  `Stringlit "\"control.worker-name-taken\"";
                  `Stringlit "\"control.target-required\"";
                  `Stringlit "\"control.target-ambiguous\"";
                  `Stringlit "\"control.root-not-found\"";
                  `Stringlit "\"control.root-not-registered\"";
                  `Stringlit "\"control.stack-not-recorded\"";
                  `Stringlit "\"control.stack-recorded\"";
                  `Stringlit "\"control.start-in-progress\"";
                  `Stringlit "\"control.runtime-unavailable\"";
                  `Stringlit "\"control.runtime-not-running\"";
                  `Stringlit "\"control.runtime-not-answering\"";
                  `Stringlit "\"control.runtime-not-startable\"";
                  `Stringlit "\"control.image-missing\"";
                  `Stringlit "\"control.dependency-unavailable\"";
                  `Stringlit "\"control.unreachable\"";
                  `Stringlit "\"control.instance-in-use\"";
                  `Stringlit "\"control.instance-not-found\"";
                  `Stringlit "\"control.confirmation-required\"";
                  `Stringlit "\"control.unreadable-state\"";
                  `Stringlit "\"control.already-signed-in\"";
                  `Stringlit "\"control.sign-in-failed\"";
                  `Stringlit "\"control.cancelled\"";
                  `Stringlit "\"control.failed\"";
                ];
          } );
        ( "fields",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "FieldFault" };
          } );
        ("mayStillRun", { any with kinds = Some [ Boolean ] });
        ("retryable", { any with kinds = Some [ Boolean ] });
        ( "supported",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
      ];
    closed =
      Some
        [ "choices"; "code"; "fields"; "mayStillRun"; "retryable"; "supported" ];
  }

let shape_177 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "error" ];
    members =
      [
        ("code", { any with kinds = Some [ String ] });
        ("error", { any with kinds = Some [ String ] });
        ("hint", { any with kinds = Some [ String ] });
      ];
    held = Some [ "code"; "details"; "error"; "hint" ];
  }

let shape_178 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "$comment";
        "busRequest";
        "transport";
        "job";
        "session";
        "signIn";
        "kbIdentity";
        "spanRefusal";
        "control";
      ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "busRequest",
          {
            any with
            kinds = Some [ Object ];
            required = [ "docs"; "unrecognizedFailure"; "codes" ];
            members =
              [
                ( "codes",
                  {
                    any with
                    kinds = Some [ Array ];
                    min_items = Some 1;
                    items =
                      Some
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "code"; "docs" ];
                          members =
                            [
                              ( "code",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (97, 122) ], 1, None);
                                        Group
                                          ( [
                                              [
                                                Step ([ (45, 46) ], 1, Some 1);
                                                Step ([ (97, 122) ], 1, None);
                                              ];
                                            ],
                                            0,
                                            None );
                                      ];
                                } );
                              ( "docs",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (0, 1114111) ], 0, None);
                                        Step
                                          ( [
                                              (0, 8);
                                              (14, 31);
                                              (33, 159);
                                              (161, 5759);
                                              (5761, 8191);
                                              (8203, 8231);
                                              (8234, 8238);
                                              (8240, 8286);
                                              (8288, 12287);
                                              (12289, 65278);
                                              (65280, 1114111);
                                            ],
                                            1,
                                            Some 1 );
                                        Step ([ (0, 1114111) ], 0, None);
                                      ];
                                } );
                              ( "wire",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  enum =
                                    Some
                                      [
                                        `Stringlit "\"peer-unavailable\"";
                                        `Stringlit "\"not-found\"";
                                        `Stringlit "\"not-registered\"";
                                        `Stringlit "\"none-pending\"";
                                      ];
                                } );
                            ];
                          closed = Some [ "code"; "docs"; "wire" ];
                        };
                  } );
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
                ( "unrecognizedFailure",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (97, 122) ], 1, None);
                          Group
                            ( [
                                [
                                  Step ([ (45, 46) ], 1, Some 1);
                                  Step ([ (97, 122) ], 1, None);
                                ];
                              ],
                              0,
                              None );
                        ];
                  } );
              ];
            closed = Some [ "codes"; "docs"; "unrecognizedFailure" ];
          } );
        ( "control",
          {
            any with
            kinds = Some [ Object ];
            required = [ "docs"; "codes" ];
            members =
              [
                ( "codes",
                  {
                    any with
                    kinds = Some [ Array ];
                    min_items = Some 1;
                    items =
                      Some
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "code"; "docs"; "rpc"; "retryable" ];
                          members =
                            [
                              ( "code",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (97, 122) ], 1, None);
                                        Group
                                          ( [
                                              [
                                                Step ([ (45, 46) ], 1, Some 1);
                                                Step ([ (97, 122) ], 1, None);
                                              ];
                                            ],
                                            0,
                                            None );
                                      ];
                                } );
                              ( "docs",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (0, 1114111) ], 0, None);
                                        Step
                                          ( [
                                              (0, 8);
                                              (14, 31);
                                              (33, 159);
                                              (161, 5759);
                                              (5761, 8191);
                                              (8203, 8231);
                                              (8234, 8238);
                                              (8240, 8286);
                                              (8288, 12287);
                                              (12289, 65278);
                                              (65280, 1114111);
                                            ],
                                            1,
                                            Some 1 );
                                        Step ([ (0, 1114111) ], 0, None);
                                      ];
                                } );
                              ( "retryable",
                                { any with kinds = Some [ Boolean ] } );
                              ( "rpc",
                                {
                                  any with
                                  kinds = Some [ Integer ];
                                  minimum = Some "-9007199254740991";
                                  maximum = Some "9007199254740991";
                                } );
                            ];
                          closed = Some [ "code"; "docs"; "retryable"; "rpc" ];
                        };
                  } );
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
              ];
            closed = Some [ "codes"; "docs" ];
          } );
        ( "job",
          {
            any with
            kinds = Some [ Object ];
            required = [ "docs"; "codes" ];
            members =
              [
                ( "codes",
                  {
                    any with
                    kinds = Some [ Array ];
                    min_items = Some 1;
                    items =
                      Some
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "code"; "docs" ];
                          members =
                            [
                              ( "code",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (97, 122) ], 1, None);
                                        Group
                                          ( [
                                              [
                                                Step ([ (45, 46) ], 1, Some 1);
                                                Step ([ (97, 122) ], 1, None);
                                              ];
                                            ],
                                            0,
                                            None );
                                      ];
                                } );
                              ( "docs",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (0, 1114111) ], 0, None);
                                        Step
                                          ( [
                                              (0, 8);
                                              (14, 31);
                                              (33, 159);
                                              (161, 5759);
                                              (5761, 8191);
                                              (8203, 8231);
                                              (8234, 8238);
                                              (8240, 8286);
                                              (8288, 12287);
                                              (12289, 65278);
                                              (65280, 1114111);
                                            ],
                                            1,
                                            Some 1 );
                                        Step ([ (0, 1114111) ], 0, None);
                                      ];
                                } );
                            ];
                          closed = Some [ "code"; "docs" ];
                        };
                  } );
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
              ];
            closed = Some [ "codes"; "docs" ];
          } );
        ( "kbIdentity",
          {
            any with
            kinds = Some [ Object ];
            required = [ "docs"; "codes" ];
            members =
              [
                ( "codes",
                  {
                    any with
                    kinds = Some [ Array ];
                    min_items = Some 1;
                    items =
                      Some
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "code"; "docs" ];
                          members =
                            [
                              ( "code",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (97, 122) ], 1, None);
                                        Group
                                          ( [
                                              [
                                                Step ([ (45, 46) ], 1, Some 1);
                                                Step ([ (97, 122) ], 1, None);
                                              ];
                                            ],
                                            0,
                                            None );
                                      ];
                                } );
                              ( "docs",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (0, 1114111) ], 0, None);
                                        Step
                                          ( [
                                              (0, 8);
                                              (14, 31);
                                              (33, 159);
                                              (161, 5759);
                                              (5761, 8191);
                                              (8203, 8231);
                                              (8234, 8238);
                                              (8240, 8286);
                                              (8288, 12287);
                                              (12289, 65278);
                                              (65280, 1114111);
                                            ],
                                            1,
                                            Some 1 );
                                        Step ([ (0, 1114111) ], 0, None);
                                      ];
                                } );
                            ];
                          closed = Some [ "code"; "docs" ];
                        };
                  } );
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
              ];
            closed = Some [ "codes"; "docs" ];
          } );
        ( "session",
          {
            any with
            kinds = Some [ Object ];
            required = [ "docs"; "codes" ];
            members =
              [
                ( "codes",
                  {
                    any with
                    kinds = Some [ Array ];
                    min_items = Some 1;
                    items =
                      Some
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "code"; "docs" ];
                          members =
                            [
                              ( "code",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (97, 122) ], 1, None);
                                        Group
                                          ( [
                                              [
                                                Step ([ (45, 46) ], 1, Some 1);
                                                Step ([ (97, 122) ], 1, None);
                                              ];
                                            ],
                                            0,
                                            None );
                                      ];
                                } );
                              ( "docs",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (0, 1114111) ], 0, None);
                                        Step
                                          ( [
                                              (0, 8);
                                              (14, 31);
                                              (33, 159);
                                              (161, 5759);
                                              (5761, 8191);
                                              (8203, 8231);
                                              (8234, 8238);
                                              (8240, 8286);
                                              (8288, 12287);
                                              (12289, 65278);
                                              (65280, 1114111);
                                            ],
                                            1,
                                            Some 1 );
                                        Step ([ (0, 1114111) ], 0, None);
                                      ];
                                } );
                            ];
                          closed = Some [ "code"; "docs" ];
                        };
                  } );
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
              ];
            closed = Some [ "codes"; "docs" ];
          } );
        ( "signIn",
          {
            any with
            kinds = Some [ Object ];
            required = [ "docs"; "codes" ];
            members =
              [
                ( "codes",
                  {
                    any with
                    kinds = Some [ Array ];
                    min_items = Some 1;
                    items =
                      Some
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "code"; "docs" ];
                          members =
                            [
                              ( "code",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (97, 122) ], 1, None);
                                        Group
                                          ( [
                                              [
                                                Step ([ (45, 46) ], 1, Some 1);
                                                Step ([ (97, 122) ], 1, None);
                                              ];
                                            ],
                                            0,
                                            None );
                                      ];
                                } );
                              ( "docs",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (0, 1114111) ], 0, None);
                                        Step
                                          ( [
                                              (0, 8);
                                              (14, 31);
                                              (33, 159);
                                              (161, 5759);
                                              (5761, 8191);
                                              (8203, 8231);
                                              (8234, 8238);
                                              (8240, 8286);
                                              (8288, 12287);
                                              (12289, 65278);
                                              (65280, 1114111);
                                            ],
                                            1,
                                            Some 1 );
                                        Step ([ (0, 1114111) ], 0, None);
                                      ];
                                } );
                            ];
                          closed = Some [ "code"; "docs" ];
                        };
                  } );
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
              ];
            closed = Some [ "codes"; "docs" ];
          } );
        ( "spanRefusal",
          {
            any with
            kinds = Some [ Object ];
            required = [ "docs"; "codes" ];
            members =
              [
                ( "codes",
                  {
                    any with
                    kinds = Some [ Array ];
                    min_items = Some 1;
                    items =
                      Some
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "code"; "docs" ];
                          members =
                            [
                              ( "code",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (97, 122) ], 1, None);
                                        Group
                                          ( [
                                              [
                                                Step ([ (45, 46) ], 1, Some 1);
                                                Step ([ (97, 122) ], 1, None);
                                              ];
                                            ],
                                            0,
                                            None );
                                      ];
                                } );
                              ( "docs",
                                {
                                  any with
                                  kinds = Some [ String ];
                                  pattern =
                                    Some
                                      [
                                        Step ([ (0, 1114111) ], 0, None);
                                        Step
                                          ( [
                                              (0, 8);
                                              (14, 31);
                                              (33, 159);
                                              (161, 5759);
                                              (5761, 8191);
                                              (8203, 8231);
                                              (8234, 8238);
                                              (8240, 8286);
                                              (8288, 12287);
                                              (12289, 65278);
                                              (65280, 1114111);
                                            ],
                                            1,
                                            Some 1 );
                                        Step ([ (0, 1114111) ], 0, None);
                                      ];
                                } );
                            ];
                          closed = Some [ "code"; "docs" ];
                        };
                  } );
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
              ];
            closed = Some [ "codes"; "docs" ];
          } );
        ( "transport",
          {
            any with
            kinds = Some [ Object ];
            required = [ "docs"; "unclassified"; "codes" ];
            members =
              [
                ( "codes",
                  {
                    any with
                    kinds = Some [ Array ];
                    min_items = Some 1;
                    items =
                      Some
                        {
                          any with
                          kinds = Some [ Object ];
                          variants =
                            [
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "code"; "docs"; "status" ];
                                members =
                                  [
                                    ( "code",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (97, 122) ], 1, None);
                                              Group
                                                ( [
                                                    [
                                                      Step
                                                        ([ (45, 46) ], 1, Some 1);
                                                      Step
                                                        ([ (97, 122) ], 1, None);
                                                    ];
                                                  ],
                                                  0,
                                                  None );
                                            ];
                                      } );
                                    ( "docs",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (0, 1114111) ], 0, None);
                                              Step
                                                ( [
                                                    (0, 8);
                                                    (14, 31);
                                                    (33, 159);
                                                    (161, 5759);
                                                    (5761, 8191);
                                                    (8203, 8231);
                                                    (8234, 8238);
                                                    (8240, 8286);
                                                    (8288, 12287);
                                                    (12289, 65278);
                                                    (65280, 1114111);
                                                  ],
                                                  1,
                                                  Some 1 );
                                              Step ([ (0, 1114111) ], 0, None);
                                            ];
                                      } );
                                    ( "limitRefusals",
                                      {
                                        any with
                                        kinds = Some [ Array ];
                                        min_items = Some 1;
                                        items =
                                          Some
                                            {
                                              any with
                                              kinds = Some [ Object ];
                                              required = [ "status"; "code" ];
                                              members =
                                                [
                                                  ( "code",
                                                    {
                                                      any with
                                                      kinds = Some [ String ];
                                                      enum =
                                                        Some
                                                          [
                                                            `Stringlit
                                                              "\"streams\"";
                                                            `Stringlit
                                                              "\"emit-rate\"";
                                                            `Stringlit
                                                              "\"unanswered-requests\"";
                                                            `Stringlit
                                                              "\"capacity\"";
                                                            `Stringlit
                                                              "\"refusal-rate\"";
                                                          ];
                                                    } );
                                                  ( "status",
                                                    {
                                                      any with
                                                      reference =
                                                        Some "HttpStatus";
                                                    } );
                                                ];
                                              closed = Some [ "code"; "status" ];
                                            };
                                      } );
                                    ( "status",
                                      { any with reference = Some "HttpStatus" }
                                    );
                                  ];
                                closed =
                                  Some
                                    [
                                      "code"; "docs"; "limitRefusals"; "status";
                                    ];
                              };
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "code"; "docs"; "statusFrom" ];
                                members =
                                  [
                                    ( "code",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (97, 122) ], 1, None);
                                              Group
                                                ( [
                                                    [
                                                      Step
                                                        ([ (45, 46) ], 1, Some 1);
                                                      Step
                                                        ([ (97, 122) ], 1, None);
                                                    ];
                                                  ],
                                                  0,
                                                  None );
                                            ];
                                      } );
                                    ( "docs",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (0, 1114111) ], 0, None);
                                              Step
                                                ( [
                                                    (0, 8);
                                                    (14, 31);
                                                    (33, 159);
                                                    (161, 5759);
                                                    (5761, 8191);
                                                    (8203, 8231);
                                                    (8234, 8238);
                                                    (8240, 8286);
                                                    (8288, 12287);
                                                    (12289, 65278);
                                                    (65280, 1114111);
                                                  ],
                                                  1,
                                                  Some 1 );
                                              Step ([ (0, 1114111) ], 0, None);
                                            ];
                                      } );
                                    ( "statusFrom",
                                      { any with reference = Some "HttpStatus" }
                                    );
                                  ];
                                closed = Some [ "code"; "docs"; "statusFrom" ];
                              };
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "code"; "docs" ];
                                members =
                                  [
                                    ( "code",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (97, 122) ], 1, None);
                                              Group
                                                ( [
                                                    [
                                                      Step
                                                        ([ (45, 46) ], 1, Some 1);
                                                      Step
                                                        ([ (97, 122) ], 1, None);
                                                    ];
                                                  ],
                                                  0,
                                                  None );
                                            ];
                                      } );
                                    ( "docs",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (0, 1114111) ], 0, None);
                                              Step
                                                ( [
                                                    (0, 8);
                                                    (14, 31);
                                                    (33, 159);
                                                    (161, 5759);
                                                    (5761, 8191);
                                                    (8203, 8231);
                                                    (8234, 8238);
                                                    (8240, 8286);
                                                    (8288, 12287);
                                                    (12289, 65278);
                                                    (65280, 1114111);
                                                  ],
                                                  1,
                                                  Some 1 );
                                              Step ([ (0, 1114111) ], 0, None);
                                            ];
                                      } );
                                  ];
                                closed = Some [ "code"; "docs" ];
                              };
                            ];
                        };
                  } );
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
                ( "unclassified",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (97, 122) ], 1, None);
                          Group
                            ( [
                                [
                                  Step ([ (45, 46) ], 1, Some 1);
                                  Step ([ (97, 122) ], 1, None);
                                ];
                              ],
                              0,
                              None );
                        ];
                  } );
              ];
            closed = Some [ "codes"; "docs"; "unclassified" ];
          } );
      ];
    closed =
      Some
        [
          "$comment";
          "busRequest";
          "control";
          "job";
          "kbIdentity";
          "session";
          "signIn";
          "spanRefusal";
          "transport";
        ];
  }

let shape_179 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "sequenceNumber" ];
    members =
      [
        ( "sequenceNumber",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "sequenceNumber" ];
  }

let shape_180 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "did" ];
    members =
      [
        ("did", { any with reference = Some "KbDid" });
        ("name", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "did"; "name" ];
  }

let shape_181 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "AnchoredText" };
        {
          any with
          kinds = Some [ Object ];
          required = [ "kind"; "method" ];
          members =
            [
              ( "kind",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"extracted\"" ];
                } );
              ("method", { any with reference = Some "ExtractionMethod" });
              ("ocrConfidence", { any with reference = Some "OcrConfidence" });
              ("pdfClass", { any with reference = Some "PdfClass" });
              ( "unreadPages",
                {
                  any with
                  kinds = Some [ Array ];
                  items =
                    Some
                      {
                        any with
                        kinds = Some [ Integer ];
                        minimum = Some "1";
                        maximum = Some "9007199254740991";
                      };
                } );
            ];
          held =
            Some
              [ "kind"; "method"; "ocrConfidence"; "pdfClass"; "unreadPages" ];
        };
      ];
  }

let shape_182 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "kind"; "declined" ];
    members =
      [
        ("declined", { any with reference = Some "ExtractionDeclinedReason" });
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"declined\"" ];
          } );
      ];
    held = Some [ "declined"; "kind" ];
  }

let shape_183 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"no-text-layer\"";
          `Stringlit "\"encrypted\"";
          `Stringlit "\"corrupt\"";
          `Stringlit "\"too-large\"";
          `Stringlit "\"language-not-taken\"";
        ];
  }

let shape_184 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"pdf-text-layer\"";
          `Stringlit "\"table\"";
          `Stringlit "\"form\"";
          `Stringlit "\"ocr\"";
          `Stringlit "\"transcribed\"";
        ];
  }

let shape_185 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "ExtractedText" };
        { any with reference = Some "ExtractionDeclined" };
      ];
    discriminator = Some ("kind", [ ("extracted", 0); ("declined", 1) ]);
  }

let shape_186 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "payload" ];
    members =
      [
        ("payload", { any with reference = Some "JobFailedPayload" });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"job:failed\"" ];
          } );
      ];
    closed = Some [ "payload"; "type" ];
  }

let shape_187 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "attempt"; "outcome"; "error" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("attempt", { any with reference = Some "JobAttempt" });
        ( "completedUnits",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("error", { any with reference = Some "JobError" });
        ("failureClass", { any with reference = Some "FailureClass" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ( "outcome",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"failed\"" ];
          } );
        ( "unitCursors",
          {
            any with
            kinds = Some [ Object ];
            values = Some { any with reference = Some "UnitCursor" };
          } );
      ];
    closed =
      Some
        [
          "_userId";
          "attempt";
          "completedUnits";
          "error";
          "failureClass";
          "instrument";
          "jobId";
          "outcome";
          "unitCursors";
        ];
  }

let shape_188 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"transient\"";
          `Stringlit "\"deterministic\"";
          `Stringlit "\"withheld\"";
        ];
  }

let shape_189 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "member"; "reason" ];
    members =
      [
        ( "member",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Group
                    ( [
                        [
                          Step ([ (65, 90); (97, 122) ], 1, None);
                          Group
                            ( [
                                [
                                  Step ([ (46, 46) ], 1, Some 1);
                                  Step ([ (65, 90); (97, 122) ], 1, None);
                                ];
                              ],
                              0,
                              None );
                        ];
                      ],
                      0,
                      Some 1 );
                ];
          } );
        ("reason", { any with reference = Some "FrameRefusalReason" });
      ];
    closed = Some [ "member"; "reason" ];
  }

let shape_190 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "field"; "message" ];
    members =
      [
        ("field", { any with kinds = Some [ String ] });
        ("message", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "field"; "message" ];
  }

let shape_191 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "name"; "path"; "size"; "mtime"; "tracked" ];
    members =
      [
        ( "annotationCount",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("creator", { any with kinds = Some [ String ] });
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("mtime", { any with kinds = Some [ String ] });
        ("name", { any with kinds = Some [ String ] });
        ("path", { any with kinds = Some [ String ] });
        ("resourceId", { any with reference = Some "ResourceId" });
        ( "size",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("tracked", { any with kinds = Some [ Boolean ] });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"file\"" ];
          } );
      ];
    closed =
      Some
        [
          "annotationCount";
          "creator";
          "entityTypes";
          "mtime";
          "name";
          "path";
          "resourceId";
          "size";
          "tracked";
          "type";
        ];
  }

let shape_192 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "sweep"; "stopped"; "refused"; "streamDrops" ];
    members =
      [
        ( "refused",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "stopped",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "streamDrops",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "sweep",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"pending\"";
                  `Stringlit "\"running\"";
                  `Stringlit "\"done\"";
                  `Stringlit "\"due\"";
                ];
          } );
      ];
    closed = Some [ "refused"; "stopped"; "streamDrops"; "sweep" ];
  }

let shape_193 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "value" ];
    members =
      [
        ("conformsTo", { any with kinds = Some [ String ] });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"FragmentSelector\"" ];
          } );
        ("value", { any with kinds = Some [ String ] });
      ];
    held = Some [ "conformsTo"; "type"; "value" ];
  }

let shape_194 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "tag" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("tag", { any with kinds = Some [ String ] });
      ];
    held = Some [ "_userId"; "instrument"; "tag" ];
  }

let shape_195 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [ ("response", { any with reference = Some "FrameAddOkResponse" }) ];
    held = Some [ "response" ];
  }

let shape_196 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "changed" ];
    members = [ ("changed", { any with kinds = Some [ Boolean ] }) ];
    held = Some [ "changed" ];
  }

let shape_197 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "schema" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("schema", { any with reference = Some "TagSchema" });
      ];
    held = Some [ "_userId"; "instrument"; "schema" ];
  }

let shape_198 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "channel"; "member"; "reason" ];
    members =
      [
        ("channel", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "correlationId",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ( "member",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Group
                    ( [
                        [
                          Step ([ (65, 90); (97, 122) ], 1, None);
                          Group
                            ( [
                                [
                                  Step ([ (46, 46) ], 1, Some 1);
                                  Step ([ (65, 90); (97, 122) ], 1, None);
                                ];
                              ],
                              0,
                              None );
                        ];
                      ],
                      0,
                      Some 1 );
                ];
          } );
        ("reason", { any with reference = Some "FrameRefusalReason" });
        ("scope", { any with reference = Some "ResourceId" });
      ];
    closed =
      Some
        [ "channel"; "correlationId"; "member"; "payload"; "reason"; "scope" ];
  }

let shape_199 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"lacks\""; `Stringlit "\"malformed\"" ];
  }

let shape_200 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "kb";
        "port";
        "publicUrl";
        "identity";
        "archivist";
        "signal";
        "logLevel";
        "logFormat";
        "capacity";
      ];
    members =
      [
        ("archivist", { any with reference = Some "ServiceAddress" });
        ( "capacity",
          {
            any with
            kinds = Some [ Object ];
            required = [ "queuedBytes"; "connections" ];
            members =
              [
                ( "connections",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
                ( "queuedBytes",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
              ];
            closed = Some [ "connections"; "queuedBytes" ];
          } );
        ( "identity",
          {
            any with
            kinds = Some [ Object ];
            required = [ "issuer"; "subjectClaim" ];
            members =
              [
                ( "issuer",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
                ( "subjectClaim",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
              ];
            closed = Some [ "issuer"; "subjectClaim" ];
          } );
        ("kb", { any with reference = Some "KbIdentity" });
        ("logFormat", { any with reference = Some "LogFormat" });
        ("logLevel", { any with reference = Some "LogLevel" });
        ( "port",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "65535";
          } );
        ("publicUrl", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "signal",
          {
            any with
            kinds = Some [ Object ];
            required = [ "type" ];
            members =
              [
                ( "passwordEnv",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
                ( "servers",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
                ( "type",
                  {
                    any with
                    kinds = Some [ String ];
                    enum =
                      Some
                        [ `Stringlit "\"in-process\""; `Stringlit "\"nats\"" ];
                  } );
                ( "userEnv",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
              ];
            closed = Some [ "passwordEnv"; "servers"; "type"; "userEnv" ];
          } );
      ];
    closed =
      Some
        [
          "archivist";
          "capacity";
          "identity";
          "kb";
          "logFormat";
          "logLevel";
          "port";
          "publicUrl";
          "signal";
        ];
  }

let shape_201 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotationId"; "response" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("response", { any with reference = Some "GatheredContext" });
      ];
    held = Some [ "annotationId"; "response" ];
  }

let shape_202 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ( "contextWindow",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "100";
            maximum = Some "5000";
          } );
        ("includeSourceContext", { any with kinds = Some [ Boolean ] });
        ("includeTargetContext", { any with kinds = Some [ Boolean ] });
      ];
    held =
      Some [ "contextWindow"; "includeSourceContext"; "includeTargetContext" ];
  }

let shape_203 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotationId"; "resourceId" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("options", { any with reference = Some "GatherAnnotationOptions" });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "annotationId"; "options"; "resourceId" ];
  }

let shape_204 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "CommandError" };
        {
          any with
          kinds = Some [ Object ];
          required = [ "annotationId" ];
          members =
            [ ("annotationId", { any with reference = Some "AnnotationId" }) ];
          held = Some [ "annotationId" ];
        };
      ];
  }

let shape_205 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId" ];
    members =
      [
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "100";
          } );
        ("motivation", { any with reference = Some "Motivation" });
        ( "offset",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "limit"; "motivation"; "offset"; "resourceId" ];
  }

let shape_206 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [ ("response", { any with reference = Some "GetReferencedByResponse" }) ];
    held = Some [ "response" ];
  }

let shape_207 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "response" ];
    members =
      [
        ("resourceId", { any with reference = Some "ResourceId" });
        ("response", { any with reference = Some "GatheredContext" });
      ];
    held = Some [ "resourceId"; "response" ];
  }

let shape_208 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "CommandError" };
        {
          any with
          kinds = Some [ Object ];
          required = [ "resourceId" ];
          members =
            [ ("resourceId", { any with reference = Some "ResourceId" }) ];
          held = Some [ "resourceId" ];
        };
      ];
  }

let shape_209 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ( "depth",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "3";
          } );
        ( "excludeEntityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("includeContent", { any with kinds = Some [ Boolean ] });
        ("includeSummary", { any with kinds = Some [ Boolean ] });
        ( "maxResources",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "200";
          } );
      ];
    closed =
      Some
        [
          "depth";
          "excludeEntityTypes";
          "includeContent";
          "includeSummary";
          "maxResources";
        ];
  }

let shape_210 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "options" ];
    members =
      [
        ("options", { any with reference = Some "GatherResourceRequestOptions" });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "options"; "resourceId" ];
  }

let shape_211 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "depth"; "maxResources"; "includeContent"; "includeSummary" ];
    members =
      [
        ( "depth",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "3";
          } );
        ( "excludeEntityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("includeContent", { any with kinds = Some [ Boolean ] });
        ("includeSummary", { any with kinds = Some [ Boolean ] });
        ( "maxResources",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "200";
          } );
      ];
    held =
      Some
        [
          "depth";
          "excludeEntityTypes";
          "includeContent";
          "includeSummary";
          "maxResources";
        ];
  }

let shape_212 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotationId"; "resourceId" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "annotationId"; "resourceId" ];
  }

let shape_213 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "focus"; "graph"; "metadata" ];
    members =
      [
        ( "focus",
          {
            any with
            kinds = Some [ Object ];
            variants =
              [
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "kind"; "annotation"; "sourceResource" ];
                  members =
                    [
                      ("annotation", { any with reference = Some "Annotation" });
                      ( "kind",
                        {
                          any with
                          kinds = Some [ String ];
                          enum = Some [ `Stringlit "\"annotation\"" ];
                        } );
                      ( "selected",
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "text" ];
                          members =
                            [
                              ("after", { any with kinds = Some [ String ] });
                              ("before", { any with kinds = Some [ String ] });
                              ("text", { any with kinds = Some [ String ] });
                            ];
                          held = Some [ "after"; "before"; "text" ];
                        } );
                      ( "sourceResource",
                        { any with reference = Some "ResourceDescriptor" } );
                      ( "targetContext",
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "content" ];
                          members =
                            [
                              ("content", { any with kinds = Some [ String ] });
                              ("summary", { any with kinds = Some [ String ] });
                            ];
                          held = Some [ "content"; "summary" ];
                        } );
                      ( "targetResource",
                        { any with reference = Some "ResourceDescriptor" } );
                      ("userHint", { any with kinds = Some [ String ] });
                    ];
                  held =
                    Some
                      [
                        "annotation";
                        "kind";
                        "selected";
                        "sourceResource";
                        "targetContext";
                        "targetResource";
                        "userHint";
                      ];
                };
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "kind"; "resource" ];
                  members =
                    [
                      ( "content",
                        {
                          any with
                          kinds = Some [ Object ];
                          members =
                            [
                              ("main", { any with kinds = Some [ String ] });
                              ( "related",
                                {
                                  any with
                                  kinds = Some [ Object ];
                                  values =
                                    Some { any with kinds = Some [ String ] };
                                  max_members = Some 199;
                                } );
                            ];
                          held = Some [ "main"; "related" ];
                        } );
                      ( "kind",
                        {
                          any with
                          kinds = Some [ String ];
                          enum = Some [ `Stringlit "\"resource\"" ];
                        } );
                      ( "resource",
                        { any with reference = Some "ResourceDescriptor" } );
                      ( "suggestedReferences",
                        {
                          any with
                          kinds = Some [ Array ];
                          max_items = Some 3;
                          items = Some { any with kinds = Some [ String ] };
                        } );
                      ("summary", { any with kinds = Some [ String ] });
                    ];
                  held =
                    Some
                      [
                        "content";
                        "kind";
                        "resource";
                        "suggestedReferences";
                        "summary";
                      ];
                };
              ];
          } );
        ("graph", { any with reference = Some "KnowledgeGraph" });
        ("inferredRelationshipSummary", { any with kinds = Some [ String ] });
        ( "metadata",
          {
            any with
            kinds = Some [ Object ];
            members =
              [
                ( "entityTypeFrequencies",
                  {
                    any with
                    kinds = Some [ Object ];
                    values =
                      Some
                        {
                          any with
                          kinds = Some [ Integer ];
                          minimum = Some "0";
                          maximum = Some "9007199254740991";
                        };
                    max_members = Some 100;
                  } );
                ( "entityTypes",
                  {
                    any with
                    kinds = Some [ Array ];
                    max_items = Some 100;
                    items = Some { any with kinds = Some [ String ] };
                  } );
                ("language", { any with kinds = Some [ String ] });
                ("resourceType", { any with kinds = Some [ String ] });
              ];
            held =
              Some
                [
                  "entityTypeFrequencies";
                  "entityTypes";
                  "language";
                  "resourceType";
                ];
          } );
        ( "semanticContext",
          {
            any with
            kinds = Some [ Object ];
            required = [ "similar" ];
            members =
              [
                ( "excludedEntityTypes",
                  {
                    any with
                    kinds = Some [ Array ];
                    items = Some { any with kinds = Some [ String ] };
                  } );
                ( "similar",
                  {
                    any with
                    kinds = Some [ Array ];
                    max_items = Some 200;
                    items = Some { any with reference = Some "SemanticMatch" };
                  } );
              ];
            held = Some [ "excludedEntityTypes"; "similar" ];
          } );
      ];
    held =
      Some
        [
          "focus";
          "graph";
          "inferredRelationshipSummary";
          "metadata";
          "semanticContext";
        ];
  }

let shape_214 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "GenerationJobRequest" };
        {
          any with
          kinds = Some [ Object ];
          required = [ "context" ];
          members =
            [ ("context", { any with reference = Some "GatheredContext" }) ];
          held = Some [ "context" ];
        };
      ];
  }

let shape_215 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "yields"; "title"; "storageUri" ];
    members =
      [
        ("cite", { any with kinds = Some [ Boolean ] });
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("language", { any with kinds = Some [ String ] });
        ( "maxTokens",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ("outputMediaType", { any with reference = Some "SupportedMediaType" });
        ("prompt", { any with kinds = Some [ String ] });
        ("sourceLanguage", { any with kinds = Some [ String ] });
        ("storageUri", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("structure", { any with kinds = Some [ String ] });
        ("task", { any with kinds = Some [ String ] });
        ("temperature", { any with kinds = Some [ Number ] });
        ( "title",
          {
            any with
            kinds = Some [ String ];
            min_length = Some 1;
            max_length = Some 1024;
          } );
        ( "yields",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"resource\"" ];
          } );
      ];
    held =
      Some
        [
          "cite";
          "entityTypes";
          "language";
          "maxTokens";
          "outputMediaType";
          "prompt";
          "sourceLanguage";
          "storageUri";
          "structure";
          "task";
          "temperature";
          "title";
          "yields";
        ];
  }

let shape_216 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "events"; "total"; "annotationId"; "resourceId" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ( "events",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "AttributedEvent" };
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
        ( "total",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "annotationId"; "events"; "resourceId"; "total" ];
  }

let shape_217 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotation"; "resource"; "resolvedResource" ];
    members =
      [
        ("annotation", { any with reference = Some "Annotation" });
        ( "resolvedResource",
          {
            any with
            kinds = Some [ Object; Null ];
            variants =
              [
                { any with kinds = Some [ Null ] };
                { any with reference = Some "ResourceDescriptor" };
              ];
          } );
        ( "resource",
          {
            any with
            kinds = Some [ Object; Null ];
            variants =
              [
                { any with kinds = Some [ Null ] };
                { any with reference = Some "ResourceDescriptor" };
              ];
          } );
      ];
    held = Some [ "annotation"; "resolvedResource"; "resource" ];
  }

let shape_218 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotations"; "total" ];
    members =
      [
        ( "annotations",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "Annotation" };
          } );
        ("motivation", { any with reference = Some "Motivation" });
        ( "total",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "annotations"; "motivation"; "total" ];
  }

let shape_219 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "entityTypes" ];
    members =
      [
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
      ];
    held = Some [ "entityTypes" ];
  }

let shape_220 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "events"; "total"; "resourceId" ];
    members =
      [
        ( "events",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "AttributedEvent" };
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
        ( "total",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "events"; "resourceId"; "total" ];
  }

let shape_221 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "referencedBy"; "total"; "offset"; "limit" ];
    members =
      [
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ( "offset",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "referencedBy",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "IncomingReference" };
          } );
        ( "total",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "limit"; "offset"; "referencedBy"; "total" ];
  }

let shape_222 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "sourceResource"; "expiresAt" ];
    members =
      [
        ("expiresAt", { any with kinds = Some [ String ] });
        ("sourceResource", { any with reference = Some "ResourceDescriptor" });
      ];
    held = Some [ "expiresAt"; "sourceResource" ];
  }

let shape_223 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resource"; "annotations" ];
    members =
      [
        ( "annotations",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "Annotation" };
          } );
        ("resource", { any with reference = Some "ResourceDescriptor" });
      ];
    held = Some [ "annotations"; "resource" ];
  }

let shape_224 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "tagSchemas" ];
    members =
      [
        ( "tagSchemas",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "TagSchema" };
          } );
      ];
    held = Some [ "tagSchemas" ];
  }

let shape_225 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some [ `Stringlit "\"instructions\""; `Stringlit "\"tool-definitions\"" ];
  }

let shape_226 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "madeAs"; "file" ];
    members =
      [
        ("file", { any with reference = Some "Binary" });
        ("madeAs", { any with reference = Some "GivenTextKind" });
      ];
    held = Some [ "file"; "madeAs" ];
  }

let shape_227 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "id"; "type"; "label"; "annotation" ];
    members =
      [
        ("annotation", { any with reference = Some "Annotation" });
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("id", { any with reference = Some "AnnotationId" });
        ("label", { any with kinds = Some [ String ] });
        ("metadata", { any with kinds = Some [ Object ] });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"annotation\"" ];
          } );
      ];
    held =
      Some [ "annotation"; "entityTypes"; "id"; "label"; "metadata"; "type" ];
  }

let shape_228 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "resourceName" ];
    members =
      [
        ("resourceId", { any with reference = Some "ResourceId" });
        ("resourceName", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "resourceId"; "resourceName" ];
  }

let shape_229 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "Neo4jGraphConfig" };
        { any with reference = Some "JanusGraphConfig" };
        { any with reference = Some "MemoryGraphConfig" };
      ];
    discriminator =
      Some ("type", [ ("neo4j", 0); ("janusgraph", 1); ("memory", 2) ]);
  }

let shape_230 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "resourceName"; "entityTypes"; "bidirectional" ];
    members =
      [
        ("bidirectional", { any with kinds = Some [ Boolean ] });
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
        ("resourceName", { any with kinds = Some [ String ] });
      ];
    closed =
      Some [ "bidirectional"; "entityTypes"; "resourceId"; "resourceName" ];
  }

let shape_231 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "id"; "type"; "label" ];
    members =
      [
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("id", { any with reference = Some "ResourceId" });
        ("label", { any with kinds = Some [ String ] });
        ("metadata", { any with kinds = Some [ Object ] });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"resource\"" ];
          } );
      ];
    held = Some [ "entityTypes"; "id"; "label"; "metadata"; "type" ];
  }

let shape_232 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "status"; "message"; "version"; "timestamp" ];
    members =
      [
        ("message", { any with kinds = Some [ String ] });
        ("status", { any with kinds = Some [ String ] });
        ("timestamp", { any with kinds = Some [ String ] });
        ("version", { any with kinds = Some [ String ] });
      ];
    held = Some [ "message"; "status"; "timestamp"; "version" ];
  }

let shape_233 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "jobId";
        "jobType";
        "resourceId";
        "params";
        "attempt";
        "completedUnits";
        "unitCursors";
        "retryCount";
        "maxRetries";
      ];
    members =
      [
        ("attempt", { any with reference = Some "JobAttempt" });
        ( "completedUnits",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ("jobType", { any with reference = Some "JobType" });
        ( "maxRetries",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("params", { any with reference = Some "JobParams" });
        ("resourceId", { any with reference = Some "ResourceId" });
        ( "retryCount",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "unitCursors",
          {
            any with
            kinds = Some [ Object ];
            values = Some { any with reference = Some "UnitCursor" };
          } );
      ];
    closed =
      Some
        [
          "attempt";
          "completedUnits";
          "jobId";
          "jobType";
          "maxRetries";
          "params";
          "resourceId";
          "retryCount";
          "unitCursors";
        ];
  }

let shape_234 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "jobId";
        "jobType";
        "heldSince";
        "lastActivityAt";
        "silentForMs";
        "thresholdMs";
      ];
    members =
      [
        ("heldSince", { any with kinds = Some [ String ] });
        ("jobId", { any with reference = Some "JobId" });
        ("jobType", { any with reference = Some "JobType" });
        ("lastActivityAt", { any with kinds = Some [ String ] });
        ( "silentForMs",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "thresholdMs",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    closed =
      Some
        [
          "heldSince";
          "jobId";
          "jobType";
          "lastActivityAt";
          "silentForMs";
          "thresholdMs";
        ];
  }

let shape_235 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "motivation" ];
    members =
      [
        ("density", { any with kinds = Some [ Number ] });
        ("instructions", { any with kinds = Some [ String ] });
        ( "motivation",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"highlighting\"" ];
          } );
        ("sourceLanguage", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "density"; "instructions"; "motivation"; "sourceLanguage" ];
  }

let shape_236 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "host"; "port" ];
    members =
      [
        ("host", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "port",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "65535";
          } );
      ];
    closed = Some [ "host"; "port" ];
  }

let shape_237 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "kind"; "host"; "port"; "protocol" ];
    members =
      [
        ("host", { any with kinds = Some [ String ] });
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"http\"" ];
          } );
        ( "port",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "65535";
          } );
        ( "protocol",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"http\""; `Stringlit "\"https\"" ];
          } );
      ];
    held = Some [ "host"; "kind"; "port"; "protocol" ];
  }

let shape_238 () =
  {
    any with
    kinds = Some [ Integer ];
    minimum = Some "100";
    maximum = Some "599";
  }

let shape_239 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "$comment"; "kinds"; "others" ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "kinds",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "schema"; "properties"; "accepts"; "refuses" ];
                  members =
                    [
                      ( "accepts",
                        {
                          any with
                          kinds = Some [ Array ];
                          min_items = Some 1;
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "id"; "why" ];
                                members =
                                  [
                                    ("id", { any with kinds = Some [ String ] });
                                    ( "why",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (0, 1114111) ], 0, None);
                                              Step
                                                ( [
                                                    (0, 8);
                                                    (14, 31);
                                                    (33, 159);
                                                    (161, 5759);
                                                    (5761, 8191);
                                                    (8203, 8231);
                                                    (8234, 8238);
                                                    (8240, 8286);
                                                    (8288, 12287);
                                                    (12289, 65278);
                                                    (65280, 1114111);
                                                  ],
                                                  1,
                                                  Some 1 );
                                              Step ([ (0, 1114111) ], 0, None);
                                            ];
                                      } );
                                  ];
                                closed = Some [ "id"; "why" ];
                              };
                        } );
                      ( "properties",
                        {
                          any with
                          kinds = Some [ Array ];
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ String ];
                                pattern =
                                  Some
                                    [
                                      Step ([ (95, 95) ], 0, Some 1);
                                      Step ([ (97, 122) ], 1, Some 1);
                                      Step
                                        ( [ (48, 57); (65, 90); (97, 122) ],
                                          0,
                                          None );
                                    ];
                              };
                        } );
                      ( "refuses",
                        {
                          any with
                          kinds = Some [ Array ];
                          min_items = Some 1;
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "id"; "why" ];
                                members =
                                  [
                                    ("id", { any with kinds = Some [ String ] });
                                    ( "why",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (0, 1114111) ], 0, None);
                                              Step
                                                ( [
                                                    (0, 8);
                                                    (14, 31);
                                                    (33, 159);
                                                    (161, 5759);
                                                    (5761, 8191);
                                                    (8203, 8231);
                                                    (8234, 8238);
                                                    (8240, 8286);
                                                    (8288, 12287);
                                                    (12289, 65278);
                                                    (65280, 1114111);
                                                  ],
                                                  1,
                                                  Some 1 );
                                              Step ([ (0, 1114111) ], 0, None);
                                            ];
                                      } );
                                  ];
                                closed = Some [ "id"; "why" ];
                              };
                        } );
                      ( "schema",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (65, 90) ], 1, Some 1);
                                Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                              ];
                        } );
                    ];
                  closed = Some [ "accepts"; "properties"; "refuses"; "schema" ];
                };
          } );
        ( "others",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "property"; "docs" ];
                  members =
                    [
                      ( "docs",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (0, 1114111) ], 0, None);
                                Step
                                  ( [
                                      (0, 8);
                                      (14, 31);
                                      (33, 159);
                                      (161, 5759);
                                      (5761, 8191);
                                      (8203, 8231);
                                      (8234, 8238);
                                      (8240, 8286);
                                      (8288, 12287);
                                      (12289, 65278);
                                      (65280, 1114111);
                                    ],
                                    1,
                                    Some 1 );
                                Step ([ (0, 1114111) ], 0, None);
                              ];
                        } );
                      ( "property",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (97, 122) ], 1, Some 1);
                                Step ([ (48, 57); (65, 90); (97, 122) ], 0, None);
                              ];
                        } );
                    ];
                  closed = Some [ "docs"; "property" ];
                };
          } );
      ];
    closed = Some [ "$comment"; "kinds"; "others" ];
  }

let shape_240 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "email"; "identity"; "enabled" ];
    members =
      [
        ("email", { any with kinds = Some [ String ] });
        ("enabled", { any with kinds = Some [ Boolean ] });
        ("identity", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "email"; "enabled"; "identity" ];
  }

let shape_241 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "target"; "email"; "generatePassword" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("email", { any with kinds = Some [ String ]; min_length = Some 3 });
        ("generatePassword", { any with kinds = Some [ Boolean ] });
        ("password", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("target", { any with reference = Some "LocalTarget" });
      ];
    closed =
      Some [ "apiVersion"; "email"; "generatePassword"; "password"; "target" ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          required = [ "password" ];
          members =
            [
              ( "generatePassword",
                {
                  any with
                  kinds = Some [ Boolean ];
                  enum = Some [ `Bool false ];
                } );
            ];
          held = Some [ "generatePassword" ];
        };
        {
          any with
          kinds = Some [ Object ];
          members =
            [
              ( "generatePassword",
                {
                  any with
                  kinds = Some [ Boolean ];
                  enum = Some [ `Bool true ];
                } );
            ];
          held = Some [ "generatePassword" ];
          not_all = [ [ "password" ] ];
        };
      ];
  }

let shape_242 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "email"; "identity"; "created" ];
    members =
      [
        ("created", { any with kinds = Some [ Boolean ] });
        ("email", { any with kinds = Some [ String ] });
        ("generatedPassword", { any with kinds = Some [ String ] });
        ("identity", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "created"; "email"; "generatedPassword"; "identity" ];
  }

let shape_243 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "target" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("target", { any with reference = Some "LocalTarget" });
      ];
    closed = Some [ "apiVersion"; "target" ];
  }

let shape_244 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "users" ];
    members =
      [
        ( "users",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "IdentityUser" };
          } );
      ];
    closed = Some [ "users" ];
  }

let shape_245 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "identity"; "enabled" ];
    members =
      [
        ("enabled", { any with kinds = Some [ Boolean ] });
        ("identity", { any with kinds = Some [ String ] });
        ("name", { any with reference = Some "WorkerName" });
      ];
    closed = Some [ "enabled"; "identity"; "name" ];
  }

let shape_246 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "target"; "name"; "key" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("key", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("name", { any with reference = Some "WorkerName" });
        ("target", { any with reference = Some "LocalTarget" });
      ];
    closed = Some [ "apiVersion"; "key"; "name"; "target" ];
  }

let shape_247 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "worker"; "created"; "did"; "gateway"; "clientId" ];
    members =
      [
        ("clientId", { any with kinds = Some [ String ] });
        ("created", { any with kinds = Some [ Boolean ] });
        ("did", { any with reference = Some "KbDid" });
        ("gateway", { any with kinds = Some [ String ] });
        ("worker", { any with reference = Some "IdentityWorker" });
      ];
    closed = Some [ "clientId"; "created"; "did"; "gateway"; "worker" ];
  }

let shape_248 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "target" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("target", { any with reference = Some "LocalTarget" });
      ];
    closed = Some [ "apiVersion"; "target" ];
  }

let shape_249 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "workers" ];
    members =
      [
        ( "workers",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "IdentityWorker" };
          } );
      ];
    closed = Some [ "workers" ];
  }

let shape_250 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "target"; "name" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("name", { any with reference = Some "WorkerName" });
        ("target", { any with reference = Some "LocalTarget" });
      ];
    closed = Some [ "apiVersion"; "name"; "target" ];
  }

let shape_251 () = { any with kinds = Some [ String ]; min_length = Some 1 }

let shape_252 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "AnnotationReference" };
        { any with reference = Some "ConversationReference" };
      ];
    discriminator = Some ("kind", [ ("annotation", 0); ("conversation", 1) ]);
  }

let shape_253 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "kind"; "metadata"; "spec" ];
    members =
      [
        ("apiVersion", { any with reference = Some "StackApiVersion" });
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"Inference\"" ];
          } );
        ("metadata", { any with reference = Some "Metadata" });
        ( "spec",
          {
            any with
            kinds = Some [ Object ];
            required = [ "providers"; "engines" ];
            members =
              [
                ("engines", { any with reference = Some "ArchivistEngines" });
                ( "providers",
                  {
                    any with
                    kinds = Some [ Object ];
                    values = Some { any with reference = Some "Provider" };
                    min_members = Some 1;
                    names =
                      Some { any with reference = Some "InferenceProvider" };
                  } );
              ];
            closed = Some [ "engines"; "providers" ];
          } );
      ];
    closed = Some [ "apiVersion"; "kind"; "metadata"; "spec" ];
  }

let shape_254 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "contextTokens"; "maxOutputTokens" ];
    members =
      [
        ("acceptsTemperature", { any with kinds = Some [ Boolean ] });
        ( "contextTokens",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ( "maxOutputTokens",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "acceptsTemperature"; "contextTokens"; "maxOutputTokens" ];
  }

let shape_255 () = { any with kinds = Some [ Object ] }

let shape_256 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [
        ( "response",
          {
            any with
            kinds = Some [ Object ];
            required = [ "limits" ];
            members =
              [
                ( "limits",
                  {
                    any with
                    kinds = Some [ Array ];
                    items = Some { any with reference = Some "EngineLimits" };
                  } );
              ];
            held = Some [ "limits" ];
          } );
      ];
    held = Some [ "response" ];
  }

let shape_257 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"anthropic\"";
          `Stringlit "\"google\"";
          `Stringlit "\"llamacpp\"";
          `Stringlit "\"ollama\"";
          `Stringlit "\"openai\"";
          `Stringlit "\"together\"";
          `Stringlit "\"vllm\"";
        ];
  }

let shape_258 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name" ];
    members =
      [
        ( "name",
          {
            any with
            kinds = Some [ String ];
            min_length = Some 1;
            max_length = Some 256;
          } );
        ( "provider",
          {
            any with
            kinds = Some [ String ];
            min_length = Some 1;
            max_length = Some 256;
          } );
        ( "settings",
          {
            any with
            kinds = Some [ Object ];
            values =
              Some
                {
                  any with
                  kinds = Some [ String; Number; Boolean ];
                  variants =
                    [
                      { any with kinds = Some [ Number ] };
                      { any with kinds = Some [ Boolean ] };
                      {
                        any with
                        kinds = Some [ String ];
                        max_length = Some 256;
                      };
                    ];
                };
            all_of =
              [
                { any with not_all = [ [ "token" ] ] };
                { any with not_all = [ [ "cloneToken" ] ] };
                { any with not_all = [ [ "accessToken" ] ] };
                { any with not_all = [ [ "access_token" ] ] };
                { any with not_all = [ [ "refreshToken" ] ] };
                { any with not_all = [ [ "refresh_token" ] ] };
                { any with not_all = [ [ "apiKey" ] ] };
                { any with not_all = [ [ "api_key" ] ] };
                { any with not_all = [ [ "clientSecret" ] ] };
                { any with not_all = [ [ "client_secret" ] ] };
                { any with not_all = [ [ "secret" ] ] };
                { any with not_all = [ [ "password" ] ] };
                { any with not_all = [ [ "authorization" ] ] };
                { any with not_all = [ [ "Authorization" ] ] };
                { any with not_all = [ [ "x-api-key" ] ] };
                { any with not_all = [ [ "x-goog-api-key" ] ] };
              ];
            min_members = Some 1;
            max_members = Some 64;
            names =
              Some { any with kinds = Some [ String ]; max_length = Some 64 };
          } );
        ( "version",
          {
            any with
            kinds = Some [ String ];
            min_length = Some 1;
            max_length = Some 256;
          } );
      ];
    closed = Some [ "name"; "provider"; "settings"; "version" ];
  }

let shape_259 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "access"; "refresh" ];
    members =
      [
        ("access", { any with kinds = Some [ String ] });
        ("refresh", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "access"; "refresh" ];
  }

let shape_260 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "kind"; "metadata"; "spec" ];
    members =
      [
        ("apiVersion", { any with reference = Some "StackApiVersion" });
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"Issuer\"" ];
          } );
        ("metadata", { any with reference = Some "Metadata" });
        ( "spec",
          {
            any with
            kinds = Some [ Object ];
            required = [ "type"; "image"; "resources"; "port"; "database" ];
            members =
              [
                ( "database",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "type"; "name"; "user" ];
                    members =
                      [
                        ( "external",
                          {
                            any with
                            kinds = Some [ Object ];
                            required = [ "host"; "port"; "password" ];
                            members =
                              [
                                ( "host",
                                  {
                                    any with
                                    kinds = Some [ String ];
                                    min_length = Some 1;
                                  } );
                                ( "password",
                                  { any with reference = Some "SecretRef" } );
                                ( "port",
                                  {
                                    any with
                                    kinds = Some [ Integer ];
                                    minimum = Some "1";
                                    maximum = Some "65535";
                                  } );
                              ];
                            closed = Some [ "host"; "password"; "port" ];
                          } );
                        ("image", { any with reference = Some "Image" });
                        ( "name",
                          {
                            any with
                            kinds = Some [ String ];
                            pattern =
                              Some
                                [
                                  Step ([ (95, 95); (97, 122) ], 1, Some 1);
                                  Step
                                    ( [ (48, 57); (95, 95); (97, 122) ],
                                      0,
                                      Some 62 );
                                ];
                          } );
                        ( "port",
                          {
                            any with
                            kinds = Some [ Integer ];
                            minimum = Some "1";
                            maximum = Some "65535";
                          } );
                        ("resources", { any with reference = Some "Resources" });
                        ( "type",
                          {
                            any with
                            kinds = Some [ String ];
                            min_length = Some 1;
                          } );
                        ( "user",
                          {
                            any with
                            kinds = Some [ String ];
                            min_length = Some 1;
                          } );
                      ];
                    closed =
                      Some
                        [
                          "external";
                          "image";
                          "name";
                          "port";
                          "resources";
                          "type";
                          "user";
                        ];
                    all_of =
                      [
                        { any with reference = Some "Runner" };
                        {
                          any with
                          kinds = Some [ Object ];
                          variants =
                            [
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "port" ];
                                not_all = [ [ "external" ] ];
                              };
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "external" ];
                                not_all = [ [ "port" ] ];
                              };
                            ];
                        };
                      ];
                  } );
                ("image", { any with reference = Some "Image" });
                ( "port",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "65535";
                  } );
                ("resources", { any with reference = Some "Resources" });
                ( "type",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
              ];
            closed = Some [ "database"; "image"; "port"; "resources"; "type" ];
          } );
      ];
    closed = Some [ "apiVersion"; "kind"; "metadata"; "spec" ];
  }

let shape_261 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "host"; "port" ];
    members =
      [
        ("host", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "port",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "65535";
          } );
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"janusgraph\"" ];
          } );
      ];
    closed = Some [ "host"; "port"; "type" ];
  }

let shape_262 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "JobPending" };
        { any with reference = Some "JobRunning" };
        { any with reference = Some "JobComplete" };
        { any with reference = Some "JobFailed" };
        { any with reference = Some "JobCancelled" };
      ];
    discriminator =
      Some
        ( "status",
          [
            ("pending", 0);
            ("running", 1);
            ("complete", 2);
            ("failed", 3);
            ("cancelled", 4);
          ] );
  }

let shape_263 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("job", { any with reference = Some "Job" });
        ("jobId", { any with reference = Some "JobId" });
      ];
    held = Some [ "_userId"; "job"; "jobId" ];
  }

let shape_264 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "jobId"; "after" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "after",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("event", { any with reference = Some "JobAppendEvent" });
        ("jobId", { any with reference = Some "JobId" });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "_userId"; "after"; "event"; "jobId"; "resourceId" ];
  }

let shape_265 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "AssignedJobAppend" };
        { any with reference = Some "CancelAcceptedJobAppend" };
        { any with reference = Some "ReleasedJobAppend" };
        { any with reference = Some "CompletedJobAppend" };
        { any with reference = Some "FailedJobAppend" };
        { any with reference = Some "CancelledJobAppend" };
      ];
    discriminator =
      Some
        ( "type",
          [
            ("job:assigned", 0);
            ("job:cancel-accepted", 1);
            ("job:released", 2);
            ("job:completed", 3);
            ("job:failed", 4);
            ("job:cancelled", 5);
          ] );
  }

let shape_266 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [ ("response", { any with reference = Some "JobAppendOkResponse" }) ];
    held = Some [ "response" ];
  }

let shape_267 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "count"; "events" ];
    members =
      [
        ( "count",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "events",
          {
            any with
            kinds = Some [ Array ];
            max_items = Some 3;
            items = Some { any with reference = Some "StoredEventResponse" };
          } );
        ("made", { any with reference = Some "JobMade" });
      ];
    held = Some [ "count"; "events"; "made" ];
  }

let shape_268 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "requester"; "rule"; "job" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("job", { any with reference = Some "JobDescription" });
        ("jobId", { any with reference = Some "JobId" });
        ("requester", { any with reference = Some "UserId" });
        ("rule", { any with reference = Some "JobRule" });
      ];
    closed = Some [ "_userId"; "job"; "jobId"; "requester"; "rule" ];
  }

let shape_269 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "jobType"; "attempt"; "holder"; "requester" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("askedOf", { any with reference = Some "UserId" });
        ("attempt", { any with reference = Some "JobAttempt" });
        ("holder", { any with reference = Some "UserId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ("jobType", { any with reference = Some "JobType" });
        ("requester", { any with reference = Some "UserId" });
        ("rule", { any with reference = Some "JobRule" });
        ("yields", { any with reference = Some "JobYield" });
      ];
    held =
      Some
        [
          "annotationId";
          "askedOf";
          "attempt";
          "holder";
          "instrument";
          "jobId";
          "jobType";
          "requester";
          "rule";
          "yields";
        ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          members =
            [
              ( "jobType",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"mark\"" ];
                } );
            ];
          held = Some [ "jobType" ];
          not_all = [ [ "yields" ] ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "yields" ];
          members =
            [
              ( "jobType",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"yield\"" ];
                } );
            ];
          held = Some [ "jobType" ];
        };
      ];
  }

let shape_270 () =
  {
    any with
    kinds = Some [ Integer ];
    minimum = Some "1";
    maximum = Some "9007199254740991";
  }

let shape_271 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "jobType"; "attempt"; "holder"; "cancelRequestedBy" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("attempt", { any with reference = Some "JobAttempt" });
        ("cancelRequestedBy", { any with reference = Some "UserId" });
        ("holder", { any with reference = Some "UserId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ("jobType", { any with reference = Some "JobType" });
        ("yields", { any with reference = Some "JobYield" });
      ];
    held =
      Some
        [
          "annotationId";
          "attempt";
          "cancelRequestedBy";
          "holder";
          "instrument";
          "jobId";
          "jobType";
          "yields";
        ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          members =
            [
              ( "jobType",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"mark\"" ];
                } );
            ];
          held = Some [ "jobType" ];
          not_all = [ [ "yields" ] ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "yields" ];
          members =
            [
              ( "jobType",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"yield\"" ];
                } );
            ];
          held = Some [ "jobType" ];
        };
      ];
  }

let shape_272 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("jobId", { any with reference = Some "JobId" });
      ];
    closed = Some [ "_userId"; "instrument"; "jobId" ];
  }

let shape_273 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members = [ ("response", { any with reference = Some "JobReply" }) ];
    closed = Some [ "response" ];
  }

let shape_274 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [ "status"; "metadata"; "params"; "completedAt"; "cancelRequested" ];
    members =
      [
        ("attempt", { any with reference = Some "JobAttempt" });
        ("cancelRequested", { any with reference = Some "JobStopRequested" });
        ("completedAt", { any with kinds = Some [ String ] });
        ("holder", { any with reference = Some "UserId" });
        ("made", { any with reference = Some "JobMade" });
        ("metadata", { any with reference = Some "JobMetadata" });
        ("params", { any with reference = Some "JobParams" });
        ("progress", { any with reference = Some "JobStoredProgress" });
        ("startedAt", { any with kinds = Some [ String ] });
        ( "status",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"cancelled\"" ];
          } );
      ];
    closed =
      Some
        [
          "attempt";
          "cancelRequested";
          "completedAt";
          "holder";
          "made";
          "metadata";
          "params";
          "progress";
          "startedAt";
          "status";
        ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          required = [ "attempt"; "holder"; "startedAt"; "progress" ];
        };
        {
          any with
          not_all =
            [ [ "attempt" ]; [ "holder" ]; [ "startedAt" ]; [ "progress" ] ];
        };
      ];
  }

let shape_275 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "jobType"; "requester"; "cancelRequestedBy" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("askedOf", { any with reference = Some "UserId" });
        ("attempt", { any with reference = Some "JobAttempt" });
        ("cancelRequestedBy", { any with reference = Some "UserId" });
        ("holder", { any with reference = Some "UserId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ("jobType", { any with reference = Some "JobType" });
        ("made", { any with reference = Some "JobMade" });
        ("requester", { any with reference = Some "UserId" });
        ("rule", { any with reference = Some "JobRule" });
        ("yields", { any with reference = Some "JobYield" });
      ];
    held =
      Some
        [
          "annotationId";
          "askedOf";
          "attempt";
          "cancelRequestedBy";
          "holder";
          "instrument";
          "jobId";
          "jobType";
          "made";
          "requester";
          "rule";
          "yields";
        ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          members =
            [
              ( "jobType",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"mark\"" ];
                } );
            ];
          held = Some [ "jobType" ];
          not_all = [ [ "yields" ] ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "yields" ];
          members =
            [
              ( "jobType",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"yield\"" ];
                } );
            ];
          held = Some [ "jobType" ];
        };
      ];
  }

let shape_276 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "completedUnits" ];
    members =
      [
        ( "completedUnits",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ( "unitCursors",
          {
            any with
            kinds = Some [ Object ];
            values = Some { any with reference = Some "UnitCursor" };
          } );
      ];
    closed = Some [ "completedUnits"; "unitCursors" ];
  }

let shape_277 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "attempt"; "completedUnits" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("attempt", { any with reference = Some "JobAttempt" });
        ( "completedUnits",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ( "unitCursors",
          {
            any with
            kinds = Some [ Object ];
            values = Some { any with reference = Some "UnitCursor" };
          } );
      ];
    closed =
      Some [ "_userId"; "attempt"; "completedUnits"; "jobId"; "unitCursors" ];
  }

let shape_278 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "worker" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("worker", { any with reference = Some "JobWorkerId" });
      ];
    closed = Some [ "_userId"; "instrument"; "worker" ];
  }

let shape_279 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "job" ];
    members =
      [
        ("context", { any with reference = Some "GatheredContext" });
        ("job", { any with reference = Some "JobRunning" });
      ];
    closed = Some [ "context"; "job" ];
  }

let shape_280 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members = [ ("response", { any with reference = Some "JobClaimReply" }) ];
    closed = Some [ "response" ];
  }

let shape_281 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "status";
        "metadata";
        "params";
        "attempt";
        "holder";
        "startedAt";
        "progress";
        "completedAt";
      ];
    members =
      [
        ("attempt", { any with reference = Some "JobAttempt" });
        ("cancelRequested", { any with reference = Some "JobStopRequested" });
        ("completedAt", { any with kinds = Some [ String ] });
        ("holder", { any with reference = Some "UserId" });
        ("made", { any with reference = Some "JobMade" });
        ("metadata", { any with reference = Some "JobMetadata" });
        ("params", { any with reference = Some "JobParams" });
        ("progress", { any with reference = Some "JobStoredProgress" });
        ("result", { any with reference = Some "JobResult" });
        ("startedAt", { any with kinds = Some [ String ] });
        ( "status",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"complete\"" ];
          } );
      ];
    closed =
      Some
        [
          "attempt";
          "cancelRequested";
          "completedAt";
          "holder";
          "made";
          "metadata";
          "params";
          "progress";
          "result";
          "startedAt";
          "status";
        ];
  }

let shape_282 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "jobType"; "attempt"; "holder" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("attempt", { any with reference = Some "JobAttempt" });
        ("holder", { any with reference = Some "UserId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ("jobType", { any with reference = Some "JobType" });
        ("made", { any with reference = Some "JobMade" });
        ("result", { any with reference = Some "JobResult" });
        ("yields", { any with reference = Some "JobYield" });
      ];
    held =
      Some
        [
          "annotationId";
          "attempt";
          "holder";
          "instrument";
          "jobId";
          "jobType";
          "made";
          "result";
          "yields";
        ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          members =
            [
              ( "jobType",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"mark\"" ];
                } );
            ];
          held = Some [ "jobType" ];
          not_all = [ [ "yields" ] ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "yields" ];
          members =
            [
              ( "jobType",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"yield\"" ];
                } );
            ];
          held = Some [ "jobType" ];
        };
      ];
  }

let shape_283 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "key"; "job" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("askedOf", { any with reference = Some "UserId" });
        ("job", { any with reference = Some "JobDescription" });
        ( "key",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step
                    ( [ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ],
                      1,
                      Some 64 );
                ];
          } );
      ];
    closed = Some [ "_userId"; "askedOf"; "job"; "key" ];
  }

let shape_284 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members = [ ("response", { any with reference = Some "Job" }) ];
    closed = Some [ "response" ];
  }

let shape_285 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "declined"; "reason" ];
    members =
      [
        ( "contentChecksum",
          {
            any with
            kinds = Some [ String ];
            pattern = Some [ Step ([ (48, 57); (97, 102) ], 64, Some 64) ];
          } );
        ( "declined",
          { any with kinds = Some [ Boolean ]; enum = Some [ `Bool true ] } );
        ( "reason",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"no-text-layer\"";
                  `Stringlit "\"encrypted\"";
                  `Stringlit "\"corrupt\"";
                  `Stringlit "\"too-large\"";
                  `Stringlit "\"language-not-taken\"";
                  `Stringlit "\"empty\"";
                ];
          } );
      ];
    closed = Some [ "contentChecksum"; "declined"; "reason" ];
  }

let shape_286 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "MarkJobDescription" };
        { any with reference = Some "YieldJobDescription" };
      ];
    discriminator = Some ("jobType", [ ("mark", 0); ("yield", 1) ]);
  }

let shape_287 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ( "mark",
          {
            any with
            kinds = Some [ Object ];
            members =
              [
                ("assessing", { any with reference = Some "Engine" });
                ("commenting", { any with reference = Some "Engine" });
                ("highlighting", { any with reference = Some "Engine" });
                ("linking", { any with reference = Some "Engine" });
                ("tagging", { any with reference = Some "Engine" });
              ];
            closed =
              Some
                [
                  "assessing";
                  "commenting";
                  "highlighting";
                  "linking";
                  "tagging";
                ];
          } );
        ( "yield",
          {
            any with
            kinds = Some [ Object ];
            members = [ ("resource", { any with reference = Some "Engine" }) ];
            closed = Some [ "resource" ];
          } );
      ];
    closed = Some [ "mark"; "yield" ];
  }

let shape_288 () =
  {
    any with
    kinds = Some [ String ];
    min_length = Some 1;
    max_length = Some 2000;
  }

let shape_289 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "status"; "metadata"; "params"; "completedAt"; "error" ];
    members =
      [
        ("attempt", { any with reference = Some "JobAttempt" });
        ("cancelRequested", { any with reference = Some "JobStopRequested" });
        ("completedAt", { any with kinds = Some [ String ] });
        ("error", { any with reference = Some "JobError" });
        ("failureClass", { any with reference = Some "FailureClass" });
        ("holder", { any with reference = Some "UserId" });
        ("made", { any with reference = Some "JobMade" });
        ("metadata", { any with reference = Some "JobMetadata" });
        ("params", { any with reference = Some "JobParams" });
        ("progress", { any with reference = Some "JobStoredProgress" });
        ("startedAt", { any with kinds = Some [ String ] });
        ( "status",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"failed\"" ];
          } );
      ];
    closed =
      Some
        [
          "attempt";
          "cancelRequested";
          "completedAt";
          "error";
          "failureClass";
          "holder";
          "made";
          "metadata";
          "params";
          "progress";
          "startedAt";
          "status";
        ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          required = [ "attempt"; "holder"; "startedAt"; "progress" ];
        };
        {
          any with
          not_all =
            [ [ "attempt" ]; [ "holder" ]; [ "startedAt" ]; [ "progress" ] ];
        };
      ];
  }

let shape_290 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "jobType"; "attempt"; "holder"; "error"; "willRetry" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("attempt", { any with reference = Some "JobAttempt" });
        ("error", { any with kinds = Some [ String ] });
        ("failureClass", { any with reference = Some "FailureClass" });
        ("holder", { any with reference = Some "UserId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ("jobType", { any with reference = Some "JobType" });
        ("made", { any with reference = Some "JobMade" });
        ("willRetry", { any with kinds = Some [ Boolean ] });
        ("yields", { any with reference = Some "JobYield" });
      ];
    held =
      Some
        [
          "annotationId";
          "attempt";
          "error";
          "failureClass";
          "holder";
          "instrument";
          "jobId";
          "jobType";
          "made";
          "willRetry";
          "yields";
        ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          members =
            [
              ( "jobType",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"mark\"" ];
                } );
            ];
          held = Some [ "jobType" ];
          not_all = [ [ "yields" ] ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "yields" ];
          members =
            [
              ( "jobType",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"yield\"" ];
                } );
            ];
          held = Some [ "jobType" ];
        };
      ];
  }

let shape_291 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ( "completedUnits",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("failureClass", { any with reference = Some "FailureClass" });
        ( "unitCursors",
          {
            any with
            kinds = Some [ Object ];
            values = Some { any with reference = Some "UnitCursor" };
          } );
      ];
    closed = Some [ "completedUnits"; "failureClass"; "unitCursors" ];
  }

let shape_292 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "MarkJobFilter" };
        { any with reference = Some "YieldJobFilter" };
      ];
    discriminator = Some ("jobType", [ ("mark", 0); ("yield", 1) ]);
  }

let shape_293 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "worker"; "attempt" ];
    members =
      [
        ("attempt", { any with reference = Some "JobAttempt" });
        ("jobId", { any with reference = Some "JobId" });
        ("worker", { any with reference = Some "JobWorkerId" });
      ];
    closed = Some [ "attempt"; "jobId"; "worker" ];
  }

let shape_294 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step
            ([ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ], 1, Some 128);
        ];
  }

let shape_295 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "attempt"; "holder"; "endedAt" ];
    members =
      [
        ("attempt", { any with reference = Some "JobAttempt" });
        ("endedAt", { any with kinds = Some [ String ] });
        ("error", { any with reference = Some "JobError" });
        ("failureClass", { any with reference = Some "FailureClass" });
        ("holder", { any with reference = Some "UserId" });
      ];
    closed = Some [ "attempt"; "endedAt"; "error"; "failureClass"; "holder" ];
  }

let shape_296 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "limit" ];
    members =
      [
        ("after", { any with reference = Some "JobPosition" });
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "200";
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    closed = Some [ "after"; "limit"; "resourceId" ];
  }

let shape_297 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobs"; "total"; "limit" ];
    members =
      [
        ( "jobs",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "Job" };
          } );
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "200";
          } );
        ("next", { any with reference = Some "JobPosition" });
        ( "total",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    closed = Some [ "jobs"; "limit"; "next"; "total" ];
  }

let shape_298 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members = [ ("response", { any with reference = Some "JobListResponse" }) ];
    held = Some [ "response" ];
  }

let shape_299 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "AnnotationsMade" };
        { any with reference = Some "ResourceMade" };
        { any with reference = Some "AnchoredTextMade" };
      ];
  }

let shape_300 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "id";
        "type";
        "userId";
        "created";
        "revision";
        "retryCount";
        "maxRetries";
      ];
    members =
      [
        ("askedOf", { any with reference = Some "UserId" });
        ( "completedUnits",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("created", { any with kinds = Some [ String ] });
        ("id", { any with reference = Some "JobId" });
        ( "maxRetries",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "retryCount",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "revision",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ("rule", { any with reference = Some "JobRule" });
        ("type", { any with reference = Some "JobType" });
        ( "unitCursors",
          {
            any with
            kinds = Some [ Object ];
            values = Some { any with reference = Some "UnitCursor" };
          } );
        ("userId", { any with reference = Some "UserId" });
      ];
    closed =
      Some
        [
          "askedOf";
          "completedUnits";
          "created";
          "id";
          "maxRetries";
          "retryCount";
          "revision";
          "rule";
          "type";
          "unitCursors";
          "userId";
        ];
  }

let shape_301 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("resourceId", { any with reference = Some "ResourceId" });
        ("schema", { any with reference = Some "TagSchema" });
      ];
  }

let shape_302 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "status"; "metadata"; "params" ];
    members =
      [
        ("lastAttempt", { any with reference = Some "JobLastAttempt" });
        ("metadata", { any with reference = Some "JobMetadata" });
        ("params", { any with reference = Some "JobParams" });
        ( "status",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"pending\"" ];
          } );
      ];
    closed = Some [ "lastAttempt"; "metadata"; "params"; "status" ];
  }

let shape_303 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "created"; "id" ];
    members =
      [
        ("created", { any with kinds = Some [ String ] });
        ("id", { any with reference = Some "JobId" });
      ];
    closed = Some [ "created"; "id" ];
  }

let shape_304 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "percentage" ];
    members =
      [
        ( "completedItems",
          {
            any with
            kinds = Some [ Array ];
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "value"; "foundCount" ];
                  members =
                    [
                      ( "foundCount",
                        {
                          any with
                          kinds = Some [ Integer ];
                          minimum = Some "0";
                          maximum = Some "9007199254740991";
                        } );
                      ( "persistedCount",
                        {
                          any with
                          kinds = Some [ Integer ];
                          minimum = Some "0";
                          maximum = Some "9007199254740991";
                        } );
                      ( "underReported",
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "pieces"; "found"; "counted" ];
                          members =
                            [
                              ( "counted",
                                {
                                  any with
                                  kinds = Some [ Integer ];
                                  minimum = Some "0";
                                  maximum = Some "9007199254740991";
                                } );
                              ( "found",
                                {
                                  any with
                                  kinds = Some [ Integer ];
                                  minimum = Some "0";
                                  maximum = Some "9007199254740991";
                                } );
                              ( "pieces",
                                {
                                  any with
                                  kinds = Some [ Integer ];
                                  minimum = Some "0";
                                  maximum = Some "9007199254740991";
                                } );
                            ];
                          held = Some [ "counted"; "found"; "pieces" ];
                        } );
                      ("value", { any with kinds = Some [ String ] });
                    ];
                  held =
                    Some
                      [
                        "foundCount"; "persistedCount"; "underReported"; "value";
                      ];
                };
          } );
        ( "current",
          {
            any with
            kinds = Some [ Object ];
            required = [ "kind"; "value" ];
            members =
              [
                ( "kind",
                  {
                    any with
                    kinds = Some [ String ];
                    enum =
                      Some
                        [
                          `Stringlit "\"entity-type\"";
                          `Stringlit "\"category\"";
                        ];
                  } );
                ("value", { any with kinds = Some [ String ] });
              ];
            held = Some [ "kind"; "value" ];
          } );
        ( "entitiesEmitted",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "entitiesExpected",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "entitiesFound",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("message", { any with reference = Some "JobProgressMessage" });
        ("percentage", { any with kinds = Some [ Number ] });
        ( "processed",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "total",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held =
      Some
        [
          "completedItems";
          "current";
          "entitiesEmitted";
          "entitiesExpected";
          "entitiesFound";
          "message";
          "percentage";
          "processed";
          "total";
        ];
  }

let shape_305 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "code" ];
    members =
      [
        ( "code",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"analyzing\"" ];
          } );
      ];
    held = Some [ "code" ];
  }

let shape_306 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "code" ];
    members =
      [
        ( "code",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"analyzing-tags\"" ];
          } );
      ];
    held = Some [ "code" ];
  }

let shape_307 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "code"; "count"; "motivation" ];
    members =
      [
        ( "code",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"complete-created\"" ];
          } );
        ( "count",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("motivation", { any with reference = Some "Motivation" });
      ];
    held = Some [ "code"; "count"; "motivation" ];
  }

let shape_308 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "code"; "truncated" ];
    members =
      [
        ( "code",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"complete-generated\"" ];
          } );
        ("truncated", { any with kinds = Some [ Boolean ] });
      ];
    held = Some [ "code"; "truncated" ];
  }

let shape_309 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "code"; "count" ];
    members =
      [
        ( "code",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"creating-annotations\"" ];
          } );
        ( "count",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "code"; "count" ];
  }

let shape_310 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "code" ];
    members =
      [
        ( "code",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"creating-resource\"" ];
          } );
      ];
    held = Some [ "code" ];
  }

let shape_311 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "code"; "count" ];
    members =
      [
        ( "code",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"creating-tag-annotations\"" ];
          } );
        ( "count",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "code"; "count" ];
  }

let shape_312 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "code"; "entityType" ];
    members =
      [
        ( "code",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"detecting-entities\"" ];
          } );
        ("entityType", { any with kinds = Some [ String ] });
      ];
    held = Some [ "code"; "entityType" ];
  }

let shape_313 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "code" ];
    members =
      [
        ( "code",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"generating-resource\"" ];
          } );
      ];
    held = Some [ "code" ];
  }

let shape_314 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "code" ];
    members =
      [
        ( "code",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"loading\"" ];
          } );
      ];
    held = Some [ "code" ];
  }

let shape_315 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "JobProgressLoading" };
        { any with reference = Some "JobProgressAnalyzing" };
        { any with reference = Some "JobProgressAnalyzingTags" };
        { any with reference = Some "JobProgressGeneratingResource" };
        { any with reference = Some "JobProgressCreatingResource" };
        { any with reference = Some "JobProgressCompleteGenerated" };
        { any with reference = Some "JobProgressDetectingEntities" };
        { any with reference = Some "JobProgressCreatingAnnotations" };
        { any with reference = Some "JobProgressCreatingTagAnnotations" };
        { any with reference = Some "JobProgressCompleteCreated" };
      ];
    discriminator =
      Some
        ( "code",
          [
            ("loading", 0);
            ("analyzing", 1);
            ("analyzing-tags", 2);
            ("generating-resource", 3);
            ("creating-resource", 4);
            ("complete-generated", 5);
            ("detecting-entities", 6);
            ("creating-annotations", 7);
            ("creating-tag-annotations", 8);
            ("complete-created", 9);
          ] );
  }

let shape_316 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ( "completedUnits",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ( "unitCursors",
          {
            any with
            kinds = Some [ Object ];
            values = Some { any with reference = Some "UnitCursor" };
          } );
      ];
    closed = Some [ "completedUnits"; "unitCursors" ];
  }

let shape_317 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "job"; "events" ];
    members =
      [
        ("context", { any with reference = Some "GatheredContext" });
        ( "events",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("job", { any with reference = Some "Job" });
        ("made", { any with reference = Some "JobMade" });
      ];
    closed = Some [ "context"; "events"; "job"; "made" ];
  }

let shape_318 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "client"; "number"; "workers" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "client",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step
                    ( [ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ],
                      1,
                      Some 64 );
                ];
          } );
        ( "number",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ( "workers",
          {
            any with
            kinds = Some [ Array ];
            max_items = Some 256;
            items = Some { any with reference = Some "JobWorker" };
          } );
      ];
    closed = Some [ "_userId"; "client"; "number"; "workers" ];
  }

let shape_319 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [
        ( "response",
          {
            any with
            kinds = Some [ Object ];
            required = [ "held" ];
            members =
              [
                ( "held",
                  {
                    any with
                    kinds = Some [ Array ];
                    items = Some { any with reference = Some "JobHeld" };
                  } );
              ];
            closed = Some [ "held" ];
          } );
      ];
    closed = Some [ "response" ];
  }

let shape_320 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "jobType"; "attempt"; "holder" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ("attempt", { any with reference = Some "JobAttempt" });
        ("holder", { any with reference = Some "UserId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ("jobType", { any with reference = Some "JobType" });
        ("yields", { any with reference = Some "JobYield" });
      ];
    held =
      Some
        [
          "annotationId";
          "attempt";
          "holder";
          "instrument";
          "jobId";
          "jobType";
          "yields";
        ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          members =
            [
              ( "jobType",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"mark\"" ];
                } );
            ];
          held = Some [ "jobType" ];
          not_all = [ [ "yields" ] ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "yields" ];
          members =
            [
              ( "jobType",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"yield\"" ];
                } );
            ];
          held = Some [ "jobType" ];
        };
      ];
  }

let shape_321 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "accepted"; "job" ];
    members =
      [
        ("accepted", { any with kinds = Some [ Boolean ] });
        ("job", { any with reference = Some "Job" });
      ];
    closed = Some [ "accepted"; "job" ];
  }

let shape_322 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "attempt"; "progress" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("attempt", { any with reference = Some "JobAttempt" });
        ("jobId", { any with reference = Some "JobId" });
        ("progress", { any with reference = Some "JobProgress" });
      ];
    closed = Some [ "_userId"; "attempt"; "jobId"; "progress" ];
  }

let shape_323 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "MarkJobDone" };
        { any with reference = Some "YieldJobDone" };
        { any with reference = Some "AnchoredTextJobDone" };
        { any with reference = Some "JobDeclined" };
      ];
  }

let shape_324 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"resource-text\"" ];
  }

let shape_325 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "status";
        "metadata";
        "params";
        "attempt";
        "holder";
        "startedAt";
        "progress";
        "heardAt";
      ];
    members =
      [
        ("attempt", { any with reference = Some "JobAttempt" });
        ("cancelRequested", { any with reference = Some "JobStopRequested" });
        ("heardAt", { any with kinds = Some [ String ] });
        ("holder", { any with reference = Some "UserId" });
        ("lastAttempt", { any with reference = Some "JobLastAttempt" });
        ("metadata", { any with reference = Some "JobMetadata" });
        ("params", { any with reference = Some "JobParams" });
        ("progress", { any with reference = Some "JobStoredProgress" });
        ("startedAt", { any with kinds = Some [ String ] });
        ( "status",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"running\"" ];
          } );
        ("worker", { any with reference = Some "JobWorkerId" });
      ];
    closed =
      Some
        [
          "attempt";
          "cancelRequested";
          "heardAt";
          "holder";
          "lastAttempt";
          "metadata";
          "params";
          "progress";
          "startedAt";
          "status";
          "worker";
        ];
  }

let shape_326 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "CompletedJobSettleCommand" };
        { any with reference = Some "FailedJobSettleCommand" };
        { any with reference = Some "ReleasedJobSettleCommand" };
      ];
    discriminator =
      Some ("outcome", [ ("completed", 0); ("failed", 1); ("released", 2) ]);
  }

let shape_327 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members = [ ("response", { any with reference = Some "JobReply" }) ];
    closed = Some [ "response" ];
  }

let shape_328 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId" ];
    members = [ ("jobId", { any with reference = Some "JobId" }) ];
    held = Some [ "jobId" ];
  }

let shape_329 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members = [ ("response", { any with reference = Some "Job" }) ];
    closed = Some [ "response" ];
  }

let shape_330 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "by"; "at" ];
    members =
      [
        ("at", { any with kinds = Some [ String ] });
        ("by", { any with reference = Some "UserId" });
      ];
    closed = Some [ "at"; "by" ];
  }

let shape_331 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "JobProgress" };
        { any with kinds = Some [ Object ]; closed = Some [] };
      ];
  }

let shape_332 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "lastAttempt" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ( "lastAttempt",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    closed = Some [ "_userId"; "instrument"; "jobId"; "lastAttempt" ];
  }

let shape_333 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "accepted"; "job" ];
    members =
      [
        ("accepted", { any with kinds = Some [ Boolean ] });
        ("context", { any with reference = Some "GatheredContext" });
        ("job", { any with reference = Some "Job" });
        ("made", { any with reference = Some "JobMade" });
      ];
    closed = Some [ "accepted"; "context"; "job"; "made" ];
  }

let shape_334 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members = [ ("response", { any with reference = Some "JobTakeReply" }) ];
    closed = Some [ "response" ];
  }

let shape_335 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"mark\""; `Stringlit "\"yield\"" ];
  }

let shape_336 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "accepts" ];
    members =
      [
        ( "accepts",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 64;
            items = Some { any with reference = Some "JobFilter" };
          } );
        ("engine", { any with reference = Some "Engine" });
        ("id", { any with reference = Some "JobWorkerId" });
        ("limits", { any with reference = Some "InferenceLimits" });
      ];
    closed = Some [ "accepts"; "engine"; "id"; "limits" ];
  }

let shape_337 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step
            ([ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ], 1, Some 64);
        ];
  }

let shape_338 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "account"; "registeredAt"; "workers" ];
    members =
      [
        ("account", { any with reference = Some "UserId" });
        ("registeredAt", { any with kinds = Some [ String ] });
        ( "workers",
          {
            any with
            kinds = Some [ Array ];
            max_items = Some 256;
            items = Some { any with reference = Some "JobWorker" };
          } );
      ];
    closed = Some [ "account"; "registeredAt"; "workers" ];
  }

let shape_339 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "said"; "client"; "number" ];
    members =
      [
        ( "client",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step
                    ( [ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ],
                      1,
                      Some 64 );
                ];
          } );
        ( "number",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ("said", { any with reference = Some "JobWorkersOfAccount" });
      ];
    closed = Some [ "client"; "number"; "said" ];
  }

let shape_340 () = { any with kinds = Some [ Object ]; closed = Some [] }

let shape_341 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [
        ( "response",
          {
            any with
            kinds = Some [ Object ];
            required = [ "accounts" ];
            members =
              [
                ( "accounts",
                  {
                    any with
                    kinds = Some [ Array ];
                    items =
                      Some { any with reference = Some "JobWorkersOfAccount" };
                  } );
              ];
            closed = Some [ "accounts" ];
          } );
      ];
    closed = Some [ "response" ];
  }

let shape_342 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"resource\""; `Stringlit "\"anchored-text\"" ];
  }

let shape_343 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "domain" ];
    members =
      [
        ("domain", { any with kinds = Some [ String ] });
        ("gitBranch", { any with kinds = Some [ String ] });
        ("name", { any with kinds = Some [ String ] });
      ];
    held = Some [ "domain"; "gitBranch"; "name" ];
  }

let shape_344 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step ([ (100, 100) ], 1, Some 1);
          Step ([ (105, 105) ], 1, Some 1);
          Step ([ (100, 100) ], 1, Some 1);
          Step ([ (58, 58) ], 1, Some 1);
          Step ([ (119, 119) ], 1, Some 1);
          Step ([ (101, 101) ], 1, Some 1);
          Step ([ (98, 98) ], 1, Some 1);
          Group
            ( [
                [
                  Step ([ (58, 58) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step ([ (46, 46) ], 0, Some 2);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (65, 90);
                                        (95, 95);
                                        (97, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (37, 37) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [ (48, 49); (56, 57); (65, 70) ],
                                              1,
                                              Some 1 );
                                          Step
                                            ([ (48, 57); (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (50, 50) ], 1, Some 1);
                                          Step
                                            ( [ (48, 57); (65, 67); (70, 70) ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (51, 51) ], 1, Some 1);
                                          Step ([ (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (52, 52) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (53, 53) ], 1, Some 1);
                                          Step ([ (66, 69) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (54, 54) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (55, 55) ], 1, Some 1);
                                          Step
                                            ([ (66, 68); (70, 70) ], 1, Some 1);
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [ Step ([ (46, 46) ], 3, Some 3) ];
                      ],
                      1,
                      Some 1 );
                  Step
                    ( [ (45, 46); (48, 57); (65, 90); (95, 95); (97, 122) ],
                      0,
                      None );
                  Group
                    ( [
                        [
                          Step ([ (37, 37) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ([ (48, 49); (56, 57); (65, 70) ], 1, Some 1);
                                  Step ([ (48, 57); (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (50, 50) ], 1, Some 1);
                                  Step
                                    ([ (48, 57); (65, 67); (70, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (51, 51) ], 1, Some 1);
                                  Step ([ (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (52, 52) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (53, 53) ], 1, Some 1);
                                  Step ([ (66, 69) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (54, 54) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (55, 55) ], 1, Some 1);
                                  Step ([ (66, 68); (70, 70) ], 1, Some 1);
                                ];
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [
                                (45, 46); (48, 57); (65, 90); (95, 95); (97, 122);
                              ],
                              0,
                              None );
                        ];
                      ],
                      0,
                      None );
                ];
              ],
              1,
              None );
        ];
  }

let shape_345 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "HttpEndpoint" };
        { any with reference = Some "LocalEndpoint" };
      ];
    discriminator = Some ("kind", [ ("http", 0); ("local", 1) ]);
  }

let shape_346 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "domain" ];
    members =
      [
        ( "domain",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Group
                    ( [
                        [
                          Step ([ (46, 46) ], 0, Some 2);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (65, 90);
                                        (95, 95);
                                        (97, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (37, 37) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [ (48, 49); (56, 57); (65, 70) ],
                                              1,
                                              Some 1 );
                                          Step
                                            ([ (48, 57); (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (50, 50) ], 1, Some 1);
                                          Step
                                            ( [ (48, 57); (65, 67); (70, 70) ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (51, 51) ], 1, Some 1);
                                          Step ([ (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (52, 52) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (53, 53) ], 1, Some 1);
                                          Step ([ (66, 69) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (54, 54) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (55, 55) ], 1, Some 1);
                                          Step
                                            ([ (66, 68); (70, 70) ], 1, Some 1);
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [ Step ([ (46, 46) ], 3, Some 3) ];
                      ],
                      1,
                      Some 1 );
                  Step
                    ( [ (45, 46); (48, 57); (65, 90); (95, 95); (97, 122) ],
                      0,
                      None );
                  Group
                    ( [
                        [
                          Step ([ (37, 37) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ([ (48, 49); (56, 57); (65, 70) ], 1, Some 1);
                                  Step ([ (48, 57); (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (50, 50) ], 1, Some 1);
                                  Step
                                    ([ (48, 57); (65, 67); (70, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (51, 51) ], 1, Some 1);
                                  Step ([ (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (52, 52) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (53, 53) ], 1, Some 1);
                                  Step ([ (66, 69) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (54, 54) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (55, 55) ], 1, Some 1);
                                  Step ([ (66, 68); (70, 70) ], 1, Some 1);
                                ];
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [
                                (45, 46); (48, 57); (65, 90); (95, 95); (97, 122);
                              ],
                              0,
                              None );
                        ];
                      ],
                      0,
                      None );
                  Group
                    ( [
                        [
                          Step ([ (58, 58) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step ([ (46, 46) ], 0, Some 2);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (65, 90);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (37, 37) ], 1, Some 1);
                                          Group
                                            ( [
                                                [
                                                  Step
                                                    ( [
                                                        (48, 49);
                                                        (56, 57);
                                                        (65, 70);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                  Step
                                                    ( [ (48, 57); (65, 70) ],
                                                      1,
                                                      Some 1 );
                                                ];
                                                [
                                                  Step ([ (50, 50) ], 1, Some 1);
                                                  Step
                                                    ( [
                                                        (48, 57);
                                                        (65, 67);
                                                        (70, 70);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                ];
                                                [
                                                  Step ([ (51, 51) ], 1, Some 1);
                                                  Step ([ (65, 70) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (52, 52) ], 1, Some 1);
                                                  Step ([ (48, 48) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (53, 53) ], 1, Some 1);
                                                  Step ([ (66, 69) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (54, 54) ], 1, Some 1);
                                                  Step ([ (48, 48) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (55, 55) ], 1, Some 1);
                                                  Step
                                                    ( [ (66, 68); (70, 70) ],
                                                      1,
                                                      Some 1 );
                                                ];
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [ Step ([ (46, 46) ], 3, Some 3) ];
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [
                                (45, 46); (48, 57); (65, 90); (95, 95); (97, 122);
                              ],
                              0,
                              None );
                          Group
                            ( [
                                [
                                  Step ([ (37, 37) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [ (48, 49); (56, 57); (65, 70) ],
                                              1,
                                              Some 1 );
                                          Step
                                            ([ (48, 57); (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (50, 50) ], 1, Some 1);
                                          Step
                                            ( [ (48, 57); (65, 67); (70, 70) ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (51, 51) ], 1, Some 1);
                                          Step ([ (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (52, 52) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (53, 53) ], 1, Some 1);
                                          Step ([ (66, 69) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (54, 54) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (55, 55) ], 1, Some 1);
                                          Step
                                            ([ (66, 68); (70, 70) ], 1, Some 1);
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [
                                        (45, 46);
                                        (48, 57);
                                        (65, 90);
                                        (95, 95);
                                        (97, 122);
                                      ],
                                      0,
                                      None );
                                ];
                              ],
                              0,
                              None );
                        ];
                      ],
                      0,
                      None );
                ];
          } );
        ("name", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "domain"; "name" ];
  }

let shape_347 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "expectedDid"; "observedDid" ];
    members =
      [
        ("expectedDid", { any with reference = Some "KbDid" });
        ("observedDid", { any with reference = Some "KbDid" });
      ];
    closed = Some [ "expectedDid"; "observedDid" ];
  }

let shape_348 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"local\""; `Stringlit "\"codespace\"" ];
  }

let shape_349 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "at" ];
    members =
      [
        ("at", { any with kinds = Some [ String ] });
        ("gitBranch", { any with kinds = Some [ String ] });
      ];
    held = Some [ "at"; "gitBranch" ];
  }

let shape_350 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"recorded\"";
          `Stringlit "\"conflict\"";
          `Stringlit "\"no-verdict\"";
        ];
  }

let shape_351 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          required = [ "kind" ];
          members =
            [
              ( "kind",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"recorded\"" ];
                  all_of = [ { any with reference = Some "KbReadKind" } ];
                } );
            ];
          closed = Some [ "kind" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "kind"; "observedDid"; "observedName" ];
          members =
            [
              ( "kind",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"conflict\"" ];
                  all_of = [ { any with reference = Some "KbReadKind" } ];
                } );
              ("observedDid", { any with reference = Some "KbDid" });
              ("observedName", { any with kinds = Some [ String ] });
            ];
          closed = Some [ "kind"; "observedDid"; "observedName" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "kind" ];
          members =
            [
              ( "kind",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"no-verdict\"" ];
                  all_of = [ { any with reference = Some "KbReadKind" } ];
                } );
            ];
          closed = Some [ "kind" ];
        };
      ];
    discriminator =
      Some ("kind", [ ("recorded", 0); ("conflict", 1); ("no-verdict", 2) ]);
  }

let shape_352 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"authenticated\"";
          `Stringlit "\"expired\"";
          `Stringlit "\"signed-out\"";
        ];
  }

let shape_353 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "id"; "label"; "endpoint" ];
    members =
      [
        ("endpoint", { any with reference = Some "KbEndpoint" });
        ("id", { any with kinds = Some [ String ] });
        ("label", { any with kinds = Some [ String ] });
      ];
    held = Some [ "endpoint"; "id"; "label" ];
  }

let shape_354 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "KbTarget" };
        { any with reference = Some "NewKnowledgeBase" };
      ];
  }

let shape_355 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "what"; "path"; "encoding"; "writtenBy"; "change"; "required" ];
    members =
      [
        ( "change",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"appended\"";
                  `Stringlit "\"writtenOver\"";
                  `Stringlit "\"never\"";
                ];
          } );
        ( "encoding",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"yaml\"";
                  `Stringlit "\"json\"";
                  `Stringlit "\"jsonLines\"";
                  `Stringlit "\"text\"";
                  `Stringlit "\"bytes\"";
                ];
          } );
        ("path", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("required", { any with kinds = Some [ Boolean ] });
        ( "shardedBy",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"resourceId\"";
                  `Stringlit "\"conversationId\"";
                  `Stringlit "\"principalDid\"";
                ];
          } );
        ( "what",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "writtenBy",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"archivist\""; `Stringlit "\"person\"" ];
          } );
      ];
    closed =
      Some
        [
          "change";
          "encoding";
          "path";
          "required";
          "schema";
          "shardedBy";
          "what";
          "writtenBy";
        ];
  }

let shape_356 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "name";
        "key";
        "recorded";
        "placement";
        "starting";
        "healthy";
        "services";
      ];
    members =
      [
        ("did", { any with reference = Some "KbDid" });
        ("gateway", { any with kinds = Some [ String ] });
        ("healthy", { any with kinds = Some [ Boolean ] });
        ("identityError", { any with kinds = Some [ String ] });
        ("kb", { any with reference = Some "DiscoveredKB" });
        ("key", { any with kinds = Some [ String ] });
        ("lan", { any with kinds = Some [ String ] });
        ("name", { any with kinds = Some [ String ] });
        ("placement", { any with reference = Some "KbPlacement" });
        ("recorded", { any with kinds = Some [ Boolean ] });
        ("repo", { any with kinds = Some [ String ] });
        ("root", { any with kinds = Some [ String ] });
        ("runtime", { any with reference = Some "Runtime" });
        ("secretStore", { any with kinds = Some [ String ] });
        ( "services",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ServiceStatus" };
          } );
        ("session", { any with reference = Some "Session" });
        ("siteName", { any with kinds = Some [ String ] });
        ("starting", { any with kinds = Some [ Boolean ] });
        ("startsUnder", { any with reference = Some "Runtime" });
        ("workload", { any with reference = Some "WorkloadStatus" });
      ];
    closed =
      Some
        [
          "did";
          "gateway";
          "healthy";
          "identityError";
          "kb";
          "key";
          "lan";
          "name";
          "placement";
          "recorded";
          "repo";
          "root";
          "runtime";
          "secretStore";
          "services";
          "session";
          "siteName";
          "starting";
          "startsUnder";
          "workload";
        ];
  }

let shape_357 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "nodes"; "edges" ];
    members =
      [
        ( "edges",
          {
            any with
            kinds = Some [ Array ];
            max_items = Some 1000;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "source"; "target"; "type" ];
                  members =
                    [
                      ("bidirectional", { any with kinds = Some [ Boolean ] });
                      ("metadata", { any with kinds = Some [ Object ] });
                      ("source", { any with kinds = Some [ String ] });
                      ("target", { any with kinds = Some [ String ] });
                      ("type", { any with kinds = Some [ String ] });
                    ];
                  held =
                    Some
                      [
                        "bidirectional"; "metadata"; "source"; "target"; "type";
                      ];
                };
          } );
        ( "nodes",
          {
            any with
            kinds = Some [ Array ];
            max_items = Some 500;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  variants =
                    [
                      { any with reference = Some "GraphResourceNode" };
                      { any with reference = Some "GraphAnnotationNode" };
                    ];
                  discriminator =
                    Some ("type", [ ("resource", 0); ("annotation", 1) ]);
                };
          } );
        ("truncated", { any with kinds = Some [ Boolean ] });
      ];
    held = Some [ "edges"; "nodes"; "truncated" ];
  }

let shape_358 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [ "connections"; "citedBy"; "citedByCount"; "siblingEntityTypes" ];
    members =
      [
        ( "citedBy",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "GraphCiter" };
          } );
        ( "citedByCount",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "connections",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "GraphConnection" };
          } );
        ( "siblingEntityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
      ];
    closed =
      Some [ "citedBy"; "citedByCount"; "connections"; "siblingEntityTypes" ];
  }

let shape_359 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "kind"; "metadata"; "spec" ];
    members =
      [
        ("apiVersion", { any with reference = Some "StackApiVersion" });
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"KnowledgeIndex\"" ];
          } );
        ("metadata", { any with reference = Some "Metadata" });
        ( "spec",
          {
            any with
            kinds = Some [ Object ];
            required =
              [
                "knowledgeBase";
                "logLevel";
                "graph";
                "vectors";
                "embedding";
                "librarian";
                "smelter";
                "weaver";
              ];
            members =
              [
                ( "embedding",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "type"; "model"; "chunking" ];
                    members =
                      [
                        ("apiKey", { any with reference = Some "SecretRef" });
                        ( "chunking",
                          {
                            any with
                            kinds = Some [ Object ];
                            required = [ "chunkSize"; "overlap" ];
                            members =
                              [
                                ( "chunkSize",
                                  {
                                    any with
                                    kinds = Some [ Integer ];
                                    minimum = Some "1";
                                    maximum = Some "9007199254740991";
                                  } );
                                ( "overlap",
                                  {
                                    any with
                                    kinds = Some [ Integer ];
                                    minimum = Some "0";
                                    maximum = Some "9007199254740991";
                                  } );
                              ];
                            closed = Some [ "chunkSize"; "overlap" ];
                          } );
                        ( "endpoint",
                          {
                            any with
                            kinds = Some [ String ];
                            min_length = Some 1;
                          } );
                        ( "model",
                          {
                            any with
                            kinds = Some [ String ];
                            min_length = Some 1;
                          } );
                        ( "type",
                          {
                            any with
                            kinds = Some [ String ];
                            min_length = Some 1;
                          } );
                      ];
                    closed =
                      Some [ "apiKey"; "chunking"; "endpoint"; "model"; "type" ];
                  } );
                ( "graph",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "type"; "username" ];
                    members =
                      [
                        ( "external",
                          {
                            any with
                            kinds = Some [ Object ];
                            required = [ "uri"; "password" ];
                            members =
                              [
                                ( "password",
                                  { any with reference = Some "SecretRef" } );
                                ("uri", { any with reference = Some "Neo4jUri" });
                              ];
                            closed = Some [ "password"; "uri" ];
                          } );
                        ("image", { any with reference = Some "Image" });
                        ("resources", { any with reference = Some "Resources" });
                        ( "type",
                          {
                            any with
                            kinds = Some [ String ];
                            min_length = Some 1;
                          } );
                        ( "username",
                          {
                            any with
                            kinds = Some [ String ];
                            min_length = Some 1;
                          } );
                      ];
                    closed =
                      Some
                        [ "external"; "image"; "resources"; "type"; "username" ];
                    all_of = [ { any with reference = Some "Runner" } ];
                  } );
                ( "knowledgeBase",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (48, 57); (97, 122) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ([ (45, 45); (48, 57); (97, 122) ], 0, None);
                                  Step ([ (48, 57); (97, 122) ], 1, Some 1);
                                ];
                              ],
                              0,
                              Some 1 );
                        ];
                  } );
                ( "librarian",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "image"; "resources"; "gather"; "search" ];
                    members =
                      [
                        ( "gather",
                          {
                            any with
                            kinds = Some [ Object ];
                            required = [ "settleTimeoutMs" ];
                            members =
                              [
                                ( "settleTimeoutMs",
                                  {
                                    any with
                                    kinds = Some [ Integer ];
                                    minimum = Some "1";
                                    maximum = Some "9007199254740991";
                                  } );
                              ];
                            closed = Some [ "settleTimeoutMs" ];
                          } );
                        ("image", { any with reference = Some "Image" });
                        ("resources", { any with reference = Some "Resources" });
                        ( "search",
                          {
                            any with
                            kinds = Some [ Object ];
                            required = [ "semanticFloor" ];
                            members =
                              [
                                ( "semanticFloor",
                                  {
                                    any with
                                    kinds = Some [ Number ];
                                    minimum = Some "0";
                                    maximum = Some "1";
                                  } );
                              ];
                            closed = Some [ "semanticFloor" ];
                          } );
                      ];
                    closed = Some [ "gather"; "image"; "resources"; "search" ];
                  } );
                ("logLevel", { any with reference = Some "LogLevel" });
                ( "smelter",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "image"; "resources" ];
                    members =
                      [
                        ("image", { any with reference = Some "Image" });
                        ("resources", { any with reference = Some "Resources" });
                      ];
                    closed = Some [ "image"; "resources" ];
                  } );
                ( "vectors",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "type" ];
                    members =
                      [
                        ( "external",
                          {
                            any with
                            kinds = Some [ Object ];
                            required =
                              [
                                "host"; "port"; "smelterToken"; "librarianToken";
                              ];
                            members =
                              [
                                ( "host",
                                  {
                                    any with
                                    kinds = Some [ String ];
                                    min_length = Some 1;
                                  } );
                                ( "librarianToken",
                                  { any with reference = Some "SecretRef" } );
                                ( "port",
                                  {
                                    any with
                                    kinds = Some [ Integer ];
                                    minimum = Some "1";
                                    maximum = Some "65535";
                                  } );
                                ( "smelterToken",
                                  { any with reference = Some "SecretRef" } );
                              ];
                            closed =
                              Some
                                [
                                  "host";
                                  "librarianToken";
                                  "port";
                                  "smelterToken";
                                ];
                          } );
                        ("image", { any with reference = Some "Image" });
                        ("resources", { any with reference = Some "Resources" });
                        ( "shared",
                          { any with kinds = Some [ Object ]; closed = Some [] }
                        );
                        ( "type",
                          {
                            any with
                            kinds = Some [ String ];
                            min_length = Some 1;
                          } );
                      ];
                    closed =
                      Some
                        [ "external"; "image"; "resources"; "shared"; "type" ];
                    variants =
                      [
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "shared" ];
                          not_all =
                            [ [ "image" ]; [ "resources" ]; [ "external" ] ];
                        };
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "image"; "resources" ];
                          not_all = [ [ "shared" ]; [ "external" ] ];
                        };
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "external" ];
                          not_all =
                            [ [ "shared" ]; [ "image" ]; [ "resources" ] ];
                        };
                      ];
                  } );
                ( "weaver",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "image"; "resources" ];
                    members =
                      [
                        ("image", { any with reference = Some "Image" });
                        ("resources", { any with reference = Some "Resources" });
                      ];
                    closed = Some [ "image"; "resources" ];
                  } );
              ];
            closed =
              Some
                [
                  "embedding";
                  "graph";
                  "knowledgeBase";
                  "librarian";
                  "logLevel";
                  "smelter";
                  "vectors";
                  "weaver";
                ];
          } );
      ];
    closed = Some [ "apiVersion"; "kind"; "metadata"; "spec" ];
  }

let shape_360 () =
  {
    any with
    kinds = Some [ Object ];
    values = Some { any with reference = Some "PersistedEventId" };
    names = Some { any with reference = Some "ResourceId" };
  }

let shape_361 () =
  {
    any with
    kinds = Some [ Array ];
    min_items = Some 1;
    items =
      Some
        {
          any with
          kinds = Some [ String ];
          pattern =
            Some
              [
                Step ([ (0, 1114111) ], 0, None);
                Step
                  ( [
                      (0, 8);
                      (14, 31);
                      (33, 159);
                      (161, 5759);
                      (5761, 8191);
                      (8203, 8231);
                      (8234, 8238);
                      (8240, 8286);
                      (8288, 12287);
                      (12289, 65278);
                      (65280, 1114111);
                    ],
                    1,
                    Some 1 );
                Step ([ (0, 1114111) ], 0, None);
              ];
        };
  }

let shape_362 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "kb";
        "gatewayUrl";
        "identity";
        "archivist";
        "graph";
        "vectors";
        "embedding";
        "matcher";
        "gatherer";
        "modelCatalogue";
        "gather";
        "search";
        "port";
        "logLevel";
        "logFormat";
      ];
    members =
      [
        ("archivist", { any with reference = Some "ServiceAddress" });
        ("embedding", { any with reference = Some "EmbeddingConfig" });
        ("gatewayUrl", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "gather",
          {
            any with
            kinds = Some [ Object ];
            required = [ "settleTimeoutMs" ];
            members =
              [
                ( "settleTimeoutMs",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
              ];
            closed = Some [ "settleTimeoutMs" ];
          } );
        ("gatherer", { any with reference = Some "LibrarianEngineConfig" });
        ("graph", { any with reference = Some "GraphConfig" });
        ("identity", { any with reference = Some "ServiceIdentity" });
        ("kb", { any with reference = Some "KbIdentity" });
        ("logFormat", { any with reference = Some "LogFormat" });
        ("logLevel", { any with reference = Some "LogLevel" });
        ("matcher", { any with reference = Some "LibrarianEngineConfig" });
        ( "modelCatalogue",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ( "port",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "65535";
          } );
        ( "search",
          {
            any with
            kinds = Some [ Object ];
            required = [ "semanticFloor" ];
            members =
              [
                ( "semanticFloor",
                  {
                    any with
                    kinds = Some [ Number ];
                    minimum = Some "0";
                    maximum = Some "1";
                  } );
              ];
            closed = Some [ "semanticFloor" ];
          } );
        ("vectors", { any with reference = Some "VectorsConfig" });
      ];
    closed =
      Some
        [
          "archivist";
          "embedding";
          "gatewayUrl";
          "gather";
          "gatherer";
          "graph";
          "identity";
          "kb";
          "logFormat";
          "logLevel";
          "matcher";
          "modelCatalogue";
          "port";
          "search";
          "vectors";
        ];
  }

let shape_363 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "engine"; "baseUrl" ];
    members =
      [
        ("apiKeyEnv", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("baseUrl", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("engine", { any with reference = Some "Engine" });
      ];
    closed = Some [ "apiKeyEnv"; "baseUrl"; "engine" ];
  }

let shape_364 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "status"; "kb"; "actors"; "stream"; "stores"; "models" ];
    members =
      [
        ( "actors",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 2;
            items =
              Some
                {
                  any with
                  kinds = Some [ String ];
                  enum =
                    Some [ `Stringlit "\"matcher\""; `Stringlit "\"gatherer\"" ];
                };
          } );
        ("kb", { any with reference = Some "KbDid" });
        ( "models",
          {
            any with
            kinds = Some [ Object ];
            required = [ "embedding"; "matcher"; "gatherer" ];
            members =
              [
                ( "embedding",
                  { any with reference = Some "LibrarianModelAsked" } );
                ("gatherer", { any with reference = Some "LibrarianModelAsked" });
                ("matcher", { any with reference = Some "LibrarianModelAsked" });
              ];
            closed = Some [ "embedding"; "gatherer"; "matcher" ];
          } );
        ( "status",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"ok\"" ];
          } );
        ( "stores",
          {
            any with
            kinds = Some [ Object ];
            required = [ "graph"; "vectors" ];
            members =
              [
                ("graph", { any with reference = Some "LibrarianStoreAsked" });
                ("vectors", { any with reference = Some "LibrarianStoreAsked" });
              ];
            closed = Some [ "graph"; "vectors" ];
          } );
        ("stream", { any with reference = Some "ConnectionState" });
      ];
    closed = Some [ "actors"; "kb"; "models"; "status"; "stores"; "stream" ];
  }

let shape_365 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"unasked\"";
          `Stringlit "\"answered\"";
          `Stringlit "\"failed\"";
        ];
  }

let shape_366 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "candidate"; "score" ];
    members =
      [
        ("candidate", { any with kinds = Some [ Number ] });
        ("score", { any with kinds = Some [ Number ] });
      ];
    closed = Some [ "candidate"; "score" ];
  }

let shape_367 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "suggestion" ];
    members = [ ("suggestion", { any with kinds = Some [ String ] }) ];
    closed = Some [ "suggestion" ];
  }

let shape_368 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"answered\""; `Stringlit "\"failed\"" ];
  }

let shape_369 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "ErrorResponse" };
        {
          any with
          kinds = Some [ Object ];
          required = [ "code" ];
          members =
            [
              ( "code",
                {
                  any with
                  kinds = Some [ String ];
                  enum =
                    Some
                      [
                        `Stringlit "\"streams\"";
                        `Stringlit "\"emit-rate\"";
                        `Stringlit "\"unanswered-requests\"";
                        `Stringlit "\"capacity\"";
                        `Stringlit "\"refusal-rate\"";
                      ];
                } );
            ];
          held = Some [ "code" ];
        };
      ];
  }

let shape_370 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "motivation"; "entityTypes" ];
    members =
      [
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with kinds = Some [ String ] };
          } );
        ("includeDescriptiveReferences", { any with kinds = Some [ Boolean ] });
        ("language", { any with kinds = Some [ String ] });
        ( "motivation",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"linking\"" ];
          } );
        ("sourceLanguage", { any with kinds = Some [ String ] });
      ];
    closed =
      Some
        [
          "entityTypes";
          "includeDescriptiveReferences";
          "language";
          "motivation";
          "sourceLanguage";
        ];
  }

let shape_371 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversations"; "total"; "offset"; "limit" ];
    members =
      [
        ( "conversations",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ConversationSummary" };
          } );
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ( "offset",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "total",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "conversations"; "limit"; "offset"; "total" ];
  }

let shape_372 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resources"; "total"; "offset"; "limit" ];
    members =
      [
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ( "offset",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "resources",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ResourceDescriptor" };
          } );
        ( "total",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "limit"; "offset"; "resources"; "total" ];
  }

let shape_373 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "kind"; "kbId" ];
    members =
      [
        ("kbId", { any with kinds = Some [ String ] });
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"local\"" ];
          } );
      ];
    held = Some [ "kbId"; "kind" ];
  }

let shape_374 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "placement"; "path"; "present"; "registered"; "recorded" ];
    members =
      [
        ("config", { any with kinds = Some [ String ] });
        ( "configs",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ( "current",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"cwd\""; `Stringlit "\"xynolog-root\"" ];
          } );
        ("did", { any with reference = Some "KbDid" });
        ("identityError", { any with kinds = Some [ String ] });
        ("lastUsed", { any with kinds = Some [ String ] });
        ("path", { any with kinds = Some [ String ] });
        ( "placement",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"local\"" ];
          } );
        ("present", { any with kinds = Some [ Boolean ] });
        ("recorded", { any with kinds = Some [ Boolean ] });
        ("registered", { any with kinds = Some [ Boolean ] });
        ("siteName", { any with kinds = Some [ String ] });
      ];
    closed =
      Some
        [
          "config";
          "configs";
          "current";
          "did";
          "identityError";
          "lastUsed";
          "path";
          "placement";
          "present";
          "recorded";
          "registered";
          "siteName";
        ];
  }

let shape_375 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "kind"; "root" ];
    members =
      [
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"local\"" ];
          } );
        ("root", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "kind"; "root" ];
  }

let shape_376 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"json\""; `Stringlit "\"simple\"" ];
  }

let shape_377 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"error\"";
          `Stringlit "\"warn\"";
          `Stringlit "\"info\"";
          `Stringlit "\"http\"";
          `Stringlit "\"debug\"";
        ];
  }

let shape_378 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "requestId"; "service"; "stream"; "line"; "receivedAt" ];
    members =
      [
        ("line", { any with kinds = Some [ String ] });
        ("receivedAt", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("requestId", { any with reference = Some "RequestId" });
        ("service", { any with reference = Some "ServiceRole" });
        ("stream", { any with reference = Some "OutputStream" });
        ("worker", { any with reference = Some "WorkerName" });
      ];
    closed =
      Some [ "line"; "receivedAt"; "requestId"; "service"; "stream"; "worker" ];
  }

let shape_379 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("runtime", { any with reference = Some "Runtime" });
        ("service", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("target", { any with reference = Some "Target" });
        ("worker", { any with reference = Some "WorkerName" });
      ];
    closed = Some [ "apiVersion"; "runtime"; "service"; "target"; "worker" ];
  }

let shape_380 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "services" ];
    members =
      [
        ( "services",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ServiceRole" };
          } );
      ];
    closed = Some [ "services" ];
  }

let shape_381 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "definedBy"; "knowledgeBases" ];
    members =
      [
        ( "definedBy",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some [ `Stringlit "\"machine\""; `Stringlit "\"knowledge-base\"" ];
          } );
        ( "knowledgeBases",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "WorkerKnowledgeBase" };
          } );
        ("name", { any with reference = Some "WorkerName" });
      ];
    closed = Some [ "definedBy"; "knowledgeBases"; "name" ];
  }

let shape_382 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"message\"";
          `Stringlit "\"instructions\"";
          `Stringlit "\"tool-definitions\"";
        ];
  }

let shape_383 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "target"; "motivation" ];
    members =
      [
        ("attempt", { any with reference = Some "JobAttempt" });
        ("body", { any with reference = Some "AnnotationBodies" });
        ("jobId", { any with reference = Some "JobId" });
        ("motivation", { any with reference = Some "Motivation" });
        ("target", { any with reference = Some "AnnotationTarget" });
      ];
    closed = Some [ "attempt"; "body"; "jobId"; "motivation"; "target" ];
  }

let shape_384 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "_userId"; "instrument"; "resourceId" ];
  }

let shape_385 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "annotations" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "annotations",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "Annotation" };
          } );
        ("attempt", { any with reference = Some "JobAttempt" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held =
      Some
        [
          "_userId";
          "annotations";
          "attempt";
          "instrument";
          "jobId";
          "resourceId";
        ];
  }

let shape_386 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [
        ( "response",
          {
            any with
            kinds = Some [ Object ];
            required = [ "persisted"; "annotationIds" ];
            members =
              [
                ( "annotationIds",
                  {
                    any with
                    kinds = Some [ Array ];
                    items = Some { any with reference = Some "AnnotationId" };
                  } );
                ( "persisted",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "0";
                    maximum = Some "9007199254740991";
                  } );
              ];
            held = Some [ "annotationIds"; "persisted" ];
          } );
      ];
    held = Some [ "response" ];
  }

let shape_387 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [ ("response", { any with reference = Some "MarkCreateOkResponse" }) ];
    held = Some [ "response" ];
  }

let shape_388 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotationId" ];
    members = [ ("annotationId", { any with reference = Some "AnnotationId" }) ];
    held = Some [ "annotationId" ];
  }

let shape_389 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "request" ];
    members =
      [
        ("attempt", { any with reference = Some "JobAttempt" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ("request", { any with reference = Some "CreateAnnotationRequest" });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "attempt"; "instrument"; "jobId"; "request"; "resourceId" ];
  }

let shape_390 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotationId" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("annotationId", { any with reference = Some "AnnotationId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "_userId"; "annotationId"; "instrument"; "resourceId" ];
  }

let shape_391 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [
        ( "response",
          {
            any with
            kinds = Some [ Object ];
            required = [ "annotationId" ];
            members =
              [ ("annotationId", { any with reference = Some "AnnotationId" }) ];
            held = Some [ "annotationId" ];
          } );
      ];
    held = Some [ "response" ];
  }

let shape_392 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobType"; "resourceId"; "params" ];
    members =
      [
        ( "jobType",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"mark\"" ];
          } );
        ("params", { any with reference = Some "MarkJobParams" });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    closed = Some [ "jobType"; "params"; "resourceId" ];
  }

let shape_393 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "found" ];
    members =
      [
        ( "byCategory",
          {
            any with
            kinds = Some [ Object ];
            values =
              Some
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "0";
                  maximum = Some "9007199254740991";
                };
          } );
        ( "errors",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ( "found",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "uncheckedPieces",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ( "underReportedPieces",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    closed =
      Some
        [
          "byCategory";
          "errors";
          "found";
          "uncheckedPieces";
          "underReportedPieces";
        ];
  }

let shape_394 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobType"; "params" ];
    members =
      [
        ( "jobType",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"mark\"" ];
          } );
        ( "params",
          {
            any with
            kinds = Some [ Object ];
            required = [ "motivation" ];
            members =
              [ ("motivation", { any with reference = Some "Motivation" }) ];
            closed = Some [ "motivation" ];
          } );
      ];
    closed = Some [ "jobType"; "params" ];
  }

let shape_395 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "HighlightingJobParams" };
        { any with reference = Some "CommentingJobParams" };
        { any with reference = Some "AssessingJobParams" };
        { any with reference = Some "LinkingJobParams" };
        { any with reference = Some "TaggingJobParams" };
      ];
    discriminator =
      Some
        ( "motivation",
          [
            ("highlighting", 0);
            ("commenting", 1);
            ("assessing", 2);
            ("linking", 3);
            ("tagging", 4);
          ] );
  }

let shape_396 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "MarkJobDone" };
        { any with reference = Some "JobDeclined" };
      ];
  }

let shape_397 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversationId"; "name" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("conversationId", { any with reference = Some "ConversationId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("name", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    held = Some [ "_userId"; "conversationId"; "instrument"; "name" ];
  }

let shape_398 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "source"; "selector"; "motivation" ];
    members =
      [
        ("motivation", { any with reference = Some "Motivation" });
        ("selector", { any with reference = Some "AnnotationSelector" });
        ("source", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "motivation"; "selector"; "source" ];
  }

let shape_399 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "source"; "motivation"; "selector" ];
    members =
      [
        ("body", { any with reference = Some "AnnotationBodies" });
        ("motivation", { any with reference = Some "Motivation" });
        ("selector", { any with reference = Some "AnnotationSelector" });
        ("source", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "body"; "motivation"; "selector"; "source" ];
  }

let shape_400 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "_userId"; "instrument"; "resourceId" ];
  }

let shape_401 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "annotationId"; "resourceId"; "operations" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("annotationId", { any with reference = Some "AnnotationId" });
        ( "operations",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "BodyOperation" };
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "_userId"; "annotationId"; "operations"; "resourceId" ];
  }

let shape_402 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "currentEntityTypes"; "updatedEntityTypes" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "currentEntityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
        ( "updatedEntityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
      ];
    held =
      Some
        [
          "_userId";
          "currentEntityTypes";
          "instrument";
          "resourceId";
          "updatedEntityTypes";
        ];
  }

let shape_403 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"normalized\"";
          `Stringlit "\"case-insensitive\"";
          `Stringlit "\"fuzzy\"";
        ];
  }

let shape_404 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "search" ];
    members =
      [
        ("archived", { any with kinds = Some [ Boolean ] });
        ("entityType", { any with kinds = Some [ String ] });
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "200";
          } );
        ( "offset",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("search", { any with kinds = Some [ String ] });
      ];
    held = Some [ "archived"; "entityType"; "limit"; "offset"; "search" ];
  }

let shape_405 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resources"; "total"; "offset"; "limit"; "matchKind" ];
    members =
      [
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ( "matchKind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"lexical\""; `Stringlit "\"semantic\"" ];
          } );
        ( "offset",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "resources",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ResourceDescriptor" };
          } );
        ( "total",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "limit"; "matchKind"; "offset"; "resources"; "total" ];
  }

let shape_406 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members =
      [ ("response", { any with reference = Some "MatchResourcesResponse" }) ];
    held = Some [ "response" ];
  }

let shape_407 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "CommandError" };
        {
          any with
          kinds = Some [ Object ];
          required = [ "referenceId" ];
          members =
            [ ("referenceId", { any with reference = Some "AnnotationId" }) ];
          held = Some [ "referenceId" ];
        };
      ];
  }

let shape_408 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "200";
          } );
        ("useSemanticScoring", { any with kinds = Some [ Boolean ] });
      ];
    closed = Some [ "limit"; "useSemanticScoring" ];
  }

let shape_409 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "referenceId"; "context" ];
    members =
      [
        ("context", { any with reference = Some "GatheredContext" });
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "200";
          } );
        ("referenceId", { any with reference = Some "AnnotationId" });
        ("resourceId", { any with reference = Some "ResourceId" });
        ("useSemanticScoring", { any with kinds = Some [ Boolean ] });
      ];
    held =
      Some
        [
          "context"; "limit"; "referenceId"; "resourceId"; "useSemanticScoring";
        ];
  }

let shape_410 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "referenceId"; "response" ];
    members =
      [
        ("referenceId", { any with reference = Some "AnnotationId" });
        ( "response",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ScoredResource" };
          } );
      ];
    held = Some [ "referenceId"; "response" ];
  }

let shape_411 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "$comment"; "kb"; "tools"; "leftOut" ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "leftOut",
          {
            any with
            kinds = Some [ Object ];
            values =
              Some
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (0, 1114111) ], 0, None);
                        Step
                          ( [
                              (0, 8);
                              (14, 31);
                              (33, 159);
                              (161, 5759);
                              (5761, 8191);
                              (8203, 8231);
                              (8234, 8238);
                              (8240, 8286);
                              (8288, 12287);
                              (12289, 65278);
                              (65280, 1114111);
                            ],
                            1,
                            Some 1 );
                        Step ([ (0, 1114111) ], 0, None);
                      ];
                };
            names =
              Some
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (97, 122) ], 1, Some 1);
                        Step ([ (65, 90); (97, 122) ], 0, None);
                        Step ([ (46, 46) ], 1, Some 1);
                        Step ([ (97, 122) ], 1, Some 1);
                        Step ([ (65, 90); (97, 122) ], 0, None);
                      ];
                };
          } );
        ( "tools",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required =
                    [ "name"; "title"; "description"; "calls"; "arguments" ];
                  members =
                    [
                      ( "arguments",
                        {
                          any with
                          kinds = Some [ Array ];
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ Object ];
                                variants =
                                  [
                                    {
                                      any with
                                      kinds = Some [ Object ];
                                      required = [ "from"; "member" ];
                                      members =
                                        [
                                          ( "from",
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              pattern =
                                                Some
                                                  [
                                                    Step
                                                      ([ (65, 90) ], 1, Some 1);
                                                    Step
                                                      ( [
                                                          (48, 57);
                                                          (65, 90);
                                                          (97, 122);
                                                        ],
                                                        0,
                                                        None );
                                                  ];
                                            } );
                                          ( "member",
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              pattern =
                                                Some
                                                  [
                                                    Step
                                                      ( [
                                                          (36, 36);
                                                          (64, 90);
                                                          (97, 122);
                                                        ],
                                                        1,
                                                        Some 1 );
                                                    Step
                                                      ( [
                                                          (48, 57);
                                                          (65, 90);
                                                          (97, 122);
                                                        ],
                                                        0,
                                                        None );
                                                  ];
                                            } );
                                          ( "optional",
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              pattern =
                                                Some
                                                  [
                                                    Step
                                                      ([ (0, 1114111) ], 0, None);
                                                    Step
                                                      ( [
                                                          (0, 8);
                                                          (14, 31);
                                                          (33, 159);
                                                          (161, 5759);
                                                          (5761, 8191);
                                                          (8203, 8231);
                                                          (8234, 8238);
                                                          (8240, 8286);
                                                          (8288, 12287);
                                                          (12289, 65278);
                                                          (65280, 1114111);
                                                        ],
                                                        1,
                                                        Some 1 );
                                                    Step
                                                      ([ (0, 1114111) ], 0, None);
                                                  ];
                                            } );
                                        ];
                                      closed =
                                        Some [ "from"; "member"; "optional" ];
                                    };
                                    {
                                      any with
                                      kinds = Some [ Object ];
                                      required =
                                        [ "name"; "required"; "schema" ];
                                      members =
                                        [
                                          ( "name",
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              pattern =
                                                Some
                                                  [
                                                    Step
                                                      ([ (97, 122) ], 1, Some 1);
                                                    Step
                                                      ( [ (65, 90); (97, 122) ],
                                                        0,
                                                        None );
                                                  ];
                                            } );
                                          ( "required",
                                            {
                                              any with
                                              kinds = Some [ Boolean ];
                                            } );
                                          ( "schema",
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              pattern =
                                                Some
                                                  [
                                                    Step
                                                      ([ (65, 90) ], 1, Some 1);
                                                    Step
                                                      ( [
                                                          (48, 57);
                                                          (65, 90);
                                                          (97, 122);
                                                        ],
                                                        0,
                                                        None );
                                                  ];
                                            } );
                                        ];
                                      closed =
                                        Some [ "name"; "required"; "schema" ];
                                    };
                                    {
                                      any with
                                      kinds = Some [ Object ];
                                      required =
                                        [ "name"; "required"; "listOf" ];
                                      members =
                                        [
                                          ( "listOf",
                                            {
                                              any with
                                              kinds = Some [ Object; String ];
                                              variants =
                                                [
                                                  {
                                                    any with
                                                    kinds = Some [ String ];
                                                  };
                                                  {
                                                    any with
                                                    kinds = Some [ Object ];
                                                    required =
                                                      [ "from"; "member" ];
                                                    members =
                                                      [
                                                        ( "from",
                                                          {
                                                            any with
                                                            kinds =
                                                              Some [ String ];
                                                            pattern =
                                                              Some
                                                                [
                                                                  Step
                                                                    ( [
                                                                        (65, 90);
                                                                      ],
                                                                      1,
                                                                      Some 1 );
                                                                  Step
                                                                    ( [
                                                                        (48, 57);
                                                                        (65, 90);
                                                                        (97, 122);
                                                                      ],
                                                                      0,
                                                                      None );
                                                                ];
                                                          } );
                                                        ( "member",
                                                          {
                                                            any with
                                                            kinds =
                                                              Some [ String ];
                                                            pattern =
                                                              Some
                                                                [
                                                                  Step
                                                                    ( [
                                                                        (36, 36);
                                                                        (64, 90);
                                                                        (97, 122);
                                                                      ],
                                                                      1,
                                                                      Some 1 );
                                                                  Step
                                                                    ( [
                                                                        (48, 57);
                                                                        (65, 90);
                                                                        (97, 122);
                                                                      ],
                                                                      0,
                                                                      None );
                                                                ];
                                                          } );
                                                      ];
                                                    closed =
                                                      Some [ "from"; "member" ];
                                                  };
                                                ];
                                            } );
                                          ( "name",
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              pattern =
                                                Some
                                                  [
                                                    Step
                                                      ([ (97, 122) ], 1, Some 1);
                                                    Step
                                                      ( [ (65, 90); (97, 122) ],
                                                        0,
                                                        None );
                                                  ];
                                            } );
                                          ( "required",
                                            {
                                              any with
                                              kinds = Some [ Boolean ];
                                            } );
                                        ];
                                      closed =
                                        Some [ "listOf"; "name"; "required" ];
                                    };
                                    {
                                      any with
                                      kinds = Some [ Object ];
                                      required = [ "name"; "required"; "own" ];
                                      members =
                                        [
                                          ( "name",
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              pattern =
                                                Some
                                                  [
                                                    Step
                                                      ([ (97, 122) ], 1, Some 1);
                                                    Step
                                                      ( [ (65, 90); (97, 122) ],
                                                        0,
                                                        None );
                                                  ];
                                            } );
                                          ( "required",
                                            {
                                              any with
                                              kinds = Some [ Boolean ];
                                            } );
                                        ];
                                      closed =
                                        Some [ "name"; "own"; "required" ];
                                    };
                                  ];
                              };
                        } );
                      ( "calls",
                        {
                          any with
                          kinds = Some [ Array ];
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ String ];
                                pattern =
                                  Some
                                    [
                                      Step ([ (97, 122) ], 1, Some 1);
                                      Step ([ (65, 90); (97, 122) ], 0, None);
                                      Step ([ (46, 46) ], 1, Some 1);
                                      Step ([ (97, 122) ], 1, Some 1);
                                      Step ([ (65, 90); (97, 122) ], 0, None);
                                    ];
                              };
                        } );
                      ( "description",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (0, 1114111) ], 0, None);
                                Step
                                  ( [
                                      (0, 8);
                                      (14, 31);
                                      (33, 159);
                                      (161, 5759);
                                      (5761, 8191);
                                      (8203, 8231);
                                      (8234, 8238);
                                      (8240, 8286);
                                      (8288, 12287);
                                      (12289, 65278);
                                      (65280, 1114111);
                                    ],
                                    1,
                                    Some 1 );
                                Step ([ (0, 1114111) ], 0, None);
                              ];
                        } );
                      ( "destructive",
                        {
                          any with
                          kinds = Some [ Boolean ];
                          enum = Some [ `Bool true ];
                        } );
                      ( "name",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (97, 122) ], 1, Some 1);
                                Step ([ (95, 95); (97, 122) ], 0, None);
                                Step ([ (97, 122) ], 1, Some 1);
                              ];
                        } );
                      ( "readOnly",
                        {
                          any with
                          kinds = Some [ Boolean ];
                          enum = Some [ `Bool true ];
                        } );
                      ( "result",
                        {
                          any with
                          kinds = Some [ Object ];
                          variants =
                            [
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "component" ];
                                members =
                                  [
                                    ( "component",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (65, 90) ], 1, Some 1);
                                              Step
                                                ( [
                                                    (48, 57); (65, 90); (97, 122);
                                                  ],
                                                  0,
                                                  None );
                                            ];
                                      } );
                                  ];
                                closed = Some [ "component" ];
                              };
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "members" ];
                                members =
                                  [
                                    ( "members",
                                      {
                                        any with
                                        kinds = Some [ Object ];
                                        values =
                                          Some
                                            {
                                              any with
                                              kinds = Some [ Object ];
                                              variants =
                                                [
                                                  {
                                                    any with
                                                    kinds = Some [ Object ];
                                                    required =
                                                      [
                                                        "from";
                                                        "member";
                                                        "required";
                                                      ];
                                                    members =
                                                      [
                                                        ( "from",
                                                          {
                                                            any with
                                                            kinds =
                                                              Some [ String ];
                                                            pattern =
                                                              Some
                                                                [
                                                                  Step
                                                                    ( [
                                                                        (65, 90);
                                                                      ],
                                                                      1,
                                                                      Some 1 );
                                                                  Step
                                                                    ( [
                                                                        (48, 57);
                                                                        (65, 90);
                                                                        (97, 122);
                                                                      ],
                                                                      0,
                                                                      None );
                                                                ];
                                                          } );
                                                        ( "member",
                                                          {
                                                            any with
                                                            kinds =
                                                              Some [ String ];
                                                            pattern =
                                                              Some
                                                                [
                                                                  Step
                                                                    ( [
                                                                        (36, 36);
                                                                        (64, 90);
                                                                        (97, 122);
                                                                      ],
                                                                      1,
                                                                      Some 1 );
                                                                  Step
                                                                    ( [
                                                                        (48, 57);
                                                                        (65, 90);
                                                                        (97, 122);
                                                                      ],
                                                                      0,
                                                                      None );
                                                                ];
                                                          } );
                                                        ( "required",
                                                          {
                                                            any with
                                                            kinds =
                                                              Some [ Boolean ];
                                                          } );
                                                      ];
                                                    closed =
                                                      Some
                                                        [
                                                          "from";
                                                          "member";
                                                          "required";
                                                        ];
                                                  };
                                                  {
                                                    any with
                                                    kinds = Some [ Object ];
                                                    required =
                                                      [ "required"; "schema" ];
                                                    members =
                                                      [
                                                        ( "required",
                                                          {
                                                            any with
                                                            kinds =
                                                              Some [ Boolean ];
                                                          } );
                                                        ( "schema",
                                                          {
                                                            any with
                                                            kinds =
                                                              Some [ String ];
                                                            pattern =
                                                              Some
                                                                [
                                                                  Step
                                                                    ( [
                                                                        (65, 90);
                                                                      ],
                                                                      1,
                                                                      Some 1 );
                                                                  Step
                                                                    ( [
                                                                        (48, 57);
                                                                        (65, 90);
                                                                        (97, 122);
                                                                      ],
                                                                      0,
                                                                      None );
                                                                ];
                                                          } );
                                                      ];
                                                    closed =
                                                      Some
                                                        [ "required"; "schema" ];
                                                  };
                                                  {
                                                    any with
                                                    kinds = Some [ Object ];
                                                    required =
                                                      [ "required"; "listOf" ];
                                                    members =
                                                      [
                                                        ( "listOf",
                                                          {
                                                            any with
                                                            kinds =
                                                              Some
                                                                [
                                                                  Object; String;
                                                                ];
                                                            variants =
                                                              [
                                                                {
                                                                  any with
                                                                  kinds =
                                                                    Some
                                                                      [ String ];
                                                                };
                                                                {
                                                                  any with
                                                                  kinds =
                                                                    Some
                                                                      [ Object ];
                                                                  required =
                                                                    [
                                                                      "from";
                                                                      "member";
                                                                    ];
                                                                  members =
                                                                    [
                                                                      ( "from",
                                                                        {
                                                                          any with
                                                                          kinds =
                                                                            Some
                                                                              [
                                                                                String;
                                                                              ];
                                                                          pattern =
                                                                            Some
                                                                              [
                                                                                Step
                                                                                ( 
                                                                                [
                                                                                ( 
                                                                                65,
                                                                                90
                                                                                );
                                                                                ],
                                                                                1,
                                                                                Some
                                                                                1
                                                                                );
                                                                                Step
                                                                                ( 
                                                                                [
                                                                                ( 
                                                                                48,
                                                                                57
                                                                                );
                                                                                ( 
                                                                                65,
                                                                                90
                                                                                );
                                                                                ( 
                                                                                97,
                                                                                122
                                                                                );
                                                                                ],
                                                                                0,
                                                                                None
                                                                                );
                                                                              ];
                                                                        } );
                                                                      ( "member",
                                                                        {
                                                                          any with
                                                                          kinds =
                                                                            Some
                                                                              [
                                                                                String;
                                                                              ];
                                                                          pattern =
                                                                            Some
                                                                              [
                                                                                Step
                                                                                ( 
                                                                                [
                                                                                ( 
                                                                                36,
                                                                                36
                                                                                );
                                                                                ( 
                                                                                64,
                                                                                90
                                                                                );
                                                                                ( 
                                                                                97,
                                                                                122
                                                                                );
                                                                                ],
                                                                                1,
                                                                                Some
                                                                                1
                                                                                );
                                                                                Step
                                                                                ( 
                                                                                [
                                                                                ( 
                                                                                48,
                                                                                57
                                                                                );
                                                                                ( 
                                                                                65,
                                                                                90
                                                                                );
                                                                                ( 
                                                                                97,
                                                                                122
                                                                                );
                                                                                ],
                                                                                0,
                                                                                None
                                                                                );
                                                                              ];
                                                                        } );
                                                                    ];
                                                                  closed =
                                                                    Some
                                                                      [
                                                                        "from";
                                                                        "member";
                                                                      ];
                                                                };
                                                              ];
                                                          } );
                                                        ( "required",
                                                          {
                                                            any with
                                                            kinds =
                                                              Some [ Boolean ];
                                                          } );
                                                      ];
                                                    closed =
                                                      Some
                                                        [ "listOf"; "required" ];
                                                  };
                                                  {
                                                    any with
                                                    kinds = Some [ Object ];
                                                    required =
                                                      [ "required"; "own" ];
                                                    members =
                                                      [
                                                        ( "required",
                                                          {
                                                            any with
                                                            kinds =
                                                              Some [ Boolean ];
                                                          } );
                                                      ];
                                                    closed =
                                                      Some [ "own"; "required" ];
                                                  };
                                                ];
                                            };
                                        names =
                                          Some
                                            {
                                              any with
                                              kinds = Some [ String ];
                                              pattern =
                                                Some
                                                  [
                                                    Step
                                                      ([ (97, 122) ], 1, Some 1);
                                                    Step
                                                      ( [ (65, 90); (97, 122) ],
                                                        0,
                                                        None );
                                                  ];
                                            };
                                      } );
                                  ];
                                closed = Some [ "members" ];
                              };
                            ];
                        } );
                      ( "title",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (0, 1114111) ], 0, None);
                                Step
                                  ( [
                                      (0, 8);
                                      (14, 31);
                                      (33, 159);
                                      (161, 5759);
                                      (5761, 8191);
                                      (8203, 8231);
                                      (8234, 8238);
                                      (8240, 8286);
                                      (8288, 12287);
                                      (12289, 65278);
                                      (65280, 1114111);
                                    ],
                                    1,
                                    Some 1 );
                                Step ([ (0, 1114111) ], 0, None);
                              ];
                        } );
                    ];
                  closed =
                    Some
                      [
                        "arguments";
                        "calls";
                        "description";
                        "destructive";
                        "name";
                        "readOnly";
                        "result";
                        "title";
                      ];
                };
          } );
      ];
    closed = Some [ "$comment"; "kb"; "leftOut"; "tools" ];
  }

let shape_412 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "checksum" ];
    members =
      [
        ( "checksum",
          {
            any with
            kinds = Some [ String ];
            pattern = Some [ Step ([ (48, 57); (97, 102) ], 64, Some 64) ];
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "checksum"; "resourceId" ];
  }

let shape_413 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "token"; "expiresInSeconds" ];
    members =
      [
        ( "expiresInSeconds",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ("token", { any with kinds = Some [ String ] });
      ];
    held = Some [ "expiresInSeconds"; "token" ];
  }

let shape_414 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "$comment";
        "render";
        "anchoring";
        "textSource";
        "extensionAliases";
        "mediaTypes";
      ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "anchoring",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (97, 122) ], 1, Some 1);
                        Step ([ (45, 45); (97, 122) ], 0, None);
                      ];
                };
          } );
        ( "extensionAliases",
          {
            any with
            kinds = Some [ Object ];
            values =
              Some
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (46, 46) ], 1, Some 1);
                        Step ([ (48, 57); (97, 122) ], 1, None);
                      ];
                };
          } );
        ( "mediaTypes",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required =
                    [
                      "mediaType";
                      "extension";
                      "label";
                      "render";
                      "anchoring";
                      "textSource";
                      "authorable";
                      "uploadable";
                      "generatable";
                    ];
                  members =
                    [
                      ( "anchoring",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (0, 1114111) ], 0, None);
                                Step
                                  ( [
                                      (0, 8);
                                      (14, 31);
                                      (33, 159);
                                      (161, 5759);
                                      (5761, 8191);
                                      (8203, 8231);
                                      (8234, 8238);
                                      (8240, 8286);
                                      (8288, 12287);
                                      (12289, 65278);
                                      (65280, 1114111);
                                    ],
                                    1,
                                    Some 1 );
                                Step ([ (0, 1114111) ], 0, None);
                              ];
                        } );
                      ("authorable", { any with kinds = Some [ Boolean ] });
                      ( "extension",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (46, 46) ], 1, Some 1);
                                Step ([ (48, 57); (97, 122) ], 1, None);
                              ];
                        } );
                      ("generatable", { any with kinds = Some [ Boolean ] });
                      ( "label",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (0, 1114111) ], 0, None);
                                Step
                                  ( [
                                      (0, 8);
                                      (14, 31);
                                      (33, 159);
                                      (161, 5759);
                                      (5761, 8191);
                                      (8203, 8231);
                                      (8234, 8238);
                                      (8240, 8286);
                                      (8288, 12287);
                                      (12289, 65278);
                                      (65280, 1114111);
                                    ],
                                    1,
                                    Some 1 );
                                Step ([ (0, 1114111) ], 0, None);
                              ];
                        } );
                      ( "mediaType",
                        { any with reference = Some "SupportedMediaType" } );
                      ( "render",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (0, 1114111) ], 0, None);
                                Step
                                  ( [
                                      (0, 8);
                                      (14, 31);
                                      (33, 159);
                                      (161, 5759);
                                      (5761, 8191);
                                      (8203, 8231);
                                      (8234, 8238);
                                      (8240, 8286);
                                      (8288, 12287);
                                      (12289, 65278);
                                      (65280, 1114111);
                                    ],
                                    1,
                                    Some 1 );
                                Step ([ (0, 1114111) ], 0, None);
                              ];
                        } );
                      ( "textSource",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (0, 1114111) ], 0, None);
                                Step
                                  ( [
                                      (0, 8);
                                      (14, 31);
                                      (33, 159);
                                      (161, 5759);
                                      (5761, 8191);
                                      (8203, 8231);
                                      (8234, 8238);
                                      (8240, 8286);
                                      (8288, 12287);
                                      (12289, 65278);
                                      (65280, 1114111);
                                    ],
                                    1,
                                    Some 1 );
                                Step ([ (0, 1114111) ], 0, None);
                              ];
                        } );
                      ("uploadable", { any with kinds = Some [ Boolean ] });
                    ];
                  closed =
                    Some
                      [
                        "anchoring";
                        "authorable";
                        "extension";
                        "generatable";
                        "label";
                        "mediaType";
                        "render";
                        "textSource";
                        "uploadable";
                      ];
                };
          } );
        ( "render",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (97, 122) ], 1, Some 1);
                        Step ([ (45, 45); (97, 122) ], 0, None);
                      ];
                };
          } );
        ( "textSource",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (97, 122) ], 1, Some 1);
                        Step ([ (45, 45); (97, 122) ], 0, None);
                      ];
                };
          } );
      ];
    closed =
      Some
        [
          "$comment";
          "anchoring";
          "extensionAliases";
          "mediaTypes";
          "render";
          "textSource";
        ];
  }

let shape_415 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "url"; "expiresInSeconds" ];
    members =
      [
        ( "expiresInSeconds",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ("url", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "expiresInSeconds"; "url" ];
  }

let shape_416 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type" ];
    members =
      [
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"memory\"" ];
          } );
      ];
    closed = Some [ "type" ];
  }

let shape_417 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step ([ (49, 57) ], 1, Some 1);
          Step ([ (48, 57) ], 0, None);
          Step ([ (71, 71); (77, 77) ], 1, Some 1);
        ];
  }

let shape_418 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type" ];
    members =
      [
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"memory\"" ];
          } );
      ];
    closed = Some [ "type" ];
  }

let shape_419 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "file"; "format" ];
    members =
      [
        ("file", { any with reference = Some "Binary" });
        ("format", { any with kinds = Some [ String ] });
        ("instrument", { any with kinds = Some [ String ] });
        ("name", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("priorTurnId", { any with reference = Some "TurnId" });
        ("runId", { any with reference = Some "RunId" });
      ];
    held =
      Some [ "file"; "format"; "instrument"; "name"; "priorTurnId"; "runId" ];
  }

let shape_420 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name" ];
    members =
      [
        ( "annotations",
          {
            any with
            kinds = Some [ Object ];
            values = Some { any with kinds = Some [ String ] };
          } );
        ( "labels",
          {
            any with
            kinds = Some [ Object ];
            values = Some { any with kinds = Some [ String ] };
          } );
        ( "name",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (48, 57); (97, 122) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step ([ (45, 45); (48, 57); (97, 122) ], 0, None);
                          Step ([ (48, 57); (97, 122) ], 1, Some 1);
                        ];
                      ],
                      0,
                      Some 1 );
                ];
            max_length = Some 63;
          } );
        ( "namespace",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (48, 57); (97, 122) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step ([ (45, 45); (48, 57); (97, 122) ], 0, None);
                          Step ([ (48, 57); (97, 122) ], 1, Some 1);
                        ];
                      ],
                      0,
                      Some 1 );
                ];
            max_length = Some 63;
          } );
      ];
    closed = Some [ "annotations"; "labels"; "name"; "namespace" ];
  }

let shape_421 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"assessing\"";
          `Stringlit "\"commenting\"";
          `Stringlit "\"highlighting\"";
          `Stringlit "\"linking\"";
          `Stringlit "\"tagging\"";
        ];
  }

let shape_422 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "uri"; "username"; "passwordEnv"; "database" ];
    members =
      [
        ("database", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "passwordEnv",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"neo4j\"" ];
          } );
        ("uri", { any with reference = Some "Neo4jUri" });
        ("username", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "database"; "passwordEnv"; "type"; "uri"; "username" ];
  }

let shape_423 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Group
            ( [
                [
                  Step ([ (98, 98) ], 1, Some 1);
                  Step ([ (111, 111) ], 1, Some 1);
                  Step ([ (108, 108) ], 1, Some 1);
                  Step ([ (116, 116) ], 1, Some 1);
                ];
                [
                  Step ([ (98, 98) ], 1, Some 1);
                  Step ([ (111, 111) ], 1, Some 1);
                  Step ([ (108, 108) ], 1, Some 1);
                  Step ([ (116, 116) ], 1, Some 1);
                  Step ([ (43, 43) ], 1, Some 1);
                  Step ([ (115, 115) ], 1, Some 1);
                ];
                [
                  Step ([ (104, 104) ], 1, Some 1);
                  Step ([ (116, 116) ], 1, Some 1);
                  Step ([ (116, 116) ], 1, Some 1);
                  Step ([ (112, 112) ], 1, Some 1);
                ];
                [
                  Step ([ (104, 104) ], 1, Some 1);
                  Step ([ (116, 116) ], 1, Some 1);
                  Step ([ (116, 116) ], 1, Some 1);
                  Step ([ (112, 112) ], 1, Some 1);
                  Step ([ (115, 115) ], 1, Some 1);
                ];
              ],
              1,
              Some 1 );
          Step ([ (58, 58) ], 1, Some 1);
          Step ([ (47, 47) ], 1, Some 1);
          Step ([ (47, 47) ], 1, Some 1);
          Step
            ( [
                (0, 8);
                (14, 31);
                (33, 159);
                (161, 5759);
                (5761, 8191);
                (8203, 8231);
                (8234, 8238);
                (8240, 8286);
                (8288, 12287);
                (12289, 65278);
                (65280, 1114111);
              ],
              1,
              None );
        ];
  }

let shape_424 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "label"; "endpoint"; "did" ];
    members =
      [
        ("did", { any with reference = Some "KbDid" });
        ("endpoint", { any with reference = Some "KbEndpoint" });
        ("label", { any with kinds = Some [ String ] });
        ("lastRead", { any with reference = Some "KbRead" });
      ];
    held = Some [ "did"; "endpoint"; "label"; "lastRead" ];
  }

let shape_425 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "mean"; "lowConfidenceWords"; "totalWords" ];
    members =
      [
        ( "lowConfidenceWords",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("mean", { any with kinds = Some [ Number ] });
        ( "totalWords",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "lowConfidenceWords"; "mean"; "totalWords" ];
  }

let shape_426 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "model"; "baseUrl" ];
    members =
      [
        ("baseUrl", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("model", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"ollama\"" ];
          } );
      ];
    closed = Some [ "baseUrl"; "model"; "type" ];
  }

let shape_427 () =
  {
    any with
    kinds = Some [ Object; Array ];
    variants =
      [
        { any with reference = Some "Agent" };
        {
          any with
          kinds = Some [ Array ];
          min_items = Some 1;
          items = Some { any with reference = Some "Agent" };
        };
      ];
  }

let shape_428 () =
  {
    any with
    kinds = Some [ Array; String ];
    variants =
      [
        { any with kinds = Some [ String ] };
        {
          any with
          kinds = Some [ Array ];
          min_items = Some 1;
          items = Some { any with kinds = Some [ String ] };
        };
      ];
  }

let shape_429 () =
  {
    any with
    kinds = Some [ Array; String ];
    variants =
      [
        { any with kinds = Some [ String ] };
        {
          any with
          kinds = Some [ Array ];
          min_items = Some 1;
          items = Some { any with kinds = Some [ String ] };
        };
      ];
  }

let shape_430 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "id"; "name"; "openedAt"; "order" ];
    members =
      [
        ("id", { any with reference = Some "ResourceId" });
        ("mediaType", { any with kinds = Some [ String ] });
        ("name", { any with kinds = Some [ String ] });
        ( "openedAt",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "order",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("storageUri", { any with kinds = Some [ String ] });
      ];
    held = Some [ "id"; "mediaType"; "name"; "openedAt"; "order"; "storageUri" ];
  }

let shape_431 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"bind:update-body\"";
          `Stringlit "\"browse:resource-requested\"";
          `Stringlit "\"browse:resources-requested\"";
          `Stringlit "\"browse:annotation-requested\"";
          `Stringlit "\"browse:annotation-history-requested\"";
          `Stringlit "\"browse:events-requested\"";
          `Stringlit "\"browse:entity-types-requested\"";
          `Stringlit "\"browse:tag-schemas-requested\"";
          `Stringlit "\"browse:engines-requested\"";
          `Stringlit "\"browse:profiles-requested\"";
          `Stringlit "\"browse:kb-requested\"";
          `Stringlit "\"browse:directory-requested\"";
          `Stringlit "\"browse:conversations-requested\"";
          `Stringlit "\"frame:add-entity-type\"";
          `Stringlit "\"frame:add-tag-schema\"";
          `Stringlit "\"gather:requested\"";
          `Stringlit "\"gather:resource-requested\"";
          `Stringlit "\"gather:summary-requested\"";
          `Stringlit "\"gather:referenced-by-requested\"";
          `Stringlit "\"gather:limits-requested\"";
          `Stringlit "\"job:create\"";
          `Stringlit "\"job:ask\"";
          `Stringlit "\"job:status-requested\"";
          `Stringlit "\"job:list-requested\"";
          `Stringlit "\"job:take\"";
          `Stringlit "\"job:claim\"";
          `Stringlit "\"job:settle\"";
          `Stringlit "\"job:cancel-requested\"";
          `Stringlit "\"job:register-workers\"";
          `Stringlit "\"job:workers-requested\"";
          `Stringlit "\"job:append\"";
          `Stringlit "\"conversation:start-run\"";
          `Stringlit "\"conversation:call-tools\"";
          `Stringlit "\"conversation:return-tool\"";
          `Stringlit "\"conversation:end-run\"";
          `Stringlit "\"mark:create-request\"";
          `Stringlit "\"mark:commit\"";
          `Stringlit "\"mark:delete\"";
          `Stringlit "\"mark:archive\"";
          `Stringlit "\"mark:unarchive\"";
          `Stringlit "\"mark:update-entity-types\"";
          `Stringlit "\"mark:name-conversation\"";
          `Stringlit "\"match:search-requested\"";
          `Stringlit "\"match:resources-requested\"";
          `Stringlit "\"match:limits-requested\"";
          `Stringlit "\"weave:rebuild\"";
          `Stringlit "\"yield:create\"";
          `Stringlit "\"yield:clone-persist\"";
          `Stringlit "\"yield:update\"";
          `Stringlit "\"yield:clone-create\"";
          `Stringlit "\"yield:clone-resource-requested\"";
          `Stringlit "\"yield:clone-token-requested\"";
          `Stringlit "\"yield:add-turn\"";
        ];
  }

let shape_432 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"given\""; `Stringlit "\"read\""; `Stringlit "\"stated\"";
        ];
  }

let shape_433 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"stdout\""; `Stringlit "\"stderr\"" ];
  }

let shape_434 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "PageAnchoredTextExtracted" };
        { any with reference = Some "PageAnchoredTextDeclined" };
      ];
  }

let shape_435 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "declined" ];
    members =
      [ ("declined", { any with reference = Some "ExtractionDeclinedReason" }) ];
    closed = Some [ "declined" ];
  }

let shape_436 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "text"; "lines"; "method" ];
    members =
      [
        ( "lines",
          {
            any with
            kinds = Some [ Array ];
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "p"; "y"; "h"; "words" ];
                  members =
                    [
                      ("h", { any with kinds = Some [ Number ] });
                      ( "p",
                        {
                          any with
                          kinds = Some [ Integer ];
                          minimum = Some "1";
                          maximum = Some "9007199254740991";
                        } );
                      ( "words",
                        {
                          any with
                          kinds = Some [ Array ];
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ Array ];
                                min_items = Some 4;
                                max_items = Some 4;
                                items =
                                  Some { any with kinds = Some [ Number ] };
                              };
                        } );
                      ("y", { any with kinds = Some [ Number ] });
                    ];
                  closed = Some [ "h"; "p"; "words"; "y" ];
                };
          } );
        ("method", { any with reference = Some "ExtractionMethod" });
        ("ocrConfidence", { any with reference = Some "OcrConfidence" });
        ("pdfClass", { any with reference = Some "PdfClass" });
        ("text", { any with kinds = Some [ String ] });
        ( "unreadPages",
          {
            any with
            kinds = Some [ Array ];
            items =
              Some
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "1";
                  maximum = Some "9007199254740991";
                };
          } );
      ];
    closed =
      Some
        [
          "lines"; "method"; "ocrConfidence"; "pdfClass"; "text"; "unreadPages";
        ];
  }

let shape_437 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "what"; "schema" ];
    members =
      [
        ( "name",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (97, 122) ], 1, Some 1);
                  Step ([ (65, 90); (97, 122) ], 0, None);
                ];
          } );
        ( "what",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
      ];
    closed = Some [ "name"; "schema"; "what" ];
  }

let shape_438 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"A\"";
          `Stringlit "\"B\"";
          `Stringlit "\"C\"";
          `Stringlit "\"D\"";
          `Stringlit "\"E\"";
          `Stringlit "\"F\"";
          `Stringlit "\"G\"";
        ];
  }

let shape_439 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "page"; "x"; "y"; "width"; "height" ];
    members =
      [
        ("height", { any with kinds = Some [ Number ] });
        ( "page",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ("width", { any with kinds = Some [ Number ] });
        ("x", { any with kinds = Some [ Number ] });
        ("y", { any with kinds = Some [ Number ] });
      ];
    closed = Some [ "height"; "page"; "width"; "x"; "y" ];
  }

let shape_440 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "start"; "end"; "page"; "x"; "y"; "width"; "height" ];
    members =
      [
        ( "end",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("height", { any with kinds = Some [ Number ] });
        ( "page",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ( "start",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("width", { any with kinds = Some [ Number ] });
        ("x", { any with kinds = Some [ Number ] });
        ("y", { any with kinds = Some [ Number ] });
      ];
    held = Some [ "end"; "height"; "page"; "start"; "width"; "x"; "y" ];
  }

let shape_441 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "selector"; "motivation" ];
    members =
      [
        ("motivation", { any with reference = Some "Motivation" });
        ("selector", { any with reference = Some "AnnotationSelector" });
      ];
    closed = Some [ "motivation"; "selector" ];
  }

let shape_442 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "state"; "verifier"; "redirectUri"; "target"; "issuer" ];
    members =
      [
        ("expectedDid", { any with reference = Some "KbDid" });
        ("expectedName", { any with kinds = Some [ String ] });
        ( "issuer",
          {
            any with
            kinds = Some [ Object ];
            required = [ "issuer"; "authorization"; "token" ];
            members =
              [
                ("authorization", { any with kinds = Some [ String ] });
                ("device", { any with kinds = Some [ String ] });
                ("issuer", { any with kinds = Some [ String ] });
                ("revocation", { any with kinds = Some [ String ] });
                ("token", { any with kinds = Some [ String ] });
              ];
            held =
              Some
                [ "authorization"; "device"; "issuer"; "revocation"; "token" ];
          } );
        ("kbId", { any with kinds = Some [ String ] });
        ("redirectUri", { any with kinds = Some [ String ] });
        ("state", { any with kinds = Some [ String ] });
        ("target", { any with reference = Some "HttpEndpoint" });
        ("verifier", { any with kinds = Some [ String ] });
      ];
    held =
      Some
        [
          "expectedDid";
          "expectedName";
          "issuer";
          "kbId";
          "redirectUri";
          "state";
          "target";
          "verifier";
        ];
  }

let shape_443 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "detail" ];
    members = [ ("detail", { any with kinds = Some [ String; Null ] }) ];
    closed = Some [ "detail" ];
  }

let shape_444 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step ([ (112, 112) ], 1, Some 1);
          Step ([ (45, 45) ], 1, Some 1);
          Step ([ (0, 9); (11, 12); (14, 8231); (8234, 1114111) ], 1, None);
          Step ([ (45, 45) ], 1, Some 1);
          Step ([ (48, 57) ], 1, None);
        ];
  }

let shape_445 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step ([ (100, 100) ], 1, Some 1);
          Step ([ (105, 105) ], 1, Some 1);
          Step ([ (100, 100) ], 1, Some 1);
          Step ([ (58, 58) ], 1, Some 1);
          Step ([ (119, 119) ], 1, Some 1);
          Step ([ (101, 101) ], 1, Some 1);
          Step ([ (98, 98) ], 1, Some 1);
          Group
            ( [
                [
                  Step ([ (58, 58) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step ([ (46, 46) ], 0, Some 2);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (65, 90);
                                        (95, 95);
                                        (97, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (37, 37) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [ (48, 49); (56, 57); (65, 70) ],
                                              1,
                                              Some 1 );
                                          Step
                                            ([ (48, 57); (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (50, 50) ], 1, Some 1);
                                          Step
                                            ( [ (48, 57); (65, 67); (70, 70) ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (51, 51) ], 1, Some 1);
                                          Step ([ (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (52, 52) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (53, 53) ], 1, Some 1);
                                          Step ([ (66, 69) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (54, 54) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (55, 55) ], 1, Some 1);
                                          Step
                                            ([ (66, 68); (70, 70) ], 1, Some 1);
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [ Step ([ (46, 46) ], 3, Some 3) ];
                      ],
                      1,
                      Some 1 );
                  Step
                    ( [ (45, 46); (48, 57); (65, 90); (95, 95); (97, 122) ],
                      0,
                      None );
                  Group
                    ( [
                        [
                          Step ([ (37, 37) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ([ (48, 49); (56, 57); (65, 70) ], 1, Some 1);
                                  Step ([ (48, 57); (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (50, 50) ], 1, Some 1);
                                  Step
                                    ([ (48, 57); (65, 67); (70, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (51, 51) ], 1, Some 1);
                                  Step ([ (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (52, 52) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (53, 53) ], 1, Some 1);
                                  Step ([ (66, 69) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (54, 54) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (55, 55) ], 1, Some 1);
                                  Step ([ (66, 68); (70, 70) ], 1, Some 1);
                                ];
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [
                                (45, 46); (48, 57); (65, 90); (95, 95); (97, 122);
                              ],
                              0,
                              None );
                        ];
                      ],
                      0,
                      None );
                ];
              ],
              1,
              None );
          Step ([ (58, 58) ], 1, Some 1);
          Group
            ( [
                [
                  Step ([ (117, 117) ], 1, Some 1);
                  Step ([ (115, 115) ], 1, Some 1);
                  Step ([ (101, 101) ], 1, Some 1);
                  Step ([ (114, 114) ], 1, Some 1);
                  Step ([ (115, 115) ], 1, Some 1);
                ];
                [
                  Step ([ (97, 97) ], 1, Some 1);
                  Step ([ (103, 103) ], 1, Some 1);
                  Step ([ (101, 101) ], 1, Some 1);
                  Step ([ (110, 110) ], 1, Some 1);
                  Step ([ (116, 116) ], 1, Some 1);
                  Step ([ (115, 115) ], 1, Some 1);
                ];
              ],
              1,
              Some 1 );
          Step ([ (58, 58) ], 1, Some 1);
          Group
            ( [
                [
                  Step
                    ( [
                        (33, 33);
                        (39, 42);
                        (45, 46);
                        (48, 57);
                        (65, 90);
                        (95, 95);
                        (97, 122);
                        (126, 126);
                      ],
                      1,
                      Some 1 );
                ];
                [
                  Step ([ (37, 37) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step ([ (48, 49); (56, 57); (65, 70) ], 1, Some 1);
                          Step ([ (48, 57); (65, 70) ], 1, Some 1);
                        ];
                        [
                          Step ([ (50, 50) ], 1, Some 1);
                          Step
                            ( [ (48, 48); (50, 54); (66, 67); (70, 70) ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step ([ (51, 51) ], 1, Some 1);
                          Step ([ (65, 70) ], 1, Some 1);
                        ];
                        [
                          Step ([ (52, 52) ], 1, Some 1);
                          Step ([ (48, 48) ], 1, Some 1);
                        ];
                        [
                          Step ([ (53, 53) ], 1, Some 1);
                          Step ([ (66, 69) ], 1, Some 1);
                        ];
                        [
                          Step ([ (54, 54) ], 1, Some 1);
                          Step ([ (48, 48) ], 1, Some 1);
                        ];
                        [
                          Step ([ (55, 55) ], 1, Some 1);
                          Step ([ (66, 68); (70, 70) ], 1, Some 1);
                        ];
                      ],
                      1,
                      Some 1 );
                ];
              ],
              1,
              Some 1 );
          Step
            ( [
                (33, 33);
                (39, 42);
                (45, 46);
                (48, 57);
                (65, 90);
                (95, 95);
                (97, 122);
                (126, 126);
              ],
              0,
              None );
          Group
            ( [
                [
                  Step ([ (37, 37) ], 1, Some 1);
                  Group
                    ( [
                        [
                          Step ([ (48, 49); (56, 57); (65, 70) ], 1, Some 1);
                          Step ([ (48, 57); (65, 70) ], 1, Some 1);
                        ];
                        [
                          Step ([ (50, 50) ], 1, Some 1);
                          Step
                            ( [ (48, 48); (50, 54); (66, 67); (70, 70) ],
                              1,
                              Some 1 );
                        ];
                        [
                          Step ([ (51, 51) ], 1, Some 1);
                          Step ([ (65, 70) ], 1, Some 1);
                        ];
                        [
                          Step ([ (52, 52) ], 1, Some 1);
                          Step ([ (48, 48) ], 1, Some 1);
                        ];
                        [
                          Step ([ (53, 53) ], 1, Some 1);
                          Step ([ (66, 69) ], 1, Some 1);
                        ];
                        [
                          Step ([ (54, 54) ], 1, Some 1);
                          Step ([ (48, 48) ], 1, Some 1);
                        ];
                        [
                          Step ([ (55, 55) ], 1, Some 1);
                          Step ([ (66, 68); (70, 70) ], 1, Some 1);
                        ];
                      ],
                      1,
                      Some 1 );
                  Step
                    ( [
                        (33, 33);
                        (39, 42);
                        (45, 46);
                        (48, 57);
                        (65, 90);
                        (95, 95);
                        (97, 122);
                        (126, 126);
                      ],
                      0,
                      None );
                ];
              ],
              0,
              None );
        ];
  }

let shape_446 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("name", { any with kinds = Some [ String ] });
      ];
    held = Some [ "_userId"; "name" ];
  }

let shape_447 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name" ];
    members = [ ("name", { any with kinds = Some [ String ] }) ];
    held = Some [ "name" ];
  }

let shape_448 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "$comment"; "rolesClaim"; "roles"; "kindClaim"; "agentKind" ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ("agentKind", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("kindClaim", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "roles",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "role"; "docs" ];
                  members =
                    [
                      ( "docs",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                      ( "role",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (97, 122) ], 1, None);
                                Group
                                  ( [
                                      [
                                        Step ([ (45, 45) ], 1, Some 1);
                                        Step ([ (97, 122) ], 1, None);
                                      ];
                                    ],
                                    0,
                                    None );
                              ];
                        } );
                    ];
                  closed = Some [ "docs"; "role" ];
                };
          } );
        ("rolesClaim", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed =
      Some [ "$comment"; "agentKind"; "kindClaim"; "roles"; "rolesClaim" ];
  }

let shape_449 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "since" ];
    members =
      [
        ("name", { any with kinds = Some [ String ] });
        ("since", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "name"; "since" ];
  }

let shape_450 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "profiles" ];
    members =
      [
        ( "profiles",
          {
            any with
            kinds = Some [ Object ];
            values = Some { any with reference = Some "Profile" };
          } );
      ];
    closed = Some [ "profiles" ];
  }

let shape_451 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "requestId"; "kind"; "text" ];
    members =
      [
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"log\"";
                  `Stringlit "\"note\"";
                  `Stringlit "\"ok\"";
                  `Stringlit "\"warn\"";
                  `Stringlit "\"fail\"";
                  `Stringlit "\"banner\"";
                  `Stringlit "\"section\"";
                  `Stringlit "\"stamp\"";
                  `Stringlit "\"command\"";
                  `Stringlit "\"output\"";
                ];
          } );
        ("requestId", { any with reference = Some "RequestId" });
        ("text", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "kind"; "requestId"; "text" ];
  }

let shape_452 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "project"; "git"; "site" ];
    members =
      [
        ( "git",
          {
            any with
            kinds = Some [ Object ];
            required = [ "sync" ];
            members = [ ("sync", { any with kinds = Some [ Boolean ] }) ];
            closed = Some [ "sync" ];
          } );
        ( "project",
          {
            any with
            kinds = Some [ Object ];
            required = [ "name" ];
            members =
              [
                ( "name",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
                ( "version",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
              ];
            closed = Some [ "name"; "version" ];
          } );
        ( "site",
          {
            any with
            kinds = Some [ Object ];
            required = [ "domain"; "siteName" ];
            members =
              [
                ( "domain",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Group
                            ( [
                                [
                                  Step ([ (46, 46) ], 0, Some 2);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (65, 90);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (37, 37) ], 1, Some 1);
                                          Group
                                            ( [
                                                [
                                                  Step
                                                    ( [
                                                        (48, 49);
                                                        (56, 57);
                                                        (65, 70);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                  Step
                                                    ( [ (48, 57); (65, 70) ],
                                                      1,
                                                      Some 1 );
                                                ];
                                                [
                                                  Step ([ (50, 50) ], 1, Some 1);
                                                  Step
                                                    ( [
                                                        (48, 57);
                                                        (65, 67);
                                                        (70, 70);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                ];
                                                [
                                                  Step ([ (51, 51) ], 1, Some 1);
                                                  Step ([ (65, 70) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (52, 52) ], 1, Some 1);
                                                  Step ([ (48, 48) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (53, 53) ], 1, Some 1);
                                                  Step ([ (66, 69) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (54, 54) ], 1, Some 1);
                                                  Step ([ (48, 48) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (55, 55) ], 1, Some 1);
                                                  Step
                                                    ( [ (66, 68); (70, 70) ],
                                                      1,
                                                      Some 1 );
                                                ];
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [ Step ([ (46, 46) ], 3, Some 3) ];
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [
                                (45, 46); (48, 57); (65, 90); (95, 95); (97, 122);
                              ],
                              0,
                              None );
                          Group
                            ( [
                                [
                                  Step ([ (37, 37) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [ (48, 49); (56, 57); (65, 70) ],
                                              1,
                                              Some 1 );
                                          Step
                                            ([ (48, 57); (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (50, 50) ], 1, Some 1);
                                          Step
                                            ( [ (48, 57); (65, 67); (70, 70) ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (51, 51) ], 1, Some 1);
                                          Step ([ (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (52, 52) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (53, 53) ], 1, Some 1);
                                          Step ([ (66, 69) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (54, 54) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (55, 55) ], 1, Some 1);
                                          Step
                                            ([ (66, 68); (70, 70) ], 1, Some 1);
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [
                                        (45, 46);
                                        (48, 57);
                                        (65, 90);
                                        (95, 95);
                                        (97, 122);
                                      ],
                                      0,
                                      None );
                                ];
                              ],
                              0,
                              None );
                          Group
                            ( [
                                [
                                  Step ([ (58, 58) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step ([ (46, 46) ], 0, Some 2);
                                          Group
                                            ( [
                                                [
                                                  Step
                                                    ( [
                                                        (45, 45);
                                                        (48, 57);
                                                        (65, 90);
                                                        (95, 95);
                                                        (97, 122);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                ];
                                                [
                                                  Step ([ (37, 37) ], 1, Some 1);
                                                  Group
                                                    ( [
                                                        [
                                                          Step
                                                            ( [
                                                                (48, 49);
                                                                (56, 57);
                                                                (65, 70);
                                                              ],
                                                              1,
                                                              Some 1 );
                                                          Step
                                                            ( [
                                                                (48, 57);
                                                                (65, 70);
                                                              ],
                                                              1,
                                                              Some 1 );
                                                        ];
                                                        [
                                                          Step
                                                            ( [ (50, 50) ],
                                                              1,
                                                              Some 1 );
                                                          Step
                                                            ( [
                                                                (48, 57);
                                                                (65, 67);
                                                                (70, 70);
                                                              ],
                                                              1,
                                                              Some 1 );
                                                        ];
                                                        [
                                                          Step
                                                            ( [ (51, 51) ],
                                                              1,
                                                              Some 1 );
                                                          Step
                                                            ( [ (65, 70) ],
                                                              1,
                                                              Some 1 );
                                                        ];
                                                        [
                                                          Step
                                                            ( [ (52, 52) ],
                                                              1,
                                                              Some 1 );
                                                          Step
                                                            ( [ (48, 48) ],
                                                              1,
                                                              Some 1 );
                                                        ];
                                                        [
                                                          Step
                                                            ( [ (53, 53) ],
                                                              1,
                                                              Some 1 );
                                                          Step
                                                            ( [ (66, 69) ],
                                                              1,
                                                              Some 1 );
                                                        ];
                                                        [
                                                          Step
                                                            ( [ (54, 54) ],
                                                              1,
                                                              Some 1 );
                                                          Step
                                                            ( [ (48, 48) ],
                                                              1,
                                                              Some 1 );
                                                        ];
                                                        [
                                                          Step
                                                            ( [ (55, 55) ],
                                                              1,
                                                              Some 1 );
                                                          Step
                                                            ( [
                                                                (66, 68);
                                                                (70, 70);
                                                              ],
                                                              1,
                                                              Some 1 );
                                                        ];
                                                      ],
                                                      1,
                                                      Some 1 );
                                                ];
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                        [ Step ([ (46, 46) ], 3, Some 3) ];
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [
                                        (45, 46);
                                        (48, 57);
                                        (65, 90);
                                        (95, 95);
                                        (97, 122);
                                      ],
                                      0,
                                      None );
                                  Group
                                    ( [
                                        [
                                          Step ([ (37, 37) ], 1, Some 1);
                                          Group
                                            ( [
                                                [
                                                  Step
                                                    ( [
                                                        (48, 49);
                                                        (56, 57);
                                                        (65, 70);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                  Step
                                                    ( [ (48, 57); (65, 70) ],
                                                      1,
                                                      Some 1 );
                                                ];
                                                [
                                                  Step ([ (50, 50) ], 1, Some 1);
                                                  Step
                                                    ( [
                                                        (48, 57);
                                                        (65, 67);
                                                        (70, 70);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                ];
                                                [
                                                  Step ([ (51, 51) ], 1, Some 1);
                                                  Step ([ (65, 70) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (52, 52) ], 1, Some 1);
                                                  Step ([ (48, 48) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (53, 53) ], 1, Some 1);
                                                  Step ([ (66, 69) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (54, 54) ], 1, Some 1);
                                                  Step ([ (48, 48) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (55, 55) ], 1, Some 1);
                                                  Step
                                                    ( [ (66, 68); (70, 70) ],
                                                      1,
                                                      Some 1 );
                                                ];
                                              ],
                                              1,
                                              Some 1 );
                                          Step
                                            ( [
                                                (45, 46);
                                                (48, 57);
                                                (65, 90);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              0,
                                              None );
                                        ];
                                      ],
                                      0,
                                      None );
                                ];
                              ],
                              0,
                              None );
                        ];
                  } );
                ( "siteName",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
              ];
            closed = Some [ "domain"; "siteName" ];
          } );
      ];
    closed = Some [ "git"; "project"; "site" ];
  }

let shape_453 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [ "resource"; "authorization_servers"; "bearer_methods_supported" ];
    members =
      [
        ( "authorization_servers",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ( "bearer_methods_supported",
          {
            any with
            kinds = Some [ Array ];
            items =
              Some
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"header\"" ];
                };
          } );
        ("resource", { any with kinds = Some [ String ] });
        ("resource_name", { any with kinds = Some [ String ] });
      ];
    closed =
      Some
        [
          "authorization_servers";
          "bearer_methods_supported";
          "resource";
          "resource_name";
        ];
  }

let shape_454 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ("apiKey", { any with reference = Some "SecretRef" });
        ("baseURL", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "apiKey"; "baseURL" ];
  }

let shape_455 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "host"; "port"; "tokenEnv" ];
    members =
      [
        ("host", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "port",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "65535";
          } );
        ("tokenEnv", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"qdrant\"" ];
          } );
      ];
    closed = Some [ "host"; "port"; "tokenEnv"; "type" ];
  }

let shape_456 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "exact" ];
    members =
      [
        ("exact", { any with kinds = Some [ String ] });
        ("prefix", { any with kinds = Some [ String ] });
        ("suffix", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "exact"; "prefix"; "suffix" ];
  }

let shape_457 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          required = [ "start"; "end"; "exact"; "anchorMethod" ];
          members =
            [
              ( "anchorMethod",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"unique-match\"" ];
                } );
              ( "end",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "0";
                  maximum = Some "9007199254740991";
                } );
              ("exact", { any with kinds = Some [ String ] });
              ("prefix", { any with kinds = Some [ String ] });
              ( "start",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "0";
                  maximum = Some "9007199254740991";
                } );
              ("suffix", { any with kinds = Some [ String ] });
            ];
          closed =
            Some [ "anchorMethod"; "end"; "exact"; "prefix"; "start"; "suffix" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "start"; "end"; "exact"; "anchorMethod" ];
          members =
            [
              ( "anchorMethod",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"context-recovered\"" ];
                } );
              ( "end",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "0";
                  maximum = Some "9007199254740991";
                } );
              ("exact", { any with kinds = Some [ String ] });
              ("prefix", { any with kinds = Some [ String ] });
              ( "start",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "0";
                  maximum = Some "9007199254740991";
                } );
              ("suffix", { any with kinds = Some [ String ] });
            ];
          closed =
            Some [ "anchorMethod"; "end"; "exact"; "prefix"; "start"; "suffix" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "start"; "end"; "exact"; "anchorMethod" ];
          members =
            [
              ( "anchorMethod",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"first-of-many\"" ];
                } );
              ( "end",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "0";
                  maximum = Some "9007199254740991";
                } );
              ("exact", { any with kinds = Some [ String ] });
              ("prefix", { any with kinds = Some [ String ] });
              ( "start",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "0";
                  maximum = Some "9007199254740991";
                } );
              ("suffix", { any with kinds = Some [ String ] });
            ];
          closed =
            Some [ "anchorMethod"; "end"; "exact"; "prefix"; "start"; "suffix" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "start"; "end"; "exact"; "anchorMethod"; "matchQuality" ];
          members =
            [
              ( "anchorMethod",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"fuzzy-match\"" ];
                } );
              ( "end",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "0";
                  maximum = Some "9007199254740991";
                } );
              ("exact", { any with kinds = Some [ String ] });
              ("matchQuality", { any with reference = Some "MatchQuality" });
              ("prefix", { any with kinds = Some [ String ] });
              ( "start",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "0";
                  maximum = Some "9007199254740991";
                } );
              ("suffix", { any with kinds = Some [ String ] });
            ];
          closed =
            Some
              [
                "anchorMethod";
                "end";
                "exact";
                "matchQuality";
                "prefix";
                "start";
                "suffix";
              ];
        };
      ];
    discriminator =
      Some
        ( "anchorMethod",
          [
            ("unique-match", 0);
            ("context-recovered", 1);
            ("first-of-many", 2);
            ("fuzzy-match", 3);
          ] );
  }

let shape_458 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "100";
          } );
        ("motivation", { any with reference = Some "Motivation" });
        ( "offset",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    closed = Some [ "limit"; "motivation"; "offset" ];
  }

let shape_459 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "payload" ];
    members =
      [
        ("payload", { any with reference = Some "JobReleasedPayload" });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"job:released\"" ];
          } );
      ];
    closed = Some [ "payload"; "type" ];
  }

let shape_460 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "attempt"; "outcome" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("attempt", { any with reference = Some "JobAttempt" });
        ( "completedUnits",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("jobId", { any with reference = Some "JobId" });
        ( "outcome",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"released\"" ];
          } );
        ( "unitCursors",
          {
            any with
            kinds = Some [ Object ];
            values = Some { any with reference = Some "UnitCursor" };
          } );
      ];
    closed =
      Some
        [
          "_userId";
          "attempt";
          "completedUnits";
          "instrument";
          "jobId";
          "outcome";
          "unitCursors";
        ];
  }

let shape_461 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step ([ (101, 101) ], 1, Some 1);
          Step ([ (45, 45) ], 1, Some 1);
          Step ([ (0, 57); (59, 1114111) ], 1, None);
          Step ([ (58, 58) ], 1, Some 1);
          Step ([ (0, 57); (59, 1114111) ], 1, None);
          Step ([ (58, 58) ], 1, Some 1);
          Step ([ (0, 9); (11, 12); (14, 8231); (8234, 1114111) ], 1, None);
        ];
  }

let shape_462 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "mediaType"; "checksum" ];
    members =
      [
        ("@id", { any with kinds = Some [ String ] });
        ("@type", { any with reference = Some "OneOrMoreStrings" });
        ( "byteSize",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("checksum", { any with kinds = Some [ String ] });
        ("conformsTo", { any with reference = Some "OneOrMoreUris" });
        ("contentChecksum", { any with kinds = Some [ String ] });
        ("created", { any with kinds = Some [ String ] });
        ("duration", { any with kinds = Some [ Number ]; minimum = Some "0" });
        ("encoding", { any with kinds = Some [ String ] });
        ("filename", { any with kinds = Some [ String ] });
        ("generator", { any with reference = Some "Agent" });
        ( "height",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("language", { any with kinds = Some [ String ] });
        ("mediaType", { any with kinds = Some [ String ] });
        ("modified", { any with kinds = Some [ String ] });
        ( "rel",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"display\"";
                  `Stringlit "\"source\"";
                  `Stringlit "\"thumbnail\"";
                  `Stringlit "\"preview\"";
                  `Stringlit "\"optimized\"";
                  `Stringlit "\"anchored-text\"";
                  `Stringlit "\"other\"";
                ];
          } );
        ("storageUri", { any with kinds = Some [ String ] });
        ( "tags",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ( "width",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
  }

let shape_463 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "representation" ];
    members =
      [
        ("jobId", { any with reference = Some "JobId" });
        ("representation", { any with reference = Some "Representation" });
      ];
    held = Some [ "jobId"; "representation" ];
  }

let shape_464 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "format"; "rel"; "storageUri" ];
    members =
      [
        ("format", { any with kinds = Some [ String ] });
        ("instrument", { any with kinds = Some [ String ] });
        ("language", { any with kinds = Some [ String ] });
        ("rel", { any with reference = Some "AddedRepresentationRole" });
        ("storageUri", { any with kinds = Some [ String ] });
      ];
    held = Some [ "format"; "instrument"; "language"; "rel"; "storageUri" ];
  }

let shape_465 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "ErrorResponse" };
        {
          any with
          kinds = Some [ Object ];
          required = [ "code" ];
          members =
            [
              ( "code",
                {
                  any with
                  kinds = Some [ String ];
                  enum =
                    Some
                      [
                        `Stringlit "\"not-yet\""; `Stringlit "\"no-such-type\"";
                      ];
                } );
            ];
          held = Some [ "code" ];
        };
      ];
  }

let shape_466 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "ErrorResponse" };
        {
          any with
          kinds = Some [ Object ];
          required = [ "code" ];
          members =
            [
              ( "code",
                {
                  any with
                  kinds = Some [ String ];
                  enum =
                    Some
                      [
                        `Stringlit "\"resource\"";
                        `Stringlit "\"representation\"";
                      ];
                } );
            ];
          held = Some [ "code" ];
        };
      ];
  }

let shape_467 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "checksum" ];
    members = [ ("checksum", { any with kinds = Some [ String ] }) ];
    held = Some [ "checksum" ];
  }

let shape_468 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "RepresentationFields" };
        {
          any with
          kinds = Some [ Object ];
          required = [ "file" ];
          members = [ ("file", { any with reference = Some "Binary" }) ];
          held = Some [ "file" ];
        };
      ];
  }

let shape_469 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"bus.timeout\"";
          `Stringlit "\"bus.rejected\"";
          `Stringlit "\"bus.closed\"";
          `Stringlit "\"bus.not-found\"";
          `Stringlit "\"bus.unsubscribed\"";
          `Stringlit "\"bus.peer-unavailable\"";
          `Stringlit "\"bus.not-registered\"";
          `Stringlit "\"bus.none-pending\"";
          `Stringlit "\"unauthorized\"";
          `Stringlit "\"forbidden\"";
          `Stringlit "\"not-found\"";
          `Stringlit "\"conflict\"";
          `Stringlit "\"bad-request\"";
          `Stringlit "\"unprocessable\"";
          `Stringlit "\"rate-limited\"";
          `Stringlit "\"unavailable\"";
          `Stringlit "\"error\"";
        ];
  }

let shape_470 () =
  {
    any with
    kinds = Some [ String; Integer ];
    minimum = Some "-9007199254740991";
    maximum = Some "9007199254740991";
  }

let shape_471 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "annotations"; "version"; "updatedAt" ];
    members =
      [
        ( "annotations",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "Annotation" };
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
        ("updatedAt", { any with kinds = Some [ String ] });
        ( "version",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    closed = Some [ "annotations"; "resourceId"; "updatedAt"; "version" ];
  }

let shape_472 () =
  {
    any with
    kinds = Some [ Object ];
    members = [ ("reason", { any with kinds = Some [ String ] }) ];
    held = Some [ "reason" ];
  }

let shape_473 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "contentChecksum" ];
    members =
      [
        ("contentChecksum", { any with kinds = Some [ String ] });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    closed = Some [ "contentChecksum"; "resourceId" ];
  }

let shape_474 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "name";
        "format";
        "contentChecksum";
        "parentResourceId";
        "generator";
        "creator";
        "wasAttributedTo";
      ];
    members =
      [
        ( "contentByteSize",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("contentChecksum", { any with kinds = Some [ String ] });
        ("creator", { any with reference = Some "Agent" });
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("format", { any with reference = Some "ContentFormat" });
        ("generator", { any with reference = Some "Agent" });
        ("language", { any with kinds = Some [ String ] });
        ("name", { any with kinds = Some [ String ] });
        ("parentResourceId", { any with reference = Some "ResourceId" });
        ("storageUri", { any with kinds = Some [ String ] });
        ("wasAttributedTo", { any with reference = Some "OneOrMoreAgents" });
      ];
    held =
      Some
        [
          "contentByteSize";
          "contentChecksum";
          "creator";
          "entityTypes";
          "format";
          "generator";
          "language";
          "name";
          "parentResourceId";
          "storageUri";
          "wasAttributedTo";
        ];
  }

let shape_475 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "name";
        "format";
        "contentChecksum";
        "generator";
        "creator";
        "wasAttributedTo";
      ];
    members =
      [
        ( "contentByteSize",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("contentChecksum", { any with kinds = Some [ String ] });
        ("creator", { any with reference = Some "Agent" });
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("format", { any with reference = Some "ContentFormat" });
        ( "generatedFrom",
          {
            any with
            kinds = Some [ Object ];
            required = [ "resourceId" ];
            members =
              [
                ("annotationId", { any with reference = Some "AnnotationId" });
                ("resourceId", { any with reference = Some "ResourceId" });
              ];
            held = Some [ "annotationId"; "resourceId" ];
          } );
        ("generationPrompt", { any with kinds = Some [ String ] });
        ("generator", { any with reference = Some "Agent" });
        ("isDraft", { any with kinds = Some [ Boolean ] });
        ("jobId", { any with reference = Some "JobId" });
        ("language", { any with kinds = Some [ String ] });
        ("madeAs", { any with reference = Some "MadeAs" });
        ("name", { any with kinds = Some [ String ] });
        ("originatedFrom", { any with reference = Some "ResourceOrigin" });
        ("storageUri", { any with kinds = Some [ String ] });
        ("wasAttributedTo", { any with reference = Some "OneOrMoreAgents" });
      ];
    held =
      Some
        [
          "contentByteSize";
          "contentChecksum";
          "creator";
          "entityTypes";
          "format";
          "generatedFrom";
          "generationPrompt";
          "generator";
          "isDraft";
          "jobId";
          "language";
          "madeAs";
          "name";
          "originatedFrom";
          "storageUri";
          "wasAttributedTo";
        ];
  }

let shape_476 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "@context"; "@id"; "name"; "representations" ];
    members =
      [
        ( "@context",
          {
            any with
            kinds = Some [ Object; Array; String ];
            variants =
              [
                { any with kinds = Some [ String ] };
                { any with kinds = Some [ Object ] };
                {
                  any with
                  kinds = Some [ Array ];
                  items =
                    Some
                      {
                        any with
                        kinds = Some [ Object; String ];
                        variants =
                          [
                            { any with kinds = Some [ String ] };
                            { any with kinds = Some [ Object ] };
                          ];
                      };
                };
              ];
          } );
        ("@id", { any with reference = Some "ResourceId" });
        ("@type", { any with reference = Some "OneOrMoreStrings" });
        ("about", { any with reference = Some "OneOrMoreStrings" });
        ("archived", { any with kinds = Some [ Boolean ] });
        ( "availableFormats",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("conformsTo", { any with reference = Some "OneOrMoreUris" });
        ("dateCreated", { any with kinds = Some [ String ] });
        ("dateModified", { any with kinds = Some [ String ] });
        ("description", { any with kinds = Some [ String ] });
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("generator", { any with reference = Some "Agent" });
        ( "hasPart",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ( "identifier",
          {
            any with
            kinds = Some [ Object; Array; String ];
            variants =
              [
                { any with kinds = Some [ String ] };
                {
                  any with
                  kinds = Some [ Array ];
                  min_items = Some 1;
                  items = Some { any with kinds = Some [ String ] };
                };
                {
                  any with
                  kinds = Some [ Object ];
                  members =
                    [
                      ("@id", { any with kinds = Some [ String ] });
                      ("scheme", { any with kinds = Some [ String ] });
                      ("value", { any with kinds = Some [ String ] });
                    ];
                };
              ];
          } );
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("isDraft", { any with kinds = Some [ Boolean ] });
        ( "isPartOf",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("license", { any with kinds = Some [ String ] });
        ("madeAs", { any with reference = Some "MadeAs" });
        ("name", { any with kinds = Some [ String ] });
        ("originatedFrom", { any with reference = Some "ResourceOrigin" });
        ( "representations",
          {
            any with
            kinds = Some [ Object; Array ];
            variants =
              [
                { any with reference = Some "Representation" };
                {
                  any with
                  kinds = Some [ Array ];
                  items = Some { any with reference = Some "Representation" };
                };
              ];
          } );
        ( "sameAs",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("sourceAnnotationId", { any with reference = Some "AnnotationId" });
        ("sourceResourceId", { any with reference = Some "ResourceId" });
        ("version", { any with kinds = Some [ String ] });
        ("wasAttributedTo", { any with reference = Some "OneOrMoreAgents" });
        ( "wasDerivedFrom",
          {
            any with
            kinds = Some [ Array; String ];
            variants =
              [
                { any with reference = Some "ResourceId" };
                {
                  any with
                  kinds = Some [ Array ];
                  items = Some { any with reference = Some "ResourceId" };
                };
              ];
          } );
      ];
  }

let shape_477 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "message" ];
    members =
      [
        ("message", { any with kinds = Some [ String ] });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "message"; "resourceId" ];
  }

let shape_478 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step
            ([ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ], 1, Some 128);
        ];
  }

let shape_479 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "resourceName" ];
    members =
      [
        ("resourceId", { any with reference = Some "ResourceId" });
        ("resourceName", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "resourceId"; "resourceName" ];
  }

let shape_480 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "fromUri"; "toUri" ];
    members =
      [
        ("fromUri", { any with kinds = Some [ String ] });
        ("toUri", { any with kinds = Some [ String ] });
      ];
    held = Some [ "fromUri"; "toUri" ];
  }

let shape_481 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "address"; "learned" ];
    members =
      [
        ("address", { any with kinds = Some [ String ] });
        ("learned", { any with reference = Some "OriginLearned" });
      ];
    closed = Some [ "address"; "learned" ];
  }

let shape_482 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "data"; "contentType" ];
    members =
      [
        ( "contentType",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ("data", { any with reference = Some "Binary" });
      ];
    closed = Some [ "contentType"; "data" ];
  }

let shape_483 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ("archived", { any with kinds = Some [ Boolean ] });
        ("entityType", { any with kinds = Some [ String ] });
        ( "limit",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "200";
          } );
        ( "offset",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    closed = Some [ "archived"; "entityType"; "limit"; "offset" ];
  }

let shape_484 () = { any with kinds = Some [ Object ] }

let shape_485 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "contentChecksum" ];
    members =
      [
        ( "contentByteSize",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("contentChecksum", { any with kinds = Some [ String ] });
      ];
    held = Some [ "contentByteSize"; "contentChecksum" ];
  }

let shape_486 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "file"; "format"; "storageUri" ];
    members =
      [
        ("archiveOriginal", { any with kinds = Some [ String ] });
        ( "attempt",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (49, 57) ], 1, Some 1); Step ([ (48, 57) ], 0, Some 15);
                ];
          } );
        ("cloneToken", { any with kinds = Some [ String ] });
        ("entityTypes", { any with kinds = Some [ String ] });
        ("file", { any with reference = Some "Binary" });
        ("format", { any with kinds = Some [ String ] });
        ("generationPrompt", { any with kinds = Some [ String ] });
        ("instrument", { any with kinds = Some [ String ] });
        ("isDraft", { any with kinds = Some [ String ] });
        ("jobId", { any with reference = Some "JobId" });
        ("language", { any with kinds = Some [ String ] });
        ( "name",
          {
            any with
            kinds = Some [ String ];
            min_length = Some 1;
            max_length = Some 1024;
          } );
        ("originatedFrom", { any with kinds = Some [ String ] });
        ( "representation",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "Binary" };
          } );
        ("representationFields", { any with kinds = Some [ String ] });
        ("sourceAnnotationId", { any with reference = Some "AnnotationId" });
        ("sourceResourceId", { any with reference = Some "ResourceId" });
        ("storageUri", { any with kinds = Some [ String ] });
      ];
    held =
      Some
        [
          "archiveOriginal";
          "attempt";
          "cloneToken";
          "entityTypes";
          "file";
          "format";
          "generationPrompt";
          "instrument";
          "isDraft";
          "jobId";
          "language";
          "name";
          "originatedFrom";
          "representation";
          "representationFields";
          "sourceAnnotationId";
          "sourceResourceId";
          "storageUri";
        ];
  }

let shape_487 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resource"; "annotations"; "lastSequence" ];
    members =
      [
        ("annotations", { any with reference = Some "ResourceAnnotations" });
        ( "lastSequence",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ("resource", { any with reference = Some "ResourceDescriptor" });
      ];
    closed = Some [ "annotations"; "lastSequence"; "resource" ];
  }

let shape_488 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "limits" ];
    members =
      [
        ( "limits",
          {
            any with
            kinds = Some [ Object ];
            required = [ "memory" ];
            members =
              [ ("memory", { any with reference = Some "MemoryLimit" }) ];
            closed = Some [ "memory" ];
          } );
      ];
    closed = Some [ "limits" ];
  }

let shape_489 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "attempts"; "initialDelayMs"; "maxDelayMs" ];
    members =
      [
        ( "attempts",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ( "initialDelayMs",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ( "maxDelayMs",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
      ];
    closed = Some [ "attempts"; "initialDelayMs"; "maxDelayMs" ];
  }

let shape_490 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "LocalRoot" };
        { any with reference = Some "CodespaceRoot" };
      ];
    discriminator = Some ("placement", [ ("local", 0); ("codespace", 1) ]);
  }

let shape_491 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "root" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("root", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "apiVersion"; "root" ];
  }

let shape_492 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "path"; "directoryMissing" ];
    members =
      [
        ("directoryMissing", { any with kinds = Some [ Boolean ] });
        ("path", { any with kinds = Some [ String ] });
        ("persistentState", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "directoryMissing"; "path"; "persistentState" ];
  }

let shape_493 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "path"; "domain" ];
    members =
      [
        ( "anthropicEndpoint",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("configName", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "domain",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Group
                    ( [
                        [
                          Step ([ (46, 46) ], 0, Some 2);
                          Group
                            ( [
                                [
                                  Step
                                    ( [
                                        (45, 45);
                                        (48, 57);
                                        (65, 90);
                                        (95, 95);
                                        (97, 122);
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [
                                  Step ([ (37, 37) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [ (48, 49); (56, 57); (65, 70) ],
                                              1,
                                              Some 1 );
                                          Step
                                            ([ (48, 57); (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (50, 50) ], 1, Some 1);
                                          Step
                                            ( [ (48, 57); (65, 67); (70, 70) ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (51, 51) ], 1, Some 1);
                                          Step ([ (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (52, 52) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (53, 53) ], 1, Some 1);
                                          Step ([ (66, 69) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (54, 54) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (55, 55) ], 1, Some 1);
                                          Step
                                            ([ (66, 68); (70, 70) ], 1, Some 1);
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                              ],
                              1,
                              Some 1 );
                        ];
                        [ Step ([ (46, 46) ], 3, Some 3) ];
                      ],
                      1,
                      Some 1 );
                  Step
                    ( [ (45, 46); (48, 57); (65, 90); (95, 95); (97, 122) ],
                      0,
                      None );
                  Group
                    ( [
                        [
                          Step ([ (37, 37) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step
                                    ([ (48, 49); (56, 57); (65, 70) ], 1, Some 1);
                                  Step ([ (48, 57); (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (50, 50) ], 1, Some 1);
                                  Step
                                    ([ (48, 57); (65, 67); (70, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (51, 51) ], 1, Some 1);
                                  Step ([ (65, 70) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (52, 52) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (53, 53) ], 1, Some 1);
                                  Step ([ (66, 69) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (54, 54) ], 1, Some 1);
                                  Step ([ (48, 48) ], 1, Some 1);
                                ];
                                [
                                  Step ([ (55, 55) ], 1, Some 1);
                                  Step ([ (66, 68); (70, 70) ], 1, Some 1);
                                ];
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [
                                (45, 46); (48, 57); (65, 90); (95, 95); (97, 122);
                              ],
                              0,
                              None );
                        ];
                      ],
                      0,
                      None );
                  Group
                    ( [
                        [
                          Step ([ (58, 58) ], 1, Some 1);
                          Group
                            ( [
                                [
                                  Step ([ (46, 46) ], 0, Some 2);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [
                                                (45, 45);
                                                (48, 57);
                                                (65, 90);
                                                (95, 95);
                                                (97, 122);
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (37, 37) ], 1, Some 1);
                                          Group
                                            ( [
                                                [
                                                  Step
                                                    ( [
                                                        (48, 49);
                                                        (56, 57);
                                                        (65, 70);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                  Step
                                                    ( [ (48, 57); (65, 70) ],
                                                      1,
                                                      Some 1 );
                                                ];
                                                [
                                                  Step ([ (50, 50) ], 1, Some 1);
                                                  Step
                                                    ( [
                                                        (48, 57);
                                                        (65, 67);
                                                        (70, 70);
                                                      ],
                                                      1,
                                                      Some 1 );
                                                ];
                                                [
                                                  Step ([ (51, 51) ], 1, Some 1);
                                                  Step ([ (65, 70) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (52, 52) ], 1, Some 1);
                                                  Step ([ (48, 48) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (53, 53) ], 1, Some 1);
                                                  Step ([ (66, 69) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (54, 54) ], 1, Some 1);
                                                  Step ([ (48, 48) ], 1, Some 1);
                                                ];
                                                [
                                                  Step ([ (55, 55) ], 1, Some 1);
                                                  Step
                                                    ( [ (66, 68); (70, 70) ],
                                                      1,
                                                      Some 1 );
                                                ];
                                              ],
                                              1,
                                              Some 1 );
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                ];
                                [ Step ([ (46, 46) ], 3, Some 3) ];
                              ],
                              1,
                              Some 1 );
                          Step
                            ( [
                                (45, 46); (48, 57); (65, 90); (95, 95); (97, 122);
                              ],
                              0,
                              None );
                          Group
                            ( [
                                [
                                  Step ([ (37, 37) ], 1, Some 1);
                                  Group
                                    ( [
                                        [
                                          Step
                                            ( [ (48, 49); (56, 57); (65, 70) ],
                                              1,
                                              Some 1 );
                                          Step
                                            ([ (48, 57); (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (50, 50) ], 1, Some 1);
                                          Step
                                            ( [ (48, 57); (65, 67); (70, 70) ],
                                              1,
                                              Some 1 );
                                        ];
                                        [
                                          Step ([ (51, 51) ], 1, Some 1);
                                          Step ([ (65, 70) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (52, 52) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (53, 53) ], 1, Some 1);
                                          Step ([ (66, 69) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (54, 54) ], 1, Some 1);
                                          Step ([ (48, 48) ], 1, Some 1);
                                        ];
                                        [
                                          Step ([ (55, 55) ], 1, Some 1);
                                          Step
                                            ([ (66, 68); (70, 70) ], 1, Some 1);
                                        ];
                                      ],
                                      1,
                                      Some 1 );
                                  Step
                                    ( [
                                        (45, 46);
                                        (48, 57);
                                        (65, 90);
                                        (95, 95);
                                        (97, 122);
                                      ],
                                      0,
                                      None );
                                ];
                              ],
                              0,
                              None );
                        ];
                      ],
                      0,
                      None );
                ];
          } );
        ("embedding", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "inference",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"anthropic\""; `Stringlit "\"ollama\"" ];
          } );
        ("model", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("modelLight", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("name", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("ollamaBase", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "ollamaRegistry",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ("path", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("siteName", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed =
      Some
        [
          "anthropicEndpoint";
          "apiVersion";
          "configName";
          "domain";
          "embedding";
          "inference";
          "model";
          "modelLight";
          "name";
          "ollamaBase";
          "ollamaRegistry";
          "path";
          "siteName";
        ];
  }

let shape_494 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "path" ];
    members =
      [ ("path", { any with kinds = Some [ String ]; min_length = Some 1 }) ];
    closed = Some [ "path" ];
  }

let shape_495 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion" ];
    members = [ ("apiVersion", { any with reference = Some "ApiVersion" }) ];
    closed = Some [ "apiVersion" ];
  }

let shape_496 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "roots" ];
    members =
      [
        ( "roots",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "Root" };
          } );
        ( "warnings",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
      ];
    closed = Some [ "roots"; "warnings" ];
  }

let shape_497 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"failed\""; `Stringlit "\"stopped\"" ];
  }

let shape_498 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversationId"; "runId"; "outcome" ];
    members =
      [
        ("conversationId", { any with reference = Some "ConversationId" });
        ("outcome", { any with reference = Some "RunEnd" });
        ("reason", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("runId", { any with reference = Some "RunId" });
      ];
    held = Some [ "conversationId"; "outcome"; "reason"; "runId" ];
  }

let shape_499 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step
            ([ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ], 1, Some 128);
        ];
  }

let shape_500 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step ([ (48, 57); (97, 122) ], 1, None);
          Group
            ( [
                [
                  Step ([ (45, 45) ], 1, Some 1);
                  Step ([ (48, 57); (97, 122) ], 1, None);
                ];
              ],
              0,
              None );
        ];
  }

let shape_501 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"archivist\"";
          `Stringlit "\"dispatcher\"";
          `Stringlit "\"gateway\"";
          `Stringlit "\"librarian\"";
          `Stringlit "\"smelter\"";
          `Stringlit "\"weaver\"";
          `Stringlit "\"worker\"";
        ];
  }

let shape_502 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [ "conversationId"; "runId"; "answersTurnId"; "given"; "shownFromTurnId" ];
    members =
      [
        ("answersTurnId", { any with reference = Some "TurnId" });
        ("callsShownFromTurnId", { any with reference = Some "TurnId" });
        ("conversationId", { any with reference = Some "ConversationId" });
        ( "given",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ResourceAtChecksum" };
          } );
        ("runId", { any with reference = Some "RunId" });
        ("shownFromTurnId", { any with reference = Some "TurnId" });
      ];
    held =
      Some
        [
          "answersTurnId";
          "callsShownFromTurnId";
          "conversationId";
          "given";
          "runId";
          "shownFromTurnId";
        ];
  }

let shape_503 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          required = [ "image"; "resources" ];
          not_all = [ [ "external" ] ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "external" ];
          not_all = [ [ "image" ]; [ "resources" ] ];
        };
      ];
  }

let shape_504 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"container\"";
          `Stringlit "\"podman\"";
          `Stringlit "\"docker\"";
        ];
  }

let shape_505 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "runtime" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("runtime", { any with reference = Some "Runtime" });
      ];
    closed = Some [ "apiVersion"; "runtime" ];
  }

let shape_506 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "runtime" ];
    members = [ ("runtime", { any with reference = Some "Runtime" }) ];
    closed = Some [ "runtime" ];
  }

let shape_507 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "found"; "verdict" ];
    members =
      [
        ("found", { any with kinds = Some [ Boolean ] });
        ("name", { any with reference = Some "Runtime" });
        ("verdict", { any with reference = Some "RuntimeVerdict" });
      ];
    closed = Some [ "found"; "name"; "verdict" ];
  }

let shape_508 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"answers\"";
          `Stringlit "\"refuses\"";
          `Stringlit "\"no-verdict\"";
        ];
  }

let shape_509 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion" ];
    members = [ ("apiVersion", { any with reference = Some "ApiVersion" }) ];
    closed = Some [ "apiVersion" ];
  }

let shape_510 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "runtimes" ];
    members =
      [
        ("chosen", { any with reference = Some "Runtime" });
        ("preference", { any with reference = Some "Runtime" });
        ( "runtimes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "RuntimeState" };
          } );
      ];
    closed = Some [ "chosen"; "preference"; "runtimes" ];
  }

let shape_511 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"yield:representation-added\"";
          `Stringlit "\"yield:representation-removed\"";
          `Stringlit "\"mark:added\"";
          `Stringlit "\"mark:removed\"";
          `Stringlit "\"mark:body-updated\"";
          `Stringlit "\"mark:entity-tag-added\"";
          `Stringlit "\"mark:entity-tag-removed\"";
          `Stringlit "\"mark:archived\"";
          `Stringlit "\"mark:unarchived\"";
          `Stringlit "\"job:assigned\"";
          `Stringlit "\"job:cancel-accepted\"";
          `Stringlit "\"job:released\"";
          `Stringlit "\"job:completed\"";
          `Stringlit "\"job:failed\"";
          `Stringlit "\"job:cancelled\"";
        ];
  }

let shape_512 () =
  {
    any with
    kinds = Some [ Object ];
    all_of =
      [
        { any with reference = Some "ResourceDescriptor" };
        {
          any with
          kinds = Some [ Object ];
          members =
            [
              ("matchReason", { any with kinds = Some [ String ] });
              ("score", { any with kinds = Some [ Number ] });
            ];
        };
      ];
  }

let shape_513 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "$comment"; "spans"; "metrics" ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "metrics",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required =
                    [
                      "name"; "transport"; "instrument"; "meaning"; "attributes";
                    ];
                  members =
                    [
                      ( "attributes",
                        {
                          any with
                          kinds = Some [ Array ];
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "key" ];
                                members =
                                  [
                                    ( "key",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (97, 122) ], 1, Some 1);
                                              Step
                                                ( [ (95, 95); (97, 122) ],
                                                  0,
                                                  None );
                                              Group
                                                ( [
                                                    [
                                                      Step
                                                        ([ (46, 46) ], 1, Some 1);
                                                      Step
                                                        ( [ (97, 122) ],
                                                          1,
                                                          Some 1 );
                                                      Step
                                                        ( [ (95, 95); (97, 122) ],
                                                          0,
                                                          None );
                                                    ];
                                                  ],
                                                  0,
                                                  None );
                                            ];
                                      } );
                                    ( "only",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        min_length = Some 1;
                                      } );
                                    ( "values",
                                      {
                                        any with
                                        kinds = Some [ Array ];
                                        min_items = Some 1;
                                        items =
                                          Some
                                            {
                                              any with
                                              kinds = Some [ String; Boolean ];
                                              variants =
                                                [
                                                  {
                                                    any with
                                                    kinds = Some [ String ];
                                                    min_length = Some 1;
                                                  };
                                                  {
                                                    any with
                                                    kinds = Some [ Boolean ];
                                                  };
                                                ];
                                            };
                                      } );
                                  ];
                                closed = Some [ "key"; "only"; "values" ];
                              };
                        } );
                      ( "instrument",
                        {
                          any with
                          kinds = Some [ String ];
                          enum =
                            Some
                              [
                                `Stringlit "\"counter\"";
                                `Stringlit "\"up-down counter\"";
                                `Stringlit "\"gauge\"";
                                `Stringlit "\"histogram\"";
                              ];
                        } );
                      ( "meaning",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                      ( "name",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                      ( "transport",
                        {
                          any with
                          kinds = Some [ String ];
                          enum =
                            Some
                              [ `Stringlit "\"bus\""; `Stringlit "\"content\"" ];
                        } );
                    ];
                  closed =
                    Some
                      [
                        "attributes";
                        "instrument";
                        "meaning";
                        "name";
                        "transport";
                      ];
                };
          } );
        ( "spans",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required =
                    [ "name"; "transport"; "kind"; "meaning"; "attributes" ];
                  members =
                    [
                      ( "attributes",
                        {
                          any with
                          kinds = Some [ Array ];
                          items =
                            Some
                              {
                                any with
                                kinds = Some [ Object ];
                                required = [ "key" ];
                                members =
                                  [
                                    ( "key",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        pattern =
                                          Some
                                            [
                                              Step ([ (97, 122) ], 1, Some 1);
                                              Step
                                                ( [ (95, 95); (97, 122) ],
                                                  0,
                                                  None );
                                              Group
                                                ( [
                                                    [
                                                      Step
                                                        ([ (46, 46) ], 1, Some 1);
                                                      Step
                                                        ( [ (97, 122) ],
                                                          1,
                                                          Some 1 );
                                                      Step
                                                        ( [ (95, 95); (97, 122) ],
                                                          0,
                                                          None );
                                                    ];
                                                  ],
                                                  0,
                                                  None );
                                            ];
                                      } );
                                    ( "only",
                                      {
                                        any with
                                        kinds = Some [ String ];
                                        min_length = Some 1;
                                      } );
                                    ( "values",
                                      {
                                        any with
                                        kinds = Some [ Array ];
                                        min_items = Some 1;
                                        items =
                                          Some
                                            {
                                              any with
                                              kinds = Some [ String; Boolean ];
                                              variants =
                                                [
                                                  {
                                                    any with
                                                    kinds = Some [ String ];
                                                    min_length = Some 1;
                                                  };
                                                  {
                                                    any with
                                                    kinds = Some [ Boolean ];
                                                  };
                                                ];
                                            };
                                      } );
                                  ];
                                closed = Some [ "key"; "only"; "values" ];
                              };
                        } );
                      ( "kind",
                        {
                          any with
                          kinds = Some [ String ];
                          enum =
                            Some
                              [
                                `Stringlit "\"client\"";
                                `Stringlit "\"consumer\"";
                                `Stringlit "\"internal\"";
                                `Stringlit "\"producer\"";
                                `Stringlit "\"server\"";
                              ];
                        } );
                      ( "meaning",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                      ( "name",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                      ( "transport",
                        {
                          any with
                          kinds = Some [ String ];
                          enum =
                            Some
                              [ `Stringlit "\"bus\""; `Stringlit "\"content\"" ];
                        } );
                    ];
                  closed =
                    Some
                      [ "attributes"; "kind"; "meaning"; "name"; "transport" ];
                };
          } );
      ];
    closed = Some [ "$comment"; "metrics"; "spans" ];
  }

let shape_514 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "results"; "isSearching" ];
    members =
      [
        ("isSearching", { any with kinds = Some [ Boolean ] });
        ("results", { any with kinds = Some [ Array ] });
      ];
    closed = Some [ "isSearching"; "results" ];
  }

let shape_515 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "fromEnv" ];
    members =
      [
        ( "fromEnv",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (65, 90); (95, 95); (97, 122) ], 1, Some 1);
                  Step ([ (48, 57); (65, 90); (95, 95); (97, 122) ], 0, None);
                ];
          } );
      ];
    closed = Some [ "fromEnv" ];
  }

let shape_516 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "TextPositionSelector" };
        { any with reference = Some "TextQuoteSelector" };
        { any with reference = Some "SvgSelector" };
        { any with reference = Some "FragmentSelector" };
      ];
    discriminator =
      Some
        ( "type",
          [
            ("TextPositionSelector", 0);
            ("TextQuoteSelector", 1);
            ("SvgSelector", 2);
            ("FragmentSelector", 3);
          ] );
  }

let shape_517 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "text"; "resourceId"; "resourceName"; "score" ];
    members =
      [
        ("annotationId", { any with reference = Some "AnnotationId" });
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("machineRead", { any with kinds = Some [ Boolean ] });
        ("resourceId", { any with reference = Some "ResourceId" });
        ("resourceName", { any with kinds = Some [ String ] });
        ("score", { any with kinds = Some [ Number ] });
        ("text", { any with kinds = Some [ String ] });
      ];
    held =
      Some
        [
          "annotationId";
          "entityTypes";
          "machineRead";
          "resourceId";
          "resourceName";
          "score";
          "text";
        ];
  }

let shape_518 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "host"; "port" ];
    members =
      [
        ("host", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "port",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "65535";
          } );
      ];
    closed = Some [ "host"; "port" ];
  }

let shape_519 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "image"; "memory"; "startedAt" ];
    members =
      [
        ("image", { any with reference = Some "Image" });
        ("memory", { any with reference = Some "MemoryLimit" });
        ("name", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("startedAt", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "image"; "memory"; "name"; "startedAt" ];
  }

let shape_520 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"record\"";
          `Stringlit "\"index\"";
          `Stringlit "\"issuer\"";
          `Stringlit "\"knowledge-workers\"";
          `Stringlit "\"providers\"";
          `Stringlit "\"telemetry\"";
        ];
  }

let shape_521 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("runtime", { any with reference = Some "Runtime" });
      ];
    closed = Some [ "apiVersion"; "runtime" ];
  }

let shape_522 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "runtime"; "address" ];
    members =
      [
        ("address", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("runtime", { any with reference = Some "Runtime" });
      ];
    closed = Some [ "address"; "runtime" ];
  }

let shape_523 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "issuer" ];
    members =
      [ ("issuer", { any with kinds = Some [ String ]; min_length = Some 1 }) ];
    closed = Some [ "issuer" ];
  }

let shape_524 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "requestId"; "instance"; "stream"; "line" ];
    members =
      [
        ("instance", { any with reference = Some "RunInstance" });
        ("line", { any with kinds = Some [ String ] });
        ("requestId", { any with reference = Some "RequestId" });
        ("stream", { any with reference = Some "OutputStream" });
      ];
    closed = Some [ "instance"; "line"; "requestId"; "stream" ];
  }

let shape_525 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"gateway\"";
          `Stringlit "\"archivist\"";
          `Stringlit "\"dispatcher\"";
          `Stringlit "\"messaging\"";
          `Stringlit "\"librarian\"";
          `Stringlit "\"smelter\"";
          `Stringlit "\"weaver\"";
          `Stringlit "\"graph\"";
          `Stringlit "\"vectors\"";
          `Stringlit "\"identity\"";
          `Stringlit "\"identity-store\"";
          `Stringlit "\"worker\"";
          `Stringlit "\"inference\"";
          `Stringlit "\"embedding\"";
          `Stringlit "\"collector\"";
          `Stringlit "\"traces\"";
          `Stringlit "\"metrics\"";
        ];
  }

let shape_526 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "apiVersion";
        "target";
        "service";
        "instance";
        "environment";
        "mounts";
        "pathFirst";
        "ports";
      ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ( "args",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("document", { any with kinds = Some [ String ] });
        ( "environment",
          {
            any with
            kinds = Some [ Object ];
            values = Some { any with kinds = Some [ String ] };
          } );
        ("instance", { any with reference = Some "RunInstance" });
        ( "mounts",
          {
            any with
            kinds = Some [ Array ];
            items =
              Some
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (47, 47) ], 1, Some 1);
                        Step ([ (0, 1114111) ], 0, None);
                      ];
                };
          } );
        ( "pathFirst",
          {
            any with
            kinds = Some [ Array ];
            items =
              Some
                {
                  any with
                  kinds = Some [ String ];
                  pattern =
                    Some
                      [
                        Step ([ (47, 47) ], 1, Some 1);
                        Step ([ (0, 1114111) ], 0, None);
                      ];
                };
          } );
        ( "ports",
          {
            any with
            kinds = Some [ Array ];
            items =
              Some
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "1";
                  maximum = Some "9007199254740991";
                };
          } );
        ("runtime", { any with reference = Some "Runtime" });
        ("service", { any with reference = Some "RunService" });
        ("target", { any with reference = Some "LocalTarget" });
      ];
    closed =
      Some
        [
          "apiVersion";
          "args";
          "document";
          "environment";
          "instance";
          "mounts";
          "pathFirst";
          "ports";
          "runtime";
          "service";
          "target";
        ];
  }

let shape_527 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "instance"; "exitCode"; "ranMs" ];
    members =
      [
        ( "exitCode",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("instance", { any with reference = Some "RunInstance" });
        ( "ranMs",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    closed = Some [ "exitCode"; "instance"; "ranMs" ];
  }

let shape_528 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "target"; "instance"; "signal" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("instance", { any with reference = Some "RunInstance" });
        ("runtime", { any with reference = Some "Runtime" });
        ( "signal",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"term\""; `Stringlit "\"kill\"" ];
          } );
        ("target", { any with reference = Some "LocalTarget" });
      ];
    closed = Some [ "apiVersion"; "instance"; "runtime"; "signal"; "target" ];
  }

let shape_529 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "delivered" ];
    members = [ ("delivered", { any with kinds = Some [ Boolean ] }) ];
    closed = Some [ "delivered" ];
  }

let shape_530 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "requestId"; "instance"; "container"; "address" ];
    members =
      [
        ("address", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("container", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "documentPath",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (47, 47) ], 1, Some 1);
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ("instance", { any with reference = Some "RunInstance" });
        ("requestId", { any with reference = Some "RequestId" });
      ];
    closed =
      Some [ "address"; "container"; "documentPath"; "instance"; "requestId" ];
  }

let shape_531 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "role"; "group"; "state"; "healthy"; "counted" ];
    members =
      [
        ("container", { any with reference = Some "ServiceContainer" });
        ("containerState", { any with kinds = Some [ String ] });
        ("counted", { any with kinds = Some [ Boolean ] });
        ("group", { any with reference = Some "ServiceGroup" });
        ("healthy", { any with kinds = Some [ Boolean ] });
        ("page", { any with kinds = Some [ String ] });
        ("probe", { any with kinds = Some [ String ] });
        ("product", { any with kinds = Some [ String ] });
        ("realm", { any with kinds = Some [ String ] });
        ("role", { any with reference = Some "ServiceRole" });
        ("runsOn", { any with kinds = Some [ String ] });
        ( "serves",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ( "state",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"running\"";
                  `Stringlit "\"stopped\"";
                  `Stringlit "\"reachable\"";
                  `Stringlit "\"unreachable\"";
                  `Stringlit "\"absent\"";
                  `Stringlit "\"not-configured\"";
                  `Stringlit "\"unknown\"";
                ];
          } );
        ("worker", { any with reference = Some "WorkerName" });
      ];
    closed =
      Some
        [
          "container";
          "containerState";
          "counted";
          "group";
          "healthy";
          "page";
          "probe";
          "product";
          "realm";
          "role";
          "runsOn";
          "serves";
          "state";
          "worker";
        ];
  }

let shape_532 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "state" ];
    members =
      [
        ("email", { any with kinds = Some [ String ] });
        ( "state",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"valid\"";
                  `Stringlit "\"expired\"";
                  `Stringlit "\"unverified\"";
                  `Stringlit "\"none\"";
                ];
          } );
      ];
    closed = Some [ "email"; "state" ];
  }

let shape_533 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"expired\""; `Stringlit "\"refused\"" ];
  }

let shape_534 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "reason" ];
    members = [ ("reason", { any with reference = Some "SessionEndReason" }) ];
    closed = Some [ "reason" ];
  }

let shape_535 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "participant"; "connectionId" ];
    members =
      [
        ("connectionId", { any with kinds = Some [ String ] });
        ("participant", { any with reference = Some "UserId" });
      ];
    held = Some [ "connectionId"; "participant" ];
  }

let shape_536 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "participant"; "connectionId" ];
    members =
      [
        ("connectionId", { any with kinds = Some [ String ] });
        ("participant", { any with reference = Some "UserId" });
      ];
    held = Some [ "connectionId"; "participant" ];
  }

let shape_537 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "$comment"; "clients"; "scopes" ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "clients",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "name"; "id"; "docs" ];
                  members =
                    [
                      ( "docs",
                        {
                          any with
                          kinds = Some [ String ];
                          pattern =
                            Some
                              [
                                Step ([ (0, 1114111) ], 0, None);
                                Step
                                  ( [
                                      (0, 8);
                                      (14, 31);
                                      (33, 159);
                                      (161, 5759);
                                      (5761, 8191);
                                      (8203, 8231);
                                      (8234, 8238);
                                      (8240, 8286);
                                      (8288, 12287);
                                      (12289, 65278);
                                      (65280, 1114111);
                                    ],
                                    1,
                                    Some 1 );
                                Step ([ (0, 1114111) ], 0, None);
                              ];
                        } );
                      ( "id",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                      ( "name",
                        {
                          any with
                          kinds = Some [ String ];
                          min_length = Some 1;
                        } );
                    ];
                  closed = Some [ "docs"; "id"; "name" ];
                };
          } );
        ( "scopes",
          {
            any with
            kinds = Some [ Object ];
            required = [ "value"; "docs" ];
            members =
              [
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
                ( "value",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
              ];
            closed = Some [ "docs"; "value" ];
          } );
      ];
    closed = Some [ "$comment"; "clients"; "scopes" ];
  }

let shape_538 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "default"; "appliesTo"; "values"; "settable" ];
    members =
      [
        ( "appliesTo",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some [ `Stringlit "\"machine\""; `Stringlit "\"knowledge-base\"" ];
          } );
        ("changedBy", { any with kinds = Some [ String ] });
        ("default", { any with kinds = Some [ Boolean ] });
        ("name", { any with kinds = Some [ String ] });
        ("settable", { any with kinds = Some [ Boolean ] });
        ( "values",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "SettingLine" };
          } );
      ];
    closed =
      Some [ "appliesTo"; "changedBy"; "default"; "name"; "settable"; "values" ];
  }

let shape_539 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "value"; "source" ];
    members =
      [
        ("source", { any with kinds = Some [ String ] });
        ("value", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "source"; "value" ];
  }

let shape_540 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "name" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("default", { any with kinds = Some [ Boolean ] });
        ("name", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("root", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "apiVersion"; "default"; "name"; "root" ];
  }

let shape_541 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "hoverDelayMs" ];
    members =
      [
        ( "hoverDelayMs",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "hoverDelayMs" ];
  }

let shape_542 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("root", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "apiVersion"; "root" ];
  }

let shape_543 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "settings" ];
    members =
      [
        ("root", { any with kinds = Some [ String ] });
        ( "settings",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "Setting" };
          } );
        ("unresolved", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "root"; "settings"; "unresolved" ];
  }

let shape_544 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "locale" ];
    members = [ ("locale", { any with kinds = Some [ String ] }) ];
    held = Some [ "locale" ];
  }

let shape_545 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "document" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ( "document",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"worker\"";
                  `Stringlit "\"issuer\"";
                  `Stringlit "\"vectors\"";
                ];
          } );
      ];
    closed = Some [ "apiVersion"; "document" ];
  }

let shape_546 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "path" ];
    members = [ ("path", { any with kinds = Some [ String ] }) ];
    closed = Some [ "path" ];
  }

let shape_547 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "name"; "value" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("default", { any with kinds = Some [ Boolean ] });
        ("name", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("root", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("value", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "apiVersion"; "default"; "name"; "root"; "value" ];
  }

let shape_548 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "theme" ];
    members =
      [
        ( "theme",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"light\"";
                  `Stringlit "\"dark\"";
                  `Stringlit "\"system\"";
                ];
          } );
      ];
    held = Some [ "theme" ];
  }

let shape_549 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "name" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("default", { any with kinds = Some [ Boolean ] });
        ("name", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("root", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "apiVersion"; "default"; "name"; "root" ];
  }

let shape_550 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "token"; "obtainedAt"; "issuer"; "tokenEndpoint" ];
    members =
      [
        ("email", { any with kinds = Some [ String ] });
        ("expiresAt", { any with kinds = Some [ String ] });
        ("issuer", { any with kinds = Some [ String ] });
        ("obtainedAt", { any with kinds = Some [ String ] });
        ("refreshToken", { any with kinds = Some [ String ] });
        ("revocationEndpoint", { any with kinds = Some [ String ] });
        ("token", { any with reference = Some "AccessToken" });
        ("tokenEndpoint", { any with kinds = Some [ String ] });
      ];
    held =
      Some
        [
          "email";
          "expiresAt";
          "issuer";
          "obtainedAt";
          "refreshToken";
          "revocationEndpoint";
          "token";
          "tokenEndpoint";
        ];
  }

let shape_551 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "kb" ];
    members =
      [
        ("expected", { any with reference = Some "Expected" });
        ("kb", { any with reference = Some "KnowledgeBase" });
      ];
    closed = Some [ "expected"; "kb" ];
  }

let shape_552 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "$comment";
        "document";
        "lock";
        "windowsLockOffsetHigh";
        "windowsLockLength";
      ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "document",
          {
            any with
            kinds = Some [ Object ];
            required = [ "value"; "docs" ];
            members =
              [
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
                ( "value",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (97, 122) ], 1, Some 1);
                          Step ([ (45, 45); (97, 122) ], 0, None);
                          Step ([ (46, 46) ], 1, Some 1);
                          Step ([ (106, 106) ], 1, Some 1);
                          Step ([ (115, 115) ], 1, Some 1);
                          Step ([ (111, 111) ], 1, Some 1);
                          Step ([ (110, 110) ], 1, Some 1);
                        ];
                  } );
              ];
            closed = Some [ "docs"; "value" ];
          } );
        ( "lock",
          {
            any with
            kinds = Some [ Object ];
            required = [ "value"; "docs" ];
            members =
              [
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
                ( "value",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (97, 122) ], 1, Some 1);
                          Step ([ (45, 45); (97, 122) ], 0, None);
                          Step ([ (46, 46) ], 1, Some 1);
                          Step ([ (108, 108) ], 1, Some 1);
                          Step ([ (111, 111) ], 1, Some 1);
                          Step ([ (99, 99) ], 1, Some 1);
                          Step ([ (107, 107) ], 1, Some 1);
                        ];
                  } );
              ];
            closed = Some [ "docs"; "value" ];
          } );
        ( "windowsLockLength",
          {
            any with
            kinds = Some [ Object ];
            required = [ "value"; "docs" ];
            members =
              [
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
                ( "value",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "4294967295";
                  } );
              ];
            closed = Some [ "docs"; "value" ];
          } );
        ( "windowsLockOffsetHigh",
          {
            any with
            kinds = Some [ Object ];
            required = [ "value"; "docs" ];
            members =
              [
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
                ( "value",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "4294967295";
                  } );
              ];
            closed = Some [ "docs"; "value" ];
          } );
      ];
    closed =
      Some
        [
          "$comment";
          "document";
          "lock";
          "windowsLockLength";
          "windowsLockOffsetHigh";
        ];
  }

let shape_553 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "$comment";
        "directoryMode";
        "fileMode";
        "directoryAccessList";
        "fileAccessList";
      ];
    members =
      [
        ( "$comment",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (0, 1114111) ], 0, None);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      Some 1 );
                  Step ([ (0, 1114111) ], 0, None);
                ];
          } );
        ( "directoryAccessList",
          {
            any with
            kinds = Some [ Object ];
            required = [ "value"; "docs" ];
            members =
              [
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
                ( "value",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (68, 68) ], 1, Some 1);
                          Step ([ (58, 58) ], 1, Some 1);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              None );
                        ];
                  } );
              ];
            closed = Some [ "docs"; "value" ];
          } );
        ( "directoryMode",
          {
            any with
            kinds = Some [ Object ];
            required = [ "value"; "docs" ];
            members =
              [
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
                ( "value",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (48, 48) ], 1, Some 1);
                          Step ([ (48, 55) ], 3, Some 3);
                        ];
                  } );
              ];
            closed = Some [ "docs"; "value" ];
          } );
        ( "fileAccessList",
          {
            any with
            kinds = Some [ Object ];
            required = [ "value"; "docs" ];
            members =
              [
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
                ( "value",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (68, 68) ], 1, Some 1);
                          Step ([ (58, 58) ], 1, Some 1);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              None );
                        ];
                  } );
              ];
            closed = Some [ "docs"; "value" ];
          } );
        ( "fileMode",
          {
            any with
            kinds = Some [ Object ];
            required = [ "value"; "docs" ];
            members =
              [
                ( "docs",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (0, 1114111) ], 0, None);
                          Step
                            ( [
                                (0, 8);
                                (14, 31);
                                (33, 159);
                                (161, 5759);
                                (5761, 8191);
                                (8203, 8231);
                                (8234, 8238);
                                (8240, 8286);
                                (8288, 12287);
                                (12289, 65278);
                                (65280, 1114111);
                              ],
                              1,
                              Some 1 );
                          Step ([ (0, 1114111) ], 0, None);
                        ];
                  } );
                ( "value",
                  {
                    any with
                    kinds = Some [ String ];
                    pattern =
                      Some
                        [
                          Step ([ (48, 48) ], 1, Some 1);
                          Step ([ (48, 55) ], 3, Some 3);
                        ];
                  } );
              ];
            closed = Some [ "docs"; "value" ];
          } );
      ];
    closed =
      Some
        [
          "$comment";
          "directoryAccessList";
          "directoryMode";
          "fileAccessList";
          "fileMode";
        ];
  }

let shape_554 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "endpoint"; "description"; "session" ];
    members =
      [
        ("description", { any with reference = Some "KbDescription" });
        ("endpoint", { any with reference = Some "KbEndpoint" });
        ("expectedDid", { any with reference = Some "KbDid" });
        ("expectedName", { any with kinds = Some [ String ] });
        ("kbId", { any with kinds = Some [ String ] });
        ("session", { any with reference = Some "StoredSession" });
      ];
    closed =
      Some
        [
          "description";
          "endpoint";
          "expectedDid";
          "expectedName";
          "kbId";
          "session";
        ];
  }

let shape_555 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "contentChecksum"; "outcome" ];
    members =
      [
        ("contentChecksum", { any with kinds = Some [ String ] });
        ( "outcome",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"indexed\""; `Stringlit "\"skipped\"" ];
          } );
        ( "reason",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"no-extractor\"";
                  `Stringlit "\"empty\"";
                  `Stringlit "\"no-text-layer\"";
                  `Stringlit "\"encrypted\"";
                  `Stringlit "\"corrupt\"";
                  `Stringlit "\"too-large\"";
                  `Stringlit "\"language-not-taken\"";
                ];
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "contentChecksum"; "outcome"; "reason"; "resourceId" ];
  }

let shape_556 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "chunkSize"; "overlap" ];
    members =
      [
        ( "chunkSize",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
        ( "overlap",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    closed = Some [ "chunkSize"; "overlap" ];
  }

let shape_557 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "kb";
        "gatewayUrl";
        "identity";
        "archivist";
        "embedding";
        "vectors";
        "chunking";
        "cursorsPath";
        "port";
        "logLevel";
        "logFormat";
      ];
    members =
      [
        ("archivist", { any with reference = Some "ServiceAddress" });
        ("chunking", { any with reference = Some "SmelterChunking" });
        ("cursorsPath", { any with reference = Some "CursorsPath" });
        ("embedding", { any with reference = Some "EmbeddingConfig" });
        ("gatewayUrl", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("identity", { any with reference = Some "ServiceIdentity" });
        ("kb", { any with reference = Some "KbIdentity" });
        ("logFormat", { any with reference = Some "LogFormat" });
        ("logLevel", { any with reference = Some "LogLevel" });
        ( "port",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "65535";
          } );
        ("vectors", { any with reference = Some "VectorsConfig" });
      ];
    closed =
      Some
        [
          "archivist";
          "chunking";
          "cursorsPath";
          "embedding";
          "gatewayUrl";
          "identity";
          "kb";
          "logFormat";
          "logLevel";
          "port";
          "vectors";
        ];
  }

let shape_558 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "status";
        "kb";
        "stream";
        "following";
        "eventsProcessed";
        "reconcile";
        "index";
      ];
    members =
      [
        ( "eventsProcessed",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("following", { any with reference = Some "FollowerFollowing" });
        ( "index",
          {
            any with
            kinds = Some [ Object ];
            required = [ "stamp"; "madeAnew" ];
            members =
              [
                ("madeAnew", { any with kinds = Some [ Boolean ] });
                ( "stamp",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "embedding"; "chunking" ];
                    members =
                      [
                        ( "chunking",
                          { any with reference = Some "SmelterChunking" } );
                        ( "embedding",
                          {
                            any with
                            kinds = Some [ Object ];
                            required = [ "type"; "model" ];
                            members =
                              [
                                ( "model",
                                  {
                                    any with
                                    kinds = Some [ String ];
                                    min_length = Some 1;
                                  } );
                                ( "type",
                                  {
                                    any with
                                    kinds = Some [ String ];
                                    min_length = Some 1;
                                  } );
                              ];
                            closed = Some [ "model"; "type" ];
                          } );
                      ];
                    closed = Some [ "chunking"; "embedding" ];
                  } );
              ];
            closed = Some [ "madeAnew"; "stamp" ];
          } );
        ("kb", { any with reference = Some "KbDid" });
        ( "reconcile",
          {
            any with
            kinds = Some [ Object ];
            required = [ "phase" ];
            members =
              [
                ("error", { any with kinds = Some [ String ] });
                ( "phase",
                  {
                    any with
                    kinds = Some [ String ];
                    enum =
                      Some
                        [
                          `Stringlit "\"pending\"";
                          `Stringlit "\"running\"";
                          `Stringlit "\"done\"";
                          `Stringlit "\"failed\"";
                        ];
                  } );
                ( "summary",
                  { any with reference = Some "SmelterReconcileSummary" } );
              ];
            closed = Some [ "error"; "phase"; "summary" ];
          } );
        ( "status",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"ok\"" ];
          } );
        ("stream", { any with reference = Some "ConnectionState" });
      ];
    closed =
      Some
        [
          "eventsProcessed";
          "following";
          "index";
          "kb";
          "reconcile";
          "status";
          "stream";
        ];
  }

let shape_559 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "resourcesEmbedded";
        "resourcesSkipped";
        "resourcesUnavailable";
        "resourcesFailed";
        "resourcesRestamped";
        "resourceVectorsDeleted";
        "annotationsEmbedded";
        "annotationsRestamped";
        "annotationVectorsDeleted";
        "resourcesEligible";
        "resourcesIndexed";
      ];
    members =
      [
        ( "annotationVectorsDeleted",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "annotationsEmbedded",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "annotationsRestamped",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "resourceVectorsDeleted",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "resourcesEligible",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "resourcesEmbedded",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "resourcesFailed",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "resourcesIndexed",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "resourcesRestamped",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "resourcesSkipped",
          {
            any with
            kinds = Some [ Object ];
            values =
              Some
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "0";
                  maximum = Some "9007199254740991";
                };
          } );
        ( "resourcesUnavailable",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
      ];
    closed =
      Some
        [
          "annotationVectorsDeleted";
          "annotationsEmbedded";
          "annotationsRestamped";
          "resourceVectorsDeleted";
          "resourcesEligible";
          "resourcesEmbedded";
          "resourcesFailed";
          "resourcesIndexed";
          "resourcesRestamped";
          "resourcesSkipped";
          "resourcesUnavailable";
        ];
  }

let shape_560 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "source" ];
    members =
      [
        ("purpose", { any with reference = Some "BodyPurpose" });
        ("selector", { any with reference = Some "AnnotationSelector" });
        ("source", { any with reference = Some "ResourceId" });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"SpecificResource\"" ];
          } );
      ];
    held = Some [ "purpose"; "selector"; "source"; "type" ];
  }

let shape_561 () =
  {
    any with
    kinds = Some [ String ];
    enum = Some [ `Stringlit "\"xynolog.org/v1alpha1\"" ];
  }

let shape_562 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "kind"; "metadata"; "spec" ];
    members =
      [
        ("apiVersion", { any with reference = Some "StackApiVersion" });
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"KnowledgeBase\"" ];
          } );
        ("metadata", { any with reference = Some "Metadata" });
        ( "spec",
          {
            any with
            kinds = Some [ Object ];
            required =
              [
                "logLevel";
                "gateway";
                "dispatcher";
                "archivist";
                "messaging";
                "issuer";
              ];
            members =
              [
                ( "archivist",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "image"; "resources" ];
                    members =
                      [
                        ("address", { any with reference = Some "HostPort" });
                        ("image", { any with reference = Some "Image" });
                        ("resources", { any with reference = Some "Resources" });
                      ];
                    closed = Some [ "address"; "image"; "resources" ];
                  } );
                ( "dispatcher",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "image"; "resources" ];
                    members =
                      [
                        ("image", { any with reference = Some "Image" });
                        ("resources", { any with reference = Some "Resources" });
                      ];
                    closed = Some [ "image"; "resources" ];
                  } );
                ( "gateway",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "image"; "resources"; "port"; "publicURL" ];
                    members =
                      [
                        ("image", { any with reference = Some "Image" });
                        ( "port",
                          {
                            any with
                            kinds = Some [ Integer ];
                            minimum = Some "1";
                            maximum = Some "65535";
                          } );
                        ( "publicURL",
                          {
                            any with
                            kinds = Some [ String ];
                            min_length = Some 1;
                          } );
                        ("resources", { any with reference = Some "Resources" });
                      ];
                    closed = Some [ "image"; "port"; "publicURL"; "resources" ];
                  } );
                ( "issuer",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "subjectClaim" ];
                    members =
                      [
                        ( "external",
                          {
                            any with
                            kinds = Some [ Object ];
                            required = [ "type"; "url" ];
                            members =
                              [
                                ( "type",
                                  {
                                    any with
                                    kinds = Some [ String ];
                                    min_length = Some 1;
                                  } );
                                ( "url",
                                  {
                                    any with
                                    kinds = Some [ String ];
                                    min_length = Some 1;
                                  } );
                              ];
                            closed = Some [ "type"; "url" ];
                          } );
                        ( "shared",
                          {
                            any with
                            kinds = Some [ Object ];
                            required = [ "accessTokenLifespan" ];
                            members =
                              [
                                ( "accessTokenLifespan",
                                  {
                                    any with
                                    kinds = Some [ Integer ];
                                    minimum = Some "1";
                                    maximum = Some "9007199254740991";
                                  } );
                              ];
                            closed = Some [ "accessTokenLifespan" ];
                          } );
                        ( "subjectClaim",
                          {
                            any with
                            kinds = Some [ String ];
                            min_length = Some 1;
                          } );
                      ];
                    closed = Some [ "external"; "shared"; "subjectClaim" ];
                    variants =
                      [
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "shared" ];
                        };
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "external" ];
                        };
                      ];
                  } );
                ("logLevel", { any with reference = Some "LogLevel" });
                ( "messaging",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "jobs"; "signal" ];
                    members =
                      [
                        ( "external",
                          {
                            any with
                            kinds = Some [ Object ];
                            required = [ "servers"; "user"; "password" ];
                            members =
                              [
                                ( "password",
                                  { any with reference = Some "SecretRef" } );
                                ( "servers",
                                  {
                                    any with
                                    kinds = Some [ String ];
                                    min_length = Some 1;
                                  } );
                                ( "user",
                                  { any with reference = Some "SecretRef" } );
                              ];
                            closed = Some [ "password"; "servers"; "user" ];
                          } );
                        ("image", { any with reference = Some "Image" });
                        ( "jobs",
                          {
                            any with
                            kinds = Some [ Object ];
                            required = [ "type" ];
                            members =
                              [
                                ( "type",
                                  {
                                    any with
                                    kinds = Some [ String ];
                                    min_length = Some 1;
                                  } );
                              ];
                            closed = Some [ "type" ];
                          } );
                        ("resources", { any with reference = Some "Resources" });
                        ( "signal",
                          {
                            any with
                            kinds = Some [ Object ];
                            required = [ "type" ];
                            members =
                              [
                                ( "type",
                                  {
                                    any with
                                    kinds = Some [ String ];
                                    min_length = Some 1;
                                  } );
                              ];
                            closed = Some [ "type" ];
                          } );
                      ];
                    closed =
                      Some
                        [ "external"; "image"; "jobs"; "resources"; "signal" ];
                    all_of = [ { any with reference = Some "Runner" } ];
                  } );
              ];
            closed =
              Some
                [
                  "archivist";
                  "dispatcher";
                  "gateway";
                  "issuer";
                  "logLevel";
                  "messaging";
                ];
          } );
      ];
    closed = Some [ "apiVersion"; "kind"; "metadata"; "spec" ];
  }

let shape_563 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ( "codespaceName",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ("config", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("dryRun", { any with kinds = Some [ Boolean ] });
        ("group", { any with reference = Some "ServiceGroup" });
        ( "idleTimeout",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ("machine", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("observe", { any with kinds = Some [ Boolean ] });
        ( "ollamaCache",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"host\""; `Stringlit "\"volume\"" ];
          } );
        ( "retentionPeriod",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ("runtime", { any with reference = Some "Runtime" });
        ("service", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("target", { any with reference = Some "Target" });
        ("worker", { any with reference = Some "WorkerName" });
      ];
    closed =
      Some
        [
          "apiVersion";
          "codespaceName";
          "config";
          "dryRun";
          "group";
          "idleTimeout";
          "machine";
          "observe";
          "ollamaCache";
          "retentionPeriod";
          "runtime";
          "service";
          "target";
          "worker";
        ];
  }

let shape_564 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "dryRun" ];
    members =
      [
        ("dryRun", { any with kinds = Some [ Boolean ] });
        ("knowledgeBase", { any with reference = Some "KnowledgeBaseStatus" });
        ( "shared",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ServiceStatus" };
          } );
      ];
    closed = Some [ "dryRun"; "knowledgeBase"; "shared" ];
  }

let shape_565 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("delete", { any with kinds = Some [ Boolean ] });
        ("deleteConfirmed", { any with kinds = Some [ Boolean ] });
        ("dryRun", { any with kinds = Some [ Boolean ] });
        ("group", { any with reference = Some "ServiceGroup" });
        ("runtime", { any with reference = Some "Runtime" });
        ("service", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("target", { any with reference = Some "Target" });
        ("worker", { any with reference = Some "WorkerName" });
      ];
    closed =
      Some
        [
          "apiVersion";
          "delete";
          "deleteConfirmed";
          "dryRun";
          "group";
          "runtime";
          "service";
          "target";
          "worker";
        ];
  }

let shape_566 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "dryRun" ];
    members =
      [
        ("dryRun", { any with kinds = Some [ Boolean ] });
        ( "knowledgeBases",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "KnowledgeBaseStatus" };
          } );
        ( "shared",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ServiceStatus" };
          } );
      ];
    closed = Some [ "dryRun"; "knowledgeBases"; "shared" ];
  }

let shape_567 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "status"; "version"; "features"; "message" ];
    members =
      [
        ("authenticatedAs", { any with kinds = Some [ String ] });
        ( "features",
          {
            any with
            kinds = Some [ Object ];
            required = [ "semanticContent"; "collaboration" ];
            members =
              [
                ("collaboration", { any with kinds = Some [ String ] });
                ("semanticContent", { any with kinds = Some [ String ] });
              ];
            held = Some [ "collaboration"; "semanticContent" ];
          } );
        ("message", { any with kinds = Some [ String ] });
        ("status", { any with kinds = Some [ String ] });
        ("version", { any with kinds = Some [ String ] });
      ];
    held =
      Some [ "authenticatedAs"; "features"; "message"; "status"; "version" ];
  }

let shape_568 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("runtime", { any with reference = Some "Runtime" });
        ("target", { any with reference = Some "Target" });
      ];
    closed = Some [ "apiVersion"; "runtime"; "target" ];
  }

let shape_569 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "knowledgeBases"; "shared" ];
    members =
      [
        ( "knowledgeBases",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "KnowledgeBaseStatus" };
          } );
        ( "shared",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "ServiceStatus" };
          } );
      ];
    closed = Some [ "knowledgeBases"; "shared" ];
  }

let shape_570 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "word"; "of" ];
    members =
      [
        ( "not",
          { any with kinds = Some [ Boolean ]; enum = Some [ `Bool true ] } );
        ( "of",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some
                {
                  any with
                  kinds = Some [ String ];
                  pattern = Some [ Step ([ (97, 122) ], 1, Some 1) ];
                };
          } );
        ( "word",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step ([ (97, 122) ], 1, None);
                  Group
                    ( [
                        [
                          Step ([ (45, 45) ], 1, Some 1);
                          Step ([ (97, 122) ], 1, None);
                        ];
                      ],
                      0,
                      None );
                ];
          } );
      ];
    closed = Some [ "not"; "of"; "word" ];
  }

let shape_571 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "uri"; "resourceId" ];
    members =
      [
        ("resourceId", { any with reference = Some "ResourceId" });
        ("uri", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "resourceId"; "uri" ];
  }

let shape_572 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [ "id"; "type"; "timestamp"; "userId"; "version"; "payload"; "metadata" ];
    members =
      [
        ("id", { any with kinds = Some [ String ] });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("metadata", { any with reference = Some "EventMetadata" });
        ("payload", { any with kinds = Some [ Object ] });
        ("resourceId", { any with reference = Some "ResourceId" });
        ("timestamp", { any with kinds = Some [ String ] });
        ("type", { any with kinds = Some [ String ] });
        ("userId", { any with reference = Some "UserId" });
        ( "version",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
      ];
    held =
      Some
        [
          "id";
          "instrument";
          "metadata";
          "payload";
          "resourceId";
          "timestamp";
          "type";
          "userId";
          "version";
        ];
  }

let shape_573 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "access"; "refresh"; "clientId"; "tokenEndpoint" ];
    members =
      [
        ("access", { any with reference = Some "AccessToken" });
        ("clientId", { any with kinds = Some [ String ] });
        ("personKey", { any with kinds = Some [ String ] });
        ("refresh", { any with kinds = Some [ String ] });
        ("revocationEndpoint", { any with kinds = Some [ String ] });
        ("tokenEndpoint", { any with kinds = Some [ String ] });
      ];
    held =
      Some
        [
          "access";
          "clientId";
          "personKey";
          "refresh";
          "revocationEndpoint";
          "tokenEndpoint";
        ];
  }

let shape_574 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"text/plain\"";
          `Stringlit "\"text/markdown\"";
          `Stringlit "\"text/html\"";
          `Stringlit "\"text/css\"";
          `Stringlit "\"text/csv\"";
          `Stringlit "\"text/xml\"";
          `Stringlit "\"application/json\"";
          `Stringlit "\"application/xml\"";
          `Stringlit "\"application/yaml\"";
          `Stringlit "\"application/x-yaml\"";
          `Stringlit "\"application/pdf\"";
          `Stringlit "\"application/msword\"";
          `Stringlit
            "\"application/vnd.openxmlformats-officedocument.wordprocessingml.document\"";
          `Stringlit "\"application/vnd.ms-excel\"";
          `Stringlit
            "\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet\"";
          `Stringlit "\"application/vnd.ms-powerpoint\"";
          `Stringlit
            "\"application/vnd.openxmlformats-officedocument.presentationml.presentation\"";
          `Stringlit "\"application/zip\"";
          `Stringlit "\"application/gzip\"";
          `Stringlit "\"application/x-tar\"";
          `Stringlit "\"application/x-7z-compressed\"";
          `Stringlit "\"application/octet-stream\"";
          `Stringlit "\"application/wasm\"";
          `Stringlit "\"image/png\"";
          `Stringlit "\"image/jpeg\"";
          `Stringlit "\"image/gif\"";
          `Stringlit "\"image/webp\"";
          `Stringlit "\"image/svg+xml\"";
          `Stringlit "\"image/bmp\"";
          `Stringlit "\"image/tiff\"";
          `Stringlit "\"image/x-icon\"";
          `Stringlit "\"application/vnd.apple.drawing\"";
          `Stringlit "\"application/vnd.xynolog.anchored-text+json\"";
          `Stringlit "\"video/mp4\"";
          `Stringlit "\"video/mpeg\"";
          `Stringlit "\"video/webm\"";
          `Stringlit "\"video/ogg\"";
          `Stringlit "\"video/quicktime\"";
          `Stringlit "\"video/x-msvideo\"";
          `Stringlit "\"audio/mpeg\"";
          `Stringlit "\"audio/wav\"";
          `Stringlit "\"audio/ogg\"";
          `Stringlit "\"audio/webm\"";
          `Stringlit "\"audio/aac\"";
          `Stringlit "\"audio/flac\"";
          `Stringlit "\"audio/mp4\"";
          `Stringlit "\"text/javascript\"";
          `Stringlit "\"application/javascript\"";
          `Stringlit "\"text/x-typescript\"";
          `Stringlit "\"application/typescript\"";
          `Stringlit "\"text/x-python\"";
          `Stringlit "\"text/x-java\"";
          `Stringlit "\"text/x-c\"";
          `Stringlit "\"text/x-c++\"";
          `Stringlit "\"text/x-csharp\"";
          `Stringlit "\"text/x-go\"";
          `Stringlit "\"text/x-rust\"";
          `Stringlit "\"text/x-ruby\"";
          `Stringlit "\"text/x-php\"";
          `Stringlit "\"text/x-swift\"";
          `Stringlit "\"text/x-kotlin\"";
          `Stringlit "\"text/x-shell\"";
          `Stringlit "\"font/woff\"";
          `Stringlit "\"font/woff2\"";
          `Stringlit "\"font/ttf\"";
          `Stringlit "\"font/otf\"";
        ];
  }

let shape_575 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "value" ];
    members =
      [
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"SvgSelector\"" ];
          } );
        ("value", { any with kinds = Some [ String ] });
      ];
    held = Some [ "type"; "value" ];
  }

let shape_576 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"macos\"";
          `Stringlit "\"windows\"";
          `Stringlit "\"other\"";
        ];
  }

let shape_577 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          required = [ "verdict" ];
          members =
            [
              ( "verdict",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"gone\"" ];
                  all_of = [ { any with reference = Some "TabVerdict" } ];
                } );
            ];
          closed = Some [ "verdict" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "verdict"; "name" ];
          members =
            [
              ("mediaType", { any with kinds = Some [ String ] });
              ("name", { any with kinds = Some [ String ] });
              ( "verdict",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"ready\"" ];
                  all_of = [ { any with reference = Some "TabVerdict" } ];
                } );
            ];
          closed = Some [ "mediaType"; "name"; "verdict" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "verdict" ];
          members =
            [
              ( "verdict",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"unknown\"" ];
                  all_of = [ { any with reference = Some "TabVerdict" } ];
                } );
            ];
          closed = Some [ "verdict" ];
        };
      ];
    discriminator =
      Some ("verdict", [ ("gone", 0); ("ready", 1); ("unknown", 2) ]);
  }

let shape_578 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"gone\"";
          `Stringlit "\"ready\"";
          `Stringlit "\"unknown\"";
        ];
  }

let shape_579 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "description"; "examples" ];
    members =
      [
        ("description", { any with kinds = Some [ String ] });
        ( "examples",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("name", { any with kinds = Some [ String ] });
      ];
    held = Some [ "description"; "examples"; "name" ];
  }

let shape_580 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "id"; "name"; "description"; "domain"; "tags" ];
    members =
      [
        ("description", { any with kinds = Some [ String ] });
        ("domain", { any with kinds = Some [ String ] });
        ("id", { any with kinds = Some [ String ] });
        ("name", { any with kinds = Some [ String ] });
        ( "tags",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "TagCategory" };
          } );
      ];
    held = Some [ "description"; "domain"; "id"; "name"; "tags" ];
  }

let shape_581 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "schema" ];
    members = [ ("schema", { any with reference = Some "TagSchema" }) ];
    held = Some [ "schema" ];
  }

let shape_582 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "tagSchemas" ];
    members =
      [
        ( "tagSchemas",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "TagSchema" };
          } );
      ];
    closed = Some [ "tagSchemas" ];
  }

let shape_583 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "motivation"; "schemaId"; "categories" ];
    members =
      [
        ( "categories",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with kinds = Some [ String ] };
          } );
        ("language", { any with kinds = Some [ String ] });
        ( "motivation",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"tagging\"" ];
          } );
        ("schemaId", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("sourceLanguage", { any with kinds = Some [ String ] });
      ];
    closed =
      Some
        [ "categories"; "language"; "motivation"; "schemaId"; "sourceLanguage" ];
  }

let shape_584 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "kind" ];
    members =
      [
        ("kind", { any with reference = Some "KbPlacement" });
        ( "repo",
          {
            any with
            kinds = Some [ String ];
            pattern =
              Some
                [
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 46);
                        (48, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      None );
                  Step ([ (47, 47) ], 1, Some 1);
                  Step
                    ( [
                        (0, 8);
                        (14, 31);
                        (33, 46);
                        (48, 159);
                        (161, 5759);
                        (5761, 8191);
                        (8203, 8231);
                        (8234, 8238);
                        (8240, 8286);
                        (8288, 12287);
                        (12289, 65278);
                        (65280, 1114111);
                      ],
                      1,
                      None );
                ];
          } );
        ("root", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "kind"; "repo"; "root" ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          members =
            [
              ( "kind",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"local\"" ];
                } );
            ];
          held = Some [ "kind" ];
          not_all = [ [ "repo" ] ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "repo" ];
          members =
            [
              ( "kind",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"codespace\"" ];
                } );
            ];
          held = Some [ "kind" ];
          not_all = [ [ "root" ] ];
        };
      ];
  }

let shape_585 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "start"; "end" ];
    members =
      [
        ( "end",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "start",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"TextPositionSelector\"" ];
          } );
      ];
    held = Some [ "end"; "start"; "type" ];
  }

let shape_586 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "exact" ];
    members =
      [
        ("exact", { any with kinds = Some [ String ] });
        ("prefix", { any with kinds = Some [ String ] });
        ("suffix", { any with kinds = Some [ String ] });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"TextQuoteSelector\"" ];
          } );
      ];
    held = Some [ "exact"; "prefix"; "suffix"; "type" ];
  }

let shape_587 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "start"; "end"; "exact" ];
    members =
      [
        ( "end",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("exact", { any with kinds = Some [ String ] });
        ("prefix", { any with kinds = Some [ String ] });
        ( "start",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("suffix", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "end"; "exact"; "prefix"; "start"; "suffix" ];
  }

let shape_588 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "value" ];
    members =
      [
        ("format", { any with kinds = Some [ String ] });
        ("language", { any with kinds = Some [ String ] });
        ("purpose", { any with reference = Some "BodyPurpose" });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"TextualBody\"" ];
          } );
        ("value", { any with kinds = Some [ String ] });
      ];
    held = Some [ "format"; "language"; "purpose"; "type"; "value" ];
  }

let shape_589 () =
  {
    any with
    items = Some { any with reference = Some "ToolArgument" };
    values = Some { any with reference = Some "ToolArgument" };
    not_all =
      [
        [ "token" ];
        [ "cloneToken" ];
        [ "accessToken" ];
        [ "access_token" ];
        [ "refreshToken" ];
        [ "refresh_token" ];
        [ "apiKey" ];
        [ "api_key" ];
        [ "clientSecret" ];
        [ "client_secret" ];
        [ "secret" ];
        [ "password" ];
        [ "authorization" ];
        [ "Authorization" ];
        [ "x-api-key" ];
        [ "x-goog-api-key" ];
      ];
  }

let shape_590 () =
  {
    any with
    kinds = Some [ Object ];
    values = Some { any with reference = Some "ToolArgument" };
    not_all =
      [
        [ "token" ];
        [ "cloneToken" ];
        [ "accessToken" ];
        [ "access_token" ];
        [ "refreshToken" ];
        [ "refresh_token" ];
        [ "apiKey" ];
        [ "api_key" ];
        [ "clientSecret" ];
        [ "client_secret" ];
        [ "secret" ];
        [ "password" ];
        [ "authorization" ];
        [ "Authorization" ];
        [ "x-api-key" ];
        [ "x-goog-api-key" ];
      ];
  }

let shape_591 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "callId"; "tool"; "arguments" ];
    members =
      [
        ("arguments", { any with reference = Some "ToolArguments" });
        ("callId", { any with reference = Some "CallId" });
        ("tool", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "arguments"; "callId"; "tool" ];
  }

let shape_592 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "callId"; "tool"; "arguments" ];
    members =
      [
        ("arguments", { any with reference = Some "ToolArguments" });
        ("callId", { any with reference = Some "CallId" });
        ("result", { any with reference = Some "ToolCallResult" });
        ("tool", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "arguments"; "callId"; "result"; "tool" ];
  }

let shape_593 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"returned\"";
          `Stringlit "\"failed\"";
          `Stringlit "\"declined\"";
        ];
  }

let shape_594 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "outcome"; "told"; "by"; "returned" ];
    members =
      [
        ("by", { any with reference = Some "Agent" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("outcome", { any with reference = Some "ToolCallOutcome" });
        ("returned", { any with kinds = Some [ String ] });
        ("told", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "by"; "instrument"; "outcome"; "returned"; "told" ];
  }

let shape_595 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "calls"; "by"; "called" ];
    members =
      [
        ("by", { any with reference = Some "Agent" });
        ("called", { any with kinds = Some [ String ] });
        ( "calls",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with reference = Some "ToolCallMade" };
          } );
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("said", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "by"; "called"; "calls"; "instrument"; "said" ];
  }

let shape_596 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversationId"; "runId"; "callId"; "outcome"; "told" ];
    members =
      [
        ("callId", { any with reference = Some "CallId" });
        ("conversationId", { any with reference = Some "ConversationId" });
        ("outcome", { any with reference = Some "ToolCallOutcome" });
        ("runId", { any with reference = Some "RunId" });
        ("told", { any with kinds = Some [ String ] });
      ];
    held = Some [ "callId"; "conversationId"; "outcome"; "runId"; "told" ];
  }

let shape_597 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversationId"; "runId"; "calls" ];
    members =
      [
        ( "calls",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with reference = Some "ToolCall" };
          } );
        ("conversationId", { any with reference = Some "ConversationId" });
        ("runId", { any with reference = Some "RunId" });
        ("said", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    held = Some [ "calls"; "conversationId"; "runId"; "said" ];
  }

let shape_598 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "traceparent" ];
    members =
      [
        ( "traceparent",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ("tracestate", { any with kinds = Some [ String ]; min_length = Some 1 });
      ];
    closed = Some [ "traceparent"; "tracestate" ];
  }

let shape_599 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversationId"; "turnId"; "message" ];
    members =
      [
        ("conversationId", { any with reference = Some "ConversationId" });
        ("message", { any with reference = Some "ResourceAtChecksum" });
        ("priorTurnId", { any with reference = Some "TurnId" });
        ("runId", { any with reference = Some "RunId" });
        ("turnId", { any with reference = Some "TurnId" });
      ];
    held =
      Some [ "conversationId"; "message"; "priorTurnId"; "runId"; "turnId" ];
  }

let shape_600 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step
            ([ (45, 45); (48, 57); (65, 90); (95, 95); (97, 122) ], 1, Some 128);
        ];
  }

let shape_601 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "next"; "size"; "found"; "emitted"; "errors" ];
    members =
      [
        ( "emitted",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "errors",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "found",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "next",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "size",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "emitted"; "errors"; "found"; "next"; "size" ];
  }

let shape_602 () =
  {
    any with
    kinds = Some [ String ];
    enum =
      Some
        [
          `Stringlit "\"yield:created\"";
          `Stringlit "\"yield:cloned\"";
          `Stringlit "\"yield:updated\"";
          `Stringlit "\"yield:moved\"";
          `Stringlit "\"yield:turn-added\"";
          `Stringlit "\"yield:create\"";
          `Stringlit "\"yield:clone-persist\"";
          `Stringlit "\"yield:update\"";
          `Stringlit "\"yield:clone\"";
          `Stringlit "\"yield:clone-token-requested\"";
          `Stringlit "\"yield:clone-resource-requested\"";
          `Stringlit "\"yield:clone-create\"";
          `Stringlit "\"yield:create-ok\"";
          `Stringlit "\"yield:create-failed\"";
          `Stringlit "\"yield:clone-persist-ok\"";
          `Stringlit "\"yield:clone-persist-failed\"";
          `Stringlit "\"yield:update-ok\"";
          `Stringlit "\"yield:update-failed\"";
          `Stringlit "\"yield:clone-token-generated\"";
          `Stringlit "\"yield:clone-token-failed\"";
          `Stringlit "\"yield:clone-resource-result\"";
          `Stringlit "\"yield:clone-resource-failed\"";
          `Stringlit "\"yield:clone-created\"";
          `Stringlit "\"yield:clone-create-failed\"";
          `Stringlit "\"yield:add-turn\"";
          `Stringlit "\"yield:add-turn-ok\"";
          `Stringlit "\"yield:add-turn-failed\"";
          `Stringlit "\"mark:conversation-named\"";
          `Stringlit "\"mark:create-request\"";
          `Stringlit "\"mark:delete\"";
          `Stringlit "\"mark:update-body\"";
          `Stringlit "\"mark:archive\"";
          `Stringlit "\"mark:unarchive\"";
          `Stringlit "\"mark:update-entity-types\"";
          `Stringlit "\"mark:create-ok\"";
          `Stringlit "\"mark:create-failed\"";
          `Stringlit "\"mark:commit\"";
          `Stringlit "\"mark:commit-ok\"";
          `Stringlit "\"mark:commit-failed\"";
          `Stringlit "\"mark:delete-ok\"";
          `Stringlit "\"mark:delete-failed\"";
          `Stringlit "\"mark:archive-ok\"";
          `Stringlit "\"mark:archive-failed\"";
          `Stringlit "\"mark:unarchive-ok\"";
          `Stringlit "\"mark:unarchive-failed\"";
          `Stringlit "\"mark:update-entity-types-ok\"";
          `Stringlit "\"mark:update-entity-types-failed\"";
          `Stringlit "\"mark:name-conversation\"";
          `Stringlit "\"mark:name-conversation-ok\"";
          `Stringlit "\"mark:name-conversation-failed\"";
          `Stringlit "\"mark:body-update-failed\"";
          `Stringlit "\"mark:requested\"";
          `Stringlit "\"mark:submit\"";
          `Stringlit "\"mark:create-error\"";
          `Stringlit "\"mark:delete-error\"";
          `Stringlit "\"bind:body-error\"";
          `Stringlit "\"frame:entity-type-added\"";
          `Stringlit "\"frame:tag-schema-added\"";
          `Stringlit "\"frame:add-entity-type\"";
          `Stringlit "\"frame:add-tag-schema\"";
          `Stringlit "\"frame:entity-type-add-ok\"";
          `Stringlit "\"frame:entity-type-add-failed\"";
          `Stringlit "\"frame:tag-schema-add-ok\"";
          `Stringlit "\"frame:tag-schema-add-failed\"";
          `Stringlit "\"principal:profiled\"";
          `Stringlit "\"principal:profile\"";
          `Stringlit "\"bind:initiate\"";
          `Stringlit "\"bind:update-body\"";
          `Stringlit "\"bind:body-updated\"";
          `Stringlit "\"bind:body-update-failed\"";
          `Stringlit "\"match:search-requested\"";
          `Stringlit "\"match:search-results\"";
          `Stringlit "\"match:search-failed\"";
          `Stringlit "\"match:resources-requested\"";
          `Stringlit "\"match:resources-result\"";
          `Stringlit "\"match:resources-failed\"";
          `Stringlit "\"match:limits-requested\"";
          `Stringlit "\"match:limits-result\"";
          `Stringlit "\"match:limits-failed\"";
          `Stringlit "\"gather:requested\"";
          `Stringlit "\"gather:complete\"";
          `Stringlit "\"gather:failed\"";
          `Stringlit "\"gather:resource-requested\"";
          `Stringlit "\"gather:resource-complete\"";
          `Stringlit "\"gather:resource-failed\"";
          `Stringlit "\"gather:summary-requested\"";
          `Stringlit "\"gather:summary-result\"";
          `Stringlit "\"gather:summary-failed\"";
          `Stringlit "\"gather:referenced-by-requested\"";
          `Stringlit "\"gather:referenced-by-result\"";
          `Stringlit "\"gather:referenced-by-failed\"";
          `Stringlit "\"gather:limits-requested\"";
          `Stringlit "\"gather:limits-result\"";
          `Stringlit "\"gather:limits-failed\"";
          `Stringlit "\"browse:resource-requested\"";
          `Stringlit "\"browse:resource-result\"";
          `Stringlit "\"browse:resource-failed\"";
          `Stringlit "\"browse:resources-requested\"";
          `Stringlit "\"browse:resources-result\"";
          `Stringlit "\"browse:resources-failed\"";
          `Stringlit "\"browse:annotation-requested\"";
          `Stringlit "\"browse:annotation-result\"";
          `Stringlit "\"browse:annotation-failed\"";
          `Stringlit "\"browse:events-requested\"";
          `Stringlit "\"browse:events-result\"";
          `Stringlit "\"browse:events-failed\"";
          `Stringlit "\"browse:annotation-history-requested\"";
          `Stringlit "\"browse:annotation-history-result\"";
          `Stringlit "\"browse:annotation-history-failed\"";
          `Stringlit "\"browse:entity-types-requested\"";
          `Stringlit "\"browse:entity-types-result\"";
          `Stringlit "\"browse:entity-types-failed\"";
          `Stringlit "\"browse:tag-schemas-requested\"";
          `Stringlit "\"browse:tag-schemas-result\"";
          `Stringlit "\"browse:tag-schemas-failed\"";
          `Stringlit "\"browse:engines-requested\"";
          `Stringlit "\"browse:engines-result\"";
          `Stringlit "\"browse:engines-failed\"";
          `Stringlit "\"browse:profiles-requested\"";
          `Stringlit "\"browse:profiles-result\"";
          `Stringlit "\"browse:profiles-failed\"";
          `Stringlit "\"browse:kb-requested\"";
          `Stringlit "\"browse:kb-result\"";
          `Stringlit "\"browse:kb-failed\"";
          `Stringlit "\"browse:directory-requested\"";
          `Stringlit "\"browse:directory-result\"";
          `Stringlit "\"browse:directory-failed\"";
          `Stringlit "\"browse:conversations-requested\"";
          `Stringlit "\"browse:conversations-result\"";
          `Stringlit "\"browse:conversations-failed\"";
          `Stringlit "\"browse:click\"";
          `Stringlit "\"browse:resource-open\"";
          `Stringlit "\"browse:resource-viewed\"";
          `Stringlit "\"browse:entity-type-clicked\"";
          `Stringlit "\"panel:toggle\"";
          `Stringlit "\"panel:open\"";
          `Stringlit "\"panel:close\"";
          `Stringlit "\"shell:sidebar-toggle\"";
          `Stringlit "\"tabs:close\"";
          `Stringlit "\"tabs:reorder\"";
          `Stringlit "\"nav:link-clicked\"";
          `Stringlit "\"nav:push\"";
          `Stringlit "\"nav:external\"";
          `Stringlit "\"beckon:hover\"";
          `Stringlit "\"beckon:focus\"";
          `Stringlit "\"beckon:sparkle\"";
          `Stringlit "\"job:append\"";
          `Stringlit "\"job:append-ok\"";
          `Stringlit "\"job:append-failed\"";
          `Stringlit "\"job:report-progress\"";
          `Stringlit "\"job:checkpoint\"";
          `Stringlit "\"job:announce\"";
          `Stringlit "\"job:status-requested\"";
          `Stringlit "\"job:list-requested\"";
          `Stringlit "\"job:create\"";
          `Stringlit "\"job:ask\"";
          `Stringlit "\"job:take\"";
          `Stringlit "\"job:claim\"";
          `Stringlit "\"job:settle\"";
          `Stringlit "\"job:cancel-requested\"";
          `Stringlit "\"job:register-workers\"";
          `Stringlit "\"job:workers-requested\"";
          `Stringlit "\"job:status-result\"";
          `Stringlit "\"job:status-failed\"";
          `Stringlit "\"job:list-result\"";
          `Stringlit "\"job:list-failed\"";
          `Stringlit "\"job:created\"";
          `Stringlit "\"job:create-failed\"";
          `Stringlit "\"job:ask-ok\"";
          `Stringlit "\"job:ask-failed\"";
          `Stringlit "\"job:take-ok\"";
          `Stringlit "\"job:take-failed\"";
          `Stringlit "\"job:claimed\"";
          `Stringlit "\"job:claim-failed\"";
          `Stringlit "\"job:settle-ok\"";
          `Stringlit "\"job:settle-failed\"";
          `Stringlit "\"job:cancel-ok\"";
          `Stringlit "\"job:cancel-failed\"";
          `Stringlit "\"job:register-workers-ok\"";
          `Stringlit "\"job:register-workers-failed\"";
          `Stringlit "\"job:workers-result\"";
          `Stringlit "\"job:workers-failed\"";
          `Stringlit "\"conversation:run-started\"";
          `Stringlit "\"conversation:tools-called\"";
          `Stringlit "\"conversation:tool-returned\"";
          `Stringlit "\"conversation:run-ended\"";
          `Stringlit "\"conversation:start-run\"";
          `Stringlit "\"conversation:start-run-ok\"";
          `Stringlit "\"conversation:start-run-failed\"";
          `Stringlit "\"conversation:call-tools\"";
          `Stringlit "\"conversation:call-tools-ok\"";
          `Stringlit "\"conversation:call-tools-failed\"";
          `Stringlit "\"conversation:return-tool\"";
          `Stringlit "\"conversation:return-tool-ok\"";
          `Stringlit "\"conversation:return-tool-failed\"";
          `Stringlit "\"conversation:end-run\"";
          `Stringlit "\"conversation:end-run-ok\"";
          `Stringlit "\"conversation:end-run-failed\"";
          `Stringlit "\"weave:applied\"";
          `Stringlit "\"smelt:settled\"";
          `Stringlit "\"weave:rebuild\"";
          `Stringlit "\"weave:rebuild-ok\"";
          `Stringlit "\"weave:rebuild-failed\"";
          `Stringlit "\"settings:theme-changed\"";
          `Stringlit "\"settings:line-numbers-toggled\"";
          `Stringlit "\"settings:locale-changed\"";
          `Stringlit "\"settings:hover-delay-changed\"";
          `Stringlit "\"bus:resume-gap\"";
          `Stringlit "\"session:joined\"";
          `Stringlit "\"session:left\"";
        ];
  }

let shape_603 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "operations" ];
    members =
      [
        ( "operations",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with reference = Some "BodyOperation" };
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "operations"; "resourceId" ];
  }

let shape_604 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          required = [ "phase" ];
          members =
            [
              ( "phase",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"started\"" ];
                } );
              ( "totalBytes",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "0";
                  maximum = Some "9007199254740991";
                } );
            ];
          closed = Some [ "phase"; "totalBytes" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "phase"; "bytesUploaded" ];
          members =
            [
              ( "bytesUploaded",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "0";
                  maximum = Some "9007199254740991";
                } );
              ( "phase",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"progress\"" ];
                } );
              ( "totalBytes",
                {
                  any with
                  kinds = Some [ Integer ];
                  minimum = Some "0";
                  maximum = Some "9007199254740991";
                } );
            ];
          closed = Some [ "bytesUploaded"; "phase"; "totalBytes" ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "phase"; "resourceId" ];
          members =
            [
              ( "phase",
                {
                  any with
                  kinds = Some [ String ];
                  enum = Some [ `Stringlit "\"finished\"" ];
                } );
              ("resourceId", { any with reference = Some "ResourceId" });
            ];
          closed = Some [ "phase"; "resourceId" ];
        };
      ];
    discriminator =
      Some ("phase", [ ("started", 0); ("progress", 1); ("finished", 2) ]);
  }

let shape_605 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [ "requestId"; "verificationUri"; "userCode"; "expiresInSeconds" ];
    members =
      [
        ( "expiresInSeconds",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("requestId", { any with reference = Some "RequestId" });
        ("userCode", { any with kinds = Some [ String ] });
        ("verificationUri", { any with kinds = Some [ String ] });
        ("verificationUriComplete", { any with kinds = Some [ String ] });
      ];
    closed =
      Some
        [
          "expiresInSeconds";
          "requestId";
          "userCode";
          "verificationUri";
          "verificationUriComplete";
        ];
  }

let shape_606 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step ([ (100, 100) ], 1, Some 1);
          Step ([ (105, 105) ], 1, Some 1);
          Step ([ (100, 100) ], 1, Some 1);
          Step ([ (58, 58) ], 1, Some 1);
          Step
            ( [
                (0, 8);
                (14, 31);
                (33, 159);
                (161, 5759);
                (5761, 8191);
                (8203, 8231);
                (8234, 8238);
                (8240, 8286);
                (8288, 12287);
                (12289, 65278);
                (65280, 1114111);
              ],
              1,
              None );
        ];
  }

let shape_607 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "did"; "email"; "name"; "image"; "domain" ];
    members =
      [
        ("did", { any with reference = Some "UserId" });
        ("domain", { any with kinds = Some [ String ] });
        ("email", { any with kinds = Some [ String; Null ] });
        ("image", { any with kinds = Some [ String; Null ] });
        ("name", { any with kinds = Some [ String; Null ] });
      ];
    held = Some [ "did"; "domain"; "email"; "image"; "name" ];
  }

let shape_608 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "kind"; "metadata"; "spec" ];
    members =
      [
        ("apiVersion", { any with reference = Some "StackApiVersion" });
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"VectorStore\"" ];
          } );
        ("metadata", { any with reference = Some "Metadata" });
        ( "spec",
          {
            any with
            kinds = Some [ Object ];
            required = [ "type"; "image"; "resources"; "port" ];
            members =
              [
                ("image", { any with reference = Some "Image" });
                ( "port",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "65535";
                  } );
                ("resources", { any with reference = Some "Resources" });
                ( "type",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
              ];
            closed = Some [ "image"; "port"; "resources"; "type" ];
          } );
      ];
    closed = Some [ "apiVersion"; "kind"; "metadata"; "spec" ];
  }

let shape_609 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "QdrantVectorsConfig" };
        { any with reference = Some "MemoryVectorsConfig" };
      ];
    discriminator = Some ("type", [ ("qdrant", 0); ("memory", 1) ]);
  }

let shape_610 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "type"; "model"; "endpoint"; "apiKeyEnv" ];
    members =
      [
        ("apiKeyEnv", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("endpoint", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("model", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "type",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"voyage\"" ];
          } );
      ];
    closed = Some [ "apiKeyEnv"; "endpoint"; "model"; "type" ];
  }

let shape_611 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "sequenceNumber" ];
    members =
      [
        ("resourceId", { any with reference = Some "ResourceId" });
        ( "sequenceNumber",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "9007199254740991";
          } );
      ];
    held = Some [ "resourceId"; "sequenceNumber" ];
  }

let shape_612 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    held = Some [ "_userId"; "resourceId" ];
  }

let shape_613 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "kb";
        "gatewayUrl";
        "identity";
        "archivist";
        "graph";
        "cursorsPath";
        "port";
        "logLevel";
        "logFormat";
      ];
    members =
      [
        ("archivist", { any with reference = Some "ServiceAddress" });
        ("cursorsPath", { any with reference = Some "CursorsPath" });
        ("gatewayUrl", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("graph", { any with reference = Some "GraphConfig" });
        ("identity", { any with reference = Some "ServiceIdentity" });
        ("kb", { any with reference = Some "KbIdentity" });
        ("logFormat", { any with reference = Some "LogFormat" });
        ("logLevel", { any with reference = Some "LogLevel" });
        ( "port",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "65535";
          } );
      ];
    closed =
      Some
        [
          "archivist";
          "cursorsPath";
          "gatewayUrl";
          "graph";
          "identity";
          "kb";
          "logFormat";
          "logLevel";
          "port";
        ];
  }

let shape_614 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "status"; "kb"; "following"; "reconcile" ];
    members =
      [
        ("following", { any with reference = Some "FollowerFollowing" });
        ("kb", { any with reference = Some "KbDid" });
        ( "reconcile",
          {
            any with
            kinds = Some [ Object ];
            required = [ "phase" ];
            members =
              [
                ("error", { any with kinds = Some [ String ] });
                ( "phase",
                  {
                    any with
                    kinds = Some [ String ];
                    enum =
                      Some
                        [
                          `Stringlit "\"pending\"";
                          `Stringlit "\"running\"";
                          `Stringlit "\"done\"";
                          `Stringlit "\"failed\"";
                        ];
                  } );
                ( "summary",
                  {
                    any with
                    kinds = Some [ Object ];
                    required =
                      [
                        "resourcesChecked";
                        "conversationsChecked";
                        "divergent";
                        "healed";
                        "healFailures";
                        "orphaned";
                      ];
                    members =
                      [
                        ( "conversationsChecked",
                          {
                            any with
                            kinds = Some [ Integer ];
                            minimum = Some "0";
                            maximum = Some "9007199254740991";
                          } );
                        ( "divergent",
                          {
                            any with
                            kinds = Some [ Integer ];
                            minimum = Some "0";
                            maximum = Some "9007199254740991";
                          } );
                        ( "healFailures",
                          {
                            any with
                            kinds = Some [ Integer ];
                            minimum = Some "0";
                            maximum = Some "9007199254740991";
                          } );
                        ( "healed",
                          {
                            any with
                            kinds = Some [ Integer ];
                            minimum = Some "0";
                            maximum = Some "9007199254740991";
                          } );
                        ( "orphaned",
                          {
                            any with
                            kinds = Some [ Integer ];
                            minimum = Some "0";
                            maximum = Some "9007199254740991";
                          } );
                        ( "resourcesChecked",
                          {
                            any with
                            kinds = Some [ Integer ];
                            minimum = Some "0";
                            maximum = Some "9007199254740991";
                          } );
                      ];
                    closed =
                      Some
                        [
                          "conversationsChecked";
                          "divergent";
                          "healFailures";
                          "healed";
                          "orphaned";
                          "resourcesChecked";
                        ];
                  } );
              ];
            closed = Some [ "error"; "phase"; "summary" ];
          } );
        ( "status",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"ok\"" ];
          } );
      ];
    closed = Some [ "following"; "kb"; "reconcile"; "status" ];
  }

let shape_615 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobId"; "type"; "since" ];
    members =
      [
        ("jobId", { any with reference = Some "JobId" });
        ("since", { any with kinds = Some [ String ] });
        ("type", { any with reference = Some "JobType" });
      ];
    closed = Some [ "jobId"; "since"; "type" ];
  }

let shape_616 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [ "knowledgeBases"; "modelCatalogue"; "port"; "logLevel"; "logFormat" ];
    members =
      [
        ( "knowledgeBases",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some { any with reference = Some "WorkerKnowledgeBaseConfig" };
          } );
        ("logFormat", { any with reference = Some "LogFormat" });
        ("logLevel", { any with reference = Some "LogLevel" });
        ( "modelCatalogue",
          { any with kinds = Some [ String ]; min_length = Some 1 } );
        ( "port",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "1";
            maximum = Some "65535";
          } );
      ];
    closed =
      Some
        [ "knowledgeBases"; "logFormat"; "logLevel"; "modelCatalogue"; "port" ];
  }

let shape_617 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "WorkerModelEngineConfig" };
        { any with reference = Some "WorkerReaderEngineConfig" };
      ];
  }

let shape_618 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "jobs";
        "lastQueuedEventAt";
        "lastClaimAt";
        "lastFinishedAt";
        "lastActivityAt";
        "activeJob";
        "jobsCompleted";
      ];
    members =
      [
        ( "activeJob",
          {
            any with
            kinds = Some [ Object; Null ];
            variants =
              [
                { any with kinds = Some [ Null ] };
                { any with reference = Some "WorkerActiveJob" };
              ];
          } );
        ("engine", { any with reference = Some "Engine" });
        ( "jobs",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with reference = Some "JobFilter" };
          } );
        ( "jobsCompleted",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("lastActivityAt", { any with kinds = Some [ String; Null ] });
        ("lastClaimAt", { any with kinds = Some [ String; Null ] });
        ("lastFinishedAt", { any with kinds = Some [ String; Null ] });
        ("lastQueuedEventAt", { any with kinds = Some [ String; Null ] });
      ];
    closed =
      Some
        [
          "activeJob";
          "engine";
          "jobs";
          "jobsCompleted";
          "lastActivityAt";
          "lastClaimAt";
          "lastFinishedAt";
          "lastQueuedEventAt";
        ];
  }

let shape_619 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "status"; "knowledgeBases" ];
    members =
      [
        ( "knowledgeBases",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items =
              Some { any with reference = Some "WorkerKnowledgeBaseHealth" };
          } );
        ( "status",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"ok\"" ];
          } );
      ];
    closed = Some [ "knowledgeBases"; "status" ];
  }

let shape_620 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "did"; "on"; "jobs" ];
    members =
      [
        ("did", { any with reference = Some "KbDid" });
        ("jobs", { any with reference = Some "JobEngines" });
        ("on", { any with kinds = Some [ Boolean ] });
        ("root", { any with kinds = Some [ String ] });
      ];
    closed = Some [ "did"; "jobs"; "on"; "root" ];
  }

let shape_621 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "domain"; "gatewayUrl"; "identity"; "engines" ];
    members =
      [
        ("domain", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "engines",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with reference = Some "WorkerEngineConfig" };
          } );
        ("gatewayUrl", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "identity",
          {
            any with
            kinds = Some [ Object ];
            required = [ "issuer"; "clientId" ];
            members =
              [
                ( "clientId",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
                ( "issuer",
                  { any with kinds = Some [ String ]; min_length = Some 1 } );
              ];
            closed = Some [ "clientId"; "issuer" ];
          } );
      ];
    closed = Some [ "domain"; "engines"; "gatewayUrl"; "identity" ];
  }

let shape_622 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "domain"; "state" ];
    members =
      [
        ("did", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("domain", { any with kinds = Some [ String ]; min_length = Some 1 });
        ( "engines",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with reference = Some "WorkerEngineHealth" };
          } );
        ( "state",
          {
            any with
            kinds = Some [ String ];
            enum =
              Some
                [
                  `Stringlit "\"starting\"";
                  `Stringlit "\"working\"";
                  `Stringlit "\"refused\"";
                ];
          } );
      ];
    closed = Some [ "did"; "domain"; "engines"; "state" ];
  }

let shape_623 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "engine"; "jobs"; "baseUrl" ];
    members =
      [
        ("apiKeyEnv", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("baseUrl", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("engine", { any with reference = Some "Engine" });
        ( "jobs",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with reference = Some "JobFilter" };
          } );
      ];
    closed = Some [ "apiKeyEnv"; "baseUrl"; "engine"; "jobs" ];
  }

let shape_624 () =
  {
    any with
    kinds = Some [ String ];
    pattern =
      Some
        [
          Step ([ (48, 57); (97, 122) ], 1, Some 1);
          Group
            ( [
                [
                  Step ([ (45, 45); (48, 57); (97, 122) ], 0, Some 38);
                  Step ([ (48, 57); (97, 122) ], 1, Some 1);
                ];
              ],
              0,
              Some 1 );
        ];
  }

let shape_625 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "kind"; "metadata"; "spec" ];
    members =
      [
        ("apiVersion", { any with reference = Some "StackApiVersion" });
        ( "kind",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"WorkerPool\"" ];
          } );
        ("metadata", { any with reference = Some "Metadata" });
        ( "spec",
          {
            any with
            kinds = Some [ Object ];
            required = [ "logLevel"; "worker" ];
            members =
              [
                ("logLevel", { any with reference = Some "LogLevel" });
                ( "worker",
                  {
                    any with
                    kinds = Some [ Object ];
                    required = [ "image"; "resources" ];
                    members =
                      [
                        ("image", { any with reference = Some "Image" });
                        ("resources", { any with reference = Some "Resources" });
                      ];
                    closed = Some [ "image"; "resources" ];
                  } );
                ( "workers",
                  {
                    any with
                    kinds = Some [ Array ];
                    min_items = Some 1;
                    items =
                      Some
                        {
                          any with
                          kinds = Some [ Object ];
                          required = [ "name"; "providers"; "jobs" ];
                          members =
                            [
                              ( "jobs",
                                { any with reference = Some "JobEngines" } );
                              ( "name",
                                { any with reference = Some "WorkerName" } );
                              ( "providers",
                                {
                                  any with
                                  kinds = Some [ Object ];
                                  values =
                                    Some
                                      { any with reference = Some "Provider" };
                                  min_members = Some 1;
                                  names =
                                    Some
                                      {
                                        any with
                                        reference = Some "InferenceProvider";
                                      };
                                } );
                            ];
                          closed = Some [ "jobs"; "name"; "providers" ];
                        };
                  } );
              ];
            closed = Some [ "logLevel"; "worker"; "workers" ];
          } );
      ];
    closed = Some [ "apiVersion"; "kind"; "metadata"; "spec" ];
  }

let shape_626 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "reads" ];
    members =
      [
        ( "reads",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            items = Some { any with reference = Some "DerivedTextMediaType" };
          } );
      ];
    closed = Some [ "reads" ];
  }

let shape_627 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "lastQueuedEventAt";
        "lastClaimAt";
        "lastFinishedAt";
        "lastActivityAt";
        "activeJob";
        "jobsCompleted";
      ];
    members =
      [
        ( "activeJob",
          {
            any with
            kinds = Some [ Object; Null ];
            variants =
              [
                { any with kinds = Some [ Null ] };
                { any with reference = Some "WorkerActiveJob" };
              ];
          } );
        ( "jobsCompleted",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("lastActivityAt", { any with kinds = Some [ String; Null ] });
        ("lastClaimAt", { any with kinds = Some [ String; Null ] });
        ("lastFinishedAt", { any with kinds = Some [ String; Null ] });
        ("lastQueuedEventAt", { any with kinds = Some [ String; Null ] });
      ];
    closed =
      Some
        [
          "activeJob";
          "jobsCompleted";
          "lastActivityAt";
          "lastClaimAt";
          "lastFinishedAt";
          "lastQueuedEventAt";
        ];
  }

let shape_628 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "name"; "inference" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ( "inference",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"anthropic\""; `Stringlit "\"ollama\"" ];
          } );
        ("model", { any with kinds = Some [ String ]; min_length = Some 1 });
        ("name", { any with reference = Some "WorkerName" });
      ];
    closed = Some [ "apiVersion"; "inference"; "model"; "name" ];
  }

let shape_629 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "name"; "target" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("name", { any with reference = Some "WorkerName" });
        ("target", { any with reference = Some "LocalTarget" });
      ];
    closed = Some [ "apiVersion"; "name"; "target" ];
  }

let shape_630 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion" ];
    members = [ ("apiVersion", { any with reference = Some "ApiVersion" }) ];
    closed = Some [ "apiVersion" ];
  }

let shape_631 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "workers" ];
    members =
      [
        ( "workers",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with reference = Some "MachineWorker" };
          } );
      ];
    closed = Some [ "workers" ];
  }

let shape_632 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "name" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("name", { any with reference = Some "WorkerName" });
      ];
    closed = Some [ "apiVersion"; "name" ];
  }

let shape_633 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "apiVersion"; "name"; "target" ];
    members =
      [
        ("apiVersion", { any with reference = Some "ApiVersion" });
        ("name", { any with reference = Some "WorkerName" });
        ("target", { any with reference = Some "LocalTarget" });
      ];
    closed = Some [ "apiVersion"; "name"; "target" ];
  }

let shape_634 () =
  {
    any with
    kinds = Some [ Object ];
    members =
      [
        ( "ledger",
          {
            any with
            kinds = Some [ Object ];
            required = [ "claims"; "capacity" ];
            members =
              [
                ( "capacity",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "1";
                    maximum = Some "9007199254740991";
                  } );
                ( "claims",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "0";
                    maximum = Some "9007199254740991";
                  } );
              ];
            closed = Some [ "capacity"; "claims" ];
          } );
        ( "queue",
          {
            any with
            kinds = Some [ Object ];
            required = [ "pending"; "running" ];
            members =
              [
                ( "completed",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "0";
                    maximum = Some "9007199254740991";
                  } );
                ( "failed",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "0";
                    maximum = Some "9007199254740991";
                  } );
                ( "pending",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "0";
                    maximum = Some "9007199254740991";
                  } );
                ( "running",
                  {
                    any with
                    kinds = Some [ Integer ];
                    minimum = Some "0";
                    maximum = Some "9007199254740991";
                  } );
              ];
            closed = Some [ "completed"; "failed"; "pending"; "running" ];
          } );
      ];
    closed = Some [ "ledger"; "queue" ];
  }

let shape_635 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "conversationId"; "turnId"; "resourceId" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("conversationId", { any with reference = Some "ConversationId" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("priorTurnId", { any with reference = Some "TurnId" });
        ("resourceId", { any with reference = Some "ResourceId" });
        ("runId", { any with reference = Some "RunId" });
        ("turnId", { any with reference = Some "TurnId" });
      ];
    held =
      Some
        [
          "_userId";
          "conversationId";
          "instrument";
          "priorTurnId";
          "resourceId";
          "runId";
          "turnId";
        ];
  }

let shape_636 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [ "token"; "name"; "storageUri"; "contentChecksum"; "byteSize"; "format" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("archiveOriginal", { any with kinds = Some [ Boolean ] });
        ( "byteSize",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("contentChecksum", { any with kinds = Some [ String ] });
        ("format", { any with reference = Some "ContentFormat" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ( "name",
          {
            any with
            kinds = Some [ String ];
            min_length = Some 1;
            max_length = Some 1024;
          } );
        ("storageUri", { any with kinds = Some [ String ] });
        ("token", { any with kinds = Some [ String ] });
      ];
    held =
      Some
        [
          "_userId";
          "archiveOriginal";
          "byteSize";
          "contentChecksum";
          "format";
          "instrument";
          "name";
          "storageUri";
          "token";
        ];
  }

let shape_637 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members = [ ("response", { any with reference = Some "YieldedResource" }) ];
    held = Some [ "response" ];
  }

let shape_638 () =
  {
    any with
    kinds = Some [ Object ];
    required =
      [
        "name";
        "storageUri";
        "contentChecksum";
        "byteSize";
        "format";
        "parentResourceId";
      ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "byteSize",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("contentChecksum", { any with kinds = Some [ String ] });
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("format", { any with reference = Some "ContentFormat" });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("language", { any with kinds = Some [ String ] });
        ( "name",
          {
            any with
            kinds = Some [ String ];
            min_length = Some 1;
            max_length = Some 1024;
          } );
        ("parentResourceId", { any with reference = Some "ResourceId" });
        ("storageUri", { any with kinds = Some [ String ] });
      ];
    held =
      Some
        [
          "_userId";
          "byteSize";
          "contentChecksum";
          "entityTypes";
          "format";
          "instrument";
          "language";
          "name";
          "parentResourceId";
          "storageUri";
        ];
  }

let shape_639 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members = [ ("response", { any with reference = Some "YieldedResource" }) ];
    held = Some [ "response" ];
  }

let shape_640 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "token" ];
    members = [ ("token", { any with kinds = Some [ String ] }) ];
    held = Some [ "token" ];
  }

let shape_641 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId" ];
    members = [ ("resourceId", { any with reference = Some "ResourceId" }) ];
    held = Some [ "resourceId" ];
  }

let shape_642 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "name"; "storageUri"; "contentChecksum"; "byteSize"; "format" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ("attempt", { any with reference = Some "JobAttempt" });
        ( "byteSize",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("contentChecksum", { any with kinds = Some [ String ] });
        ( "entityTypes",
          {
            any with
            kinds = Some [ Array ];
            items = Some { any with kinds = Some [ String ] };
          } );
        ("format", { any with reference = Some "ContentFormat" });
        ( "generatedFrom",
          {
            any with
            kinds = Some [ Object ];
            members =
              [
                ("annotationId", { any with reference = Some "AnnotationId" });
                ("resourceId", { any with reference = Some "ResourceId" });
              ];
            held = Some [ "annotationId"; "resourceId" ];
          } );
        ("generationPrompt", { any with kinds = Some [ String ] });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("isDraft", { any with kinds = Some [ Boolean ] });
        ("jobId", { any with reference = Some "JobId" });
        ("language", { any with kinds = Some [ String ] });
        ( "name",
          {
            any with
            kinds = Some [ String ];
            min_length = Some 1;
            max_length = Some 1024;
          } );
        ("originatedFrom", { any with reference = Some "ResourceOrigin" });
        ("storageUri", { any with kinds = Some [ String ] });
      ];
    held =
      Some
        [
          "_userId";
          "attempt";
          "byteSize";
          "contentChecksum";
          "entityTypes";
          "format";
          "generatedFrom";
          "generationPrompt";
          "instrument";
          "isDraft";
          "jobId";
          "language";
          "name";
          "originatedFrom";
          "storageUri";
        ];
  }

let shape_643 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members = [ ("response", { any with reference = Some "YieldedResource" }) ];
    held = Some [ "response" ];
  }

let shape_644 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobType"; "params" ];
    members =
      [
        ( "jobType",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"yield\"" ];
          } );
        ("params", { any with reference = Some "YieldJobParams" });
        ("resourceId", { any with reference = Some "ResourceId" });
      ];
    closed = Some [ "jobType"; "params"; "resourceId" ];
    variants =
      [
        {
          any with
          kinds = Some [ Object ];
          members =
            [
              ( "params",
                {
                  any with
                  kinds = Some [ Object ];
                  members =
                    [
                      ( "yields",
                        {
                          any with
                          kinds = Some [ String ];
                          enum = Some [ `Stringlit "\"resource\"" ];
                        } );
                    ];
                  held = Some [ "yields" ];
                } );
            ];
          held = Some [ "params" ];
          not_all = [ [ "resourceId" ] ];
        };
        {
          any with
          kinds = Some [ Object ];
          required = [ "resourceId" ];
          members =
            [
              ( "params",
                {
                  any with
                  kinds = Some [ Object ];
                  members =
                    [
                      ( "yields",
                        {
                          any with
                          kinds = Some [ String ];
                          enum = Some [ `Stringlit "\"anchored-text\"" ];
                        } );
                    ];
                  held = Some [ "yields" ];
                } );
            ];
          held = Some [ "params" ];
        };
      ];
  }

let shape_645 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "truncated"; "citations"; "citationsDropped" ];
    members =
      [
        ( "citations",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ( "citationsDropped",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("truncated", { any with kinds = Some [ Boolean ] });
      ];
    closed = Some [ "citations"; "citationsDropped"; "truncated" ];
  }

let shape_646 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "jobType"; "params" ];
    members =
      [
        ( "jobType",
          {
            any with
            kinds = Some [ String ];
            enum = Some [ `Stringlit "\"yield\"" ];
          } );
        ( "params",
          {
            any with
            kinds = Some [ Object ];
            required = [ "yields" ];
            members =
              [
                ( "mediaType",
                  { any with reference = Some "DerivedTextMediaType" } );
                ("yields", { any with reference = Some "JobYield" });
              ];
            closed = Some [ "mediaType"; "yields" ];
            variants =
              [
                {
                  any with
                  kinds = Some [ Object ];
                  members =
                    [
                      ( "yields",
                        {
                          any with
                          kinds = Some [ String ];
                          enum = Some [ `Stringlit "\"resource\"" ];
                        } );
                    ];
                  held = Some [ "yields" ];
                  not_all = [ [ "mediaType" ] ];
                };
                {
                  any with
                  kinds = Some [ Object ];
                  required = [ "mediaType" ];
                  members =
                    [
                      ( "yields",
                        {
                          any with
                          kinds = Some [ String ];
                          enum = Some [ `Stringlit "\"anchored-text\"" ];
                        } );
                    ];
                  held = Some [ "yields" ];
                };
              ];
          } );
      ];
    closed = Some [ "jobType"; "params" ];
  }

let shape_647 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "GenerationJobParams" };
        { any with reference = Some "AnchoredTextJobParams" };
      ];
    discriminator = Some ("yields", [ ("resource", 0); ("anchored-text", 1) ]);
  }

let shape_648 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "GenerationJobRequest" };
        { any with reference = Some "AnchoredTextJobParams" };
      ];
    discriminator = Some ("yields", [ ("resource", 0); ("anchored-text", 1) ]);
  }

let shape_649 () =
  {
    any with
    kinds = Some [ Object ];
    variants =
      [
        { any with reference = Some "YieldJobDone" };
        { any with reference = Some "AnchoredTextJobDone" };
        { any with reference = Some "JobDeclined" };
      ];
  }

let shape_650 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId"; "storageUri"; "contentChecksum"; "byteSize" ];
    members =
      [
        ("_userId", { any with reference = Some "UserId" });
        ( "byteSize",
          {
            any with
            kinds = Some [ Integer ];
            minimum = Some "0";
            maximum = Some "9007199254740991";
          } );
        ("contentChecksum", { any with kinds = Some [ String ] });
        ( "instrument",
          {
            any with
            kinds = Some [ Array ];
            min_items = Some 1;
            max_items = Some 16;
            items = Some { any with reference = Some "Instrument" };
          } );
        ("resourceId", { any with reference = Some "ResourceId" });
        ("storageUri", { any with kinds = Some [ String ] });
      ];
    held =
      Some
        [
          "_userId";
          "byteSize";
          "contentChecksum";
          "instrument";
          "resourceId";
          "storageUri";
        ];
  }

let shape_651 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "response" ];
    members = [ ("response", { any with reference = Some "YieldedResource" }) ];
    held = Some [ "response" ];
  }

let shape_652 () =
  {
    any with
    kinds = Some [ Object ];
    required = [ "resourceId" ];
    members = [ ("resourceId", { any with reference = Some "ResourceId" }) ];
    held = Some [ "resourceId" ];
  }

let all =
  [
    ("AboutParams", shape_0);
    ("AboutResult", shape_1);
    ("AccessToken", shape_2);
    ("AddRepresentationResponse", shape_3);
    ("AddedRepresentationRole", shape_4);
    ("Agent", shape_5);
    ("AgentPerson", shape_6);
    ("AgentSoftware", shape_7);
    ("AnchorMethod", shape_8);
    ("AnchorRect", shape_9);
    ("AnchoredText", shape_10);
    ("AnchoredTextAbsent", shape_11);
    ("AnchoredTextAnswer", shape_12);
    ("AnchoredTextFields", shape_13);
    ("AnchoredTextJobDone", shape_14);
    ("AnchoredTextJobParams", shape_15);
    ("AnchoredTextMade", shape_16);
    ("AnchoredTextUpload", shape_17);
    ("Annotation", shape_18);
    ("AnnotationAddedPayload", shape_19);
    ("AnnotationBodies", shape_20);
    ("AnnotationBody", shape_21);
    ("AnnotationBodyUpdatedPayload", shape_22);
    ("AnnotationId", shape_23);
    ("AnnotationReference", shape_24);
    ("AnnotationRemovedPayload", shape_25);
    ("AnnotationSelector", shape_26);
    ("AnnotationTarget", shape_27);
    ("AnnotationsMade", shape_28);
    ("ApiVersion", shape_29);
    ("ArchivistConfig", shape_30);
    ("ArchivistEngines", shape_31);
    ("ArchivistEventsResponse", shape_32);
    ("ArchivistHealth", shape_33);
    ("ArchivistStream", shape_34);
    ("ArchivistStreamName", shape_35);
    ("ArchivistStreamsResponse", shape_36);
    ("AssessingJobParams", shape_37);
    ("AssignedJobAppend", shape_38);
    ("AttributedEvent", shape_39);
    ("AuthLoginParams", shape_40);
    ("AuthLoginResult", shape_41);
    ("AuthLogoutParams", shape_42);
    ("AuthLogoutResult", shape_43);
    ("BeckonFocusEvent", shape_44);
    ("BeckonHoverEvent", shape_45);
    ("BeckonSparkleEvent", shape_46);
    ("BeginAuthorizationOptions", shape_47);
    ("Binary", shape_48);
    ("BindBodyOperation", shape_49);
    ("BindBodyUpdated", shape_50);
    ("BindInitiateCommand", shape_51);
    ("BindUpdateBodyCommand", shape_52);
    ("BodyOperation", shape_53);
    ("BodyOperationAdd", shape_54);
    ("BodyOperationRemove", shape_55);
    ("BodyOperationReplace", shape_56);
    ("BodyPurpose", shape_57);
    ("BrowseAnnotationHistoryRequest", shape_58);
    ("BrowseAnnotationHistoryResult", shape_59);
    ("BrowseAnnotationRequest", shape_60);
    ("BrowseAnnotationResult", shape_61);
    ("BrowseClickEvent", shape_62);
    ("BrowseConversationsRequest", shape_63);
    ("BrowseConversationsResult", shape_64);
    ("BrowseDirectoryFailed", shape_65);
    ("BrowseDirectoryRequest", shape_66);
    ("BrowseDirectoryResult", shape_67);
    ("BrowseDirectoryResultResponse", shape_68);
    ("BrowseEnginesRequest", shape_69);
    ("BrowseEnginesResult", shape_70);
    ("BrowseEntityTypeClickedEvent", shape_71);
    ("BrowseEntityTypesRequest", shape_72);
    ("BrowseEntityTypesResult", shape_73);
    ("BrowseEventsRequest", shape_74);
    ("BrowseEventsResult", shape_75);
    ("BrowseExternalNavigateEvent", shape_76);
    ("BrowseKbRequest", shape_77);
    ("BrowseKbResult", shape_78);
    ("BrowseLinkClickedEvent", shape_79);
    ("BrowsePanelOpenEvent", shape_80);
    ("BrowsePanelToggleEvent", shape_81);
    ("BrowseProfilesRequest", shape_82);
    ("BrowseProfilesResult", shape_83);
    ("BrowseResourceCloseEvent", shape_84);
    ("BrowseResourceOpenEvent", shape_85);
    ("BrowseResourceReorderEvent", shape_86);
    ("BrowseResourceRequest", shape_87);
    ("BrowseResourceResult", shape_88);
    ("BrowseResourceViewedEvent", shape_89);
    ("BrowseResourcesRequest", shape_90);
    ("BrowseResourcesResult", shape_91);
    ("BrowseRouterPushEvent", shape_92);
    ("BrowseTagSchemasRequest", shape_93);
    ("BrowseTagSchemasResult", shape_94);
    ("BusEmitAccepted", shape_95);
    ("BusEmitRequest", shape_96);
    ("BusEventMessage", shape_97);
    ("BusFrame", shape_98);
    ("BusPingMessage", shape_99);
    ("BusResumeGap", shape_100);
    ("BusStreamMessage", shape_101);
    ("BusSubscribeRequest", shape_102);
    ("CacheStatus", shape_103);
    ("CallId", shape_104);
    ("CancelAcceptedJobAppend", shape_105);
    ("Cancelled", shape_106);
    ("CancelledJobAppend", shape_107);
    ("ChannelName", shape_108);
    ("ClaimOptions", shape_109);
    ("ClaimRefusal", shape_110);
    ("ClientConnectionStates", shape_111);
    ("ClientOptionDefaults", shape_112);
    ("ClientRefresh", shape_113);
    ("ClientSecretForm", shape_114);
    ("ClientTesting", shape_115);
    ("CloneResourceWithTokenResponse", shape_116);
    ("CodespaceRoot", shape_117);
    ("CommandError", shape_118);
    ("CommentingJobParams", shape_119);
    ("CompletedJobAppend", shape_120);
    ("CompletedJobSettleCommand", shape_121);
    ("ConformanceBusFetch", shape_122);
    ("ConformanceCase", shape_123);
    ("ConformanceDriverLine", shape_124);
    ("ConformanceFailure", shape_125);
    ("ConformanceHeldJob", shape_126);
    ("ConformanceHttpFetch", shape_127);
    ("ConformanceImplementations", shape_128);
    ("ConformanceStep", shape_129);
    ("ConnectionIdentity", shape_130);
    ("ConnectionState", shape_131);
    ("ContentFormat", shape_132);
    ("ContextualSummaryResponse", shape_133);
    ("ControlCli", shape_134);
    ("ControlRpcCodes", shape_135);
    ("ControlSender", shape_136);
    ("Conversation", shape_137);
    ("ConversationCallToolsCommand", shape_138);
    ("ConversationEndRunCommand", shape_139);
    ("ConversationId", shape_140);
    ("ConversationNamedPayload", shape_141);
    ("ConversationReference", shape_142);
    ("ConversationReturnToolCommand", shape_143);
    ("ConversationRun", shape_144);
    ("ConversationRunDetail", shape_145);
    ("ConversationRunState", shape_146);
    ("ConversationStartRunCommand", shape_147);
    ("ConversationSummary", shape_148);
    ("ConversationTurn", shape_149);
    ("CreateAnnotationRequest", shape_150);
    ("CreateFromTokenOptions", shape_151);
    ("CreateResourceResponse", shape_152);
    ("CursorsPath", shape_153);
    ("DelegationFailureCode", shape_154);
    ("Delivered", shape_155);
    ("DerivedFile", shape_156);
    ("DerivedTextMediaType", shape_157);
    ("DeviceCode", shape_158);
    ("DirEntry", shape_159);
    ("DirectoryEntry", shape_160);
    ("DiscoveredKB", shape_161);
    ("DispatcherConfig", shape_162);
    ("DispatcherHealth", shape_163);
    ("EmbeddingConfig", shape_164);
    ("Engine", shape_165);
    ("EngineEntry", shape_166);
    ("EngineLimits", shape_167);
    ("EngineWithLimits", shape_168);
    ("EnginesWithLimits", shape_169);
    ("EnrichedResourceEvent", shape_170);
    ("EntityTagChangedPayload", shape_171);
    ("EntityTypeAddedPayload", shape_172);
    ("EntityTypesProjection", shape_173);
    ("Envelope", shape_174);
    ("EphemeralEventId", shape_175);
    ("ErrorData", shape_176);
    ("ErrorResponse", shape_177);
    ("ErrorsCodes", shape_178);
    ("EventMetadata", shape_179);
    ("Expected", shape_180);
    ("ExtractedText", shape_181);
    ("ExtractionDeclined", shape_182);
    ("ExtractionDeclinedReason", shape_183);
    ("ExtractionMethod", shape_184);
    ("ExtractionOutcome", shape_185);
    ("FailedJobAppend", shape_186);
    ("FailedJobSettleCommand", shape_187);
    ("FailureClass", shape_188);
    ("Fault", shape_189);
    ("FieldFault", shape_190);
    ("FileEntry", shape_191);
    ("FollowerFollowing", shape_192);
    ("FragmentSelector", shape_193);
    ("FrameAddEntityTypeCommand", shape_194);
    ("FrameAddOk", shape_195);
    ("FrameAddOkResponse", shape_196);
    ("FrameAddTagSchemaCommand", shape_197);
    ("FrameRefusal", shape_198);
    ("FrameRefusalReason", shape_199);
    ("GatewayConfig", shape_200);
    ("GatherAnnotationComplete", shape_201);
    ("GatherAnnotationOptions", shape_202);
    ("GatherAnnotationRequest", shape_203);
    ("GatherFailed", shape_204);
    ("GatherReferencedByRequest", shape_205);
    ("GatherReferencedByResult", shape_206);
    ("GatherResourceComplete", shape_207);
    ("GatherResourceFailed", shape_208);
    ("GatherResourceOptions", shape_209);
    ("GatherResourceRequest", shape_210);
    ("GatherResourceRequestOptions", shape_211);
    ("GatherSummaryRequest", shape_212);
    ("GatheredContext", shape_213);
    ("GenerationJobParams", shape_214);
    ("GenerationJobRequest", shape_215);
    ("GetAnnotationHistoryResponse", shape_216);
    ("GetAnnotationResponse", shape_217);
    ("GetAnnotationsResponse", shape_218);
    ("GetEntityTypesResponse", shape_219);
    ("GetEventsResponse", shape_220);
    ("GetReferencedByResponse", shape_221);
    ("GetResourceByTokenResponse", shape_222);
    ("GetResourceResponse", shape_223);
    ("GetTagSchemasResponse", shape_224);
    ("GivenTextKind", shape_225);
    ("GivenTextUpload", shape_226);
    ("GraphAnnotationNode", shape_227);
    ("GraphCiter", shape_228);
    ("GraphConfig", shape_229);
    ("GraphConnection", shape_230);
    ("GraphResourceNode", shape_231);
    ("HealthResponse", shape_232);
    ("HeldJobRecord", shape_233);
    ("HeldJobStall", shape_234);
    ("HighlightingJobParams", shape_235);
    ("HostPort", shape_236);
    ("HttpEndpoint", shape_237);
    ("HttpStatus", shape_238);
    ("IdentifiersKinds", shape_239);
    ("IdentityUser", shape_240);
    ("IdentityUseraddParams", shape_241);
    ("IdentityUseraddResult", shape_242);
    ("IdentityUsersListParams", shape_243);
    ("IdentityUsersListResult", shape_244);
    ("IdentityWorker", shape_245);
    ("IdentityWorkersGrantParams", shape_246);
    ("IdentityWorkersGrantResult", shape_247);
    ("IdentityWorkersListParams", shape_248);
    ("IdentityWorkersListResult", shape_249);
    ("IdentityWorkersRevokeParams", shape_250);
    ("Image", shape_251);
    ("IncomingReference", shape_252);
    ("Inference", shape_253);
    ("InferenceLimits", shape_254);
    ("InferenceLimitsRequest", shape_255);
    ("InferenceLimitsResult", shape_256);
    ("InferenceProvider", shape_257);
    ("Instrument", shape_258);
    ("IssuedTokens", shape_259);
    ("Issuer", shape_260);
    ("JanusGraphConfig", shape_261);
    ("Job", shape_262);
    ("JobAnnouncement", shape_263);
    ("JobAppendCommand", shape_264);
    ("JobAppendEvent", shape_265);
    ("JobAppendOk", shape_266);
    ("JobAppendOkResponse", shape_267);
    ("JobAskCommand", shape_268);
    ("JobAssignedPayload", shape_269);
    ("JobAttempt", shape_270);
    ("JobCancelAcceptedPayload", shape_271);
    ("JobCancelRequest", shape_272);
    ("JobCancelResult", shape_273);
    ("JobCancelled", shape_274);
    ("JobCancelledPayload", shape_275);
    ("JobCheckpoint", shape_276);
    ("JobCheckpointCommand", shape_277);
    ("JobClaimCommand", shape_278);
    ("JobClaimReply", shape_279);
    ("JobClaimedResult", shape_280);
    ("JobComplete", shape_281);
    ("JobCompletedPayload", shape_282);
    ("JobCreateCommand", shape_283);
    ("JobCreatedResult", shape_284);
    ("JobDeclined", shape_285);
    ("JobDescription", shape_286);
    ("JobEngines", shape_287);
    ("JobError", shape_288);
    ("JobFailed", shape_289);
    ("JobFailedPayload", shape_290);
    ("JobFailure", shape_291);
    ("JobFilter", shape_292);
    ("JobHeld", shape_293);
    ("JobId", shape_294);
    ("JobLastAttempt", shape_295);
    ("JobListRequest", shape_296);
    ("JobListResponse", shape_297);
    ("JobListResult", shape_298);
    ("JobMade", shape_299);
    ("JobMetadata", shape_300);
    ("JobParams", shape_301);
    ("JobPending", shape_302);
    ("JobPosition", shape_303);
    ("JobProgress", shape_304);
    ("JobProgressAnalyzing", shape_305);
    ("JobProgressAnalyzingTags", shape_306);
    ("JobProgressCompleteCreated", shape_307);
    ("JobProgressCompleteGenerated", shape_308);
    ("JobProgressCreatingAnnotations", shape_309);
    ("JobProgressCreatingResource", shape_310);
    ("JobProgressCreatingTagAnnotations", shape_311);
    ("JobProgressDetectingEntities", shape_312);
    ("JobProgressGeneratingResource", shape_313);
    ("JobProgressLoading", shape_314);
    ("JobProgressMessage", shape_315);
    ("JobReached", shape_316);
    ("JobRecord", shape_317);
    ("JobRegisterWorkersCommand", shape_318);
    ("JobRegisterWorkersResult", shape_319);
    ("JobReleasedPayload", shape_320);
    ("JobReply", shape_321);
    ("JobReportProgressCommand", shape_322);
    ("JobResult", shape_323);
    ("JobRule", shape_324);
    ("JobRunning", shape_325);
    ("JobSettleCommand", shape_326);
    ("JobSettleResult", shape_327);
    ("JobStatusRequest", shape_328);
    ("JobStatusResult", shape_329);
    ("JobStopRequested", shape_330);
    ("JobStoredProgress", shape_331);
    ("JobTakeCommand", shape_332);
    ("JobTakeReply", shape_333);
    ("JobTakeResult", shape_334);
    ("JobType", shape_335);
    ("JobWorker", shape_336);
    ("JobWorkerId", shape_337);
    ("JobWorkersOfAccount", shape_338);
    ("JobWorkersRecord", shape_339);
    ("JobWorkersRequest", shape_340);
    ("JobWorkersResult", shape_341);
    ("JobYield", shape_342);
    ("KbDescription", shape_343);
    ("KbDid", shape_344);
    ("KbEndpoint", shape_345);
    ("KbIdentity", shape_346);
    ("KbIdentityConflict", shape_347);
    ("KbPlacement", shape_348);
    ("KbRead", shape_349);
    ("KbReadKind", shape_350);
    ("KbReadVerdict", shape_351);
    ("KbSessionStatus", shape_352);
    ("KbTarget", shape_353);
    ("KnowledgeBase", shape_354);
    ("KnowledgeBaseFile", shape_355);
    ("KnowledgeBaseStatus", shape_356);
    ("KnowledgeGraph", shape_357);
    ("KnowledgeGraphViews", shape_358);
    ("KnowledgeIndex", shape_359);
    ("LastEventIds", shape_360);
    ("LeanAxioms", shape_361);
    ("LibrarianConfig", shape_362);
    ("LibrarianEngineConfig", shape_363);
    ("LibrarianHealth", shape_364);
    ("LibrarianModelAsked", shape_365);
    ("LibrarianPromptScore", shape_366);
    ("LibrarianPromptSuggestion", shape_367);
    ("LibrarianStoreAsked", shape_368);
    ("LimitRefusal", shape_369);
    ("LinkingJobParams", shape_370);
    ("ListConversationsResponse", shape_371);
    ("ListResourcesResponse", shape_372);
    ("LocalEndpoint", shape_373);
    ("LocalRoot", shape_374);
    ("LocalTarget", shape_375);
    ("LogFormat", shape_376);
    ("LogLevel", shape_377);
    ("LogRecord", shape_378);
    ("LogsFollowParams", shape_379);
    ("LogsFollowResult", shape_380);
    ("MachineWorker", shape_381);
    ("MadeAs", shape_382);
    ("MarkAnnotationRequest", shape_383);
    ("MarkArchiveCommand", shape_384);
    ("MarkCommitCommand", shape_385);
    ("MarkCommitOk", shape_386);
    ("MarkCreateOk", shape_387);
    ("MarkCreateOkResponse", shape_388);
    ("MarkCreateRequest", shape_389);
    ("MarkDeleteCommand", shape_390);
    ("MarkDeleteOk", shape_391);
    ("MarkJobDescription", shape_392);
    ("MarkJobDone", shape_393);
    ("MarkJobFilter", shape_394);
    ("MarkJobParams", shape_395);
    ("MarkJobResult", shape_396);
    ("MarkNameConversationCommand", shape_397);
    ("MarkRequestedEvent", shape_398);
    ("MarkSubmitEvent", shape_399);
    ("MarkUnarchiveCommand", shape_400);
    ("MarkUpdateBodyCommand", shape_401);
    ("MarkUpdateEntityTypesCommand", shape_402);
    ("MatchQuality", shape_403);
    ("MatchResourcesRequest", shape_404);
    ("MatchResourcesResponse", shape_405);
    ("MatchResourcesResult", shape_406);
    ("MatchSearchFailed", shape_407);
    ("MatchSearchOptions", shape_408);
    ("MatchSearchRequest", shape_409);
    ("MatchSearchResult", shape_410);
    ("McpTools", shape_411);
    ("MediaTokenRequest", shape_412);
    ("MediaTokenResponse", shape_413);
    ("MediaTypesRegistry", shape_414);
    ("MediaUrl", shape_415);
    ("MemoryGraphConfig", shape_416);
    ("MemoryLimit", shape_417);
    ("MemoryVectorsConfig", shape_418);
    ("MessageUpload", shape_419);
    ("Metadata", shape_420);
    ("Motivation", shape_421);
    ("Neo4jGraphConfig", shape_422);
    ("Neo4jUri", shape_423);
    ("NewKnowledgeBase", shape_424);
    ("OcrConfidence", shape_425);
    ("OllamaEmbeddingConfig", shape_426);
    ("OneOrMoreAgents", shape_427);
    ("OneOrMoreStrings", shape_428);
    ("OneOrMoreUris", shape_429);
    ("OpenResource", shape_430);
    ("OperationName", shape_431);
    ("OriginLearned", shape_432);
    ("OutputStream", shape_433);
    ("PageAnchoredText", shape_434);
    ("PageAnchoredTextDeclined", shape_435);
    ("PageAnchoredTextExtracted", shape_436);
    ("PathHole", shape_437);
    ("PdfClass", shape_438);
    ("PdfCoordinate", shape_439);
    ("PdfTextItem", shape_440);
    ("PendingAnnotation", shape_441);
    ("PendingAuthorization", shape_442);
    ("PermissionDenied", shape_443);
    ("PersistedEventId", shape_444);
    ("PrincipalDid", shape_445);
    ("PrincipalProfileCommand", shape_446);
    ("PrincipalProfiledPayload", shape_447);
    ("PrincipalsRoles", shape_448);
    ("Profile", shape_449);
    ("ProfilesProjection", shape_450);
    ("Progress", shape_451);
    ("ProjectConfig", shape_452);
    ("ProtectedResourceMetadata", shape_453);
    ("Provider", shape_454);
    ("QdrantVectorsConfig", shape_455);
    ("QuotedText", shape_456);
    ("ReconciledSpan", shape_457);
    ("ReferencedByFilters", shape_458);
    ("ReleasedJobAppend", shape_459);
    ("ReleasedJobSettleCommand", shape_460);
    ("ReplyEventId", shape_461);
    ("Representation", shape_462);
    ("RepresentationAddedPayload", shape_463);
    ("RepresentationFields", shape_464);
    ("RepresentationNotAcceptable", shape_465);
    ("RepresentationNotFound", shape_466);
    ("RepresentationRemovedPayload", shape_467);
    ("RepresentationUpload", shape_468);
    ("RequestFailureCode", shape_469);
    ("RequestId", shape_470);
    ("ResourceAnnotations", shape_471);
    ("ResourceArchivedPayload", shape_472);
    ("ResourceAtChecksum", shape_473);
    ("ResourceClonedPayload", shape_474);
    ("ResourceCreatedPayload", shape_475);
    ("ResourceDescriptor", shape_476);
    ("ResourceErrorEvent", shape_477);
    ("ResourceId", shape_478);
    ("ResourceMade", shape_479);
    ("ResourceMovedPayload", shape_480);
    ("ResourceOrigin", shape_481);
    ("ResourceRepresentation", shape_482);
    ("ResourceSearchFilters", shape_483);
    ("ResourceUnarchivedPayload", shape_484);
    ("ResourceUpdatedPayload", shape_485);
    ("ResourceUpload", shape_486);
    ("ResourceView", shape_487);
    ("Resources", shape_488);
    ("RetryBudget", shape_489);
    ("Root", shape_490);
    ("RootsForgetParams", shape_491);
    ("RootsForgetResult", shape_492);
    ("RootsInitParams", shape_493);
    ("RootsInitResult", shape_494);
    ("RootsListParams", shape_495);
    ("RootsListResult", shape_496);
    ("RunEnd", shape_497);
    ("RunEndedPayload", shape_498);
    ("RunId", shape_499);
    ("RunInstance", shape_500);
    ("RunService", shape_501);
    ("RunStartedPayload", shape_502);
    ("Runner", shape_503);
    ("Runtime", shape_504);
    ("RuntimeStartParams", shape_505);
    ("RuntimeStartResult", shape_506);
    ("RuntimeState", shape_507);
    ("RuntimeVerdict", shape_508);
    ("RuntimesStatusParams", shape_509);
    ("RuntimesStatusResult", shape_510);
    ("ScopedChannelName", shape_511);
    ("ScoredResource", shape_512);
    ("SdkTelemetryTelemetry", shape_513);
    ("SearchState", shape_514);
    ("SecretRef", shape_515);
    ("Selector", shape_516);
    ("SemanticMatch", shape_517);
    ("ServiceAddress", shape_518);
    ("ServiceContainer", shape_519);
    ("ServiceGroup", shape_520);
    ("ServiceHostParams", shape_521);
    ("ServiceHostResult", shape_522);
    ("ServiceIdentity", shape_523);
    ("ServiceOutput", shape_524);
    ("ServiceRole", shape_525);
    ("ServiceRunParams", shape_526);
    ("ServiceRunResult", shape_527);
    ("ServiceSignalParams", shape_528);
    ("ServiceSignalResult", shape_529);
    ("ServiceStarted", shape_530);
    ("ServiceStatus", shape_531);
    ("Session", shape_532);
    ("SessionEndReason", shape_533);
    ("SessionEnded", shape_534);
    ("SessionJoinedEvent", shape_535);
    ("SessionLeftEvent", shape_536);
    ("SessionOauth", shape_537);
    ("Setting", shape_538);
    ("SettingLine", shape_539);
    ("SettingsGetParams", shape_540);
    ("SettingsHoverDelayChangedEvent", shape_541);
    ("SettingsListParams", shape_542);
    ("SettingsListResult", shape_543);
    ("SettingsLocaleChangedEvent", shape_544);
    ("SettingsPathParams", shape_545);
    ("SettingsPathResult", shape_546);
    ("SettingsSetParams", shape_547);
    ("SettingsThemeChangedEvent", shape_548);
    ("SettingsUnsetParams", shape_549);
    ("SignIn", shape_550);
    ("SignInOutcome", shape_551);
    ("SignInStoreNames", shape_552);
    ("SignInStoreOwnerOnly", shape_553);
    ("SignedIn", shape_554);
    ("SmeltSettled", shape_555);
    ("SmelterChunking", shape_556);
    ("SmelterConfig", shape_557);
    ("SmelterHealth", shape_558);
    ("SmelterReconcileSummary", shape_559);
    ("SpecificResource", shape_560);
    ("StackApiVersion", shape_561);
    ("StackKnowledgeBase", shape_562);
    ("StackStartParams", shape_563);
    ("StackStartResult", shape_564);
    ("StackStopParams", shape_565);
    ("StackStopResult", shape_566);
    ("StatusResponse", shape_567);
    ("StatusSnapshotParams", shape_568);
    ("StatusSnapshotResult", shape_569);
    ("StewardRulePart", shape_570);
    ("StorageUriEntry", shape_571);
    ("StoredEventResponse", shape_572);
    ("StoredSession", shape_573);
    ("SupportedMediaType", shape_574);
    ("SvgSelector", shape_575);
    ("System", shape_576);
    ("TabCheck", shape_577);
    ("TabVerdict", shape_578);
    ("TagCategory", shape_579);
    ("TagSchema", shape_580);
    ("TagSchemaAddedPayload", shape_581);
    ("TagSchemasProjection", shape_582);
    ("TaggingJobParams", shape_583);
    ("Target", shape_584);
    ("TextPositionSelector", shape_585);
    ("TextQuoteSelector", shape_586);
    ("TextSpan", shape_587);
    ("TextualBody", shape_588);
    ("ToolArgument", shape_589);
    ("ToolArguments", shape_590);
    ("ToolCall", shape_591);
    ("ToolCallMade", shape_592);
    ("ToolCallOutcome", shape_593);
    ("ToolCallResult", shape_594);
    ("ToolCallsMade", shape_595);
    ("ToolReturnedPayload", shape_596);
    ("ToolsCalledPayload", shape_597);
    ("TraceCarrier", shape_598);
    ("TurnAddedPayload", shape_599);
    ("TurnId", shape_600);
    ("UnitCursor", shape_601);
    ("UnscopedChannelName", shape_602);
    ("UpdateAnnotationBodyRequest", shape_603);
    ("UploadProgress", shape_604);
    ("UserAction", shape_605);
    ("UserId", shape_606);
    ("UserResponse", shape_607);
    ("VectorStore", shape_608);
    ("VectorsConfig", shape_609);
    ("VoyageEmbeddingConfig", shape_610);
    ("WeaveApplied", shape_611);
    ("WeaveRebuildCommand", shape_612);
    ("WeaverConfig", shape_613);
    ("WeaverHealth", shape_614);
    ("WorkerActiveJob", shape_615);
    ("WorkerConfig", shape_616);
    ("WorkerEngineConfig", shape_617);
    ("WorkerEngineHealth", shape_618);
    ("WorkerHealth", shape_619);
    ("WorkerKnowledgeBase", shape_620);
    ("WorkerKnowledgeBaseConfig", shape_621);
    ("WorkerKnowledgeBaseHealth", shape_622);
    ("WorkerModelEngineConfig", shape_623);
    ("WorkerName", shape_624);
    ("WorkerPool", shape_625);
    ("WorkerReaderEngineConfig", shape_626);
    ("WorkerVitals", shape_627);
    ("WorkersAddParams", shape_628);
    ("WorkersGiveParams", shape_629);
    ("WorkersListParams", shape_630);
    ("WorkersListResult", shape_631);
    ("WorkersRemoveParams", shape_632);
    ("WorkersWithdrawParams", shape_633);
    ("WorkloadStatus", shape_634);
    ("YieldAddTurnCommand", shape_635);
    ("YieldCloneCreateCommand", shape_636);
    ("YieldCloneCreated", shape_637);
    ("YieldClonePersistCommand", shape_638);
    ("YieldClonePersistOk", shape_639);
    ("YieldCloneResourceRequest", shape_640);
    ("YieldCloneTokenRequest", shape_641);
    ("YieldCreateCommand", shape_642);
    ("YieldCreateOk", shape_643);
    ("YieldJobDescription", shape_644);
    ("YieldJobDone", shape_645);
    ("YieldJobFilter", shape_646);
    ("YieldJobParams", shape_647);
    ("YieldJobRequest", shape_648);
    ("YieldJobResult", shape_649);
    ("YieldUpdateCommand", shape_650);
    ("YieldUpdateOk", shape_651);
    ("YieldedResource", shape_652);
  ]
