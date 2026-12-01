module B = Bus_registry
module R = Records

let add_entity_type client tag =
  Client_core.answer client B.Operations.frame_add_entity_type
    (R.Frame_add_entity_type_command.to_json { tag; field_user_id = None })
    Client_core.read_nothing

let rec add_entity_types client = function
  | [] -> Ok ()
  | tag :: rest ->
      Result.bind (add_entity_type client tag) (fun () ->
          add_entity_types client rest)

let add_tag_schema client schema =
  Client_core.answer client B.Operations.frame_add_tag_schema
    (R.Frame_add_tag_schema_command.to_json { schema; field_user_id = None })
    Client_core.read_nothing
