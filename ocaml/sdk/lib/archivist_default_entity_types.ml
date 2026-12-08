(* Generated from protocol/specs/src/archivist/default-entity-types.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type t = { comment : string; entity_types : string list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "entityTypes",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.entity_types
           );
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "entityTypes" ] members in
      let* v_comment = required string "$comment" members in
      let* v_entity_types = required (list string) "entityTypes" members in
      Ok ({ comment = v_comment; entity_types = v_entity_types } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The vocabulary an Archivist seeds at boot (ARCHIVIST.md \194\167 Boot \
        and shutdown, step 8): each of `entityTypes` that the `__system__` \
        stream has not recorded is added, in this order, as a \
        `frame:entity-type-added` sent by the knowledge base itself \
        (`did:web:<domain>`), before the Archivist subscribes to its channels; \
        its facts are the first it publishes.";
     entity_types =
       [
         "Person";
         "Organization";
         "Location";
         "Event";
         "Concept";
         "Product";
         "Technology";
         "Date";
         "Author";
       ];
   }
    : t)
