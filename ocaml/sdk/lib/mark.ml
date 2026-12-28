module B = Bus_registry
module R = Records

let annotation client ?instrument (input : R.Mark_annotation_request.t) =
  let target = R.Annotation_target.of_model input.target in
  Client_core.answer client B.Operations.mark_create_request
    (R.Mark_create_request.to_json
       {
         resource_id = target.source;
         request =
           {
             motivation = input.motivation;
             target;
             body = Option.map R.Annotation_bodies.of_model input.body;
           };
         instrument;
         job_id = Option.map Identifiers.Job_id.to_string input.job_id;
         attempt = input.attempt;
       })
    (Client_core.read Models.mark_create_ok (fun model ->
         (R.Mark_create_ok.of_model model).response))

let delete client ?instrument resource annotation =
  Client_core.answer client B.Operations.mark_delete
    (R.Mark_delete_command.to_json
       {
         field_user_id = None;
         instrument;
         annotation_id = Identifiers.Annotation_id.to_string annotation;
         resource_id = Some (Identifiers.Resource_id.to_string resource);
       })
    Client_core.read_nothing

let archive client ?instrument resource =
  Client_core.answer client B.Operations.mark_archive
    (R.Mark_archive_command.to_json
       {
         field_user_id = None;
         instrument;
         resource_id = Identifiers.Resource_id.to_string resource;
       })
    Client_core.read_nothing

let unarchive client ?instrument resource =
  Client_core.answer client B.Operations.mark_unarchive
    (R.Mark_unarchive_command.to_json
       {
         field_user_id = None;
         instrument;
         resource_id = Identifiers.Resource_id.to_string resource;
       })
    Client_core.read_nothing

let update_entity_types client ?instrument resource ~current ~updated =
  Client_core.answer client B.Operations.mark_update_entity_types
    (R.Mark_update_entity_types_command.to_json
       {
         resource_id = Identifiers.Resource_id.to_string resource;
         field_user_id = None;
         instrument;
         current_entity_types = current;
         updated_entity_types = updated;
       })
    Client_core.read_nothing

let name_conversation client ?instrument conversation name =
  Client_core.answer client B.Operations.mark_name_conversation
    (R.Mark_name_conversation_command.to_json
       {
         field_user_id = None;
         instrument;
         conversation_id = Identifiers.Conversation_id.to_string conversation;
         name;
       })
    Client_core.read_nothing

let delegate client ?asked_of resource params =
  Delegation.follow client ?asked_of
    (MarkJobDescription
       {
         job_type = Mark;
         resource_id = Identifiers.Resource_id.to_string resource;
         params;
       })

let request client source selector motivation =
  Client_core.send client B.Channels.mark_requested
    (R.Mark_requested_event.to_json
       {
         source = Identifiers.Resource_id.to_string source;
         selector;
         motivation;
       })

let submit client event =
  Client_core.send client B.Channels.mark_submit
    (R.Mark_submit_event.to_json event)

let report_delete_error client event =
  Client_core.send client B.Channels.mark_delete_error
    (R.Resource_error_event.to_json event)
