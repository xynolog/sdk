(** A subscription over a caller-supplied Eio HTTP opener. The transport and its
    callbacks belong to the Eio domain on which it is started. *)

type t

type scope = {
  resource : Identifiers.Resource_id.t;
  channels : Bus_registry.packed_channel list;
}

type snapshot = {
  client_id : string;
  global : Bus_registry.packed_channel list;
  scoped : (scope * string option) list;
  pending_replies : string list;
}

type open_error = Retry | Retry_after of int | No_credential

type credential_error =
  | Connect_failed
  | Connect_retry_after of int
  | Credential_refused of int

val authenticated :
  credential:(unit -> string option) ->
  renew:(refused:string -> string option) ->
  on_refused:(int -> unit) ->
  (sw:Eio.Switch.t ->
  snapshot ->
  bearer:string ->
  (Eio.Buf_read.t, credential_error) result) ->
  sw:Eio.Switch.t ->
  snapshot ->
  (Eio.Buf_read.t, open_error) result
(** Adapt an HTTP opener that reports refused credentials. [renew] is called
    once with the refused bearer and updates [credential] when it succeeds. A
    repeated refusal is reported and that bearer is held back until replaced. *)

val encode_subscription : snapshot -> (string, Models.decode_error) result

val start :
  timing:Client_timing.transport ->
  ?telemetry:Telemetry.t ->
  sw:Eio.Switch.t ->
  clock:Clock.t ->
  client_id:string ->
  global:Bus_registry.packed_channel list ->
  scopes:scope list ->
  connect:(sw:Eio.Switch.t -> snapshot -> (Eio.Buf_read.t, open_error) result) ->
  on_event:((Wire_stream.frame, Wire_stream.refusal) result -> unit) ->
  unit ->
  t
(** The opener returns a subscription response body owned by its switch. A
    retryable refusal or connection error is reported as [Retry]. *)

val hold_scope : t -> scope -> unit -> unit
(** Hold the listed channels on a resource. The returned function releases that
    hold once. A replacement opens before the current stream is retired. *)

val state : t -> Enums.Connection_state.t

val await_state_change :
  t -> from:Enums.Connection_state.t -> Enums.Connection_state.t

val close : t -> unit
val await_closed : t -> unit

type ('result, 'failure) reply =
  | Result of {
      value : 'result Bus_registry.decoded;
      trace : Records.Trace_carrier.t option;
          (** The trace the reply's frame arrived in. *)
    }
  | Failure of 'failure Bus_registry.decoded

type request_error =
  | Transport_closed
  | Timeout
  | Duplicate_id
  | Unsubscribed
  | Frame_refusal of Records.Frame_refusal.t

val request :
  t ->
  timeout_ms:int ->
  correlation_id:string ->
  ('request, 'result, 'failure) Bus_registry.operation ->
  send:(unit -> unit) ->
  (('result, 'failure) reply, request_error) result
(** Track a reply before calling [send], once the stream is open. The deadline
    includes the wait for the stream and the send. Cancellation removes the
    pending id and propagates to the caller. *)

val positions : t -> (string * string) list
(** Each scope's place: the PersistedEventId of the last event read in it. An id
    that is no PersistedEventId is no place, and leaves the place before it. *)

val take_up_places : t -> (string * string) list -> unit
(** Begins each scope the stream holds no place in from its place among
    [places], a resource's id and a PersistedEventId: the next subscribe resumes
    it from there. *)
