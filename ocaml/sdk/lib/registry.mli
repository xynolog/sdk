type endpoint = [ `KbEndpoint ] Models.t
(** A registry of endpoints and verified identities over caller-owned storage.
*)

type knowledge_base = [ `KnowledgeBase ] Models.t

type session_factory_options = {
  kb : knowledge_base;
  storage : Storage.t;
  signals : State_units.Session_signals.t;
}

type session_factory =
  session_factory_options ->
  ( State_units.Session.t * Records.Connection_identity.t,
    Client.session_error )
  result
(** Builds the knowledge base's session, and reads none of its errors: the
    registry reads them from the first thing the session said. The registry
    makes the [signals] it is handed for the session. *)

type xynolog_browser_config = {
  storage : Storage.t;
      (** Where the registry keeps what it knows, and its sessions what they
          keep: its [update] must commit atomically across writers. *)
  clock : Clock.t;
  transport_timing : Client_timing.transport;
      (** Bounds each request to the issuer, and steps a kept session's renewal
          backoff. *)
  http : Oauth.http;
      (** Each request of the issuer: a sign-in's, and the revocation of each
          sign-in the registry forgets. *)
  sw : Eio.Switch.t;
      (** Where the registry revokes each sign-in it forgets, in the background:
          the switch ends once each revocation under way has ended, answered or
          given up after the request timeout. *)
  fresh_id : unit -> string;
  factory : session_factory;
}

type xynolog_browser

(** Why a sign-out or removal changed nothing: the registry holds no entry of
    the id, and no sign-in is stored for it. *)
type forget_error = Unknown_kb of { kb_id : string }

type activation_error =
  | Unknown_kb of { kb_id : string }
      (** The registry holds no knowledge base of the id, so it changes nothing.
      *)
  | Unavailable of Client.session_error
      (** The factory could not build the session, for its reason. *)
  | Identity_conflict of string
  | Superseded

(** Why a sign-in was not recorded: the exchange's own code, or the identity the
    knowledge base gave none of. *)
type sign_in_error =
  | Sign_in of Error_codes.Sign_in.t
  | Identity of Error_codes.Kb_identity.t

val new_xynolog_browser : xynolog_browser_config -> xynolog_browser
(** A registry over its storage, holding the knowledge base kept under
    [active_key] as the active one, and what is kept open and last viewed in
    each. Where the storage has a [subscribe], it follows what another context
    writes there, save which knowledge base is active, which is its own
    (protocol/specs/src/session/registry-cases.json, [writtenElsewhere]): it
    holds the knowledge bases storage holds, and when the active one is gone
    from them, makes the first left active, or none, as [remove] does, and
    activates it. When the active one's sign-in is deleted, its session ends and
    it stays active with none, as [sign_out] leaves it, forgetting and revoking
    nothing; when one is stored while it holds no session of it and makes none,
    it activates it. A sign-in written anew under its session, the sign-ins of
    the others, and [active_key] change nothing it holds, and it writes nothing
    in answer to them. What is open and last viewed it holds as written; text
    that does not read as kept by knowledge base, and a deletion, leave what it
    holds as it is. It answers in the fiber the storage tells it in, an
    activation to its end. *)

val same_place : endpoint -> endpoint -> bool
val knowledge_bases : xynolog_browser -> knowledge_base list

val active_id : xynolog_browser -> string option
(** The knowledge base the registry holds active: the one kept under
    [active_key] when it was made, then each it makes active. Another context's
    write of [active_key] does not change it. *)

val active_client : xynolog_browser -> Client.t option

val record_sign_in :
  xynolog_browser ->
  Records.Signed_in.t ->
  (Records.Sign_in_outcome.t, sign_in_error) result
(** Keeps the sign-in in place of the one stored, and makes its knowledge base
    the active one, closing the active session. It lands on the first entry at
    the address whose did the knowledge base reported, keeping that entry's
    address, or on a new one, and writes its label and last read. What the
    person believed is reported as [expected], never acted on: [expected_did],
    else the entry [kb_id] names, else the one entry at the address. A new
    sign-in names nobody until its gateway names them, so then every key of the
    person the replaced one named is deleted
    (protocol/specs/src/session/persisted-cases.json, [forget]). *)

val describe_connection :
  Client.t -> (Records.Connection_identity.t, Error_codes.Kb_identity.t) result
(** The identity the knowledge base reports, or why it cannot be verified: it
    was not reached, or it answered that it cannot say what it is. *)

val activate :
  xynolog_browser -> string -> (State_units.Session.t, activation_error) result
(** Builds the knowledge base's session and reads its errors until it ends: each
    of the session's own errors is said on [errors]; a refusal for lack of
    permission is said through its signals, with the failure's message as the
    detail; any other failure of its transport is said nowhere, and the registry
    renews no session. The session it ends closes its client first. A session
    the factory cannot build is said on [errors] as session.construct-failed,
    and the activation is [Unavailable] for the factory's reason. An activation
    that a later one, a sign-in, a sign-out or [close] overtakes is
    [Superseded], its session ended at once, and so is one begun after [close],
    which builds nothing. *)

val errors :
  xynolog_browser ->
  on_value:(Client.session_error -> unit) ->
  on_close:(unit -> unit) ->
  unit ->
  unit
(** Hear each own error of the sessions the registry activates, and each session
    its factory could not build. The first reader is first given the latest
    errorsKeptForFirstReaderCount (protocol/specs/src/client/timing.json) said
    before it came, in order; a later reader hears what is said from when it
    reads. [close] ends it. The returned function stops hearing. *)

val close : xynolog_browser -> unit
(** Stops following what another context writes to the storage, ends the active
    session, its client first, so what the client's closing flush meets is said
    on [errors], and then ends [errors]. *)

val sign_out : xynolog_browser -> string -> (unit, forget_error) result
(** Forgets a knowledge base's stored sign-in and, when it is active, closes its
    session: it stays the active one, with none, and its entry stays. Then every
    key of the person the sign-in named is deleted, once the client has closed,
    so nothing its closing writes is left. A sign-in stored for an id the
    registry holds no entry of is forgotten the same way; an id with neither is
    [Unknown_kb], and nothing changes
    (protocol/specs/src/session/registry-cases.json, [forgets]). The sign-in it
    forgets it also revokes at the issuer that issued it (RFC 7009), at the
    stored sign-in's [revocation_endpoint] when it states one, in a fiber on
    [sw], as a best effort: forgetting waits on no issuer, and an issuer that
    refuses or does not answer changes nothing the registry holds or keeps. *)

val remove : xynolog_browser -> string -> (unit, forget_error) result
(** Forgets a knowledge base: its entry, its stored sign-in, what was open in it
    and the resource last viewed there. When it was active, its session is
    closed and the first of the others becomes active, or none. Then every key
    of the person its sign-in named is deleted, as [sign_out] does, and the
    sign-in is revoked at its issuer as [sign_out] revokes it. It forgets, and
    refuses, the ids [sign_out] does. *)

val session_status : xynolog_browser -> string -> Enums.Kb_session_status.t

val sort_open_resources :
  Records.Open_resource.t list -> Records.Open_resource.t list

val apply_tab_checks :
  Records.Open_resource.t list ->
  (string * Records.Tab_check.t) list ->
  Records.Open_resource.t list

val knowledge_bases_key : string
val active_key : string
val open_resources_by_kb_key : string
val last_viewed_resource_by_kb_key : string
val session_key : string -> string
val kb_of_session_key : string -> string option
val stored_session : Storage.t -> string -> Records.Stored_session.t option

val store_session : Storage.t -> string -> Records.Stored_session.t -> unit
(** Keeps a sign-in for a knowledge base in place of the one stored, then
    deletes every key of the person the replaced one named. *)

val clear_stored_session : Storage.t -> string -> unit
(** Forgets the sign-in stored for a knowledge base, then deletes every key of
    the person it named. *)

val load_knowledge_bases : Storage.t -> knowledge_base list
val save_knowledge_bases : Storage.t -> knowledge_base list -> unit

val open_resources :
  xynolog_browser -> kb_id:string -> Records.Open_resource.t list

val set_open_resources :
  xynolog_browser -> kb_id:string -> Records.Open_resource.t list -> unit

val last_viewed : xynolog_browser -> kb_id:string -> string option
val set_last_viewed : xynolog_browser -> kb_id:string -> string option -> unit
val pending_authorization_key : string

type kept_sign_in = {
  held : unit -> Records.Stored_session.t option;
  keep : Records.Stored_session.t -> unit;
      (** Keeps a sign-in in place of whatever was kept, and forgets the person
          the one it replaced named. *)
  renewed :
    Records.Stored_session.t -> access:string -> refresh:string -> string option;
      (** Keeps the tokens a renewal of the sign-in read issued, against what is
          kept now, keeping the person it names, and is the access token kept
          then. When what is kept no longer holds the tokens read, it was
          renewed or replaced meanwhile: that stands, and its access token is
          given. None when nothing is kept. *)
  record_person_key : access:string -> person_key:string -> bool;
      (** Records the key of the person the gateway said [access] is on the
          sign-in kept now, as one step, while it holds [access] and names
          nobody. Whether it names that person afterwards. *)
  forget : holding:string -> unit;
      (** Forgets the sign-in while its access token is [holding], and every key
          of the person it named. *)
}
(** A knowledge base's sign-in, as its sessions keep it. *)

val kept_in : Storage.t -> string -> kept_sign_in
(** The sign-in a registry keeps for a knowledge base in a storage, each change
    made as one update of it. *)

val renew_kept :
  kept_sign_in ->
  clock:Clock.t ->
  timing:Client_timing.transport ->
  http:Oauth.http ->
  holding:string option ->
  Session.renewal
(** Renew a kept sign-in, handed the token the renewal renews
    (protocol/definitions/schemas/sign_in_store/README.md, Renewing it).
    [timing] bounds the request to the issuer. A refusal forgets the sign-in
    while it still holds the token read. *)

val start_kept_session :
  kept_sign_in ->
  sw:Eio.Switch.t ->
  clock:Clock.t ->
  timing:Client_timing.transport ->
  http:Oauth.http ->
  Session.t
(** A session over a kept sign-in: [renew_kept] renews it, and each token the
    gateway rejects forgets it while it still holds that token. *)

val http_session_factory :
  sw:Eio.Switch.t ->
  clock:Clock.t ->
  client_timing:Client_timing.client ->
  transport_timing:Client_timing.transport ->
  http:Oauth.http ->
  call:
    (gateway:string ->
    sw:Eio.Switch.t ->
    meth:string ->
    path:string ->
    query:(string * string) list ->
    headers:(string * string) list ->
    body:Eio.Flow.source_ty Eio.Resource.t ->
    int * (string * string) list * Eio.Flow.source_ty Eio.Resource.t) ->
  fresh_id:(unit -> string) ->
  session_factory
(** Builds each knowledge base's session over its gateway: [call] makes one
    request of the gateway whose URL it is handed, as {!Client.connect}'s does,
    and [http] each of the issuer, which renews the sign-in [kept_in] keeps in
    the registry's storage. The session asks who its token is, and its identity
    is read with {!describe_connection}. Its client keeps the persisted queries
    and the stream's places for the person the gateway names, under the
    knowledge base's id and their key, which the stored sign-in records
    (protocol/specs/src/session/persisted-cases.json): from the start when the
    stored sign-in names them, otherwise once the gateway names them and the
    sign-in records it. Each write is made only while the stored sign-in names
    that person, checked and made as one step: once a write finds it forgotten,
    or naming nobody or another person, here or by another context, the client
    writes nothing more there. The session's own forget of its sign-in stops
    what its client keeps first. A knowledge base not reached over HTTP, or
    whose host is no host's name, is refused as session.construct-failed. *)

val begin_sign_in :
  xynolog_browser ->
  issuer:string ->
  random:(int -> string) ->
  redirect_uri:string ->
  target:[ `HttpEndpoint ] Models.t ->
  ?kb_id:string ->
  ?expected_did:Identifiers.Kb_did.t ->
  ?expected_name:string ->
  unit ->
  (string, Oauth.error) result

val complete_sign_in :
  xynolog_browser ->
  callback:string ->
  describe:
    (endpoint ->
    access:string ->
    ([ `KbDescription ] Models.t, Error_codes.Kb_identity.t) result) ->
  (Records.Sign_in_outcome.t, sign_in_error) result
(** Consumes the pending sign-in before exchanging the code. [describe] reads
    the verified knowledge-base description using the new credentials. *)
