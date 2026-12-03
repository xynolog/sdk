type t

val make :
  timing:Client_timing.client ->
  sw:Eio.Switch.t ->
  clock:Clock.t ->
  load:(string -> (Yojson.Safe.t, Request_failure.t) result) ->
  ?restore:(string -> Yojson.Safe.t option) ->
  ?save:((string * Yojson.Safe.t option) list -> unit) ->
  unit ->
  t

val observe :
  t ->
  string ->
  on_state:(Yojson.Safe.t Records.Cache_state.t -> unit) ->
  on_close:(unit -> unit) ->
  unit ->
  unit

val fetch : t -> string -> (Yojson.Safe.t, Request_failure.t) result
val get : t -> string -> Yojson.Safe.t option
val known : t -> string -> bool
val keys : t -> string list
val invalidate : t -> string -> unit
val invalidate_all : t -> unit
val remove : t -> string -> Request_failure.t -> unit

val set : t -> string -> Yojson.Safe.t -> unit
(** Raises [Invalid_argument], leaving the key as it was, for a value
    [Json.write] refuses, when the cache was made with [save]. *)

val patch : t -> string -> (Yojson.Safe.t -> Yojson.Safe.t) -> unit
(** As {!set} for the value the key holds, patched. *)

val persistence_pending : t -> bool
val dispose : t -> unit
