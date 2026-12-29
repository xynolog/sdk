(** Follow a job from the asking for it to its end (protocol/contract/JOBS.md §
    Following a job). *)

type release = unit -> unit

type failure = {
  code : Error_codes.Delegation_failure_code.t;
  message : string option;
  failure_class : Enums.Failure_class.t option;
}
(** Why a job followed gave no completion: [job.failed], with the job's error
    and its class, or [job.cancelled]; or the code of the request that asked for
    it, or for its status, and [bus.closed] when the client closes, with which
    the job goes on. *)

val follow :
  Client_core.t ->
  ?asked_of:Identifiers.User_id.t ->
  Records.Job_description.t ->
  on_report:(Records.Job.t -> unit) ->
  on_failure:(failure -> unit) ->
  on_close:(unit -> unit) ->
  unit ->
  release
(** Asks for the job, of [asked_of] where somebody is asked by name, and gives
    it at each change: as the queue answered, then each copy later than the one
    before, and last as it ended. A job that ends complete is followed no more;
    one that ends otherwise is given to [on_failure] as well. It waits for as
    long as the job does, and asks for nothing: it asks for the job's status
    only where a change may have gone unheard. [on_close] is called once nothing
    more is said. The returned function stops hearing, and the job goes on. *)
