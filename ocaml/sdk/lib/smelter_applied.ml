(* Generated from protocol/specs/src/smelter/applied.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type bus_registry_kind = Resource | Vocabulary | Principal | Conversation

let bus_registry_kind_value = function
  | (Resource : bus_registry_kind) -> "resource"
  | (Vocabulary : bus_registry_kind) -> "vocabulary"
  | (Principal : bus_registry_kind) -> "principal"
  | (Conversation : bus_registry_kind) -> "conversation"

let bus_registry_kind_json v = `String (bus_registry_kind_value v)

let bus_registry_kind_of_value = function
  | "resource" -> Some (Resource : bus_registry_kind)
  | "vocabulary" -> Some (Vocabulary : bus_registry_kind)
  | "principal" -> Some (Principal : bus_registry_kind)
  | "conversation" -> Some (Conversation : bus_registry_kind)
  | _ -> None

type t = {
  comment : string;
  follows : bus_registry_kind list;
  events : string list;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "follows",
             (fun l -> `List (List.map bus_registry_kind_json l)) r.follows );
         Option.Some
           ( "events",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.events );
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "follows"; "events" ] members in
      let* v_comment = required string "$comment" members in
      let* v_follows =
        required (list (enum bus_registry_kind_of_value)) "follows" members
      in
      let* v_events = required (list string) "events" members in
      Ok ({ comment = v_comment; follows = v_follows; events = v_events } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The events of the record a Smelter applies (SMELTER.md \194\167 What \
        it follows, \194\167 What each event does). Applying an event is doing \
        to the index, and to the anchored-text store, what SMELTER.md \194\167 \
        What each event does says that event does, as the Smelter takes its \
        resource's log in order. `follows` is the logs it follows, by what \
        they are of, and `events` each event it applies, a recorded event of \
        definitions/tables/bus/registry.ml (a `storedEvent` channel) in a log \
        of a kind it follows. Every other event of a log it follows is taken \
        as nothing: it changes nothing, is not counted among the events \
        processed, and its cursor passes it.";
     follows = [ (Resource : bus_registry_kind) ];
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
