type t

val make :
  ?on_auth_failed:(Enums.Session_end_reason.t -> unit) ->
  ?named:(token:string -> [ `UserResponse ] Models.t -> unit) ->
  ?validate:bool ->
  id:string ->
  kb:Records.Kb_target.t ->
  Client.t ->
  t
(** Takes ownership of the client's credentials. The caller still owns the
    client. [validate] is whether the gateway is asked who the token is, at the
    start and after each renewal a refusal asked for; left out,
    [Option_defaults.kept_sign_in_session_from_kept_validate]. [named] is told
    who the gateway says each token it was asked about is, before the session is
    ready and before the answer is taken. *)

val id : t -> string
val kb : t -> Records.Kb_target.t
val client : t -> Client.t
val token : t -> string option State_value.t
val user : t -> [ `UserResponse ] Models.t option State_value.t
val stream_state : t -> Enums.Connection_state.t State_value.t

val errors :
  t -> on_value:(Client.said -> unit) -> on_close:(unit -> unit) -> unit -> unit
(** Hear what goes wrong, each said once, in the order met: the session's own
    errors, and what its client says on its errors from the client's first
    request on. The first reader is first given the latest
    errorsKeptForFirstReaderCount (protocol/specs/src/client/timing.json) said
    before it came, in order; a later reader hears what is said from when it
    reads. [dispose] ends them: whoever ends both closes the client first, so
    what its closing flush meets is said before they end. The returned function
    stops hearing. *)

val ready : t -> unit
val expires_at : t -> float option
val refresh : t -> ?refused:string -> unit -> string option
val dispose : t -> unit
