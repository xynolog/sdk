val byte_source_of : string -> Records.Byte_source.t
(** [byte_source_of bytes] is a produced source of [bytes], whole: each opening
    reads them from the first byte, and its length is theirs. *)
