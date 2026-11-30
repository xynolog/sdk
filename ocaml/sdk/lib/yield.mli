include module type of Namespace_methods.Yield

val delegate :
  Delegation.t ->
  ?stall_ms:int ->
  params:[ `GenerationJobParams ] Models.t ->
  on_report:([ `YieldJobCompleteCommand ] Models.t Records.Job_event.t -> unit) ->
  on_failure:(Delegation.failure -> unit) ->
  on_close:(unit -> unit) ->
  unit ->
  Delegation.release

val resource :
  Client_core.t ->
  Records.Put_binary_request.t ->
  on_progress:(Records.Upload_progress.t -> unit) ->
  Upload.t

val create_from_token :
  Client_core.t ->
  token:string ->
  name:string ->
  content:string ->
  ?archive_original:bool ->
  unit ->
  (string, Request_failure.t) result
