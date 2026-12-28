(* Generated from protocol/specs/src/openapi.json and its paths; do not edit.
   Regenerate: make generate (codegen/lib/gateway_http/ocaml.ml) *)

let get_health = ("GET", "/api/health")
let get_health_at_root = ("GET", "/")
let get_open_api_document = ("GET", "/api/openapi.json")

let get_protected_resource_metadata =
  ("GET", "/.well-known/oauth-protected-resource")

let create_media_token = ("POST", "/api/tokens/media")
let get_current_user = ("GET", "/api/users/me")
let get_status = ("GET", "/api/status")
let subscribe_to_bus = ("POST", "/bus/subscribe")
let emit_on_bus = ("POST", "/bus/emit")
let upload_resource = ("POST", "/resources")
let get_resource_representation = ("GET", "/resources/{id}")
let get_resource_representation_as_ld_json = ("GET", "/resources/{id}")
let upload_representation = ("POST", "/resources/{id}/representations")
let get_resource_annotations = ("GET", "/resources/{id}/annotations")
let get_resource_representation_with_media_token = ("GET", "/api/resources/{id}")

let get_resource_representation_with_media_token_as_ld_json =
  ("GET", "/api/resources/{id}")

let get_conversation = ("GET", "/conversations/{conversationId}")
let upload_message = ("PUT", "/conversations/{conversationId}/turns/{turnId}")

let get_conversation_run =
  ("GET", "/conversations/{conversationId}/runs/{runId}")

let upload_given_text = ("POST", "/given-texts")
let keyed = [ emit_on_bus; upload_resource; upload_representation ]

module Media = struct
  let get_health_answers = "application/json"
  let get_health_at_root_answers = "application/json"
  let get_open_api_document_answers = "application/json"
  let get_protected_resource_metadata_answers = "application/json"
  let create_media_token_sends = "application/json"
  let create_media_token_answers = "application/json"
  let get_current_user_answers = "application/json"
  let get_status_answers = "application/json"
  let subscribe_to_bus_sends = "application/json"
  let subscribe_to_bus_answers = "text/event-stream"
  let emit_on_bus_sends = "application/json"
  let emit_on_bus_answers = "application/json"
  let upload_resource_sends = "multipart/form-data"
  let upload_resource_answers = "application/json"
  let get_resource_representation_answers = "*/*"
  let get_resource_representation_as_ld_json_answers = "application/ld+json"
  let upload_representation_sends = "multipart/form-data"
  let upload_representation_answers = "application/json"
  let get_resource_annotations_answers = "application/json"
  let get_resource_representation_with_media_token_answers = "*/*"

  let get_resource_representation_with_media_token_as_ld_json_answers =
    "application/ld+json"

  let get_conversation_answers = "application/json"
  let upload_message_sends = "multipart/form-data"
  let upload_message_answers = "application/json"
  let get_conversation_run_answers = "application/json"
  let upload_given_text_sends = "multipart/form-data"
  let upload_given_text_answers = "application/json"
end

module Request_header = struct
  let idempotency_key = "Idempotency-Key"
  let if_range = "If-Range"
  let range = "Range"
  let traceparent = "traceparent"
  let tracestate = "tracestate"
end

module Response_header = struct
  let accept_ranges = "Accept-Ranges"
  let cache_control = "Cache-Control"
  let content_length = "Content-Length"
  let content_location = "Content-Location"
  let content_range = "Content-Range"
  let retry_after = "Retry-After"
  let vary = "Vary"
  let www_authenticate = "WWW-Authenticate"
end

module Query_parameter = struct
  let checksum = "checksum"
  let media_token = "token"
end

module Resource_upload_field = struct
  let name = "name"
  let file = "file"
  let representation = "representation"
  let representation_fields = "representationFields"
  let format = "format"
  let storage_uri = "storageUri"
  let language = "language"
  let entity_types = "entityTypes"
  let source_annotation_id = "sourceAnnotationId"
  let source_resource_id = "sourceResourceId"
  let generation_prompt = "generationPrompt"
  let originated_from = "originatedFrom"
  let instrument = "instrument"
  let job_id = "jobId"
  let attempt = "attempt"
  let is_draft = "isDraft"
  let clone_token = "cloneToken"
  let archive_original = "archiveOriginal"

  let all =
    [
      name;
      file;
      representation;
      representation_fields;
      format;
      storage_uri;
      language;
      entity_types;
      source_annotation_id;
      source_resource_id;
      generation_prompt;
      originated_from;
      instrument;
      job_id;
      attempt;
      is_draft;
      clone_token;
      archive_original;
    ]
end

module Representation_upload_field = struct
  let format = "format"
  let rel = "rel"
  let storage_uri = "storageUri"
  let language = "language"
  let instrument = "instrument"
  let file = "file"
  let all = [ format; rel; storage_uri; language; instrument; file ]
end

module Anchored_text_upload_field = struct
  let format = "format"
  let rel = "rel"
  let content_checksum = "contentChecksum"
  let replaces = "replaces"
  let job_id = "jobId"
  let attempt = "attempt"
  let language = "language"
  let instrument = "instrument"
  let file = "file"

  let all =
    [
      format;
      rel;
      content_checksum;
      replaces;
      job_id;
      attempt;
      language;
      instrument;
      file;
    ]
end

module Message_upload_field = struct
  let name = "name"
  let file = "file"
  let format = "format"
  let prior_turn_id = "priorTurnId"
  let run_id = "runId"
  let instrument = "instrument"
  let all = [ name; file; format; prior_turn_id; run_id; instrument ]
end

module Given_text_upload_field = struct
  let made_as = "madeAs"
  let file = "file"
  let all = [ made_as; file ]
end

module Bus_frame = struct
  let channel = "channel"
  let correlation_id = "correlationId"
  let payload = "payload"
  let scope = "scope"
end

let client_secret_form ~client_id ~client_secret =
  [
    ( "grant_type",
      Records.Client_secret_form.Grant_type.to_string
        Records.Client_secret_form.Grant_type.Grant_type );
    ("client_id", client_id);
    ("client_secret", client_secret);
  ]

let given_text_format = function
  | Enums.Given_text_kind.Instructions -> "text/plain"
  | Enums.Given_text_kind.Tool_definitions -> "application/json"
[@@ocaml.doc
  "The media type a text a model is given is sent as, by which text it is: \
   what the knowledge base keeps it as."]
