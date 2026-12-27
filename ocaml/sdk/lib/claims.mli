type t
(** A worker's claims at a client: each job the worker comes to hold, one at a
    time. The next is claimed when the end of the one held is answered. *)

val make : Client_core.t -> ?options:Records.Claim_options.t -> Worker.t -> t
(** What [Client.Job.claim] gives. *)

val next : sw:Eio.Switch.t -> t -> Worker.held option
(** The next job the worker holds, once it holds one; none once the claims are
    over: their worker stopped, or was given to another client, or their client
    closed. The first call begins claiming, on the client's switch.

    The job is its caller's for as long as [sw] lasts. One not ended by then was
    let go of, and is ended as failed, of no class, so that its budget says
    whether it is tried again: run each job on a switch of its own.

    A client whose stream does not name {!job_claim_channels} cannot carry a
    worker's claims: they are refused as [bus.unsubscribed], and over. *)

val stop : t -> unit
(** Take no more jobs, and let go of the one in hand. The client says so to the
    queue, and gives back what the answer shows the worker to hold. An end that
    is being said is waited for instead. A commit that waits for the record is
    not: it ends, as [bus.closed]. It returns once each has been answered, or
    has waited as long as a claim does. *)

val job_claim_channels : Bus_registry.packed_channel list
val job_commit_channels : Bus_registry.packed_channel list

val refused :
  t ->
  on_value:(Records.Claim_refusal.t -> unit) ->
  on_close:(unit -> unit) ->
  unit ->
  unit
(** Hear each claim, and each list of the client's workers, that was refused.
    The claims go on: what a refusal means is its host's to judge. The first
    reader is first given the latest errorsKeptForFirstReaderCount
    (protocol/specs/src/client/timing.json) refused before it came, in order; a
    later reader hears what is refused from when it reads. The end of the claims
    ends it, and what is still kept is dropped, so hear it before the first
    {!next}. The returned function stops hearing. *)

val stalled :
  t ->
  on_value:(Records.Held_job_stall.t -> unit) ->
  on_close:(unit -> unit) ->
  unit ->
  unit
(** Hear each held job that has shown no activity for longer than the claims'
    [held_job_stall_ms], once each (WORKER-CONTRACT V2), kept for the first
    reader as [refused] keeps refusals. *)

val vitals : t -> Records.Worker_vitals.t
(** What the worker can say of itself (WORKER-CONTRACT V1), each stamp absent
    until it has happened: when a job that waits was last heard of, whether it
    is one the worker takes or not; when it last claimed, showed activity, and
    had an end answered, whatever its outcome; the job in hand; and how many it
    completed. *)
