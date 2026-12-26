module R = Records

let me client =
  Client_core.gateway Models.user_response R.User_response.of_model (fun () ->
      Http_wire.current_user (Client_core.http client))

let media_url client id checksum =
  Client_core.content (fun () ->
      Http_wire.media_url (Client_core.http client) id ~checksum)

let protected_resource_metadata client =
  Client_core.gateway Models.protected_resource_metadata
    R.Protected_resource_metadata.of_model (fun () ->
      Http_wire.protected_resource_metadata (Client_core.http client))
