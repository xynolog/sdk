(** One of the things a program runs that take jobs, and a job it holds. *)

type t = Worker_record.t
(** A worker: what it takes, and what it does it with. A program makes one for
    each of its loops, with an id of its own, and gives it to the client it has
    ([Client.Job.claim]), which lists it to the queue. It outlives a client: the
    job in hand is the worker's, and so is an end that was not answered before
    its client closed. The next client the worker is given to says it, before
    the worker claims. Given to a second client while the first has it still, it
    is the second's: the claims it had at the first end, and say nothing. A
    worker belongs to the Eio domain of its clients. *)

val make :
  ?engine:Records.Engine.t ->
  ?limits:Records.Inference_limits.t ->
  Records.Job_filter.t list ->
  t
(** A worker that takes each job that any of the filters matches, with [engine]
    where it uses a model, and that model's [limits] where they are known.
    Raises [Invalid_argument] for a filter its schema refuses. *)

val id : t -> Records.Job_worker_id.t
val accepts : t -> Records.Job_filter.t list
val engine : t -> Records.Engine.t option
val limits : t -> Records.Inference_limits.t option

val set_limits : t -> Records.Inference_limits.t -> unit
(** The limits of its engine, as they became known or as they are after a
    change: the client that has the worker says its list again. *)

type held = Worker_record.held
(** A job a worker holds, from its claim until its attempt is over. It says how
    far it is ({!progress}), what a later attempt resumes from ({!checkpoint}),
    and it commits for itself ({!commit}), each naming the job and the attempt,
    by the client its worker is given to.

    It is ended once, by its verb's [complete], by {!fail} or by {!release}, and
    a second end is refused. An end is said until the queue answers it, and the
    call gives the answer: whether it was accepted, and the job as it is then.
    The worker holds the job until then, and claims no other. A caller that is
    cancelled waits no longer, and takes nothing back: the end is said all the
    same. Where the client closes first the call fails as [bus.closed], and the
    next client the worker is given to says the end. Whatever is asked of a job
    that was ended fails as [transport.error], and whatever is asked of one
    whose worker no client has, but its end, as [bus.closed].

    Every message the job sends is sent in its {!trace} (WORKER-CONTRACT T1), as
    {!Http_wire.Held} sends it: under a span of that trace active where it is
    sent, and otherwise carrying the trace as it is stated. *)

(** A held job's params as the worker read them, typed by its verb: its
    [jobType] decides which (WORKER-CONTRACT R3). *)
type description = Worker_record.description =
  | Mark of Records.Mark_job_params.t
  | Yield of Records.Yield_job_params.t

include Held_job_members.Held_job_record.S with type held := held
(** The job as its claim handed it, and each of its members: its
    [completed_units] and its [unit_cursors] are empty on a first attempt. *)

val trace : held -> Records.Trace_carrier.t
(** The trace the job is run in: the one its [job:claimed] reply was delivered
    in, or, when it was delivered in none, a fresh one begun where the reply was
    read, of no claim's and no other job's. A reply that carried no trace is
    delivered in the trace of its [bus.recv:job:claimed] span, begun with no
    parent through the installed OpenTelemetry tracer, when that tracer records
    the span; one it does not record, or no tracer installed, leaves the job a
    trace of cryptographically random ids, unsampled. *)

val description : held -> description
(** What the job asks for: its params, read once, as it was claimed. Read them
    here, not from {!params}. *)

val cancelled : held -> bool State_value.t
(** Whether the work should stop: the answer as it is, and the change to it.
    Somebody asked for a stop, or the attempt is over at the queue. The work
    stops where it can, and then the worker says {!release}. It closes as the
    attempt is ended. *)

val settled : held -> bool
(** Whether the attempt was ended here. *)

val progress :
  held -> Records.Job_progress.t -> (unit, Request_failure.t) result
(** Say how far the job is. It counts as activity. *)

val checkpoint :
  held -> Records.Job_checkpoint.t -> (unit, Request_failure.t) result
(** Say what a later attempt resumes from: the units finished, and the furthest
    each unit begun got. It counts as activity. *)

val commit :
  held ->
  ?instrument:Records.Instrument.t list ->
  Identifiers.Resource_id.t ->
  Records.Annotation.t list ->
  (unit, Request_failure.t) result
(** Commit annotations to a resource, saying what they were made with when
    [instrument] says so. It is [Ok] once the record says it has them
    (WORKER-CONTRACT A5). The record's refusal fails it at once, with the
    record's reason. When no answer comes, or one that cannot be read, the same
    batch is sent again, for up to twice the claims' [mark_commit_timeout_ms]
    from the call. An annotation is recorded once, by its [id], however often it
    is sent. A commit that is over fails as its last sending did, and the record
    may hold the batch all the same. It counts as activity.

    A commit still waiting as the attempt is ended, or as its worker stops, ends
    then, as [bus.closed]. To abandon one, cancel its fiber. Either way it is
    not sent again. No annotations are no commit: nothing is sent.

    {!commit}, {!Mark.complete}, {!Yield.complete}, {!fail} and {!release} each
    say the [instrument] they are given, and none when they are given none: the
    job keeps none from one for the next (WORKER-CONTRACT L8). *)

module Mark : sig
  val complete :
    held ->
    ?instrument:Records.Instrument.t list ->
    Records.Mark_job_result.t ->
    (Records.Job_reply.t, Request_failure.t) result
  (** End the attempt: the job is done, with what a mark job reports. Raises
      [Invalid_argument] for a job of another verb. *)
end

module Yield : sig
  val complete :
    held ->
    ?instrument:Records.Instrument.t list ->
    Records.Yield_job_result.t ->
    (Records.Job_reply.t, Request_failure.t) result
  (** End the attempt: the job is done, with what a yield job reports. Raises
      [Invalid_argument] for a job of another verb. *)
end

val fail :
  ?failure:Records.Job_failure.t ->
  ?instrument:Records.Instrument.t list ->
  held ->
  error:string ->
  (Records.Job_reply.t, Request_failure.t) result
(** End the attempt: it could not be done, for [error], saying how far it got
    and how it failed when [failure] says so. The queue decides whether it is
    tried again, and the answer shows it. An [error] longer than a [JobError]
    holds is cut to it. Raises [Invalid_argument] for an empty one. *)

val release :
  ?reached:Records.Job_reached.t ->
  ?instrument:Records.Instrument.t list ->
  held ->
  (Records.Job_reply.t, Request_failure.t) result
(** End the attempt: let go of the job, once the work has stopped, saying how
    far it got when [reached] says so. The job is cancelled when a stop was
    asked for, and otherwise waits for somebody again, with no retry spent. *)
