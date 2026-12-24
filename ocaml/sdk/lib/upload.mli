type 'a t
(** A one-shot upload. Its progress callback runs while [await] sends it: it
    reports [Started] with the size of all its files together before any of them
    is sent, [Progress] as they are sent, and [Finished] with the resource the
    knowledge base made, or added a file to. [await] gives the knowledge base's
    answer. An answer that does not name what the upload made fails it, and an
    upload that fails reports no [Finished]. *)

val make : (unit -> ('a, Request_failure.t) result) -> 'a t
val await : 'a t -> ('a, Request_failure.t) result
