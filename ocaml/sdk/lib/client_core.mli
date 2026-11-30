(** Composition of an existing session, HTTP adapter, bus and delegation. *)

type session_error = Client_record.session_error = {
  code : Error_codes.Session.t;
  message : string;
}
(** One of a session's own errors: its code, and what went wrong. *)

(** What a client says on its errors, and a session on its: a session's own
    error, or a failure of the transport. *)
type said = Client_record.said =
  | Own of session_error
  | Transport_failure of Http_wire.failure

type t = Client_record.t

val connect :
  ?client_timing:Client_timing.client ->
  ?transport_timing:Client_timing.transport ->
  ?telemetry:Telemetry.t ->
  ?restore:(Live_query.key -> Yojson.Safe.t option) ->
  ?save:(Live_query.key -> Yojson.Safe.t option -> unit) ->
  ?persistence:Storage_persister.persistence ->
  sw:Eio.Switch.t ->
  clock:Clock.t ->
  session:Session.t ->
  client_id:string ->
  key:(unit -> string) ->
  call:
    (sw:Eio.Switch.t ->
    meth:string ->
    path:string ->
    headers:(string * string) list ->
    body:Eio.Flow.source_ty Eio.Resource.t ->
    int * (string * string) list * Eio.Flow.source_ty Eio.Resource.t) ->
  global:Bus_registry.packed_channel list ->
  on_event:((Wire_stream.frame, Wire_stream.refusal) result -> unit) ->
  unit ->
  t
(** Starts the bus on [sw]. The caller owns [session] and its lifetime. [call]
    makes one request: [body] is its body, opened for it, to be sent as it is
    read; [headers] carry its Content-Length when its length is stated, and a
    body of none is sent with no length. [global] is every channel the bus
    subscribes to: a full client passes [Bus_registry.bridged_channels].
    [restore] and [save] see each value as the cache holds it, a resource's
    annotations as the GetAnnotationsResponse of them; [persistence] keeps the
    queries {!Kept_queries} names. *)

val switch : t -> Eio.Switch.t
val client_id : t -> string
val next_key : t -> string
val clock : t -> Clock.t
val session : t -> Session.t
val http : t -> Http_wire.t
val subscription : t -> Subscription.t
val delegation : t -> Delegation.t

val emit :
  t ->
  ?scope:Identifiers.Resource_id.t ->
  ?correlation_id:string ->
  'payload Bus_registry.channel ->
  'payload Bus_registry.decoded ->
  string

val request :
  t ->
  ?timeout_ms:int ->
  ('request, 'reply, 'failure) Bus_registry.operation ->
  'request Bus_registry.decoded ->
  (('reply, 'failure) Subscription.reply, Subscription.request_error) result

val errors :
  t -> on_value:(said -> unit) -> on_close:(unit -> unit) -> unit -> unit
(** Hear each failure of the transport, from its first request on, and each
    write of what the client keeps that its storage refuses, as
    [session.save-refused]: such a save stays owed. The first reader is first
    given the latest errorsKeptForFirstReaderCount
    (protocol/specs/src/client/timing.json) said before it came, in order; a
    later reader hears what is said from when it reads. [close] says what its
    flush meets and then ends it. The returned function stops hearing. *)

val close : t -> unit
val await_closed : t -> unit

val ask :
  t ->
  ('request, 'reply, 'failure) Bus_registry.operation ->
  'request Bus_registry.decoded ->
  ('reply Bus_registry.decoded, Request_failure.t) result

val publish :
  t ->
  ?correlation_id:string ->
  'a Bus_registry.channel ->
  'a Bus_registry.decoded ->
  unit

val signal :
  t ->
  ?scope:Identifiers.Resource_id.t ->
  'a Bus_registry.channel ->
  'a Bus_registry.decoded ->
  unit

val drive :
  t ->
  ?scope:Identifiers.Resource_id.t ->
  'a Bus_registry.channel ->
  'a Bus_registry.decoded ->
  (int option, Request_failure.t) result

type query

val query : t -> Live_query.key -> query
(** The live query of a key. Raises [Invalid_argument] when no live query asks
    it: a name none has, or a resource's annotations whose id does not read. *)

val observe :
  query ->
  on_state:(Yojson.Safe.t Records.Cache_state.t -> unit) ->
  on_close:(unit -> unit) ->
  unit ->
  unit
(** The query's states until released: a resource's annotations as their list,
    any other value as the cache holds it. *)

val fresh : query -> (Yojson.Safe.t, Error_codes.Request_failure_code.t) result
(** The query's answer once fresh, as {!observe} gives it. *)

val invalidate : query -> unit

type unsubscribe = unit -> unit

val on_channel :
  t ->
  'a Bus_registry.channel ->
  ('a Bus_registry.decoded -> unit) ->
  unsubscribe
(** Registers a listener for decoded frames. The returned function releases it.
*)

val content : (unit -> 'a) -> ('a, Request_failure.t) result

val on_frame :
  t -> ((Wire_stream.frame, Wire_stream.refusal) result -> unit) -> unsubscribe
