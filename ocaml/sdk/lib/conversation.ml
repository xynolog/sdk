module B = Bus_registry
module R = Records

let start_run client ?calls_shown_from_turn_id ?instrument conversation run
    ~answers_turn_id ~shown_from_turn_id given_resource_ids =
  Client_core.answer client B.Operations.conversation_start_run
    (R.Conversation_start_run_command.to_json
       {
         field_user_id = None;
         instrument;
         conversation_id = Identifiers.Conversation_id.to_string conversation;
         run_id = Identifiers.Run_id.to_string run;
         answers_turn_id = Identifiers.Turn_id.to_string answers_turn_id;
         shown_from_turn_id = Identifiers.Turn_id.to_string shown_from_turn_id;
         given_resource_ids;
         calls_shown_from_turn_id =
           Option.map Identifiers.Turn_id.to_string calls_shown_from_turn_id;
       })
    Client_core.read_nothing

let call_tools client ?said ?instrument conversation run calls =
  Client_core.answer client B.Operations.conversation_call_tools
    (R.Conversation_call_tools_command.to_json
       {
         field_user_id = None;
         instrument;
         conversation_id = Identifiers.Conversation_id.to_string conversation;
         run_id = Identifiers.Run_id.to_string run;
         calls;
         said;
       })
    Client_core.read_nothing

let return_tool client ?instrument conversation run call outcome told =
  Client_core.answer client B.Operations.conversation_return_tool
    (R.Conversation_return_tool_command.to_json
       {
         field_user_id = None;
         instrument;
         conversation_id = Identifiers.Conversation_id.to_string conversation;
         run_id = Identifiers.Run_id.to_string run;
         call_id = Identifiers.Call_id.to_string call;
         outcome;
         told;
       })
    Client_core.read_nothing

let end_run client ?reason ?instrument conversation run outcome =
  Client_core.answer client B.Operations.conversation_end_run
    (R.Conversation_end_run_command.to_json
       {
         field_user_id = None;
         instrument;
         conversation_id = Identifiers.Conversation_id.to_string conversation;
         run_id = Identifiers.Run_id.to_string run;
         outcome;
         reason;
       })
    Client_core.read_nothing
