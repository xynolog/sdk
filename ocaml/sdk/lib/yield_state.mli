type t

val make : Client.t -> locale:string -> t
val is_generating : t -> bool State_value.t

val job : t -> Records.Job.t option State_value.t
(** The job delegated last, from the queue's answer to its creation: as it
    stands, and then as it ended, until {!dismiss_job} or the next request. *)

val failure : t -> Delegation.failure option State_value.t
(** Why it ended without completing. *)

val generate :
  t ->
  ?asked_of:Identifiers.User_id.t ->
  Records.Generation_job_params.t ->
  unit
(** Asks for a job, of [asked_of] where somebody is asked by name, in the unit's
    locale where the params state no language. One asked for before goes on, and
    is shown no more. *)

val dismiss_job : t -> unit
val dispose : t -> unit
