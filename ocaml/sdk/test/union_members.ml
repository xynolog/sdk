(* Generated from OpenAPI object components and discriminator mappings, and the records of Protocol's tables; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/records.ml) *)

open Record_reader

let unions =
  [
    ( "One_or_more_strings",
      [
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = List_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "One_or_more_uris",
      [
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = List_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Instrument_settings_value",
      [
        [
          {
            kind = Number_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Boolean_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Resource_descriptor_context_item",
      [
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Resource_descriptor_was_derived_from",
      [
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = List_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Request_id",
      [
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Integer_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Sdk_telemetry_telemetry_spans_item_attributes_item_values_item",
      [
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Boolean_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Sdk_telemetry_telemetry_metrics_item_attributes_item_values_item",
      [
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Boolean_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Agent",
      [
        [
          {
            kind = Object_kind;
            required = [ "@type"; "@id" ];
            allowed = Some [ "@type"; "@id"; "name" ];
            fixed = [ ("@type", [ Text_value "Person" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "@type"; "@id" ];
            allowed = Some [ "@type"; "@id"; "name" ];
            fixed = [ ("@type", [ Text_value "Software" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Selector",
      [
        [
          {
            kind = Object_kind;
            required = [ "type"; "start"; "end" ];
            allowed = None;
            fixed = [ ("type", [ Text_value "TextPositionSelector" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "type"; "exact" ];
            allowed = None;
            fixed = [ ("type", [ Text_value "TextQuoteSelector" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "type"; "value" ];
            allowed = None;
            fixed = [ ("type", [ Text_value "SvgSelector" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "type"; "value" ];
            allowed = None;
            fixed = [ ("type", [ Text_value "FragmentSelector" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Resource_descriptor_context",
      [
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = List_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Resource_descriptor_identifier",
      [
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = List_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Directory_entry",
      [
        [
          {
            kind = Object_kind;
            required = [ "type"; "name"; "path"; "size"; "mtime"; "tracked" ];
            allowed =
              Some
                [
                  "type";
                  "name";
                  "path";
                  "size";
                  "mtime";
                  "tracked";
                  "resourceId";
                  "entityTypes";
                  "annotationCount";
                  "creator";
                ];
            fixed = [ ("type", [ Text_value "file" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "type"; "name"; "path"; "mtime" ];
            allowed = Some [ "type"; "name"; "path"; "mtime" ];
            fixed = [ ("type", [ Text_value "dir" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Job_progress_message",
      [
        [
          {
            kind = Object_kind;
            required = [ "code" ];
            allowed = None;
            fixed = [ ("code", [ Text_value "loading" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "code" ];
            allowed = None;
            fixed = [ ("code", [ Text_value "analyzing" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "code" ];
            allowed = None;
            fixed = [ ("code", [ Text_value "analyzing-tags" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "code" ];
            allowed = None;
            fixed = [ ("code", [ Text_value "generating-resource" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "code" ];
            allowed = None;
            fixed = [ ("code", [ Text_value "creating-resource" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "code"; "truncated" ];
            allowed = None;
            fixed = [ ("code", [ Text_value "complete-generated" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "code"; "entityType" ];
            allowed = None;
            fixed = [ ("code", [ Text_value "detecting-entities" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "code"; "count" ];
            allowed = None;
            fixed = [ ("code", [ Text_value "creating-annotations" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "code"; "count" ];
            allowed = None;
            fixed = [ ("code", [ Text_value "creating-tag-annotations" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "code"; "count"; "motivation" ];
            allowed = None;
            fixed =
              [
                ("code", [ Text_value "complete-created" ]);
                ( "motivation",
                  [
                    Text_value "assessing";
                    Text_value "commenting";
                    Text_value "highlighting";
                    Text_value "linking";
                    Text_value "tagging";
                  ] );
              ];
            values = None;
          };
        ];
      ] );
    ( "Job_result",
      [
        [
          {
            kind = Object_kind;
            required = [ "found"; "persisted" ];
            allowed =
              Some
                [
                  "found";
                  "persisted";
                  "errors";
                  "byCategory";
                  "underReportedPieces";
                  "uncheckedPieces";
                ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required =
              [
                "resourceId";
                "resourceName";
                "truncated";
                "citations";
                "citationsDropped";
              ];
            allowed =
              Some
                [
                  "resourceId";
                  "resourceName";
                  "truncated";
                  "citations";
                  "citationsDropped";
                ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "anchoredText" ];
            allowed = Some [ "anchoredText"; "contentChecksum" ];
            fixed =
              [
                ( "anchoredText",
                  [
                    Text_value "added";
                    Text_value "other-media-type";
                    Text_value "already-there";
                    Text_value "content-unrecorded";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "declined"; "reason" ];
            allowed = Some [ "declined"; "reason"; "contentChecksum" ];
            fixed =
              [
                ("declined", [ Boolean_value true ]);
                ( "reason",
                  [
                    Text_value "no-text-layer";
                    Text_value "encrypted";
                    Text_value "corrupt";
                    Text_value "too-large";
                    Text_value "empty";
                  ] );
              ];
            values = None;
          };
        ];
      ] );
    ( "Mark_job_params",
      [
        [
          {
            kind = Object_kind;
            required = [ "motivation" ];
            allowed =
              Some [ "motivation"; "instructions"; "density"; "sourceLanguage" ];
            fixed = [ ("motivation", [ Text_value "highlighting" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "motivation" ];
            allowed =
              Some
                [
                  "motivation";
                  "instructions";
                  "tone";
                  "density";
                  "language";
                  "sourceLanguage";
                ];
            fixed =
              [
                ("motivation", [ Text_value "commenting" ]);
                ( "tone",
                  [
                    Text_value "scholarly";
                    Text_value "explanatory";
                    Text_value "conversational";
                    Text_value "technical";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "motivation" ];
            allowed =
              Some
                [
                  "motivation";
                  "instructions";
                  "tone";
                  "density";
                  "language";
                  "sourceLanguage";
                ];
            fixed =
              [
                ("motivation", [ Text_value "assessing" ]);
                ( "tone",
                  [
                    Text_value "analytical";
                    Text_value "critical";
                    Text_value "balanced";
                    Text_value "constructive";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "motivation"; "entityTypes" ];
            allowed =
              Some
                [
                  "motivation";
                  "entityTypes";
                  "includeDescriptiveReferences";
                  "language";
                  "sourceLanguage";
                ];
            fixed = [ ("motivation", [ Text_value "linking" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "motivation"; "schemaId"; "categories" ];
            allowed =
              Some
                [
                  "motivation";
                  "schemaId";
                  "categories";
                  "language";
                  "sourceLanguage";
                ];
            fixed = [ ("motivation", [ Text_value "tagging" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Kb_endpoint",
      [
        [
          {
            kind = Object_kind;
            required = [ "kind"; "host"; "port"; "protocol" ];
            allowed = None;
            fixed =
              [
                ("kind", [ Text_value "http" ]);
                ("protocol", [ Text_value "http"; Text_value "https" ]);
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "kind"; "kbId" ];
            allowed = None;
            fixed = [ ("kind", [ Text_value "local" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Yield_job_request",
      [
        [
          {
            kind = Object_kind;
            required = [ "yields"; "title"; "storageUri" ];
            allowed = None;
            fixed =
              [
                ("yields", [ Text_value "resource" ]);
                ( "outputMediaType",
                  [
                    Text_value "text/plain";
                    Text_value "text/markdown";
                    Text_value "text/html";
                    Text_value "text/css";
                    Text_value "text/csv";
                    Text_value "text/xml";
                    Text_value "application/json";
                    Text_value "application/xml";
                    Text_value "application/yaml";
                    Text_value "application/x-yaml";
                    Text_value "application/pdf";
                    Text_value "application/msword";
                    Text_value
                      "application/vnd.openxmlformats-officedocument.wordprocessingml.document";
                    Text_value "application/vnd.ms-excel";
                    Text_value
                      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
                    Text_value "application/vnd.ms-powerpoint";
                    Text_value
                      "application/vnd.openxmlformats-officedocument.presentationml.presentation";
                    Text_value "application/zip";
                    Text_value "application/gzip";
                    Text_value "application/x-tar";
                    Text_value "application/x-7z-compressed";
                    Text_value "application/octet-stream";
                    Text_value "application/wasm";
                    Text_value "image/png";
                    Text_value "image/jpeg";
                    Text_value "image/gif";
                    Text_value "image/webp";
                    Text_value "image/svg+xml";
                    Text_value "image/bmp";
                    Text_value "image/tiff";
                    Text_value "image/x-icon";
                    Text_value "application/vnd.apple.drawing";
                    Text_value "application/vnd.xynolog.anchored-text+json";
                    Text_value "video/mp4";
                    Text_value "video/mpeg";
                    Text_value "video/webm";
                    Text_value "video/ogg";
                    Text_value "video/quicktime";
                    Text_value "video/x-msvideo";
                    Text_value "audio/mpeg";
                    Text_value "audio/wav";
                    Text_value "audio/ogg";
                    Text_value "audio/webm";
                    Text_value "audio/aac";
                    Text_value "audio/flac";
                    Text_value "audio/mp4";
                    Text_value "text/javascript";
                    Text_value "application/javascript";
                    Text_value "text/x-typescript";
                    Text_value "application/typescript";
                    Text_value "text/x-python";
                    Text_value "text/x-java";
                    Text_value "text/x-c";
                    Text_value "text/x-c++";
                    Text_value "text/x-csharp";
                    Text_value "text/x-go";
                    Text_value "text/x-rust";
                    Text_value "text/x-ruby";
                    Text_value "text/x-php";
                    Text_value "text/x-swift";
                    Text_value "text/x-kotlin";
                    Text_value "text/x-shell";
                    Text_value "font/woff";
                    Text_value "font/woff2";
                    Text_value "font/ttf";
                    Text_value "font/otf";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "yields"; "mediaType" ];
            allowed = Some [ "yields"; "mediaType"; "replaces" ];
            fixed =
              [
                ("yields", [ Text_value "anchored-text" ]);
                ("mediaType", [ Text_value "application/pdf" ]);
              ];
            values = None;
          };
        ];
      ] );
    ( "Mark_job_result",
      [
        [
          {
            kind = Object_kind;
            required = [ "found"; "persisted" ];
            allowed =
              Some
                [
                  "found";
                  "persisted";
                  "errors";
                  "byCategory";
                  "underReportedPieces";
                  "uncheckedPieces";
                ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "declined"; "reason" ];
            allowed = Some [ "declined"; "reason"; "contentChecksum" ];
            fixed =
              [
                ("declined", [ Boolean_value true ]);
                ( "reason",
                  [
                    Text_value "no-text-layer";
                    Text_value "encrypted";
                    Text_value "corrupt";
                    Text_value "too-large";
                    Text_value "empty";
                  ] );
              ];
            values = None;
          };
        ];
      ] );
    ( "Yield_job_result",
      [
        [
          {
            kind = Object_kind;
            required =
              [
                "resourceId";
                "resourceName";
                "truncated";
                "citations";
                "citationsDropped";
              ];
            allowed =
              Some
                [
                  "resourceId";
                  "resourceName";
                  "truncated";
                  "citations";
                  "citationsDropped";
                ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "anchoredText" ];
            allowed = Some [ "anchoredText"; "contentChecksum" ];
            fixed =
              [
                ( "anchoredText",
                  [
                    Text_value "added";
                    Text_value "other-media-type";
                    Text_value "already-there";
                    Text_value "content-unrecorded";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "declined"; "reason" ];
            allowed = Some [ "declined"; "reason"; "contentChecksum" ];
            fixed =
              [
                ("declined", [ Boolean_value true ]);
                ( "reason",
                  [
                    Text_value "no-text-layer";
                    Text_value "encrypted";
                    Text_value "corrupt";
                    Text_value "too-large";
                    Text_value "empty";
                  ] );
              ];
            values = None;
          };
        ];
      ] );
    ( "Client_option_defaults_defaults_item_schema_reference_type_arguments_value_decided_decided_by",
      [
        [
          {
            kind = Object_kind;
            required = [ "member" ];
            allowed = Some [ "member" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "parameter" ];
            allowed = Some [ "parameter" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Client_option_defaults_defaults_item_schema_decided_decided_by",
      [
        [
          {
            kind = Object_kind;
            required = [ "member" ];
            allowed = Some [ "member" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "parameter" ];
            allowed = Some [ "parameter" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Conformance_step_backend_turned_away",
      [
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = Some [ Text_value "refused" ];
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "readWithout" ];
            allowed = Some [ "readWithout" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Conformance_step_fetches_fetches_item",
      [
        [
          {
            kind = Object_kind;
            required = [ "fetch"; "as" ];
            allowed = Some [ "fetch"; "payload"; "as" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "fetch" ];
            allowed = Some [ "fetch"; "params"; "status" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Control_cli_commands_value_positionals_item",
      [
        [
          {
            kind = Object_kind;
            required = [ "name"; "fields" ];
            allowed = Some [ "name"; "fields" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "name"; "cliOnly" ];
            allowed = Some [ "name"; "cliOnly" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Control_cli_commands_value_flags_value",
      [
        [
          {
            kind = Object_kind;
            required = [ "fields" ];
            allowed = Some [ "fields"; "notes" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "method" ];
            allowed = Some [ "method" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "cliOnly" ];
            allowed = Some [ "cliOnly" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Root",
      [
        [
          {
            kind = Object_kind;
            required =
              [ "placement"; "path"; "present"; "registered"; "recorded" ];
            allowed =
              Some
                [
                  "placement";
                  "path";
                  "present";
                  "current";
                  "registered";
                  "recorded";
                  "lastUsed";
                  "did";
                  "siteName";
                  "identityError";
                  "config";
                  "configs";
                ];
            fixed =
              [
                ("placement", [ Text_value "local" ]);
                ("current", [ Text_value "cwd"; Text_value "xynolog-root" ]);
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "placement"; "repo"; "codespace"; "registered" ];
            allowed =
              Some
                [
                  "placement";
                  "repo";
                  "codespace";
                  "registered";
                  "did";
                  "siteName";
                  "codespaceState";
                  "forwardPort";
                  "forwarded";
                  "reachable";
                ];
            fixed = [ ("placement", [ Text_value "codespace" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Graph_config",
      [
        [
          {
            kind = Object_kind;
            required = [ "type"; "uri"; "username"; "passwordEnv"; "database" ];
            allowed =
              Some [ "type"; "uri"; "username"; "passwordEnv"; "database" ];
            fixed = [ ("type", [ Text_value "neo4j" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "type"; "host"; "port" ];
            allowed = Some [ "type"; "host"; "port" ];
            fixed = [ ("type", [ Text_value "janusgraph" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "type" ];
            allowed = Some [ "type" ];
            fixed = [ ("type", [ Text_value "memory" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Vectors_config",
      [
        [
          {
            kind = Object_kind;
            required = [ "type"; "host"; "port"; "tokenEnv" ];
            allowed = Some [ "type"; "host"; "port"; "tokenEnv" ];
            fixed = [ ("type", [ Text_value "qdrant" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "type" ];
            allowed = Some [ "type" ];
            fixed = [ ("type", [ Text_value "memory" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Embedding_config",
      [
        [
          {
            kind = Object_kind;
            required = [ "type"; "model"; "baseUrl" ];
            allowed = Some [ "type"; "model"; "baseUrl" ];
            fixed = [ ("type", [ Text_value "ollama" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "type"; "model"; "endpoint"; "apiKeyEnv" ];
            allowed = Some [ "type"; "model"; "endpoint"; "apiKeyEnv" ];
            fixed = [ ("type", [ Text_value "voyage" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Mcp_tools_tools_item_arguments_item_component_list_list_of",
      [
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "from"; "member" ];
            allowed = Some [ "from"; "member" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Mcp_tools_tools_item_result_members_members_value_result_component_list_list_of",
      [
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "from"; "member" ];
            allowed = Some [ "from"; "member" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Job_conclusion",
      [
        [
          {
            kind = Object_kind;
            required =
              [ "jobId"; "jobType"; "resourceId"; "outcome"; "requester" ];
            allowed = None;
            fixed =
              [
                ("jobType", [ Text_value "mark"; Text_value "yield" ]);
                ("outcome", [ Text_value "cancelled" ]);
                ("rule", [ Text_value "resource-text" ]);
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required =
              [
                "jobId";
                "jobType";
                "resourceId";
                "outcome";
                "requester";
                "attempt";
                "error";
                "failureClass";
                "willRetry";
              ];
            allowed = None;
            fixed =
              [
                ("jobType", [ Text_value "mark"; Text_value "yield" ]);
                ("outcome", [ Text_value "failed" ]);
                ( "failureClass",
                  [
                    Text_value "transient";
                    Text_value "deterministic";
                    Text_value "withheld";
                  ] );
              ];
            values = None;
          };
        ];
      ] );
    ( "Annotation_selector",
      [
        [
          {
            kind = Object_kind;
            required = [ "type"; "start"; "end" ];
            allowed = None;
            fixed = [ ("type", [ Text_value "TextPositionSelector" ]) ];
            values = None;
          };
          {
            kind = Object_kind;
            required = [ "type"; "exact" ];
            allowed = None;
            fixed = [ ("type", [ Text_value "TextQuoteSelector" ]) ];
            values = None;
          };
          {
            kind = Object_kind;
            required = [ "type"; "value" ];
            allowed = None;
            fixed = [ ("type", [ Text_value "SvgSelector" ]) ];
            values = None;
          };
          {
            kind = Object_kind;
            required = [ "type"; "value" ];
            allowed = None;
            fixed = [ ("type", [ Text_value "FragmentSelector" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = List_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "One_or_more_agents",
      [
        [
          {
            kind = Object_kind;
            required = [ "@type"; "@id" ];
            allowed = Some [ "@type"; "@id"; "name" ];
            fixed = [ ("@type", [ Text_value "Person" ]) ];
            values = None;
          };
          {
            kind = Object_kind;
            required = [ "@type"; "@id" ];
            allowed = Some [ "@type"; "@id"; "name" ];
            fixed = [ ("@type", [ Text_value "Software" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = List_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Job_filter",
      [
        [
          {
            kind = Object_kind;
            required = [ "jobType"; "params" ];
            allowed = Some [ "jobType"; "params" ];
            fixed = [ ("jobType", [ Text_value "mark" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "jobType"; "params" ];
            allowed = Some [ "jobType"; "params" ];
            fixed = [ ("jobType", [ Text_value "yield" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Job_stored_result",
      [
        [
          {
            kind = Object_kind;
            required = [ "found"; "persisted" ];
            allowed =
              Some
                [
                  "found";
                  "persisted";
                  "errors";
                  "byCategory";
                  "underReportedPieces";
                  "uncheckedPieces";
                ];
            fixed = [];
            values = None;
          };
          {
            kind = Object_kind;
            required =
              [
                "resourceId";
                "resourceName";
                "truncated";
                "citations";
                "citationsDropped";
              ];
            allowed =
              Some
                [
                  "resourceId";
                  "resourceName";
                  "truncated";
                  "citations";
                  "citationsDropped";
                ];
            fixed = [];
            values = None;
          };
          {
            kind = Object_kind;
            required = [ "anchoredText" ];
            allowed = Some [ "anchoredText"; "contentChecksum" ];
            fixed =
              [
                ( "anchoredText",
                  [
                    Text_value "added";
                    Text_value "other-media-type";
                    Text_value "already-there";
                    Text_value "content-unrecorded";
                  ] );
              ];
            values = None;
          };
          {
            kind = Object_kind;
            required = [ "declined"; "reason" ];
            allowed = Some [ "declined"; "reason"; "contentChecksum" ];
            fixed =
              [
                ("declined", [ Boolean_value true ]);
                ( "reason",
                  [
                    Text_value "no-text-layer";
                    Text_value "encrypted";
                    Text_value "corrupt";
                    Text_value "too-large";
                    Text_value "empty";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [];
            allowed = Some [];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Client_refresh_queries_item",
      [
        [
          {
            kind = Object_kind;
            required = [ "name"; "asks"; "value"; "docs" ];
            allowed =
              Some [ "name"; "per"; "asks"; "persisted"; "value"; "docs" ];
            fixed =
              [
                ( "per",
                  [
                    Text_value "resource";
                    Text_value "annotation";
                    Text_value "filters";
                    Text_value "resource-filters";
                    Text_value "conversation";
                    Text_value "conversation-run";
                  ] );
                ("persisted", [ Boolean_value true ]);
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "name"; "reads"; "value"; "docs" ];
            allowed =
              Some [ "name"; "per"; "reads"; "persisted"; "value"; "docs" ];
            fixed =
              [
                ( "per",
                  [
                    Text_value "resource";
                    Text_value "annotation";
                    Text_value "filters";
                    Text_value "resource-filters";
                    Text_value "conversation";
                    Text_value "conversation-run";
                  ] );
                ("persisted", [ Boolean_value true ]);
              ];
            values = None;
          };
        ];
      ] );
    ( "Client_refresh_refresh_item",
      [
        [
          {
            kind = Object_kind;
            required = [ "on"; "docs" ];
            allowed =
              Some
                [
                  "on";
                  "when";
                  "reach";
                  "names";
                  "carries";
                  "refetches";
                  "writes";
                  "removes";
                  "docs";
                ];
            fixed =
              [
                ("when", [ Text_value "enriched"; Text_value "unenriched" ]);
                ("reach", [ Text_value "subject"; Text_value "held" ]);
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "stream"; "docs" ];
            allowed = Some [ "stream"; "reach"; "refetches"; "docs" ];
            fixed =
              [
                ("stream", [ Text_value "reopened"; Text_value "unreadable" ]);
                ("reach", [ Text_value "subject"; Text_value "held" ]);
              ];
            values = None;
          };
        ];
      ] );
    ( "Errors_codes_transport_codes_item",
      [
        [
          {
            kind = Object_kind;
            required = [ "code"; "docs"; "status" ];
            allowed = Some [ "code"; "docs"; "status"; "limitRefusals" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "code"; "docs"; "statusFrom" ];
            allowed = Some [ "code"; "docs"; "statusFrom" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "code"; "docs" ];
            allowed = Some [ "code"; "docs" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Anchored_text_answer",
      [
        [
          {
            kind = Object_kind;
            required = [ "text"; "items"; "kind"; "method" ];
            allowed = None;
            fixed =
              [
                ("kind", [ Text_value "extracted" ]);
                ( "method",
                  [
                    Text_value "pdf-text-layer";
                    Text_value "table";
                    Text_value "form";
                    Text_value "ocr";
                    Text_value "transcribed";
                  ] );
                ( "pdfClass",
                  [
                    Text_value "A";
                    Text_value "B";
                    Text_value "C";
                    Text_value "D";
                    Text_value "E";
                    Text_value "F";
                    Text_value "G";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "kind"; "declined" ];
            allowed = None;
            fixed =
              [
                ("kind", [ Text_value "declined" ]);
                ( "declined",
                  [
                    Text_value "no-text-layer";
                    Text_value "encrypted";
                    Text_value "corrupt";
                    Text_value "too-large";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "kind" ];
            allowed = None;
            fixed = [ ("kind", [ Text_value "not-yet"; Text_value "no-map" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Extraction_outcome",
      [
        [
          {
            kind = Object_kind;
            required = [ "text"; "items"; "kind"; "method" ];
            allowed = None;
            fixed =
              [
                ("kind", [ Text_value "extracted" ]);
                ( "method",
                  [
                    Text_value "pdf-text-layer";
                    Text_value "table";
                    Text_value "form";
                    Text_value "ocr";
                    Text_value "transcribed";
                  ] );
                ( "pdfClass",
                  [
                    Text_value "A";
                    Text_value "B";
                    Text_value "C";
                    Text_value "D";
                    Text_value "E";
                    Text_value "F";
                    Text_value "G";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "kind"; "declined" ];
            allowed = None;
            fixed =
              [
                ("kind", [ Text_value "declined" ]);
                ( "declined",
                  [
                    Text_value "no-text-layer";
                    Text_value "encrypted";
                    Text_value "corrupt";
                    Text_value "too-large";
                  ] );
              ];
            values = None;
          };
        ];
      ] );
    ( "Page_anchored_text",
      [
        [
          {
            kind = Object_kind;
            required = [ "text"; "lines"; "method" ];
            allowed =
              Some
                [
                  "text";
                  "lines";
                  "method";
                  "pdfClass";
                  "ocrConfidence";
                  "unreadPages";
                ];
            fixed =
              [
                ( "method",
                  [
                    Text_value "pdf-text-layer";
                    Text_value "table";
                    Text_value "form";
                    Text_value "ocr";
                    Text_value "transcribed";
                  ] );
                ( "pdfClass",
                  [
                    Text_value "A";
                    Text_value "B";
                    Text_value "C";
                    Text_value "D";
                    Text_value "E";
                    Text_value "F";
                    Text_value "G";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "declined" ];
            allowed = Some [ "declined" ];
            fixed =
              [
                ( "declined",
                  [
                    Text_value "no-text-layer";
                    Text_value "encrypted";
                    Text_value "corrupt";
                    Text_value "too-large";
                  ] );
              ];
            values = None;
          };
        ];
      ] );
    ( "Bus_stream_message",
      [
        [
          {
            kind = Object_kind;
            required = [ "event"; "id"; "data" ];
            allowed = Some [ "event"; "id"; "data" ];
            fixed = [ ("event", [ Text_value "bus-event" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "event"; "data" ];
            allowed = Some [ "event"; "data" ];
            fixed = [ ("event", [ Text_value "ping" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Conformance_driver_line_emission_emission_state",
      [
        [
          {
            kind = Object_kind;
            required = [ "status" ];
            allowed = Some [ "status" ];
            fixed = [ ("status", [ Text_value "pending" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "status"; "value" ];
            allowed = Some [ "status"; "value" ];
            fixed = [ ("status", [ Text_value "ready" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "status"; "error" ];
            allowed = Some [ "status"; "error" ];
            fixed = [ ("status", [ Text_value "failed" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Resource_descriptor_representations",
      [
        [
          {
            kind = Object_kind;
            required = [ "mediaType" ];
            allowed = None;
            fixed =
              [
                ( "rel",
                  [
                    Text_value "display";
                    Text_value "source";
                    Text_value "thumbnail";
                    Text_value "preview";
                    Text_value "optimized";
                    Text_value "anchored-text";
                    Text_value "other";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = List_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Incoming_reference",
      [
        [
          {
            kind = Object_kind;
            required = [ "kind"; "id"; "target" ];
            allowed = None;
            fixed = [ ("kind", [ Text_value "annotation" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "kind"; "conversationId" ];
            allowed = None;
            fixed = [ ("kind", [ Text_value "conversation" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Job_stored_progress",
      [
        [
          {
            kind = Object_kind;
            required = [ "percentage" ];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [];
            allowed = Some [];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Conformance_step",
      [
        [
          {
            kind = Object_kind;
            required = [ "let" ];
            allowed = Some [ "let" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "driver" ];
            allowed = Some [ "driver"; "with"; "returns"; "fails"; "as" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "abandon" ];
            allowed = Some [ "abandon" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "settles" ];
            allowed = Some [ "settles"; "returns"; "fails"; "abandoned" ];
            fixed = [ ("abandoned", [ Boolean_value true ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "wire" ];
            allowed =
              Some
                [
                  "wire";
                  "at";
                  "status";
                  "params";
                  "body";
                  "token";
                  "headers";
                  "answer";
                  "as";
                  "follows";
                  "waited";
                ];
            fixed =
              [
                ( "at",
                  [
                    Text_value "arrival"; Text_value "answer"; Text_value "live";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "carried"; "is" ];
            allowed = Some [ "carried"; "is" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "closed" ];
            allowed = Some [ "closed" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "progress" ];
            allowed = Some [ "progress" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "state" ];
            allowed = Some [ "state" ];
            fixed =
              [
                ( "state",
                  [
                    Text_value "initial";
                    Text_value "connecting";
                    Text_value "open";
                    Text_value "reconnecting";
                    Text_value "degraded";
                    Text_value "unauthenticated";
                    Text_value "closed";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "stays" ];
            allowed = Some [ "stays" ];
            fixed =
              [
                ( "stays",
                  [
                    Text_value "initial";
                    Text_value "connecting";
                    Text_value "open";
                    Text_value "reconnecting";
                    Text_value "degraded";
                    Text_value "unauthenticated";
                    Text_value "closed";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "frame"; "is" ];
            allowed = Some [ "frame"; "is" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "frames"; "count" ];
            allowed = Some [ "frames"; "count" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "error" ];
            allowed = Some [ "error" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "backend" ];
            allowed = Some [ "backend"; "with"; "turnedAway" ];
            fixed =
              [
                ( "backend",
                  [
                    Text_value "listen";
                    Text_value "emit";
                    Text_value "record";
                    Text_value "content";
                    Text_value "description";
                    Text_value "annotations";
                    Text_value "representation";
                    Text_value "conversation";
                    Text_value "conversation-run";
                    Text_value "uploaded";
                    Text_value "added";
                    Text_value "address-opened";
                    Text_value "refuse";
                    Text_value "unanswered";
                    Text_value "answer-lost";
                    Text_value "hold";
                    Text_value "release";
                    Text_value "rechunk";
                    Text_value "carry";
                    Text_value "cut";
                    Text_value "down";
                    Text_value "up";
                    Text_value "archivist";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "quiet" ];
            allowed = Some [ "quiet" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "observe"; "as" ];
            allowed = Some [ "observe"; "as" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "leave" ];
            allowed = Some [ "leave" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "reaches"; "state" ];
            allowed = Some [ "reaches"; "state" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "holds"; "state" ];
            allowed = Some [ "holds"; "state" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "completes" ];
            allowed = Some [ "completes" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "fetch"; "as" ];
            allowed = Some [ "fetch"; "payload"; "as" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "fetch" ];
            allowed = Some [ "fetch"; "params"; "status" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "fetches" ];
            allowed = Some [ "fetches" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "scopes" ];
            allowed = Some [ "scopes" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "claimed" ];
            allowed = Some [ "claimed" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "refused" ];
            allowed = Some [ "refused" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "signalled" ];
            allowed = Some [ "signalled" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "stalled" ];
            allowed = Some [ "stalled" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Mcp_tools_tools_item_arguments_item",
      [
        [
          {
            kind = Object_kind;
            required = [ "from"; "member" ];
            allowed = Some [ "from"; "member"; "optional" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "name"; "required"; "schema" ];
            allowed = Some [ "name"; "required"; "schema" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "name"; "required"; "listOf" ];
            allowed = Some [ "name"; "required"; "listOf" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "name"; "required"; "own" ];
            allowed = Some [ "name"; "required"; "own" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Mcp_tools_tools_item_result_members_members_value",
      [
        [
          {
            kind = Object_kind;
            required = [ "from"; "member"; "required" ];
            allowed = Some [ "from"; "member"; "required" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "required"; "schema" ];
            allowed = Some [ "required"; "schema" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "required"; "listOf" ];
            allowed = Some [ "required"; "listOf" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "required"; "own" ];
            allowed = Some [ "required"; "own" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Job_complete_command",
      [
        [
          {
            kind = Object_kind;
            required = [ "resourceId"; "jobId"; "jobType" ];
            allowed = None;
            fixed = [ ("jobType", [ Text_value "mark" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "resourceId"; "jobId"; "jobType" ];
            allowed = None;
            fixed = [ ("jobType", [ Text_value "yield" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Job_queued_event",
      [
        [
          {
            kind = Object_kind;
            required = [ "jobId"; "jobType"; "resourceId"; "userId"; "params" ];
            allowed = None;
            fixed = [ ("jobType", [ Text_value "mark" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "jobId"; "jobType"; "resourceId"; "userId"; "params" ];
            allowed = None;
            fixed = [ ("jobType", [ Text_value "yield" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Annotation_target_value",
      [
        [
          {
            kind = Text_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "source" ];
            allowed = None;
            fixed = [ ("type", [ Text_value "SpecificResource" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Annotation_body",
      [
        [
          {
            kind = Object_kind;
            required = [ "type"; "value" ];
            allowed = None;
            fixed =
              [
                ("type", [ Text_value "TextualBody" ]);
                ( "purpose",
                  [
                    Text_value "assessing";
                    Text_value "bookmarking";
                    Text_value "classifying";
                    Text_value "commenting";
                    Text_value "describing";
                    Text_value "editing";
                    Text_value "highlighting";
                    Text_value "identifying";
                    Text_value "linking";
                    Text_value "moderating";
                    Text_value "questioning";
                    Text_value "replying";
                    Text_value "tagging";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "type"; "source" ];
            allowed = None;
            fixed =
              [
                ("type", [ Text_value "SpecificResource" ]);
                ( "purpose",
                  [
                    Text_value "assessing";
                    Text_value "bookmarking";
                    Text_value "classifying";
                    Text_value "commenting";
                    Text_value "describing";
                    Text_value "editing";
                    Text_value "highlighting";
                    Text_value "identifying";
                    Text_value "linking";
                    Text_value "moderating";
                    Text_value "questioning";
                    Text_value "replying";
                    Text_value "tagging";
                  ] );
              ];
            values = None;
          };
        ];
      ] );
    ( "Client_option_defaults_defaults_item_schema_reference_type_arguments_value",
      [
        [
          {
            kind = Object_kind;
            required = [ "typeParameter" ];
            allowed = Some [ "typeParameter" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "decided" ];
            allowed = Some [ "decided" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Worker_engine_config",
      [
        [
          {
            kind = Object_kind;
            required = [ "engine"; "jobs"; "baseUrl" ];
            allowed = Some [ "engine"; "jobs"; "baseUrl"; "apiKeyEnv" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "reads" ];
            allowed = Some [ "reads" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Annotation_bodies",
      [
        [
          {
            kind = Object_kind;
            required = [ "type"; "value" ];
            allowed = None;
            fixed =
              [
                ("type", [ Text_value "TextualBody" ]);
                ( "purpose",
                  [
                    Text_value "assessing";
                    Text_value "bookmarking";
                    Text_value "classifying";
                    Text_value "commenting";
                    Text_value "describing";
                    Text_value "editing";
                    Text_value "highlighting";
                    Text_value "identifying";
                    Text_value "linking";
                    Text_value "moderating";
                    Text_value "questioning";
                    Text_value "replying";
                    Text_value "tagging";
                  ] );
              ];
            values = None;
          };
          {
            kind = Object_kind;
            required = [ "type"; "source" ];
            allowed = None;
            fixed =
              [
                ("type", [ Text_value "SpecificResource" ]);
                ( "purpose",
                  [
                    Text_value "assessing";
                    Text_value "bookmarking";
                    Text_value "classifying";
                    Text_value "commenting";
                    Text_value "describing";
                    Text_value "editing";
                    Text_value "highlighting";
                    Text_value "identifying";
                    Text_value "linking";
                    Text_value "moderating";
                    Text_value "questioning";
                    Text_value "replying";
                    Text_value "tagging";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = List_kind;
            required = [];
            allowed = None;
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Job",
      [
        [
          {
            kind = Object_kind;
            required = [ "status"; "metadata"; "params" ];
            allowed = Some [ "status"; "metadata"; "params" ];
            fixed = [ ("status", [ Text_value "pending" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required =
              [ "status"; "metadata"; "params"; "startedAt"; "progress" ];
            allowed =
              Some
                [
                  "status";
                  "metadata";
                  "params";
                  "startedAt";
                  "progress";
                  "cancelRequestedBy";
                ];
            fixed = [ ("status", [ Text_value "running" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required =
              [
                "status";
                "metadata";
                "params";
                "startedAt";
                "completedAt";
                "result";
              ];
            allowed =
              Some
                [
                  "status";
                  "metadata";
                  "params";
                  "startedAt";
                  "completedAt";
                  "result";
                ];
            fixed = [ ("status", [ Text_value "complete" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required =
              [ "status"; "metadata"; "params"; "completedAt"; "error" ];
            allowed =
              Some
                [
                  "status";
                  "metadata";
                  "params";
                  "startedAt";
                  "completedAt";
                  "error";
                  "failureClass";
                ];
            fixed =
              [
                ("status", [ Text_value "failed" ]);
                ( "failureClass",
                  [
                    Text_value "transient";
                    Text_value "deterministic";
                    Text_value "withheld";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "status"; "metadata"; "params"; "completedAt" ];
            allowed =
              Some
                [
                  "status";
                  "metadata";
                  "params";
                  "startedAt";
                  "completedAt";
                  "cancelledBy";
                ];
            fixed = [ ("status", [ Text_value "cancelled" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Mcp_tools_tools_item_result",
      [
        [
          {
            kind = Object_kind;
            required = [ "component" ];
            allowed = Some [ "component" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "members" ];
            allowed = Some [ "members" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Body_operation",
      [
        [
          {
            kind = Object_kind;
            required = [ "op"; "item" ];
            allowed = None;
            fixed = [ ("op", [ Text_value "add" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "op"; "item" ];
            allowed = None;
            fixed = [ ("op", [ Text_value "remove" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "op"; "oldItem"; "newItem" ];
            allowed = None;
            fixed = [ ("op", [ Text_value "replace" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Client_option_defaults_defaults_item_schema",
      [
        [
          {
            kind = Object_kind;
            required = [ "$ref" ];
            allowed = Some [ "$ref"; "typeArguments" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "type"; "description" ];
            allowed =
              Some [ "type"; "minimum"; "maximum"; "format"; "description" ];
            fixed =
              [
                ( "type",
                  [
                    Text_value "integer";
                    Text_value "string";
                    Text_value "boolean";
                  ] );
                ("format", [ Text_value "date-time" ]);
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "typeParameter" ];
            allowed = Some [ "typeParameter" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "decided" ];
            allowed = Some [ "decided" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
    ( "Gathered_context_focus",
      [
        [
          {
            kind = Object_kind;
            required = [ "kind"; "annotation"; "sourceResource" ];
            allowed = None;
            fixed = [ ("kind", [ Text_value "annotation" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "kind"; "resource" ];
            allowed = None;
            fixed = [ ("kind", [ Text_value "resource" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Knowledge_graph_nodes_item",
      [
        [
          {
            kind = Object_kind;
            required = [ "id"; "type"; "label" ];
            allowed = None;
            fixed = [ ("type", [ Text_value "resource" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "id"; "type"; "label"; "annotation" ];
            allowed = None;
            fixed = [ ("type", [ Text_value "annotation" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Yield_job_params",
      [
        [
          {
            kind = Object_kind;
            required = [ "yields"; "title"; "storageUri"; "context" ];
            allowed = None;
            fixed =
              [
                ("yields", [ Text_value "resource" ]);
                ( "outputMediaType",
                  [
                    Text_value "text/plain";
                    Text_value "text/markdown";
                    Text_value "text/html";
                    Text_value "text/css";
                    Text_value "text/csv";
                    Text_value "text/xml";
                    Text_value "application/json";
                    Text_value "application/xml";
                    Text_value "application/yaml";
                    Text_value "application/x-yaml";
                    Text_value "application/pdf";
                    Text_value "application/msword";
                    Text_value
                      "application/vnd.openxmlformats-officedocument.wordprocessingml.document";
                    Text_value "application/vnd.ms-excel";
                    Text_value
                      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
                    Text_value "application/vnd.ms-powerpoint";
                    Text_value
                      "application/vnd.openxmlformats-officedocument.presentationml.presentation";
                    Text_value "application/zip";
                    Text_value "application/gzip";
                    Text_value "application/x-tar";
                    Text_value "application/x-7z-compressed";
                    Text_value "application/octet-stream";
                    Text_value "application/wasm";
                    Text_value "image/png";
                    Text_value "image/jpeg";
                    Text_value "image/gif";
                    Text_value "image/webp";
                    Text_value "image/svg+xml";
                    Text_value "image/bmp";
                    Text_value "image/tiff";
                    Text_value "image/x-icon";
                    Text_value "application/vnd.apple.drawing";
                    Text_value "application/vnd.xynolog.anchored-text+json";
                    Text_value "video/mp4";
                    Text_value "video/mpeg";
                    Text_value "video/webm";
                    Text_value "video/ogg";
                    Text_value "video/quicktime";
                    Text_value "video/x-msvideo";
                    Text_value "audio/mpeg";
                    Text_value "audio/wav";
                    Text_value "audio/ogg";
                    Text_value "audio/webm";
                    Text_value "audio/aac";
                    Text_value "audio/flac";
                    Text_value "audio/mp4";
                    Text_value "text/javascript";
                    Text_value "application/javascript";
                    Text_value "text/x-typescript";
                    Text_value "application/typescript";
                    Text_value "text/x-python";
                    Text_value "text/x-java";
                    Text_value "text/x-c";
                    Text_value "text/x-c++";
                    Text_value "text/x-csharp";
                    Text_value "text/x-go";
                    Text_value "text/x-rust";
                    Text_value "text/x-ruby";
                    Text_value "text/x-php";
                    Text_value "text/x-swift";
                    Text_value "text/x-kotlin";
                    Text_value "text/x-shell";
                    Text_value "font/woff";
                    Text_value "font/woff2";
                    Text_value "font/ttf";
                    Text_value "font/otf";
                  ] );
              ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "yields"; "mediaType" ];
            allowed = Some [ "yields"; "mediaType"; "replaces" ];
            fixed =
              [
                ("yields", [ Text_value "anchored-text" ]);
                ("mediaType", [ Text_value "application/pdf" ]);
              ];
            values = None;
          };
        ];
      ] );
    ( "Conformance_held_job_description",
      [
        [
          {
            kind = Object_kind;
            required = [ "motivation" ];
            allowed =
              Some [ "motivation"; "instructions"; "density"; "sourceLanguage" ];
            fixed = [ ("motivation", [ Text_value "highlighting" ]) ];
            values = None;
          };
          {
            kind = Object_kind;
            required = [ "motivation" ];
            allowed =
              Some
                [
                  "motivation";
                  "instructions";
                  "tone";
                  "density";
                  "language";
                  "sourceLanguage";
                ];
            fixed =
              [
                ("motivation", [ Text_value "commenting" ]);
                ( "tone",
                  [
                    Text_value "scholarly";
                    Text_value "explanatory";
                    Text_value "conversational";
                    Text_value "technical";
                  ] );
              ];
            values = None;
          };
          {
            kind = Object_kind;
            required = [ "motivation" ];
            allowed =
              Some
                [
                  "motivation";
                  "instructions";
                  "tone";
                  "density";
                  "language";
                  "sourceLanguage";
                ];
            fixed =
              [
                ("motivation", [ Text_value "assessing" ]);
                ( "tone",
                  [
                    Text_value "analytical";
                    Text_value "critical";
                    Text_value "balanced";
                    Text_value "constructive";
                  ] );
              ];
            values = None;
          };
          {
            kind = Object_kind;
            required = [ "motivation"; "entityTypes" ];
            allowed =
              Some
                [
                  "motivation";
                  "entityTypes";
                  "includeDescriptiveReferences";
                  "language";
                  "sourceLanguage";
                ];
            fixed = [ ("motivation", [ Text_value "linking" ]) ];
            values = None;
          };
          {
            kind = Object_kind;
            required = [ "motivation"; "schemaId"; "categories" ];
            allowed =
              Some
                [
                  "motivation";
                  "schemaId";
                  "categories";
                  "language";
                  "sourceLanguage";
                ];
            fixed = [ ("motivation", [ Text_value "tagging" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "yields"; "title"; "storageUri"; "context" ];
            allowed = None;
            fixed =
              [
                ("yields", [ Text_value "resource" ]);
                ( "outputMediaType",
                  [
                    Text_value "text/plain";
                    Text_value "text/markdown";
                    Text_value "text/html";
                    Text_value "text/css";
                    Text_value "text/csv";
                    Text_value "text/xml";
                    Text_value "application/json";
                    Text_value "application/xml";
                    Text_value "application/yaml";
                    Text_value "application/x-yaml";
                    Text_value "application/pdf";
                    Text_value "application/msword";
                    Text_value
                      "application/vnd.openxmlformats-officedocument.wordprocessingml.document";
                    Text_value "application/vnd.ms-excel";
                    Text_value
                      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
                    Text_value "application/vnd.ms-powerpoint";
                    Text_value
                      "application/vnd.openxmlformats-officedocument.presentationml.presentation";
                    Text_value "application/zip";
                    Text_value "application/gzip";
                    Text_value "application/x-tar";
                    Text_value "application/x-7z-compressed";
                    Text_value "application/octet-stream";
                    Text_value "application/wasm";
                    Text_value "image/png";
                    Text_value "image/jpeg";
                    Text_value "image/gif";
                    Text_value "image/webp";
                    Text_value "image/svg+xml";
                    Text_value "image/bmp";
                    Text_value "image/tiff";
                    Text_value "image/x-icon";
                    Text_value "application/vnd.apple.drawing";
                    Text_value "application/vnd.xynolog.anchored-text+json";
                    Text_value "video/mp4";
                    Text_value "video/mpeg";
                    Text_value "video/webm";
                    Text_value "video/ogg";
                    Text_value "video/quicktime";
                    Text_value "video/x-msvideo";
                    Text_value "audio/mpeg";
                    Text_value "audio/wav";
                    Text_value "audio/ogg";
                    Text_value "audio/webm";
                    Text_value "audio/aac";
                    Text_value "audio/flac";
                    Text_value "audio/mp4";
                    Text_value "text/javascript";
                    Text_value "application/javascript";
                    Text_value "text/x-typescript";
                    Text_value "application/typescript";
                    Text_value "text/x-python";
                    Text_value "text/x-java";
                    Text_value "text/x-c";
                    Text_value "text/x-c++";
                    Text_value "text/x-csharp";
                    Text_value "text/x-go";
                    Text_value "text/x-rust";
                    Text_value "text/x-ruby";
                    Text_value "text/x-php";
                    Text_value "text/x-swift";
                    Text_value "text/x-kotlin";
                    Text_value "text/x-shell";
                    Text_value "font/woff";
                    Text_value "font/woff2";
                    Text_value "font/ttf";
                    Text_value "font/otf";
                  ] );
              ];
            values = None;
          };
          {
            kind = Object_kind;
            required = [ "yields"; "mediaType" ];
            allowed = Some [ "yields"; "mediaType"; "replaces" ];
            fixed =
              [
                ("yields", [ Text_value "anchored-text" ]);
                ("mediaType", [ Text_value "application/pdf" ]);
              ];
            values = None;
          };
        ];
      ] );
    ( "Job_create_command",
      [
        [
          {
            kind = Object_kind;
            required = [ "jobType"; "resourceId"; "params" ];
            allowed =
              Some [ "_userId"; "_roles"; "jobType"; "resourceId"; "params" ];
            fixed = [ ("jobType", [ Text_value "mark" ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "jobType"; "params" ];
            allowed =
              Some [ "_userId"; "_roles"; "jobType"; "resourceId"; "params" ];
            fixed = [ ("jobType", [ Text_value "yield" ]) ];
            values = None;
          };
        ];
      ] );
    ( "Conformance_driver_line",
      [
        [
          {
            kind = Object_kind;
            required = [ "ready" ];
            allowed = Some [ "ready" ];
            fixed = [ ("ready", [ Boolean_value true ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "id"; "ok" ];
            allowed = Some [ "id"; "ok" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "id"; "error" ];
            allowed = Some [ "id"; "error" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "id"; "abandoned" ];
            allowed = Some [ "id"; "abandoned" ];
            fixed = [ ("abandoned", [ Boolean_value true ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "id"; "unsupported" ];
            allowed = Some [ "id"; "unsupported" ];
            fixed = [ ("unsupported", [ Boolean_value true ]) ];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "id"; "misuse" ];
            allowed = Some [ "id"; "misuse" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "state" ];
            allowed = Some [ "state" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "frame" ];
            allowed = Some [ "frame" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "error" ];
            allowed = Some [ "error" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "progress" ];
            allowed = Some [ "progress" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "emission" ];
            allowed = Some [ "emission" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "completed" ];
            allowed = Some [ "completed" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "claimed" ];
            allowed = Some [ "claimed" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "refused" ];
            allowed = Some [ "refused" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "signalled" ];
            allowed = Some [ "signalled" ];
            fixed = [];
            values = None;
          };
        ];
        [
          {
            kind = Object_kind;
            required = [ "stalled" ];
            allowed = Some [ "stalled" ];
            fixed = [];
            values = None;
          };
        ];
      ] );
  ]
