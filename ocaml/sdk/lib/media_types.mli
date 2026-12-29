type text_source = Decode | Derived | No_text

val base : string -> string

val clone_format : string option -> string
(** The format of a clone of a resource whose display is of this media type,
    none when it has no display: the same one, bare, when it can be authored,
    and plain text otherwise. *)

val text_source : string -> text_source

val yields_geometry : string -> bool
(** Whether a format's text comes with where each run of it is on a page. *)

val derives_text : string -> bool
(** Whether a format's text is derived by reading its bytes: the text a resource
    whose display is of this format has as a file of its own, its anchored text.
*)

val storage_file_name : name:string -> format:string -> string option
(** A file name made from a resource's title, for whoever proposes where its
    content goes, or none for a format the registry has no row for. A title with
    no letter a to z and no digit gives the extension alone, a hidden file's
    name, which a knowledge base refuses. *)
