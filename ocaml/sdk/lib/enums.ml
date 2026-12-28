(* Generated from the string enums among the schemas protocol/specs/src roots, its client types and its tables; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/enums.ml) *)

module Added_representation_role = struct
  type t = Source | Thumbnail | Preview | Optimized | Other

  let to_string = function
    | Source -> "source"
    | Thumbnail -> "thumbnail"
    | Preview -> "preview"
    | Optimized -> "optimized"
    | Other -> "other"

  let of_string = function
    | "source" -> Some Source
    | "thumbnail" -> Some Thumbnail
    | "preview" -> Some Preview
    | "optimized" -> Some Optimized
    | "other" -> Some Other
    | _ -> None
end

module Api_version = struct
  type t = Control_xynolog_org_v1alpha1

  let to_string = function
    | Control_xynolog_org_v1alpha1 -> "control.xynolog.org/v1alpha1"

  let of_string = function
    | "control.xynolog.org/v1alpha1" -> Some Control_xynolog_org_v1alpha1
    | _ -> None
end

module Body_purpose = struct
  type t =
    | Assessing
    | Bookmarking
    | Classifying
    | Commenting
    | Describing
    | Editing
    | Highlighting
    | Identifying
    | Linking
    | Moderating
    | Questioning
    | Replying
    | Tagging

  let to_string = function
    | Assessing -> "assessing"
    | Bookmarking -> "bookmarking"
    | Classifying -> "classifying"
    | Commenting -> "commenting"
    | Describing -> "describing"
    | Editing -> "editing"
    | Highlighting -> "highlighting"
    | Identifying -> "identifying"
    | Linking -> "linking"
    | Moderating -> "moderating"
    | Questioning -> "questioning"
    | Replying -> "replying"
    | Tagging -> "tagging"

  let of_string = function
    | "assessing" -> Some Assessing
    | "bookmarking" -> Some Bookmarking
    | "classifying" -> Some Classifying
    | "commenting" -> Some Commenting
    | "describing" -> Some Describing
    | "editing" -> Some Editing
    | "highlighting" -> Some Highlighting
    | "identifying" -> Some Identifying
    | "linking" -> Some Linking
    | "moderating" -> Some Moderating
    | "questioning" -> Some Questioning
    | "replying" -> Some Replying
    | "tagging" -> Some Tagging
    | _ -> None
end

module Control_sender = struct
  type t = Client | Launcher

  let to_string = function Client -> "client" | Launcher -> "launcher"

  let of_string = function
    | "client" -> Some Client
    | "launcher" -> Some Launcher
    | _ -> None
end

module Conversation_run_state = struct
  type t = Open | Answered | Failed | Stopped

  let to_string = function
    | Open -> "open"
    | Answered -> "answered"
    | Failed -> "failed"
    | Stopped -> "stopped"

  let of_string = function
    | "open" -> Some Open
    | "answered" -> Some Answered
    | "failed" -> Some Failed
    | "stopped" -> Some Stopped
    | _ -> None
end

module Derived_text_media_type = struct
  type t = Application_pdf

  let to_string = function Application_pdf -> "application/pdf"

  let of_string = function
    | "application/pdf" -> Some Application_pdf
    | _ -> None
end

module Extraction_declined_reason = struct
  type t =
    | No_text_layer
    | Encrypted
    | Corrupt
    | Too_large
    | Language_not_taken

  let to_string = function
    | No_text_layer -> "no-text-layer"
    | Encrypted -> "encrypted"
    | Corrupt -> "corrupt"
    | Too_large -> "too-large"
    | Language_not_taken -> "language-not-taken"

  let of_string = function
    | "no-text-layer" -> Some No_text_layer
    | "encrypted" -> Some Encrypted
    | "corrupt" -> Some Corrupt
    | "too-large" -> Some Too_large
    | "language-not-taken" -> Some Language_not_taken
    | _ -> None
end

module Extraction_method = struct
  type t = Pdf_text_layer | Table | Form | Ocr | Transcribed

  let to_string = function
    | Pdf_text_layer -> "pdf-text-layer"
    | Table -> "table"
    | Form -> "form"
    | Ocr -> "ocr"
    | Transcribed -> "transcribed"

  let of_string = function
    | "pdf-text-layer" -> Some Pdf_text_layer
    | "table" -> Some Table
    | "form" -> Some Form
    | "ocr" -> Some Ocr
    | "transcribed" -> Some Transcribed
    | _ -> None
end

module Failure_class = struct
  type t = Transient | Deterministic | Withheld

  let to_string = function
    | Transient -> "transient"
    | Deterministic -> "deterministic"
    | Withheld -> "withheld"

  let of_string = function
    | "transient" -> Some Transient
    | "deterministic" -> Some Deterministic
    | "withheld" -> Some Withheld
    | _ -> None
end

module Given_text_kind = struct
  type t = Instructions | Tool_definitions

  let to_string = function
    | Instructions -> "instructions"
    | Tool_definitions -> "tool-definitions"

  let of_string = function
    | "instructions" -> Some Instructions
    | "tool-definitions" -> Some Tool_definitions
    | _ -> None
end

module Inference_provider = struct
  type t = Anthropic | Google | Llamacpp | Ollama | Openai | Together | Vllm

  let to_string = function
    | Anthropic -> "anthropic"
    | Google -> "google"
    | Llamacpp -> "llamacpp"
    | Ollama -> "ollama"
    | Openai -> "openai"
    | Together -> "together"
    | Vllm -> "vllm"

  let of_string = function
    | "anthropic" -> Some Anthropic
    | "google" -> Some Google
    | "llamacpp" -> Some Llamacpp
    | "ollama" -> Some Ollama
    | "openai" -> Some Openai
    | "together" -> Some Together
    | "vllm" -> Some Vllm
    | _ -> None
end

module Job_rule = struct
  type t = Resource_text

  let to_string = function Resource_text -> "resource-text"
  let of_string = function "resource-text" -> Some Resource_text | _ -> None
end

module Job_type = struct
  type t = Mark | Yield

  let to_string = function Mark -> "mark" | Yield -> "yield"

  let of_string = function
    | "mark" -> Some Mark
    | "yield" -> Some Yield
    | _ -> None
end

module Job_yield = struct
  type t = Resource | Anchored_text

  let to_string = function
    | Resource -> "resource"
    | Anchored_text -> "anchored-text"

  let of_string = function
    | "resource" -> Some Resource
    | "anchored-text" -> Some Anchored_text
    | _ -> None
end

module Kb_placement = struct
  type t = Local | Codespace

  let to_string = function Local -> "local" | Codespace -> "codespace"

  let of_string = function
    | "local" -> Some Local
    | "codespace" -> Some Codespace
    | _ -> None
end

module Librarian_model_asked = struct
  type t = Unasked | Answered | Failed

  let to_string = function
    | Unasked -> "unasked"
    | Answered -> "answered"
    | Failed -> "failed"

  let of_string = function
    | "unasked" -> Some Unasked
    | "answered" -> Some Answered
    | "failed" -> Some Failed
    | _ -> None
end

module Librarian_store_asked = struct
  type t = Answered | Failed

  let to_string = function Answered -> "answered" | Failed -> "failed"

  let of_string = function
    | "answered" -> Some Answered
    | "failed" -> Some Failed
    | _ -> None
end

module Log_format = struct
  type t = Json | Simple

  let to_string = function Json -> "json" | Simple -> "simple"

  let of_string = function
    | "json" -> Some Json
    | "simple" -> Some Simple
    | _ -> None
end

module Log_level = struct
  type t = Error | Warn | Info | Http | Debug

  let to_string = function
    | Error -> "error"
    | Warn -> "warn"
    | Info -> "info"
    | Http -> "http"
    | Debug -> "debug"

  let of_string = function
    | "error" -> Some Error
    | "warn" -> Some Warn
    | "info" -> Some Info
    | "http" -> Some Http
    | "debug" -> Some Debug
    | _ -> None
end

module Made_as = struct
  type t = Message | Instructions | Tool_definitions

  let to_string = function
    | Message -> "message"
    | Instructions -> "instructions"
    | Tool_definitions -> "tool-definitions"

  let of_string = function
    | "message" -> Some Message
    | "instructions" -> Some Instructions
    | "tool-definitions" -> Some Tool_definitions
    | _ -> None
end

module Motivation = struct
  type t = Assessing | Commenting | Highlighting | Linking | Tagging

  let to_string = function
    | Assessing -> "assessing"
    | Commenting -> "commenting"
    | Highlighting -> "highlighting"
    | Linking -> "linking"
    | Tagging -> "tagging"

  let of_string = function
    | "assessing" -> Some Assessing
    | "commenting" -> Some Commenting
    | "highlighting" -> Some Highlighting
    | "linking" -> Some Linking
    | "tagging" -> Some Tagging
    | _ -> None
end

module Origin_learned = struct
  type t = Given | Read | Stated

  let to_string = function
    | Given -> "given"
    | Read -> "read"
    | Stated -> "stated"

  let of_string = function
    | "given" -> Some Given
    | "read" -> Some Read
    | "stated" -> Some Stated
    | _ -> None
end

module Output_stream = struct
  type t = Stdout | Stderr

  let to_string = function Stdout -> "stdout" | Stderr -> "stderr"

  let of_string = function
    | "stdout" -> Some Stdout
    | "stderr" -> Some Stderr
    | _ -> None
end

module Pdf_class = struct
  type t = A | B | C | D | E | F | G

  let to_string = function
    | A -> "A"
    | B -> "B"
    | C -> "C"
    | D -> "D"
    | E -> "E"
    | F -> "F"
    | G -> "G"

  let of_string = function
    | "A" -> Some A
    | "B" -> Some B
    | "C" -> Some C
    | "D" -> Some D
    | "E" -> Some E
    | "F" -> Some F
    | "G" -> Some G
    | _ -> None
end

module Run_end = struct
  type t = Failed | Stopped

  let to_string = function Failed -> "failed" | Stopped -> "stopped"

  let of_string = function
    | "failed" -> Some Failed
    | "stopped" -> Some Stopped
    | _ -> None
end

module Run_service = struct
  type t =
    | Archivist
    | Dispatcher
    | Gateway
    | Librarian
    | Smelter
    | Weaver
    | Worker

  let to_string = function
    | Archivist -> "archivist"
    | Dispatcher -> "dispatcher"
    | Gateway -> "gateway"
    | Librarian -> "librarian"
    | Smelter -> "smelter"
    | Weaver -> "weaver"
    | Worker -> "worker"

  let of_string = function
    | "archivist" -> Some Archivist
    | "dispatcher" -> Some Dispatcher
    | "gateway" -> Some Gateway
    | "librarian" -> Some Librarian
    | "smelter" -> Some Smelter
    | "weaver" -> Some Weaver
    | "worker" -> Some Worker
    | _ -> None
end

module Runtime = struct
  type t = Container | Podman | Docker

  let to_string = function
    | Container -> "container"
    | Podman -> "podman"
    | Docker -> "docker"

  let of_string = function
    | "container" -> Some Container
    | "podman" -> Some Podman
    | "docker" -> Some Docker
    | _ -> None
end

module Runtime_verdict = struct
  type t = Answers | Refuses | No_verdict

  let to_string = function
    | Answers -> "answers"
    | Refuses -> "refuses"
    | No_verdict -> "no-verdict"

  let of_string = function
    | "answers" -> Some Answers
    | "refuses" -> Some Refuses
    | "no-verdict" -> Some No_verdict
    | _ -> None
end

module Service_group = struct
  type t = Record | Index | Issuer | Knowledge_workers | Providers | Telemetry

  let to_string = function
    | Record -> "record"
    | Index -> "index"
    | Issuer -> "issuer"
    | Knowledge_workers -> "knowledge-workers"
    | Providers -> "providers"
    | Telemetry -> "telemetry"

  let of_string = function
    | "record" -> Some Record
    | "index" -> Some Index
    | "issuer" -> Some Issuer
    | "knowledge-workers" -> Some Knowledge_workers
    | "providers" -> Some Providers
    | "telemetry" -> Some Telemetry
    | _ -> None
end

module Service_role = struct
  type t =
    | Gateway
    | Archivist
    | Dispatcher
    | Messaging
    | Librarian
    | Smelter
    | Weaver
    | Graph
    | Vectors
    | Identity
    | Identity_store
    | Worker
    | Inference
    | Embedding
    | Collector
    | Traces
    | Metrics

  let to_string = function
    | Gateway -> "gateway"
    | Archivist -> "archivist"
    | Dispatcher -> "dispatcher"
    | Messaging -> "messaging"
    | Librarian -> "librarian"
    | Smelter -> "smelter"
    | Weaver -> "weaver"
    | Graph -> "graph"
    | Vectors -> "vectors"
    | Identity -> "identity"
    | Identity_store -> "identity-store"
    | Worker -> "worker"
    | Inference -> "inference"
    | Embedding -> "embedding"
    | Collector -> "collector"
    | Traces -> "traces"
    | Metrics -> "metrics"

  let of_string = function
    | "gateway" -> Some Gateway
    | "archivist" -> Some Archivist
    | "dispatcher" -> Some Dispatcher
    | "messaging" -> Some Messaging
    | "librarian" -> Some Librarian
    | "smelter" -> Some Smelter
    | "weaver" -> Some Weaver
    | "graph" -> Some Graph
    | "vectors" -> Some Vectors
    | "identity" -> Some Identity
    | "identity-store" -> Some Identity_store
    | "worker" -> Some Worker
    | "inference" -> Some Inference
    | "embedding" -> Some Embedding
    | "collector" -> Some Collector
    | "traces" -> Some Traces
    | "metrics" -> Some Metrics
    | _ -> None
end

module Stack_api_version = struct
  type t = Xynolog_org_v1alpha1

  let to_string = function Xynolog_org_v1alpha1 -> "xynolog.org/v1alpha1"

  let of_string = function
    | "xynolog.org/v1alpha1" -> Some Xynolog_org_v1alpha1
    | _ -> None
end

module Supported_media_type = struct
  type t =
    | Text_plain
    | Text_markdown
    | Text_html
    | Text_css
    | Text_csv
    | Text_xml
    | Application_json
    | Application_xml
    | Application_yaml
    | Application_x_yaml
    | Application_pdf
    | Application_msword
    | Application_vnd_openxmlformats_officedocument_wordprocessingml_document
    | Application_vnd_ms_excel
    | Application_vnd_openxmlformats_officedocument_spreadsheetml_sheet
    | Application_vnd_ms_powerpoint
    | Application_vnd_openxmlformats_officedocument_presentationml_presentation
    | Application_zip
    | Application_gzip
    | Application_x_tar
    | Application_x_7z_compressed
    | Application_octet_stream
    | Application_wasm
    | Image_png
    | Image_jpeg
    | Image_gif
    | Image_webp
    | Image_svg_plusxml
    | Image_bmp
    | Image_tiff
    | Image_x_icon
    | Application_vnd_apple_drawing
    | Application_vnd_xynolog_anchored_text_plusjson
    | Video_mp4
    | Video_mpeg
    | Video_webm
    | Video_ogg
    | Video_quicktime
    | Video_x_msvideo
    | Audio_mpeg
    | Audio_wav
    | Audio_ogg
    | Audio_webm
    | Audio_aac
    | Audio_flac
    | Audio_mp4
    | Text_javascript
    | Application_javascript
    | Text_x_typescript
    | Application_typescript
    | Text_x_python
    | Text_x_java
    | Text_x_c
    | Text_x_c_plus_plus
    | Text_x_csharp
    | Text_x_go
    | Text_x_rust
    | Text_x_ruby
    | Text_x_php
    | Text_x_swift
    | Text_x_kotlin
    | Text_x_shell
    | Font_woff
    | Font_woff2
    | Font_ttf
    | Font_otf

  let to_string = function
    | Text_plain -> "text/plain"
    | Text_markdown -> "text/markdown"
    | Text_html -> "text/html"
    | Text_css -> "text/css"
    | Text_csv -> "text/csv"
    | Text_xml -> "text/xml"
    | Application_json -> "application/json"
    | Application_xml -> "application/xml"
    | Application_yaml -> "application/yaml"
    | Application_x_yaml -> "application/x-yaml"
    | Application_pdf -> "application/pdf"
    | Application_msword -> "application/msword"
    | Application_vnd_openxmlformats_officedocument_wordprocessingml_document ->
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
    | Application_vnd_ms_excel -> "application/vnd.ms-excel"
    | Application_vnd_openxmlformats_officedocument_spreadsheetml_sheet ->
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    | Application_vnd_ms_powerpoint -> "application/vnd.ms-powerpoint"
    | Application_vnd_openxmlformats_officedocument_presentationml_presentation
      ->
        "application/vnd.openxmlformats-officedocument.presentationml.presentation"
    | Application_zip -> "application/zip"
    | Application_gzip -> "application/gzip"
    | Application_x_tar -> "application/x-tar"
    | Application_x_7z_compressed -> "application/x-7z-compressed"
    | Application_octet_stream -> "application/octet-stream"
    | Application_wasm -> "application/wasm"
    | Image_png -> "image/png"
    | Image_jpeg -> "image/jpeg"
    | Image_gif -> "image/gif"
    | Image_webp -> "image/webp"
    | Image_svg_plusxml -> "image/svg+xml"
    | Image_bmp -> "image/bmp"
    | Image_tiff -> "image/tiff"
    | Image_x_icon -> "image/x-icon"
    | Application_vnd_apple_drawing -> "application/vnd.apple.drawing"
    | Application_vnd_xynolog_anchored_text_plusjson ->
        "application/vnd.xynolog.anchored-text+json"
    | Video_mp4 -> "video/mp4"
    | Video_mpeg -> "video/mpeg"
    | Video_webm -> "video/webm"
    | Video_ogg -> "video/ogg"
    | Video_quicktime -> "video/quicktime"
    | Video_x_msvideo -> "video/x-msvideo"
    | Audio_mpeg -> "audio/mpeg"
    | Audio_wav -> "audio/wav"
    | Audio_ogg -> "audio/ogg"
    | Audio_webm -> "audio/webm"
    | Audio_aac -> "audio/aac"
    | Audio_flac -> "audio/flac"
    | Audio_mp4 -> "audio/mp4"
    | Text_javascript -> "text/javascript"
    | Application_javascript -> "application/javascript"
    | Text_x_typescript -> "text/x-typescript"
    | Application_typescript -> "application/typescript"
    | Text_x_python -> "text/x-python"
    | Text_x_java -> "text/x-java"
    | Text_x_c -> "text/x-c"
    | Text_x_c_plus_plus -> "text/x-c++"
    | Text_x_csharp -> "text/x-csharp"
    | Text_x_go -> "text/x-go"
    | Text_x_rust -> "text/x-rust"
    | Text_x_ruby -> "text/x-ruby"
    | Text_x_php -> "text/x-php"
    | Text_x_swift -> "text/x-swift"
    | Text_x_kotlin -> "text/x-kotlin"
    | Text_x_shell -> "text/x-shell"
    | Font_woff -> "font/woff"
    | Font_woff2 -> "font/woff2"
    | Font_ttf -> "font/ttf"
    | Font_otf -> "font/otf"

  let of_string = function
    | "text/plain" -> Some Text_plain
    | "text/markdown" -> Some Text_markdown
    | "text/html" -> Some Text_html
    | "text/css" -> Some Text_css
    | "text/csv" -> Some Text_csv
    | "text/xml" -> Some Text_xml
    | "application/json" -> Some Application_json
    | "application/xml" -> Some Application_xml
    | "application/yaml" -> Some Application_yaml
    | "application/x-yaml" -> Some Application_x_yaml
    | "application/pdf" -> Some Application_pdf
    | "application/msword" -> Some Application_msword
    | "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      ->
        Some
          Application_vnd_openxmlformats_officedocument_wordprocessingml_document
    | "application/vnd.ms-excel" -> Some Application_vnd_ms_excel
    | "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" ->
        Some Application_vnd_openxmlformats_officedocument_spreadsheetml_sheet
    | "application/vnd.ms-powerpoint" -> Some Application_vnd_ms_powerpoint
    | "application/vnd.openxmlformats-officedocument.presentationml.presentation"
      ->
        Some
          Application_vnd_openxmlformats_officedocument_presentationml_presentation
    | "application/zip" -> Some Application_zip
    | "application/gzip" -> Some Application_gzip
    | "application/x-tar" -> Some Application_x_tar
    | "application/x-7z-compressed" -> Some Application_x_7z_compressed
    | "application/octet-stream" -> Some Application_octet_stream
    | "application/wasm" -> Some Application_wasm
    | "image/png" -> Some Image_png
    | "image/jpeg" -> Some Image_jpeg
    | "image/gif" -> Some Image_gif
    | "image/webp" -> Some Image_webp
    | "image/svg+xml" -> Some Image_svg_plusxml
    | "image/bmp" -> Some Image_bmp
    | "image/tiff" -> Some Image_tiff
    | "image/x-icon" -> Some Image_x_icon
    | "application/vnd.apple.drawing" -> Some Application_vnd_apple_drawing
    | "application/vnd.xynolog.anchored-text+json" ->
        Some Application_vnd_xynolog_anchored_text_plusjson
    | "video/mp4" -> Some Video_mp4
    | "video/mpeg" -> Some Video_mpeg
    | "video/webm" -> Some Video_webm
    | "video/ogg" -> Some Video_ogg
    | "video/quicktime" -> Some Video_quicktime
    | "video/x-msvideo" -> Some Video_x_msvideo
    | "audio/mpeg" -> Some Audio_mpeg
    | "audio/wav" -> Some Audio_wav
    | "audio/ogg" -> Some Audio_ogg
    | "audio/webm" -> Some Audio_webm
    | "audio/aac" -> Some Audio_aac
    | "audio/flac" -> Some Audio_flac
    | "audio/mp4" -> Some Audio_mp4
    | "text/javascript" -> Some Text_javascript
    | "application/javascript" -> Some Application_javascript
    | "text/x-typescript" -> Some Text_x_typescript
    | "application/typescript" -> Some Application_typescript
    | "text/x-python" -> Some Text_x_python
    | "text/x-java" -> Some Text_x_java
    | "text/x-c" -> Some Text_x_c
    | "text/x-c++" -> Some Text_x_c_plus_plus
    | "text/x-csharp" -> Some Text_x_csharp
    | "text/x-go" -> Some Text_x_go
    | "text/x-rust" -> Some Text_x_rust
    | "text/x-ruby" -> Some Text_x_ruby
    | "text/x-php" -> Some Text_x_php
    | "text/x-swift" -> Some Text_x_swift
    | "text/x-kotlin" -> Some Text_x_kotlin
    | "text/x-shell" -> Some Text_x_shell
    | "font/woff" -> Some Font_woff
    | "font/woff2" -> Some Font_woff2
    | "font/ttf" -> Some Font_ttf
    | "font/otf" -> Some Font_otf
    | _ -> None
end

module System = struct
  type t = Macos | Windows | Other

  let to_string = function
    | Macos -> "macos"
    | Windows -> "windows"
    | Other -> "other"

  let of_string = function
    | "macos" -> Some Macos
    | "windows" -> Some Windows
    | "other" -> Some Other
    | _ -> None
end

module Tool_call_outcome = struct
  type t = Returned | Failed | Declined

  let to_string = function
    | Returned -> "returned"
    | Failed -> "failed"
    | Declined -> "declined"

  let of_string = function
    | "returned" -> Some Returned
    | "failed" -> Some Failed
    | "declined" -> Some Declined
    | _ -> None
end

module Anchor_method = struct
  type t = Unique_match | Context_recovered | First_of_many | Fuzzy_match

  let to_string = function
    | Unique_match -> "unique-match"
    | Context_recovered -> "context-recovered"
    | First_of_many -> "first-of-many"
    | Fuzzy_match -> "fuzzy-match"

  let of_string = function
    | "unique-match" -> Some Unique_match
    | "context-recovered" -> Some Context_recovered
    | "first-of-many" -> Some First_of_many
    | "fuzzy-match" -> Some Fuzzy_match
    | _ -> None
end

module Cache_status = struct
  type t = Pending | Ready | Failed

  let to_string = function
    | Pending -> "pending"
    | Ready -> "ready"
    | Failed -> "failed"

  let of_string = function
    | "pending" -> Some Pending
    | "ready" -> Some Ready
    | "failed" -> Some Failed
    | _ -> None
end

module Channel_name = struct
  type t =
    | Yield_created
    | Yield_cloned
    | Yield_updated
    | Yield_moved
    | Yield_representation_added
    | Yield_representation_removed
    | Yield_turn_added
    | Yield_create
    | Yield_clone_persist
    | Yield_update
    | Yield_clone
    | Yield_clone_token_requested
    | Yield_clone_resource_requested
    | Yield_clone_create
    | Yield_create_ok
    | Yield_create_failed
    | Yield_clone_persist_ok
    | Yield_clone_persist_failed
    | Yield_update_ok
    | Yield_update_failed
    | Yield_clone_token_generated
    | Yield_clone_token_failed
    | Yield_clone_resource_result
    | Yield_clone_resource_failed
    | Yield_clone_created
    | Yield_clone_create_failed
    | Yield_add_turn
    | Yield_add_turn_ok
    | Yield_add_turn_failed
    | Mark_added
    | Mark_removed
    | Mark_body_updated
    | Mark_entity_tag_added
    | Mark_entity_tag_removed
    | Mark_archived
    | Mark_unarchived
    | Mark_conversation_named
    | Mark_create_request
    | Mark_delete
    | Mark_update_body
    | Mark_archive
    | Mark_unarchive
    | Mark_update_entity_types
    | Mark_create_ok
    | Mark_create_failed
    | Mark_commit
    | Mark_commit_ok
    | Mark_commit_failed
    | Mark_delete_ok
    | Mark_delete_failed
    | Mark_archive_ok
    | Mark_archive_failed
    | Mark_unarchive_ok
    | Mark_unarchive_failed
    | Mark_update_entity_types_ok
    | Mark_update_entity_types_failed
    | Mark_name_conversation
    | Mark_name_conversation_ok
    | Mark_name_conversation_failed
    | Mark_body_update_failed
    | Mark_requested
    | Mark_submit
    | Mark_create_error
    | Mark_delete_error
    | Bind_body_error
    | Frame_entity_type_added
    | Frame_tag_schema_added
    | Frame_add_entity_type
    | Frame_add_tag_schema
    | Frame_entity_type_add_ok
    | Frame_entity_type_add_failed
    | Frame_tag_schema_add_ok
    | Frame_tag_schema_add_failed
    | Principal_profiled
    | Principal_profile
    | Bind_initiate
    | Bind_update_body
    | Bind_body_updated
    | Bind_body_update_failed
    | Match_search_requested
    | Match_search_results
    | Match_search_failed
    | Match_resources_requested
    | Match_resources_result
    | Match_resources_failed
    | Match_limits_requested
    | Match_limits_result
    | Match_limits_failed
    | Gather_requested
    | Gather_complete
    | Gather_failed
    | Gather_resource_requested
    | Gather_resource_complete
    | Gather_resource_failed
    | Gather_summary_requested
    | Gather_summary_result
    | Gather_summary_failed
    | Gather_referenced_by_requested
    | Gather_referenced_by_result
    | Gather_referenced_by_failed
    | Gather_limits_requested
    | Gather_limits_result
    | Gather_limits_failed
    | Browse_resource_requested
    | Browse_resource_result
    | Browse_resource_failed
    | Browse_resources_requested
    | Browse_resources_result
    | Browse_resources_failed
    | Browse_annotation_requested
    | Browse_annotation_result
    | Browse_annotation_failed
    | Browse_events_requested
    | Browse_events_result
    | Browse_events_failed
    | Browse_annotation_history_requested
    | Browse_annotation_history_result
    | Browse_annotation_history_failed
    | Browse_entity_types_requested
    | Browse_entity_types_result
    | Browse_entity_types_failed
    | Browse_tag_schemas_requested
    | Browse_tag_schemas_result
    | Browse_tag_schemas_failed
    | Browse_engines_requested
    | Browse_engines_result
    | Browse_engines_failed
    | Browse_profiles_requested
    | Browse_profiles_result
    | Browse_profiles_failed
    | Browse_kb_requested
    | Browse_kb_result
    | Browse_kb_failed
    | Browse_directory_requested
    | Browse_directory_result
    | Browse_directory_failed
    | Browse_conversations_requested
    | Browse_conversations_result
    | Browse_conversations_failed
    | Browse_click
    | Browse_resource_open
    | Browse_resource_viewed
    | Browse_entity_type_clicked
    | Panel_toggle
    | Panel_open
    | Panel_close
    | Shell_sidebar_toggle
    | Tabs_close
    | Tabs_reorder
    | Nav_link_clicked
    | Nav_push
    | Nav_external
    | Beckon_hover
    | Beckon_focus
    | Beckon_sparkle
    | Job_assigned
    | Job_cancel_accepted
    | Job_released
    | Job_completed
    | Job_failed
    | Job_cancelled
    | Job_append
    | Job_append_ok
    | Job_append_failed
    | Job_report_progress
    | Job_checkpoint
    | Job_announce
    | Job_status_requested
    | Job_list_requested
    | Job_create
    | Job_ask
    | Job_take
    | Job_claim
    | Job_settle
    | Job_cancel_requested
    | Job_register_workers
    | Job_workers_requested
    | Job_status_result
    | Job_status_failed
    | Job_list_result
    | Job_list_failed
    | Job_created
    | Job_create_failed
    | Job_ask_ok
    | Job_ask_failed
    | Job_take_ok
    | Job_take_failed
    | Job_claimed
    | Job_claim_failed
    | Job_settle_ok
    | Job_settle_failed
    | Job_cancel_ok
    | Job_cancel_failed
    | Job_register_workers_ok
    | Job_register_workers_failed
    | Job_workers_result
    | Job_workers_failed
    | Conversation_run_started
    | Conversation_tools_called
    | Conversation_tool_returned
    | Conversation_run_ended
    | Conversation_start_run
    | Conversation_start_run_ok
    | Conversation_start_run_failed
    | Conversation_call_tools
    | Conversation_call_tools_ok
    | Conversation_call_tools_failed
    | Conversation_return_tool
    | Conversation_return_tool_ok
    | Conversation_return_tool_failed
    | Conversation_end_run
    | Conversation_end_run_ok
    | Conversation_end_run_failed
    | Weave_applied
    | Smelt_settled
    | Weave_rebuild
    | Weave_rebuild_ok
    | Weave_rebuild_failed
    | Settings_theme_changed
    | Settings_line_numbers_toggled
    | Settings_locale_changed
    | Settings_hover_delay_changed
    | Bus_resume_gap
    | Session_joined
    | Session_left

  let to_string = function
    | Yield_created -> "yield:created"
    | Yield_cloned -> "yield:cloned"
    | Yield_updated -> "yield:updated"
    | Yield_moved -> "yield:moved"
    | Yield_representation_added -> "yield:representation-added"
    | Yield_representation_removed -> "yield:representation-removed"
    | Yield_turn_added -> "yield:turn-added"
    | Yield_create -> "yield:create"
    | Yield_clone_persist -> "yield:clone-persist"
    | Yield_update -> "yield:update"
    | Yield_clone -> "yield:clone"
    | Yield_clone_token_requested -> "yield:clone-token-requested"
    | Yield_clone_resource_requested -> "yield:clone-resource-requested"
    | Yield_clone_create -> "yield:clone-create"
    | Yield_create_ok -> "yield:create-ok"
    | Yield_create_failed -> "yield:create-failed"
    | Yield_clone_persist_ok -> "yield:clone-persist-ok"
    | Yield_clone_persist_failed -> "yield:clone-persist-failed"
    | Yield_update_ok -> "yield:update-ok"
    | Yield_update_failed -> "yield:update-failed"
    | Yield_clone_token_generated -> "yield:clone-token-generated"
    | Yield_clone_token_failed -> "yield:clone-token-failed"
    | Yield_clone_resource_result -> "yield:clone-resource-result"
    | Yield_clone_resource_failed -> "yield:clone-resource-failed"
    | Yield_clone_created -> "yield:clone-created"
    | Yield_clone_create_failed -> "yield:clone-create-failed"
    | Yield_add_turn -> "yield:add-turn"
    | Yield_add_turn_ok -> "yield:add-turn-ok"
    | Yield_add_turn_failed -> "yield:add-turn-failed"
    | Mark_added -> "mark:added"
    | Mark_removed -> "mark:removed"
    | Mark_body_updated -> "mark:body-updated"
    | Mark_entity_tag_added -> "mark:entity-tag-added"
    | Mark_entity_tag_removed -> "mark:entity-tag-removed"
    | Mark_archived -> "mark:archived"
    | Mark_unarchived -> "mark:unarchived"
    | Mark_conversation_named -> "mark:conversation-named"
    | Mark_create_request -> "mark:create-request"
    | Mark_delete -> "mark:delete"
    | Mark_update_body -> "mark:update-body"
    | Mark_archive -> "mark:archive"
    | Mark_unarchive -> "mark:unarchive"
    | Mark_update_entity_types -> "mark:update-entity-types"
    | Mark_create_ok -> "mark:create-ok"
    | Mark_create_failed -> "mark:create-failed"
    | Mark_commit -> "mark:commit"
    | Mark_commit_ok -> "mark:commit-ok"
    | Mark_commit_failed -> "mark:commit-failed"
    | Mark_delete_ok -> "mark:delete-ok"
    | Mark_delete_failed -> "mark:delete-failed"
    | Mark_archive_ok -> "mark:archive-ok"
    | Mark_archive_failed -> "mark:archive-failed"
    | Mark_unarchive_ok -> "mark:unarchive-ok"
    | Mark_unarchive_failed -> "mark:unarchive-failed"
    | Mark_update_entity_types_ok -> "mark:update-entity-types-ok"
    | Mark_update_entity_types_failed -> "mark:update-entity-types-failed"
    | Mark_name_conversation -> "mark:name-conversation"
    | Mark_name_conversation_ok -> "mark:name-conversation-ok"
    | Mark_name_conversation_failed -> "mark:name-conversation-failed"
    | Mark_body_update_failed -> "mark:body-update-failed"
    | Mark_requested -> "mark:requested"
    | Mark_submit -> "mark:submit"
    | Mark_create_error -> "mark:create-error"
    | Mark_delete_error -> "mark:delete-error"
    | Bind_body_error -> "bind:body-error"
    | Frame_entity_type_added -> "frame:entity-type-added"
    | Frame_tag_schema_added -> "frame:tag-schema-added"
    | Frame_add_entity_type -> "frame:add-entity-type"
    | Frame_add_tag_schema -> "frame:add-tag-schema"
    | Frame_entity_type_add_ok -> "frame:entity-type-add-ok"
    | Frame_entity_type_add_failed -> "frame:entity-type-add-failed"
    | Frame_tag_schema_add_ok -> "frame:tag-schema-add-ok"
    | Frame_tag_schema_add_failed -> "frame:tag-schema-add-failed"
    | Principal_profiled -> "principal:profiled"
    | Principal_profile -> "principal:profile"
    | Bind_initiate -> "bind:initiate"
    | Bind_update_body -> "bind:update-body"
    | Bind_body_updated -> "bind:body-updated"
    | Bind_body_update_failed -> "bind:body-update-failed"
    | Match_search_requested -> "match:search-requested"
    | Match_search_results -> "match:search-results"
    | Match_search_failed -> "match:search-failed"
    | Match_resources_requested -> "match:resources-requested"
    | Match_resources_result -> "match:resources-result"
    | Match_resources_failed -> "match:resources-failed"
    | Match_limits_requested -> "match:limits-requested"
    | Match_limits_result -> "match:limits-result"
    | Match_limits_failed -> "match:limits-failed"
    | Gather_requested -> "gather:requested"
    | Gather_complete -> "gather:complete"
    | Gather_failed -> "gather:failed"
    | Gather_resource_requested -> "gather:resource-requested"
    | Gather_resource_complete -> "gather:resource-complete"
    | Gather_resource_failed -> "gather:resource-failed"
    | Gather_summary_requested -> "gather:summary-requested"
    | Gather_summary_result -> "gather:summary-result"
    | Gather_summary_failed -> "gather:summary-failed"
    | Gather_referenced_by_requested -> "gather:referenced-by-requested"
    | Gather_referenced_by_result -> "gather:referenced-by-result"
    | Gather_referenced_by_failed -> "gather:referenced-by-failed"
    | Gather_limits_requested -> "gather:limits-requested"
    | Gather_limits_result -> "gather:limits-result"
    | Gather_limits_failed -> "gather:limits-failed"
    | Browse_resource_requested -> "browse:resource-requested"
    | Browse_resource_result -> "browse:resource-result"
    | Browse_resource_failed -> "browse:resource-failed"
    | Browse_resources_requested -> "browse:resources-requested"
    | Browse_resources_result -> "browse:resources-result"
    | Browse_resources_failed -> "browse:resources-failed"
    | Browse_annotation_requested -> "browse:annotation-requested"
    | Browse_annotation_result -> "browse:annotation-result"
    | Browse_annotation_failed -> "browse:annotation-failed"
    | Browse_events_requested -> "browse:events-requested"
    | Browse_events_result -> "browse:events-result"
    | Browse_events_failed -> "browse:events-failed"
    | Browse_annotation_history_requested ->
        "browse:annotation-history-requested"
    | Browse_annotation_history_result -> "browse:annotation-history-result"
    | Browse_annotation_history_failed -> "browse:annotation-history-failed"
    | Browse_entity_types_requested -> "browse:entity-types-requested"
    | Browse_entity_types_result -> "browse:entity-types-result"
    | Browse_entity_types_failed -> "browse:entity-types-failed"
    | Browse_tag_schemas_requested -> "browse:tag-schemas-requested"
    | Browse_tag_schemas_result -> "browse:tag-schemas-result"
    | Browse_tag_schemas_failed -> "browse:tag-schemas-failed"
    | Browse_engines_requested -> "browse:engines-requested"
    | Browse_engines_result -> "browse:engines-result"
    | Browse_engines_failed -> "browse:engines-failed"
    | Browse_profiles_requested -> "browse:profiles-requested"
    | Browse_profiles_result -> "browse:profiles-result"
    | Browse_profiles_failed -> "browse:profiles-failed"
    | Browse_kb_requested -> "browse:kb-requested"
    | Browse_kb_result -> "browse:kb-result"
    | Browse_kb_failed -> "browse:kb-failed"
    | Browse_directory_requested -> "browse:directory-requested"
    | Browse_directory_result -> "browse:directory-result"
    | Browse_directory_failed -> "browse:directory-failed"
    | Browse_conversations_requested -> "browse:conversations-requested"
    | Browse_conversations_result -> "browse:conversations-result"
    | Browse_conversations_failed -> "browse:conversations-failed"
    | Browse_click -> "browse:click"
    | Browse_resource_open -> "browse:resource-open"
    | Browse_resource_viewed -> "browse:resource-viewed"
    | Browse_entity_type_clicked -> "browse:entity-type-clicked"
    | Panel_toggle -> "panel:toggle"
    | Panel_open -> "panel:open"
    | Panel_close -> "panel:close"
    | Shell_sidebar_toggle -> "shell:sidebar-toggle"
    | Tabs_close -> "tabs:close"
    | Tabs_reorder -> "tabs:reorder"
    | Nav_link_clicked -> "nav:link-clicked"
    | Nav_push -> "nav:push"
    | Nav_external -> "nav:external"
    | Beckon_hover -> "beckon:hover"
    | Beckon_focus -> "beckon:focus"
    | Beckon_sparkle -> "beckon:sparkle"
    | Job_assigned -> "job:assigned"
    | Job_cancel_accepted -> "job:cancel-accepted"
    | Job_released -> "job:released"
    | Job_completed -> "job:completed"
    | Job_failed -> "job:failed"
    | Job_cancelled -> "job:cancelled"
    | Job_append -> "job:append"
    | Job_append_ok -> "job:append-ok"
    | Job_append_failed -> "job:append-failed"
    | Job_report_progress -> "job:report-progress"
    | Job_checkpoint -> "job:checkpoint"
    | Job_announce -> "job:announce"
    | Job_status_requested -> "job:status-requested"
    | Job_list_requested -> "job:list-requested"
    | Job_create -> "job:create"
    | Job_ask -> "job:ask"
    | Job_take -> "job:take"
    | Job_claim -> "job:claim"
    | Job_settle -> "job:settle"
    | Job_cancel_requested -> "job:cancel-requested"
    | Job_register_workers -> "job:register-workers"
    | Job_workers_requested -> "job:workers-requested"
    | Job_status_result -> "job:status-result"
    | Job_status_failed -> "job:status-failed"
    | Job_list_result -> "job:list-result"
    | Job_list_failed -> "job:list-failed"
    | Job_created -> "job:created"
    | Job_create_failed -> "job:create-failed"
    | Job_ask_ok -> "job:ask-ok"
    | Job_ask_failed -> "job:ask-failed"
    | Job_take_ok -> "job:take-ok"
    | Job_take_failed -> "job:take-failed"
    | Job_claimed -> "job:claimed"
    | Job_claim_failed -> "job:claim-failed"
    | Job_settle_ok -> "job:settle-ok"
    | Job_settle_failed -> "job:settle-failed"
    | Job_cancel_ok -> "job:cancel-ok"
    | Job_cancel_failed -> "job:cancel-failed"
    | Job_register_workers_ok -> "job:register-workers-ok"
    | Job_register_workers_failed -> "job:register-workers-failed"
    | Job_workers_result -> "job:workers-result"
    | Job_workers_failed -> "job:workers-failed"
    | Conversation_run_started -> "conversation:run-started"
    | Conversation_tools_called -> "conversation:tools-called"
    | Conversation_tool_returned -> "conversation:tool-returned"
    | Conversation_run_ended -> "conversation:run-ended"
    | Conversation_start_run -> "conversation:start-run"
    | Conversation_start_run_ok -> "conversation:start-run-ok"
    | Conversation_start_run_failed -> "conversation:start-run-failed"
    | Conversation_call_tools -> "conversation:call-tools"
    | Conversation_call_tools_ok -> "conversation:call-tools-ok"
    | Conversation_call_tools_failed -> "conversation:call-tools-failed"
    | Conversation_return_tool -> "conversation:return-tool"
    | Conversation_return_tool_ok -> "conversation:return-tool-ok"
    | Conversation_return_tool_failed -> "conversation:return-tool-failed"
    | Conversation_end_run -> "conversation:end-run"
    | Conversation_end_run_ok -> "conversation:end-run-ok"
    | Conversation_end_run_failed -> "conversation:end-run-failed"
    | Weave_applied -> "weave:applied"
    | Smelt_settled -> "smelt:settled"
    | Weave_rebuild -> "weave:rebuild"
    | Weave_rebuild_ok -> "weave:rebuild-ok"
    | Weave_rebuild_failed -> "weave:rebuild-failed"
    | Settings_theme_changed -> "settings:theme-changed"
    | Settings_line_numbers_toggled -> "settings:line-numbers-toggled"
    | Settings_locale_changed -> "settings:locale-changed"
    | Settings_hover_delay_changed -> "settings:hover-delay-changed"
    | Bus_resume_gap -> "bus:resume-gap"
    | Session_joined -> "session:joined"
    | Session_left -> "session:left"

  let of_string = function
    | "yield:created" -> Some Yield_created
    | "yield:cloned" -> Some Yield_cloned
    | "yield:updated" -> Some Yield_updated
    | "yield:moved" -> Some Yield_moved
    | "yield:representation-added" -> Some Yield_representation_added
    | "yield:representation-removed" -> Some Yield_representation_removed
    | "yield:turn-added" -> Some Yield_turn_added
    | "yield:create" -> Some Yield_create
    | "yield:clone-persist" -> Some Yield_clone_persist
    | "yield:update" -> Some Yield_update
    | "yield:clone" -> Some Yield_clone
    | "yield:clone-token-requested" -> Some Yield_clone_token_requested
    | "yield:clone-resource-requested" -> Some Yield_clone_resource_requested
    | "yield:clone-create" -> Some Yield_clone_create
    | "yield:create-ok" -> Some Yield_create_ok
    | "yield:create-failed" -> Some Yield_create_failed
    | "yield:clone-persist-ok" -> Some Yield_clone_persist_ok
    | "yield:clone-persist-failed" -> Some Yield_clone_persist_failed
    | "yield:update-ok" -> Some Yield_update_ok
    | "yield:update-failed" -> Some Yield_update_failed
    | "yield:clone-token-generated" -> Some Yield_clone_token_generated
    | "yield:clone-token-failed" -> Some Yield_clone_token_failed
    | "yield:clone-resource-result" -> Some Yield_clone_resource_result
    | "yield:clone-resource-failed" -> Some Yield_clone_resource_failed
    | "yield:clone-created" -> Some Yield_clone_created
    | "yield:clone-create-failed" -> Some Yield_clone_create_failed
    | "yield:add-turn" -> Some Yield_add_turn
    | "yield:add-turn-ok" -> Some Yield_add_turn_ok
    | "yield:add-turn-failed" -> Some Yield_add_turn_failed
    | "mark:added" -> Some Mark_added
    | "mark:removed" -> Some Mark_removed
    | "mark:body-updated" -> Some Mark_body_updated
    | "mark:entity-tag-added" -> Some Mark_entity_tag_added
    | "mark:entity-tag-removed" -> Some Mark_entity_tag_removed
    | "mark:archived" -> Some Mark_archived
    | "mark:unarchived" -> Some Mark_unarchived
    | "mark:conversation-named" -> Some Mark_conversation_named
    | "mark:create-request" -> Some Mark_create_request
    | "mark:delete" -> Some Mark_delete
    | "mark:update-body" -> Some Mark_update_body
    | "mark:archive" -> Some Mark_archive
    | "mark:unarchive" -> Some Mark_unarchive
    | "mark:update-entity-types" -> Some Mark_update_entity_types
    | "mark:create-ok" -> Some Mark_create_ok
    | "mark:create-failed" -> Some Mark_create_failed
    | "mark:commit" -> Some Mark_commit
    | "mark:commit-ok" -> Some Mark_commit_ok
    | "mark:commit-failed" -> Some Mark_commit_failed
    | "mark:delete-ok" -> Some Mark_delete_ok
    | "mark:delete-failed" -> Some Mark_delete_failed
    | "mark:archive-ok" -> Some Mark_archive_ok
    | "mark:archive-failed" -> Some Mark_archive_failed
    | "mark:unarchive-ok" -> Some Mark_unarchive_ok
    | "mark:unarchive-failed" -> Some Mark_unarchive_failed
    | "mark:update-entity-types-ok" -> Some Mark_update_entity_types_ok
    | "mark:update-entity-types-failed" -> Some Mark_update_entity_types_failed
    | "mark:name-conversation" -> Some Mark_name_conversation
    | "mark:name-conversation-ok" -> Some Mark_name_conversation_ok
    | "mark:name-conversation-failed" -> Some Mark_name_conversation_failed
    | "mark:body-update-failed" -> Some Mark_body_update_failed
    | "mark:requested" -> Some Mark_requested
    | "mark:submit" -> Some Mark_submit
    | "mark:create-error" -> Some Mark_create_error
    | "mark:delete-error" -> Some Mark_delete_error
    | "bind:body-error" -> Some Bind_body_error
    | "frame:entity-type-added" -> Some Frame_entity_type_added
    | "frame:tag-schema-added" -> Some Frame_tag_schema_added
    | "frame:add-entity-type" -> Some Frame_add_entity_type
    | "frame:add-tag-schema" -> Some Frame_add_tag_schema
    | "frame:entity-type-add-ok" -> Some Frame_entity_type_add_ok
    | "frame:entity-type-add-failed" -> Some Frame_entity_type_add_failed
    | "frame:tag-schema-add-ok" -> Some Frame_tag_schema_add_ok
    | "frame:tag-schema-add-failed" -> Some Frame_tag_schema_add_failed
    | "principal:profiled" -> Some Principal_profiled
    | "principal:profile" -> Some Principal_profile
    | "bind:initiate" -> Some Bind_initiate
    | "bind:update-body" -> Some Bind_update_body
    | "bind:body-updated" -> Some Bind_body_updated
    | "bind:body-update-failed" -> Some Bind_body_update_failed
    | "match:search-requested" -> Some Match_search_requested
    | "match:search-results" -> Some Match_search_results
    | "match:search-failed" -> Some Match_search_failed
    | "match:resources-requested" -> Some Match_resources_requested
    | "match:resources-result" -> Some Match_resources_result
    | "match:resources-failed" -> Some Match_resources_failed
    | "match:limits-requested" -> Some Match_limits_requested
    | "match:limits-result" -> Some Match_limits_result
    | "match:limits-failed" -> Some Match_limits_failed
    | "gather:requested" -> Some Gather_requested
    | "gather:complete" -> Some Gather_complete
    | "gather:failed" -> Some Gather_failed
    | "gather:resource-requested" -> Some Gather_resource_requested
    | "gather:resource-complete" -> Some Gather_resource_complete
    | "gather:resource-failed" -> Some Gather_resource_failed
    | "gather:summary-requested" -> Some Gather_summary_requested
    | "gather:summary-result" -> Some Gather_summary_result
    | "gather:summary-failed" -> Some Gather_summary_failed
    | "gather:referenced-by-requested" -> Some Gather_referenced_by_requested
    | "gather:referenced-by-result" -> Some Gather_referenced_by_result
    | "gather:referenced-by-failed" -> Some Gather_referenced_by_failed
    | "gather:limits-requested" -> Some Gather_limits_requested
    | "gather:limits-result" -> Some Gather_limits_result
    | "gather:limits-failed" -> Some Gather_limits_failed
    | "browse:resource-requested" -> Some Browse_resource_requested
    | "browse:resource-result" -> Some Browse_resource_result
    | "browse:resource-failed" -> Some Browse_resource_failed
    | "browse:resources-requested" -> Some Browse_resources_requested
    | "browse:resources-result" -> Some Browse_resources_result
    | "browse:resources-failed" -> Some Browse_resources_failed
    | "browse:annotation-requested" -> Some Browse_annotation_requested
    | "browse:annotation-result" -> Some Browse_annotation_result
    | "browse:annotation-failed" -> Some Browse_annotation_failed
    | "browse:events-requested" -> Some Browse_events_requested
    | "browse:events-result" -> Some Browse_events_result
    | "browse:events-failed" -> Some Browse_events_failed
    | "browse:annotation-history-requested" ->
        Some Browse_annotation_history_requested
    | "browse:annotation-history-result" ->
        Some Browse_annotation_history_result
    | "browse:annotation-history-failed" ->
        Some Browse_annotation_history_failed
    | "browse:entity-types-requested" -> Some Browse_entity_types_requested
    | "browse:entity-types-result" -> Some Browse_entity_types_result
    | "browse:entity-types-failed" -> Some Browse_entity_types_failed
    | "browse:tag-schemas-requested" -> Some Browse_tag_schemas_requested
    | "browse:tag-schemas-result" -> Some Browse_tag_schemas_result
    | "browse:tag-schemas-failed" -> Some Browse_tag_schemas_failed
    | "browse:engines-requested" -> Some Browse_engines_requested
    | "browse:engines-result" -> Some Browse_engines_result
    | "browse:engines-failed" -> Some Browse_engines_failed
    | "browse:profiles-requested" -> Some Browse_profiles_requested
    | "browse:profiles-result" -> Some Browse_profiles_result
    | "browse:profiles-failed" -> Some Browse_profiles_failed
    | "browse:kb-requested" -> Some Browse_kb_requested
    | "browse:kb-result" -> Some Browse_kb_result
    | "browse:kb-failed" -> Some Browse_kb_failed
    | "browse:directory-requested" -> Some Browse_directory_requested
    | "browse:directory-result" -> Some Browse_directory_result
    | "browse:directory-failed" -> Some Browse_directory_failed
    | "browse:conversations-requested" -> Some Browse_conversations_requested
    | "browse:conversations-result" -> Some Browse_conversations_result
    | "browse:conversations-failed" -> Some Browse_conversations_failed
    | "browse:click" -> Some Browse_click
    | "browse:resource-open" -> Some Browse_resource_open
    | "browse:resource-viewed" -> Some Browse_resource_viewed
    | "browse:entity-type-clicked" -> Some Browse_entity_type_clicked
    | "panel:toggle" -> Some Panel_toggle
    | "panel:open" -> Some Panel_open
    | "panel:close" -> Some Panel_close
    | "shell:sidebar-toggle" -> Some Shell_sidebar_toggle
    | "tabs:close" -> Some Tabs_close
    | "tabs:reorder" -> Some Tabs_reorder
    | "nav:link-clicked" -> Some Nav_link_clicked
    | "nav:push" -> Some Nav_push
    | "nav:external" -> Some Nav_external
    | "beckon:hover" -> Some Beckon_hover
    | "beckon:focus" -> Some Beckon_focus
    | "beckon:sparkle" -> Some Beckon_sparkle
    | "job:assigned" -> Some Job_assigned
    | "job:cancel-accepted" -> Some Job_cancel_accepted
    | "job:released" -> Some Job_released
    | "job:completed" -> Some Job_completed
    | "job:failed" -> Some Job_failed
    | "job:cancelled" -> Some Job_cancelled
    | "job:append" -> Some Job_append
    | "job:append-ok" -> Some Job_append_ok
    | "job:append-failed" -> Some Job_append_failed
    | "job:report-progress" -> Some Job_report_progress
    | "job:checkpoint" -> Some Job_checkpoint
    | "job:announce" -> Some Job_announce
    | "job:status-requested" -> Some Job_status_requested
    | "job:list-requested" -> Some Job_list_requested
    | "job:create" -> Some Job_create
    | "job:ask" -> Some Job_ask
    | "job:take" -> Some Job_take
    | "job:claim" -> Some Job_claim
    | "job:settle" -> Some Job_settle
    | "job:cancel-requested" -> Some Job_cancel_requested
    | "job:register-workers" -> Some Job_register_workers
    | "job:workers-requested" -> Some Job_workers_requested
    | "job:status-result" -> Some Job_status_result
    | "job:status-failed" -> Some Job_status_failed
    | "job:list-result" -> Some Job_list_result
    | "job:list-failed" -> Some Job_list_failed
    | "job:created" -> Some Job_created
    | "job:create-failed" -> Some Job_create_failed
    | "job:ask-ok" -> Some Job_ask_ok
    | "job:ask-failed" -> Some Job_ask_failed
    | "job:take-ok" -> Some Job_take_ok
    | "job:take-failed" -> Some Job_take_failed
    | "job:claimed" -> Some Job_claimed
    | "job:claim-failed" -> Some Job_claim_failed
    | "job:settle-ok" -> Some Job_settle_ok
    | "job:settle-failed" -> Some Job_settle_failed
    | "job:cancel-ok" -> Some Job_cancel_ok
    | "job:cancel-failed" -> Some Job_cancel_failed
    | "job:register-workers-ok" -> Some Job_register_workers_ok
    | "job:register-workers-failed" -> Some Job_register_workers_failed
    | "job:workers-result" -> Some Job_workers_result
    | "job:workers-failed" -> Some Job_workers_failed
    | "conversation:run-started" -> Some Conversation_run_started
    | "conversation:tools-called" -> Some Conversation_tools_called
    | "conversation:tool-returned" -> Some Conversation_tool_returned
    | "conversation:run-ended" -> Some Conversation_run_ended
    | "conversation:start-run" -> Some Conversation_start_run
    | "conversation:start-run-ok" -> Some Conversation_start_run_ok
    | "conversation:start-run-failed" -> Some Conversation_start_run_failed
    | "conversation:call-tools" -> Some Conversation_call_tools
    | "conversation:call-tools-ok" -> Some Conversation_call_tools_ok
    | "conversation:call-tools-failed" -> Some Conversation_call_tools_failed
    | "conversation:return-tool" -> Some Conversation_return_tool
    | "conversation:return-tool-ok" -> Some Conversation_return_tool_ok
    | "conversation:return-tool-failed" -> Some Conversation_return_tool_failed
    | "conversation:end-run" -> Some Conversation_end_run
    | "conversation:end-run-ok" -> Some Conversation_end_run_ok
    | "conversation:end-run-failed" -> Some Conversation_end_run_failed
    | "weave:applied" -> Some Weave_applied
    | "smelt:settled" -> Some Smelt_settled
    | "weave:rebuild" -> Some Weave_rebuild
    | "weave:rebuild-ok" -> Some Weave_rebuild_ok
    | "weave:rebuild-failed" -> Some Weave_rebuild_failed
    | "settings:theme-changed" -> Some Settings_theme_changed
    | "settings:line-numbers-toggled" -> Some Settings_line_numbers_toggled
    | "settings:locale-changed" -> Some Settings_locale_changed
    | "settings:hover-delay-changed" -> Some Settings_hover_delay_changed
    | "bus:resume-gap" -> Some Bus_resume_gap
    | "session:joined" -> Some Session_joined
    | "session:left" -> Some Session_left
    | _ -> None
end

module Connection_state = struct
  type t =
    | Initial
    | Connecting
    | Open
    | Reconnecting
    | Degraded
    | Unauthenticated
    | Closed

  let to_string = function
    | Initial -> "initial"
    | Connecting -> "connecting"
    | Open -> "open"
    | Reconnecting -> "reconnecting"
    | Degraded -> "degraded"
    | Unauthenticated -> "unauthenticated"
    | Closed -> "closed"

  let of_string = function
    | "initial" -> Some Initial
    | "connecting" -> Some Connecting
    | "open" -> Some Open
    | "reconnecting" -> Some Reconnecting
    | "degraded" -> Some Degraded
    | "unauthenticated" -> Some Unauthenticated
    | "closed" -> Some Closed
    | _ -> None
end

module Frame_refusal_reason = struct
  type t = Lacks | Malformed

  let to_string = function Lacks -> "lacks" | Malformed -> "malformed"

  let of_string = function
    | "lacks" -> Some Lacks
    | "malformed" -> Some Malformed
    | _ -> None
end

module Match_quality = struct
  type t = Normalized | Case_insensitive | Fuzzy

  let to_string = function
    | Normalized -> "normalized"
    | Case_insensitive -> "case-insensitive"
    | Fuzzy -> "fuzzy"

  let of_string = function
    | "normalized" -> Some Normalized
    | "case-insensitive" -> Some Case_insensitive
    | "fuzzy" -> Some Fuzzy
    | _ -> None
end

module Operation_name = struct
  type t =
    | Bind_update_body
    | Browse_resource_requested
    | Browse_resources_requested
    | Browse_annotation_requested
    | Browse_annotation_history_requested
    | Browse_events_requested
    | Browse_entity_types_requested
    | Browse_tag_schemas_requested
    | Browse_engines_requested
    | Browse_profiles_requested
    | Browse_kb_requested
    | Browse_directory_requested
    | Browse_conversations_requested
    | Frame_add_entity_type
    | Frame_add_tag_schema
    | Gather_requested
    | Gather_resource_requested
    | Gather_summary_requested
    | Gather_referenced_by_requested
    | Gather_limits_requested
    | Job_create
    | Job_ask
    | Job_status_requested
    | Job_list_requested
    | Job_take
    | Job_claim
    | Job_settle
    | Job_cancel_requested
    | Job_register_workers
    | Job_workers_requested
    | Job_append
    | Conversation_start_run
    | Conversation_call_tools
    | Conversation_return_tool
    | Conversation_end_run
    | Mark_create_request
    | Mark_commit
    | Mark_delete
    | Mark_archive
    | Mark_unarchive
    | Mark_update_entity_types
    | Mark_name_conversation
    | Match_search_requested
    | Match_resources_requested
    | Match_limits_requested
    | Weave_rebuild
    | Yield_create
    | Yield_clone_persist
    | Yield_update
    | Yield_clone_create
    | Yield_clone_resource_requested
    | Yield_clone_token_requested
    | Yield_add_turn

  let to_string = function
    | Bind_update_body -> "bind:update-body"
    | Browse_resource_requested -> "browse:resource-requested"
    | Browse_resources_requested -> "browse:resources-requested"
    | Browse_annotation_requested -> "browse:annotation-requested"
    | Browse_annotation_history_requested ->
        "browse:annotation-history-requested"
    | Browse_events_requested -> "browse:events-requested"
    | Browse_entity_types_requested -> "browse:entity-types-requested"
    | Browse_tag_schemas_requested -> "browse:tag-schemas-requested"
    | Browse_engines_requested -> "browse:engines-requested"
    | Browse_profiles_requested -> "browse:profiles-requested"
    | Browse_kb_requested -> "browse:kb-requested"
    | Browse_directory_requested -> "browse:directory-requested"
    | Browse_conversations_requested -> "browse:conversations-requested"
    | Frame_add_entity_type -> "frame:add-entity-type"
    | Frame_add_tag_schema -> "frame:add-tag-schema"
    | Gather_requested -> "gather:requested"
    | Gather_resource_requested -> "gather:resource-requested"
    | Gather_summary_requested -> "gather:summary-requested"
    | Gather_referenced_by_requested -> "gather:referenced-by-requested"
    | Gather_limits_requested -> "gather:limits-requested"
    | Job_create -> "job:create"
    | Job_ask -> "job:ask"
    | Job_status_requested -> "job:status-requested"
    | Job_list_requested -> "job:list-requested"
    | Job_take -> "job:take"
    | Job_claim -> "job:claim"
    | Job_settle -> "job:settle"
    | Job_cancel_requested -> "job:cancel-requested"
    | Job_register_workers -> "job:register-workers"
    | Job_workers_requested -> "job:workers-requested"
    | Job_append -> "job:append"
    | Conversation_start_run -> "conversation:start-run"
    | Conversation_call_tools -> "conversation:call-tools"
    | Conversation_return_tool -> "conversation:return-tool"
    | Conversation_end_run -> "conversation:end-run"
    | Mark_create_request -> "mark:create-request"
    | Mark_commit -> "mark:commit"
    | Mark_delete -> "mark:delete"
    | Mark_archive -> "mark:archive"
    | Mark_unarchive -> "mark:unarchive"
    | Mark_update_entity_types -> "mark:update-entity-types"
    | Mark_name_conversation -> "mark:name-conversation"
    | Match_search_requested -> "match:search-requested"
    | Match_resources_requested -> "match:resources-requested"
    | Match_limits_requested -> "match:limits-requested"
    | Weave_rebuild -> "weave:rebuild"
    | Yield_create -> "yield:create"
    | Yield_clone_persist -> "yield:clone-persist"
    | Yield_update -> "yield:update"
    | Yield_clone_create -> "yield:clone-create"
    | Yield_clone_resource_requested -> "yield:clone-resource-requested"
    | Yield_clone_token_requested -> "yield:clone-token-requested"
    | Yield_add_turn -> "yield:add-turn"

  let of_string = function
    | "bind:update-body" -> Some Bind_update_body
    | "browse:resource-requested" -> Some Browse_resource_requested
    | "browse:resources-requested" -> Some Browse_resources_requested
    | "browse:annotation-requested" -> Some Browse_annotation_requested
    | "browse:annotation-history-requested" ->
        Some Browse_annotation_history_requested
    | "browse:events-requested" -> Some Browse_events_requested
    | "browse:entity-types-requested" -> Some Browse_entity_types_requested
    | "browse:tag-schemas-requested" -> Some Browse_tag_schemas_requested
    | "browse:engines-requested" -> Some Browse_engines_requested
    | "browse:profiles-requested" -> Some Browse_profiles_requested
    | "browse:kb-requested" -> Some Browse_kb_requested
    | "browse:directory-requested" -> Some Browse_directory_requested
    | "browse:conversations-requested" -> Some Browse_conversations_requested
    | "frame:add-entity-type" -> Some Frame_add_entity_type
    | "frame:add-tag-schema" -> Some Frame_add_tag_schema
    | "gather:requested" -> Some Gather_requested
    | "gather:resource-requested" -> Some Gather_resource_requested
    | "gather:summary-requested" -> Some Gather_summary_requested
    | "gather:referenced-by-requested" -> Some Gather_referenced_by_requested
    | "gather:limits-requested" -> Some Gather_limits_requested
    | "job:create" -> Some Job_create
    | "job:ask" -> Some Job_ask
    | "job:status-requested" -> Some Job_status_requested
    | "job:list-requested" -> Some Job_list_requested
    | "job:take" -> Some Job_take
    | "job:claim" -> Some Job_claim
    | "job:settle" -> Some Job_settle
    | "job:cancel-requested" -> Some Job_cancel_requested
    | "job:register-workers" -> Some Job_register_workers
    | "job:workers-requested" -> Some Job_workers_requested
    | "job:append" -> Some Job_append
    | "conversation:start-run" -> Some Conversation_start_run
    | "conversation:call-tools" -> Some Conversation_call_tools
    | "conversation:return-tool" -> Some Conversation_return_tool
    | "conversation:end-run" -> Some Conversation_end_run
    | "mark:create-request" -> Some Mark_create_request
    | "mark:commit" -> Some Mark_commit
    | "mark:delete" -> Some Mark_delete
    | "mark:archive" -> Some Mark_archive
    | "mark:unarchive" -> Some Mark_unarchive
    | "mark:update-entity-types" -> Some Mark_update_entity_types
    | "mark:name-conversation" -> Some Mark_name_conversation
    | "match:search-requested" -> Some Match_search_requested
    | "match:resources-requested" -> Some Match_resources_requested
    | "match:limits-requested" -> Some Match_limits_requested
    | "weave:rebuild" -> Some Weave_rebuild
    | "yield:create" -> Some Yield_create
    | "yield:clone-persist" -> Some Yield_clone_persist
    | "yield:update" -> Some Yield_update
    | "yield:clone-create" -> Some Yield_clone_create
    | "yield:clone-resource-requested" -> Some Yield_clone_resource_requested
    | "yield:clone-token-requested" -> Some Yield_clone_token_requested
    | "yield:add-turn" -> Some Yield_add_turn
    | _ -> None
end

module Scoped_channel_name = struct
  type t =
    | Yield_representation_added
    | Yield_representation_removed
    | Mark_added
    | Mark_removed
    | Mark_body_updated
    | Mark_entity_tag_added
    | Mark_entity_tag_removed
    | Mark_archived
    | Mark_unarchived
    | Job_assigned
    | Job_cancel_accepted
    | Job_released
    | Job_completed
    | Job_failed
    | Job_cancelled

  let to_string = function
    | Yield_representation_added -> "yield:representation-added"
    | Yield_representation_removed -> "yield:representation-removed"
    | Mark_added -> "mark:added"
    | Mark_removed -> "mark:removed"
    | Mark_body_updated -> "mark:body-updated"
    | Mark_entity_tag_added -> "mark:entity-tag-added"
    | Mark_entity_tag_removed -> "mark:entity-tag-removed"
    | Mark_archived -> "mark:archived"
    | Mark_unarchived -> "mark:unarchived"
    | Job_assigned -> "job:assigned"
    | Job_cancel_accepted -> "job:cancel-accepted"
    | Job_released -> "job:released"
    | Job_completed -> "job:completed"
    | Job_failed -> "job:failed"
    | Job_cancelled -> "job:cancelled"

  let of_string = function
    | "yield:representation-added" -> Some Yield_representation_added
    | "yield:representation-removed" -> Some Yield_representation_removed
    | "mark:added" -> Some Mark_added
    | "mark:removed" -> Some Mark_removed
    | "mark:body-updated" -> Some Mark_body_updated
    | "mark:entity-tag-added" -> Some Mark_entity_tag_added
    | "mark:entity-tag-removed" -> Some Mark_entity_tag_removed
    | "mark:archived" -> Some Mark_archived
    | "mark:unarchived" -> Some Mark_unarchived
    | "job:assigned" -> Some Job_assigned
    | "job:cancel-accepted" -> Some Job_cancel_accepted
    | "job:released" -> Some Job_released
    | "job:completed" -> Some Job_completed
    | "job:failed" -> Some Job_failed
    | "job:cancelled" -> Some Job_cancelled
    | _ -> None
end

module Unscoped_channel_name = struct
  type t =
    | Yield_created
    | Yield_cloned
    | Yield_updated
    | Yield_moved
    | Yield_turn_added
    | Yield_create
    | Yield_clone_persist
    | Yield_update
    | Yield_clone
    | Yield_clone_token_requested
    | Yield_clone_resource_requested
    | Yield_clone_create
    | Yield_create_ok
    | Yield_create_failed
    | Yield_clone_persist_ok
    | Yield_clone_persist_failed
    | Yield_update_ok
    | Yield_update_failed
    | Yield_clone_token_generated
    | Yield_clone_token_failed
    | Yield_clone_resource_result
    | Yield_clone_resource_failed
    | Yield_clone_created
    | Yield_clone_create_failed
    | Yield_add_turn
    | Yield_add_turn_ok
    | Yield_add_turn_failed
    | Mark_conversation_named
    | Mark_create_request
    | Mark_delete
    | Mark_update_body
    | Mark_archive
    | Mark_unarchive
    | Mark_update_entity_types
    | Mark_create_ok
    | Mark_create_failed
    | Mark_commit
    | Mark_commit_ok
    | Mark_commit_failed
    | Mark_delete_ok
    | Mark_delete_failed
    | Mark_archive_ok
    | Mark_archive_failed
    | Mark_unarchive_ok
    | Mark_unarchive_failed
    | Mark_update_entity_types_ok
    | Mark_update_entity_types_failed
    | Mark_name_conversation
    | Mark_name_conversation_ok
    | Mark_name_conversation_failed
    | Mark_body_update_failed
    | Mark_requested
    | Mark_submit
    | Mark_create_error
    | Mark_delete_error
    | Bind_body_error
    | Frame_entity_type_added
    | Frame_tag_schema_added
    | Frame_add_entity_type
    | Frame_add_tag_schema
    | Frame_entity_type_add_ok
    | Frame_entity_type_add_failed
    | Frame_tag_schema_add_ok
    | Frame_tag_schema_add_failed
    | Principal_profiled
    | Principal_profile
    | Bind_initiate
    | Bind_update_body
    | Bind_body_updated
    | Bind_body_update_failed
    | Match_search_requested
    | Match_search_results
    | Match_search_failed
    | Match_resources_requested
    | Match_resources_result
    | Match_resources_failed
    | Match_limits_requested
    | Match_limits_result
    | Match_limits_failed
    | Gather_requested
    | Gather_complete
    | Gather_failed
    | Gather_resource_requested
    | Gather_resource_complete
    | Gather_resource_failed
    | Gather_summary_requested
    | Gather_summary_result
    | Gather_summary_failed
    | Gather_referenced_by_requested
    | Gather_referenced_by_result
    | Gather_referenced_by_failed
    | Gather_limits_requested
    | Gather_limits_result
    | Gather_limits_failed
    | Browse_resource_requested
    | Browse_resource_result
    | Browse_resource_failed
    | Browse_resources_requested
    | Browse_resources_result
    | Browse_resources_failed
    | Browse_annotation_requested
    | Browse_annotation_result
    | Browse_annotation_failed
    | Browse_events_requested
    | Browse_events_result
    | Browse_events_failed
    | Browse_annotation_history_requested
    | Browse_annotation_history_result
    | Browse_annotation_history_failed
    | Browse_entity_types_requested
    | Browse_entity_types_result
    | Browse_entity_types_failed
    | Browse_tag_schemas_requested
    | Browse_tag_schemas_result
    | Browse_tag_schemas_failed
    | Browse_engines_requested
    | Browse_engines_result
    | Browse_engines_failed
    | Browse_profiles_requested
    | Browse_profiles_result
    | Browse_profiles_failed
    | Browse_kb_requested
    | Browse_kb_result
    | Browse_kb_failed
    | Browse_directory_requested
    | Browse_directory_result
    | Browse_directory_failed
    | Browse_conversations_requested
    | Browse_conversations_result
    | Browse_conversations_failed
    | Browse_click
    | Browse_resource_open
    | Browse_resource_viewed
    | Browse_entity_type_clicked
    | Panel_toggle
    | Panel_open
    | Panel_close
    | Shell_sidebar_toggle
    | Tabs_close
    | Tabs_reorder
    | Nav_link_clicked
    | Nav_push
    | Nav_external
    | Beckon_hover
    | Beckon_focus
    | Beckon_sparkle
    | Job_append
    | Job_append_ok
    | Job_append_failed
    | Job_report_progress
    | Job_checkpoint
    | Job_announce
    | Job_status_requested
    | Job_list_requested
    | Job_create
    | Job_ask
    | Job_take
    | Job_claim
    | Job_settle
    | Job_cancel_requested
    | Job_register_workers
    | Job_workers_requested
    | Job_status_result
    | Job_status_failed
    | Job_list_result
    | Job_list_failed
    | Job_created
    | Job_create_failed
    | Job_ask_ok
    | Job_ask_failed
    | Job_take_ok
    | Job_take_failed
    | Job_claimed
    | Job_claim_failed
    | Job_settle_ok
    | Job_settle_failed
    | Job_cancel_ok
    | Job_cancel_failed
    | Job_register_workers_ok
    | Job_register_workers_failed
    | Job_workers_result
    | Job_workers_failed
    | Conversation_run_started
    | Conversation_tools_called
    | Conversation_tool_returned
    | Conversation_run_ended
    | Conversation_start_run
    | Conversation_start_run_ok
    | Conversation_start_run_failed
    | Conversation_call_tools
    | Conversation_call_tools_ok
    | Conversation_call_tools_failed
    | Conversation_return_tool
    | Conversation_return_tool_ok
    | Conversation_return_tool_failed
    | Conversation_end_run
    | Conversation_end_run_ok
    | Conversation_end_run_failed
    | Weave_applied
    | Smelt_settled
    | Weave_rebuild
    | Weave_rebuild_ok
    | Weave_rebuild_failed
    | Settings_theme_changed
    | Settings_line_numbers_toggled
    | Settings_locale_changed
    | Settings_hover_delay_changed
    | Bus_resume_gap
    | Session_joined
    | Session_left

  let to_string = function
    | Yield_created -> "yield:created"
    | Yield_cloned -> "yield:cloned"
    | Yield_updated -> "yield:updated"
    | Yield_moved -> "yield:moved"
    | Yield_turn_added -> "yield:turn-added"
    | Yield_create -> "yield:create"
    | Yield_clone_persist -> "yield:clone-persist"
    | Yield_update -> "yield:update"
    | Yield_clone -> "yield:clone"
    | Yield_clone_token_requested -> "yield:clone-token-requested"
    | Yield_clone_resource_requested -> "yield:clone-resource-requested"
    | Yield_clone_create -> "yield:clone-create"
    | Yield_create_ok -> "yield:create-ok"
    | Yield_create_failed -> "yield:create-failed"
    | Yield_clone_persist_ok -> "yield:clone-persist-ok"
    | Yield_clone_persist_failed -> "yield:clone-persist-failed"
    | Yield_update_ok -> "yield:update-ok"
    | Yield_update_failed -> "yield:update-failed"
    | Yield_clone_token_generated -> "yield:clone-token-generated"
    | Yield_clone_token_failed -> "yield:clone-token-failed"
    | Yield_clone_resource_result -> "yield:clone-resource-result"
    | Yield_clone_resource_failed -> "yield:clone-resource-failed"
    | Yield_clone_created -> "yield:clone-created"
    | Yield_clone_create_failed -> "yield:clone-create-failed"
    | Yield_add_turn -> "yield:add-turn"
    | Yield_add_turn_ok -> "yield:add-turn-ok"
    | Yield_add_turn_failed -> "yield:add-turn-failed"
    | Mark_conversation_named -> "mark:conversation-named"
    | Mark_create_request -> "mark:create-request"
    | Mark_delete -> "mark:delete"
    | Mark_update_body -> "mark:update-body"
    | Mark_archive -> "mark:archive"
    | Mark_unarchive -> "mark:unarchive"
    | Mark_update_entity_types -> "mark:update-entity-types"
    | Mark_create_ok -> "mark:create-ok"
    | Mark_create_failed -> "mark:create-failed"
    | Mark_commit -> "mark:commit"
    | Mark_commit_ok -> "mark:commit-ok"
    | Mark_commit_failed -> "mark:commit-failed"
    | Mark_delete_ok -> "mark:delete-ok"
    | Mark_delete_failed -> "mark:delete-failed"
    | Mark_archive_ok -> "mark:archive-ok"
    | Mark_archive_failed -> "mark:archive-failed"
    | Mark_unarchive_ok -> "mark:unarchive-ok"
    | Mark_unarchive_failed -> "mark:unarchive-failed"
    | Mark_update_entity_types_ok -> "mark:update-entity-types-ok"
    | Mark_update_entity_types_failed -> "mark:update-entity-types-failed"
    | Mark_name_conversation -> "mark:name-conversation"
    | Mark_name_conversation_ok -> "mark:name-conversation-ok"
    | Mark_name_conversation_failed -> "mark:name-conversation-failed"
    | Mark_body_update_failed -> "mark:body-update-failed"
    | Mark_requested -> "mark:requested"
    | Mark_submit -> "mark:submit"
    | Mark_create_error -> "mark:create-error"
    | Mark_delete_error -> "mark:delete-error"
    | Bind_body_error -> "bind:body-error"
    | Frame_entity_type_added -> "frame:entity-type-added"
    | Frame_tag_schema_added -> "frame:tag-schema-added"
    | Frame_add_entity_type -> "frame:add-entity-type"
    | Frame_add_tag_schema -> "frame:add-tag-schema"
    | Frame_entity_type_add_ok -> "frame:entity-type-add-ok"
    | Frame_entity_type_add_failed -> "frame:entity-type-add-failed"
    | Frame_tag_schema_add_ok -> "frame:tag-schema-add-ok"
    | Frame_tag_schema_add_failed -> "frame:tag-schema-add-failed"
    | Principal_profiled -> "principal:profiled"
    | Principal_profile -> "principal:profile"
    | Bind_initiate -> "bind:initiate"
    | Bind_update_body -> "bind:update-body"
    | Bind_body_updated -> "bind:body-updated"
    | Bind_body_update_failed -> "bind:body-update-failed"
    | Match_search_requested -> "match:search-requested"
    | Match_search_results -> "match:search-results"
    | Match_search_failed -> "match:search-failed"
    | Match_resources_requested -> "match:resources-requested"
    | Match_resources_result -> "match:resources-result"
    | Match_resources_failed -> "match:resources-failed"
    | Match_limits_requested -> "match:limits-requested"
    | Match_limits_result -> "match:limits-result"
    | Match_limits_failed -> "match:limits-failed"
    | Gather_requested -> "gather:requested"
    | Gather_complete -> "gather:complete"
    | Gather_failed -> "gather:failed"
    | Gather_resource_requested -> "gather:resource-requested"
    | Gather_resource_complete -> "gather:resource-complete"
    | Gather_resource_failed -> "gather:resource-failed"
    | Gather_summary_requested -> "gather:summary-requested"
    | Gather_summary_result -> "gather:summary-result"
    | Gather_summary_failed -> "gather:summary-failed"
    | Gather_referenced_by_requested -> "gather:referenced-by-requested"
    | Gather_referenced_by_result -> "gather:referenced-by-result"
    | Gather_referenced_by_failed -> "gather:referenced-by-failed"
    | Gather_limits_requested -> "gather:limits-requested"
    | Gather_limits_result -> "gather:limits-result"
    | Gather_limits_failed -> "gather:limits-failed"
    | Browse_resource_requested -> "browse:resource-requested"
    | Browse_resource_result -> "browse:resource-result"
    | Browse_resource_failed -> "browse:resource-failed"
    | Browse_resources_requested -> "browse:resources-requested"
    | Browse_resources_result -> "browse:resources-result"
    | Browse_resources_failed -> "browse:resources-failed"
    | Browse_annotation_requested -> "browse:annotation-requested"
    | Browse_annotation_result -> "browse:annotation-result"
    | Browse_annotation_failed -> "browse:annotation-failed"
    | Browse_events_requested -> "browse:events-requested"
    | Browse_events_result -> "browse:events-result"
    | Browse_events_failed -> "browse:events-failed"
    | Browse_annotation_history_requested ->
        "browse:annotation-history-requested"
    | Browse_annotation_history_result -> "browse:annotation-history-result"
    | Browse_annotation_history_failed -> "browse:annotation-history-failed"
    | Browse_entity_types_requested -> "browse:entity-types-requested"
    | Browse_entity_types_result -> "browse:entity-types-result"
    | Browse_entity_types_failed -> "browse:entity-types-failed"
    | Browse_tag_schemas_requested -> "browse:tag-schemas-requested"
    | Browse_tag_schemas_result -> "browse:tag-schemas-result"
    | Browse_tag_schemas_failed -> "browse:tag-schemas-failed"
    | Browse_engines_requested -> "browse:engines-requested"
    | Browse_engines_result -> "browse:engines-result"
    | Browse_engines_failed -> "browse:engines-failed"
    | Browse_profiles_requested -> "browse:profiles-requested"
    | Browse_profiles_result -> "browse:profiles-result"
    | Browse_profiles_failed -> "browse:profiles-failed"
    | Browse_kb_requested -> "browse:kb-requested"
    | Browse_kb_result -> "browse:kb-result"
    | Browse_kb_failed -> "browse:kb-failed"
    | Browse_directory_requested -> "browse:directory-requested"
    | Browse_directory_result -> "browse:directory-result"
    | Browse_directory_failed -> "browse:directory-failed"
    | Browse_conversations_requested -> "browse:conversations-requested"
    | Browse_conversations_result -> "browse:conversations-result"
    | Browse_conversations_failed -> "browse:conversations-failed"
    | Browse_click -> "browse:click"
    | Browse_resource_open -> "browse:resource-open"
    | Browse_resource_viewed -> "browse:resource-viewed"
    | Browse_entity_type_clicked -> "browse:entity-type-clicked"
    | Panel_toggle -> "panel:toggle"
    | Panel_open -> "panel:open"
    | Panel_close -> "panel:close"
    | Shell_sidebar_toggle -> "shell:sidebar-toggle"
    | Tabs_close -> "tabs:close"
    | Tabs_reorder -> "tabs:reorder"
    | Nav_link_clicked -> "nav:link-clicked"
    | Nav_push -> "nav:push"
    | Nav_external -> "nav:external"
    | Beckon_hover -> "beckon:hover"
    | Beckon_focus -> "beckon:focus"
    | Beckon_sparkle -> "beckon:sparkle"
    | Job_append -> "job:append"
    | Job_append_ok -> "job:append-ok"
    | Job_append_failed -> "job:append-failed"
    | Job_report_progress -> "job:report-progress"
    | Job_checkpoint -> "job:checkpoint"
    | Job_announce -> "job:announce"
    | Job_status_requested -> "job:status-requested"
    | Job_list_requested -> "job:list-requested"
    | Job_create -> "job:create"
    | Job_ask -> "job:ask"
    | Job_take -> "job:take"
    | Job_claim -> "job:claim"
    | Job_settle -> "job:settle"
    | Job_cancel_requested -> "job:cancel-requested"
    | Job_register_workers -> "job:register-workers"
    | Job_workers_requested -> "job:workers-requested"
    | Job_status_result -> "job:status-result"
    | Job_status_failed -> "job:status-failed"
    | Job_list_result -> "job:list-result"
    | Job_list_failed -> "job:list-failed"
    | Job_created -> "job:created"
    | Job_create_failed -> "job:create-failed"
    | Job_ask_ok -> "job:ask-ok"
    | Job_ask_failed -> "job:ask-failed"
    | Job_take_ok -> "job:take-ok"
    | Job_take_failed -> "job:take-failed"
    | Job_claimed -> "job:claimed"
    | Job_claim_failed -> "job:claim-failed"
    | Job_settle_ok -> "job:settle-ok"
    | Job_settle_failed -> "job:settle-failed"
    | Job_cancel_ok -> "job:cancel-ok"
    | Job_cancel_failed -> "job:cancel-failed"
    | Job_register_workers_ok -> "job:register-workers-ok"
    | Job_register_workers_failed -> "job:register-workers-failed"
    | Job_workers_result -> "job:workers-result"
    | Job_workers_failed -> "job:workers-failed"
    | Conversation_run_started -> "conversation:run-started"
    | Conversation_tools_called -> "conversation:tools-called"
    | Conversation_tool_returned -> "conversation:tool-returned"
    | Conversation_run_ended -> "conversation:run-ended"
    | Conversation_start_run -> "conversation:start-run"
    | Conversation_start_run_ok -> "conversation:start-run-ok"
    | Conversation_start_run_failed -> "conversation:start-run-failed"
    | Conversation_call_tools -> "conversation:call-tools"
    | Conversation_call_tools_ok -> "conversation:call-tools-ok"
    | Conversation_call_tools_failed -> "conversation:call-tools-failed"
    | Conversation_return_tool -> "conversation:return-tool"
    | Conversation_return_tool_ok -> "conversation:return-tool-ok"
    | Conversation_return_tool_failed -> "conversation:return-tool-failed"
    | Conversation_end_run -> "conversation:end-run"
    | Conversation_end_run_ok -> "conversation:end-run-ok"
    | Conversation_end_run_failed -> "conversation:end-run-failed"
    | Weave_applied -> "weave:applied"
    | Smelt_settled -> "smelt:settled"
    | Weave_rebuild -> "weave:rebuild"
    | Weave_rebuild_ok -> "weave:rebuild-ok"
    | Weave_rebuild_failed -> "weave:rebuild-failed"
    | Settings_theme_changed -> "settings:theme-changed"
    | Settings_line_numbers_toggled -> "settings:line-numbers-toggled"
    | Settings_locale_changed -> "settings:locale-changed"
    | Settings_hover_delay_changed -> "settings:hover-delay-changed"
    | Bus_resume_gap -> "bus:resume-gap"
    | Session_joined -> "session:joined"
    | Session_left -> "session:left"

  let of_string = function
    | "yield:created" -> Some Yield_created
    | "yield:cloned" -> Some Yield_cloned
    | "yield:updated" -> Some Yield_updated
    | "yield:moved" -> Some Yield_moved
    | "yield:turn-added" -> Some Yield_turn_added
    | "yield:create" -> Some Yield_create
    | "yield:clone-persist" -> Some Yield_clone_persist
    | "yield:update" -> Some Yield_update
    | "yield:clone" -> Some Yield_clone
    | "yield:clone-token-requested" -> Some Yield_clone_token_requested
    | "yield:clone-resource-requested" -> Some Yield_clone_resource_requested
    | "yield:clone-create" -> Some Yield_clone_create
    | "yield:create-ok" -> Some Yield_create_ok
    | "yield:create-failed" -> Some Yield_create_failed
    | "yield:clone-persist-ok" -> Some Yield_clone_persist_ok
    | "yield:clone-persist-failed" -> Some Yield_clone_persist_failed
    | "yield:update-ok" -> Some Yield_update_ok
    | "yield:update-failed" -> Some Yield_update_failed
    | "yield:clone-token-generated" -> Some Yield_clone_token_generated
    | "yield:clone-token-failed" -> Some Yield_clone_token_failed
    | "yield:clone-resource-result" -> Some Yield_clone_resource_result
    | "yield:clone-resource-failed" -> Some Yield_clone_resource_failed
    | "yield:clone-created" -> Some Yield_clone_created
    | "yield:clone-create-failed" -> Some Yield_clone_create_failed
    | "yield:add-turn" -> Some Yield_add_turn
    | "yield:add-turn-ok" -> Some Yield_add_turn_ok
    | "yield:add-turn-failed" -> Some Yield_add_turn_failed
    | "mark:conversation-named" -> Some Mark_conversation_named
    | "mark:create-request" -> Some Mark_create_request
    | "mark:delete" -> Some Mark_delete
    | "mark:update-body" -> Some Mark_update_body
    | "mark:archive" -> Some Mark_archive
    | "mark:unarchive" -> Some Mark_unarchive
    | "mark:update-entity-types" -> Some Mark_update_entity_types
    | "mark:create-ok" -> Some Mark_create_ok
    | "mark:create-failed" -> Some Mark_create_failed
    | "mark:commit" -> Some Mark_commit
    | "mark:commit-ok" -> Some Mark_commit_ok
    | "mark:commit-failed" -> Some Mark_commit_failed
    | "mark:delete-ok" -> Some Mark_delete_ok
    | "mark:delete-failed" -> Some Mark_delete_failed
    | "mark:archive-ok" -> Some Mark_archive_ok
    | "mark:archive-failed" -> Some Mark_archive_failed
    | "mark:unarchive-ok" -> Some Mark_unarchive_ok
    | "mark:unarchive-failed" -> Some Mark_unarchive_failed
    | "mark:update-entity-types-ok" -> Some Mark_update_entity_types_ok
    | "mark:update-entity-types-failed" -> Some Mark_update_entity_types_failed
    | "mark:name-conversation" -> Some Mark_name_conversation
    | "mark:name-conversation-ok" -> Some Mark_name_conversation_ok
    | "mark:name-conversation-failed" -> Some Mark_name_conversation_failed
    | "mark:body-update-failed" -> Some Mark_body_update_failed
    | "mark:requested" -> Some Mark_requested
    | "mark:submit" -> Some Mark_submit
    | "mark:create-error" -> Some Mark_create_error
    | "mark:delete-error" -> Some Mark_delete_error
    | "bind:body-error" -> Some Bind_body_error
    | "frame:entity-type-added" -> Some Frame_entity_type_added
    | "frame:tag-schema-added" -> Some Frame_tag_schema_added
    | "frame:add-entity-type" -> Some Frame_add_entity_type
    | "frame:add-tag-schema" -> Some Frame_add_tag_schema
    | "frame:entity-type-add-ok" -> Some Frame_entity_type_add_ok
    | "frame:entity-type-add-failed" -> Some Frame_entity_type_add_failed
    | "frame:tag-schema-add-ok" -> Some Frame_tag_schema_add_ok
    | "frame:tag-schema-add-failed" -> Some Frame_tag_schema_add_failed
    | "principal:profiled" -> Some Principal_profiled
    | "principal:profile" -> Some Principal_profile
    | "bind:initiate" -> Some Bind_initiate
    | "bind:update-body" -> Some Bind_update_body
    | "bind:body-updated" -> Some Bind_body_updated
    | "bind:body-update-failed" -> Some Bind_body_update_failed
    | "match:search-requested" -> Some Match_search_requested
    | "match:search-results" -> Some Match_search_results
    | "match:search-failed" -> Some Match_search_failed
    | "match:resources-requested" -> Some Match_resources_requested
    | "match:resources-result" -> Some Match_resources_result
    | "match:resources-failed" -> Some Match_resources_failed
    | "match:limits-requested" -> Some Match_limits_requested
    | "match:limits-result" -> Some Match_limits_result
    | "match:limits-failed" -> Some Match_limits_failed
    | "gather:requested" -> Some Gather_requested
    | "gather:complete" -> Some Gather_complete
    | "gather:failed" -> Some Gather_failed
    | "gather:resource-requested" -> Some Gather_resource_requested
    | "gather:resource-complete" -> Some Gather_resource_complete
    | "gather:resource-failed" -> Some Gather_resource_failed
    | "gather:summary-requested" -> Some Gather_summary_requested
    | "gather:summary-result" -> Some Gather_summary_result
    | "gather:summary-failed" -> Some Gather_summary_failed
    | "gather:referenced-by-requested" -> Some Gather_referenced_by_requested
    | "gather:referenced-by-result" -> Some Gather_referenced_by_result
    | "gather:referenced-by-failed" -> Some Gather_referenced_by_failed
    | "gather:limits-requested" -> Some Gather_limits_requested
    | "gather:limits-result" -> Some Gather_limits_result
    | "gather:limits-failed" -> Some Gather_limits_failed
    | "browse:resource-requested" -> Some Browse_resource_requested
    | "browse:resource-result" -> Some Browse_resource_result
    | "browse:resource-failed" -> Some Browse_resource_failed
    | "browse:resources-requested" -> Some Browse_resources_requested
    | "browse:resources-result" -> Some Browse_resources_result
    | "browse:resources-failed" -> Some Browse_resources_failed
    | "browse:annotation-requested" -> Some Browse_annotation_requested
    | "browse:annotation-result" -> Some Browse_annotation_result
    | "browse:annotation-failed" -> Some Browse_annotation_failed
    | "browse:events-requested" -> Some Browse_events_requested
    | "browse:events-result" -> Some Browse_events_result
    | "browse:events-failed" -> Some Browse_events_failed
    | "browse:annotation-history-requested" ->
        Some Browse_annotation_history_requested
    | "browse:annotation-history-result" ->
        Some Browse_annotation_history_result
    | "browse:annotation-history-failed" ->
        Some Browse_annotation_history_failed
    | "browse:entity-types-requested" -> Some Browse_entity_types_requested
    | "browse:entity-types-result" -> Some Browse_entity_types_result
    | "browse:entity-types-failed" -> Some Browse_entity_types_failed
    | "browse:tag-schemas-requested" -> Some Browse_tag_schemas_requested
    | "browse:tag-schemas-result" -> Some Browse_tag_schemas_result
    | "browse:tag-schemas-failed" -> Some Browse_tag_schemas_failed
    | "browse:engines-requested" -> Some Browse_engines_requested
    | "browse:engines-result" -> Some Browse_engines_result
    | "browse:engines-failed" -> Some Browse_engines_failed
    | "browse:profiles-requested" -> Some Browse_profiles_requested
    | "browse:profiles-result" -> Some Browse_profiles_result
    | "browse:profiles-failed" -> Some Browse_profiles_failed
    | "browse:kb-requested" -> Some Browse_kb_requested
    | "browse:kb-result" -> Some Browse_kb_result
    | "browse:kb-failed" -> Some Browse_kb_failed
    | "browse:directory-requested" -> Some Browse_directory_requested
    | "browse:directory-result" -> Some Browse_directory_result
    | "browse:directory-failed" -> Some Browse_directory_failed
    | "browse:conversations-requested" -> Some Browse_conversations_requested
    | "browse:conversations-result" -> Some Browse_conversations_result
    | "browse:conversations-failed" -> Some Browse_conversations_failed
    | "browse:click" -> Some Browse_click
    | "browse:resource-open" -> Some Browse_resource_open
    | "browse:resource-viewed" -> Some Browse_resource_viewed
    | "browse:entity-type-clicked" -> Some Browse_entity_type_clicked
    | "panel:toggle" -> Some Panel_toggle
    | "panel:open" -> Some Panel_open
    | "panel:close" -> Some Panel_close
    | "shell:sidebar-toggle" -> Some Shell_sidebar_toggle
    | "tabs:close" -> Some Tabs_close
    | "tabs:reorder" -> Some Tabs_reorder
    | "nav:link-clicked" -> Some Nav_link_clicked
    | "nav:push" -> Some Nav_push
    | "nav:external" -> Some Nav_external
    | "beckon:hover" -> Some Beckon_hover
    | "beckon:focus" -> Some Beckon_focus
    | "beckon:sparkle" -> Some Beckon_sparkle
    | "job:append" -> Some Job_append
    | "job:append-ok" -> Some Job_append_ok
    | "job:append-failed" -> Some Job_append_failed
    | "job:report-progress" -> Some Job_report_progress
    | "job:checkpoint" -> Some Job_checkpoint
    | "job:announce" -> Some Job_announce
    | "job:status-requested" -> Some Job_status_requested
    | "job:list-requested" -> Some Job_list_requested
    | "job:create" -> Some Job_create
    | "job:ask" -> Some Job_ask
    | "job:take" -> Some Job_take
    | "job:claim" -> Some Job_claim
    | "job:settle" -> Some Job_settle
    | "job:cancel-requested" -> Some Job_cancel_requested
    | "job:register-workers" -> Some Job_register_workers
    | "job:workers-requested" -> Some Job_workers_requested
    | "job:status-result" -> Some Job_status_result
    | "job:status-failed" -> Some Job_status_failed
    | "job:list-result" -> Some Job_list_result
    | "job:list-failed" -> Some Job_list_failed
    | "job:created" -> Some Job_created
    | "job:create-failed" -> Some Job_create_failed
    | "job:ask-ok" -> Some Job_ask_ok
    | "job:ask-failed" -> Some Job_ask_failed
    | "job:take-ok" -> Some Job_take_ok
    | "job:take-failed" -> Some Job_take_failed
    | "job:claimed" -> Some Job_claimed
    | "job:claim-failed" -> Some Job_claim_failed
    | "job:settle-ok" -> Some Job_settle_ok
    | "job:settle-failed" -> Some Job_settle_failed
    | "job:cancel-ok" -> Some Job_cancel_ok
    | "job:cancel-failed" -> Some Job_cancel_failed
    | "job:register-workers-ok" -> Some Job_register_workers_ok
    | "job:register-workers-failed" -> Some Job_register_workers_failed
    | "job:workers-result" -> Some Job_workers_result
    | "job:workers-failed" -> Some Job_workers_failed
    | "conversation:run-started" -> Some Conversation_run_started
    | "conversation:tools-called" -> Some Conversation_tools_called
    | "conversation:tool-returned" -> Some Conversation_tool_returned
    | "conversation:run-ended" -> Some Conversation_run_ended
    | "conversation:start-run" -> Some Conversation_start_run
    | "conversation:start-run-ok" -> Some Conversation_start_run_ok
    | "conversation:start-run-failed" -> Some Conversation_start_run_failed
    | "conversation:call-tools" -> Some Conversation_call_tools
    | "conversation:call-tools-ok" -> Some Conversation_call_tools_ok
    | "conversation:call-tools-failed" -> Some Conversation_call_tools_failed
    | "conversation:return-tool" -> Some Conversation_return_tool
    | "conversation:return-tool-ok" -> Some Conversation_return_tool_ok
    | "conversation:return-tool-failed" -> Some Conversation_return_tool_failed
    | "conversation:end-run" -> Some Conversation_end_run
    | "conversation:end-run-ok" -> Some Conversation_end_run_ok
    | "conversation:end-run-failed" -> Some Conversation_end_run_failed
    | "weave:applied" -> Some Weave_applied
    | "smelt:settled" -> Some Smelt_settled
    | "weave:rebuild" -> Some Weave_rebuild
    | "weave:rebuild-ok" -> Some Weave_rebuild_ok
    | "weave:rebuild-failed" -> Some Weave_rebuild_failed
    | "settings:theme-changed" -> Some Settings_theme_changed
    | "settings:line-numbers-toggled" -> Some Settings_line_numbers_toggled
    | "settings:locale-changed" -> Some Settings_locale_changed
    | "settings:hover-delay-changed" -> Some Settings_hover_delay_changed
    | "bus:resume-gap" -> Some Bus_resume_gap
    | "session:joined" -> Some Session_joined
    | "session:left" -> Some Session_left
    | _ -> None
end

module Kb_session_status = struct
  type t = Authenticated | Expired | Signed_out

  let to_string = function
    | Authenticated -> "authenticated"
    | Expired -> "expired"
    | Signed_out -> "signed-out"

  let of_string = function
    | "authenticated" -> Some Authenticated
    | "expired" -> Some Expired
    | "signed-out" -> Some Signed_out
    | _ -> None
end

module Session_end_reason = struct
  type t = Expired | Refused

  let to_string = function Expired -> "expired" | Refused -> "refused"

  let of_string = function
    | "expired" -> Some Expired
    | "refused" -> Some Refused
    | _ -> None
end
