module B = Bus_registry
module R = Records

let resource_representation client ?checksum id =
  Client_core.content (fun () ->
      Http_wire.with_content (Client_core.http client) ~streaming:false
        ?checksum id (fun ~content_type body ->
          {
            R.Resource_representation.data =
              R.Binary.Binary
                (Eio.Buf_read.parse_exn ~max_size:max_int Eio.Buf_read.take_all
                   body);
            content_type;
          }))

let resource_content client id =
  Result.bind (resource_representation client id)
    (fun
      { R.Resource_representation.content_type; data = R.Binary.Binary data } ->
      match Text_encoding.decode ~content_type data with
      | Ok text -> Ok text
      | Error (Unsupported_media_type media_type) ->
          Request_outcome.unreadable ("text: its media type " ^ media_type)
      | Error (Unsupported_charset charset) ->
          Request_outcome.unreadable ("text: its charset " ^ charset))

let resource_representation_stream client ?checksum id read =
  Client_core.content (fun () ->
      Http_wire.with_content (Client_core.http client) ~streaming:true ?checksum
        id (fun ~content_type stream ->
          read { R.Resource_representation_stream.stream; content_type }))

let resource_graph client id =
  Client_core.gateway Models.get_resource_response
    R.Get_resource_response.of_model (fun () ->
      Http_wire.graph (Client_core.http client) id)

(* The file may be written over between the description and the read. What is
   there now is what a new description names, so it is asked for once more. *)
let resource_anchored_text client id =
  let described () =
    Client_core.answer client B.Operations.browse_resource_requested
      (R.Browse_resource_request.to_json
         { resource_id = Identifiers.Resource_id.to_string id })
      (Client_core.read Models.browse_resource_result (fun model ->
           (R.Browse_resource_result.of_model model).response.resource))
  in
  let rec from_description ~again =
    Result.bind (described ()) (fun resource ->
        match Resources.anchored_text_checksum resource with
        | Error absent -> Ok (R.Anchored_text_answer.AnchoredTextAbsent absent)
        | Ok checksum -> (
            match resource_representation client ~checksum id with
            | Error { code = `Transport Error_codes.Transport.Not_found; _ }
              when not again ->
                from_description ~again:true
            | Error failure -> Error failure
            | Ok { data = R.Binary.Binary data; _ } ->
                if Digestif.SHA256.(to_hex (digest_string data)) = checksum then
                  Resources.unpack_anchored_text data
                  |> Result.map (function
                    | R.Extraction_outcome.ExtractedText text ->
                        R.Anchored_text_answer.ExtractedText text
                    | ExtractionDeclined declined -> ExtractionDeclined declined)
                else if again then
                  Error
                    {
                      Request_failure.code =
                        `Transport Error_codes.Transport.Error;
                      message =
                        Printf.sprintf
                          "The file read as %s's anchored text is not the one \
                           of checksum %s"
                          (Identifiers.Resource_id.to_string id)
                          checksum;
                      status = None;
                      cause = None;
                    }
                else from_description ~again:true))
  in
  from_description ~again:false

let resource_events client resource =
  Client_core.answer client B.Operations.browse_events_requested
    (R.Browse_events_request.to_json
       {
         resource_id = Identifiers.Resource_id.to_string resource;
         type_ = None;
         user_id = None;
         limit = None;
       })
    (Client_core.read Models.browse_events_result (fun model ->
         (R.Browse_events_result.of_model model).response.events))

let annotation_history client resource annotation =
  Client_core.answer client B.Operations.browse_annotation_history_requested
    (R.Browse_annotation_history_request.to_json
       {
         resource_id = Identifiers.Resource_id.to_string resource;
         annotation_id = Identifiers.Annotation_id.to_string annotation;
       })
    (Client_core.read Models.browse_annotation_history_result (fun model ->
         (R.Browse_annotation_history_result.of_model model).response))

let files client ?dir_path ?sort () =
  Client_core.answer client B.Operations.browse_directory_requested
    (R.Browse_directory_request.to_json
       {
         path =
           Option.value dir_path ~default:Option_defaults.browse_files_dir_path;
         sort =
           (match sort with
           | Some _ -> sort
           | None ->
               R.Browse_directory_request.Sort.of_string
                 Option_defaults.browse_files_sort);
       })
    (Client_core.read Models.browse_directory_result (fun model ->
         (R.Browse_directory_result.of_model model).response))

let kb client =
  Client_core.answer client B.Operations.browse_kb_requested (`Assoc [])
    (Client_core.read Models.browse_kb_result (fun model ->
         (R.Browse_kb_result.of_model model).response))

(* Everybody the knowledge base knows by name, or those of [dids]: whom a job
   can be asked of, and who somebody is that a job or an event names. *)
let profiles client ?dids () =
  Client_core.answer client B.Operations.browse_profiles_requested
    (R.Browse_profiles_request.to_json { dids })
    (Client_core.read Models.browse_profiles_result (fun model ->
         (R.Browse_profiles_result.of_model model).response.profiles))

let click client ?anchor_rect annotation =
  Client_core.send client B.Channels.browse_click
    (R.Browse_click_event.to_json
       {
         annotation_id = Identifiers.Annotation_id.to_string annotation;
         anchor_rect;
       })

let open_resource client resource =
  Client_core.send client B.Channels.browse_resource_open
    (R.Browse_resource_open_event.to_json
       { resource_id = Identifiers.Resource_id.to_string resource })

let resource_viewed client resource =
  Client_core.signal client B.Channels.browse_resource_viewed
    (Client_core.held B.Channels.browse_resource_viewed
       (R.Browse_resource_viewed_event.to_json
          { resource_id = Identifiers.Resource_id.to_string resource }))

let of_resource client name resource read =
  Client_core.query client
    (name, Some (Identifiers.Resource_id.to_string resource), None)
    read

let resource client id =
  of_resource client Live_facts.Query.resource id
    (Client_core.read Models.resource_descriptor R.Resource_descriptor.of_model)

let annotations client id =
  of_resource client Live_facts.Query.annotations id
    (Client_core.read_list
       (Client_core.read Models.annotation R.Annotation.of_model))

let events client id =
  of_resource client Live_facts.Query.events id
    (Client_core.read_list
       (Client_core.read Models.attributed_event R.Attributed_event.of_model))

let annotation client resource annotation =
  Client_core.query client
    ( Live_facts.Query.annotation,
      Some (Identifiers.Resource_id.to_string resource),
      Some (Identifiers.Annotation_id.to_string annotation) )
    (Client_core.read Models.annotation R.Annotation.of_model)

let resources client ?(filters : R.Browse_resources_request.t option) () =
  Client_core.query client
    ( Live_facts.Query.resources,
      None,
      Some
        (Yojson.Raw.to_string
           (R.Browse_resources_request.to_json
              (Option.value filters
                 ~default:
                   {
                     archived = None;
                     entity_type = None;
                     made_for_conversation = None;
                     offset = None;
                     limit = None;
                   }))) )
    (Client_core.read Models.list_resources_response
       R.List_resources_response.of_model)

let conversations client ?(filters : R.Browse_conversations_request.t option) ()
    =
  Client_core.query client
    ( Live_facts.Query.conversations,
      None,
      Some
        (Yojson.Raw.to_string
           (R.Browse_conversations_request.to_json
              (Option.value filters
                 ~default:
                   { conversation_ids = None; offset = None; limit = None })))
    )
    (Client_core.read Models.list_conversations_response
       R.List_conversations_response.of_model)

let conversation client id =
  Client_core.query client
    ( Live_facts.Query.conversation,
      Some (Identifiers.Conversation_id.to_string id),
      None )
    (Client_core.read Models.conversation R.Conversation.of_model)

let conversation_run client id run =
  Client_core.query client
    ( Live_facts.Query.conversation_run,
      Some (Identifiers.Conversation_id.to_string id),
      Some (Identifiers.Run_id.to_string run) )
    (Client_core.read Models.conversation_run_detail
       R.Conversation_run_detail.of_model)

let entity_types client =
  Client_core.query client
    (Live_facts.Query.entity_types, None, None)
    (Client_core.read_list Client_core.read_text)

let tag_schemas client =
  Client_core.query client
    (Live_facts.Query.tag_schemas, None, None)
    (Client_core.read_list
       (Client_core.read Models.tag_schema R.Tag_schema.of_model))

let engines client =
  Client_core.query client
    (Live_facts.Query.engines, None, None)
    (Client_core.read_json
       (Models.name Models.engines_with_limits)
       R.Engines_with_limits.of_json)
