val strict : past_double_held:bool -> string -> (Yojson.Raw.t, string) result
(** [source] as strict JSON, each number held as its text. A string holding a
    raw character below U+0020, in a value or a member's name, is no JSON. A
    number whose text IEEE 754's rounding takes past the greatest finite double
    is no JSON unless [past_double_held], as a stream's data line holds it: the
    stream refuses the frame that holds one, [malformed] at the member that
    holds it. *)
