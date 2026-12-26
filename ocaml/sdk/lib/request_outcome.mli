(** What a request comes to: its result, or the {!Request_failure.t} it fails
    with, read from each place a failure is told. *)

val of_reply :
  (('result, 'failure) Subscription.reply, Subscription.request_error) result ->
  ('result Bus_registry.decoded, Request_failure.t) result
(** A request's outcome: its result, or what it fails with. *)

val read_failure :
  'failure Bus_registry.decoded -> Error_codes.Bus_request.t * string
(** A failure held to its channel: the code its own code becomes, and its words.
    A code the wire does not list is read as absent, so the failure is
    [bus.rejected]. *)

val of_failure : 'failure Bus_registry.decoded -> Request_failure.t
(** A failure held to its channel, as {!read_failure} reads it. *)

val of_error : Subscription.request_error -> Request_failure.t
(** A request that settled with no reply: timed out, closed, unsubscribed, or
    told of a refused frame. *)

val of_http : Http_wire.failure -> Request_failure.t
(** A request the transport failed: its code, words and status. *)

val unreadable : ?fault:Fault.t -> string -> ('v, Request_failure.t) result
(** The failure of a reply that does not read as what is named, and its first
    [fault]: a failure of the transport. *)
