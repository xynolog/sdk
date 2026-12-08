(* Generated from protocol/specs/src/librarian/followed.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type t = { comment : string; signals : string list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "signals",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.signals );
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "signals" ] members in
      let* v_comment = required string "$comment" members in
      let* v_signals = required (list string) "signals" members in
      Ok ({ comment = v_comment; signals = v_signals } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The signals a Librarian follows (LIBRARIAN.md \194\167 What it \
        answers, \194\167 The two waits). Following a signal is naming its \
        channel on the Librarian's stream and noting each frame of it the \
        moment it is delivered, behind no request, as how far another \
        service's store has got for a resource; a signal whose payload is not \
        its channel's is logged and passed by. `signals` is each channel it \
        follows, a channel of definitions/tables/bus/registry.ml, and none is \
        a recorded event. It follows no other.";
     signals = [ "weave:applied"; "smelt:settled" ];
   }
    : t)
