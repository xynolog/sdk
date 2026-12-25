(** Every job of a knowledge base, or of one of its resources, as one state:
    every job the queue has, whoever asked for it, the open ones and each that
    ended, for as long as the queue keeps it. It starts no job and cancels none
    (protocol/contract/JOBS.md, Following every job). *)

type t

val make : Client.t -> ?resource:Identifiers.Resource_id.t -> unit -> t
(** Follows the jobs of [resource], or, left out, every job of the knowledge
    base. *)

val state : t -> Records.Jobs_state.t State_value.t
val dispose : t -> unit
