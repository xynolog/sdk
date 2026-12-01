module R = Records

let health_check client =
  Client_core.gateway Models.health_response R.Health_response.of_model
    (fun () -> Http_wire.health (Client_core.http client))

let status client =
  Client_core.gateway Models.status_response R.Status_response.of_model
    (fun () -> Http_wire.status (Client_core.http client))
