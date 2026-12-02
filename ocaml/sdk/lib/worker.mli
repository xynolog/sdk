(** A claimed job and its serialized lifecycle over the typed wire. *)

type held

type claim =
  | Held of held
  | Failed
      (** A job whose params are not its job type's, failed at once and never
          run (WORKER-CONTRACT R3). *)
  | Empty
  | Refused of Records.Claim_refusal.t

include Held_job_members.Held_job_record.S with type held := held
(** A held job's record, and each of its members. *)

val accepts : filters:Yojson.Safe.t -> announcement:Yojson.Safe.t -> bool

val claim :
  Subscription.t ->
  Http_wire.t ->
  client_id:string ->
  correlation_id:string ->
  ?trace:Records.Trace_carrier.t ->
  ?on_activity:(unit -> unit) ->
  ?on_settled:(bool -> unit) ->
  ?timeout_ms:int ->
  ?commit_timeout_ms:int ->
  accepts:Yojson.Safe.t ->
  unit ->
  claim
(** Claim a job, in [trace], a trace of the claim's own (WORKER-CONTRACT T1),
    its commits waiting [commit_timeout_ms] unless a commit says otherwise. A
    claim that fails is refused with the bus code it failed with, or with none
    when its failure has none (ClaimRefusal). *)

val trace : held -> Records.Trace_carrier.t
(** The trace the job's [job:claimed] reply arrived in, or, when the reply
    carried none, a fresh one begun for the job where its reply was read: every
    message the job sends carries it, the [job:fail] the SDK sends for params
    that are not its job type's among them (WORKER-CONTRACT T1). A fresh trace's
    root is the SDK's [bus.recv:job:claimed] span, begun with no parent through
    the installed OpenTelemetry tracer, whose sampler sets its sampled flag;
    with no tracer installed its ids are cryptographically random and it is
    unsampled. *)

val id : held -> string
val start : held -> unit

val progress : held -> Records.Job_progress.t -> unit
(** Report progress, the progress carrying the job's annotation when the job is
    anchored to one. *)

val checkpoint : held -> Records.Job_checkpoint.t -> unit

val commit :
  held ->
  Subscription.t ->
  correlation_id:(unit -> string) ->
  ?timeout_ms:int ->
  resource:Identifiers.Resource_id.t ->
  annotations:Yojson.Safe.t list ->
  unit ->
  (unit, Request_failure.t) result
(** Commit [annotations] to [resource], established by the record's
    acknowledgement, or, when none arrives in time, by asking whether the last
    is there. A commit that is not established fails with its request's own
    failure. Raises [Invalid_argument] for a job that is settled. *)

val cancel : ?reached:Records.Job_reached.t -> held -> unit
(** Cancel the job, saying how far it got when [reached] says so. *)

val fail : ?failure:Records.Job_failure.t -> held -> error:string -> unit
(** Fail the job, saying how far it got and how it failed when [failure] says
    so. *)

val default_stall_ms : int
val default_stall_check_ms : int
val await_settled : held -> unit

val will_retry_after :
  retry_count:int -> max_retries:int -> Enums.Failure_class.t option -> bool

val is_settled : held -> bool
val attempt : held -> int

val annotation_id : held -> Identifiers.Annotation_id.t option
(** The annotation a yield job's context is focused on; none for a yield job
    focused on a resource, and none for a mark job. Each message the job sends
    but its checkpoint names it. *)

val cancelled : held -> bool
val notify_cancelled : held -> unit
val settled : held -> bool

module Mark : sig
  val complete : held -> [ `MarkJobResult ] Models.t -> unit
end

module Yield : sig
  val complete : held -> [ `YieldJobResult ] Models.t -> unit
end
