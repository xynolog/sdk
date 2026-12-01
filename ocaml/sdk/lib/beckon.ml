module B = Bus_registry
module R = Records

let drive client channel payload =
  Client_core.drive client channel (Client_core.held channel payload)

let attention client ?annotation_id resource =
  drive client B.Channels.beckon_focus
    (R.Beckon_focus_event.to_json
       {
         annotation_id =
           Option.map Identifiers.Annotation_id.to_string annotation_id;
         resource_id = Identifiers.Resource_id.to_string resource;
       })

let click client annotation =
  drive client B.Channels.browse_click
    (R.Browse_click_event.to_json
       {
         annotation_id = Identifiers.Annotation_id.to_string annotation;
         anchor_rect = None;
       })

let open_resource client resource =
  drive client B.Channels.browse_resource_open
    (R.Browse_resource_open_event.to_json
       { resource_id = Identifiers.Resource_id.to_string resource })

let sparkle_all client annotation =
  drive client B.Channels.beckon_sparkle
    (R.Beckon_sparkle_event.to_json
       { annotation_id = Identifiers.Annotation_id.to_string annotation })

let hover client annotation =
  Client_core.send client B.Channels.beckon_hover
    (R.Beckon_hover_event.to_json
       {
         annotation_id =
           Option.map Identifiers.Annotation_id.to_string annotation;
       })

let sparkle client annotation =
  Client_core.send client B.Channels.beckon_sparkle
    (R.Beckon_sparkle_event.to_json
       { annotation_id = Identifiers.Annotation_id.to_string annotation })
