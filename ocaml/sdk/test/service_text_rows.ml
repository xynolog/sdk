(* Generated from the services' tables of protocol/specs/src; do not edit.
   Regenerate: make generate (codegen/lib/service_texts/ocaml.ml) *)

type row = {
  function_ : string;
  table : string;
  json : Yojson.Safe.t;
  place : string list;
  filled : string;
}

type numbered = {
  function_ : string;
  table : string;
  json : Yojson.Safe.t;
  place : string list;
  number : string;
  filled : string;
}

let rows : row list =
  [
    {
      function_ = "archivist_derived_files_view_path";
      table = "archivist/derived.json";
      json =
        Xynolog.Service_tables.Archivist_derived.t_json
          Xynolog.Service_tables.Archivist_derived.table;
      place = [ "files"; "view"; "path" ];
      filled =
        Xynolog.Service_texts.archivist_derived_files_view_path ~shard:"{shard}"
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "archivist_derived_files_storage_uri_path";
      table = "archivist/derived.json";
      json =
        Xynolog.Service_tables.Archivist_derived.t_json
          Xynolog.Service_tables.Archivist_derived.table;
      place = [ "files"; "storageUri"; "path" ];
      filled =
        Xynolog.Service_texts.archivist_derived_files_storage_uri_path
          ~shard:"{shard}" ~uri_hash:"{uriHash}";
    };
    {
      function_ = "archivist_layout_files_inference_path";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "files"; "inference"; "path" ];
      filled =
        Xynolog.Service_texts.archivist_layout_files_inference_path
          ~inference_name:"{inferenceName}";
    };
    {
      function_ = "archivist_layout_files_resource_events_path";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "files"; "resourceEvents"; "path" ];
      filled =
        Xynolog.Service_texts.archivist_layout_files_resource_events_path
          ~shard:"{shard}" ~resource_id:"{resourceId}" ~event_file:"{eventFile}";
    };
    {
      function_ = "archivist_layout_files_vocabulary_events_path";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "files"; "vocabularyEvents"; "path" ];
      filled =
        Xynolog.Service_texts.archivist_layout_files_vocabulary_events_path
          ~event_file:"{eventFile}";
    };
    {
      function_ = "archivist_layout_files_principal_events_path";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "files"; "principalEvents"; "path" ];
      filled =
        Xynolog.Service_texts.archivist_layout_files_principal_events_path
          ~shard:"{shard}" ~did_hash:"{didHash}" ~event_file:"{eventFile}";
    };
    {
      function_ = "archivist_layout_files_conversation_events_path";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "files"; "conversationEvents"; "path" ];
      filled =
        Xynolog.Service_texts.archivist_layout_files_conversation_events_path
          ~shard:"{shard}" ~conversation_id:"{conversationId}"
          ~event_file:"{eventFile}";
    };
    {
      function_ = "archivist_layout_files_message_path";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "files"; "message"; "path" ];
      filled =
        Xynolog.Service_texts.archivist_layout_files_message_path
          ~shard:"{shard}" ~conversation_id:"{conversationId}"
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "archivist_layout_files_given_text_path";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "files"; "givenText"; "path" ];
      filled =
        Xynolog.Service_texts.archivist_layout_files_given_text_path
          ~content_checksum:"{contentChecksum}";
    };
    {
      function_ = "archivist_layout_files_anchored_text_path";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "files"; "anchoredText"; "path" ];
      filled =
        Xynolog.Service_texts.archivist_layout_files_anchored_text_path
          ~shard:"{shard}" ~resource_id:"{resourceId}"
          ~content_checksum:"{contentChecksum}";
    };
    {
      function_ = "archivist_layout_streams_resource_name";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "streams"; "resource"; "name" ];
      filled =
        Xynolog.Service_texts.archivist_layout_streams_resource_name
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "archivist_layout_streams_resource_directory";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "streams"; "resource"; "directory" ];
      filled =
        Xynolog.Service_texts.archivist_layout_streams_resource_directory
          ~shard:"{shard}" ~resource_id:"{resourceId}";
    };
    {
      function_ = "archivist_layout_streams_principal_name";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "streams"; "principal"; "name" ];
      filled =
        Xynolog.Service_texts.archivist_layout_streams_principal_name
          ~principal_did:"{principalDid}";
    };
    {
      function_ = "archivist_layout_streams_principal_directory";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "streams"; "principal"; "directory" ];
      filled =
        Xynolog.Service_texts.archivist_layout_streams_principal_directory
          ~shard:"{shard}" ~did_hash:"{didHash}";
    };
    {
      function_ = "archivist_layout_streams_conversation_name";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "streams"; "conversation"; "name" ];
      filled =
        Xynolog.Service_texts.archivist_layout_streams_conversation_name
          ~conversation_id:"{conversationId}";
    };
    {
      function_ = "archivist_layout_streams_conversation_directory";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "streams"; "conversation"; "directory" ];
      filled =
        Xynolog.Service_texts.archivist_layout_streams_conversation_directory
          ~shard:"{shard}" ~conversation_id:"{conversationId}";
    };
    {
      function_ = "archivist_messages_boot_no_project_file";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "boot"; "0"; "refusal" ];
      filled = Xynolog.Service_texts.archivist_messages_boot_no_project_file ();
    };
    {
      function_ = "archivist_messages_boot_misplaced_events";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "boot"; "1"; "refusal" ];
      filled =
        Xynolog.Service_texts.archivist_messages_boot_misplaced_events
          ~root:"{root}" ~file:"{file}";
    };
    {
      function_ = "archivist_messages_boot_not_a_checkout";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "boot"; "2"; "refusal" ];
      filled =
        Xynolog.Service_texts.archivist_messages_boot_not_a_checkout
          ~root:"{root}" ~why:"{why}";
    };
    {
      function_ = "archivist_messages_boot_gateway_silent";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "boot"; "3"; "refusal" ];
      filled =
        Xynolog.Service_texts.archivist_messages_boot_gateway_silent
          ~gateway:"{gateway}" ~reason:"{reason}";
    };
    {
      function_ = "archivist_messages_boot_gateway_elsewhere";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "boot"; "4"; "refusal" ];
      filled =
        Xynolog.Service_texts.archivist_messages_boot_gateway_elsewhere
          ~gateway:"{gateway}" ~served:"{served}" ~root:"{root}" ~tree:"{tree}"
          ~did:"{did}";
    };
    {
      function_ = "archivist_messages_unsent_too_large";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "unsent"; "0"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_unsent_too_large
          ~bytes:"{bytes}" ~max_body_bytes:"{maxBodyBytes}";
    };
    {
      function_ = "archivist_messages_unsent_not_sent";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "unsent"; "1"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_unsent_not_sent ~why:"{why}";
    };
    {
      function_ = "archivist_messages_refusals_job_half_cited";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "0"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_job_half_cited
          ~channel:"{channel}";
    };
    {
      function_ = "archivist_messages_refusals_unassigned_job";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "1"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_unassigned_job
          ~channel:"{channel}" ~job_id:"{jobId}" ~resource_id:"{resourceId}";
    };
    {
      function_ = "archivist_messages_refusals_not_the_holder";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "2"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_not_the_holder
          ~channel:"{channel}" ~job_id:"{jobId}" ~holder:"{holder}"
          ~writer:"{writer}";
    };
    {
      function_ = "archivist_messages_refusals_attempt_not_open";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "3"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_attempt_not_open
          ~channel:"{channel}" ~attempt:"{attempt}" ~job_id:"{jobId}";
    };
    {
      function_ = "archivist_messages_refusals_job_not_for_this";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "4"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_job_not_for_this
          ~channel:"{channel}" ~job_id:"{jobId}" ~resource_id:"{resourceId}";
    };
    {
      function_ = "archivist_messages_refusals_job_made_another";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "5"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_job_made_another
          ~channel:"{channel}" ~job_id:"{jobId}" ~resource_id:"{resourceId}";
    };
    {
      function_ = "archivist_messages_refusals_annotation_elsewhere";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "6"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_annotation_elsewhere
          ~channel:"{channel}" ~source:"{source}" ~resource_id:"{resourceId}";
    };
    {
      function_ = "archivist_messages_refusals_sourceless_create";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "7"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_sourceless_create ();
    };
    {
      function_ = "archivist_messages_refusals_annotation_with_provenance";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "8"; "message" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_refusals_annotation_with_provenance
          ~channel:"{channel}" ~member:"{member}"
          ~annotation_id:"{annotationId}";
    };
    {
      function_ = "archivist_messages_refusals_not_annotatable";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "9"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_not_annotatable
          ~media_type:"{mediaType}";
    };
    {
      function_ = "archivist_messages_refusals_update_not_the_display";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "10"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_update_not_the_display
          ~uri:"{uri}";
    };
    {
      function_ = "archivist_messages_refusals_storage_uri_scheme";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "11"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_storage_uri_scheme
          ~uri:"{uri}";
    };
    {
      function_ = "archivist_messages_refusals_storage_uri_outside";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "12"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_storage_uri_outside
          ~uri:"{uri}";
    };
    {
      function_ = "archivist_messages_refusals_storage_uri_hidden";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "13"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_storage_uri_hidden
          ~uri:"{uri}";
    };
    {
      function_ = "archivist_messages_refusals_storage_uri_taken";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "14"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_storage_uri_taken
          ~uri:"{uri}";
    };
    {
      function_ = "archivist_messages_refusals_checksum_mismatch";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "15"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_checksum_mismatch
          ~uri:"{uri}" ~expected:"{expected}" ~actual:"{actual}";
    };
    {
      function_ = "archivist_messages_refusals_entity_type_not_registered";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "16"; "message" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_refusals_entity_type_not_registered ~types:"{types}";
    };
    {
      function_ = "archivist_messages_refusals_resource_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "17"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_resource_not_found ();
    };
    {
      function_ = "archivist_messages_refusals_annotated_resource_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "18"; "message" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_refusals_annotated_resource_not_found
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "archivist_messages_refusals_annotation_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "19"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_annotation_not_found
          ();
    };
    {
      function_ = "archivist_messages_refusals_path_escapes";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "20"; "message" ];
      filled = Xynolog.Service_texts.archivist_messages_refusals_path_escapes ();
    };
    {
      function_ = "archivist_messages_refusals_path_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "21"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_path_not_found ();
    };
    {
      function_ = "archivist_messages_refusals_clone_source_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "22"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_clone_source_not_found
          ();
    };
    {
      function_ = "archivist_messages_refusals_clone_content_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "23"; "message" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_refusals_clone_content_not_found ();
    };
    {
      function_ = "archivist_messages_refusals_invalid_token";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "24"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_invalid_token ();
    };
    {
      function_ = "archivist_messages_refusals_token_expired";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "25"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_token_expired ();
    };
    {
      function_ = "archivist_messages_refusals_token_source_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "26"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_token_source_not_found
          ();
    };
    {
      function_ = "archivist_messages_refusals_conversation_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "27"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_conversation_not_found
          ();
    };
    {
      function_ = "archivist_messages_refusals_run_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "28"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_run_not_found
          ~run_id:"{runId}";
    };
    {
      function_ = "archivist_messages_refusals_turn_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "29"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_turn_not_found
          ~turn_id:"{turnId}";
    };
    {
      function_ = "archivist_messages_refusals_message_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "30"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_message_not_found ();
    };
    {
      function_ = "archivist_messages_refusals_id_taken";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "31"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_id_taken
          ~kind:"{kind}" ~id:"{id}";
    };
    {
      function_ = "archivist_messages_refusals_run_over";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "32"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_run_over
          ~run_id:"{runId}";
    };
    {
      function_ = "archivist_messages_refusals_answer_elsewhere";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "33"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_answer_elsewhere
          ~turn_id:"{turnId}" ~run_id:"{runId}";
    };
    {
      function_ = "archivist_messages_refusals_shown_elsewhere";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "34"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_shown_elsewhere
          ~turn_id:"{turnId}" ~answers_turn_id:"{answersTurnId}";
    };
    {
      function_ = "archivist_messages_refusals_not_a_given_text";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "35"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_not_a_given_text
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "archivist_messages_refusals_call_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "36"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_call_not_found
          ~run_id:"{runId}" ~call_id:"{callId}";
    };
    {
      function_ = "archivist_messages_refusals_content_fixed";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "refusals"; "37"; "message" ];
      filled =
        Xynolog.Service_texts.archivist_messages_refusals_content_fixed
          ~resource_id:"{resourceId}" ~made_as:"{madeAs}";
    };
    {
      function_ = "archivist_messages_http_stream_listing_failed";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "0"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_stream_listing_failed ();
    };
    {
      function_ = "archivist_messages_http_resource_events_bad_request";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "1"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_resource_events_bad_request ();
    };
    {
      function_ = "archivist_messages_http_resource_events_read_failed";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "2"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_resource_events_read_failed ();
    };
    {
      function_ = "archivist_messages_http_vocabulary_events_bad_request";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "3"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_vocabulary_events_bad_request ();
    };
    {
      function_ = "archivist_messages_http_vocabulary_events_read_failed";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "4"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_vocabulary_events_read_failed ();
    };
    {
      function_ = "archivist_messages_http_principal_events_bad_request";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "5"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_principal_events_bad_request ();
    };
    {
      function_ = "archivist_messages_http_principal_events_read_failed";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "6"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_principal_events_read_failed ();
    };
    {
      function_ = "archivist_messages_http_conversation_events_bad_request";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "7"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_conversation_events_bad_request ();
    };
    {
      function_ = "archivist_messages_http_conversation_events_read_failed";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "8"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_conversation_events_read_failed ();
    };
    {
      function_ = "archivist_messages_http_content_read_failed";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "9"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_content_read_failed ();
    };
    {
      function_ = "archivist_messages_http_content_no_resource";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "10"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_content_no_resource
          ~id:"{id}";
    };
    {
      function_ = "archivist_messages_http_content_no_representation";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "11"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_content_no_representation
          ~id:"{id}";
    };
    {
      function_ = "archivist_messages_http_content_no_checksum";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "12"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_content_no_checksum
          ~id:"{id}" ~checksum:"{checksum}";
    };
    {
      function_ = "archivist_messages_http_content_text_not_yet";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "13"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_content_text_not_yet
          ~id:"{id}";
    };
    {
      function_ = "archivist_messages_http_content_no_such_type";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "14"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_content_no_such_type
          ~id:"{id}";
    };
    {
      function_ = "archivist_messages_http_content_range_not_satisfiable";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "15"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_content_range_not_satisfiable
          ~length:"{length}";
    };
    {
      function_ = "archivist_messages_http_annotations_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "16"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_annotations_not_found ();
    };
    {
      function_ = "archivist_messages_http_upload_unattributed";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "17"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_upload_unattributed ();
    };
    {
      function_ = "archivist_messages_http_upload_not_multipart";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "18"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_upload_not_multipart ();
    };
    {
      function_ = "archivist_messages_http_upload_unsupported_media";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "19"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_upload_unsupported_media
          ~type_:"{type}";
    };
    {
      function_ = "archivist_messages_http_upload_key_reused";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "20"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_upload_key_reused ();
    };
    {
      function_ = "archivist_messages_http_upload_source_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "21"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_upload_source_not_found ();
    };
    {
      function_ = "archivist_messages_http_upload_job_not_held";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "22"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_upload_job_not_held
          ~refusal:"{refusal}";
    };
    {
      function_ = "archivist_messages_http_upload_job_not_for_this";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "23"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_upload_job_not_for_this
          ~refusal:"{refusal}";
    };
    {
      function_ = "archivist_messages_http_upload_job_made_another";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "24"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_upload_job_made_another
          ~refusal:"{refusal}";
    };
    {
      function_ = "archivist_messages_http_upload_refused";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "25"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_upload_refused
          ~refusal:"{refusal}";
    };
    {
      function_ = "archivist_messages_http_representation_unattributed";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "26"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_unattributed ();
    };
    {
      function_ = "archivist_messages_http_representation_not_multipart";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "27"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_not_multipart ();
    };
    {
      function_ = "archivist_messages_http_representation_unsupported_media";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "28"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_unsupported_media
          ~type_:"{type}";
    };
    {
      function_ = "archivist_messages_http_representation_not_an_anchored_text";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "29"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_not_an_anchored_text
          ~why:"{why}";
    };
    {
      function_ = "archivist_messages_http_representation_text_half_cited";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "30"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_text_half_cited ();
    };
    {
      function_ = "archivist_messages_http_representation_text_unassigned";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "31"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_text_unassigned
          ~resource_id:"{resourceId}" ~job_id:"{jobId}";
    };
    {
      function_ = "archivist_messages_http_representation_text_not_the_holder";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "32"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_text_not_the_holder
          ~job_id:"{jobId}" ~holder:"{holder}" ~writer:"{writer}";
    };
    {
      function_ = "archivist_messages_http_representation_text_attempt_not_open";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "33"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_text_attempt_not_open
          ~attempt:"{attempt}" ~job_id:"{jobId}";
    };
    {
      function_ = "archivist_messages_http_representation_text_of_another_job";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "34"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_text_of_another_job
          ~job_id:"{jobId}" ~resource_id:"{resourceId}";
    };
    {
      function_ = "archivist_messages_http_representation_text_not_derived";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "35"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_text_not_derived ~type_:"{type}";
    };
    {
      function_ = "archivist_messages_http_representation_text_of_other_content";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "36"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_text_of_other_content ();
    };
    {
      function_ = "archivist_messages_http_representation_text_replaced";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "37"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_text_replaced
          ~checksum:"{checksum}";
    };
    {
      function_ = "archivist_messages_http_representation_no_resource";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "38"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_representation_no_resource
          ();
    };
    {
      function_ = "archivist_messages_http_representation_refused";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "39"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_representation_refused
          ~refusal:"{refusal}";
    };
    {
      function_ = "archivist_messages_http_message_unattributed";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "40"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_message_unattributed ();
    };
    {
      function_ = "archivist_messages_http_message_not_an_id";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "41"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_message_not_an_id
          ~name:"{name}";
    };
    {
      function_ = "archivist_messages_http_message_not_multipart";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "42"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_message_not_multipart ();
    };
    {
      function_ = "archivist_messages_http_message_unsupported_media";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "43"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_message_unsupported_media
          ~type_:"{type}";
    };
    {
      function_ = "archivist_messages_http_message_misplaced";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "44"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_message_misplaced
          ~refusal:"{refusal}";
    };
    {
      function_ = "archivist_messages_http_message_another";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "45"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_message_another
          ~turn_id:"{turnId}";
    };
    {
      function_ = "archivist_messages_http_message_refused";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "46"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_message_refused
          ~refusal:"{refusal}";
    };
    {
      function_ = "archivist_messages_http_given_unattributed";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "47"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_given_unattributed ();
    };
    {
      function_ = "archivist_messages_http_given_not_multipart";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "48"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_given_not_multipart ();
    };
    {
      function_ = "archivist_messages_http_given_no_text";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "49"; "error" ];
      filled = Xynolog.Service_texts.archivist_messages_http_given_no_text ();
    };
    {
      function_ = "archivist_messages_http_given_not_json";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "50"; "error" ];
      filled = Xynolog.Service_texts.archivist_messages_http_given_not_json ();
    };
    {
      function_ = "archivist_messages_http_given_made_otherwise";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "51"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_given_made_otherwise
          ~made_as:"{madeAs}";
    };
    {
      function_ = "archivist_messages_http_given_refused";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "52"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_given_refused
          ~refusal:"{refusal}";
    };
    {
      function_ = "archivist_messages_http_conversation_read_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "53"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_conversation_read_not_found ();
    };
    {
      function_ = "archivist_messages_http_run_read_no_conversation";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "54"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_run_read_no_conversation
          ();
    };
    {
      function_ = "archivist_messages_http_run_read_not_found";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "55"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_run_read_not_found ();
    };
    {
      function_ = "archivist_messages_http_upload_anchored_text_type";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "56"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_upload_anchored_text_type
          ~type_:"{type}";
    };
    {
      function_ = "archivist_messages_http_upload_place_invalid";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "57"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_upload_place_invalid
          ~refusal:"{refusal}";
    };
    {
      function_ = "archivist_messages_http_upload_place_taken";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "58"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_upload_place_taken
          ~uri:"{uri}";
    };
    {
      function_ = "archivist_messages_http_upload_place_empty";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "59"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_upload_place_empty
          ~uri:"{uri}";
    };
    {
      function_ = "archivist_messages_http_representation_anchored_text_type";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "60"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_anchored_text_type
          ~type_:"{type}";
    };
    {
      function_ = "archivist_messages_http_message_anchored_text_type";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "61"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_message_anchored_text_type
          ~type_:"{type}";
    };
    {
      function_ = "archivist_messages_http_representation_place_invalid";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "62"; "error" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_http_representation_place_invalid
          ~refusal:"{refusal}";
    };
    {
      function_ = "archivist_messages_http_representation_place_taken";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "63"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_representation_place_taken
          ~uri:"{uri}";
    };
    {
      function_ = "archivist_messages_http_representation_place_empty";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "http"; "64"; "error" ];
      filled =
        Xynolog.Service_texts.archivist_messages_http_representation_place_empty
          ~uri:"{uri}";
    };
    {
      function_ = "archivist_messages_logged_not_an_event_fields_what";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "logged"; "0"; "fields"; "what" ];
      filled =
        Xynolog.Service_texts.archivist_messages_logged_not_an_event_fields_what
          ~path:"{path}" ~line:"{line}";
    };
    {
      function_ =
        "archivist_messages_logged_directory_not_flushed_fields_directory";
      table = "archivist/messages.json";
      json =
        Xynolog.Service_tables.Archivist_messages.t_json
          Xynolog.Service_tables.Archivist_messages.table;
      place = [ "logged"; "1"; "fields"; "directory" ];
      filled =
        Xynolog.Service_texts
        .archivist_messages_logged_directory_not_flushed_fields_directory
          ~directory:"{directory}";
    };
    {
      function_ = "dispatcher_messages_refusals_without_user";
      table = "dispatcher/messages.json";
      json =
        Xynolog.Service_tables.Dispatcher_messages.t_json
          Xynolog.Service_tables.Dispatcher_messages.table;
      place = [ "refusals"; "0"; "message" ];
      filled =
        Xynolog.Service_texts.dispatcher_messages_refusals_without_user
          ~operation:"{operation}";
    };
    {
      function_ = "dispatcher_messages_refusals_entity_type_not_registered";
      table = "dispatcher/messages.json";
      json =
        Xynolog.Service_tables.Dispatcher_messages.t_json
          Xynolog.Service_tables.Dispatcher_messages.table;
      place = [ "refusals"; "1"; "message" ];
      filled =
        Xynolog.Service_texts
        .dispatcher_messages_refusals_entity_type_not_registered
          ~types:"{types}";
    };
    {
      function_ = "dispatcher_messages_refusals_tag_schema_not_registered";
      table = "dispatcher/messages.json";
      json =
        Xynolog.Service_tables.Dispatcher_messages.t_json
          Xynolog.Service_tables.Dispatcher_messages.table;
      place = [ "refusals"; "2"; "message" ];
      filled =
        Xynolog.Service_texts
        .dispatcher_messages_refusals_tag_schema_not_registered
          ~schema_id:"{schemaId}";
    };
    {
      function_ = "dispatcher_messages_refusals_yield_parameter";
      table = "dispatcher/messages.json";
      json =
        Xynolog.Service_tables.Dispatcher_messages.t_json
          Xynolog.Service_tables.Dispatcher_messages.table;
      place = [ "refusals"; "3"; "message" ];
      filled =
        Xynolog.Service_texts.dispatcher_messages_refusals_yield_parameter
          ~params:"{params}";
    };
    {
      function_ = "dispatcher_messages_refusals_job_too_large";
      table = "dispatcher/messages.json";
      json =
        Xynolog.Service_tables.Dispatcher_messages.t_json
          Xynolog.Service_tables.Dispatcher_messages.table;
      place = [ "refusals"; "4"; "message" ];
      filled =
        Xynolog.Service_texts.dispatcher_messages_refusals_job_too_large ();
    };
    {
      function_ = "dispatcher_messages_refusals_none_pending";
      table = "dispatcher/messages.json";
      json =
        Xynolog.Service_tables.Dispatcher_messages.t_json
          Xynolog.Service_tables.Dispatcher_messages.table;
      place = [ "refusals"; "5"; "message" ];
      filled =
        Xynolog.Service_texts.dispatcher_messages_refusals_none_pending ();
    };
    {
      function_ = "dispatcher_messages_refusals_not_registered";
      table = "dispatcher/messages.json";
      json =
        Xynolog.Service_tables.Dispatcher_messages.t_json
          Xynolog.Service_tables.Dispatcher_messages.table;
      place = [ "refusals"; "6"; "message" ];
      filled =
        Xynolog.Service_texts.dispatcher_messages_refusals_not_registered ();
    };
    {
      function_ = "dispatcher_messages_refusals_job_not_found";
      table = "dispatcher/messages.json";
      json =
        Xynolog.Service_tables.Dispatcher_messages.t_json
          Xynolog.Service_tables.Dispatcher_messages.table;
      place = [ "refusals"; "7"; "message" ];
      filled =
        Xynolog.Service_texts.dispatcher_messages_refusals_job_not_found ();
    };
    {
      function_ = "dispatcher_messages_refusals_result_of_another";
      table = "dispatcher/messages.json";
      json =
        Xynolog.Service_tables.Dispatcher_messages.t_json
          Xynolog.Service_tables.Dispatcher_messages.table;
      place = [ "refusals"; "8"; "message" ];
      filled =
        Xynolog.Service_texts.dispatcher_messages_refusals_result_of_another ();
    };
    {
      function_ = "dispatcher_messages_refusals_no_answer_in_time";
      table = "dispatcher/messages.json";
      json =
        Xynolog.Service_tables.Dispatcher_messages.t_json
          Xynolog.Service_tables.Dispatcher_messages.table;
      place = [ "refusals"; "9"; "message" ];
      filled =
        Xynolog.Service_texts.dispatcher_messages_refusals_no_answer_in_time
          ~who:"{who}";
    };
    {
      function_ = "dispatcher_messages_refusals_list_not_sent";
      table = "dispatcher/messages.json";
      json =
        Xynolog.Service_tables.Dispatcher_messages.t_json
          Xynolog.Service_tables.Dispatcher_messages.table;
      place = [ "refusals"; "10"; "message" ];
      filled =
        Xynolog.Service_texts.dispatcher_messages_refusals_list_not_sent
          ~why:"{why}";
    };
    {
      function_ = "gateway_media_token_claims_iss";
      table = "gateway/media-token.json";
      json =
        Xynolog.Service_tables.Gateway_media_token.t_json
          Xynolog.Service_tables.Gateway_media_token.table;
      place = [ "claims"; "iss" ];
      filled =
        Xynolog.Service_texts.gateway_media_token_claims_iss ~domain:"{domain}";
    };
    {
      function_ = "gateway_media_token_claims_sub";
      table = "gateway/media-token.json";
      json =
        Xynolog.Service_tables.Gateway_media_token.t_json
          Xynolog.Service_tables.Gateway_media_token.table;
      place = [ "claims"; "sub" ];
      filled =
        Xynolog.Service_texts.gateway_media_token_claims_sub
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "gateway_media_token_claims_checksum";
      table = "gateway/media-token.json";
      json =
        Xynolog.Service_tables.Gateway_media_token.t_json
          Xynolog.Service_tables.Gateway_media_token.table;
      place = [ "claims"; "checksum" ];
      filled =
        Xynolog.Service_texts.gateway_media_token_claims_checksum
          ~checksum:"{checksum}";
    };
    {
      function_ = "gateway_messages_messages_no_credential";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "0"; "error" ];
      filled = Xynolog.Service_texts.gateway_messages_messages_no_credential ();
    };
    {
      function_ = "gateway_messages_messages_refused_token";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "1"; "error" ];
      filled = Xynolog.Service_texts.gateway_messages_messages_refused_token ();
    };
    {
      function_ = "gateway_messages_messages_refused_media_token";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "2"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_refused_media_token ();
    };
    {
      function_ = "gateway_messages_messages_refusal_rate";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "3"; "error" ];
      filled = Xynolog.Service_texts.gateway_messages_messages_refusal_rate ();
    };
    {
      function_ = "gateway_messages_messages_not_json";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "4"; "error" ];
      filled = Xynolog.Service_texts.gateway_messages_messages_not_json ();
    };
    {
      function_ = "gateway_messages_messages_no_idempotency_key";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "5"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_no_idempotency_key ();
    };
    {
      function_ = "gateway_messages_messages_idempotency_key_not_text";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "6"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_idempotency_key_not_text
          ();
    };
    {
      function_ = "gateway_messages_messages_idempotency_key_length";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "7"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_idempotency_key_length
          ~min_length:"{minLength}" ~max_length:"{maxLength}";
    };
    {
      function_ = "gateway_messages_messages_not_an_id";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "8"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_not_an_id ~name:"{name}";
    };
    {
      function_ = "gateway_messages_messages_unknown_channel";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "9"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_unknown_channel
          ~channel:"{channel}";
    };
    {
      function_ = "gateway_messages_messages_not_emitted";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "10"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_not_emitted
          ~channel:"{channel}";
    };
    {
      function_ = "gateway_messages_messages_emit_forbidden";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "11"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_emit_forbidden
          ~role:"{role}" ~channel:"{channel}";
    };
    {
      function_ = "gateway_messages_messages_invalid_payload";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "12"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_invalid_payload
          ~channel:"{channel}" ~problems:"{problems}";
    };
    {
      function_ = "gateway_messages_messages_correlation_without_client";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "13"; "error" ];
      filled =
        Xynolog.Service_texts
        .gateway_messages_messages_correlation_without_client
          ~channel:"{channel}";
    };
    {
      function_ = "gateway_messages_messages_no_subscription";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "14"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_no_subscription ();
    };
    {
      function_ = "gateway_messages_messages_duplicate_scope";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "15"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_duplicate_scope
          ~scope:"{scope}";
    };
    {
      function_ = "gateway_messages_messages_not_found";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "16"; "error" ];
      filled = Xynolog.Service_texts.gateway_messages_messages_not_found ();
    };
    {
      function_ = "gateway_messages_messages_resource_not_found";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "17"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_resource_not_found ();
    };
    {
      function_ = "gateway_messages_messages_conversation_not_found";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "18"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_conversation_not_found
          ();
    };
    {
      function_ = "gateway_messages_messages_run_not_found";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "19"; "error" ];
      filled = Xynolog.Service_texts.gateway_messages_messages_run_not_found ();
    };
    {
      function_ = "gateway_messages_messages_representation_not_found";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "20"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_representation_not_found
          ();
    };
    {
      function_ = "gateway_messages_messages_correlation_claimed";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "21"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_correlation_claimed
          ~correlation_id:"{correlationId}";
    };
    {
      function_ = "gateway_messages_messages_too_large";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "22"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_too_large
          ~max_body_bytes:"{maxBodyBytes}";
    };
    {
      function_ = "gateway_messages_messages_idempotency_key_reused";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "23"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_idempotency_key_reused
          ();
    };
    {
      function_ = "gateway_messages_messages_emit_rate";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "24"; "error" ];
      filled = Xynolog.Service_texts.gateway_messages_messages_emit_rate ();
    };
    {
      function_ = "gateway_messages_messages_unanswered_requests";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "25"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_unanswered_requests
          ~max:"{max}";
    };
    {
      function_ = "gateway_messages_messages_streams";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "26"; "error" ];
      filled = Xynolog.Service_texts.gateway_messages_messages_streams ();
    };
    {
      function_ = "gateway_messages_messages_internal";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "27"; "error" ];
      filled = Xynolog.Service_texts.gateway_messages_messages_internal ();
    };
    {
      function_ = "gateway_messages_messages_content_store_unavailable";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "28"; "error" ];
      filled =
        Xynolog.Service_texts
        .gateway_messages_messages_content_store_unavailable ();
    };
    {
      function_ = "gateway_messages_messages_plane_unavailable";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "29"; "error" ];
      filled =
        Xynolog.Service_texts.gateway_messages_messages_plane_unavailable ();
    };
    {
      function_ = "gateway_messages_messages_capacity";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "messages"; "30"; "error" ];
      filled = Xynolog.Service_texts.gateway_messages_messages_capacity ();
    };
    {
      function_ = "gateway_messages_failures_peer_unavailable";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "failures"; "0"; "message" ];
      filled =
        Xynolog.Service_texts.gateway_messages_failures_peer_unavailable
          ~channel:"{channel}";
    };
    {
      function_ = "gateway_messages_challenges_no_credential";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "challenges"; "noCredential" ];
      filled =
        Xynolog.Service_texts.gateway_messages_challenges_no_credential
          ~origin:"{origin}";
    };
    {
      function_ = "gateway_messages_challenges_refused";
      table = "gateway/messages.json";
      json =
        Xynolog.Service_tables.Gateway_messages.t_json
          Xynolog.Service_tables.Gateway_messages.table;
      place = [ "challenges"; "refused" ];
      filled =
        Xynolog.Service_texts.gateway_messages_challenges_refused
          ~origin:"{origin}";
    };
    {
      function_ = "librarian_messages_boot_graph_in_memory";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "boot"; "4"; "refusal" ];
      filled = Xynolog.Service_texts.librarian_messages_boot_graph_in_memory ();
    };
    {
      function_ = "librarian_messages_boot_vectors_in_memory";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "boot"; "5"; "refusal" ];
      filled =
        Xynolog.Service_texts.librarian_messages_boot_vectors_in_memory ();
    };
    {
      function_ = "librarian_messages_boot_settle_too_long";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "boot"; "6"; "refusal" ];
      filled =
        Xynolog.Service_texts.librarian_messages_boot_settle_too_long
          ~bound:"{bound}" ~graph_wait_ms:"{graphWaitMs}"
          ~held_job_stall_ms:"{heldJobStallMs}";
    };
    {
      function_ = "librarian_messages_boot_service_account_unset";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "boot"; "7"; "refusal" ];
      filled =
        Xynolog.Service_texts.librarian_messages_boot_service_account_unset
          ~variable:"{variable}";
    };
    {
      function_ = "librarian_messages_boot_secret_unset";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "boot"; "8"; "refusal" ];
      filled =
        Xynolog.Service_texts.librarian_messages_boot_secret_unset
          ~member:"{member}";
    };
    {
      function_ = "librarian_messages_boot_api_key_unnamed";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "boot"; "9"; "refusal" ];
      filled =
        Xynolog.Service_texts.librarian_messages_boot_api_key_unnamed
          ~actor:"{actor}" ~provider:"{provider}" ~refused:"{refused}";
    };
    {
      function_ = "librarian_messages_boot_catalogue_refused";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "boot"; "10"; "refusal" ];
      filled =
        Xynolog.Service_texts.librarian_messages_boot_catalogue_refused
          ~catalogue:"{catalogue}" ~actor:"{actor}" ~refused:"{refused}";
    };
    {
      function_ = "librarian_messages_boot_provider_unmade";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "boot"; "11"; "refusal" ];
      filled =
        Xynolog.Service_texts.librarian_messages_boot_provider_unmade
          ~actor:"{actor}" ~provider:"{provider}" ~refused:"{refused}";
    };
    {
      function_ = "librarian_messages_boot_schema_unheld";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "boot"; "12"; "refusal" ];
      filled =
        Xynolog.Service_texts.librarian_messages_boot_schema_unheld
          ~actor:"{actor}" ~model:"{model}" ~refused:"{refused}";
    };
    {
      function_ = "librarian_messages_failures_busy";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "failures"; "0"; "message" ];
      filled =
        Xynolog.Service_texts.librarian_messages_failures_busy
          ~waiting:"{waiting}" ~channel:"{channel}";
    };
    {
      function_ = "librarian_messages_logged_schema_unanswered_fields_actor";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "0"; "fields"; "actor" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_schema_unanswered_fields_actor
          ~actor:"{actor}";
    };
    {
      function_ = "librarian_messages_logged_schema_unanswered_fields_model";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "0"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_schema_unanswered_fields_model
          ~model:"{model}";
    };
    {
      function_ = "librarian_messages_logged_request_malformed_fields_channel";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "1"; "fields"; "channel" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_request_malformed_fields_channel
          ~channel:"{channel}";
    };
    {
      function_ = "librarian_messages_logged_request_malformed_fields_fault";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "1"; "fields"; "fault" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_request_malformed_fields_fault
          ~fault:"{fault}";
    };
    {
      function_ = "librarian_messages_logged_signal_malformed_fields_channel";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "2"; "fields"; "channel" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_signal_malformed_fields_channel
          ~channel:"{channel}";
    };
    {
      function_ = "librarian_messages_logged_signal_malformed_fields_fault";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "2"; "fields"; "fault" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_signal_malformed_fields_fault
          ~fault:"{fault}";
    };
    {
      function_ = "librarian_messages_logged_view_unread_fields_resource_id";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "3"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_view_unread_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "librarian_messages_logged_preview_unread_fields_resource_id";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "5"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_preview_unread_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "librarian_messages_logged_reply_unsent_fields_channel";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "6"; "fields"; "channel" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_reply_unsent_fields_channel
          ~channel:"{channel}";
    };
    {
      function_ = "librarian_messages_logged_failure_unsent_fields_channel";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "7"; "fields"; "channel" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_failure_unsent_fields_channel
          ~channel:"{channel}";
    };
    {
      function_ = "librarian_messages_logged_neighbours_from_views_fields_count";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "10"; "fields"; "count" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_neighbours_from_views_fields_count
          ~count:"{count}";
    };
    {
      function_ =
        "librarian_messages_logged_vector_hits_from_views_fields_count";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "11"; "fields"; "count" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_vector_hits_from_views_fields_count
          ~count:"{count}";
    };
    {
      function_ = "librarian_messages_logged_text_hits_from_views_fields_count";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "12"; "fields"; "count" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_text_hits_from_views_fields_count
          ~count:"{count}";
    };
    {
      function_ = "librarian_messages_logged_text_scores_fields_chunk_hits";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "13"; "fields"; "chunkHits" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_text_scores_fields_chunk_hits
          ~chunk_hits:"{chunkHits}";
    };
    {
      function_ = "librarian_messages_logged_text_scores_fields_resources";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "13"; "fields"; "resources" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_text_scores_fields_resources
          ~resources:"{resources}";
    };
    {
      function_ = "librarian_messages_logged_text_scores_fields_above_floor";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "13"; "fields"; "aboveFloor" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_text_scores_fields_above_floor
          ~above_floor:"{aboveFloor}";
    };
    {
      function_ = "librarian_messages_logged_text_scores_fields_below_floor";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "13"; "fields"; "belowFloor" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_text_scores_fields_below_floor
          ~below_floor:"{belowFloor}";
    };
    {
      function_ = "librarian_messages_logged_graph_behind_fields_resource_id";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "15"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_graph_behind_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "librarian_messages_logged_graph_behind_fields_last_sequence";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "15"; "fields"; "lastSequence" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_graph_behind_fields_last_sequence
          ~last_sequence:"{lastSequence}";
    };
    {
      function_ = "librarian_messages_logged_index_unsettled_fields_resource_id";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "16"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_index_unsettled_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "librarian_messages_logged_citations_sought_fields_resource_id";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "17"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_citations_sought_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "librarian_messages_logged_citations_sought_fields_motivation";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "17"; "fields"; "motivation" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_citations_sought_fields_motivation
          ~motivation:"{motivation}";
    };
    {
      function_ =
        "librarian_messages_logged_citing_from_view_fields_resource_id";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "18"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_citing_from_view_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "librarian_messages_logged_citing_undescribed_fields_resource_id";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "19"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_citing_undescribed_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "librarian_messages_logged_conversations_untitled_fields_resource_id";
      table = "librarian/messages.json";
      json =
        Xynolog.Service_tables.Librarian_messages.t_json
          Xynolog.Service_tables.Librarian_messages.table;
      place = [ "logged"; "20"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .librarian_messages_logged_conversations_untitled_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "service_environment_boot_refusals_line";
      table = "service-environment/boot-refusals.json";
      json =
        Xynolog.Service_tables.Service_environment_boot_refusals.t_json
          Xynolog.Service_tables.Service_environment_boot_refusals.table;
      place = [ "line" ];
      filled =
        Xynolog.Service_texts.service_environment_boot_refusals_line
          ~refusal:"{refusal}";
    };
    {
      function_ = "service_environment_boot_refusals_refusals_unnamed";
      table = "service-environment/boot-refusals.json";
      json =
        Xynolog.Service_tables.Service_environment_boot_refusals.t_json
          Xynolog.Service_tables.Service_environment_boot_refusals.table;
      place = [ "refusals"; "0"; "refusal" ];
      filled =
        Xynolog.Service_texts.service_environment_boot_refusals_refusals_unnamed
          ~service:"{service}";
    };
    {
      function_ = "service_environment_boot_refusals_refusals_unreadable";
      table = "service-environment/boot-refusals.json";
      json =
        Xynolog.Service_tables.Service_environment_boot_refusals.t_json
          Xynolog.Service_tables.Service_environment_boot_refusals.table;
      place = [ "refusals"; "1"; "refusal" ];
      filled =
        Xynolog.Service_texts
        .service_environment_boot_refusals_refusals_unreadable
          ~service:"{service}" ~path:"{path}" ~reason:"{reason}"
          ~schema:"{schema}";
    };
    {
      function_ = "service_environment_boot_refusals_refusals_not_json";
      table = "service-environment/boot-refusals.json";
      json =
        Xynolog.Service_tables.Service_environment_boot_refusals.t_json
          Xynolog.Service_tables.Service_environment_boot_refusals.table;
      place = [ "refusals"; "2"; "refusal" ];
      filled =
        Xynolog.Service_texts
        .service_environment_boot_refusals_refusals_not_json ~path:"{path}"
          ~reason:"{reason}";
    };
    {
      function_ = "service_environment_boot_refusals_refusals_invalid";
      table = "service-environment/boot-refusals.json";
      json =
        Xynolog.Service_tables.Service_environment_boot_refusals.t_json
          Xynolog.Service_tables.Service_environment_boot_refusals.table;
      place = [ "refusals"; "3"; "refusal" ];
      filled =
        Xynolog.Service_texts.service_environment_boot_refusals_refusals_invalid
          ~path:"{path}" ~service:"{service}" ~schema:"{schema}"
          ~fault:"{fault}";
    };
    {
      function_ =
        "service_environment_boot_refusals_refusals_no_service_account";
      table = "service-environment/boot-refusals.json";
      json =
        Xynolog.Service_tables.Service_environment_boot_refusals.t_json
          Xynolog.Service_tables.Service_environment_boot_refusals.table;
      place = [ "refusals"; "4"; "refusal" ];
      filled =
        Xynolog.Service_texts
        .service_environment_boot_refusals_refusals_no_service_account
          ~missing:"{missing}" ~service:"{service}";
    };
    {
      function_ = "service_environment_boot_refusals_refusals_unset";
      table = "service-environment/boot-refusals.json";
      json =
        Xynolog.Service_tables.Service_environment_boot_refusals.t_json
          Xynolog.Service_tables.Service_environment_boot_refusals.table;
      place = [ "refusals"; "5"; "refusal" ];
      filled =
        Xynolog.Service_texts.service_environment_boot_refusals_refusals_unset
          ~field:"{field}" ~name:"{name}";
    };
    {
      function_ = "service_telemetry_log_lines_logger_simple";
      table = "service-telemetry/log-lines.json";
      json =
        Xynolog.Service_tables.Service_telemetry_log_lines.t_json
          Xynolog.Service_tables.Service_telemetry_log_lines.table;
      place = [ "logger"; "simple" ];
      filled =
        Xynolog.Service_texts.service_telemetry_log_lines_logger_simple
          ~timestamp:"{timestamp}" ~level:"{LEVEL}" ~message:"{message}";
    };
    {
      function_ = "service_telemetry_log_lines_supervisor_line";
      table = "service-telemetry/log-lines.json";
      json =
        Xynolog.Service_tables.Service_telemetry_log_lines.t_json
          Xynolog.Service_tables.Service_telemetry_log_lines.table;
      place = [ "supervisor"; "line" ];
      filled =
        Xynolog.Service_texts.service_telemetry_log_lines_supervisor_line
          ~time:"{time}" ~name:"{name}" ~count:"{count}";
    };
    {
      function_ = "service_telemetry_log_lines_supervisor_counted";
      table = "service-telemetry/log-lines.json";
      json =
        Xynolog.Service_tables.Service_telemetry_log_lines.t_json
          Xynolog.Service_tables.Service_telemetry_log_lines.table;
      place = [ "supervisor"; "counted" ];
      filled =
        Xynolog.Service_texts.service_telemetry_log_lines_supervisor_counted
          ~name:"{name}";
    };
    {
      function_ = "service_telemetry_messages_logged_confirmed_fields_domain";
      table = "service-telemetry/messages.json";
      json =
        Xynolog.Service_tables.Service_telemetry_messages.t_json
          Xynolog.Service_tables.Service_telemetry_messages.table;
      place = [ "logged"; "0"; "fields"; "domain" ];
      filled =
        Xynolog.Service_texts
        .service_telemetry_messages_logged_confirmed_fields_domain
          ~domain:"{domain}";
    };
    {
      function_ = "service_telemetry_messages_logged_confirmed_fields_did";
      table = "service-telemetry/messages.json";
      json =
        Xynolog.Service_tables.Service_telemetry_messages.t_json
          Xynolog.Service_tables.Service_telemetry_messages.table;
      place = [ "logged"; "0"; "fields"; "did" ];
      filled =
        Xynolog.Service_texts
        .service_telemetry_messages_logged_confirmed_fields_did ~did:"{did}";
    };
    {
      function_ = "service_telemetry_telemetry_resource_service_name";
      table = "service-telemetry/telemetry.json";
      json =
        Xynolog.Service_tables.Service_telemetry_telemetry.t_json
          Xynolog.Service_tables.Service_telemetry_telemetry.table;
      place = [ "resource"; "0"; "default" ];
      filled =
        Xynolog.Service_texts.service_telemetry_telemetry_resource_service_name
          ~service:"{service}";
    };
    {
      function_ = "smelter_messages_logged_not_indexed_fields_resource_id";
      table = "smelter/messages.json";
      json =
        Xynolog.Service_tables.Smelter_messages.t_json
          Xynolog.Service_tables.Smelter_messages.table;
      place = [ "logged"; "0"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .smelter_messages_logged_not_indexed_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "smelter_messages_logged_not_indexed_fields_reason";
      table = "smelter/messages.json";
      json =
        Xynolog.Service_tables.Smelter_messages.t_json
          Xynolog.Service_tables.Smelter_messages.table;
      place = [ "logged"; "0"; "fields"; "reason" ];
      filled =
        Xynolog.Service_texts.smelter_messages_logged_not_indexed_fields_reason
          ~reason:"{reason}";
    };
    {
      function_ = "smelter_messages_logged_not_indexed_fields_content_type";
      table = "smelter/messages.json";
      json =
        Xynolog.Service_tables.Smelter_messages.t_json
          Xynolog.Service_tables.Smelter_messages.table;
      place = [ "logged"; "0"; "fields"; "contentType" ];
      filled =
        Xynolog.Service_texts
        .smelter_messages_logged_not_indexed_fields_content_type
          ~media_type:"{mediaType}";
    };
    {
      function_ = "smelter_messages_logged_not_indexed_fields_content_checksum";
      table = "smelter/messages.json";
      json =
        Xynolog.Service_tables.Smelter_messages.t_json
          Xynolog.Service_tables.Smelter_messages.table;
      place = [ "logged"; "0"; "fields"; "contentChecksum" ];
      filled =
        Xynolog.Service_texts
        .smelter_messages_logged_not_indexed_fields_content_checksum
          ~checksum:"{checksum}";
    };
    {
      function_ = "smelter_messages_logged_content_unread_fields_resource_id";
      table = "smelter/messages.json";
      json =
        Xynolog.Service_tables.Smelter_messages.t_json
          Xynolog.Service_tables.Smelter_messages.table;
      place = [ "logged"; "1"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .smelter_messages_logged_content_unread_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "smelter_messages_logged_event_failed_fields_resource_id";
      table = "smelter/messages.json";
      json =
        Xynolog.Service_tables.Smelter_messages.t_json
          Xynolog.Service_tables.Smelter_messages.table;
      place = [ "logged"; "2"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .smelter_messages_logged_event_failed_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "smelter_messages_logged_event_failed_fields_provider";
      table = "smelter/messages.json";
      json =
        Xynolog.Service_tables.Smelter_messages.t_json
          Xynolog.Service_tables.Smelter_messages.table;
      place = [ "logged"; "2"; "fields"; "provider" ];
      filled =
        Xynolog.Service_texts
        .smelter_messages_logged_event_failed_fields_provider
          ~provider:"{provider}";
    };
    {
      function_ = "smelter_messages_logged_event_failed_fields_model";
      table = "smelter/messages.json";
      json =
        Xynolog.Service_tables.Smelter_messages.t_json
          Xynolog.Service_tables.Smelter_messages.table;
      place = [ "logged"; "2"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts.smelter_messages_logged_event_failed_fields_model
          ~model:"{model}";
    };
    {
      function_ = "smelter_messages_logged_event_failed_fields_status";
      table = "smelter/messages.json";
      json =
        Xynolog.Service_tables.Smelter_messages.t_json
          Xynolog.Service_tables.Smelter_messages.table;
      place = [ "logged"; "2"; "fields"; "status" ];
      filled =
        Xynolog.Service_texts.smelter_messages_logged_event_failed_fields_status
          ~status:"{status}";
    };
    {
      function_ = "weaver_messages_logged_frame_unrecorded_fields_channel";
      table = "weaver/messages.json";
      json =
        Xynolog.Service_tables.Weaver_messages.t_json
          Xynolog.Service_tables.Weaver_messages.table;
      place = [ "logged"; "0"; "fields"; "channel" ];
      filled =
        Xynolog.Service_texts
        .weaver_messages_logged_frame_unrecorded_fields_channel
          ~channel:"{channel}";
    };
    {
      function_ =
        "weaver_messages_logged_divergent_missing_node_fields_resource_id";
      table = "weaver/messages.json";
      json =
        Xynolog.Service_tables.Weaver_messages.t_json
          Xynolog.Service_tables.Weaver_messages.table;
      place = [ "logged"; "1"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .weaver_messages_logged_divergent_missing_node_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "weaver_messages_logged_divergent_archived_mismatch_fields_resource_id";
      table = "weaver/messages.json";
      json =
        Xynolog.Service_tables.Weaver_messages.t_json
          Xynolog.Service_tables.Weaver_messages.table;
      place = [ "logged"; "2"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .weaver_messages_logged_divergent_archived_mismatch_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "weaver_messages_logged_divergent_entity_types_mismatch_fields_resource_id";
      table = "weaver/messages.json";
      json =
        Xynolog.Service_tables.Weaver_messages.t_json
          Xynolog.Service_tables.Weaver_messages.table;
      place = [ "logged"; "3"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .weaver_messages_logged_divergent_entity_types_mismatch_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "weaver_messages_logged_divergent_annotation_set_mismatch_fields_resource_id";
      table = "weaver/messages.json";
      json =
        Xynolog.Service_tables.Weaver_messages.t_json
          Xynolog.Service_tables.Weaver_messages.table;
      place = [ "logged"; "4"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .weaver_messages_logged_divergent_annotation_set_mismatch_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "weaver_messages_logged_divergent_annotation_creator_unrecorded_fields_resource_id";
      table = "weaver/messages.json";
      json =
        Xynolog.Service_tables.Weaver_messages.t_json
          Xynolog.Service_tables.Weaver_messages.table;
      place = [ "logged"; "5"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .weaver_messages_logged_divergent_annotation_creator_unrecorded_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "weaver_messages_logged_divergent_annotation_content_mismatch_fields_resource_id";
      table = "weaver/messages.json";
      json =
        Xynolog.Service_tables.Weaver_messages.t_json
          Xynolog.Service_tables.Weaver_messages.table;
      place = [ "logged"; "6"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .weaver_messages_logged_divergent_annotation_content_mismatch_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "weaver_messages_logged_divergent_missing_conversation_fields_conversation_id";
      table = "weaver/messages.json";
      json =
        Xynolog.Service_tables.Weaver_messages.t_json
          Xynolog.Service_tables.Weaver_messages.table;
      place = [ "logged"; "7"; "fields"; "conversationId" ];
      filled =
        Xynolog.Service_texts
        .weaver_messages_logged_divergent_missing_conversation_fields_conversation_id
          ~conversation_id:"{conversationId}";
    };
    {
      function_ =
        "weaver_messages_logged_divergent_conversation_turns_mismatch_fields_conversation_id";
      table = "weaver/messages.json";
      json =
        Xynolog.Service_tables.Weaver_messages.t_json
          Xynolog.Service_tables.Weaver_messages.table;
      place = [ "logged"; "8"; "fields"; "conversationId" ];
      filled =
        Xynolog.Service_texts
        .weaver_messages_logged_divergent_conversation_turns_mismatch_fields_conversation_id
          ~conversation_id:"{conversationId}";
    };
    {
      function_ =
        "weaver_messages_logged_divergent_conversation_given_mismatch_fields_conversation_id";
      table = "weaver/messages.json";
      json =
        Xynolog.Service_tables.Weaver_messages.t_json
          Xynolog.Service_tables.Weaver_messages.table;
      place = [ "logged"; "9"; "fields"; "conversationId" ];
      filled =
        Xynolog.Service_texts
        .weaver_messages_logged_divergent_conversation_given_mismatch_fields_conversation_id
          ~conversation_id:"{conversationId}";
    };
    {
      function_ = "weaver_messages_logged_rebuild_malformed_fields_error";
      table = "weaver/messages.json";
      json =
        Xynolog.Service_tables.Weaver_messages.t_json
          Xynolog.Service_tables.Weaver_messages.table;
      place = [ "logged"; "10"; "fields"; "error" ];
      filled =
        Xynolog.Service_texts
        .weaver_messages_logged_rebuild_malformed_fields_error ~fault:"{fault}";
    };
    {
      function_ = "worker_messages_boot_key_unset";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "boot"; "4"; "refusal" ];
      filled = Xynolog.Service_texts.worker_messages_boot_key_unset ();
    };
    {
      function_ = "worker_messages_boot_key_unreadable";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "boot"; "5"; "refusal" ];
      filled = Xynolog.Service_texts.worker_messages_boot_key_unreadable ();
    };
    {
      function_ = "worker_messages_boot_key_not_rsa";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "boot"; "6"; "refusal" ];
      filled = Xynolog.Service_texts.worker_messages_boot_key_not_rsa ();
    };
    {
      function_ = "worker_messages_boot_api_key_unset";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "boot"; "7"; "refusal" ];
      filled =
        Xynolog.Service_texts.worker_messages_boot_api_key_unset
          ~knowledge_base:"{knowledgeBase}" ~engine:"{engine}";
    };
    {
      function_ = "worker_messages_boot_api_key_unnamed";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "boot"; "8"; "refusal" ];
      filled =
        Xynolog.Service_texts.worker_messages_boot_api_key_unnamed
          ~knowledge_base:"{knowledgeBase}" ~engine:"{engine}"
          ~provider:"{provider}" ~refused:"{refused}";
    };
    {
      function_ = "worker_messages_boot_catalogue_refused";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "boot"; "9"; "refusal" ];
      filled =
        Xynolog.Service_texts.worker_messages_boot_catalogue_refused
          ~catalogue:"{catalogue}" ~knowledge_base:"{knowledgeBase}"
          ~engine:"{engine}" ~refused:"{refused}";
    };
    {
      function_ = "worker_messages_boot_provider_unmade";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "boot"; "10"; "refusal" ];
      filled =
        Xynolog.Service_texts.worker_messages_boot_provider_unmade
          ~knowledge_base:"{knowledgeBase}" ~engine:"{engine}"
          ~provider:"{provider}" ~refused:"{refused}";
    };
    {
      function_ = "worker_messages_boot_domain_twice";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "boot"; "11"; "refusal" ];
      filled =
        Xynolog.Service_texts.worker_messages_boot_domain_twice ~later:"{later}"
          ~earlier:"{earlier}";
    };
    {
      function_ = "worker_messages_boot_text_by_a_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "boot"; "12"; "refusal" ];
      filled =
        Xynolog.Service_texts.worker_messages_boot_text_by_a_model
          ~knowledge_base:"{knowledgeBase}" ~engine:"{engine}"
          ~filter:"{filter}";
    };
    {
      function_ = "worker_messages_boot_reader_unready";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "boot"; "13"; "refusal" ];
      filled =
        Xynolog.Service_texts.worker_messages_boot_reader_unready
          ~knowledge_base:"{knowledgeBase}" ~engine:"{engine}"
          ~program:"{program}" ~why:"{why}";
    };
    {
      function_ = "worker_messages_boot_none_admits";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "boot"; "14"; "refusal" ];
      filled = Xynolog.Service_texts.worker_messages_boot_none_admits ();
    };
    {
      function_ = "worker_messages_boot_cannot_listen";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "boot"; "15"; "refusal" ];
      filled =
        Xynolog.Service_texts.worker_messages_boot_cannot_listen ~port:"{port}"
          ~why:"{why}";
    };
    {
      function_ = "worker_messages_job_mark";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "job"; "mark" ];
      filled =
        Xynolog.Service_texts.worker_messages_job_mark
          ~motivation:"{motivation}";
    };
    {
      function_ = "worker_messages_job_yield";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "job"; "yield" ];
      filled =
        Xynolog.Service_texts.worker_messages_job_yield ~yields:"{yields}";
    };
    {
      function_ = "worker_messages_errors_unextractable";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "0"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_unextractable ~job:"{job}"
          ~resource_id:"{resourceId}" ~media_type:"{mediaType}";
    };
    {
      function_ = "worker_messages_errors_text_not_yet";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "1"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_text_not_yet ~job:"{job}"
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "worker_messages_errors_text_not_made";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "2"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_text_not_made ~job:"{job}"
          ~resource_id:"{resourceId}" ~why:"{why}";
    };
    {
      function_ = "worker_messages_errors_job_stalled";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "3"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_job_stalled
          ~minutes:"{minutes}";
    };
    {
      function_ = "worker_messages_errors_base_in_trouble";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "4"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_base_in_trouble
          ~why:"{why}";
    };
    {
      function_ = "worker_messages_errors_display_changed";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "5"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_display_changed
          ~job:"{job}" ~resource_id:"{resourceId}";
    };
    {
      function_ = "worker_messages_errors_reader_unstarted";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "6"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_reader_unstarted
          ~job:"{job}" ~resource_id:"{resourceId}" ~program:"{program}"
          ~why:"{why}";
    };
    {
      function_ = "worker_messages_errors_reader_ended_again";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "7"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_reader_ended_again
          ~job:"{job}" ~resource_id:"{resourceId}" ~program:"{program}"
          ~why:"{why}";
    };
    {
      function_ = "worker_messages_errors_document_overdue";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "8"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_document_overdue
          ~job:"{job}" ~resource_id:"{resourceId}" ~pages:"{pages}";
    };
    {
      function_ = "worker_messages_errors_not_served";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "9"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_not_served ~job:"{job}";
    };
    {
      function_ = "worker_messages_errors_no_processor";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "10"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_no_processor ~job:"{job}";
    };
    {
      function_ = "worker_messages_errors_window_too_small";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "11"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_window_too_small
          ~context_tokens:"{contextTokens}" ~scaffold_tokens:"{scaffoldTokens}"
          ~input_budget:"{inputBudget}";
    };
    {
      function_ = "worker_messages_errors_refused";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "12"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_refused ~called:"{called}"
          ~status:"{status}" ~message:"{message}";
    };
    {
      function_ = "worker_messages_errors_generation_unanswered";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "13"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_generation_unanswered
          ~model:"{model}" ~called:"{called}";
    };
    {
      function_ = "worker_messages_errors_generation_failed";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "14"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_generation_failed
          ~called:"{called}" ~code:"{code}" ~why:"{why}";
    };
    {
      function_ = "worker_messages_errors_unreadable";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "15"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_unreadable
          ~detail:"{detail}" ~stop_reason:"{stopReason}";
    };
    {
      function_ = "worker_messages_errors_wait_stated";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "16"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_wait_stated
          ~failure:"{failure}" ~said:"{said}";
    };
    {
      function_ = "worker_messages_errors_withheld";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "17"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_withheld ~reason:"{reason}"
          ~why:"{why}";
    };
    {
      function_ = "worker_messages_errors_no_structured_outputs";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "18"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_no_structured_outputs
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_errors_catalogue_no_structured_outputs";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "19"; "error" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_errors_catalogue_no_structured_outputs ~model:"{model}";
    };
    {
      function_ = "worker_messages_errors_limits_refused";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "20"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_limits_refused
          ~model:"{model}" ~source:"{source}" ~status:"{status}"
          ~message:"{message}";
    };
    {
      function_ = "worker_messages_errors_limits_unanswered";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "21"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_limits_unanswered
          ~model:"{model}" ~source:"{source}";
    };
    {
      function_ = "worker_messages_errors_limits_unstated";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "22"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_limits_unstated
          ~model:"{model}" ~source:"{source}";
    };
    {
      function_ = "worker_messages_errors_unsupported_output";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "23"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_unsupported_output
          ~media_type:"{mediaType}" ~generatable:"{generatable}";
    };
    {
      function_ = "worker_messages_errors_over_window";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "24"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_over_window
          ~prompt_tokens:"{promptTokens}" ~max_tokens:"{maxTokens}"
          ~model:"{model}" ~context_tokens:"{contextTokens}";
    };
    {
      function_ = "worker_messages_errors_pdf_cut_off";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "25"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_pdf_cut_off
          ~max_tokens:"{maxTokens}" ~said:"{said}";
    };
    {
      function_ = "worker_messages_errors_pdf_uncompiled";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "26"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_pdf_uncompiled
          ~said:"{said}";
    };
    {
      function_ = "worker_messages_errors_output_too_large";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "errors"; "27"; "error" ];
      filled =
        Xynolog.Service_texts.worker_messages_errors_output_too_large
          ~bytes:"{bytes}";
    };
    {
      function_ = "worker_messages_factory_key_required";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "factory"; "0"; "refused" ];
      filled =
        Xynolog.Service_texts.worker_messages_factory_key_required
          ~called:"{called}";
    };
    {
      function_ = "worker_messages_factory_catalogue_unreadable";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "factory"; "1"; "refused" ];
      filled =
        Xynolog.Service_texts.worker_messages_factory_catalogue_unreadable
          ~why:"{why}";
    };
    {
      function_ = "worker_messages_factory_catalogue_lacks_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "factory"; "2"; "refused" ];
      filled =
        Xynolog.Service_texts.worker_messages_factory_catalogue_lacks_model
          ~generated_at:"{generatedAt}" ~model:"{model}" ~provider:"{provider}";
    };
    {
      function_ = "worker_messages_factory_effort_unsendable";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "factory"; "3"; "refused" ];
      filled =
        Xynolog.Service_texts.worker_messages_factory_effort_unsendable
          ~effort:"{effort}" ~model:"{model}" ~called:"{called}";
    };
    {
      function_ = "worker_messages_factory_not_made";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "factory"; "4"; "refused" ];
      filled =
        Xynolog.Service_texts.worker_messages_factory_not_made
          ~provider:"{provider}";
    };
    {
      function_ = "worker_messages_factory_unready";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "factory"; "5"; "refused" ];
      filled =
        Xynolog.Service_texts.worker_messages_factory_unready ~called:"{called}"
          ~why:"{why}";
    };
    {
      function_ = "worker_messages_details_not_json";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "details"; "0"; "detail" ];
      filled = Xynolog.Service_texts.worker_messages_details_not_json ();
    };
    {
      function_ = "worker_messages_details_not_array";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "details"; "1"; "detail" ];
      filled =
        Xynolog.Service_texts.worker_messages_details_not_array ~kind:"{kind}";
    };
    {
      function_ = "worker_messages_details_empty";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "details"; "2"; "detail" ];
      filled = Xynolog.Service_texts.worker_messages_details_empty ();
    };
    {
      function_ = "worker_messages_details_not_an_object";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "details"; "3"; "detail" ];
      filled = Xynolog.Service_texts.worker_messages_details_not_an_object ();
    };
    {
      function_ = "worker_messages_details_several";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "details"; "4"; "detail" ];
      filled =
        Xynolog.Service_texts.worker_messages_details_several ~count:"{count}";
    };
    {
      function_ = "worker_messages_details_no_elements";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "details"; "5"; "detail" ];
      filled = Xynolog.Service_texts.worker_messages_details_no_elements ();
    };
    {
      function_ = "worker_messages_waits_seconds";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "waits"; "0"; "said" ];
      filled =
        Xynolog.Service_texts.worker_messages_waits_seconds ~seconds:"{seconds}";
    };
    {
      function_ = "worker_messages_waits_milliseconds";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "waits"; "1"; "said" ];
      filled =
        Xynolog.Service_texts.worker_messages_waits_milliseconds
          ~milliseconds:"{milliseconds}";
    };
    {
      function_ = "worker_messages_waits_delay";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "waits"; "2"; "said" ];
      filled =
        Xynolog.Service_texts.worker_messages_waits_delay ~delay:"{delay}";
    };
    {
      function_ = "worker_messages_said_limits_from_ollama";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "said"; "0"; "said" ];
      filled = Xynolog.Service_texts.worker_messages_said_limits_from_ollama ();
    };
    {
      function_ = "worker_messages_said_limits_from_anthropic";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "said"; "1"; "said" ];
      filled =
        Xynolog.Service_texts.worker_messages_said_limits_from_anthropic ();
    };
    {
      function_ = "worker_messages_said_limits_from_google";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "said"; "2"; "said" ];
      filled = Xynolog.Service_texts.worker_messages_said_limits_from_google ();
    };
    {
      function_ = "worker_messages_said_limits_from_together";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "said"; "3"; "said" ];
      filled =
        Xynolog.Service_texts.worker_messages_said_limits_from_together ();
    };
    {
      function_ = "worker_messages_said_compile_timed_out";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "said"; "4"; "said" ];
      filled =
        Xynolog.Service_texts.worker_messages_said_compile_timed_out
          ~seconds:"{seconds}";
    };
    {
      function_ = "worker_messages_said_compile_outgrew";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "said"; "5"; "said" ];
      filled = Xynolog.Service_texts.worker_messages_said_compile_outgrew ();
    };
    {
      function_ = "worker_messages_stop_details_category";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "stopDetails"; "0"; "said" ];
      filled =
        Xynolog.Service_texts.worker_messages_stop_details_category
          ~category:"{category}";
    };
    {
      function_ = "worker_messages_stop_details_prompt_blocked";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "stopDetails"; "1"; "said" ];
      filled =
        Xynolog.Service_texts.worker_messages_stop_details_prompt_blocked ();
    };
    {
      function_ = "worker_messages_stop_details_explanation";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "stopDetails"; "2"; "said" ];
      filled =
        Xynolog.Service_texts.worker_messages_stop_details_explanation
          ~explanation:"{explanation}";
    };
    {
      function_ = "worker_messages_logged_refused_fields_domain";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "0"; "fields"; "domain" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_refused_fields_domain
          ~domain:"{domain}";
    };
    {
      function_ = "worker_messages_logged_trouble_fields_domain";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "1"; "fields"; "domain" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_trouble_fields_domain
          ~domain:"{domain}";
    };
    {
      function_ = "worker_messages_logged_ollama_asked_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "2"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_ollama_asked_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_ollama_asked_fields_prompt_length";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "2"; "fields"; "promptLength" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_ollama_asked_fields_prompt_length
          ~prompt_length:"{promptLength}";
    };
    {
      function_ = "worker_messages_logged_ollama_asked_fields_max_tokens";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "2"; "fields"; "maxTokens" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_ollama_asked_fields_max_tokens
          ~max_tokens:"{maxTokens}";
    };
    {
      function_ = "worker_messages_logged_ollama_thinking_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "3"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_ollama_thinking_fields_model ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_ollama_thinking_fields_thinking_chars";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "3"; "fields"; "thinkingChars" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_ollama_thinking_fields_thinking_chars
          ~thinking_chars:"{thinkingChars}";
    };
    {
      function_ = "worker_messages_logged_ollama_empty_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "4"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_ollama_empty_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_ollama_empty_fields_stop_reason";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "4"; "fields"; "stopReason" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_ollama_empty_fields_stop_reason
          ~stop_reason:"{stopReason}";
    };
    {
      function_ = "worker_messages_logged_ollama_answered_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "5"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_ollama_answered_fields_model ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_ollama_answered_fields_text_length";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "5"; "fields"; "textLength" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_ollama_answered_fields_text_length
          ~text_length:"{textLength}";
    };
    {
      function_ = "worker_messages_logged_ollama_answered_fields_stop_reason";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "5"; "fields"; "stopReason" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_ollama_answered_fields_stop_reason
          ~stop_reason:"{stopReason}";
    };
    {
      function_ = "worker_messages_logged_asked_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "6"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_asked_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_asked_fields_prompt_length";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "6"; "fields"; "promptLength" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_asked_fields_prompt_length
          ~prompt_length:"{promptLength}";
    };
    {
      function_ = "worker_messages_logged_asked_fields_max_tokens";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "6"; "fields"; "maxTokens" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_asked_fields_max_tokens
          ~max_tokens:"{maxTokens}";
    };
    {
      function_ = "worker_messages_logged_asked_structured_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "7"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_asked_structured_fields_model ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_asked_structured_fields_prompt_length";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "7"; "fields"; "promptLength" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_asked_structured_fields_prompt_length
          ~prompt_length:"{promptLength}";
    };
    {
      function_ = "worker_messages_logged_asked_structured_fields_max_tokens";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "7"; "fields"; "maxTokens" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_asked_structured_fields_max_tokens
          ~max_tokens:"{maxTokens}";
    };
    {
      function_ = "worker_messages_logged_answered_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "8"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_answered_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_answered_fields_text_length";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "8"; "fields"; "textLength" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_answered_fields_text_length
          ~text_length:"{textLength}";
    };
    {
      function_ = "worker_messages_logged_answered_fields_stop_reason";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "8"; "fields"; "stopReason" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_answered_fields_stop_reason
          ~stop_reason:"{stopReason}";
    };
    {
      function_ = "worker_messages_logged_answered_structured_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "9"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_answered_structured_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_answered_structured_fields_items";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "9"; "fields"; "items" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_answered_structured_fields_items
          ~items:"{items}";
    };
    {
      function_ =
        "worker_messages_logged_answered_structured_fields_stop_reason";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "9"; "fields"; "stopReason" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_answered_structured_fields_stop_reason
          ~stop_reason:"{stopReason}";
    };
    {
      function_ = "worker_messages_logged_anthropic_empty_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "10"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_anthropic_empty_fields_model ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_anthropic_empty_fields_stop_reason";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "10"; "fields"; "stopReason" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_anthropic_empty_fields_stop_reason
          ~stop_reason:"{stopReason}";
    };
    {
      function_ = "worker_messages_logged_google_empty_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "11"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_google_empty_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_google_empty_fields_stop_reason";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "11"; "fields"; "stopReason" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_google_empty_fields_stop_reason
          ~stop_reason:"{stopReason}";
    };
    {
      function_ = "worker_messages_logged_openai_empty_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "12"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_openai_empty_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_openai_empty_fields_stop_reason";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "12"; "fields"; "stopReason" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_openai_empty_fields_stop_reason
          ~stop_reason:"{stopReason}";
    };
    {
      function_ = "worker_messages_logged_together_empty_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "13"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_together_empty_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_together_empty_fields_stop_reason";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "13"; "fields"; "stopReason" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_together_empty_fields_stop_reason
          ~stop_reason:"{stopReason}";
    };
    {
      function_ = "worker_messages_logged_together_thinking_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "14"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_together_thinking_fields_model ~model:"{model}";
    };
    {
      function_ =
        "worker_messages_logged_together_thinking_fields_thinking_chars";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "14"; "fields"; "thinkingChars" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_together_thinking_fields_thinking_chars
          ~thinking_chars:"{thinkingChars}";
    };
    {
      function_ = "worker_messages_logged_together_window_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "15"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_together_window_fields_model ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_together_window_fields_context_tokens";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "15"; "fields"; "contextTokens" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_together_window_fields_context_tokens
          ~context_tokens:"{contextTokens}";
    };
    {
      function_ = "worker_messages_logged_generation_refused_fields_provider";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "16"; "fields"; "provider" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_generation_refused_fields_provider
          ~provider:"{provider}";
    };
    {
      function_ = "worker_messages_logged_generation_refused_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "16"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_generation_refused_fields_model ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_generation_refused_fields_status";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "16"; "fields"; "status" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_generation_refused_fields_status
          ~status:"{status}";
    };
    {
      function_ = "worker_messages_logged_generation_refused_fields_said";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "16"; "fields"; "said" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_generation_refused_fields_said
          ~message:"{message}";
    };
    {
      function_ = "worker_messages_logged_generation_unanswered_fields_provider";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "17"; "fields"; "provider" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_generation_unanswered_fields_provider
          ~provider:"{provider}";
    };
    {
      function_ = "worker_messages_logged_generation_unanswered_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "17"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_generation_unanswered_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_generation_failed_fields_provider";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "18"; "fields"; "provider" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_generation_failed_fields_provider
          ~provider:"{provider}";
    };
    {
      function_ = "worker_messages_logged_generation_failed_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "18"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_generation_failed_fields_model ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_generation_failed_fields_code";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "18"; "fields"; "code" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_generation_failed_fields_code ~code:"{code}";
    };
    {
      function_ = "worker_messages_logged_not_an_object_fields_provider";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "19"; "fields"; "provider" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_not_an_object_fields_provider
          ~provider:"{provider}";
    };
    {
      function_ = "worker_messages_logged_not_an_object_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "19"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_not_an_object_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_several_fields_provider";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "20"; "fields"; "provider" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_several_fields_provider
          ~provider:"{provider}";
    };
    {
      function_ = "worker_messages_logged_several_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "20"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_several_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_several_fields_stop_reason";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "20"; "fields"; "stopReason" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_several_fields_stop_reason
          ~stop_reason:"{stopReason}";
    };
    {
      function_ = "worker_messages_logged_several_fields_answers";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "20"; "fields"; "answers" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_several_fields_answers
          ~count:"{count}";
    };
    {
      function_ = "worker_messages_logged_withheld_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "21"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_withheld_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_withheld_fields_stop_reason";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "21"; "fields"; "stopReason" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_withheld_fields_stop_reason
          ~reason:"{reason}";
    };
    {
      function_ = "worker_messages_logged_unreadable_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "22"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_unreadable_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_unreadable_fields_text_length";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "22"; "fields"; "textLength" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_unreadable_fields_text_length
          ~text_length:"{textLength}";
    };
    {
      function_ = "worker_messages_logged_unreadable_fields_stop_reason";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "22"; "fields"; "stopReason" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_unreadable_fields_stop_reason
          ~stop_reason:"{stopReason}";
    };
    {
      function_ = "worker_messages_logged_limits_unlearned_fields_engine";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "23"; "fields"; "engine" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_limits_unlearned_fields_engine
          ~provider:"{provider}" ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_limits_late_fields_engine";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "24"; "fields"; "engine" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_limits_late_fields_engine
          ~provider:"{provider}" ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_limits_late_fields_budget_ms";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "24"; "fields"; "budgetMs" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_limits_late_fields_budget_ms
          ~budget_ms:"{budgetMs}";
    };
    {
      function_ = "worker_messages_logged_limits_missed_fields_missed";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "25"; "fields"; "missed" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_limits_missed_fields_missed
          ~missed:"{missed}";
    };
    {
      function_ = "worker_messages_logged_limits_unsent_fields_operation";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "26"; "fields"; "operation" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_limits_unsent_fields_operation
          ~operation:"{operation}";
    };
    {
      function_ = "worker_messages_logged_pdf_repaired_fields_attempt";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "27"; "fields"; "attempt" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_pdf_repaired_fields_attempt
          ~attempt:"{attempt}";
    };
    {
      function_ = "worker_messages_logged_citations_unmarked_fields_citations";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "28"; "fields"; "citations" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_citations_unmarked_fields_citations
          ~citations:"{citations}";
    };
    {
      function_ =
        "worker_messages_logged_citation_unlanded_fields_cited_resource_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "29"; "fields"; "citedResourceId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_citation_unlanded_fields_cited_resource_id
          ~cited_resource_id:"{citedResourceId}";
    };
    {
      function_ = "worker_messages_logged_pdf_text_absent_fields_job_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "30"; "fields"; "jobId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_pdf_text_absent_fields_job_id ~job_id:"{jobId}";
    };
    {
      function_ = "worker_messages_logged_pdf_text_absent_fields_resource_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "30"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_pdf_text_absent_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "worker_messages_logged_pdf_text_absent_fields_citations";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "30"; "fields"; "citations" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_pdf_text_absent_fields_citations
          ~citations:"{citations}";
    };
    {
      function_ = "worker_messages_logged_reader_ended_fields_program";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "31"; "fields"; "program" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_reader_ended_fields_program
          ~program:"{program}";
    };
    {
      function_ = "worker_messages_logged_reader_ended_fields_job_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "31"; "fields"; "jobId" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_reader_ended_fields_job_id
          ~job_id:"{jobId}";
    };
    {
      function_ = "worker_messages_logged_reader_ended_fields_resource_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "31"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_reader_ended_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "worker_messages_logged_citation_unfound_fields_job_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "32"; "fields"; "jobId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_citation_unfound_fields_job_id ~job_id:"{jobId}";
    };
    {
      function_ = "worker_messages_logged_citation_unfound_fields_resource_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "32"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_citation_unfound_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "worker_messages_logged_citation_unfound_fields_cited_resource_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "32"; "fields"; "citedResourceId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_citation_unfound_fields_cited_resource_id
          ~cited_resource_id:"{citedResourceId}";
    };
    {
      function_ = "worker_messages_logged_citation_unfound_fields_landed_page";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "32"; "fields"; "landedPage" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_citation_unfound_fields_landed_page
          ~landed_page:"{landedPage}";
    };
    {
      function_ = "worker_messages_logged_claim_declined_fields_domain";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "33"; "fields"; "domain" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_claim_declined_fields_domain ~domain:"{domain}";
    };
    {
      function_ = "worker_messages_logged_cancel_requested_fields_job_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "34"; "fields"; "jobId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_cancel_requested_fields_job_id ~job_id:"{jobId}";
    };
    {
      function_ = "worker_messages_logged_job_failed_fields_job_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "35"; "fields"; "jobId" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_job_failed_fields_job_id
          ~job_id:"{jobId}";
    };
    {
      function_ = "worker_messages_logged_failure_unsent_fields_job_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "36"; "fields"; "jobId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_failure_unsent_fields_job_id ~job_id:"{jobId}";
    };
    {
      function_ =
        "worker_messages_logged_generation_out_of_time_fields_provider";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "37"; "fields"; "provider" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_generation_out_of_time_fields_provider
          ~provider:"{provider}";
    };
    {
      function_ = "worker_messages_logged_generation_out_of_time_fields_model";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "37"; "fields"; "model" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_generation_out_of_time_fields_model
          ~model:"{model}";
    };
    {
      function_ = "worker_messages_logged_generation_out_of_time_fields_label";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "37"; "fields"; "label" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_generation_out_of_time_fields_label
          ~provider:"{provider}" ~model:"{model}";
    };
    {
      function_ =
        "worker_messages_logged_generation_out_of_time_fields_bound_ms";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "37"; "fields"; "boundMs" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_generation_out_of_time_fields_bound_ms
          ~bound_ms:"{boundMs}";
    };
    {
      function_ = "worker_messages_logged_piece_halved_fields_depth";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "38"; "fields"; "depth" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_piece_halved_fields_depth
          ~depth:"{depth}";
    };
    {
      function_ = "worker_messages_logged_piece_halved_fields_piece_chars";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "38"; "fields"; "pieceChars" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_piece_halved_fields_piece_chars
          ~piece_chars:"{pieceChars}";
    };
    {
      function_ =
        "worker_messages_logged_piece_halved_fields_next_chunk_size_tokens";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "38"; "fields"; "nextChunkSizeTokens" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_piece_halved_fields_next_chunk_size_tokens
          ~size:"{size}";
    };
    {
      function_ = "worker_messages_logged_piece_asked_again_fields_piece_chars";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "39"; "fields"; "pieceChars" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_piece_asked_again_fields_piece_chars
          ~piece_chars:"{pieceChars}";
    };
    {
      function_ = "worker_messages_logged_piece_asked_again_fields_piece_tokens";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "39"; "fields"; "pieceTokens" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_piece_asked_again_fields_piece_tokens
          ~piece_tokens:"{pieceTokens}";
    };
    {
      function_ = "worker_messages_logged_piece_kept_fields_piece_chars";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "40"; "fields"; "pieceChars" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_piece_kept_fields_piece_chars
          ~piece_chars:"{pieceChars}";
    };
    {
      function_ = "worker_messages_logged_piece_kept_fields_piece_tokens";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "40"; "fields"; "pieceTokens" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_piece_kept_fields_piece_tokens
          ~piece_tokens:"{pieceTokens}";
    };
    {
      function_ = "worker_messages_logged_piece_kept_fields_salvaged";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "40"; "fields"; "salvaged" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_piece_kept_fields_salvaged
          ~mentions:"{mentions}";
    };
    {
      function_ = "worker_messages_logged_extraction_asked_fields_entity_types";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "41"; "fields"; "entityTypes" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extraction_asked_fields_entity_types
          ~entity_type:"{entityType}";
    };
    {
      function_ = "worker_messages_logged_extraction_asked_fields_chars";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "41"; "fields"; "chars" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extraction_asked_fields_chars
          ~text_length:"{textLength}";
    };
    {
      function_ =
        "worker_messages_logged_extraction_asked_fields_opening_chunk_size_tokens";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "41"; "fields"; "openingChunkSizeTokens" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extraction_asked_fields_opening_chunk_size_tokens
          ~size:"{size}";
    };
    {
      function_ =
        "worker_messages_logged_extraction_asked_fields_ceiling_chunk_size_tokens";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "41"; "fields"; "ceilingChunkSizeTokens" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extraction_asked_fields_ceiling_chunk_size_tokens
          ~ceiling:"{ceiling}";
    };
    {
      function_ = "worker_messages_logged_extraction_asked_fields_output_budget";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "41"; "fields"; "outputBudget" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extraction_asked_fields_output_budget
          ~output:"{output}";
    };
    {
      function_ = "worker_messages_logged_extraction_answered_fields_at";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "42"; "fields"; "at" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extraction_answered_fields_at ~at:"{at}";
    };
    {
      function_ =
        "worker_messages_logged_extraction_answered_fields_total_chars";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "42"; "fields"; "totalChars" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extraction_answered_fields_total_chars
          ~text_length:"{textLength}";
    };
    {
      function_ =
        "worker_messages_logged_extraction_answered_fields_chunk_size_tokens";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "42"; "fields"; "chunkSizeTokens" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extraction_answered_fields_chunk_size_tokens
          ~size:"{size}";
    };
    {
      function_ =
        "worker_messages_logged_extraction_answered_fields_piece_chars";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "42"; "fields"; "pieceChars" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extraction_answered_fields_piece_chars
          ~piece_chars:"{pieceChars}";
    };
    {
      function_ = "worker_messages_logged_extraction_answered_fields_items";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "42"; "fields"; "items" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extraction_answered_fields_items
          ~items:"{items}";
    };
    {
      function_ = "worker_messages_logged_count_failed_fields_piece_chars";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "43"; "fields"; "pieceChars" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_count_failed_fields_piece_chars
          ~piece_chars:"{pieceChars}";
    };
    {
      function_ = "worker_messages_logged_count_unanswered_fields_piece_chars";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "44"; "fields"; "pieceChars" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_count_unanswered_fields_piece_chars
          ~piece_chars:"{pieceChars}";
    };
    {
      function_ = "worker_messages_logged_count_unanswered_fields_stop_reason";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "44"; "fields"; "stopReason" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_count_unanswered_fields_stop_reason
          ~stop_reason:"{stopReason}";
    };
    {
      function_ = "worker_messages_logged_count_unanswered_fields_elements";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "44"; "fields"; "elements" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_count_unanswered_fields_elements
          ~elements:"{elements}";
    };
    {
      function_ = "worker_messages_logged_proposals_read_fields_motivation";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "45"; "fields"; "motivation" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_proposals_read_fields_motivation
          ~motivation:"{motivation}";
    };
    {
      function_ = "worker_messages_logged_proposals_read_fields_proposals";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "45"; "fields"; "proposals" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_proposals_read_fields_proposals
          ~proposals:"{proposals}";
    };
    {
      function_ = "worker_messages_logged_proposals_read_fields_elements";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "45"; "fields"; "elements" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_proposals_read_fields_elements
          ~elements:"{elements}";
    };
    {
      function_ = "worker_messages_logged_mention_of_another_type_fields_text";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "47"; "fields"; "text" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_mention_of_another_type_fields_text
          ~exact:"{exact}";
    };
    {
      function_ =
        "worker_messages_logged_mention_of_another_type_fields_entity_type";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "47"; "fields"; "entityType" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_mention_of_another_type_fields_entity_type
          ~entity_type:"{entityType}";
    };
    {
      function_ = "worker_messages_logged_mention_unfound_fields_text";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "48"; "fields"; "text" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_mention_unfound_fields_text
          ~exact:"{exact}";
    };
    {
      function_ = "worker_messages_logged_mention_unfound_fields_entity_type";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "48"; "fields"; "entityType" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_mention_unfound_fields_entity_type
          ~entity_type:"{entityType}";
    };
    {
      function_ = "worker_messages_logged_proposal_unfound_fields_motivation";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "49"; "fields"; "motivation" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_proposal_unfound_fields_motivation
          ~motivation:"{motivation}";
    };
    {
      function_ = "worker_messages_logged_proposal_unfound_fields_text";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "49"; "fields"; "text" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_proposal_unfound_fields_text ~exact:"{exact}";
    };
    {
      function_ = "worker_messages_logged_tag_unfound_fields_motivation";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "50"; "fields"; "motivation" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_tag_unfound_fields_motivation ();
    };
    {
      function_ = "worker_messages_logged_tag_unfound_fields_category";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "50"; "fields"; "category" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_tag_unfound_fields_category
          ~category:"{category}";
    };
    {
      function_ = "worker_messages_logged_tag_unfound_fields_text";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "50"; "fields"; "text" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_tag_unfound_fields_text
          ~exact:"{exact}";
    };
    {
      function_ = "worker_messages_logged_anchored_in_doubt_fields_label";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "51"; "fields"; "label" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_anchored_in_doubt_fields_label ~label:"{label}";
    };
    {
      function_ = "worker_messages_logged_anchored_in_doubt_fields_text";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "51"; "fields"; "text" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_anchored_in_doubt_fields_text ~exact:"{exact}";
    };
    {
      function_ =
        "worker_messages_logged_anchored_in_doubt_fields_anchor_method";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "51"; "fields"; "anchorMethod" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_anchored_in_doubt_fields_anchor_method
          ~anchor_method:"{anchorMethod}";
    };
    {
      function_ = "worker_messages_logged_task_unknown_fields_task";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "52"; "fields"; "task" ];
      filled =
        Xynolog.Service_texts.worker_messages_logged_task_unknown_fields_task
          ~task:"{task}";
    };
    {
      function_ = "worker_messages_logged_structure_unknown_fields_structure";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "53"; "fields"; "structure" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_structure_unknown_fields_structure
          ~structure:"{structure}";
    };
    {
      function_ = "worker_messages_logged_citation_unshown_fields_resource_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "54"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_citation_unshown_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "worker_messages_logged_citation_annotation_unshown_fields_resource_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "55"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_citation_annotation_unshown_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "worker_messages_logged_citation_annotation_unshown_fields_annotation_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "55"; "fields"; "annotationId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_citation_annotation_unshown_fields_annotation_id
          ~annotation_id:"{annotationId}";
    };
    {
      function_ = "worker_messages_logged_citation_unnamed_fields_resource_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "56"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_citation_unnamed_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ = "worker_messages_logged_citation_repeated_fields_resource_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "57"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_citation_repeated_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "worker_messages_logged_citation_passage_unread_fields_resource_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "58"; "fields"; "resourceId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_citation_passage_unread_fields_resource_id
          ~resource_id:"{resourceId}";
    };
    {
      function_ =
        "worker_messages_logged_citation_passage_unread_fields_annotation_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "58"; "fields"; "annotationId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_citation_passage_unread_fields_annotation_id
          ~annotation_id:"{annotationId}";
    };
    {
      function_ =
        "worker_messages_logged_extension_of_another_format_fields_job_id";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "59"; "fields"; "jobId" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extension_of_another_format_fields_job_id
          ~job_id:"{jobId}";
    };
    {
      function_ =
        "worker_messages_logged_extension_of_another_format_fields_storage_uri";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "59"; "fields"; "storageUri" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extension_of_another_format_fields_storage_uri
          ~storage_uri:"{storageUri}";
    };
    {
      function_ =
        "worker_messages_logged_extension_of_another_format_fields_format";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "59"; "fields"; "format" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extension_of_another_format_fields_format
          ~media_type:"{mediaType}";
    };
    {
      function_ =
        "worker_messages_logged_extension_of_another_format_fields_expected_extension";
      table = "worker/messages.json";
      json =
        Xynolog.Service_tables.Worker_messages.t_json
          Xynolog.Service_tables.Worker_messages.table;
      place = [ "logged"; "59"; "fields"; "expectedExtension" ];
      filled =
        Xynolog.Service_texts
        .worker_messages_logged_extension_of_another_format_fields_expected_extension
          ~extension:"{extension}";
    };
  ]

let numbered : numbered list =
  [
    {
      function_ = "archivist_layout_event_file_name";
      table = "archivist/layout.json";
      json =
        Xynolog.Service_tables.Archivist_layout.t_json
          Xynolog.Service_tables.Archivist_layout.table;
      place = [ "eventFile"; "name" ];
      number = "123456";
      filled =
        Xynolog.Service_texts.archivist_layout_event_file_name ~number:123456;
    };
  ]
