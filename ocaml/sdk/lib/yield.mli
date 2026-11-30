include module type of Namespace_methods.Yield

val stall_deadline_ms : float option -> int
(** How long a followed generation asked for [maxTokens] may say nothing, in
    milliseconds, before its follower gives up on it: the [generationStall]
    timings' floor, or their wait per token when that is longer, for the tokens
    asked for, or for the tokens assumed when none are. A generation says
    nothing while its model writes, so the silence it is allowed grows with how
    much it was asked to write (contract/JOBS.md). *)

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
