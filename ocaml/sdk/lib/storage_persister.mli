(** A kept query's values in a session storage: one document under one key,
    protocol/specs/src/session/stored.json's [cacheDocument], each entry a key,
    its value and when that value was received. *)

(** What a document's entries are keyed by: a resource's id, an annotation's id,
    or, for a query that keeps one entry, the whole key. *)
type _ key =
  | Resource_id : Identifiers.Resource_id.t key
  | Annotation_id : Identifiers.Annotation_id.t key
  | Whole : unit key

type 'value value
(** A shape of the protocol a kept value is: a type generated from a component
    schema, an id among them, a list of one, or a text, a boolean, an integer or
    a number. Only these make one, so no other type is kept. *)

val model : 'schema Models.descriptor -> 'schema Models.t value
val list : 'value value -> 'value list value
val string : string value
val bool : bool value
val int : int value
val float : float value

val read : 'value value -> Yojson.Raw.t -> ('value, Fault.t) result
(** A value held to the Required table as its shape states it, and read as the
    table reads it. A list with one item at fault is at fault. *)

val json : 'value value -> 'value -> Yojson.Raw.t

type ('key, 'value) t

val make :
  storage:Storage.t ->
  key:string ->
  clock:Clock.t ->
  'key key ->
  'value value ->
  ('key, 'value) t
(** The document under [key] of [storage], its entries keyed and valued as the
    witnesses say. *)

val load : ('key, 'value) t -> ('key * 'value) list
(** The entries the document keeps. A document whose structure is not
    [cacheDocument]'s keeps nothing: no JSON, no object, a version that is not
    the number the table states, entries that are no list, or an entry that is
    not a key, a value and a stamp that is a whole number of at least 0. An
    entry whose key does not read alone, or whose value has a fault, is skipped,
    and the rest are kept. Of two entries with one key, the later is kept. *)

val save : ('key, 'value) t -> ('key * 'value) list -> unit
(** Writes [entries] as the document, in place of what it held. An entry whose
    value is the one last loaded or saved for its key keeps that value's stamp;
    any other is stamped with the clock's wall time, in milliseconds. A document
    larger than maxStoredBytesCount (protocol/specs/src/client/timing.json)
    loses the entries that have gone longest without a new value, until it fits.
    Raises what the storage raises when it refuses the write. *)

type persistence = { storage : Storage.t; kb_id : string; person_key : string }
(** Where a client keeps what its queries hold for one person on one knowledge
    base: each query refresh.json marks persisted under {!cache_key}, and where
    its stream was under {!last_event_id_key}. *)

val person_key : string -> string
(** The key of the person a did names: the unpadded base64url SHA-256 of its
    UTF-8, never the did itself. *)

val cache_key : persistence -> string -> string
(** The key the query of a name is kept under. *)

val last_event_id_key : persistence -> string
(** The key where the knowledge base's stream was is kept under. *)
