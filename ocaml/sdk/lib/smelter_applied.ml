(* Generated from protocol/specs/src/smelter/applied.json; do not edit.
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
       "The events of the record a Smelter applies (SMELTER.md \194\167 What \
        it follows, \194\167 What each event does). Applying an event is doing \
        to the index, and to the anchored-text store, what SMELTER.md \194\167 \
        What each event does says that event does, as the Smelter takes its \
        resource's log in order. `events` is each event it applies, a recorded \
        event of definitions/tables/bus/registry.ml (a `storedEvent` channel). \
        Every other event of the record is taken as nothing: it changes \
        nothing, is not counted among the events processed, and its cursor \
        passes it.";
     events =
       [
         "yield:created";
         "yield:cloned";
         "yield:updated";
         "yield:representation-added";
         "mark:archived";
         "mark:unarchived";
         "mark:added";
         "mark:body-updated";
         "mark:removed";
         "mark:entity-tag-added";
         "mark:entity-tag-removed";
       ];
   }
    : t)
