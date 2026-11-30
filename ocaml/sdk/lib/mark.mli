include module type of Namespace_methods.Mark

val delegate :
  Delegation.t ->
  resource:Identifiers.Resource_id.t ->
  params:[ `MarkJobParams ] Models.t ->
  on_report:([ `MarkJobCompleteCommand ] Models.t Records.Job_event.t -> unit) ->
  on_failure:(Delegation.failure -> unit) ->
  on_close:(unit -> unit) ->
  unit ->
  Delegation.release
