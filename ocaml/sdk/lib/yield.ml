module B = Bus_registry
module R = Records

let stall_deadline_ms max_tokens =
  let tokens =
    Option.value max_tokens
      ~default:Client_timing.generation_stall_assumed_tokens_count
  in
  max Client_timing.generation_stall_floor_ms
    (Client_timing.generation_stall_per_token_ms * tokens)

let follow client ?resource_id ?stall_ms params ~on_report ~on_failure ~on_close
    () =
  Delegation.start
    (Client_core.delegation client)
    ~command:
      (Delegation.command
         (YieldJobCreateCommand
            {
              field_user_id = None;
              field_roles = None;
              job_type = Yield;
              resource_id;
              params;
            }))
    ?stall_ms ~completion:Models.yield_job_complete_command
    ~on_report:
      (Delegation.reports R.Yield_job_complete_command.of_model on_report)
    ~on_failure ~on_close ()

let delegate client ?stall_deadline_ms:stall
    (params : R.Generation_job_params.t) =
  follow client
    ~stall_ms:
      (Option.value stall ~default:(stall_deadline_ms params.max_tokens))
    (GenerationJobParams params)

(* It has no stall deadline: a page that is read says nothing, and a scan's may
   take minutes. *)
let delegate_anchored_text client resource params =
  follow client
    ~resource_id:(Identifiers.Resource_id.to_string resource)
    (AnchoredTextJobParams params)

let resource client request ~on_progress =
  Upload.make (fun () ->
      Client_core.gateway Models.create_resource_response
        R.Create_resource_response.of_model (fun () ->
          Http_wire.put (Client_core.http client) request ~on_progress))

let representation client resource request ~on_progress =
  Upload.make (fun () ->
      Client_core.gateway Models.add_representation_response
        R.Add_representation_response.of_model (fun () ->
          Http_wire.put_representation (Client_core.http client) resource
            request ~on_progress))

let anchored_text client resource request ~on_progress =
  Upload.make (fun () ->
      Client_core.gateway Models.add_representation_response
        R.Add_representation_response.of_model (fun () ->
          Http_wire.put_anchored_text (Client_core.http client) resource request
            ~on_progress))

let message client conversation turn request ~on_progress =
  Upload.make (fun () ->
      Client_core.gateway Models.create_resource_response
        R.Create_resource_response.of_model (fun () ->
          Http_wire.put_message (Client_core.http client) conversation turn
            request ~on_progress))

let turn client ?prior_turn_id ?run_id ?instrument conversation turn resource =
  Client_core.answer client B.Operations.yield_add_turn
    (R.Yield_add_turn_command.to_json
       {
         field_user_id = None;
         instrument;
         conversation_id = Identifiers.Conversation_id.to_string conversation;
         turn_id = Identifiers.Turn_id.to_string turn;
         resource_id = Identifiers.Resource_id.to_string resource;
         prior_turn_id = Option.map Identifiers.Turn_id.to_string prior_turn_id;
         run_id = Option.map Identifiers.Run_id.to_string run_id;
       })
    Client_core.read_nothing

let given_text client request ~on_progress =
  Upload.make (fun () ->
      Client_core.gateway Models.create_resource_response
        R.Create_resource_response.of_model (fun () ->
          Http_wire.put_given_text (Client_core.http client) request
            ~on_progress))

let clone_token client resource =
  Client_core.answer client B.Operations.yield_clone_token_requested
    (R.Yield_clone_token_request.to_json
       { resource_id = Identifiers.Resource_id.to_string resource })
    (Client_core.read_member "response"
       (Client_core.read Models.clone_resource_with_token_response
          R.Clone_resource_with_token_response.of_model))

let from_token client token =
  Client_core.answer client B.Operations.yield_clone_resource_requested
    (R.Yield_clone_resource_request.to_json { token })
    (Client_core.read_member "response"
       (Client_core.read Models.get_resource_by_token_response (fun model ->
            (R.Get_resource_by_token_response.of_model model).source_resource)))

let create_from_token client (options : R.Create_from_token_options.t) =
  Result.bind (from_token client options.token) (fun descriptor ->
      Upload.await
        (resource client
           {
             name = options.name;
             file = Byte_source.byte_source_of options.content;
             format =
               Media_types.clone_format
                 (Resources.primary_media_type descriptor);
             storage_uri = options.storage_uri;
             language = None;
             representations = None;
             entity_types = None;
             source_annotation_id = None;
             source_resource_id = None;
             generation_prompt = None;
             originated_from = None;
             instrument = options.instrument;
             job_id = None;
             is_draft = None;
             clone_token = Some options.token;
             archive_original = options.archive_original;
           }
           ~on_progress:ignore))

let clone client = Client_core.send client B.Channels.yield_clone (`Assoc [])
