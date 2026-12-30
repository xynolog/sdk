(* Generated from protocol/specs/src/steward/rules.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type steward_rule_part = { not : bool option; word : string; of_ : string list }

let steward_rule_part_json (r : steward_rule_part) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.map (fun v -> ("not", (fun b -> `Bool b) v)) r.not;
         Option.Some ("word", (fun s -> `String s) r.word);
         Option.Some
           ("of", (fun l -> `List (List.map (fun s -> `String s) l)) r.of_);
       ])

let steward_rule_part_of_json :
    Yojson.Safe.t -> (steward_rule_part, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "not"; "word"; "of" ] members in
      let* v_not = optional (constant (`Bool true) bool) "not" members in
      let* v_word = required string "word" members in
      let* v_of_ = required (list string) "of" members in
      Ok ({ not = v_not; word = v_word; of_ = v_of_ } : steward_rule_part)
  | _ -> malformed ""

type ways_item = { name : string; where : steward_rule_part list }

let ways_item_json (r : ways_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some
           ( "where",
             (fun l -> `List (List.map steward_rule_part_json l)) r.where );
       ])

let ways_item_of_json : Yojson.Safe.t -> (ways_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "where" ] members in
      let* v_name = required string "name" members in
      let* v_where =
        required (list (record steward_rule_part_of_json)) "where" members
      in
      Ok ({ name = v_name; where = v_where } : ways_item)
  | _ -> malformed ""

type definitions_item = {
  word : string;
  of_ : string list;
  ways : ways_item list;
}

let definitions_item_json (r : definitions_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("word", (fun s -> `String s) r.word);
         Option.Some
           ("of", (fun l -> `List (List.map (fun s -> `String s) l)) r.of_);
         Option.Some
           ("ways", (fun l -> `List (List.map ways_item_json l)) r.ways);
       ])

let definitions_item_of_json :
    Yojson.Safe.t -> (definitions_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "word"; "of"; "ways" ] members in
      let* v_word = required string "word" members in
      let* v_of_ = required (list string) "of" members in
      let* v_ways = required (list (record ways_item_of_json)) "ways" members in
      Ok ({ word = v_word; of_ = v_of_; ways = v_ways } : definitions_item)
  | _ -> malformed ""

type holds = { word : string; of_ : string list }

let holds_json (r : holds) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("word", (fun s -> `String s) r.word);
         Option.Some
           ("of", (fun l -> `List (List.map (fun s -> `String s) l)) r.of_);
       ])

let holds_of_json : Yojson.Safe.t -> (holds, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "word"; "of" ] members in
      let* v_word = required string "word" members in
      let* v_of_ = required (list string) "of" members in
      Ok ({ word = v_word; of_ = v_of_ } : holds)
  | _ -> malformed ""

type job_type = Mark | Yield

let job_type_value = function
  | (Mark : job_type) -> "mark"
  | (Yield : job_type) -> "yield"

let job_type_json v = `String (job_type_value v)

let job_type_of_value = function
  | "mark" -> Some (Mark : job_type)
  | "yield" -> Some (Yield : job_type)
  | _ -> None

type job_yield = Resource | Anchored_text

let job_yield_value = function
  | (Resource : job_yield) -> "resource"
  | (Anchored_text : job_yield) -> "anchored-text"

let job_yield_json v = `String (job_yield_value v)

let job_yield_of_value = function
  | "resource" -> Some (Resource : job_yield)
  | "anchored-text" -> Some (Anchored_text : job_yield)
  | _ -> None

type make = {
  job_type : job_type;
  yields : job_yield option;
  of_ : string list;
}

let make_json (r : make) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("jobType", job_type_json r.job_type);
         Option.map (fun v -> ("yields", job_yield_json v)) r.yields;
         Option.Some
           ("of", (fun l -> `List (List.map (fun s -> `String s) l)) r.of_);
       ])

let make_of_json : Yojson.Safe.t -> (make, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "jobType"; "yields"; "of" ] members in
      let* v_job_type = required (enum job_type_of_value) "jobType" members in
      let* v_yields = optional (enum job_yield_of_value) "yields" members in
      let* v_of_ = required (list string) "of" members in
      Ok ({ job_type = v_job_type; yields = v_yields; of_ = v_of_ } : make)
  | _ -> malformed ""

type for_ = { word : string; of_ : string list }

let for__json (r : for_) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("word", (fun s -> `String s) r.word);
         Option.Some
           ("of", (fun l -> `List (List.map (fun s -> `String s) l)) r.of_);
       ])

let for__of_json : Yojson.Safe.t -> (for_, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "word"; "of" ] members in
      let* v_word =
        required (constant (`String "creator") string) "word" members
      in
      let* v_of_ = required (list string) "of" members in
      Ok ({ word = v_word; of_ = v_of_ } : for_)
  | _ -> malformed ""

type retry = { count : int; every_ms : int }

let retry_json (r : retry) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("count", (fun n -> `Int n) r.count);
         Option.Some ("everyMs", (fun n -> `Int n) r.every_ms);
       ])

let retry_of_json : Yojson.Safe.t -> (retry, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "count"; "everyMs" ] members in
      let* v_count = required int "count" members in
      let* v_every_ms = required int "everyMs" members in
      Ok ({ count = v_count; every_ms = v_every_ms } : retry)
  | _ -> malformed ""

type rules_item = {
  name : string;
  where : steward_rule_part list;
  holds : holds;
  make : make;
  for_ : for_;
  retry : retry;
}

let rules_item_json (r : rules_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some
           ( "where",
             (fun l -> `List (List.map steward_rule_part_json l)) r.where );
         Option.Some ("holds", holds_json r.holds);
         Option.Some ("make", make_json r.make);
         Option.Some ("for", for__json r.for_);
         Option.Some ("retry", retry_json r.retry);
       ])

let rules_item_of_json : Yojson.Safe.t -> (rules_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only [ "name"; "where"; "holds"; "make"; "for"; "retry" ] members
      in
      let* v_name = required string "name" members in
      let* v_where =
        required (list (record steward_rule_part_of_json)) "where" members
      in
      let* v_holds = required (record holds_of_json) "holds" members in
      let* v_make = required (record make_of_json) "make" members in
      let* v_for_ = required (record for__of_json) "for" members in
      let* v_retry = required (record retry_of_json) "retry" members in
      Ok
        ({
           name = v_name;
           where = v_where;
           holds = v_holds;
           make = v_make;
           for_ = v_for_;
           retry = v_retry;
         }
          : rules_item)
  | _ -> malformed ""

type t = {
  comment : string;
  definitions : definitions_item list;
  rules : rules_item list;
  pause_after_count : int;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "definitions",
             (fun l -> `List (List.map definitions_item_json l)) r.definitions
           );
         Option.Some
           ("rules", (fun l -> `List (List.map rules_item_json l)) r.rules);
         Option.Some ("pauseAfterCount", (fun n -> `Int n) r.pause_after_count);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () =
        only [ "$comment"; "definitions"; "rules"; "pauseAfterCount" ] members
      in
      let* v_comment = required string "$comment" members in
      let* v_definitions =
        required (list (record definitions_item_of_json)) "definitions" members
      in
      let* v_rules =
        required (list (record rules_item_of_json)) "rules" members
      in
      let* v_pause_after_count = required int "pauseAfterCount" members in
      Ok
        ({
           comment = v_comment;
           definitions = v_definitions;
           rules = v_rules;
           pause_after_count = v_pause_after_count;
         }
          : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The rules by which the Steward asks for jobs (STEWARD.md \194\167 The \
        rules). A rule is an implication and what makes its conclusion so: \
        wherever `where` is so, `holds` must be, and where it is not, `make` \
        is asked for. Each is whole, and knows of no other. Its words are the \
        facts of definitions/tables/steward/words.ml, and those that are \
        defined here, by the ways for each to be so. STEWARD.md shows each \
        rule and each definition as it is printed from here, and the compiler \
        refuses a page that shows it otherwise. The Steward carries out what \
        is here, and knows no rule and no word that is defined by its name.";
     definitions =
       [
         ({
            word = "textual";
            of_ = [ "c" ];
            ways =
              [
                ({
                   name = "own";
                   where =
                     [
                       ({ not = None; word = "decoded"; of_ = [ "c" ] }
                         : steward_rule_part);
                     ];
                 }
                  : ways_item);
                ({
                   name = "read";
                   where =
                     [
                       ({ not = None; word = "derived"; of_ = [ "c" ] }
                         : steward_rule_part);
                     ];
                 }
                  : ways_item);
              ];
          }
           : definitions_item);
         ({
            word = "text";
            of_ = [ "r"; "c" ];
            ways =
              [
                ({
                   name = "own";
                   where =
                     [
                       ({ not = None; word = "content"; of_ = [ "r"; "c" ] }
                         : steward_rule_part);
                       ({ not = None; word = "decoded"; of_ = [ "c" ] }
                         : steward_rule_part);
                     ];
                 }
                  : ways_item);
                ({
                   name = "read";
                   where =
                     [
                       ({ not = None; word = "derived"; of_ = [ "c" ] }
                         : steward_rule_part);
                       ({ not = None; word = "anchored"; of_ = [ "r"; "c" ] }
                         : steward_rule_part);
                     ];
                 }
                  : ways_item);
              ];
          }
           : definitions_item);
       ];
     rules =
       [
         ({
            name = "resource-text";
            where =
              [
                ({ not = None; word = "resource"; of_ = [ "r" ] }
                  : steward_rule_part);
                ({ not = Some true; word = "archived"; of_ = [ "r" ] }
                  : steward_rule_part);
                ({ not = None; word = "content"; of_ = [ "r"; "c" ] }
                  : steward_rule_part);
                ({ not = None; word = "textual"; of_ = [ "c" ] }
                  : steward_rule_part);
              ];
            holds = ({ word = "text"; of_ = [ "r"; "c" ] } : holds);
            make =
              ({
                 job_type = (Yield : job_type);
                 yields = Some (Anchored_text : job_yield);
                 of_ = [ "r"; "c" ];
               }
                : make);
            for_ = ({ word = "creator"; of_ = [ "r" ] } : for_);
            retry = ({ count = 3; every_ms = 86400000 } : retry);
          }
           : rules_item);
       ];
     pause_after_count = 3;
   }
    : t)
