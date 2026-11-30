(** Follow delegated jobs over an existing bus subscription. *)

type t
type release = unit -> unit

(** What a delegated job failed with: the job's own code, or the code of a
    request made to follow it. *)
type failure_code = Job of Error_codes.Job.t | Request of Request_code.t

val failure_code : failure_code -> string
(** The code, as protocol/specs/src/errors/codes.json states it. *)

type failure = {
  code : failure_code;
  message : string option;
  failure_class : Enums.Failure_class.t option;
}

val make :
  ?timing:Client_timing.client ->
  sw:Eio.Switch.t ->
  clock:Clock.t ->
  subscription:Subscription.t ->
  http:Http_wire.t ->
  client_id:string ->
  correlation_id:(unit -> string) ->
  unit ->
  t

val on_frame : t -> (Wire_stream.frame, Wire_stream.refusal) result -> unit
(** Forward the subscription's event callback here. *)

val start :
  t ->
  command:[ `JobCreateCommand ] Models.t ->
  resource:Identifiers.Resource_id.t ->
  ?stall_ms:int ->
  completion:'completion Models.descriptor ->
  on_report:('completion Models.t Records.Job_event.t -> unit) ->
  on_failure:(failure -> unit) ->
  on_close:(unit -> unit) ->
  unit ->
  unit ->
  unit
(** Start following the job [command] creates, of [resource], which its
    completion names: each report as Protocol's JobEvent, completing with the
    verb's [completion]. A report that does not read as its schema states fails
    the delegation. The returned function releases the observer. *)

val close : t -> unit
(** Releases all followers and prevents new delegations. *)
