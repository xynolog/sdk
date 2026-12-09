val parse : string -> (Yojson.Raw.t, string) result
(** Parse strict JSON, preserving the lexical form of numbers. A string holding
    a raw character below U+0020, in a value or a member's name, is no JSON, and
    so is a number whose text IEEE 754's rounding takes past the greatest finite
    double ([1e400], an integer of 400 digits). *)

val parse_line : string -> (Yojson.Raw.t, string) result
(** A stream's data line, as {!parse} reads it but holding a number past the
    greatest finite double as its text: the stream refuses the frame that holds
    one, [malformed] at the member that holds it, where off the stream it is no
    JSON. *)

val read : string -> (Yojson.Safe.t, string) result
(** Strict JSON, as {!parse} reads it, held as a [Yojson.Safe.t]: the one way a
    JSON text received, stored or carried in a token is read. *)

val write : Yojson.Safe.t -> string
(** [value] as JSON text, each number as ECMA-262's Number::toString writes the
    float nearest it (RFC 8785, 3.2.2.3), as every Xynolog SDK writes one: [3],
    not [3.0]; [1e-7], not [1e-07]; negative zero as [0]; an integer past 2^53
    in magnitude as the float nearest it, [9007199254740992] for
    [9007199254740993]. [Invalid_argument] for a NaN or infinite float, or an
    [`Intlit] past every finite float, which no JSON number is. *)
