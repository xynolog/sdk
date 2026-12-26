type rule = Boot | Job | Transport | Refresh | Follow

val retryable :
  rule ->
  ?status:int ->
  ?meth:string ->
  ?keyed:bool ->
  ?code:Error_codes.Request_failure_code.t ->
  unit ->
  bool
(** Whether [rule] asks again: [Follow] about the [code] that a follower's ask
    for its job's status, or a held job's commit, failed with, the others about
    a [status]. *)

val retry_after_ms : string -> int option
val sleep_ms : Clock.t -> float -> unit

val retry_with_backoff :
  clock:Clock.t ->
  budget:Records.Retry_budget.t ->
  accepts:('error -> bool) ->
  retry_after:('error -> int option) ->
  (unit -> ('value, 'error) result) ->
  ('value, 'error) result
