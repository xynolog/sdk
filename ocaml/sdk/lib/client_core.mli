(** Composition of an existing session, HTTP adapter and bus. *)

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
  client_timing:Client_timing.client ->
  transport_timing:Client_timing.transport ->
  ?telemetry:Telemetry.t ->
  ?persistence:Storage_persister.persistence ->
  sw:Eio.Switch.t ->
  clock:Clock.t ->
  session:Session.t ->
  client_id:string ->
  key:(unit -> string) ->
  gateway:string ->
  call:
    (sw:Eio.Switch.t ->
    meth:string ->
    path:string ->
    query:(string * string) list ->
    headers:(string * string) list ->
    body:Eio.Flow.source_ty Eio.Resource.t ->
    int * (string * string) list * Eio.Flow.source_ty Eio.Resource.t) ->
  global:Bus_registry.packed_channel list ->
  on_event:((Wire_stream.frame, Wire_stream.refusal) result -> unit) ->
  unit ->
  t
(** Starts the bus on [sw]. The caller owns [session] and its lifetime.
    [gateway] is the gateway's address, an absolute URL, which [call] sends to:
    an address the client gives ([Client.Auth.media_url]) is under it. [call]
    makes one request: [path] is the whole path of its URL, that of [gateway]
    and then the operation's, percent-encoded, so [call] puts it in place of
    [gateway]'s and joins nothing to it; [query] is what its URL asks after
    that, each name and value for [call] to percent-encode, and empty for most;
    [body] is its body, opened for it, to be sent as it is read; [headers] carry
    its Content-Length when its length is stated, and a body of none is sent
    with no length. [global] is every channel the bus subscribes to: a full
    client passes [Bus_registry.bridged_channels]. [persistence] keeps the
    queries {!Kept_queries} names, each held to the Required table as its
    persister types it, and the stream's places; left out, the client keeps
    nothing. *)

val switch : t -> Eio.Switch.t
val client_id : t -> string
val next_key : t -> string
val clock : t -> Clock.t
val session : t -> Session.t
val http : t -> Http_wire.t
val subscription : t -> Subscription.t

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
(** Tells the client's own listeners, and sends nothing. It returns once they
    were told, and raises what a listener raises. While they are being told of
    something else, what is published, by one of them or by whoever a reply
    answered, is told after it, in its turn: publishing it returns at once, and
    what a listener of it raises ends the client's switch, as it does at an
    event of the stream. What the listeners of a signal publish is told, and
    raised, in that signal's own [publish], unless something else is to be told
    before it. *)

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

type 'v query

val query :
  t ->
  Live_query.key ->
  (Yojson.Safe.t -> ('v, Request_failure.t) result) ->
  'v query
(** The live query of a key, its value read by [read]. Raises [Invalid_argument]
    when no live query asks it: a name none has, or a resource's annotations
    whose id does not read. *)

val observe :
  'v query ->
  on_state:('v Records.Cache_state.t -> unit) ->
  on_close:(unit -> unit) ->
  unit ->
  unit
(** The query's states until released: a resource's annotations as their list,
    any other value as the cache holds it, each read as the query's type. A
    value that does not read is its failure. *)

val fresh : 'v query -> ('v, Request_failure.t) result
(** The query's answer once fresh, as {!observe} gives it. *)

val invalidate : 'v query -> unit

val read :
  'schema Models.descriptor ->
  ('schema Models.t -> 'v) ->
  Yojson.Safe.t ->
  ('v, Request_failure.t) result
(** A value read as the record of its schema. A value that does not read is a
    failure of the transport, as each reader below says. *)

val read_json :
  string ->
  (Yojson.Safe.t -> ('v, Fault.t) result) ->
  Yojson.Safe.t ->
  ('v, Request_failure.t) result
(** A value read as the table record of the schema named. *)

val read_text : Yojson.Safe.t -> (string, Request_failure.t) result
val read_nothing : Yojson.Safe.t -> (unit, Request_failure.t) result

val read_list :
  (Yojson.Safe.t -> ('v, Request_failure.t) result) ->
  Yojson.Safe.t ->
  ('v list, Request_failure.t) result
(** A list, each of its values read by the reader given. *)

val read_member :
  string ->
  (Yojson.Safe.t -> ('v, Request_failure.t) result) ->
  Yojson.Safe.t ->
  ('v, Request_failure.t) result
(** The named member of an object, read by the reader given. *)

val held : 'a Bus_registry.channel -> Yojson.Raw.t -> 'a Bus_registry.decoded
(** A payload held to its channel. Raises [Invalid_argument] when the channel
    refuses it: a value its caller built out of its range. *)

val answer :
  t ->
  ('request, 'reply, 'failure) Bus_registry.operation ->
  Yojson.Raw.t ->
  (Yojson.Safe.t -> ('v, Request_failure.t) result) ->
  ('v, Request_failure.t) result
(** Asks the operation with the request, held to its channel, and reads its
    reply with [read]. *)

val send :
  t -> ?correlation_id:string -> 'a Bus_registry.channel -> Yojson.Raw.t -> unit
(** Publishes the payload, held to its channel, on the client's own bus. *)

type unsubscribe = unit -> unit

val on_channel :
  t ->
  'a Bus_registry.channel ->
  ('a Bus_registry.decoded -> unit) ->
  unsubscribe
(** Registers a listener for decoded frames. The returned function releases it.
*)

val content : (unit -> 'a) -> ('a, Request_failure.t) result

val gateway :
  'schema Models.descriptor ->
  ('schema Models.t -> 'v) ->
  (unit -> string) ->
  ('v, Request_failure.t) result
(** A reply of the gateway, read as the record of its schema. *)

val on_frame :
  t -> ((Wire_stream.frame, Wire_stream.refusal) result -> unit) -> unsubscribe
(** Registers a listener for every event of the stream, the refused among them,
    each given once, and for everything published ({!publish}). Listeners are
    called one after another, so one that waits holds up the others and what is
    published meanwhile, and at an event of the stream every later event too. A
    listener must not wait for what it has itself published to be heard: that is
    told after it. Closing the client cancels a listener that waits, unless its
    publisher is telling it ({!publish}): that one waits in the publisher's
    fiber. A request is answered before the listeners of its reply are called.
*)
