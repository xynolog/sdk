type proof = Secret of string | Key of Oauth.rsa_key

type failure =
  | Issuer of Oauth.error  (** The issuer gave no token. *)
  | Closed  (** The token was disposed of. *)

type service_token

val make :
  clock:Clock.t ->
  timing:Client_timing.transport ->
  http:Oauth.http ->
  authority:string ->
  client_id:string ->
  proof:proof ->
  jti:(unit -> string) ->
  unit ->
  service_token

val token : service_token -> (string, failure) result
(** The token held until it is due, and a new grant after. *)

val renew : service_token -> refused:string -> (string, failure) result
(** Renew [refused], a token of the account that was refused or has fallen due:
    a new grant while it is the token held, and the token held, with no grant,
    once it has been renewed. One grant is made at a time, and whoever names a
    token renewed while they waited is given what that grant brought, so an
    agent and every other client of the account that name one token cost one
    grant (protocol/contract/TRANSPORT-HTTP.md § An agent's sign-in). *)

val authorization : service_token -> (string, failure) result
val dispose : service_token -> unit
