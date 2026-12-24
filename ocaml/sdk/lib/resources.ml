let primary_representation (descriptor : Records.Resource_descriptor.t) =
  let is_display (representation : Records.Representation.t) =
    representation.rel = Some Display
  in
  match descriptor.representations with
  | Representation one -> if is_display one then Some one else None
  | List several -> List.find_opt is_display several

let primary_media_type descriptor =
  Option.map
    (fun (r : Records.Representation.t) -> r.media_type)
    (primary_representation descriptor)

let entity_types (descriptor : Records.Resource_descriptor.t) =
  Option.value descriptor.entity_types ~default:[]
