(* Generated from protocol/specs/src/archivist/openapi.json and its paths; do not edit.
   Regenerate: make generate (codegen/lib/gateway_http/ocaml.ml) *)

let get_health = ("GET", "/health")
let list_streams = ("GET", "/events")
let get_resource_events = ("GET", "/events/resources/{resourceId}")
let get_vocabulary_events = ("GET", "/events/vocabulary")
let get_principal_events = ("GET", "/events/principals/{principalDid}")
let get_conversation_events = ("GET", "/events/conversations/{conversationId}")
let store_resource = ("POST", "/resources")
let get_resource_content = ("GET", "/resources/{id}/content")
let store_representation = ("POST", "/resources/{id}/representations")
let get_resource_json_ld = ("GET", "/resources/{id}/jsonld")
let get_resource_annotations = ("GET", "/resources/{id}/annotations")
let get_resource_anchored_text = ("GET", "/resources/{id}/anchored-text")
let put_resource_anchored_text = ("PUT", "/resources/{id}/anchored-text")
let get_conversation = ("GET", "/conversations/{conversationId}")
let store_message = ("PUT", "/conversations/{conversationId}/turns/{turnId}")

let get_conversation_run =
  ("GET", "/conversations/{conversationId}/runs/{runId}")

let store_given_text = ("POST", "/given-texts")
let list_anchored_text_entries = ("GET", "/anchored-text/entries")

let get_stored_resource_anchored_text =
  ("GET", "/resources/{id}/anchored-text/stored")

let put_anchored_text_stamp = ("PUT", "/anchored-text/stamp")

let connect_seconds = 5
[@@ocaml.doc
  "`connectSeconds`: How long the Archivist is given to take a connection."]

let read_seconds = 20
[@@ocaml.doc
  "`readSeconds`: How long the Archivist is given for each part of an answer: \
   for the answer to begin once its request is sent whole, and for each next \
   part. No bound is put on a whole answer."]
