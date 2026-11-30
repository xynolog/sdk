type t = {
  code : Error_codes.Request_failure_code.t;
  message : string;
  status : int option;
  cause : exn option;
}
(** What a request fails with: its code, what went wrong, in the failure's own
    words when the peer answered with one (contract/TRANSPORT-CONTRACT.md §
    Requests), the status the gateway answered with when it answered, and what
    it failed with when that was not a peer, as an upload's source. *)

val of_reply :
  (('result, 'failure) Subscription.reply, Subscription.request_error) result ->
  ('result Bus_registry.decoded, t) result
(** A request's outcome: its result, or what it fails with. *)

val read_failure :
  'failure Bus_registry.decoded -> Error_codes.Bus_request.t * string
(** A failure held to its channel: the code its own code becomes, and its words.
    A code the wire does not list is read as absent, so the failure is
    [bus.rejected]. *)

val of_failure : 'failure Bus_registry.decoded -> t
(** A failure held to its channel, as {!read_failure} reads it. *)

val of_error : Subscription.request_error -> t
(** A request that settled with no reply: timed out, closed, unsubscribed, or
    told of a refused frame. *)

val of_http : Http_wire.failure -> t
(** A request the transport failed: its code, words and status. *)
