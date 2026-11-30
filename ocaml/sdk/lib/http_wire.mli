type t

type failure = {
  code : Error_codes.Transport.t;
  status : int option;
  message : string;
  cause : exn option;
}
(** A failure of the transport: its code, the status it was answered with, what
    went wrong, in the gateway's own words when its answer states them, and what
    it failed with when that was not the gateway: an upload's source that failed
    is [Error], carrying what the source raised. *)

exception Failed of failure

val make :
  ?timing:Client_timing.transport ->
  ?telemetry:Telemetry.t ->
  clock:Clock.t ->
  session:Session.t ->
  key:(unit -> string) ->
  on_error:(failure -> unit) ->
  call:
    (sw:Eio.Switch.t ->
    meth:string ->
    path:string ->
    headers:(string * string) list ->
    body:Eio.Flow.source_ty Eio.Resource.t ->
    int * (string * string) list * Eio.Flow.source_ty Eio.Resource.t) ->
  unit ->
  t

val subscribe :
  t ->
  sw:Eio.Switch.t ->
  Subscription.snapshot ->
  bearer:string ->
  (Eio.Buf_read.t, Subscription.credential_error) result

val emit :
  t ->
  client_id:string ->
  ?scope:Identifiers.Resource_id.t ->
  ?correlation_id:string ->
  ?trace:Records.Trace_carrier.t ->
  'a Bus_registry.channel ->
  string ->
  string

val health : t -> string
val status : t -> string
val current_user : t -> string
val protected_resource_metadata : t -> string
val media_token : t -> Identifiers.Resource_id.t -> string
val graph : t -> Identifiers.Resource_id.t -> string
val annotations : t -> Identifiers.Resource_id.t -> string
val anchored_text : t -> Identifiers.Resource_id.t -> string

val with_content :
  t ->
  ?streaming:bool ->
  Identifiers.Resource_id.t ->
  (content_type:string -> Eio.Flow.source_ty Eio.Resource.t -> 'a) ->
  'a

val put :
  t ->
  Records.Put_binary_request.t ->
  on_progress:(Records.Upload_progress.t -> unit) ->
  string
(** Uploads a resource. Each sending opens the request's [file] afresh and
    releases that opening when it ends, answered, failed or cancelled; one whose
    source states no length is sent with none. [on_progress] hears how much of
    the file has gone, never less than it last said, with the source's length
    when it states one, and all of it, none for an empty file, before it
    resolves. A source that cannot be opened or read, or that gives more or
    fewer bytes than the length it states, fails the upload as [Error], sent no
    more. An opening that cannot be released is reported as [Error] and changes
    nothing: the upload ends as it would have. *)

val check_user : t -> string -> (string, failure) result
(** Who the gateway names [token] by: one [GET /api/users/me], bounded by the
    request timeout, neither made again nor sent with a renewed token. *)
