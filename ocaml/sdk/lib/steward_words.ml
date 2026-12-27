(* Generated from protocol/specs/src/steward/words.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type word = Resource | Archived | Content | Textual | Text

let word_value = function
  | (Resource : word) -> "resource"
  | (Archived : word) -> "archived"
  | (Content : word) -> "content"
  | (Textual : word) -> "textual"
  | (Text : word) -> "text"

let word_json v = `String (word_value v)

let word_of_value = function
  | "resource" -> Some (Resource : word)
  | "archived" -> Some (Archived : word)
  | "content" -> Some (Content : word)
  | "textual" -> Some (Textual : word)
  | "text" -> Some (Text : word)
  | _ -> None

type of_item = Resource | Content

let of_item_value = function
  | (Resource : of_item) -> "resource"
  | (Content : of_item) -> "content"

let of_item_json v = `String (of_item_value v)

let of_item_of_value = function
  | "resource" -> Some (Resource : of_item)
  | "content" -> Some (Content : of_item)
  | _ -> None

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

type made_by = { job_type : job_type; yields : job_yield option }

let made_by_json (r : made_by) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("jobType", job_type_json r.job_type);
         Option.map (fun v -> ("yields", job_yield_json v)) r.yields;
       ])

let made_by_of_json : Yojson.Safe.t -> (made_by, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "jobType"; "yields" ] members in
      let* v_job_type = required (enum job_type_of_value) "jobType" members in
      let* v_yields = optional (enum job_yield_of_value) "yields" members in
      Ok ({ job_type = v_job_type; yields = v_yields } : made_by)
  | _ -> malformed ""

type predicates_item = {
  word : word;
  of_ : of_item list;
  means : string;
  made_by : made_by option;
}

let predicates_item_json (r : predicates_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("word", word_json r.word);
         Option.Some ("of", (fun l -> `List (List.map of_item_json l)) r.of_);
         Option.Some ("means", (fun s -> `String s) r.means);
         Option.map (fun v -> ("madeBy", made_by_json v)) r.made_by;
       ])

let predicates_item_of_json :
    Yojson.Safe.t -> (predicates_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "word"; "of"; "means"; "madeBy" ] members in
      let* v_word = required (enum word_of_value) "word" members in
      let* v_of_ = required (list (enum of_item_of_value)) "of" members in
      let* v_means = required string "means" members in
      let* v_made_by = optional (record made_by_of_json) "madeBy" members in
      Ok
        ({ word = v_word; of_ = v_of_; means = v_means; made_by = v_made_by }
          : predicates_item)
  | _ -> malformed ""

type people_item = { word : string; of_ : of_item list; means : string }

let people_item_json (r : people_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("word", (fun s -> `String s) r.word);
         Option.Some ("of", (fun l -> `List (List.map of_item_json l)) r.of_);
         Option.Some ("means", (fun s -> `String s) r.means);
       ])

let people_item_of_json : Yojson.Safe.t -> (people_item, Fault.t) Stdlib.result
    =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "word"; "of"; "means" ] members in
      let* v_word =
        required (constant (`String "creator") string) "word" members
      in
      let* v_of_ = required (list (enum of_item_of_value)) "of" members in
      let* v_means = required string "means" members in
      Ok ({ word = v_word; of_ = v_of_; means = v_means } : people_item)
  | _ -> malformed ""

type t = {
  comment : string;
  predicates : predicates_item list;
  people : people_item list;
}

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ( "predicates",
             (fun l -> `List (List.map predicates_item_json l)) r.predicates );
         Option.Some
           ("people", (fun l -> `List (List.map people_item_json l)) r.people);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "predicates"; "people" ] members in
      let* v_comment = required string "$comment" members in
      let* v_predicates =
        required (list (record predicates_item_of_json)) "predicates" members
      in
      let* v_people =
        required (list (record people_item_of_json)) "people" members
      in
      Ok
        ({ comment = v_comment; predicates = v_predicates; people = v_people }
          : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "The words a rule of the Steward's may use, and what each says \
        (STEWARD.md \194\167 The words). The list is closed: a rule made of \
        these words is no code, and a new word is a change of Protocol, with \
        cases in definitions/tables/steward/rule_cases.ml. A resource is one \
        the record has. A content is what a file holds: its bytes, by their \
        checksum, and the media type they are read as, which is taken without \
        its parameters and in lower case, since the record has it as it was \
        given.";
     predicates =
       [
         ({
            word = (Resource : word);
            of_ = [ (Resource : of_item) ];
            means = "The record has the resource r.";
            made_by = None;
          }
           : predicates_item);
         ({
            word = (Archived : word);
            of_ = [ (Resource : of_item) ];
            means = "r is archived.";
            made_by = None;
          }
           : predicates_item);
         ({
            word = (Content : word);
            of_ = [ (Resource : of_item); (Content : of_item) ];
            means =
              "c is what r's display holds now. A resource with no display has \
               none.";
            made_by = None;
          }
           : predicates_item);
         ({
            word = (Textual : word);
            of_ = [ (Content : of_item) ];
            means =
              "A file of c's media type has a text: its `textSource` in \
               definitions/tables/media_types/registry.ml is `decode` or \
               `derived`. A `text/` type that has no row there is decoded, and \
               any other that has none has no text.";
            made_by = None;
          }
           : predicates_item);
         ({
            word = (Text : word);
            of_ = [ (Resource : of_item); (Content : of_item) ];
            means =
              "r has the text of c. Where the `textSource` of c's media type \
               is `decode`, c is its own text. Where it is `derived`, r has an \
               anchored text whose `contentChecksum` is c's, whoever added it \
               and with whatever it was read. A decline is one: it says why \
               there are no words.";
            made_by =
              Some
                ({
                   job_type = (Yield : job_type);
                   yields = Some (Anchored_text : job_yield);
                 }
                  : made_by);
          }
           : predicates_item);
       ];
     people =
       [
         ({
            word = "creator";
            of_ = [ (Resource : of_item) ];
            means =
              "Whoever is behind r: the `creator` of the first event of its \
               log, its `yield:created` or its `yield:cloned`.";
          }
           : people_item);
       ];
   }
    : t)
