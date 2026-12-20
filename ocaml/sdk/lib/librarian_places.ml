(* Generated from protocol/specs/src/librarian/places.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type t = {
  comment : string;
  requests : string list;
  at_once : int;
  waiting : int;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "requests",
             (fun l -> `List (List.map (fun s -> `String s) l)) r.requests );
         Option.Some ("atOnce", (fun n -> `Int n) r.at_once);
         Option.Some ("waiting", (fun n -> `Int n) r.waiting);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "requests"; "atOnce"; "waiting" ] members in
      let* v_comment = required string "$comment" members in
      let* v_requests = required (list string) "requests" members in
      let* v_at_once = required int "atOnce" members in
      let* v_waiting = required int "waiting" members in
      Ok
        ({
           comment = v_comment;
           requests = v_requests;
           at_once = v_at_once;
           waiting = v_waiting;
         }
          : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "How much a Librarian takes on at once (LIBRARIAN.md \194\167 Order). \
        Each channel of `requests` has places of its own: `atOnce` of its \
        requests are answered at once, at most, and `waiting` more wait, at \
        most, for one of those to end. A gather that waits for an earlier \
        gather of the same resource is one of the waiting. A request that \
        arrives while as many wait is not taken: it is answered at once on its \
        failure channel, with the row `busy` of \
        definitions/tables/librarian/messages.ml's `failures`. `requests` is \
        every request a Librarian answers but the two that ask for limits, \
        which read no store and make no generation.";
     requests =
       [
         "match:search-requested";
         "match:resources-requested";
         "gather:requested";
         "gather:resource-requested";
         "gather:summary-requested";
         "gather:referenced-by-requested";
       ];
     at_once = 8;
     waiting = 64;
   }
    : t)
