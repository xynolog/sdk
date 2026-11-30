(** How {!Selector} reads and writes a branch's members: each read takes the
    member it names, and a write states each member once. A member no read names
    is dropped, as no selector's schema says it holds other members. *)

type t

val start : (string * Yojson.Safe.t) list -> t
val ( let* ) : ('a, 'e) result -> ('a -> ('b, 'e) result) -> ('b, 'e) result
val malformed : string -> ('a, Fault.t) result
val string : string -> Yojson.Safe.t -> (string, Fault.t) result
val integer : string -> Yojson.Safe.t -> (Z.t, Fault.t) result
val integer_at_least : int -> string -> Yojson.Safe.t -> (Z.t, Fault.t) result

val required :
  t ->
  (string -> Yojson.Safe.t -> ('a, Fault.t) result) ->
  string ->
  ('a, Fault.t) result

val optional :
  t ->
  (string -> Yojson.Safe.t -> ('a, Fault.t) result) ->
  string ->
  ('a option, Fault.t) result

val json_string : string -> Yojson.Safe.t
val json_integer : Z.t -> Yojson.Safe.t

val write : (string * Yojson.Safe.t option) list -> Yojson.Safe.t
(** The stated members that are present. *)
