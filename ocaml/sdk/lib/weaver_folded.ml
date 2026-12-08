(* Generated from protocol/specs/src/weaver/folded.json; do not edit.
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
       "The events of the record a Weaver's fold applies (WEAVER.md \194\167 \
        The fold). Applying an event is changing the graph as WEAVER.md \
        \194\167 The fold says that event changes it, and as \
        definitions/tables/weaver/fold_cases.ml states it. `events` is each \
        event the fold applies, a recorded event of \
        definitions/tables/bus/registry.ml (a `storedEvent` channel). Every \
        other event of a resource's log is taken as nothing: it changes \
        nothing in the graph, and its cursor passes it.";
     events =
       [
         "yield:created";
         "mark:archived";
         "mark:unarchived";
         "mark:added";
         "mark:removed";
         "mark:body-updated";
         "mark:entity-tag-added";
         "mark:entity-tag-removed";
       ];
   }
    : t)
