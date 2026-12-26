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
    a [status]. A follower may have missed how its job ended, so an ask whose
    failure may pass is made again after the client's [job_ask_again_ms]. *)

val repeatable : meth:string -> keyed:bool -> bool
(** Whether a request the gateway may have carried out already may be sent
    again: one that carries an [Idempotency-Key], or one of a method that does
    the same however often it is sent. *)

val retry_after_ms : string -> int option
val sleep_ms : Clock.t -> float -> unit

val retry_with_backoff :
  clock:Clock.t ->
  budget:Records.Retry_budget.t ->
  accepts:('error -> bool) ->
  retry_after:('error -> int option) ->
  (unit -> ('value, 'error) result) ->
  ('value, 'error) result
