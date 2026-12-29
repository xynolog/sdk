(* Generated from protocol/specs/src/client/surface.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/namespace_types.ml) *)

open Records

module type Frame = sig
  val add_entity_type :
    Client_core.t ->
    ?instrument:Instrument.t list ->
    string ->
    (bool, Request_failure.t) result

  val add_entity_types :
    Client_core.t ->
    ?instrument:Instrument.t list ->
    string list ->
    (string list, Request_failure.t) result

  val add_tag_schema :
    Client_core.t ->
    ?instrument:Instrument.t list ->
    Tag_schema.t ->
    (bool, Request_failure.t) result
end

module type Browse = sig
  val resource :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    Resource_descriptor.t Client_core.query

  val resources :
    Client_core.t ->
    ?filters:Browse_resources_request.t ->
    unit ->
    List_resources_response.t Client_core.query

  val annotations :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    Annotation.t list Client_core.query

  val annotation :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    Identifiers.Annotation_id.t ->
    Annotation.t Client_core.query

  val conversations :
    Client_core.t ->
    ?filters:Browse_conversations_request.t ->
    unit ->
    List_conversations_response.t Client_core.query

  val conversation :
    Client_core.t ->
    Identifiers.Conversation_id.t ->
    Conversation.t Client_core.query

  val conversation_run :
    Client_core.t ->
    Identifiers.Conversation_id.t ->
    Identifiers.Run_id.t ->
    Conversation_run_detail.t Client_core.query

  val entity_types : Client_core.t -> string list Client_core.query
  val tag_schemas : Client_core.t -> Tag_schema.t list Client_core.query
  val engines : Client_core.t -> Engines_with_limits.t Client_core.query

  val profiles :
    Client_core.t ->
    ?dids:string list ->
    unit ->
    (Agent.t list, Request_failure.t) result

  val events :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    Attributed_event.t list Client_core.query

  val resource_content :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    (string, Request_failure.t) result

  val resource_graph :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    (Get_resource_response.t, Request_failure.t) result

  val resource_anchored_text :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    (Anchored_text_answer.t, Request_failure.t) result

  val resource_representation :
    Client_core.t ->
    ?checksum:string ->
    Identifiers.Resource_id.t ->
    (Resource_representation.t, Request_failure.t) result

  val resource_representation_stream :
    Client_core.t ->
    ?checksum:string ->
    Identifiers.Resource_id.t ->
    (Resource_representation_stream.t -> 'a) ->
    ('a, Request_failure.t) result

  val resource_events :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    (Attributed_event.t list, Request_failure.t) result

  val annotation_history :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    Identifiers.Annotation_id.t ->
    (Get_annotation_history_response.t, Request_failure.t) result

  val files :
    Client_core.t ->
    ?dir_path:string ->
    ?sort:Browse_directory_request.Sort.t ->
    unit ->
    (Browse_directory_result_response.t, Request_failure.t) result

  val kb : Client_core.t -> (Kb_description.t, Request_failure.t) result

  val click :
    Client_core.t ->
    ?anchor_rect:Anchor_rect.t ->
    Identifiers.Annotation_id.t ->
    unit

  val open_resource : Client_core.t -> Identifiers.Resource_id.t -> unit
  val resource_viewed : Client_core.t -> Identifiers.Resource_id.t -> unit
end

module type Mark = sig
  val annotation :
    Client_core.t ->
    ?instrument:Instrument.t list ->
    Mark_annotation_request.t ->
    (Mark_create_ok_response.t, Request_failure.t) result

  val delete :
    Client_core.t ->
    ?instrument:Instrument.t list ->
    Identifiers.Resource_id.t ->
    Identifiers.Annotation_id.t ->
    (unit, Request_failure.t) result

  val archive :
    Client_core.t ->
    ?instrument:Instrument.t list ->
    Identifiers.Resource_id.t ->
    (unit, Request_failure.t) result

  val unarchive :
    Client_core.t ->
    ?instrument:Instrument.t list ->
    Identifiers.Resource_id.t ->
    (unit, Request_failure.t) result

  val update_entity_types :
    Client_core.t ->
    ?instrument:Instrument.t list ->
    Identifiers.Resource_id.t ->
    current:string list ->
    updated:string list ->
    (unit, Request_failure.t) result

  val name_conversation :
    Client_core.t ->
    ?instrument:Instrument.t list ->
    Identifiers.Conversation_id.t ->
    string ->
    (unit, Request_failure.t) result

  val delegate :
    Client_core.t ->
    ?asked_of:Identifiers.User_id.t ->
    Identifiers.Resource_id.t ->
    Mark_job_params.t ->
    on_report:(Job.t -> unit) ->
    on_failure:(Delegation.failure -> unit) ->
    on_close:(unit -> unit) ->
    unit ->
    Delegation.release

  val request :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    Annotation_selector.t ->
    Enums.Motivation.t ->
    unit

  val submit : Client_core.t -> Mark_submit_event.t -> unit
  val report_delete_error : Client_core.t -> Resource_error_event.t -> unit
end

module type Bind = sig
  val body :
    Client_core.t ->
    ?instrument:Instrument.t list ->
    Identifiers.Resource_id.t ->
    Identifiers.Annotation_id.t ->
    Bind_body_operation.t list ->
    (unit, Request_failure.t) result

  val initiate : Client_core.t -> Bind_initiate_command.t -> unit
  val report_body_error : Client_core.t -> Resource_error_event.t -> unit
end

module type Gather = sig
  val annotation :
    Client_core.t ->
    ?options:Gather_annotation_options.t ->
    Identifiers.Resource_id.t ->
    Identifiers.Annotation_id.t ->
    (Gather_annotation_complete.t, Request_failure.t) result Running.t

  val resource :
    Client_core.t ->
    ?options:Gather_resource_options.t ->
    Identifiers.Resource_id.t ->
    (Gathered_context.t, Request_failure.t) result

  val referenced_by :
    Client_core.t ->
    ?filters:Referenced_by_filters.t ->
    Identifiers.Resource_id.t ->
    Get_referenced_by_response.t Client_core.query
end

module type Match = sig
  val search :
    Client_core.t ->
    ?options:Match_search_options.t ->
    Identifiers.Resource_id.t ->
    Identifiers.Annotation_id.t ->
    Gathered_context.t ->
    (Match_search_result.t, Request_failure.t) result Running.t

  val request_search : Client_core.t -> Match_search_request.t -> string -> unit

  val resources :
    Client_core.t ->
    ?filters:Resource_search_filters.t ->
    string ->
    Match_resources_response.t Client_core.query
end

module type Yield = sig
  val resource :
    Client_core.t ->
    Put_binary_request.t ->
    on_progress:(Upload_progress.t -> unit) ->
    Create_resource_response.t Upload.t

  val representation :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    Put_representation_request.t ->
    on_progress:(Upload_progress.t -> unit) ->
    Add_representation_response.t Upload.t

  val anchored_text :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    Put_anchored_text_request.t ->
    on_progress:(Upload_progress.t -> unit) ->
    Add_representation_response.t Upload.t

  val message :
    Client_core.t ->
    Identifiers.Conversation_id.t ->
    Identifiers.Turn_id.t ->
    Put_message_request.t ->
    on_progress:(Upload_progress.t -> unit) ->
    Create_resource_response.t Upload.t

  val turn :
    Client_core.t ->
    ?prior_turn_id:Identifiers.Turn_id.t ->
    ?run_id:Identifiers.Run_id.t ->
    ?instrument:Instrument.t list ->
    Identifiers.Conversation_id.t ->
    Identifiers.Turn_id.t ->
    Identifiers.Resource_id.t ->
    (unit, Request_failure.t) result

  val given_text :
    Client_core.t ->
    Put_given_text_request.t ->
    on_progress:(Upload_progress.t -> unit) ->
    Create_resource_response.t Upload.t

  val delegate :
    Client_core.t ->
    ?asked_of:Identifiers.User_id.t ->
    Generation_job_params.t ->
    on_report:(Job.t -> unit) ->
    on_failure:(Delegation.failure -> unit) ->
    on_close:(unit -> unit) ->
    unit ->
    Delegation.release

  val delegate_anchored_text :
    Client_core.t ->
    ?asked_of:Identifiers.User_id.t ->
    Identifiers.Resource_id.t ->
    Anchored_text_job_params.t ->
    on_report:(Job.t -> unit) ->
    on_failure:(Delegation.failure -> unit) ->
    on_close:(unit -> unit) ->
    unit ->
    Delegation.release

  val clone_token :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    (Clone_resource_with_token_response.t, Request_failure.t) result

  val from_token :
    Client_core.t -> string -> (Resource_descriptor.t, Request_failure.t) result

  val create_from_token :
    Client_core.t ->
    Create_from_token_options.t ->
    (Create_resource_response.t, Request_failure.t) result

  val clone : Client_core.t -> unit
end

module type Beckon = sig
  val attention :
    Client_core.t ->
    ?annotation_id:Identifiers.Annotation_id.t ->
    Identifiers.Resource_id.t ->
    (int option, Request_failure.t) result

  val click :
    Client_core.t ->
    Identifiers.Annotation_id.t ->
    (int option, Request_failure.t) result

  val open_resource :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    (int option, Request_failure.t) result

  val sparkle_all :
    Client_core.t ->
    Identifiers.Annotation_id.t ->
    (int option, Request_failure.t) result

  val hover : Client_core.t -> Identifiers.Annotation_id.t option -> unit
  val sparkle : Client_core.t -> Identifiers.Annotation_id.t -> unit
end

module type Job = sig
  val announce :
    Client_core.t -> (Job_announcement.t -> unit) -> Client_core.unsubscribe

  val status :
    Client_core.t -> Identifiers.Job_id.t -> (Job.t, Request_failure.t) result

  val list :
    Client_core.t ->
    Job_list_request.t ->
    (Job_list_response.t, Request_failure.t) result

  val create :
    Client_core.t ->
    ?asked_of:Identifiers.User_id.t ->
    Job_description.t ->
    (Job.t, Request_failure.t) result

  val take :
    Client_core.t ->
    ?instrument:Instrument.t list ->
    Job.t ->
    (Job_take_reply.t, Request_failure.t) result

  val complete :
    Client_core.t ->
    ?result:Job_result.t ->
    ?instrument:Instrument.t list ->
    Job_running.t ->
    (Job_reply.t, Request_failure.t) result

  val release :
    Client_core.t ->
    ?reached:Job_reached.t ->
    ?instrument:Instrument.t list ->
    Job_running.t ->
    (Job_reply.t, Request_failure.t) result

  val cancel :
    Client_core.t ->
    ?instrument:Instrument.t list ->
    Identifiers.Job_id.t ->
    (Job_reply.t, Request_failure.t) result

  val workers :
    Client_core.t -> (Job_workers_of_account.t list, Request_failure.t) result

  val claim : Client_core.t -> ?options:Claim_options.t -> Worker.t -> Claims.t
end

module type Conversation = sig
  val start_run :
    Client_core.t ->
    ?calls_shown_from_turn_id:Identifiers.Turn_id.t ->
    ?instrument:Instrument.t list ->
    Identifiers.Conversation_id.t ->
    Identifiers.Run_id.t ->
    answers_turn_id:Identifiers.Turn_id.t ->
    shown_from_turn_id:Identifiers.Turn_id.t ->
    string list ->
    (unit, Request_failure.t) result

  val call_tools :
    Client_core.t ->
    ?said:string ->
    ?instrument:Instrument.t list ->
    Identifiers.Conversation_id.t ->
    Identifiers.Run_id.t ->
    Tool_call.t list ->
    (unit, Request_failure.t) result

  val return_tool :
    Client_core.t ->
    ?instrument:Instrument.t list ->
    Identifiers.Conversation_id.t ->
    Identifiers.Run_id.t ->
    Identifiers.Call_id.t ->
    Enums.Tool_call_outcome.t ->
    string ->
    (unit, Request_failure.t) result

  val end_run :
    Client_core.t ->
    ?reason:string ->
    ?instrument:Instrument.t list ->
    Identifiers.Conversation_id.t ->
    Identifiers.Run_id.t ->
    Enums.Run_end.t ->
    (unit, Request_failure.t) result
end

module type Auth = sig
  val me : Client_core.t -> (User_response.t, Request_failure.t) result

  val media_url :
    Client_core.t ->
    Identifiers.Resource_id.t ->
    string ->
    (Media_url.t, Request_failure.t) result

  val protected_resource_metadata :
    Client_core.t -> (Protected_resource_metadata.t, Request_failure.t) result
end

module type System = sig
  val health_check :
    Client_core.t -> (Health_response.t, Request_failure.t) result

  val status : Client_core.t -> (Status_response.t, Request_failure.t) result
end
