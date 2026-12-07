(* Generated from protocol/specs/src/librarian/followed.json; do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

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
