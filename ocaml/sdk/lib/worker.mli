(** A claimed job and its serialized lifecycle over the typed wire. *)

type held

(** A held job's params as the worker read them, typed by its verb: its
    [jobType] decides which (surface.json's held job [description];
    WORKER-CONTRACT R3). *)
type description =
  | Mark of Records.Mark_job_params.t
  | Yield of Records.Yield_job_params.t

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
  ?commit_again_ms:int ->
  accepts:Yojson.Safe.t ->
  unit ->
  claim
(** Claim a job, in [trace], a trace of the claim's own (WORKER-CONTRACT T1).
    Each sending of its commits waits [commit_timeout_ms] for the record's
    answer, unless the commit says otherwise. A batch no answer came for is sent
    again at once, and one sent again after any other failure [commit_again_ms]
    after it. A claim that fails is refused with the bus code it failed with, or
    with none when its failure has none (ClaimRefusal). *)

val trace : held -> Records.Trace_carrier.t
(** The trace the job's [job:claimed] reply was delivered in, or, when it was
    delivered in none, a fresh one begun where the reply was read: every message
    the job sends is sent in it, the [job:fail] the SDK sends for params that
    are not its job type's among them (WORKER-CONTRACT T1), as {!Http_wire.Held}
    sends it: under a span of this trace active where it is sent, and otherwise
    carrying it as stated here. A reply that carried no trace is delivered in
    the trace of its [bus.recv:job:claimed] span, begun with no parent through
    the installed OpenTelemetry tracer, when that tracer records the span; one
    it does not record, or no tracer installed, leaves the job a trace of
    cryptographically random ids, unsampled. *)

val description : held -> description
(** The job's params as the worker read them when it was claimed, typed by its
    verb. Read them here: they are not decoded again. *)

val id : held -> string

val start : held -> ?instrument:Records.Instrument.t list -> unit -> unit
(** Start the job, saying what it is done with when [instrument] says so: a
    model, a text extractor. {!start}, {!commit}, {!Mark.complete},
    {!Yield.complete} and {!fail} each say the [instrument] they are given, and
    none when they are given none: the job keeps none from one for the next
    (WORKER-CONTRACT L9). *)

val progress : held -> Records.Job_progress.t -> unit
(** Report progress, the progress carrying the job's annotation when the job is
    anchored to one. *)

val checkpoint : held -> Records.Job_checkpoint.t -> unit

val commit :
  held ->
  Subscription.t ->
  correlation_id:(unit -> string) ->
  ?timeout_ms:int ->
  ?instrument:Records.Instrument.t list ->
  resource:Identifiers.Resource_id.t ->
  annotations:Yojson.Safe.t list ->
  unit ->
  (unit, Request_failure.t) result
(** Commit [annotations] to [resource], saying what they were made with when
    [instrument] says so. It is [Ok] once the record says it has them
    (WORKER-CONTRACT A5). The record's refusal fails it at once, with the
    record's reason. When no answer comes, or one that cannot be read, the same
    batch is sent again, for up to twice [timeout_ms] from the call. An
    annotation is recorded once, by its [id], however often it is sent. A commit
    that is over fails as its last sending did, and the record may hold the
    batch all the same.

    A settle of the job, or its worker's stop, ends a commit that waits, as
    [bus.closed]. To abandon one, cancel its fiber. Either way it is not sent
    again. No annotations are no commit: nothing is sent. Raises
    [Invalid_argument] for a job that is settled. *)

val end_commits : held -> unit
(** End each commit of the job that waits for the record, as [bus.closed], and
    leave the job as it is: what a worker that stops without settling its job
    does (WORKER-CONTRACT L10). *)

val cancel : ?reached:Records.Job_reached.t -> held -> unit
(** Cancel the job, saying how far it got when [reached] says so. *)

val fail :
  ?failure:Records.Job_failure.t ->
  ?instrument:Records.Instrument.t list ->
  held ->
  error:string ->
  unit
(** Fail the job, saying how far it got and how it failed when [failure] says
    so, and what it was done with when [instrument] does. *)

val default_stall_ms : int
val default_stall_check_ms : int
val await_settled : held -> unit

val will_retry_after :
  retry_count:int -> max_retries:int -> Enums.Failure_class.t option -> bool

val is_settled : held -> bool
val attempt : held -> int

val annotation_id : held -> Identifiers.Annotation_id.t option
(** The annotation a generation's context is focused on; none for one focused on
    a resource, for a job for a text, and for a mark job. Each message the job
    sends but its checkpoint names it. *)

val cancelled : held -> bool
val notify_cancelled : held -> unit
val settled : held -> bool

module Mark : sig
  val complete :
    held ->
    ?instrument:Records.Instrument.t list ->
    [ `MarkJobResult ] Models.t ->
    unit
end

module Yield : sig
  val complete :
    held ->
    ?instrument:Records.Instrument.t list ->
    [ `YieldJobResult ] Models.t ->
    unit
end
