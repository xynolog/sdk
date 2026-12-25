(** Domain-affine observed queries with one in-flight read per key. *)

type ('key, 'value) t

val closed : Request_failure.t
(** What a fetch of a cache that is closed fails with. *)

val make :
  window_ms:int ->
  sw:Eio.Switch.t ->
  clock:Clock.t ->
  load:('key -> ('value, Request_failure.t) result) ->
  ?restore:('key -> 'value option) ->
  ?save:('key -> 'value option -> unit) ->
  hold:('key -> unit -> unit) ->
  unit ->
  ('key, 'value) t

val observe :
  ('key, 'value) t ->
  'key ->
  on_state:('value Records.Cache_state.t -> unit) ->
  on_close:(unit -> unit) ->
  unit ->
  unit

val fresh : ('key, 'value) t -> 'key -> ('value, Request_failure.t) result
val invalidate : ('key, 'value) t -> 'key -> unit

type key = string * string option * string option
(** A live query's name, what it is about, a resource or a conversation, and
    what else it states: an annotation, a run, or the request of a page. *)

val operations : (string * Bus_registry.packed_operation) list

val refetch :
  (key, Yojson.Safe.t) t -> on:string -> payload:Yojson.Safe.t option -> unit

val close : ('key, 'value) t -> unit
val get : ('key, 'value) t -> 'key -> 'value option
val known : ('key, 'value) t -> 'key -> bool
val keys : ('key, 'value) t -> 'key list
val in_flight : ('key, 'value) t -> bool
val invalidate_all : ('key, 'value) t -> unit
val set : ('key, 'value) t -> 'key -> 'value -> unit
val remove : ('key, 'value) t -> 'key -> Request_failure.t -> unit
val patch : ('key, 'value) t -> 'key -> ('value -> 'value) -> unit

val quiet : (key, 'value) t -> kept:(string -> bool) -> bool
(** Whether no key of a query [kept] names has a fetch in flight, and no refetch
    is owed: a fetch's reply asked again for, or an invalidation a window holds
    (CACHE-SEMANTICS.md, B19). *)
