(** A subscription over a caller-supplied Eio HTTP opener. The transport and its
    callbacks belong to the Eio domain on which it is started. *)

include Subscription_intf.S

val clock : t -> Clock.t
(** The clock it was started with. *)

val take_up_places : t -> (string * string) list -> unit
(** Begins each scope the stream holds no place in from its place among
    [places], a resource's id and a PersistedEventId: the next subscribe resumes
    it from there. *)

val globals : t -> Bus_registry.packed_channel list
(** The channels its stream names on no scope. *)
