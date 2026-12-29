(** How a record of {!Records} reads an object's members, the gateway having
    decoded the object as the record's schema, and writes them back: each read
    names the member it reads, and the members no read named are the [extra] of
    a record Protocol states holds other members. *)

type t

val start : (string * Yojson.Raw.t) list -> t

val fields_of : Yojson.Raw.t -> (string * Yojson.Raw.t) list
(** An object's members. *)

val string : Yojson.Raw.t -> string
val bool : Yojson.Raw.t -> bool

val int : Yojson.Raw.t -> int
(** An integer as the schema reads one: 1.0 is an integer. *)

val float : Yojson.Raw.t -> float
val enum : (string -> 'a option) -> Yojson.Raw.t -> 'a
val list : (Yojson.Raw.t -> 'a) -> Yojson.Raw.t -> 'a list
val nullable : (Yojson.Raw.t -> 'a) -> Yojson.Raw.t -> 'a option

val record : ((string * Yojson.Raw.t) list -> 'a) -> Yojson.Raw.t -> 'a
(** An object a record of its own reads. *)

val map : (Yojson.Raw.t -> 'a) -> Yojson.Raw.t -> (string * 'a) list
(** An object of members each of whose values [read] reads, by name. *)

val enum_map :
  (string -> 'key option) ->
  (Yojson.Raw.t -> 'a) ->
  Yojson.Raw.t ->
  ('key * 'a) list
(** An object of members each of whose values [read] reads, by the enum's value
    its name is. *)

val tabled : (Yojson.Safe.t -> ('a, 'error) result) -> Yojson.Raw.t -> 'a
(** A table record, which its own reader reads. *)

val raw : Yojson.Raw.t -> Yojson.Raw.t
(** A member kept as its JSON, numbers exactly. *)

val required : t -> (Yojson.Raw.t -> 'a) -> string -> 'a
val optional : t -> (Yojson.Raw.t -> 'a) -> string -> 'a Types.presence

val maybe : t -> (Yojson.Raw.t -> 'a) -> string -> 'a option
(** A member that may be absent but not null; the decoder refuses its null. *)

val rest : t -> (string * Yojson.Raw.t) list
(** The members no read named, in the object's order. *)

val json_string : string -> Yojson.Raw.t
val json_bool : bool -> Yojson.Raw.t
val json_int : int -> Yojson.Raw.t

val number_text : float -> string
(** A finite float as ECMA-262's Number::toString writes it (RFC 8785, 3.2.2.3);
    [Invalid_argument] for a float no JSON number is. *)

val decimal_text : float -> string
(** A finite float in the digits {!number_text} writes it in, and never with an
    exponent: what a fragment's [viewrect] holds, which has no form for one. *)

val json_float : float -> Yojson.Raw.t

val json_number : [ `Intlit of string | `Floatlit of string ] -> Yojson.Raw.t
(** A number read as its literal, written as the float nearest it by
    [number_text]: [3.0] as [3], [9007199254740993] as [9007199254740992]. A
    literal past every finite float, as [1e400], whose nearest float is
    infinite, raises [number_text]'s [Invalid_argument]: no JSON number is it.
*)

val read_number : [ `Intlit of string | `Floatlit of string ] -> Yojson.Raw.t
(** A number as a reader holds it: as [json_number] writes it, but a literal
    past every finite float kept as read. *)

val json_numbers :
  ([ `Intlit of string | `Floatlit of string ] -> Yojson.Raw.t) ->
  Yojson.Raw.t ->
  Yojson.Raw.t
(** [value] with each number in it as [number] gives it. *)

val json_enum : ('a -> string) -> 'a -> Yojson.Raw.t
val json_list : ('a -> Yojson.Raw.t) -> 'a list -> Yojson.Raw.t
val json_nullable : ('a -> Yojson.Raw.t) -> 'a option -> Yojson.Raw.t
val json_raw : Yojson.Raw.t -> Yojson.Raw.t
val json_map : ('a -> Yojson.Raw.t) -> (string * 'a) list -> Yojson.Raw.t

val json_enum_map :
  ('key -> string) -> ('a -> Yojson.Raw.t) -> ('key * 'a) list -> Yojson.Raw.t

val json_safe : Yojson.Safe.t -> Yojson.Raw.t
(** A value as JSON, each number written as the float nearest it by
    [number_text]: an integer past 2^53 in magnitude as that float, as every
    Xynolog SDK writes a number a payload carries. [Invalid_argument] for one
    past every finite float, as for a NaN or infinite float. *)

val json_tabled : ('a -> Yojson.Safe.t) -> 'a -> Yojson.Raw.t
val present : ('a -> Yojson.Raw.t) -> 'a Types.presence -> Yojson.Raw.t option

(** What a member of a union admits, as its schema states it: the kind of value,
    the members an object of it requires, every member it allows if it is
    closed, the values a member may take, and every value it admits if it says.
*)
type kind =
  | Text_kind
  | Integer_kind
  | Number_kind
  | Boolean_kind
  | List_kind
  | Object_kind
  | Null_kind
  | Any_kind

type literal =
  | Text_value of string
  | Integer_value of int
  | Boolean_value of bool

type signature = {
  kind : kind;
  required : string list;
  allowed : string list option;
  fixed : (string * literal list) list;
  values : literal list option;
}

val member : signature list list -> Yojson.Raw.t -> int
(** The one member of a union, by the signatures of each, that admits a value of
    the union: no two admit one value. *)

val write : (string * Yojson.Raw.t option) list -> Yojson.Raw.t
(** The members stated, each but the absent. *)

val write_open :
  (string * Yojson.Raw.t option) list ->
  (string * Yojson.Raw.t) list ->
  Yojson.Raw.t
(** The members stated, each but the absent, and then those of the extra that no
    stated one names: a record Protocol states holds other members. *)
