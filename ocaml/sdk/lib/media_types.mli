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
(** The name content is stored under, or none for a format the registry has no
    row for. *)
