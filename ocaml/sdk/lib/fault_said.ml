(* Generated from protocol/specs/src/client/fault-words.json; do not edit.
   Regenerate: make generate (codegen/lib/fault_words/ocaml.ml) *)

let said : Fault.t -> string =
 fun fault ->
  match fault.reason with
  | Enums.Frame_refusal_reason.Lacks ->
      String.concat "" [ "it has no `"; fault.member; "`" ]
  | Enums.Frame_refusal_reason.Malformed ->
      if String.equal fault.member "" then "it is malformed"
      else String.concat "" [ "its `"; fault.member; "` is malformed" ]
[@@ocaml.doc
  "What every SDK says of the fault, in the words of \
   protocol/specs/src/client/fault-words.json."]
