val primary_representation :
  Records.Resource_descriptor.t -> Records.Representation.t option
(** A resource's display, its content: the representation whose [rel] is
    [Display], wherever it is listed. None for a resource with no display, for
    no other stands in for it. *)

val primary_media_type : Records.Resource_descriptor.t -> string option
(** The media type of a resource's {!primary_representation}, as it is stated.
*)

val entity_types : Records.Resource_descriptor.t -> string list
(** The entity types a resource states, in its order: none when it states none.
*)

val anchored_text_checksum :
  Records.Resource_descriptor.t ->
  (string, Records.Anchored_text_absent.t) result
(** The checksum of the anchored text a reader of the resource takes, or why
    there is none to take. The one to take says it was read from the display's
    bytes, wherever it is listed. One read from other bytes would put its words
    where they are not, and is passed over. There is none to take of a display
    whose media type has no anchored text ([No_map]), nor where none was read
    from its bytes ([Not_yet]). *)

val unpack_anchored_text :
  string -> (Records.Extraction_outcome.t, Request_failure.t) result
(** The bytes of an anchored text unpacked: the text with an item for each word,
    in the file's order, and what the file says of how it was read; or the
    decline that says why there is none. A file is taken whole or refused whole:
    one that is no JSON, that is not of the shape [PageAnchoredText], or that
    has a word which is no stretch of its text is a failure of the transport,
    [Error]. *)
