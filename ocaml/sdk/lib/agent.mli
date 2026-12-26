(** A service account named by a knowledge base's gateway. *)

type error =
  | Account of Service_token.failure
      (** The account's token gave none: its issuer gave no token, or it was
          disposed of. *)
  | Gateway of Http_wire.failure
  | Invalid_identity

type t

val sign_in :
  sw:Eio.Switch.t ->
  clock:Clock.t ->
  timing:Client_timing.transport ->
  service:Service_token.service_token ->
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
  unit ->
  (t, error) result
(** [service] is the account's one token in the process: a client the process
    makes as the same account shares it. The agent signs in with the token it
    holds, and renews by naming the token it holds, so a token that falls due,
    or that the agent and that client are both refused, is renewed for both by
    one grant. The key source provides HTTP idempotency keys. [gateway] is the
    gateway's address, an absolute URL, which [call] sends to as
    {!Client.connect}'s does. [timing] bounds the request for who the token is,
    and steps the session's renewal backoff. *)

val did : t -> Identifiers.User_id.t
val session : t -> Session.t

val close : t -> unit
(** Stop keeping the agent signed in. [service] is the process's, and stays
    open. *)
