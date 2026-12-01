val of_string : string -> Records.Byte_source.t
(** [of_string bytes] is a produced source of [bytes], whole: each opening reads
    them from the first byte, and its length is theirs. *)
