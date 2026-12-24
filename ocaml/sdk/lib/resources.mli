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
