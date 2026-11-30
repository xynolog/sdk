(** A subscription over a caller-supplied Eio HTTP opener. The transport and its
    callbacks belong to the Eio domain on which it is started. *)

include Subscription_intf.S

val take_up_places : t -> (string * string) list -> unit
(** Begins each scope the stream holds no place in from its place among
    [places], a resource's id and a PersistedEventId: the next subscribe resumes
    it from there. *)
