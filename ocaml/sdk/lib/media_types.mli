type text_source = Decode | Pdf_text_layer | No_text

val base : string -> string

val clone_format : string option -> string
(** The format of a clone of a resource whose display is of this media type,
    none when it has no display: the same one, bare, when it can be authored,
    and plain text otherwise. *)

val text_source : string -> text_source
val yields_geometry : string -> bool
val derives_text : string -> bool

val storage_file_name : name:string -> format:string -> string option
(** A file name made from a resource's title, for whoever proposes where its
    content goes, or none for a format the registry has no row for. A title with
    no letter a to z and no digit gives the extension alone, a hidden file's
    name, which a knowledge base refuses. *)
