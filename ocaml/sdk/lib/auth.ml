module R = Records

let me client =
  Client_core.gateway Models.user_response R.User_response.of_model (fun () ->
      Http_wire.current_user (Client_core.http client))

let media_token client id =
  Client_core.gateway Models.media_token_response
    R.Media_token_response.of_model (fun () ->
      Http_wire.media_token (Client_core.http client) id)

let protected_resource_metadata client =
  Client_core.gateway Models.protected_resource_metadata
    R.Protected_resource_metadata.of_model (fun () ->
      Http_wire.protected_resource_metadata (Client_core.http client))
