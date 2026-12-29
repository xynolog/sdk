type t

val make : Client.t -> resource:Identifiers.Resource_id.t -> t
val pending_annotation : t -> Records.Pending_annotation.t option State_value.t

val delegating_motivation : t -> Enums.Motivation.t option State_value.t
(** The motivation of the job delegated last, until it is followed no more. *)

val job : t -> Records.Job.t option State_value.t
(** The job delegated last, from the queue's answer to its creation: as it
    stands, and then as it ended, until {!dismiss_job} or the next request. *)

val failure : t -> Delegation.failure option State_value.t
(** Why it ended without completing. *)

val request_delegate :
  t -> ?asked_of:Identifiers.User_id.t -> Records.Mark_job_params.t -> unit
(** Asks for a job, of [asked_of] where somebody is asked by name. One asked for
    before goes on, and is shown no more. *)

val cancel_pending : t -> unit
val dismiss_job : t -> unit
val dispose : t -> unit
