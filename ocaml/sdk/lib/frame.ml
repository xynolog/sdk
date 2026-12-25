module B = Bus_registry
module R = Records

let changed =
  Client_core.read Models.frame_add_ok (fun model ->
      (R.Frame_add_ok.of_model model).response.changed)

let add_entity_type client ?instrument tag =
  Client_core.answer client B.Operations.frame_add_entity_type
    (R.Frame_add_entity_type_command.to_json
       { tag; field_user_id = None; instrument })
    changed

let rec add_entity_types client ?instrument = function
  | [] -> Ok []
  | tag :: rest ->
      Result.bind (add_entity_type client ?instrument tag) (fun is_new ->
          Result.map
            (fun added -> if is_new then tag :: added else added)
            (add_entity_types client ?instrument rest))

let add_tag_schema client ?instrument schema =
  Client_core.answer client B.Operations.frame_add_tag_schema
    (R.Frame_add_tag_schema_command.to_json
       { schema; field_user_id = None; instrument })
    changed
