val parse : string -> (Yojson.Raw.t, string) result
(** Parse strict JSON, preserving the lexical form of numbers. *)

val write : Yojson.Safe.t -> string
(** [value] as JSON text, each number as ECMA-262's Number::toString writes it
    (RFC 8785, 3.2.2.3), as every Xynolog SDK writes one: [3], not [3.0];
    [1e-7], not [1e-07]; negative zero as [0]. [Invalid_argument] for a NaN or
    infinite float, which no JSON number is. *)

val write_indented : Yojson.Safe.t -> string
(** [value] as a file every Xynolog SDK shares holds it, the sign-in store's
    [tokens.json], as JavaScript's [JSON.stringify(value, null, 2)] lays it out:
    numbers as {!write} writes them; strings with only the quotation mark, the
    backslash and the control characters escaped, DEL and U+2028 raw; each
    object's members sorted by key at every depth; each member and item on its
    own line indented two spaces a level, ["key": value]; and one newline at the
    end. *)
