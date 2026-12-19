(* Generated from protocol/specs/src/client/fault-words.json; do not edit.
   Regenerate: make generate (codegen/lib/fault_words/ocaml.ml) *)

let rows : (Xynolog.Fault.t * string) list =
  [
    ( {
        Xynolog.Fault.member = "{member}";
        reason = Xynolog.Enums.Frame_refusal_reason.Lacks;
      },
      "it has no `{member}`" );
    ( {
        Xynolog.Fault.member = "{member}";
        reason = Xynolog.Enums.Frame_refusal_reason.Malformed;
      },
      "its `{member}` is malformed" );
    ( {
        Xynolog.Fault.member = "";
        reason = Xynolog.Enums.Frame_refusal_reason.Malformed;
      },
      "it is malformed" );
  ]
[@@ocaml.doc
  "Each kind of fault, its member the placeholder the table writes for one, \
   with what the table says of it."]
