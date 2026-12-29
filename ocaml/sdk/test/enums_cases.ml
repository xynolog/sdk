(* Generated from the string enums among the schemas protocol/specs/src roots, its client types and its tables; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/enums.ml) *)

let () =
  let module Model = Xynolog.Enums.Added_representation_role in
  Alcotest.check Alcotest.string "Added_representation_role encode" "source"
    (Model.to_string Model.Source);
  Alcotest.check Alcotest.bool "Added_representation_role decode" true
    (Model.of_string "source" = Some Model.Source);
  Alcotest.check Alcotest.string "Added_representation_role encode" "thumbnail"
    (Model.to_string Model.Thumbnail);
  Alcotest.check Alcotest.bool "Added_representation_role decode" true
    (Model.of_string "thumbnail" = Some Model.Thumbnail);
  Alcotest.check Alcotest.string "Added_representation_role encode" "preview"
    (Model.to_string Model.Preview);
  Alcotest.check Alcotest.bool "Added_representation_role decode" true
    (Model.of_string "preview" = Some Model.Preview);
  Alcotest.check Alcotest.string "Added_representation_role encode" "optimized"
    (Model.to_string Model.Optimized);
  Alcotest.check Alcotest.bool "Added_representation_role decode" true
    (Model.of_string "optimized" = Some Model.Optimized);
  Alcotest.check Alcotest.string "Added_representation_role encode" "other"
    (Model.to_string Model.Other);
  Alcotest.check Alcotest.bool "Added_representation_role decode" true
    (Model.of_string "other" = Some Model.Other);
  Alcotest.check Alcotest.bool
    "Added_representation_role rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Api_version in
  Alcotest.check Alcotest.string "Api_version encode"
    "control.xynolog.org/v1alpha1"
    (Model.to_string Model.Control_xynolog_org_v1alpha1);
  Alcotest.check Alcotest.bool "Api_version decode" true
    (Model.of_string "control.xynolog.org/v1alpha1"
    = Some Model.Control_xynolog_org_v1alpha1);
  Alcotest.check Alcotest.bool "Api_version rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Body_purpose in
  Alcotest.check Alcotest.string "Body_purpose encode" "assessing"
    (Model.to_string Model.Assessing);
  Alcotest.check Alcotest.bool "Body_purpose decode" true
    (Model.of_string "assessing" = Some Model.Assessing);
  Alcotest.check Alcotest.string "Body_purpose encode" "bookmarking"
    (Model.to_string Model.Bookmarking);
  Alcotest.check Alcotest.bool "Body_purpose decode" true
    (Model.of_string "bookmarking" = Some Model.Bookmarking);
  Alcotest.check Alcotest.string "Body_purpose encode" "classifying"
    (Model.to_string Model.Classifying);
  Alcotest.check Alcotest.bool "Body_purpose decode" true
    (Model.of_string "classifying" = Some Model.Classifying);
  Alcotest.check Alcotest.string "Body_purpose encode" "commenting"
    (Model.to_string Model.Commenting);
  Alcotest.check Alcotest.bool "Body_purpose decode" true
    (Model.of_string "commenting" = Some Model.Commenting);
  Alcotest.check Alcotest.string "Body_purpose encode" "describing"
    (Model.to_string Model.Describing);
  Alcotest.check Alcotest.bool "Body_purpose decode" true
    (Model.of_string "describing" = Some Model.Describing);
  Alcotest.check Alcotest.string "Body_purpose encode" "editing"
    (Model.to_string Model.Editing);
  Alcotest.check Alcotest.bool "Body_purpose decode" true
    (Model.of_string "editing" = Some Model.Editing);
  Alcotest.check Alcotest.string "Body_purpose encode" "highlighting"
    (Model.to_string Model.Highlighting);
  Alcotest.check Alcotest.bool "Body_purpose decode" true
    (Model.of_string "highlighting" = Some Model.Highlighting);
  Alcotest.check Alcotest.string "Body_purpose encode" "identifying"
    (Model.to_string Model.Identifying);
  Alcotest.check Alcotest.bool "Body_purpose decode" true
    (Model.of_string "identifying" = Some Model.Identifying);
  Alcotest.check Alcotest.string "Body_purpose encode" "linking"
    (Model.to_string Model.Linking);
  Alcotest.check Alcotest.bool "Body_purpose decode" true
    (Model.of_string "linking" = Some Model.Linking);
  Alcotest.check Alcotest.string "Body_purpose encode" "moderating"
    (Model.to_string Model.Moderating);
  Alcotest.check Alcotest.bool "Body_purpose decode" true
    (Model.of_string "moderating" = Some Model.Moderating);
  Alcotest.check Alcotest.string "Body_purpose encode" "questioning"
    (Model.to_string Model.Questioning);
  Alcotest.check Alcotest.bool "Body_purpose decode" true
    (Model.of_string "questioning" = Some Model.Questioning);
  Alcotest.check Alcotest.string "Body_purpose encode" "replying"
    (Model.to_string Model.Replying);
  Alcotest.check Alcotest.bool "Body_purpose decode" true
    (Model.of_string "replying" = Some Model.Replying);
  Alcotest.check Alcotest.string "Body_purpose encode" "tagging"
    (Model.to_string Model.Tagging);
  Alcotest.check Alcotest.bool "Body_purpose decode" true
    (Model.of_string "tagging" = Some Model.Tagging);
  Alcotest.check Alcotest.bool "Body_purpose rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Control_sender in
  Alcotest.check Alcotest.string "Control_sender encode" "client"
    (Model.to_string Model.Client);
  Alcotest.check Alcotest.bool "Control_sender decode" true
    (Model.of_string "client" = Some Model.Client);
  Alcotest.check Alcotest.string "Control_sender encode" "launcher"
    (Model.to_string Model.Launcher);
  Alcotest.check Alcotest.bool "Control_sender decode" true
    (Model.of_string "launcher" = Some Model.Launcher);
  Alcotest.check Alcotest.bool "Control_sender rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Conversation_run_state in
  Alcotest.check Alcotest.string "Conversation_run_state encode" "open"
    (Model.to_string Model.Open);
  Alcotest.check Alcotest.bool "Conversation_run_state decode" true
    (Model.of_string "open" = Some Model.Open);
  Alcotest.check Alcotest.string "Conversation_run_state encode" "answered"
    (Model.to_string Model.Answered);
  Alcotest.check Alcotest.bool "Conversation_run_state decode" true
    (Model.of_string "answered" = Some Model.Answered);
  Alcotest.check Alcotest.string "Conversation_run_state encode" "failed"
    (Model.to_string Model.Failed);
  Alcotest.check Alcotest.bool "Conversation_run_state decode" true
    (Model.of_string "failed" = Some Model.Failed);
  Alcotest.check Alcotest.string "Conversation_run_state encode" "stopped"
    (Model.to_string Model.Stopped);
  Alcotest.check Alcotest.bool "Conversation_run_state decode" true
    (Model.of_string "stopped" = Some Model.Stopped);
  Alcotest.check Alcotest.bool "Conversation_run_state rejects unknown values"
    true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Derived_text_media_type in
  Alcotest.check Alcotest.string "Derived_text_media_type encode"
    "application/pdf"
    (Model.to_string Model.Application_pdf);
  Alcotest.check Alcotest.bool "Derived_text_media_type decode" true
    (Model.of_string "application/pdf" = Some Model.Application_pdf);
  Alcotest.check Alcotest.bool "Derived_text_media_type rejects unknown values"
    true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Extraction_declined_reason in
  Alcotest.check Alcotest.string "Extraction_declined_reason encode"
    "no-text-layer"
    (Model.to_string Model.No_text_layer);
  Alcotest.check Alcotest.bool "Extraction_declined_reason decode" true
    (Model.of_string "no-text-layer" = Some Model.No_text_layer);
  Alcotest.check Alcotest.string "Extraction_declined_reason encode" "encrypted"
    (Model.to_string Model.Encrypted);
  Alcotest.check Alcotest.bool "Extraction_declined_reason decode" true
    (Model.of_string "encrypted" = Some Model.Encrypted);
  Alcotest.check Alcotest.string "Extraction_declined_reason encode" "corrupt"
    (Model.to_string Model.Corrupt);
  Alcotest.check Alcotest.bool "Extraction_declined_reason decode" true
    (Model.of_string "corrupt" = Some Model.Corrupt);
  Alcotest.check Alcotest.string "Extraction_declined_reason encode" "too-large"
    (Model.to_string Model.Too_large);
  Alcotest.check Alcotest.bool "Extraction_declined_reason decode" true
    (Model.of_string "too-large" = Some Model.Too_large);
  Alcotest.check Alcotest.string "Extraction_declined_reason encode"
    "language-not-taken"
    (Model.to_string Model.Language_not_taken);
  Alcotest.check Alcotest.bool "Extraction_declined_reason decode" true
    (Model.of_string "language-not-taken" = Some Model.Language_not_taken);
  Alcotest.check Alcotest.bool
    "Extraction_declined_reason rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Extraction_method in
  Alcotest.check Alcotest.string "Extraction_method encode" "pdf-text-layer"
    (Model.to_string Model.Pdf_text_layer);
  Alcotest.check Alcotest.bool "Extraction_method decode" true
    (Model.of_string "pdf-text-layer" = Some Model.Pdf_text_layer);
  Alcotest.check Alcotest.string "Extraction_method encode" "table"
    (Model.to_string Model.Table);
  Alcotest.check Alcotest.bool "Extraction_method decode" true
    (Model.of_string "table" = Some Model.Table);
  Alcotest.check Alcotest.string "Extraction_method encode" "form"
    (Model.to_string Model.Form);
  Alcotest.check Alcotest.bool "Extraction_method decode" true
    (Model.of_string "form" = Some Model.Form);
  Alcotest.check Alcotest.string "Extraction_method encode" "ocr"
    (Model.to_string Model.Ocr);
  Alcotest.check Alcotest.bool "Extraction_method decode" true
    (Model.of_string "ocr" = Some Model.Ocr);
  Alcotest.check Alcotest.string "Extraction_method encode" "transcribed"
    (Model.to_string Model.Transcribed);
  Alcotest.check Alcotest.bool "Extraction_method decode" true
    (Model.of_string "transcribed" = Some Model.Transcribed);
  Alcotest.check Alcotest.bool "Extraction_method rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Failure_class in
  Alcotest.check Alcotest.string "Failure_class encode" "transient"
    (Model.to_string Model.Transient);
  Alcotest.check Alcotest.bool "Failure_class decode" true
    (Model.of_string "transient" = Some Model.Transient);
  Alcotest.check Alcotest.string "Failure_class encode" "deterministic"
    (Model.to_string Model.Deterministic);
  Alcotest.check Alcotest.bool "Failure_class decode" true
    (Model.of_string "deterministic" = Some Model.Deterministic);
  Alcotest.check Alcotest.string "Failure_class encode" "withheld"
    (Model.to_string Model.Withheld);
  Alcotest.check Alcotest.bool "Failure_class decode" true
    (Model.of_string "withheld" = Some Model.Withheld);
  Alcotest.check Alcotest.bool "Failure_class rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Given_text_kind in
  Alcotest.check Alcotest.string "Given_text_kind encode" "instructions"
    (Model.to_string Model.Instructions);
  Alcotest.check Alcotest.bool "Given_text_kind decode" true
    (Model.of_string "instructions" = Some Model.Instructions);
  Alcotest.check Alcotest.string "Given_text_kind encode" "tool-definitions"
    (Model.to_string Model.Tool_definitions);
  Alcotest.check Alcotest.bool "Given_text_kind decode" true
    (Model.of_string "tool-definitions" = Some Model.Tool_definitions);
  Alcotest.check Alcotest.bool "Given_text_kind rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Inference_provider in
  Alcotest.check Alcotest.string "Inference_provider encode" "anthropic"
    (Model.to_string Model.Anthropic);
  Alcotest.check Alcotest.bool "Inference_provider decode" true
    (Model.of_string "anthropic" = Some Model.Anthropic);
  Alcotest.check Alcotest.string "Inference_provider encode" "google"
    (Model.to_string Model.Google);
  Alcotest.check Alcotest.bool "Inference_provider decode" true
    (Model.of_string "google" = Some Model.Google);
  Alcotest.check Alcotest.string "Inference_provider encode" "llamacpp"
    (Model.to_string Model.Llamacpp);
  Alcotest.check Alcotest.bool "Inference_provider decode" true
    (Model.of_string "llamacpp" = Some Model.Llamacpp);
  Alcotest.check Alcotest.string "Inference_provider encode" "ollama"
    (Model.to_string Model.Ollama);
  Alcotest.check Alcotest.bool "Inference_provider decode" true
    (Model.of_string "ollama" = Some Model.Ollama);
  Alcotest.check Alcotest.string "Inference_provider encode" "openai"
    (Model.to_string Model.Openai);
  Alcotest.check Alcotest.bool "Inference_provider decode" true
    (Model.of_string "openai" = Some Model.Openai);
  Alcotest.check Alcotest.string "Inference_provider encode" "together"
    (Model.to_string Model.Together);
  Alcotest.check Alcotest.bool "Inference_provider decode" true
    (Model.of_string "together" = Some Model.Together);
  Alcotest.check Alcotest.string "Inference_provider encode" "vllm"
    (Model.to_string Model.Vllm);
  Alcotest.check Alcotest.bool "Inference_provider decode" true
    (Model.of_string "vllm" = Some Model.Vllm);
  Alcotest.check Alcotest.bool "Inference_provider rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Job_rule in
  Alcotest.check Alcotest.string "Job_rule encode" "resource-text"
    (Model.to_string Model.Resource_text);
  Alcotest.check Alcotest.bool "Job_rule decode" true
    (Model.of_string "resource-text" = Some Model.Resource_text);
  Alcotest.check Alcotest.bool "Job_rule rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Job_type in
  Alcotest.check Alcotest.string "Job_type encode" "mark"
    (Model.to_string Model.Mark);
  Alcotest.check Alcotest.bool "Job_type decode" true
    (Model.of_string "mark" = Some Model.Mark);
  Alcotest.check Alcotest.string "Job_type encode" "yield"
    (Model.to_string Model.Yield);
  Alcotest.check Alcotest.bool "Job_type decode" true
    (Model.of_string "yield" = Some Model.Yield);
  Alcotest.check Alcotest.bool "Job_type rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Job_yield in
  Alcotest.check Alcotest.string "Job_yield encode" "resource"
    (Model.to_string Model.Resource);
  Alcotest.check Alcotest.bool "Job_yield decode" true
    (Model.of_string "resource" = Some Model.Resource);
  Alcotest.check Alcotest.string "Job_yield encode" "anchored-text"
    (Model.to_string Model.Anchored_text);
  Alcotest.check Alcotest.bool "Job_yield decode" true
    (Model.of_string "anchored-text" = Some Model.Anchored_text);
  Alcotest.check Alcotest.bool "Job_yield rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Kb_placement in
  Alcotest.check Alcotest.string "Kb_placement encode" "local"
    (Model.to_string Model.Local);
  Alcotest.check Alcotest.bool "Kb_placement decode" true
    (Model.of_string "local" = Some Model.Local);
  Alcotest.check Alcotest.string "Kb_placement encode" "codespace"
    (Model.to_string Model.Codespace);
  Alcotest.check Alcotest.bool "Kb_placement decode" true
    (Model.of_string "codespace" = Some Model.Codespace);
  Alcotest.check Alcotest.bool "Kb_placement rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Librarian_model_asked in
  Alcotest.check Alcotest.string "Librarian_model_asked encode" "unasked"
    (Model.to_string Model.Unasked);
  Alcotest.check Alcotest.bool "Librarian_model_asked decode" true
    (Model.of_string "unasked" = Some Model.Unasked);
  Alcotest.check Alcotest.string "Librarian_model_asked encode" "answered"
    (Model.to_string Model.Answered);
  Alcotest.check Alcotest.bool "Librarian_model_asked decode" true
    (Model.of_string "answered" = Some Model.Answered);
  Alcotest.check Alcotest.string "Librarian_model_asked encode" "failed"
    (Model.to_string Model.Failed);
  Alcotest.check Alcotest.bool "Librarian_model_asked decode" true
    (Model.of_string "failed" = Some Model.Failed);
  Alcotest.check Alcotest.bool "Librarian_model_asked rejects unknown values"
    true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Librarian_store_asked in
  Alcotest.check Alcotest.string "Librarian_store_asked encode" "answered"
    (Model.to_string Model.Answered);
  Alcotest.check Alcotest.bool "Librarian_store_asked decode" true
    (Model.of_string "answered" = Some Model.Answered);
  Alcotest.check Alcotest.string "Librarian_store_asked encode" "failed"
    (Model.to_string Model.Failed);
  Alcotest.check Alcotest.bool "Librarian_store_asked decode" true
    (Model.of_string "failed" = Some Model.Failed);
  Alcotest.check Alcotest.bool "Librarian_store_asked rejects unknown values"
    true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Log_format in
  Alcotest.check Alcotest.string "Log_format encode" "json"
    (Model.to_string Model.Json);
  Alcotest.check Alcotest.bool "Log_format decode" true
    (Model.of_string "json" = Some Model.Json);
  Alcotest.check Alcotest.string "Log_format encode" "simple"
    (Model.to_string Model.Simple);
  Alcotest.check Alcotest.bool "Log_format decode" true
    (Model.of_string "simple" = Some Model.Simple);
  Alcotest.check Alcotest.bool "Log_format rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Log_level in
  Alcotest.check Alcotest.string "Log_level encode" "error"
    (Model.to_string Model.Error);
  Alcotest.check Alcotest.bool "Log_level decode" true
    (Model.of_string "error" = Some Model.Error);
  Alcotest.check Alcotest.string "Log_level encode" "warn"
    (Model.to_string Model.Warn);
  Alcotest.check Alcotest.bool "Log_level decode" true
    (Model.of_string "warn" = Some Model.Warn);
  Alcotest.check Alcotest.string "Log_level encode" "info"
    (Model.to_string Model.Info);
  Alcotest.check Alcotest.bool "Log_level decode" true
    (Model.of_string "info" = Some Model.Info);
  Alcotest.check Alcotest.string "Log_level encode" "http"
    (Model.to_string Model.Http);
  Alcotest.check Alcotest.bool "Log_level decode" true
    (Model.of_string "http" = Some Model.Http);
  Alcotest.check Alcotest.string "Log_level encode" "debug"
    (Model.to_string Model.Debug);
  Alcotest.check Alcotest.bool "Log_level decode" true
    (Model.of_string "debug" = Some Model.Debug);
  Alcotest.check Alcotest.bool "Log_level rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Made_as in
  Alcotest.check Alcotest.string "Made_as encode" "message"
    (Model.to_string Model.Message);
  Alcotest.check Alcotest.bool "Made_as decode" true
    (Model.of_string "message" = Some Model.Message);
  Alcotest.check Alcotest.string "Made_as encode" "instructions"
    (Model.to_string Model.Instructions);
  Alcotest.check Alcotest.bool "Made_as decode" true
    (Model.of_string "instructions" = Some Model.Instructions);
  Alcotest.check Alcotest.string "Made_as encode" "tool-definitions"
    (Model.to_string Model.Tool_definitions);
  Alcotest.check Alcotest.bool "Made_as decode" true
    (Model.of_string "tool-definitions" = Some Model.Tool_definitions);
  Alcotest.check Alcotest.bool "Made_as rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Motivation in
  Alcotest.check Alcotest.string "Motivation encode" "assessing"
    (Model.to_string Model.Assessing);
  Alcotest.check Alcotest.bool "Motivation decode" true
    (Model.of_string "assessing" = Some Model.Assessing);
  Alcotest.check Alcotest.string "Motivation encode" "commenting"
    (Model.to_string Model.Commenting);
  Alcotest.check Alcotest.bool "Motivation decode" true
    (Model.of_string "commenting" = Some Model.Commenting);
  Alcotest.check Alcotest.string "Motivation encode" "highlighting"
    (Model.to_string Model.Highlighting);
  Alcotest.check Alcotest.bool "Motivation decode" true
    (Model.of_string "highlighting" = Some Model.Highlighting);
  Alcotest.check Alcotest.string "Motivation encode" "linking"
    (Model.to_string Model.Linking);
  Alcotest.check Alcotest.bool "Motivation decode" true
    (Model.of_string "linking" = Some Model.Linking);
  Alcotest.check Alcotest.string "Motivation encode" "tagging"
    (Model.to_string Model.Tagging);
  Alcotest.check Alcotest.bool "Motivation decode" true
    (Model.of_string "tagging" = Some Model.Tagging);
  Alcotest.check Alcotest.bool "Motivation rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Origin_learned in
  Alcotest.check Alcotest.string "Origin_learned encode" "given"
    (Model.to_string Model.Given);
  Alcotest.check Alcotest.bool "Origin_learned decode" true
    (Model.of_string "given" = Some Model.Given);
  Alcotest.check Alcotest.string "Origin_learned encode" "read"
    (Model.to_string Model.Read);
  Alcotest.check Alcotest.bool "Origin_learned decode" true
    (Model.of_string "read" = Some Model.Read);
  Alcotest.check Alcotest.string "Origin_learned encode" "stated"
    (Model.to_string Model.Stated);
  Alcotest.check Alcotest.bool "Origin_learned decode" true
    (Model.of_string "stated" = Some Model.Stated);
  Alcotest.check Alcotest.bool "Origin_learned rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Output_stream in
  Alcotest.check Alcotest.string "Output_stream encode" "stdout"
    (Model.to_string Model.Stdout);
  Alcotest.check Alcotest.bool "Output_stream decode" true
    (Model.of_string "stdout" = Some Model.Stdout);
  Alcotest.check Alcotest.string "Output_stream encode" "stderr"
    (Model.to_string Model.Stderr);
  Alcotest.check Alcotest.bool "Output_stream decode" true
    (Model.of_string "stderr" = Some Model.Stderr);
  Alcotest.check Alcotest.bool "Output_stream rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Pdf_class in
  Alcotest.check Alcotest.string "Pdf_class encode" "A"
    (Model.to_string Model.A);
  Alcotest.check Alcotest.bool "Pdf_class decode" true
    (Model.of_string "A" = Some Model.A);
  Alcotest.check Alcotest.string "Pdf_class encode" "B"
    (Model.to_string Model.B);
  Alcotest.check Alcotest.bool "Pdf_class decode" true
    (Model.of_string "B" = Some Model.B);
  Alcotest.check Alcotest.string "Pdf_class encode" "C"
    (Model.to_string Model.C);
  Alcotest.check Alcotest.bool "Pdf_class decode" true
    (Model.of_string "C" = Some Model.C);
  Alcotest.check Alcotest.string "Pdf_class encode" "D"
    (Model.to_string Model.D);
  Alcotest.check Alcotest.bool "Pdf_class decode" true
    (Model.of_string "D" = Some Model.D);
  Alcotest.check Alcotest.string "Pdf_class encode" "E"
    (Model.to_string Model.E);
  Alcotest.check Alcotest.bool "Pdf_class decode" true
    (Model.of_string "E" = Some Model.E);
  Alcotest.check Alcotest.string "Pdf_class encode" "F"
    (Model.to_string Model.F);
  Alcotest.check Alcotest.bool "Pdf_class decode" true
    (Model.of_string "F" = Some Model.F);
  Alcotest.check Alcotest.string "Pdf_class encode" "G"
    (Model.to_string Model.G);
  Alcotest.check Alcotest.bool "Pdf_class decode" true
    (Model.of_string "G" = Some Model.G);
  Alcotest.check Alcotest.bool "Pdf_class rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Run_end in
  Alcotest.check Alcotest.string "Run_end encode" "failed"
    (Model.to_string Model.Failed);
  Alcotest.check Alcotest.bool "Run_end decode" true
    (Model.of_string "failed" = Some Model.Failed);
  Alcotest.check Alcotest.string "Run_end encode" "stopped"
    (Model.to_string Model.Stopped);
  Alcotest.check Alcotest.bool "Run_end decode" true
    (Model.of_string "stopped" = Some Model.Stopped);
  Alcotest.check Alcotest.bool "Run_end rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Run_service in
  Alcotest.check Alcotest.string "Run_service encode" "archivist"
    (Model.to_string Model.Archivist);
  Alcotest.check Alcotest.bool "Run_service decode" true
    (Model.of_string "archivist" = Some Model.Archivist);
  Alcotest.check Alcotest.string "Run_service encode" "dispatcher"
    (Model.to_string Model.Dispatcher);
  Alcotest.check Alcotest.bool "Run_service decode" true
    (Model.of_string "dispatcher" = Some Model.Dispatcher);
  Alcotest.check Alcotest.string "Run_service encode" "gateway"
    (Model.to_string Model.Gateway);
  Alcotest.check Alcotest.bool "Run_service decode" true
    (Model.of_string "gateway" = Some Model.Gateway);
  Alcotest.check Alcotest.string "Run_service encode" "librarian"
    (Model.to_string Model.Librarian);
  Alcotest.check Alcotest.bool "Run_service decode" true
    (Model.of_string "librarian" = Some Model.Librarian);
  Alcotest.check Alcotest.string "Run_service encode" "smelter"
    (Model.to_string Model.Smelter);
  Alcotest.check Alcotest.bool "Run_service decode" true
    (Model.of_string "smelter" = Some Model.Smelter);
  Alcotest.check Alcotest.string "Run_service encode" "weaver"
    (Model.to_string Model.Weaver);
  Alcotest.check Alcotest.bool "Run_service decode" true
    (Model.of_string "weaver" = Some Model.Weaver);
  Alcotest.check Alcotest.string "Run_service encode" "worker"
    (Model.to_string Model.Worker);
  Alcotest.check Alcotest.bool "Run_service decode" true
    (Model.of_string "worker" = Some Model.Worker);
  Alcotest.check Alcotest.bool "Run_service rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Runtime in
  Alcotest.check Alcotest.string "Runtime encode" "container"
    (Model.to_string Model.Container);
  Alcotest.check Alcotest.bool "Runtime decode" true
    (Model.of_string "container" = Some Model.Container);
  Alcotest.check Alcotest.string "Runtime encode" "podman"
    (Model.to_string Model.Podman);
  Alcotest.check Alcotest.bool "Runtime decode" true
    (Model.of_string "podman" = Some Model.Podman);
  Alcotest.check Alcotest.string "Runtime encode" "docker"
    (Model.to_string Model.Docker);
  Alcotest.check Alcotest.bool "Runtime decode" true
    (Model.of_string "docker" = Some Model.Docker);
  Alcotest.check Alcotest.bool "Runtime rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Runtime_verdict in
  Alcotest.check Alcotest.string "Runtime_verdict encode" "answers"
    (Model.to_string Model.Answers);
  Alcotest.check Alcotest.bool "Runtime_verdict decode" true
    (Model.of_string "answers" = Some Model.Answers);
  Alcotest.check Alcotest.string "Runtime_verdict encode" "refuses"
    (Model.to_string Model.Refuses);
  Alcotest.check Alcotest.bool "Runtime_verdict decode" true
    (Model.of_string "refuses" = Some Model.Refuses);
  Alcotest.check Alcotest.string "Runtime_verdict encode" "no-verdict"
    (Model.to_string Model.No_verdict);
  Alcotest.check Alcotest.bool "Runtime_verdict decode" true
    (Model.of_string "no-verdict" = Some Model.No_verdict);
  Alcotest.check Alcotest.bool "Runtime_verdict rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Service_group in
  Alcotest.check Alcotest.string "Service_group encode" "record"
    (Model.to_string Model.Record);
  Alcotest.check Alcotest.bool "Service_group decode" true
    (Model.of_string "record" = Some Model.Record);
  Alcotest.check Alcotest.string "Service_group encode" "index"
    (Model.to_string Model.Index);
  Alcotest.check Alcotest.bool "Service_group decode" true
    (Model.of_string "index" = Some Model.Index);
  Alcotest.check Alcotest.string "Service_group encode" "issuer"
    (Model.to_string Model.Issuer);
  Alcotest.check Alcotest.bool "Service_group decode" true
    (Model.of_string "issuer" = Some Model.Issuer);
  Alcotest.check Alcotest.string "Service_group encode" "knowledge-workers"
    (Model.to_string Model.Knowledge_workers);
  Alcotest.check Alcotest.bool "Service_group decode" true
    (Model.of_string "knowledge-workers" = Some Model.Knowledge_workers);
  Alcotest.check Alcotest.string "Service_group encode" "providers"
    (Model.to_string Model.Providers);
  Alcotest.check Alcotest.bool "Service_group decode" true
    (Model.of_string "providers" = Some Model.Providers);
  Alcotest.check Alcotest.string "Service_group encode" "telemetry"
    (Model.to_string Model.Telemetry);
  Alcotest.check Alcotest.bool "Service_group decode" true
    (Model.of_string "telemetry" = Some Model.Telemetry);
  Alcotest.check Alcotest.bool "Service_group rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Service_role in
  Alcotest.check Alcotest.string "Service_role encode" "gateway"
    (Model.to_string Model.Gateway);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "gateway" = Some Model.Gateway);
  Alcotest.check Alcotest.string "Service_role encode" "archivist"
    (Model.to_string Model.Archivist);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "archivist" = Some Model.Archivist);
  Alcotest.check Alcotest.string "Service_role encode" "dispatcher"
    (Model.to_string Model.Dispatcher);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "dispatcher" = Some Model.Dispatcher);
  Alcotest.check Alcotest.string "Service_role encode" "messaging"
    (Model.to_string Model.Messaging);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "messaging" = Some Model.Messaging);
  Alcotest.check Alcotest.string "Service_role encode" "librarian"
    (Model.to_string Model.Librarian);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "librarian" = Some Model.Librarian);
  Alcotest.check Alcotest.string "Service_role encode" "smelter"
    (Model.to_string Model.Smelter);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "smelter" = Some Model.Smelter);
  Alcotest.check Alcotest.string "Service_role encode" "weaver"
    (Model.to_string Model.Weaver);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "weaver" = Some Model.Weaver);
  Alcotest.check Alcotest.string "Service_role encode" "graph"
    (Model.to_string Model.Graph);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "graph" = Some Model.Graph);
  Alcotest.check Alcotest.string "Service_role encode" "vectors"
    (Model.to_string Model.Vectors);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "vectors" = Some Model.Vectors);
  Alcotest.check Alcotest.string "Service_role encode" "identity"
    (Model.to_string Model.Identity);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "identity" = Some Model.Identity);
  Alcotest.check Alcotest.string "Service_role encode" "identity-store"
    (Model.to_string Model.Identity_store);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "identity-store" = Some Model.Identity_store);
  Alcotest.check Alcotest.string "Service_role encode" "worker"
    (Model.to_string Model.Worker);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "worker" = Some Model.Worker);
  Alcotest.check Alcotest.string "Service_role encode" "inference"
    (Model.to_string Model.Inference);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "inference" = Some Model.Inference);
  Alcotest.check Alcotest.string "Service_role encode" "embedding"
    (Model.to_string Model.Embedding);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "embedding" = Some Model.Embedding);
  Alcotest.check Alcotest.string "Service_role encode" "collector"
    (Model.to_string Model.Collector);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "collector" = Some Model.Collector);
  Alcotest.check Alcotest.string "Service_role encode" "traces"
    (Model.to_string Model.Traces);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "traces" = Some Model.Traces);
  Alcotest.check Alcotest.string "Service_role encode" "metrics"
    (Model.to_string Model.Metrics);
  Alcotest.check Alcotest.bool "Service_role decode" true
    (Model.of_string "metrics" = Some Model.Metrics);
  Alcotest.check Alcotest.bool "Service_role rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Stack_api_version in
  Alcotest.check Alcotest.string "Stack_api_version encode"
    "xynolog.org/v1alpha1"
    (Model.to_string Model.Xynolog_org_v1alpha1);
  Alcotest.check Alcotest.bool "Stack_api_version decode" true
    (Model.of_string "xynolog.org/v1alpha1" = Some Model.Xynolog_org_v1alpha1);
  Alcotest.check Alcotest.bool "Stack_api_version rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Supported_media_type in
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/plain"
    (Model.to_string Model.Text_plain);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/plain" = Some Model.Text_plain);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/markdown"
    (Model.to_string Model.Text_markdown);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/markdown" = Some Model.Text_markdown);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/html"
    (Model.to_string Model.Text_html);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/html" = Some Model.Text_html);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/css"
    (Model.to_string Model.Text_css);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/css" = Some Model.Text_css);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/csv"
    (Model.to_string Model.Text_csv);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/csv" = Some Model.Text_csv);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/xml"
    (Model.to_string Model.Text_xml);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/xml" = Some Model.Text_xml);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/json"
    (Model.to_string Model.Application_json);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/json" = Some Model.Application_json);
  Alcotest.check Alcotest.string "Supported_media_type encode" "application/xml"
    (Model.to_string Model.Application_xml);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/xml" = Some Model.Application_xml);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/yaml"
    (Model.to_string Model.Application_yaml);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/yaml" = Some Model.Application_yaml);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/x-yaml"
    (Model.to_string Model.Application_x_yaml);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/x-yaml" = Some Model.Application_x_yaml);
  Alcotest.check Alcotest.string "Supported_media_type encode" "application/pdf"
    (Model.to_string Model.Application_pdf);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/pdf" = Some Model.Application_pdf);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/msword"
    (Model.to_string Model.Application_msword);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/msword" = Some Model.Application_msword);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
    (Model.to_string
       Model
       .Application_vnd_openxmlformats_officedocument_wordprocessingml_document);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string
       "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
    = Some
        Model
        .Application_vnd_openxmlformats_officedocument_wordprocessingml_document
    );
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/vnd.ms-excel"
    (Model.to_string Model.Application_vnd_ms_excel);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/vnd.ms-excel"
    = Some Model.Application_vnd_ms_excel);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    (Model.to_string
       Model.Application_vnd_openxmlformats_officedocument_spreadsheetml_sheet);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string
       "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    = Some
        Model.Application_vnd_openxmlformats_officedocument_spreadsheetml_sheet
    );
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/vnd.ms-powerpoint"
    (Model.to_string Model.Application_vnd_ms_powerpoint);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/vnd.ms-powerpoint"
    = Some Model.Application_vnd_ms_powerpoint);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/vnd.openxmlformats-officedocument.presentationml.presentation"
    (Model.to_string
       Model
       .Application_vnd_openxmlformats_officedocument_presentationml_presentation);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string
       "application/vnd.openxmlformats-officedocument.presentationml.presentation"
    = Some
        Model
        .Application_vnd_openxmlformats_officedocument_presentationml_presentation
    );
  Alcotest.check Alcotest.string "Supported_media_type encode" "application/zip"
    (Model.to_string Model.Application_zip);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/zip" = Some Model.Application_zip);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/gzip"
    (Model.to_string Model.Application_gzip);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/gzip" = Some Model.Application_gzip);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/x-tar"
    (Model.to_string Model.Application_x_tar);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/x-tar" = Some Model.Application_x_tar);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/x-7z-compressed"
    (Model.to_string Model.Application_x_7z_compressed);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/x-7z-compressed"
    = Some Model.Application_x_7z_compressed);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/octet-stream"
    (Model.to_string Model.Application_octet_stream);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/octet-stream"
    = Some Model.Application_octet_stream);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/wasm"
    (Model.to_string Model.Application_wasm);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/wasm" = Some Model.Application_wasm);
  Alcotest.check Alcotest.string "Supported_media_type encode" "image/png"
    (Model.to_string Model.Image_png);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "image/png" = Some Model.Image_png);
  Alcotest.check Alcotest.string "Supported_media_type encode" "image/jpeg"
    (Model.to_string Model.Image_jpeg);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "image/jpeg" = Some Model.Image_jpeg);
  Alcotest.check Alcotest.string "Supported_media_type encode" "image/gif"
    (Model.to_string Model.Image_gif);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "image/gif" = Some Model.Image_gif);
  Alcotest.check Alcotest.string "Supported_media_type encode" "image/webp"
    (Model.to_string Model.Image_webp);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "image/webp" = Some Model.Image_webp);
  Alcotest.check Alcotest.string "Supported_media_type encode" "image/svg+xml"
    (Model.to_string Model.Image_svg_plusxml);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "image/svg+xml" = Some Model.Image_svg_plusxml);
  Alcotest.check Alcotest.string "Supported_media_type encode" "image/bmp"
    (Model.to_string Model.Image_bmp);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "image/bmp" = Some Model.Image_bmp);
  Alcotest.check Alcotest.string "Supported_media_type encode" "image/tiff"
    (Model.to_string Model.Image_tiff);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "image/tiff" = Some Model.Image_tiff);
  Alcotest.check Alcotest.string "Supported_media_type encode" "image/x-icon"
    (Model.to_string Model.Image_x_icon);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "image/x-icon" = Some Model.Image_x_icon);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/vnd.apple.drawing"
    (Model.to_string Model.Application_vnd_apple_drawing);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/vnd.apple.drawing"
    = Some Model.Application_vnd_apple_drawing);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/vnd.xynolog.anchored-text+json"
    (Model.to_string Model.Application_vnd_xynolog_anchored_text_plusjson);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/vnd.xynolog.anchored-text+json"
    = Some Model.Application_vnd_xynolog_anchored_text_plusjson);
  Alcotest.check Alcotest.string "Supported_media_type encode" "video/mp4"
    (Model.to_string Model.Video_mp4);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "video/mp4" = Some Model.Video_mp4);
  Alcotest.check Alcotest.string "Supported_media_type encode" "video/mpeg"
    (Model.to_string Model.Video_mpeg);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "video/mpeg" = Some Model.Video_mpeg);
  Alcotest.check Alcotest.string "Supported_media_type encode" "video/webm"
    (Model.to_string Model.Video_webm);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "video/webm" = Some Model.Video_webm);
  Alcotest.check Alcotest.string "Supported_media_type encode" "video/ogg"
    (Model.to_string Model.Video_ogg);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "video/ogg" = Some Model.Video_ogg);
  Alcotest.check Alcotest.string "Supported_media_type encode" "video/quicktime"
    (Model.to_string Model.Video_quicktime);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "video/quicktime" = Some Model.Video_quicktime);
  Alcotest.check Alcotest.string "Supported_media_type encode" "video/x-msvideo"
    (Model.to_string Model.Video_x_msvideo);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "video/x-msvideo" = Some Model.Video_x_msvideo);
  Alcotest.check Alcotest.string "Supported_media_type encode" "audio/mpeg"
    (Model.to_string Model.Audio_mpeg);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "audio/mpeg" = Some Model.Audio_mpeg);
  Alcotest.check Alcotest.string "Supported_media_type encode" "audio/wav"
    (Model.to_string Model.Audio_wav);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "audio/wav" = Some Model.Audio_wav);
  Alcotest.check Alcotest.string "Supported_media_type encode" "audio/ogg"
    (Model.to_string Model.Audio_ogg);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "audio/ogg" = Some Model.Audio_ogg);
  Alcotest.check Alcotest.string "Supported_media_type encode" "audio/webm"
    (Model.to_string Model.Audio_webm);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "audio/webm" = Some Model.Audio_webm);
  Alcotest.check Alcotest.string "Supported_media_type encode" "audio/aac"
    (Model.to_string Model.Audio_aac);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "audio/aac" = Some Model.Audio_aac);
  Alcotest.check Alcotest.string "Supported_media_type encode" "audio/flac"
    (Model.to_string Model.Audio_flac);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "audio/flac" = Some Model.Audio_flac);
  Alcotest.check Alcotest.string "Supported_media_type encode" "audio/mp4"
    (Model.to_string Model.Audio_mp4);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "audio/mp4" = Some Model.Audio_mp4);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/javascript"
    (Model.to_string Model.Text_javascript);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/javascript" = Some Model.Text_javascript);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/javascript"
    (Model.to_string Model.Application_javascript);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/javascript"
    = Some Model.Application_javascript);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "text/x-typescript"
    (Model.to_string Model.Text_x_typescript);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/x-typescript" = Some Model.Text_x_typescript);
  Alcotest.check Alcotest.string "Supported_media_type encode"
    "application/typescript"
    (Model.to_string Model.Application_typescript);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "application/typescript"
    = Some Model.Application_typescript);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/x-python"
    (Model.to_string Model.Text_x_python);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/x-python" = Some Model.Text_x_python);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/x-java"
    (Model.to_string Model.Text_x_java);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/x-java" = Some Model.Text_x_java);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/x-c"
    (Model.to_string Model.Text_x_c);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/x-c" = Some Model.Text_x_c);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/x-c++"
    (Model.to_string Model.Text_x_c_plus_plus);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/x-c++" = Some Model.Text_x_c_plus_plus);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/x-csharp"
    (Model.to_string Model.Text_x_csharp);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/x-csharp" = Some Model.Text_x_csharp);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/x-go"
    (Model.to_string Model.Text_x_go);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/x-go" = Some Model.Text_x_go);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/x-rust"
    (Model.to_string Model.Text_x_rust);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/x-rust" = Some Model.Text_x_rust);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/x-ruby"
    (Model.to_string Model.Text_x_ruby);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/x-ruby" = Some Model.Text_x_ruby);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/x-php"
    (Model.to_string Model.Text_x_php);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/x-php" = Some Model.Text_x_php);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/x-swift"
    (Model.to_string Model.Text_x_swift);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/x-swift" = Some Model.Text_x_swift);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/x-kotlin"
    (Model.to_string Model.Text_x_kotlin);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/x-kotlin" = Some Model.Text_x_kotlin);
  Alcotest.check Alcotest.string "Supported_media_type encode" "text/x-shell"
    (Model.to_string Model.Text_x_shell);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "text/x-shell" = Some Model.Text_x_shell);
  Alcotest.check Alcotest.string "Supported_media_type encode" "font/woff"
    (Model.to_string Model.Font_woff);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "font/woff" = Some Model.Font_woff);
  Alcotest.check Alcotest.string "Supported_media_type encode" "font/woff2"
    (Model.to_string Model.Font_woff2);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "font/woff2" = Some Model.Font_woff2);
  Alcotest.check Alcotest.string "Supported_media_type encode" "font/ttf"
    (Model.to_string Model.Font_ttf);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "font/ttf" = Some Model.Font_ttf);
  Alcotest.check Alcotest.string "Supported_media_type encode" "font/otf"
    (Model.to_string Model.Font_otf);
  Alcotest.check Alcotest.bool "Supported_media_type decode" true
    (Model.of_string "font/otf" = Some Model.Font_otf);
  Alcotest.check Alcotest.bool "Supported_media_type rejects unknown values"
    true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.System in
  Alcotest.check Alcotest.string "System encode" "macos"
    (Model.to_string Model.Macos);
  Alcotest.check Alcotest.bool "System decode" true
    (Model.of_string "macos" = Some Model.Macos);
  Alcotest.check Alcotest.string "System encode" "windows"
    (Model.to_string Model.Windows);
  Alcotest.check Alcotest.bool "System decode" true
    (Model.of_string "windows" = Some Model.Windows);
  Alcotest.check Alcotest.string "System encode" "other"
    (Model.to_string Model.Other);
  Alcotest.check Alcotest.bool "System decode" true
    (Model.of_string "other" = Some Model.Other);
  Alcotest.check Alcotest.bool "System rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Tool_call_outcome in
  Alcotest.check Alcotest.string "Tool_call_outcome encode" "returned"
    (Model.to_string Model.Returned);
  Alcotest.check Alcotest.bool "Tool_call_outcome decode" true
    (Model.of_string "returned" = Some Model.Returned);
  Alcotest.check Alcotest.string "Tool_call_outcome encode" "failed"
    (Model.to_string Model.Failed);
  Alcotest.check Alcotest.bool "Tool_call_outcome decode" true
    (Model.of_string "failed" = Some Model.Failed);
  Alcotest.check Alcotest.string "Tool_call_outcome encode" "declined"
    (Model.to_string Model.Declined);
  Alcotest.check Alcotest.bool "Tool_call_outcome decode" true
    (Model.of_string "declined" = Some Model.Declined);
  Alcotest.check Alcotest.bool "Tool_call_outcome rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Anchor_method in
  Alcotest.check Alcotest.string "Anchor_method encode" "unique-match"
    (Model.to_string Model.Unique_match);
  Alcotest.check Alcotest.bool "Anchor_method decode" true
    (Model.of_string "unique-match" = Some Model.Unique_match);
  Alcotest.check Alcotest.string "Anchor_method encode" "context-recovered"
    (Model.to_string Model.Context_recovered);
  Alcotest.check Alcotest.bool "Anchor_method decode" true
    (Model.of_string "context-recovered" = Some Model.Context_recovered);
  Alcotest.check Alcotest.string "Anchor_method encode" "first-of-many"
    (Model.to_string Model.First_of_many);
  Alcotest.check Alcotest.bool "Anchor_method decode" true
    (Model.of_string "first-of-many" = Some Model.First_of_many);
  Alcotest.check Alcotest.string "Anchor_method encode" "fuzzy-match"
    (Model.to_string Model.Fuzzy_match);
  Alcotest.check Alcotest.bool "Anchor_method decode" true
    (Model.of_string "fuzzy-match" = Some Model.Fuzzy_match);
  Alcotest.check Alcotest.bool "Anchor_method rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Cache_status in
  Alcotest.check Alcotest.string "Cache_status encode" "pending"
    (Model.to_string Model.Pending);
  Alcotest.check Alcotest.bool "Cache_status decode" true
    (Model.of_string "pending" = Some Model.Pending);
  Alcotest.check Alcotest.string "Cache_status encode" "ready"
    (Model.to_string Model.Ready);
  Alcotest.check Alcotest.bool "Cache_status decode" true
    (Model.of_string "ready" = Some Model.Ready);
  Alcotest.check Alcotest.string "Cache_status encode" "failed"
    (Model.to_string Model.Failed);
  Alcotest.check Alcotest.bool "Cache_status decode" true
    (Model.of_string "failed" = Some Model.Failed);
  Alcotest.check Alcotest.bool "Cache_status rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Channel_name in
  Alcotest.check Alcotest.string "Channel_name encode" "yield:created"
    (Model.to_string Model.Yield_created);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:created" = Some Model.Yield_created);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:cloned"
    (Model.to_string Model.Yield_cloned);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:cloned" = Some Model.Yield_cloned);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:updated"
    (Model.to_string Model.Yield_updated);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:updated" = Some Model.Yield_updated);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:moved"
    (Model.to_string Model.Yield_moved);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:moved" = Some Model.Yield_moved);
  Alcotest.check Alcotest.string "Channel_name encode"
    "yield:representation-added"
    (Model.to_string Model.Yield_representation_added);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:representation-added"
    = Some Model.Yield_representation_added);
  Alcotest.check Alcotest.string "Channel_name encode"
    "yield:representation-removed"
    (Model.to_string Model.Yield_representation_removed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:representation-removed"
    = Some Model.Yield_representation_removed);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:turn-added"
    (Model.to_string Model.Yield_turn_added);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:turn-added" = Some Model.Yield_turn_added);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:create"
    (Model.to_string Model.Yield_create);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:create" = Some Model.Yield_create);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:clone-persist"
    (Model.to_string Model.Yield_clone_persist);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:clone-persist" = Some Model.Yield_clone_persist);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:update"
    (Model.to_string Model.Yield_update);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:update" = Some Model.Yield_update);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:clone"
    (Model.to_string Model.Yield_clone);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:clone" = Some Model.Yield_clone);
  Alcotest.check Alcotest.string "Channel_name encode"
    "yield:clone-token-requested"
    (Model.to_string Model.Yield_clone_token_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:clone-token-requested"
    = Some Model.Yield_clone_token_requested);
  Alcotest.check Alcotest.string "Channel_name encode"
    "yield:clone-resource-requested"
    (Model.to_string Model.Yield_clone_resource_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:clone-resource-requested"
    = Some Model.Yield_clone_resource_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:clone-create"
    (Model.to_string Model.Yield_clone_create);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:clone-create" = Some Model.Yield_clone_create);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:create-ok"
    (Model.to_string Model.Yield_create_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:create-ok" = Some Model.Yield_create_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:create-failed"
    (Model.to_string Model.Yield_create_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:create-failed" = Some Model.Yield_create_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:clone-persist-ok"
    (Model.to_string Model.Yield_clone_persist_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:clone-persist-ok"
    = Some Model.Yield_clone_persist_ok);
  Alcotest.check Alcotest.string "Channel_name encode"
    "yield:clone-persist-failed"
    (Model.to_string Model.Yield_clone_persist_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:clone-persist-failed"
    = Some Model.Yield_clone_persist_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:update-ok"
    (Model.to_string Model.Yield_update_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:update-ok" = Some Model.Yield_update_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:update-failed"
    (Model.to_string Model.Yield_update_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:update-failed" = Some Model.Yield_update_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "yield:clone-token-generated"
    (Model.to_string Model.Yield_clone_token_generated);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:clone-token-generated"
    = Some Model.Yield_clone_token_generated);
  Alcotest.check Alcotest.string "Channel_name encode"
    "yield:clone-token-failed"
    (Model.to_string Model.Yield_clone_token_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:clone-token-failed"
    = Some Model.Yield_clone_token_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "yield:clone-resource-result"
    (Model.to_string Model.Yield_clone_resource_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:clone-resource-result"
    = Some Model.Yield_clone_resource_result);
  Alcotest.check Alcotest.string "Channel_name encode"
    "yield:clone-resource-failed"
    (Model.to_string Model.Yield_clone_resource_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:clone-resource-failed"
    = Some Model.Yield_clone_resource_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:clone-created"
    (Model.to_string Model.Yield_clone_created);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:clone-created" = Some Model.Yield_clone_created);
  Alcotest.check Alcotest.string "Channel_name encode"
    "yield:clone-create-failed"
    (Model.to_string Model.Yield_clone_create_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:clone-create-failed"
    = Some Model.Yield_clone_create_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:add-turn"
    (Model.to_string Model.Yield_add_turn);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:add-turn" = Some Model.Yield_add_turn);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:add-turn-ok"
    (Model.to_string Model.Yield_add_turn_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:add-turn-ok" = Some Model.Yield_add_turn_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "yield:add-turn-failed"
    (Model.to_string Model.Yield_add_turn_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "yield:add-turn-failed" = Some Model.Yield_add_turn_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:added"
    (Model.to_string Model.Mark_added);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:added" = Some Model.Mark_added);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:removed"
    (Model.to_string Model.Mark_removed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:removed" = Some Model.Mark_removed);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:body-updated"
    (Model.to_string Model.Mark_body_updated);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:body-updated" = Some Model.Mark_body_updated);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:entity-tag-added"
    (Model.to_string Model.Mark_entity_tag_added);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:entity-tag-added" = Some Model.Mark_entity_tag_added);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:entity-tag-removed"
    (Model.to_string Model.Mark_entity_tag_removed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:entity-tag-removed"
    = Some Model.Mark_entity_tag_removed);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:archived"
    (Model.to_string Model.Mark_archived);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:archived" = Some Model.Mark_archived);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:unarchived"
    (Model.to_string Model.Mark_unarchived);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:unarchived" = Some Model.Mark_unarchived);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:conversation-named"
    (Model.to_string Model.Mark_conversation_named);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:conversation-named"
    = Some Model.Mark_conversation_named);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:create-request"
    (Model.to_string Model.Mark_create_request);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:create-request" = Some Model.Mark_create_request);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:delete"
    (Model.to_string Model.Mark_delete);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:delete" = Some Model.Mark_delete);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:update-body"
    (Model.to_string Model.Mark_update_body);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:update-body" = Some Model.Mark_update_body);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:archive"
    (Model.to_string Model.Mark_archive);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:archive" = Some Model.Mark_archive);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:unarchive"
    (Model.to_string Model.Mark_unarchive);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:unarchive" = Some Model.Mark_unarchive);
  Alcotest.check Alcotest.string "Channel_name encode"
    "mark:update-entity-types"
    (Model.to_string Model.Mark_update_entity_types);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:update-entity-types"
    = Some Model.Mark_update_entity_types);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:create-ok"
    (Model.to_string Model.Mark_create_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:create-ok" = Some Model.Mark_create_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:create-failed"
    (Model.to_string Model.Mark_create_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:create-failed" = Some Model.Mark_create_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:commit"
    (Model.to_string Model.Mark_commit);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:commit" = Some Model.Mark_commit);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:commit-ok"
    (Model.to_string Model.Mark_commit_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:commit-ok" = Some Model.Mark_commit_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:commit-failed"
    (Model.to_string Model.Mark_commit_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:commit-failed" = Some Model.Mark_commit_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:delete-ok"
    (Model.to_string Model.Mark_delete_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:delete-ok" = Some Model.Mark_delete_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:delete-failed"
    (Model.to_string Model.Mark_delete_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:delete-failed" = Some Model.Mark_delete_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:archive-ok"
    (Model.to_string Model.Mark_archive_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:archive-ok" = Some Model.Mark_archive_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:archive-failed"
    (Model.to_string Model.Mark_archive_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:archive-failed" = Some Model.Mark_archive_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:unarchive-ok"
    (Model.to_string Model.Mark_unarchive_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:unarchive-ok" = Some Model.Mark_unarchive_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:unarchive-failed"
    (Model.to_string Model.Mark_unarchive_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:unarchive-failed" = Some Model.Mark_unarchive_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "mark:update-entity-types-ok"
    (Model.to_string Model.Mark_update_entity_types_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:update-entity-types-ok"
    = Some Model.Mark_update_entity_types_ok);
  Alcotest.check Alcotest.string "Channel_name encode"
    "mark:update-entity-types-failed"
    (Model.to_string Model.Mark_update_entity_types_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:update-entity-types-failed"
    = Some Model.Mark_update_entity_types_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:name-conversation"
    (Model.to_string Model.Mark_name_conversation);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:name-conversation"
    = Some Model.Mark_name_conversation);
  Alcotest.check Alcotest.string "Channel_name encode"
    "mark:name-conversation-ok"
    (Model.to_string Model.Mark_name_conversation_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:name-conversation-ok"
    = Some Model.Mark_name_conversation_ok);
  Alcotest.check Alcotest.string "Channel_name encode"
    "mark:name-conversation-failed"
    (Model.to_string Model.Mark_name_conversation_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:name-conversation-failed"
    = Some Model.Mark_name_conversation_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:body-update-failed"
    (Model.to_string Model.Mark_body_update_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:body-update-failed"
    = Some Model.Mark_body_update_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:requested"
    (Model.to_string Model.Mark_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:requested" = Some Model.Mark_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:submit"
    (Model.to_string Model.Mark_submit);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:submit" = Some Model.Mark_submit);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:create-error"
    (Model.to_string Model.Mark_create_error);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:create-error" = Some Model.Mark_create_error);
  Alcotest.check Alcotest.string "Channel_name encode" "mark:delete-error"
    (Model.to_string Model.Mark_delete_error);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "mark:delete-error" = Some Model.Mark_delete_error);
  Alcotest.check Alcotest.string "Channel_name encode" "bind:body-error"
    (Model.to_string Model.Bind_body_error);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "bind:body-error" = Some Model.Bind_body_error);
  Alcotest.check Alcotest.string "Channel_name encode" "frame:entity-type-added"
    (Model.to_string Model.Frame_entity_type_added);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "frame:entity-type-added"
    = Some Model.Frame_entity_type_added);
  Alcotest.check Alcotest.string "Channel_name encode" "frame:tag-schema-added"
    (Model.to_string Model.Frame_tag_schema_added);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "frame:tag-schema-added"
    = Some Model.Frame_tag_schema_added);
  Alcotest.check Alcotest.string "Channel_name encode" "frame:add-entity-type"
    (Model.to_string Model.Frame_add_entity_type);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "frame:add-entity-type" = Some Model.Frame_add_entity_type);
  Alcotest.check Alcotest.string "Channel_name encode" "frame:add-tag-schema"
    (Model.to_string Model.Frame_add_tag_schema);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "frame:add-tag-schema" = Some Model.Frame_add_tag_schema);
  Alcotest.check Alcotest.string "Channel_name encode"
    "frame:entity-type-add-ok"
    (Model.to_string Model.Frame_entity_type_add_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "frame:entity-type-add-ok"
    = Some Model.Frame_entity_type_add_ok);
  Alcotest.check Alcotest.string "Channel_name encode"
    "frame:entity-type-add-failed"
    (Model.to_string Model.Frame_entity_type_add_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "frame:entity-type-add-failed"
    = Some Model.Frame_entity_type_add_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "frame:tag-schema-add-ok"
    (Model.to_string Model.Frame_tag_schema_add_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "frame:tag-schema-add-ok"
    = Some Model.Frame_tag_schema_add_ok);
  Alcotest.check Alcotest.string "Channel_name encode"
    "frame:tag-schema-add-failed"
    (Model.to_string Model.Frame_tag_schema_add_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "frame:tag-schema-add-failed"
    = Some Model.Frame_tag_schema_add_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "principal:profiled"
    (Model.to_string Model.Principal_profiled);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "principal:profiled" = Some Model.Principal_profiled);
  Alcotest.check Alcotest.string "Channel_name encode" "principal:profile"
    (Model.to_string Model.Principal_profile);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "principal:profile" = Some Model.Principal_profile);
  Alcotest.check Alcotest.string "Channel_name encode" "bind:initiate"
    (Model.to_string Model.Bind_initiate);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "bind:initiate" = Some Model.Bind_initiate);
  Alcotest.check Alcotest.string "Channel_name encode" "bind:update-body"
    (Model.to_string Model.Bind_update_body);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "bind:update-body" = Some Model.Bind_update_body);
  Alcotest.check Alcotest.string "Channel_name encode" "bind:body-updated"
    (Model.to_string Model.Bind_body_updated);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "bind:body-updated" = Some Model.Bind_body_updated);
  Alcotest.check Alcotest.string "Channel_name encode" "bind:body-update-failed"
    (Model.to_string Model.Bind_body_update_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "bind:body-update-failed"
    = Some Model.Bind_body_update_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "match:search-requested"
    (Model.to_string Model.Match_search_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "match:search-requested"
    = Some Model.Match_search_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "match:search-results"
    (Model.to_string Model.Match_search_results);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "match:search-results" = Some Model.Match_search_results);
  Alcotest.check Alcotest.string "Channel_name encode" "match:search-failed"
    (Model.to_string Model.Match_search_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "match:search-failed" = Some Model.Match_search_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "match:resources-requested"
    (Model.to_string Model.Match_resources_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "match:resources-requested"
    = Some Model.Match_resources_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "match:resources-result"
    (Model.to_string Model.Match_resources_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "match:resources-result"
    = Some Model.Match_resources_result);
  Alcotest.check Alcotest.string "Channel_name encode" "match:resources-failed"
    (Model.to_string Model.Match_resources_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "match:resources-failed"
    = Some Model.Match_resources_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "match:limits-requested"
    (Model.to_string Model.Match_limits_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "match:limits-requested"
    = Some Model.Match_limits_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "match:limits-result"
    (Model.to_string Model.Match_limits_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "match:limits-result" = Some Model.Match_limits_result);
  Alcotest.check Alcotest.string "Channel_name encode" "match:limits-failed"
    (Model.to_string Model.Match_limits_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "match:limits-failed" = Some Model.Match_limits_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "gather:requested"
    (Model.to_string Model.Gather_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:requested" = Some Model.Gather_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "gather:complete"
    (Model.to_string Model.Gather_complete);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:complete" = Some Model.Gather_complete);
  Alcotest.check Alcotest.string "Channel_name encode" "gather:failed"
    (Model.to_string Model.Gather_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:failed" = Some Model.Gather_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "gather:resource-requested"
    (Model.to_string Model.Gather_resource_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:resource-requested"
    = Some Model.Gather_resource_requested);
  Alcotest.check Alcotest.string "Channel_name encode"
    "gather:resource-complete"
    (Model.to_string Model.Gather_resource_complete);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:resource-complete"
    = Some Model.Gather_resource_complete);
  Alcotest.check Alcotest.string "Channel_name encode" "gather:resource-failed"
    (Model.to_string Model.Gather_resource_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:resource-failed"
    = Some Model.Gather_resource_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "gather:summary-requested"
    (Model.to_string Model.Gather_summary_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:summary-requested"
    = Some Model.Gather_summary_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "gather:summary-result"
    (Model.to_string Model.Gather_summary_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:summary-result" = Some Model.Gather_summary_result);
  Alcotest.check Alcotest.string "Channel_name encode" "gather:summary-failed"
    (Model.to_string Model.Gather_summary_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:summary-failed" = Some Model.Gather_summary_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "gather:referenced-by-requested"
    (Model.to_string Model.Gather_referenced_by_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:referenced-by-requested"
    = Some Model.Gather_referenced_by_requested);
  Alcotest.check Alcotest.string "Channel_name encode"
    "gather:referenced-by-result"
    (Model.to_string Model.Gather_referenced_by_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:referenced-by-result"
    = Some Model.Gather_referenced_by_result);
  Alcotest.check Alcotest.string "Channel_name encode"
    "gather:referenced-by-failed"
    (Model.to_string Model.Gather_referenced_by_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:referenced-by-failed"
    = Some Model.Gather_referenced_by_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "gather:limits-requested"
    (Model.to_string Model.Gather_limits_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:limits-requested"
    = Some Model.Gather_limits_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "gather:limits-result"
    (Model.to_string Model.Gather_limits_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:limits-result" = Some Model.Gather_limits_result);
  Alcotest.check Alcotest.string "Channel_name encode" "gather:limits-failed"
    (Model.to_string Model.Gather_limits_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "gather:limits-failed" = Some Model.Gather_limits_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:resource-requested"
    (Model.to_string Model.Browse_resource_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:resource-requested"
    = Some Model.Browse_resource_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:resource-result"
    (Model.to_string Model.Browse_resource_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:resource-result"
    = Some Model.Browse_resource_result);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:resource-failed"
    (Model.to_string Model.Browse_resource_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:resource-failed"
    = Some Model.Browse_resource_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:resources-requested"
    (Model.to_string Model.Browse_resources_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:resources-requested"
    = Some Model.Browse_resources_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:resources-result"
    (Model.to_string Model.Browse_resources_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:resources-result"
    = Some Model.Browse_resources_result);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:resources-failed"
    (Model.to_string Model.Browse_resources_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:resources-failed"
    = Some Model.Browse_resources_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:annotation-requested"
    (Model.to_string Model.Browse_annotation_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:annotation-requested"
    = Some Model.Browse_annotation_requested);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:annotation-result"
    (Model.to_string Model.Browse_annotation_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:annotation-result"
    = Some Model.Browse_annotation_result);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:annotation-failed"
    (Model.to_string Model.Browse_annotation_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:annotation-failed"
    = Some Model.Browse_annotation_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:events-requested"
    (Model.to_string Model.Browse_events_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:events-requested"
    = Some Model.Browse_events_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:events-result"
    (Model.to_string Model.Browse_events_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:events-result" = Some Model.Browse_events_result);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:events-failed"
    (Model.to_string Model.Browse_events_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:events-failed" = Some Model.Browse_events_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:annotation-history-requested"
    (Model.to_string Model.Browse_annotation_history_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:annotation-history-requested"
    = Some Model.Browse_annotation_history_requested);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:annotation-history-result"
    (Model.to_string Model.Browse_annotation_history_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:annotation-history-result"
    = Some Model.Browse_annotation_history_result);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:annotation-history-failed"
    (Model.to_string Model.Browse_annotation_history_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:annotation-history-failed"
    = Some Model.Browse_annotation_history_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:entity-types-requested"
    (Model.to_string Model.Browse_entity_types_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:entity-types-requested"
    = Some Model.Browse_entity_types_requested);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:entity-types-result"
    (Model.to_string Model.Browse_entity_types_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:entity-types-result"
    = Some Model.Browse_entity_types_result);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:entity-types-failed"
    (Model.to_string Model.Browse_entity_types_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:entity-types-failed"
    = Some Model.Browse_entity_types_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:tag-schemas-requested"
    (Model.to_string Model.Browse_tag_schemas_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:tag-schemas-requested"
    = Some Model.Browse_tag_schemas_requested);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:tag-schemas-result"
    (Model.to_string Model.Browse_tag_schemas_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:tag-schemas-result"
    = Some Model.Browse_tag_schemas_result);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:tag-schemas-failed"
    (Model.to_string Model.Browse_tag_schemas_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:tag-schemas-failed"
    = Some Model.Browse_tag_schemas_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:engines-requested"
    (Model.to_string Model.Browse_engines_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:engines-requested"
    = Some Model.Browse_engines_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:engines-result"
    (Model.to_string Model.Browse_engines_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:engines-result" = Some Model.Browse_engines_result);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:engines-failed"
    (Model.to_string Model.Browse_engines_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:engines-failed" = Some Model.Browse_engines_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:profiles-requested"
    (Model.to_string Model.Browse_profiles_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:profiles-requested"
    = Some Model.Browse_profiles_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:profiles-result"
    (Model.to_string Model.Browse_profiles_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:profiles-result"
    = Some Model.Browse_profiles_result);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:profiles-failed"
    (Model.to_string Model.Browse_profiles_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:profiles-failed"
    = Some Model.Browse_profiles_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:kb-requested"
    (Model.to_string Model.Browse_kb_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:kb-requested" = Some Model.Browse_kb_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:kb-result"
    (Model.to_string Model.Browse_kb_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:kb-result" = Some Model.Browse_kb_result);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:kb-failed"
    (Model.to_string Model.Browse_kb_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:kb-failed" = Some Model.Browse_kb_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:directory-requested"
    (Model.to_string Model.Browse_directory_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:directory-requested"
    = Some Model.Browse_directory_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:directory-result"
    (Model.to_string Model.Browse_directory_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:directory-result"
    = Some Model.Browse_directory_result);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:directory-failed"
    (Model.to_string Model.Browse_directory_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:directory-failed"
    = Some Model.Browse_directory_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:conversations-requested"
    (Model.to_string Model.Browse_conversations_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:conversations-requested"
    = Some Model.Browse_conversations_requested);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:conversations-result"
    (Model.to_string Model.Browse_conversations_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:conversations-result"
    = Some Model.Browse_conversations_result);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:conversations-failed"
    (Model.to_string Model.Browse_conversations_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:conversations-failed"
    = Some Model.Browse_conversations_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:click"
    (Model.to_string Model.Browse_click);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:click" = Some Model.Browse_click);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:resource-open"
    (Model.to_string Model.Browse_resource_open);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:resource-open" = Some Model.Browse_resource_open);
  Alcotest.check Alcotest.string "Channel_name encode" "browse:resource-viewed"
    (Model.to_string Model.Browse_resource_viewed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:resource-viewed"
    = Some Model.Browse_resource_viewed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "browse:entity-type-clicked"
    (Model.to_string Model.Browse_entity_type_clicked);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "browse:entity-type-clicked"
    = Some Model.Browse_entity_type_clicked);
  Alcotest.check Alcotest.string "Channel_name encode" "panel:toggle"
    (Model.to_string Model.Panel_toggle);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "panel:toggle" = Some Model.Panel_toggle);
  Alcotest.check Alcotest.string "Channel_name encode" "panel:open"
    (Model.to_string Model.Panel_open);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "panel:open" = Some Model.Panel_open);
  Alcotest.check Alcotest.string "Channel_name encode" "panel:close"
    (Model.to_string Model.Panel_close);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "panel:close" = Some Model.Panel_close);
  Alcotest.check Alcotest.string "Channel_name encode" "shell:sidebar-toggle"
    (Model.to_string Model.Shell_sidebar_toggle);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "shell:sidebar-toggle" = Some Model.Shell_sidebar_toggle);
  Alcotest.check Alcotest.string "Channel_name encode" "tabs:close"
    (Model.to_string Model.Tabs_close);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "tabs:close" = Some Model.Tabs_close);
  Alcotest.check Alcotest.string "Channel_name encode" "tabs:reorder"
    (Model.to_string Model.Tabs_reorder);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "tabs:reorder" = Some Model.Tabs_reorder);
  Alcotest.check Alcotest.string "Channel_name encode" "nav:link-clicked"
    (Model.to_string Model.Nav_link_clicked);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "nav:link-clicked" = Some Model.Nav_link_clicked);
  Alcotest.check Alcotest.string "Channel_name encode" "nav:push"
    (Model.to_string Model.Nav_push);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "nav:push" = Some Model.Nav_push);
  Alcotest.check Alcotest.string "Channel_name encode" "nav:external"
    (Model.to_string Model.Nav_external);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "nav:external" = Some Model.Nav_external);
  Alcotest.check Alcotest.string "Channel_name encode" "beckon:hover"
    (Model.to_string Model.Beckon_hover);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "beckon:hover" = Some Model.Beckon_hover);
  Alcotest.check Alcotest.string "Channel_name encode" "beckon:focus"
    (Model.to_string Model.Beckon_focus);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "beckon:focus" = Some Model.Beckon_focus);
  Alcotest.check Alcotest.string "Channel_name encode" "beckon:sparkle"
    (Model.to_string Model.Beckon_sparkle);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "beckon:sparkle" = Some Model.Beckon_sparkle);
  Alcotest.check Alcotest.string "Channel_name encode" "job:assigned"
    (Model.to_string Model.Job_assigned);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:assigned" = Some Model.Job_assigned);
  Alcotest.check Alcotest.string "Channel_name encode" "job:cancel-accepted"
    (Model.to_string Model.Job_cancel_accepted);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:cancel-accepted" = Some Model.Job_cancel_accepted);
  Alcotest.check Alcotest.string "Channel_name encode" "job:released"
    (Model.to_string Model.Job_released);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:released" = Some Model.Job_released);
  Alcotest.check Alcotest.string "Channel_name encode" "job:completed"
    (Model.to_string Model.Job_completed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:completed" = Some Model.Job_completed);
  Alcotest.check Alcotest.string "Channel_name encode" "job:failed"
    (Model.to_string Model.Job_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:failed" = Some Model.Job_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "job:cancelled"
    (Model.to_string Model.Job_cancelled);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:cancelled" = Some Model.Job_cancelled);
  Alcotest.check Alcotest.string "Channel_name encode" "job:append"
    (Model.to_string Model.Job_append);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:append" = Some Model.Job_append);
  Alcotest.check Alcotest.string "Channel_name encode" "job:append-ok"
    (Model.to_string Model.Job_append_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:append-ok" = Some Model.Job_append_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "job:append-failed"
    (Model.to_string Model.Job_append_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:append-failed" = Some Model.Job_append_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "job:report-progress"
    (Model.to_string Model.Job_report_progress);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:report-progress" = Some Model.Job_report_progress);
  Alcotest.check Alcotest.string "Channel_name encode" "job:checkpoint"
    (Model.to_string Model.Job_checkpoint);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:checkpoint" = Some Model.Job_checkpoint);
  Alcotest.check Alcotest.string "Channel_name encode" "job:announce"
    (Model.to_string Model.Job_announce);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:announce" = Some Model.Job_announce);
  Alcotest.check Alcotest.string "Channel_name encode" "job:status-requested"
    (Model.to_string Model.Job_status_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:status-requested" = Some Model.Job_status_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "job:list-requested"
    (Model.to_string Model.Job_list_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:list-requested" = Some Model.Job_list_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "job:create"
    (Model.to_string Model.Job_create);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:create" = Some Model.Job_create);
  Alcotest.check Alcotest.string "Channel_name encode" "job:ask"
    (Model.to_string Model.Job_ask);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:ask" = Some Model.Job_ask);
  Alcotest.check Alcotest.string "Channel_name encode" "job:take"
    (Model.to_string Model.Job_take);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:take" = Some Model.Job_take);
  Alcotest.check Alcotest.string "Channel_name encode" "job:claim"
    (Model.to_string Model.Job_claim);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:claim" = Some Model.Job_claim);
  Alcotest.check Alcotest.string "Channel_name encode" "job:settle"
    (Model.to_string Model.Job_settle);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:settle" = Some Model.Job_settle);
  Alcotest.check Alcotest.string "Channel_name encode" "job:cancel-requested"
    (Model.to_string Model.Job_cancel_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:cancel-requested" = Some Model.Job_cancel_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "job:register-workers"
    (Model.to_string Model.Job_register_workers);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:register-workers" = Some Model.Job_register_workers);
  Alcotest.check Alcotest.string "Channel_name encode" "job:workers-requested"
    (Model.to_string Model.Job_workers_requested);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:workers-requested" = Some Model.Job_workers_requested);
  Alcotest.check Alcotest.string "Channel_name encode" "job:status-result"
    (Model.to_string Model.Job_status_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:status-result" = Some Model.Job_status_result);
  Alcotest.check Alcotest.string "Channel_name encode" "job:status-failed"
    (Model.to_string Model.Job_status_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:status-failed" = Some Model.Job_status_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "job:list-result"
    (Model.to_string Model.Job_list_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:list-result" = Some Model.Job_list_result);
  Alcotest.check Alcotest.string "Channel_name encode" "job:list-failed"
    (Model.to_string Model.Job_list_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:list-failed" = Some Model.Job_list_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "job:created"
    (Model.to_string Model.Job_created);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:created" = Some Model.Job_created);
  Alcotest.check Alcotest.string "Channel_name encode" "job:create-failed"
    (Model.to_string Model.Job_create_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:create-failed" = Some Model.Job_create_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "job:ask-ok"
    (Model.to_string Model.Job_ask_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:ask-ok" = Some Model.Job_ask_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "job:ask-failed"
    (Model.to_string Model.Job_ask_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:ask-failed" = Some Model.Job_ask_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "job:take-ok"
    (Model.to_string Model.Job_take_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:take-ok" = Some Model.Job_take_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "job:take-failed"
    (Model.to_string Model.Job_take_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:take-failed" = Some Model.Job_take_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "job:claimed"
    (Model.to_string Model.Job_claimed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:claimed" = Some Model.Job_claimed);
  Alcotest.check Alcotest.string "Channel_name encode" "job:claim-failed"
    (Model.to_string Model.Job_claim_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:claim-failed" = Some Model.Job_claim_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "job:settle-ok"
    (Model.to_string Model.Job_settle_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:settle-ok" = Some Model.Job_settle_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "job:settle-failed"
    (Model.to_string Model.Job_settle_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:settle-failed" = Some Model.Job_settle_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "job:cancel-ok"
    (Model.to_string Model.Job_cancel_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:cancel-ok" = Some Model.Job_cancel_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "job:cancel-failed"
    (Model.to_string Model.Job_cancel_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:cancel-failed" = Some Model.Job_cancel_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "job:register-workers-ok"
    (Model.to_string Model.Job_register_workers_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:register-workers-ok"
    = Some Model.Job_register_workers_ok);
  Alcotest.check Alcotest.string "Channel_name encode"
    "job:register-workers-failed"
    (Model.to_string Model.Job_register_workers_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:register-workers-failed"
    = Some Model.Job_register_workers_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "job:workers-result"
    (Model.to_string Model.Job_workers_result);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:workers-result" = Some Model.Job_workers_result);
  Alcotest.check Alcotest.string "Channel_name encode" "job:workers-failed"
    (Model.to_string Model.Job_workers_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "job:workers-failed" = Some Model.Job_workers_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "conversation:run-started"
    (Model.to_string Model.Conversation_run_started);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:run-started"
    = Some Model.Conversation_run_started);
  Alcotest.check Alcotest.string "Channel_name encode"
    "conversation:tools-called"
    (Model.to_string Model.Conversation_tools_called);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:tools-called"
    = Some Model.Conversation_tools_called);
  Alcotest.check Alcotest.string "Channel_name encode"
    "conversation:tool-returned"
    (Model.to_string Model.Conversation_tool_returned);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:tool-returned"
    = Some Model.Conversation_tool_returned);
  Alcotest.check Alcotest.string "Channel_name encode" "conversation:run-ended"
    (Model.to_string Model.Conversation_run_ended);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:run-ended"
    = Some Model.Conversation_run_ended);
  Alcotest.check Alcotest.string "Channel_name encode" "conversation:start-run"
    (Model.to_string Model.Conversation_start_run);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:start-run"
    = Some Model.Conversation_start_run);
  Alcotest.check Alcotest.string "Channel_name encode"
    "conversation:start-run-ok"
    (Model.to_string Model.Conversation_start_run_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:start-run-ok"
    = Some Model.Conversation_start_run_ok);
  Alcotest.check Alcotest.string "Channel_name encode"
    "conversation:start-run-failed"
    (Model.to_string Model.Conversation_start_run_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:start-run-failed"
    = Some Model.Conversation_start_run_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "conversation:call-tools"
    (Model.to_string Model.Conversation_call_tools);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:call-tools"
    = Some Model.Conversation_call_tools);
  Alcotest.check Alcotest.string "Channel_name encode"
    "conversation:call-tools-ok"
    (Model.to_string Model.Conversation_call_tools_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:call-tools-ok"
    = Some Model.Conversation_call_tools_ok);
  Alcotest.check Alcotest.string "Channel_name encode"
    "conversation:call-tools-failed"
    (Model.to_string Model.Conversation_call_tools_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:call-tools-failed"
    = Some Model.Conversation_call_tools_failed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "conversation:return-tool"
    (Model.to_string Model.Conversation_return_tool);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:return-tool"
    = Some Model.Conversation_return_tool);
  Alcotest.check Alcotest.string "Channel_name encode"
    "conversation:return-tool-ok"
    (Model.to_string Model.Conversation_return_tool_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:return-tool-ok"
    = Some Model.Conversation_return_tool_ok);
  Alcotest.check Alcotest.string "Channel_name encode"
    "conversation:return-tool-failed"
    (Model.to_string Model.Conversation_return_tool_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:return-tool-failed"
    = Some Model.Conversation_return_tool_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "conversation:end-run"
    (Model.to_string Model.Conversation_end_run);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:end-run" = Some Model.Conversation_end_run);
  Alcotest.check Alcotest.string "Channel_name encode" "conversation:end-run-ok"
    (Model.to_string Model.Conversation_end_run_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:end-run-ok"
    = Some Model.Conversation_end_run_ok);
  Alcotest.check Alcotest.string "Channel_name encode"
    "conversation:end-run-failed"
    (Model.to_string Model.Conversation_end_run_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "conversation:end-run-failed"
    = Some Model.Conversation_end_run_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "weave:applied"
    (Model.to_string Model.Weave_applied);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "weave:applied" = Some Model.Weave_applied);
  Alcotest.check Alcotest.string "Channel_name encode" "smelt:settled"
    (Model.to_string Model.Smelt_settled);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "smelt:settled" = Some Model.Smelt_settled);
  Alcotest.check Alcotest.string "Channel_name encode" "weave:rebuild"
    (Model.to_string Model.Weave_rebuild);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "weave:rebuild" = Some Model.Weave_rebuild);
  Alcotest.check Alcotest.string "Channel_name encode" "weave:rebuild-ok"
    (Model.to_string Model.Weave_rebuild_ok);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "weave:rebuild-ok" = Some Model.Weave_rebuild_ok);
  Alcotest.check Alcotest.string "Channel_name encode" "weave:rebuild-failed"
    (Model.to_string Model.Weave_rebuild_failed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "weave:rebuild-failed" = Some Model.Weave_rebuild_failed);
  Alcotest.check Alcotest.string "Channel_name encode" "settings:theme-changed"
    (Model.to_string Model.Settings_theme_changed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "settings:theme-changed"
    = Some Model.Settings_theme_changed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "settings:line-numbers-toggled"
    (Model.to_string Model.Settings_line_numbers_toggled);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "settings:line-numbers-toggled"
    = Some Model.Settings_line_numbers_toggled);
  Alcotest.check Alcotest.string "Channel_name encode" "settings:locale-changed"
    (Model.to_string Model.Settings_locale_changed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "settings:locale-changed"
    = Some Model.Settings_locale_changed);
  Alcotest.check Alcotest.string "Channel_name encode"
    "settings:hover-delay-changed"
    (Model.to_string Model.Settings_hover_delay_changed);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "settings:hover-delay-changed"
    = Some Model.Settings_hover_delay_changed);
  Alcotest.check Alcotest.string "Channel_name encode" "bus:resume-gap"
    (Model.to_string Model.Bus_resume_gap);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "bus:resume-gap" = Some Model.Bus_resume_gap);
  Alcotest.check Alcotest.string "Channel_name encode" "session:joined"
    (Model.to_string Model.Session_joined);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "session:joined" = Some Model.Session_joined);
  Alcotest.check Alcotest.string "Channel_name encode" "session:left"
    (Model.to_string Model.Session_left);
  Alcotest.check Alcotest.bool "Channel_name decode" true
    (Model.of_string "session:left" = Some Model.Session_left);
  Alcotest.check Alcotest.bool "Channel_name rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Connection_state in
  Alcotest.check Alcotest.string "Connection_state encode" "initial"
    (Model.to_string Model.Initial);
  Alcotest.check Alcotest.bool "Connection_state decode" true
    (Model.of_string "initial" = Some Model.Initial);
  Alcotest.check Alcotest.string "Connection_state encode" "connecting"
    (Model.to_string Model.Connecting);
  Alcotest.check Alcotest.bool "Connection_state decode" true
    (Model.of_string "connecting" = Some Model.Connecting);
  Alcotest.check Alcotest.string "Connection_state encode" "open"
    (Model.to_string Model.Open);
  Alcotest.check Alcotest.bool "Connection_state decode" true
    (Model.of_string "open" = Some Model.Open);
  Alcotest.check Alcotest.string "Connection_state encode" "reconnecting"
    (Model.to_string Model.Reconnecting);
  Alcotest.check Alcotest.bool "Connection_state decode" true
    (Model.of_string "reconnecting" = Some Model.Reconnecting);
  Alcotest.check Alcotest.string "Connection_state encode" "degraded"
    (Model.to_string Model.Degraded);
  Alcotest.check Alcotest.bool "Connection_state decode" true
    (Model.of_string "degraded" = Some Model.Degraded);
  Alcotest.check Alcotest.string "Connection_state encode" "unauthenticated"
    (Model.to_string Model.Unauthenticated);
  Alcotest.check Alcotest.bool "Connection_state decode" true
    (Model.of_string "unauthenticated" = Some Model.Unauthenticated);
  Alcotest.check Alcotest.string "Connection_state encode" "closed"
    (Model.to_string Model.Closed);
  Alcotest.check Alcotest.bool "Connection_state decode" true
    (Model.of_string "closed" = Some Model.Closed);
  Alcotest.check Alcotest.bool "Connection_state rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Frame_refusal_reason in
  Alcotest.check Alcotest.string "Frame_refusal_reason encode" "lacks"
    (Model.to_string Model.Lacks);
  Alcotest.check Alcotest.bool "Frame_refusal_reason decode" true
    (Model.of_string "lacks" = Some Model.Lacks);
  Alcotest.check Alcotest.string "Frame_refusal_reason encode" "malformed"
    (Model.to_string Model.Malformed);
  Alcotest.check Alcotest.bool "Frame_refusal_reason decode" true
    (Model.of_string "malformed" = Some Model.Malformed);
  Alcotest.check Alcotest.bool "Frame_refusal_reason rejects unknown values"
    true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Match_quality in
  Alcotest.check Alcotest.string "Match_quality encode" "normalized"
    (Model.to_string Model.Normalized);
  Alcotest.check Alcotest.bool "Match_quality decode" true
    (Model.of_string "normalized" = Some Model.Normalized);
  Alcotest.check Alcotest.string "Match_quality encode" "case-insensitive"
    (Model.to_string Model.Case_insensitive);
  Alcotest.check Alcotest.bool "Match_quality decode" true
    (Model.of_string "case-insensitive" = Some Model.Case_insensitive);
  Alcotest.check Alcotest.string "Match_quality encode" "fuzzy"
    (Model.to_string Model.Fuzzy);
  Alcotest.check Alcotest.bool "Match_quality decode" true
    (Model.of_string "fuzzy" = Some Model.Fuzzy);
  Alcotest.check Alcotest.bool "Match_quality rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Operation_name in
  Alcotest.check Alcotest.string "Operation_name encode" "bind:update-body"
    (Model.to_string Model.Bind_update_body);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "bind:update-body" = Some Model.Bind_update_body);
  Alcotest.check Alcotest.string "Operation_name encode"
    "browse:resource-requested"
    (Model.to_string Model.Browse_resource_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "browse:resource-requested"
    = Some Model.Browse_resource_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "browse:resources-requested"
    (Model.to_string Model.Browse_resources_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "browse:resources-requested"
    = Some Model.Browse_resources_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "browse:annotation-requested"
    (Model.to_string Model.Browse_annotation_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "browse:annotation-requested"
    = Some Model.Browse_annotation_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "browse:annotation-history-requested"
    (Model.to_string Model.Browse_annotation_history_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "browse:annotation-history-requested"
    = Some Model.Browse_annotation_history_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "browse:events-requested"
    (Model.to_string Model.Browse_events_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "browse:events-requested"
    = Some Model.Browse_events_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "browse:entity-types-requested"
    (Model.to_string Model.Browse_entity_types_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "browse:entity-types-requested"
    = Some Model.Browse_entity_types_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "browse:tag-schemas-requested"
    (Model.to_string Model.Browse_tag_schemas_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "browse:tag-schemas-requested"
    = Some Model.Browse_tag_schemas_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "browse:engines-requested"
    (Model.to_string Model.Browse_engines_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "browse:engines-requested"
    = Some Model.Browse_engines_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "browse:profiles-requested"
    (Model.to_string Model.Browse_profiles_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "browse:profiles-requested"
    = Some Model.Browse_profiles_requested);
  Alcotest.check Alcotest.string "Operation_name encode" "browse:kb-requested"
    (Model.to_string Model.Browse_kb_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "browse:kb-requested" = Some Model.Browse_kb_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "browse:directory-requested"
    (Model.to_string Model.Browse_directory_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "browse:directory-requested"
    = Some Model.Browse_directory_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "browse:conversations-requested"
    (Model.to_string Model.Browse_conversations_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "browse:conversations-requested"
    = Some Model.Browse_conversations_requested);
  Alcotest.check Alcotest.string "Operation_name encode" "frame:add-entity-type"
    (Model.to_string Model.Frame_add_entity_type);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "frame:add-entity-type" = Some Model.Frame_add_entity_type);
  Alcotest.check Alcotest.string "Operation_name encode" "frame:add-tag-schema"
    (Model.to_string Model.Frame_add_tag_schema);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "frame:add-tag-schema" = Some Model.Frame_add_tag_schema);
  Alcotest.check Alcotest.string "Operation_name encode" "gather:requested"
    (Model.to_string Model.Gather_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "gather:requested" = Some Model.Gather_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "gather:resource-requested"
    (Model.to_string Model.Gather_resource_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "gather:resource-requested"
    = Some Model.Gather_resource_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "gather:summary-requested"
    (Model.to_string Model.Gather_summary_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "gather:summary-requested"
    = Some Model.Gather_summary_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "gather:referenced-by-requested"
    (Model.to_string Model.Gather_referenced_by_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "gather:referenced-by-requested"
    = Some Model.Gather_referenced_by_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "gather:limits-requested"
    (Model.to_string Model.Gather_limits_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "gather:limits-requested"
    = Some Model.Gather_limits_requested);
  Alcotest.check Alcotest.string "Operation_name encode" "job:create"
    (Model.to_string Model.Job_create);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "job:create" = Some Model.Job_create);
  Alcotest.check Alcotest.string "Operation_name encode" "job:ask"
    (Model.to_string Model.Job_ask);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "job:ask" = Some Model.Job_ask);
  Alcotest.check Alcotest.string "Operation_name encode" "job:status-requested"
    (Model.to_string Model.Job_status_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "job:status-requested" = Some Model.Job_status_requested);
  Alcotest.check Alcotest.string "Operation_name encode" "job:list-requested"
    (Model.to_string Model.Job_list_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "job:list-requested" = Some Model.Job_list_requested);
  Alcotest.check Alcotest.string "Operation_name encode" "job:take"
    (Model.to_string Model.Job_take);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "job:take" = Some Model.Job_take);
  Alcotest.check Alcotest.string "Operation_name encode" "job:claim"
    (Model.to_string Model.Job_claim);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "job:claim" = Some Model.Job_claim);
  Alcotest.check Alcotest.string "Operation_name encode" "job:settle"
    (Model.to_string Model.Job_settle);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "job:settle" = Some Model.Job_settle);
  Alcotest.check Alcotest.string "Operation_name encode" "job:cancel-requested"
    (Model.to_string Model.Job_cancel_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "job:cancel-requested" = Some Model.Job_cancel_requested);
  Alcotest.check Alcotest.string "Operation_name encode" "job:register-workers"
    (Model.to_string Model.Job_register_workers);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "job:register-workers" = Some Model.Job_register_workers);
  Alcotest.check Alcotest.string "Operation_name encode" "job:workers-requested"
    (Model.to_string Model.Job_workers_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "job:workers-requested" = Some Model.Job_workers_requested);
  Alcotest.check Alcotest.string "Operation_name encode" "job:append"
    (Model.to_string Model.Job_append);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "job:append" = Some Model.Job_append);
  Alcotest.check Alcotest.string "Operation_name encode"
    "conversation:start-run"
    (Model.to_string Model.Conversation_start_run);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "conversation:start-run"
    = Some Model.Conversation_start_run);
  Alcotest.check Alcotest.string "Operation_name encode"
    "conversation:call-tools"
    (Model.to_string Model.Conversation_call_tools);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "conversation:call-tools"
    = Some Model.Conversation_call_tools);
  Alcotest.check Alcotest.string "Operation_name encode"
    "conversation:return-tool"
    (Model.to_string Model.Conversation_return_tool);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "conversation:return-tool"
    = Some Model.Conversation_return_tool);
  Alcotest.check Alcotest.string "Operation_name encode" "conversation:end-run"
    (Model.to_string Model.Conversation_end_run);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "conversation:end-run" = Some Model.Conversation_end_run);
  Alcotest.check Alcotest.string "Operation_name encode" "mark:create-request"
    (Model.to_string Model.Mark_create_request);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "mark:create-request" = Some Model.Mark_create_request);
  Alcotest.check Alcotest.string "Operation_name encode" "mark:commit"
    (Model.to_string Model.Mark_commit);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "mark:commit" = Some Model.Mark_commit);
  Alcotest.check Alcotest.string "Operation_name encode" "mark:delete"
    (Model.to_string Model.Mark_delete);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "mark:delete" = Some Model.Mark_delete);
  Alcotest.check Alcotest.string "Operation_name encode" "mark:archive"
    (Model.to_string Model.Mark_archive);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "mark:archive" = Some Model.Mark_archive);
  Alcotest.check Alcotest.string "Operation_name encode" "mark:unarchive"
    (Model.to_string Model.Mark_unarchive);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "mark:unarchive" = Some Model.Mark_unarchive);
  Alcotest.check Alcotest.string "Operation_name encode"
    "mark:update-entity-types"
    (Model.to_string Model.Mark_update_entity_types);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "mark:update-entity-types"
    = Some Model.Mark_update_entity_types);
  Alcotest.check Alcotest.string "Operation_name encode"
    "mark:name-conversation"
    (Model.to_string Model.Mark_name_conversation);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "mark:name-conversation"
    = Some Model.Mark_name_conversation);
  Alcotest.check Alcotest.string "Operation_name encode"
    "match:search-requested"
    (Model.to_string Model.Match_search_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "match:search-requested"
    = Some Model.Match_search_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "match:resources-requested"
    (Model.to_string Model.Match_resources_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "match:resources-requested"
    = Some Model.Match_resources_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "match:limits-requested"
    (Model.to_string Model.Match_limits_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "match:limits-requested"
    = Some Model.Match_limits_requested);
  Alcotest.check Alcotest.string "Operation_name encode" "weave:rebuild"
    (Model.to_string Model.Weave_rebuild);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "weave:rebuild" = Some Model.Weave_rebuild);
  Alcotest.check Alcotest.string "Operation_name encode" "yield:create"
    (Model.to_string Model.Yield_create);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "yield:create" = Some Model.Yield_create);
  Alcotest.check Alcotest.string "Operation_name encode" "yield:clone-persist"
    (Model.to_string Model.Yield_clone_persist);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "yield:clone-persist" = Some Model.Yield_clone_persist);
  Alcotest.check Alcotest.string "Operation_name encode" "yield:update"
    (Model.to_string Model.Yield_update);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "yield:update" = Some Model.Yield_update);
  Alcotest.check Alcotest.string "Operation_name encode" "yield:clone-create"
    (Model.to_string Model.Yield_clone_create);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "yield:clone-create" = Some Model.Yield_clone_create);
  Alcotest.check Alcotest.string "Operation_name encode"
    "yield:clone-resource-requested"
    (Model.to_string Model.Yield_clone_resource_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "yield:clone-resource-requested"
    = Some Model.Yield_clone_resource_requested);
  Alcotest.check Alcotest.string "Operation_name encode"
    "yield:clone-token-requested"
    (Model.to_string Model.Yield_clone_token_requested);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "yield:clone-token-requested"
    = Some Model.Yield_clone_token_requested);
  Alcotest.check Alcotest.string "Operation_name encode" "yield:add-turn"
    (Model.to_string Model.Yield_add_turn);
  Alcotest.check Alcotest.bool "Operation_name decode" true
    (Model.of_string "yield:add-turn" = Some Model.Yield_add_turn);
  Alcotest.check Alcotest.bool "Operation_name rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Scoped_channel_name in
  Alcotest.check Alcotest.string "Scoped_channel_name encode"
    "yield:representation-added"
    (Model.to_string Model.Yield_representation_added);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "yield:representation-added"
    = Some Model.Yield_representation_added);
  Alcotest.check Alcotest.string "Scoped_channel_name encode"
    "yield:representation-removed"
    (Model.to_string Model.Yield_representation_removed);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "yield:representation-removed"
    = Some Model.Yield_representation_removed);
  Alcotest.check Alcotest.string "Scoped_channel_name encode" "mark:added"
    (Model.to_string Model.Mark_added);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "mark:added" = Some Model.Mark_added);
  Alcotest.check Alcotest.string "Scoped_channel_name encode" "mark:removed"
    (Model.to_string Model.Mark_removed);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "mark:removed" = Some Model.Mark_removed);
  Alcotest.check Alcotest.string "Scoped_channel_name encode"
    "mark:body-updated"
    (Model.to_string Model.Mark_body_updated);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "mark:body-updated" = Some Model.Mark_body_updated);
  Alcotest.check Alcotest.string "Scoped_channel_name encode"
    "mark:entity-tag-added"
    (Model.to_string Model.Mark_entity_tag_added);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "mark:entity-tag-added" = Some Model.Mark_entity_tag_added);
  Alcotest.check Alcotest.string "Scoped_channel_name encode"
    "mark:entity-tag-removed"
    (Model.to_string Model.Mark_entity_tag_removed);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "mark:entity-tag-removed"
    = Some Model.Mark_entity_tag_removed);
  Alcotest.check Alcotest.string "Scoped_channel_name encode" "mark:archived"
    (Model.to_string Model.Mark_archived);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "mark:archived" = Some Model.Mark_archived);
  Alcotest.check Alcotest.string "Scoped_channel_name encode" "mark:unarchived"
    (Model.to_string Model.Mark_unarchived);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "mark:unarchived" = Some Model.Mark_unarchived);
  Alcotest.check Alcotest.string "Scoped_channel_name encode" "job:assigned"
    (Model.to_string Model.Job_assigned);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "job:assigned" = Some Model.Job_assigned);
  Alcotest.check Alcotest.string "Scoped_channel_name encode"
    "job:cancel-accepted"
    (Model.to_string Model.Job_cancel_accepted);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "job:cancel-accepted" = Some Model.Job_cancel_accepted);
  Alcotest.check Alcotest.string "Scoped_channel_name encode" "job:released"
    (Model.to_string Model.Job_released);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "job:released" = Some Model.Job_released);
  Alcotest.check Alcotest.string "Scoped_channel_name encode" "job:completed"
    (Model.to_string Model.Job_completed);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "job:completed" = Some Model.Job_completed);
  Alcotest.check Alcotest.string "Scoped_channel_name encode" "job:failed"
    (Model.to_string Model.Job_failed);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "job:failed" = Some Model.Job_failed);
  Alcotest.check Alcotest.string "Scoped_channel_name encode" "job:cancelled"
    (Model.to_string Model.Job_cancelled);
  Alcotest.check Alcotest.bool "Scoped_channel_name decode" true
    (Model.of_string "job:cancelled" = Some Model.Job_cancelled);
  Alcotest.check Alcotest.bool "Scoped_channel_name rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Unscoped_channel_name in
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "yield:created"
    (Model.to_string Model.Yield_created);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:created" = Some Model.Yield_created);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "yield:cloned"
    (Model.to_string Model.Yield_cloned);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:cloned" = Some Model.Yield_cloned);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "yield:updated"
    (Model.to_string Model.Yield_updated);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:updated" = Some Model.Yield_updated);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "yield:moved"
    (Model.to_string Model.Yield_moved);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:moved" = Some Model.Yield_moved);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:turn-added"
    (Model.to_string Model.Yield_turn_added);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:turn-added" = Some Model.Yield_turn_added);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "yield:create"
    (Model.to_string Model.Yield_create);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:create" = Some Model.Yield_create);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:clone-persist"
    (Model.to_string Model.Yield_clone_persist);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:clone-persist" = Some Model.Yield_clone_persist);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "yield:update"
    (Model.to_string Model.Yield_update);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:update" = Some Model.Yield_update);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "yield:clone"
    (Model.to_string Model.Yield_clone);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:clone" = Some Model.Yield_clone);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:clone-token-requested"
    (Model.to_string Model.Yield_clone_token_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:clone-token-requested"
    = Some Model.Yield_clone_token_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:clone-resource-requested"
    (Model.to_string Model.Yield_clone_resource_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:clone-resource-requested"
    = Some Model.Yield_clone_resource_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:clone-create"
    (Model.to_string Model.Yield_clone_create);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:clone-create" = Some Model.Yield_clone_create);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:create-ok"
    (Model.to_string Model.Yield_create_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:create-ok" = Some Model.Yield_create_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:create-failed"
    (Model.to_string Model.Yield_create_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:create-failed" = Some Model.Yield_create_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:clone-persist-ok"
    (Model.to_string Model.Yield_clone_persist_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:clone-persist-ok"
    = Some Model.Yield_clone_persist_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:clone-persist-failed"
    (Model.to_string Model.Yield_clone_persist_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:clone-persist-failed"
    = Some Model.Yield_clone_persist_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:update-ok"
    (Model.to_string Model.Yield_update_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:update-ok" = Some Model.Yield_update_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:update-failed"
    (Model.to_string Model.Yield_update_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:update-failed" = Some Model.Yield_update_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:clone-token-generated"
    (Model.to_string Model.Yield_clone_token_generated);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:clone-token-generated"
    = Some Model.Yield_clone_token_generated);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:clone-token-failed"
    (Model.to_string Model.Yield_clone_token_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:clone-token-failed"
    = Some Model.Yield_clone_token_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:clone-resource-result"
    (Model.to_string Model.Yield_clone_resource_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:clone-resource-result"
    = Some Model.Yield_clone_resource_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:clone-resource-failed"
    (Model.to_string Model.Yield_clone_resource_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:clone-resource-failed"
    = Some Model.Yield_clone_resource_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:clone-created"
    (Model.to_string Model.Yield_clone_created);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:clone-created" = Some Model.Yield_clone_created);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:clone-create-failed"
    (Model.to_string Model.Yield_clone_create_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:clone-create-failed"
    = Some Model.Yield_clone_create_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "yield:add-turn"
    (Model.to_string Model.Yield_add_turn);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:add-turn" = Some Model.Yield_add_turn);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:add-turn-ok"
    (Model.to_string Model.Yield_add_turn_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:add-turn-ok" = Some Model.Yield_add_turn_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "yield:add-turn-failed"
    (Model.to_string Model.Yield_add_turn_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "yield:add-turn-failed" = Some Model.Yield_add_turn_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:conversation-named"
    (Model.to_string Model.Mark_conversation_named);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:conversation-named"
    = Some Model.Mark_conversation_named);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:create-request"
    (Model.to_string Model.Mark_create_request);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:create-request" = Some Model.Mark_create_request);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "mark:delete"
    (Model.to_string Model.Mark_delete);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:delete" = Some Model.Mark_delete);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:update-body"
    (Model.to_string Model.Mark_update_body);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:update-body" = Some Model.Mark_update_body);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "mark:archive"
    (Model.to_string Model.Mark_archive);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:archive" = Some Model.Mark_archive);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "mark:unarchive"
    (Model.to_string Model.Mark_unarchive);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:unarchive" = Some Model.Mark_unarchive);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:update-entity-types"
    (Model.to_string Model.Mark_update_entity_types);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:update-entity-types"
    = Some Model.Mark_update_entity_types);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "mark:create-ok"
    (Model.to_string Model.Mark_create_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:create-ok" = Some Model.Mark_create_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:create-failed"
    (Model.to_string Model.Mark_create_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:create-failed" = Some Model.Mark_create_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "mark:commit"
    (Model.to_string Model.Mark_commit);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:commit" = Some Model.Mark_commit);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "mark:commit-ok"
    (Model.to_string Model.Mark_commit_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:commit-ok" = Some Model.Mark_commit_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:commit-failed"
    (Model.to_string Model.Mark_commit_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:commit-failed" = Some Model.Mark_commit_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "mark:delete-ok"
    (Model.to_string Model.Mark_delete_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:delete-ok" = Some Model.Mark_delete_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:delete-failed"
    (Model.to_string Model.Mark_delete_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:delete-failed" = Some Model.Mark_delete_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:archive-ok"
    (Model.to_string Model.Mark_archive_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:archive-ok" = Some Model.Mark_archive_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:archive-failed"
    (Model.to_string Model.Mark_archive_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:archive-failed" = Some Model.Mark_archive_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:unarchive-ok"
    (Model.to_string Model.Mark_unarchive_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:unarchive-ok" = Some Model.Mark_unarchive_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:unarchive-failed"
    (Model.to_string Model.Mark_unarchive_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:unarchive-failed" = Some Model.Mark_unarchive_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:update-entity-types-ok"
    (Model.to_string Model.Mark_update_entity_types_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:update-entity-types-ok"
    = Some Model.Mark_update_entity_types_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:update-entity-types-failed"
    (Model.to_string Model.Mark_update_entity_types_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:update-entity-types-failed"
    = Some Model.Mark_update_entity_types_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:name-conversation"
    (Model.to_string Model.Mark_name_conversation);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:name-conversation"
    = Some Model.Mark_name_conversation);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:name-conversation-ok"
    (Model.to_string Model.Mark_name_conversation_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:name-conversation-ok"
    = Some Model.Mark_name_conversation_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:name-conversation-failed"
    (Model.to_string Model.Mark_name_conversation_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:name-conversation-failed"
    = Some Model.Mark_name_conversation_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:body-update-failed"
    (Model.to_string Model.Mark_body_update_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:body-update-failed"
    = Some Model.Mark_body_update_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "mark:requested"
    (Model.to_string Model.Mark_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:requested" = Some Model.Mark_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "mark:submit"
    (Model.to_string Model.Mark_submit);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:submit" = Some Model.Mark_submit);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:create-error"
    (Model.to_string Model.Mark_create_error);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:create-error" = Some Model.Mark_create_error);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "mark:delete-error"
    (Model.to_string Model.Mark_delete_error);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "mark:delete-error" = Some Model.Mark_delete_error);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "bind:body-error"
    (Model.to_string Model.Bind_body_error);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "bind:body-error" = Some Model.Bind_body_error);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "frame:entity-type-added"
    (Model.to_string Model.Frame_entity_type_added);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "frame:entity-type-added"
    = Some Model.Frame_entity_type_added);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "frame:tag-schema-added"
    (Model.to_string Model.Frame_tag_schema_added);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "frame:tag-schema-added"
    = Some Model.Frame_tag_schema_added);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "frame:add-entity-type"
    (Model.to_string Model.Frame_add_entity_type);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "frame:add-entity-type" = Some Model.Frame_add_entity_type);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "frame:add-tag-schema"
    (Model.to_string Model.Frame_add_tag_schema);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "frame:add-tag-schema" = Some Model.Frame_add_tag_schema);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "frame:entity-type-add-ok"
    (Model.to_string Model.Frame_entity_type_add_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "frame:entity-type-add-ok"
    = Some Model.Frame_entity_type_add_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "frame:entity-type-add-failed"
    (Model.to_string Model.Frame_entity_type_add_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "frame:entity-type-add-failed"
    = Some Model.Frame_entity_type_add_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "frame:tag-schema-add-ok"
    (Model.to_string Model.Frame_tag_schema_add_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "frame:tag-schema-add-ok"
    = Some Model.Frame_tag_schema_add_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "frame:tag-schema-add-failed"
    (Model.to_string Model.Frame_tag_schema_add_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "frame:tag-schema-add-failed"
    = Some Model.Frame_tag_schema_add_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "principal:profiled"
    (Model.to_string Model.Principal_profiled);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "principal:profiled" = Some Model.Principal_profiled);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "principal:profile"
    (Model.to_string Model.Principal_profile);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "principal:profile" = Some Model.Principal_profile);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "bind:initiate"
    (Model.to_string Model.Bind_initiate);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "bind:initiate" = Some Model.Bind_initiate);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "bind:update-body"
    (Model.to_string Model.Bind_update_body);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "bind:update-body" = Some Model.Bind_update_body);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "bind:body-updated"
    (Model.to_string Model.Bind_body_updated);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "bind:body-updated" = Some Model.Bind_body_updated);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "bind:body-update-failed"
    (Model.to_string Model.Bind_body_update_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "bind:body-update-failed"
    = Some Model.Bind_body_update_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "match:search-requested"
    (Model.to_string Model.Match_search_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "match:search-requested"
    = Some Model.Match_search_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "match:search-results"
    (Model.to_string Model.Match_search_results);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "match:search-results" = Some Model.Match_search_results);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "match:search-failed"
    (Model.to_string Model.Match_search_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "match:search-failed" = Some Model.Match_search_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "match:resources-requested"
    (Model.to_string Model.Match_resources_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "match:resources-requested"
    = Some Model.Match_resources_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "match:resources-result"
    (Model.to_string Model.Match_resources_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "match:resources-result"
    = Some Model.Match_resources_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "match:resources-failed"
    (Model.to_string Model.Match_resources_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "match:resources-failed"
    = Some Model.Match_resources_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "match:limits-requested"
    (Model.to_string Model.Match_limits_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "match:limits-requested"
    = Some Model.Match_limits_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "match:limits-result"
    (Model.to_string Model.Match_limits_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "match:limits-result" = Some Model.Match_limits_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "match:limits-failed"
    (Model.to_string Model.Match_limits_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "match:limits-failed" = Some Model.Match_limits_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:requested"
    (Model.to_string Model.Gather_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:requested" = Some Model.Gather_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:complete"
    (Model.to_string Model.Gather_complete);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:complete" = Some Model.Gather_complete);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "gather:failed"
    (Model.to_string Model.Gather_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:failed" = Some Model.Gather_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:resource-requested"
    (Model.to_string Model.Gather_resource_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:resource-requested"
    = Some Model.Gather_resource_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:resource-complete"
    (Model.to_string Model.Gather_resource_complete);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:resource-complete"
    = Some Model.Gather_resource_complete);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:resource-failed"
    (Model.to_string Model.Gather_resource_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:resource-failed"
    = Some Model.Gather_resource_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:summary-requested"
    (Model.to_string Model.Gather_summary_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:summary-requested"
    = Some Model.Gather_summary_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:summary-result"
    (Model.to_string Model.Gather_summary_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:summary-result" = Some Model.Gather_summary_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:summary-failed"
    (Model.to_string Model.Gather_summary_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:summary-failed" = Some Model.Gather_summary_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:referenced-by-requested"
    (Model.to_string Model.Gather_referenced_by_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:referenced-by-requested"
    = Some Model.Gather_referenced_by_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:referenced-by-result"
    (Model.to_string Model.Gather_referenced_by_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:referenced-by-result"
    = Some Model.Gather_referenced_by_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:referenced-by-failed"
    (Model.to_string Model.Gather_referenced_by_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:referenced-by-failed"
    = Some Model.Gather_referenced_by_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:limits-requested"
    (Model.to_string Model.Gather_limits_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:limits-requested"
    = Some Model.Gather_limits_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:limits-result"
    (Model.to_string Model.Gather_limits_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:limits-result" = Some Model.Gather_limits_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "gather:limits-failed"
    (Model.to_string Model.Gather_limits_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "gather:limits-failed" = Some Model.Gather_limits_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:resource-requested"
    (Model.to_string Model.Browse_resource_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:resource-requested"
    = Some Model.Browse_resource_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:resource-result"
    (Model.to_string Model.Browse_resource_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:resource-result"
    = Some Model.Browse_resource_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:resource-failed"
    (Model.to_string Model.Browse_resource_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:resource-failed"
    = Some Model.Browse_resource_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:resources-requested"
    (Model.to_string Model.Browse_resources_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:resources-requested"
    = Some Model.Browse_resources_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:resources-result"
    (Model.to_string Model.Browse_resources_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:resources-result"
    = Some Model.Browse_resources_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:resources-failed"
    (Model.to_string Model.Browse_resources_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:resources-failed"
    = Some Model.Browse_resources_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:annotation-requested"
    (Model.to_string Model.Browse_annotation_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:annotation-requested"
    = Some Model.Browse_annotation_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:annotation-result"
    (Model.to_string Model.Browse_annotation_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:annotation-result"
    = Some Model.Browse_annotation_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:annotation-failed"
    (Model.to_string Model.Browse_annotation_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:annotation-failed"
    = Some Model.Browse_annotation_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:events-requested"
    (Model.to_string Model.Browse_events_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:events-requested"
    = Some Model.Browse_events_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:events-result"
    (Model.to_string Model.Browse_events_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:events-result" = Some Model.Browse_events_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:events-failed"
    (Model.to_string Model.Browse_events_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:events-failed" = Some Model.Browse_events_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:annotation-history-requested"
    (Model.to_string Model.Browse_annotation_history_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:annotation-history-requested"
    = Some Model.Browse_annotation_history_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:annotation-history-result"
    (Model.to_string Model.Browse_annotation_history_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:annotation-history-result"
    = Some Model.Browse_annotation_history_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:annotation-history-failed"
    (Model.to_string Model.Browse_annotation_history_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:annotation-history-failed"
    = Some Model.Browse_annotation_history_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:entity-types-requested"
    (Model.to_string Model.Browse_entity_types_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:entity-types-requested"
    = Some Model.Browse_entity_types_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:entity-types-result"
    (Model.to_string Model.Browse_entity_types_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:entity-types-result"
    = Some Model.Browse_entity_types_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:entity-types-failed"
    (Model.to_string Model.Browse_entity_types_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:entity-types-failed"
    = Some Model.Browse_entity_types_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:tag-schemas-requested"
    (Model.to_string Model.Browse_tag_schemas_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:tag-schemas-requested"
    = Some Model.Browse_tag_schemas_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:tag-schemas-result"
    (Model.to_string Model.Browse_tag_schemas_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:tag-schemas-result"
    = Some Model.Browse_tag_schemas_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:tag-schemas-failed"
    (Model.to_string Model.Browse_tag_schemas_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:tag-schemas-failed"
    = Some Model.Browse_tag_schemas_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:engines-requested"
    (Model.to_string Model.Browse_engines_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:engines-requested"
    = Some Model.Browse_engines_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:engines-result"
    (Model.to_string Model.Browse_engines_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:engines-result" = Some Model.Browse_engines_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:engines-failed"
    (Model.to_string Model.Browse_engines_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:engines-failed" = Some Model.Browse_engines_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:profiles-requested"
    (Model.to_string Model.Browse_profiles_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:profiles-requested"
    = Some Model.Browse_profiles_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:profiles-result"
    (Model.to_string Model.Browse_profiles_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:profiles-result"
    = Some Model.Browse_profiles_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:profiles-failed"
    (Model.to_string Model.Browse_profiles_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:profiles-failed"
    = Some Model.Browse_profiles_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:kb-requested"
    (Model.to_string Model.Browse_kb_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:kb-requested" = Some Model.Browse_kb_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:kb-result"
    (Model.to_string Model.Browse_kb_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:kb-result" = Some Model.Browse_kb_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:kb-failed"
    (Model.to_string Model.Browse_kb_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:kb-failed" = Some Model.Browse_kb_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:directory-requested"
    (Model.to_string Model.Browse_directory_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:directory-requested"
    = Some Model.Browse_directory_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:directory-result"
    (Model.to_string Model.Browse_directory_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:directory-result"
    = Some Model.Browse_directory_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:directory-failed"
    (Model.to_string Model.Browse_directory_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:directory-failed"
    = Some Model.Browse_directory_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:conversations-requested"
    (Model.to_string Model.Browse_conversations_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:conversations-requested"
    = Some Model.Browse_conversations_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:conversations-result"
    (Model.to_string Model.Browse_conversations_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:conversations-result"
    = Some Model.Browse_conversations_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:conversations-failed"
    (Model.to_string Model.Browse_conversations_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:conversations-failed"
    = Some Model.Browse_conversations_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "browse:click"
    (Model.to_string Model.Browse_click);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:click" = Some Model.Browse_click);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:resource-open"
    (Model.to_string Model.Browse_resource_open);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:resource-open" = Some Model.Browse_resource_open);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:resource-viewed"
    (Model.to_string Model.Browse_resource_viewed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:resource-viewed"
    = Some Model.Browse_resource_viewed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "browse:entity-type-clicked"
    (Model.to_string Model.Browse_entity_type_clicked);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "browse:entity-type-clicked"
    = Some Model.Browse_entity_type_clicked);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "panel:toggle"
    (Model.to_string Model.Panel_toggle);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "panel:toggle" = Some Model.Panel_toggle);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "panel:open"
    (Model.to_string Model.Panel_open);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "panel:open" = Some Model.Panel_open);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "panel:close"
    (Model.to_string Model.Panel_close);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "panel:close" = Some Model.Panel_close);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "shell:sidebar-toggle"
    (Model.to_string Model.Shell_sidebar_toggle);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "shell:sidebar-toggle" = Some Model.Shell_sidebar_toggle);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "tabs:close"
    (Model.to_string Model.Tabs_close);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "tabs:close" = Some Model.Tabs_close);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "tabs:reorder"
    (Model.to_string Model.Tabs_reorder);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "tabs:reorder" = Some Model.Tabs_reorder);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "nav:link-clicked"
    (Model.to_string Model.Nav_link_clicked);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "nav:link-clicked" = Some Model.Nav_link_clicked);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "nav:push"
    (Model.to_string Model.Nav_push);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "nav:push" = Some Model.Nav_push);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "nav:external"
    (Model.to_string Model.Nav_external);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "nav:external" = Some Model.Nav_external);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "beckon:hover"
    (Model.to_string Model.Beckon_hover);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "beckon:hover" = Some Model.Beckon_hover);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "beckon:focus"
    (Model.to_string Model.Beckon_focus);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "beckon:focus" = Some Model.Beckon_focus);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "beckon:sparkle"
    (Model.to_string Model.Beckon_sparkle);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "beckon:sparkle" = Some Model.Beckon_sparkle);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:append"
    (Model.to_string Model.Job_append);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:append" = Some Model.Job_append);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:append-ok"
    (Model.to_string Model.Job_append_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:append-ok" = Some Model.Job_append_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:append-failed"
    (Model.to_string Model.Job_append_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:append-failed" = Some Model.Job_append_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:report-progress"
    (Model.to_string Model.Job_report_progress);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:report-progress" = Some Model.Job_report_progress);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:checkpoint"
    (Model.to_string Model.Job_checkpoint);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:checkpoint" = Some Model.Job_checkpoint);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:announce"
    (Model.to_string Model.Job_announce);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:announce" = Some Model.Job_announce);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:status-requested"
    (Model.to_string Model.Job_status_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:status-requested" = Some Model.Job_status_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:list-requested"
    (Model.to_string Model.Job_list_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:list-requested" = Some Model.Job_list_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:create"
    (Model.to_string Model.Job_create);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:create" = Some Model.Job_create);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:ask"
    (Model.to_string Model.Job_ask);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:ask" = Some Model.Job_ask);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:take"
    (Model.to_string Model.Job_take);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:take" = Some Model.Job_take);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:claim"
    (Model.to_string Model.Job_claim);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:claim" = Some Model.Job_claim);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:settle"
    (Model.to_string Model.Job_settle);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:settle" = Some Model.Job_settle);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:cancel-requested"
    (Model.to_string Model.Job_cancel_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:cancel-requested" = Some Model.Job_cancel_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:register-workers"
    (Model.to_string Model.Job_register_workers);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:register-workers" = Some Model.Job_register_workers);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:workers-requested"
    (Model.to_string Model.Job_workers_requested);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:workers-requested" = Some Model.Job_workers_requested);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:status-result"
    (Model.to_string Model.Job_status_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:status-result" = Some Model.Job_status_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:status-failed"
    (Model.to_string Model.Job_status_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:status-failed" = Some Model.Job_status_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:list-result"
    (Model.to_string Model.Job_list_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:list-result" = Some Model.Job_list_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:list-failed"
    (Model.to_string Model.Job_list_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:list-failed" = Some Model.Job_list_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:created"
    (Model.to_string Model.Job_created);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:created" = Some Model.Job_created);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:create-failed"
    (Model.to_string Model.Job_create_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:create-failed" = Some Model.Job_create_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:ask-ok"
    (Model.to_string Model.Job_ask_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:ask-ok" = Some Model.Job_ask_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:ask-failed"
    (Model.to_string Model.Job_ask_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:ask-failed" = Some Model.Job_ask_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:take-ok"
    (Model.to_string Model.Job_take_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:take-ok" = Some Model.Job_take_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:take-failed"
    (Model.to_string Model.Job_take_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:take-failed" = Some Model.Job_take_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:claimed"
    (Model.to_string Model.Job_claimed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:claimed" = Some Model.Job_claimed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:claim-failed"
    (Model.to_string Model.Job_claim_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:claim-failed" = Some Model.Job_claim_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:settle-ok"
    (Model.to_string Model.Job_settle_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:settle-ok" = Some Model.Job_settle_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:settle-failed"
    (Model.to_string Model.Job_settle_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:settle-failed" = Some Model.Job_settle_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "job:cancel-ok"
    (Model.to_string Model.Job_cancel_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:cancel-ok" = Some Model.Job_cancel_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:cancel-failed"
    (Model.to_string Model.Job_cancel_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:cancel-failed" = Some Model.Job_cancel_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:register-workers-ok"
    (Model.to_string Model.Job_register_workers_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:register-workers-ok"
    = Some Model.Job_register_workers_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:register-workers-failed"
    (Model.to_string Model.Job_register_workers_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:register-workers-failed"
    = Some Model.Job_register_workers_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:workers-result"
    (Model.to_string Model.Job_workers_result);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:workers-result" = Some Model.Job_workers_result);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "job:workers-failed"
    (Model.to_string Model.Job_workers_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "job:workers-failed" = Some Model.Job_workers_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:run-started"
    (Model.to_string Model.Conversation_run_started);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:run-started"
    = Some Model.Conversation_run_started);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:tools-called"
    (Model.to_string Model.Conversation_tools_called);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:tools-called"
    = Some Model.Conversation_tools_called);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:tool-returned"
    (Model.to_string Model.Conversation_tool_returned);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:tool-returned"
    = Some Model.Conversation_tool_returned);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:run-ended"
    (Model.to_string Model.Conversation_run_ended);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:run-ended"
    = Some Model.Conversation_run_ended);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:start-run"
    (Model.to_string Model.Conversation_start_run);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:start-run"
    = Some Model.Conversation_start_run);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:start-run-ok"
    (Model.to_string Model.Conversation_start_run_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:start-run-ok"
    = Some Model.Conversation_start_run_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:start-run-failed"
    (Model.to_string Model.Conversation_start_run_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:start-run-failed"
    = Some Model.Conversation_start_run_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:call-tools"
    (Model.to_string Model.Conversation_call_tools);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:call-tools"
    = Some Model.Conversation_call_tools);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:call-tools-ok"
    (Model.to_string Model.Conversation_call_tools_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:call-tools-ok"
    = Some Model.Conversation_call_tools_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:call-tools-failed"
    (Model.to_string Model.Conversation_call_tools_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:call-tools-failed"
    = Some Model.Conversation_call_tools_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:return-tool"
    (Model.to_string Model.Conversation_return_tool);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:return-tool"
    = Some Model.Conversation_return_tool);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:return-tool-ok"
    (Model.to_string Model.Conversation_return_tool_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:return-tool-ok"
    = Some Model.Conversation_return_tool_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:return-tool-failed"
    (Model.to_string Model.Conversation_return_tool_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:return-tool-failed"
    = Some Model.Conversation_return_tool_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:end-run"
    (Model.to_string Model.Conversation_end_run);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:end-run" = Some Model.Conversation_end_run);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:end-run-ok"
    (Model.to_string Model.Conversation_end_run_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:end-run-ok"
    = Some Model.Conversation_end_run_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "conversation:end-run-failed"
    (Model.to_string Model.Conversation_end_run_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "conversation:end-run-failed"
    = Some Model.Conversation_end_run_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "weave:applied"
    (Model.to_string Model.Weave_applied);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "weave:applied" = Some Model.Weave_applied);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "smelt:settled"
    (Model.to_string Model.Smelt_settled);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "smelt:settled" = Some Model.Smelt_settled);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "weave:rebuild"
    (Model.to_string Model.Weave_rebuild);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "weave:rebuild" = Some Model.Weave_rebuild);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "weave:rebuild-ok"
    (Model.to_string Model.Weave_rebuild_ok);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "weave:rebuild-ok" = Some Model.Weave_rebuild_ok);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "weave:rebuild-failed"
    (Model.to_string Model.Weave_rebuild_failed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "weave:rebuild-failed" = Some Model.Weave_rebuild_failed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "settings:theme-changed"
    (Model.to_string Model.Settings_theme_changed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "settings:theme-changed"
    = Some Model.Settings_theme_changed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "settings:line-numbers-toggled"
    (Model.to_string Model.Settings_line_numbers_toggled);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "settings:line-numbers-toggled"
    = Some Model.Settings_line_numbers_toggled);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "settings:locale-changed"
    (Model.to_string Model.Settings_locale_changed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "settings:locale-changed"
    = Some Model.Settings_locale_changed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode"
    "settings:hover-delay-changed"
    (Model.to_string Model.Settings_hover_delay_changed);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "settings:hover-delay-changed"
    = Some Model.Settings_hover_delay_changed);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "bus:resume-gap"
    (Model.to_string Model.Bus_resume_gap);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "bus:resume-gap" = Some Model.Bus_resume_gap);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "session:joined"
    (Model.to_string Model.Session_joined);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "session:joined" = Some Model.Session_joined);
  Alcotest.check Alcotest.string "Unscoped_channel_name encode" "session:left"
    (Model.to_string Model.Session_left);
  Alcotest.check Alcotest.bool "Unscoped_channel_name decode" true
    (Model.of_string "session:left" = Some Model.Session_left);
  Alcotest.check Alcotest.bool "Unscoped_channel_name rejects unknown values"
    true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Kb_session_status in
  Alcotest.check Alcotest.string "Kb_session_status encode" "authenticated"
    (Model.to_string Model.Authenticated);
  Alcotest.check Alcotest.bool "Kb_session_status decode" true
    (Model.of_string "authenticated" = Some Model.Authenticated);
  Alcotest.check Alcotest.string "Kb_session_status encode" "expired"
    (Model.to_string Model.Expired);
  Alcotest.check Alcotest.bool "Kb_session_status decode" true
    (Model.of_string "expired" = Some Model.Expired);
  Alcotest.check Alcotest.string "Kb_session_status encode" "signed-out"
    (Model.to_string Model.Signed_out);
  Alcotest.check Alcotest.bool "Kb_session_status decode" true
    (Model.of_string "signed-out" = Some Model.Signed_out);
  Alcotest.check Alcotest.bool "Kb_session_status rejects unknown values" true
    (Model.of_string "" = None);
  let module Model = Xynolog.Enums.Session_end_reason in
  Alcotest.check Alcotest.string "Session_end_reason encode" "expired"
    (Model.to_string Model.Expired);
  Alcotest.check Alcotest.bool "Session_end_reason decode" true
    (Model.of_string "expired" = Some Model.Expired);
  Alcotest.check Alcotest.string "Session_end_reason encode" "refused"
    (Model.to_string Model.Refused);
  Alcotest.check Alcotest.bool "Session_end_reason decode" true
    (Model.of_string "refused" = Some Model.Refused);
  Alcotest.check Alcotest.bool "Session_end_reason rejects unknown values" true
    (Model.of_string "" = None);
  ()
