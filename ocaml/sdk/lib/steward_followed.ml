(* Generated from protocol/specs/src/steward/followed.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type t = { comment : string; events : string list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "events",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.events );
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "events" ] members in
      let* v_comment = required string "$comment" members in
      let* v_events = required (list string) "events" members in
      Ok ({ comment = v_comment; events = v_events } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The events of the record that have the Steward look at a resource \
        (STEWARD.md \194\167 When it looks): each that may have given it a \
        text, taken one from it, changed its display, or brought it in or out \
        of the archive. An event is a reason to look at the resource it names, \
        and nothing it says is acted on. One that is missed is made up for by \
        the next look at everything.";
     events =
       [
         "yield:created";
         "yield:cloned";
         "yield:updated";
         "yield:representation-added";
         "yield:representation-removed";
         "mark:archived";
         "mark:unarchived";
       ];
   }
    : t)
