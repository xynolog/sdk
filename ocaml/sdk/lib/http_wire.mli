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

val unreadable : ?status:int -> ?fault:Fault.t -> string -> failure
(** The failure of a reply, answered with [status], that does not read as what
    is named, and its first [fault]. *)

val make :
  timing:Client_timing.transport ->
  ?telemetry:Telemetry.t ->
  clock:Clock.t ->
  session:Session.t ->
  key:(unit -> string) ->
  on_error:(failure -> unit) ->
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
  t
(** [gateway] is the gateway's address, an absolute URL, which [call] sends to.
    A slash at its end is dropped. Each request, and each address {!media_url}
    gives, is under it: the [path] that [call] is given is the whole path of the
    request's URL, that of [gateway] and then the operation's, percent-encoded.
*)

val subscribe :
  t ->
  sw:Eio.Switch.t ->
  Subscription.snapshot ->
  bearer:string ->
  (Eio.Buf_read.t, Subscription.credential_error) result

(** The trace an emit is sent in. *)
type trace =
  | Continuing of Records.Trace_carrier.t  (** This one, as it is given. *)
  | Held of Records.Trace_carrier.t
      (** A held job's (WORKER-CONTRACT T1). The emit keeps the ambient span as
          its span's parent when that span is of the job's trace and the
          installed tracer records the emit's, so that a worker's spans for the
          job hold its messages; otherwise it is sent in the job's trace as
          given. *)

val emit :
  t ->
  client_id:string ->
  ?scope:Identifiers.Resource_id.t ->
  ?correlation_id:string ->
  ?trace:trace ->
  'a Bus_registry.channel ->
  string ->
  string
(** Given no trace, an emit is sent in its own span's, begun through the
    installed tracer under the ambient span. *)

val health : t -> string
val status : t -> string
val current_user : t -> string
val protected_resource_metadata : t -> string

val media_url :
  t -> Identifiers.Resource_id.t -> checksum:string -> Records.Media_url.t
(** An address, under the gateway's own, that opens the resource's file whose
    [checksum] this is for whoever is given it and nothing else, and how long it
    is good for, as the gateway says it (contract/TRANSPORT-HTTP.md § An address
    that opens one file). Each asks the gateway for a token of its own. An
    answer that does not read as its schema fails it as [Error], with the
    answer's status, saying its first fault. *)

val graph : t -> Identifiers.Resource_id.t -> string
val annotations : t -> Identifiers.Resource_id.t -> string

val conversation : t -> Identifiers.Conversation_id.t -> string
(** Reads a conversation: its turns, and the runs of models over it. *)

val conversation_run :
  t -> Identifiers.Conversation_id.t -> Identifiers.Run_id.t -> string
(** Reads one run over a conversation. *)

val with_content :
  t ->
  ?streaming:bool ->
  ?checksum:string ->
  Identifiers.Resource_id.t ->
  (content_type:string -> Eio.Flow.source_ty Eio.Resource.t -> 'a) ->
  'a
(** Reads a resource's bytes: its display's, or those of its representation
    whose [checksum] this is. *)

val anchored_text :
  t -> Identifiers.Resource_id.t -> Records.Anchored_text_answer.t
(** Asks for a resource's anchored text by its media type, and unpacks it: the
    one read from its display's present bytes, or why there is none. *)

val put :
  t ->
  Records.Put_binary_request.t ->
  on_progress:(Records.Upload_progress.t -> unit) ->
  string
(** Uploads a resource: its display, the request's [file], and each of its
    further files, its [representations]. Each sending opens every file's source
    afresh, a held file with [Eio.Path.open_in], and releases what it opened
    when it ends, answered, failed or cancelled; an upload with a source whose
    length is not stated is sent with none. A held file's length is its size as
    the upload starts, the one length every sending states. [on_progress] hears
    the upload start, with the length of all its files together, and how much of
    them has gone, never less than it last said, with that length when there is
    one, and all of it, none for an empty file, before it resolves. A source
    that cannot be opened or read, a held file a sending finds at another size,
    or a source that gives more or fewer bytes than the length it states, fails
    the upload as [Error], sent no more. An opening that cannot be released is
    reported as [Error] and changes nothing: the upload ends as it would have.
*)

val put_representation :
  t ->
  Identifiers.Resource_id.t ->
  Records.Put_representation_request.t ->
  on_progress:(Records.Upload_progress.t -> unit) ->
  string
(** Uploads one more file of a resource, beside its display, as {!put} uploads a
    resource. *)

val put_anchored_text :
  t ->
  Identifiers.Resource_id.t ->
  Records.Put_anchored_text_request.t ->
  on_progress:(Records.Upload_progress.t -> unit) ->
  string
(** Uploads the anchored text of a resource's content, as {!put_representation}
    uploads any other file of it. *)

val put_message :
  t ->
  Identifiers.Conversation_id.t ->
  Identifiers.Turn_id.t ->
  Records.Put_message_request.t ->
  on_progress:(Records.Upload_progress.t -> unit) ->
  string
(** Uploads a message, as {!put} uploads a resource, to its turn of the
    conversation. It carries no [Idempotency-Key]: its path names it, so it is
    sent again as a keyed upload is. A format that holds a line break fails it
    as [Error], never sent. *)

val put_given_text :
  t ->
  Records.Put_given_text_request.t ->
  on_progress:(Records.Upload_progress.t -> unit) ->
  string
(** Uploads a text a model is given, as {!put} uploads a resource. It carries no
    [Idempotency-Key], and is sent again only with a renewed credential, once
    the gateway refused the one it was sent with. *)

val check_user : t -> string -> (string, failure) result
(** Who the gateway names [token] by, as a session asks it: a
    [GET /api/users/me], bounded by the request timeout and never sent with a
    renewed token. It is a read, so one that got no answer, its connection
    failed or closed before any response came, is sent once more after
    requestRetryPauseMs, and the two are one ask
    (protocol/specs/src/session/cases.json, [startup]). *)

val check_user_once : t -> string -> (string, failure) result
(** Who the gateway names [token] by, as an agent's sign-in asks it: one
    [GET /api/users/me], bounded by the request timeout, neither made again nor
    sent with a renewed token (contract/TRANSPORT-HTTP.md § An agent's sign-in).
*)
