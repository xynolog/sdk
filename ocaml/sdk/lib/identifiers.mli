(* Generated from protocol/specs/src/identifiers/kinds.json and the kinds' required shapes; do not edit.
   Regenerate: make generate (codegen/lib/identifiers/ocaml.ml) *)

module Resource_id : sig
  type t

  val of_string : string -> (t, string) result
  val to_string : t -> string
  val compare : t -> t -> int
  val equal : t -> t -> bool
end

module Annotation_id : sig
  type t

  val of_string : string -> (t, string) result
  val to_string : t -> string
  val compare : t -> t -> int
  val equal : t -> t -> bool
end

module Job_id : sig
  type t

  val of_string : string -> (t, string) result
  val to_string : t -> string
  val compare : t -> t -> int
  val equal : t -> t -> bool
end

module User_id : sig
  type t

  val of_string : string -> (t, string) result
  val to_string : t -> string
  val compare : t -> t -> int
  val equal : t -> t -> bool
end

module Principal_did : sig
  type t

  val of_string : string -> (t, string) result
  val to_string : t -> string
  val compare : t -> t -> int
  val equal : t -> t -> bool
end

module Kb_did : sig
  type t

  val of_string : string -> (t, string) result
  val to_string : t -> string
  val compare : t -> t -> int
  val equal : t -> t -> bool
end

module Conversation_id : sig
  type t

  val of_string : string -> (t, string) result
  val to_string : t -> string
  val compare : t -> t -> int
  val equal : t -> t -> bool
end

module Turn_id : sig
  type t

  val of_string : string -> (t, string) result
  val to_string : t -> string
  val compare : t -> t -> int
  val equal : t -> t -> bool
end

module Run_id : sig
  type t

  val of_string : string -> (t, string) result
  val to_string : t -> string
  val compare : t -> t -> int
  val equal : t -> t -> bool
end

module Call_id : sig
  type t

  val of_string : string -> (t, string) result
  val to_string : t -> string
  val compare : t -> t -> int
  val equal : t -> t -> bool
end
