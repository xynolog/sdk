module B = Bus_registry
module R = Records

let body client ?instrument resource annotation operations =
  Client_core.answer client B.Operations.bind_update_body
    (R.Bind_update_body_command.to_json
       {
         field_user_id = None;
         instrument;
         annotation_id = Identifiers.Annotation_id.to_string annotation;
         resource_id = Identifiers.Resource_id.to_string resource;
         operations;
       })
    Client_core.read_nothing

let initiate client command =
  Client_core.send client B.Channels.bind_initiate
    (R.Bind_initiate_command.to_json command)

let report_body_error client event =
  Client_core.send client B.Channels.bind_body_error
    (R.Resource_error_event.to_json event)
