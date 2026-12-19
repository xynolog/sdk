(* Generated from protocol/specs/src/worker/answer-formats.json; do not edit.
   Regenerate: make generate (codegen/lib/ocaml_sdk/table_module.ml) *)

type formats_item = { name : string; about : string; element : Yojson.Safe.t }

let formats_item_json (r : formats_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("about", (fun s -> `String s) r.about);
         Option.Some ("element", Fun.id r.element);
       ])

let formats_item_of_json :
    Yojson.Safe.t -> (formats_item, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "name"; "about"; "element" ] members in
      let* v_name = required string "name" members in
      let* v_about = required string "about" members in
      let* v_element = required any "element" members in
      Ok
        ({ name = v_name; about = v_about; element = v_element } : formats_item)
  | _ -> malformed ""

type t = { comment : string; formats : formats_item list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ("formats", (fun l -> `List (List.map formats_item_json l)) r.formats);
       ])

let t_of_json : Yojson.Safe.t -> (t, Fault.t) Stdlib.result =
  let open Table_codec in
  function
  | `Assoc members ->
      let* () = only [ "$comment"; "formats" ] members in
      let* v_comment = required string "$comment" members in
      let* v_formats =
        required (list (record formats_item_of_json)) "formats" members
      in
      Ok ({ comment = v_comment; formats = v_formats } : t)
  | _ -> malformed ""

let table : t =
  ({
     comment =
       "What a Worker service asks a model to answer in (WORKER-SERVICE.md \
        \194\167 The request, \194\167 The five kinds of mark job): the JSON \
        Schema of one element of the array a detection asks for. `formats` has \
        one row for each motivation a `mark` job takes (MarkJobParams), named \
        by it, and `count`, the count a linking job asks of each piece beside \
        its extraction. A request asks for an array of `element`: on an Ollama \
        engine as `format`, `{\"type\": \"array\", \"items\": <element>}` \
        (D1), and on an Anthropic one as `output_config`, `{\"format\": \
        {\"type\": \"json_schema\", \"schema\": {\"type\": \"array\", \
        \"items\": <element>}}}` (D20), the element written as it is here, \
        member for member. What a Google, an OpenAI or a Together engine is \
        sent of each (D23 to D25) is made of it in \
        definitions/tables/inference/driver_cases.ml's `requests`. A \
        generation (a `yield` job) asks for no format: its answer is the \
        document.";
     formats =
       [
         ({
            name = "highlighting";
            about =
              "A highlight: the passage, and up to 64 characters before and \
               after it (K1).";
            element =
              `Assoc
                [
                  ("type", `String "object");
                  ( "properties",
                    `Assoc
                      [
                        ("exact", `Assoc [ ("type", `String "string") ]);
                        ("prefix", `Assoc [ ("type", `String "string") ]);
                        ("suffix", `Assoc [ ("type", `String "string") ]);
                      ] );
                  ("required", `List [ `String "exact" ]);
                  ("additionalProperties", `Bool false);
                ];
          }
           : formats_item);
         ({
            name = "commenting";
            about =
              "A comment: the passage, the comment, and what stands before and \
               after (K2).";
            element =
              `Assoc
                [
                  ("type", `String "object");
                  ( "properties",
                    `Assoc
                      [
                        ("exact", `Assoc [ ("type", `String "string") ]);
                        ("comment", `Assoc [ ("type", `String "string") ]);
                        ("prefix", `Assoc [ ("type", `String "string") ]);
                        ("suffix", `Assoc [ ("type", `String "string") ]);
                      ] );
                  ("required", `List [ `String "exact"; `String "comment" ]);
                  ("additionalProperties", `Bool false);
                ];
          }
           : formats_item);
         ({
            name = "assessing";
            about =
              "An assessment: the passage, the assessment, and what stands \
               before and after (K3).";
            element =
              `Assoc
                [
                  ("type", `String "object");
                  ( "properties",
                    `Assoc
                      [
                        ("exact", `Assoc [ ("type", `String "string") ]);
                        ("assessment", `Assoc [ ("type", `String "string") ]);
                        ("prefix", `Assoc [ ("type", `String "string") ]);
                        ("suffix", `Assoc [ ("type", `String "string") ]);
                      ] );
                  ("required", `List [ `String "exact"; `String "assessment" ]);
                  ("additionalProperties", `Bool false);
                ];
          }
           : formats_item);
         ({
            name = "linking";
            about =
              "A mention: the passage, the entity type it is a mention of, and \
               what stands before and after (K4).";
            element =
              `Assoc
                [
                  ("type", `String "object");
                  ( "properties",
                    `Assoc
                      [
                        ("exact", `Assoc [ ("type", `String "string") ]);
                        ("entityType", `Assoc [ ("type", `String "string") ]);
                        ("prefix", `Assoc [ ("type", `String "string") ]);
                        ("suffix", `Assoc [ ("type", `String "string") ]);
                      ] );
                  ("required", `List [ `String "exact"; `String "entityType" ]);
                  ("additionalProperties", `Bool false);
                ];
          }
           : formats_item);
         ({
            name = "tagging";
            about =
              "A passage of the category asked for, and what stands before and \
               after (K7).";
            element =
              `Assoc
                [
                  ("type", `String "object");
                  ( "properties",
                    `Assoc
                      [
                        ("exact", `Assoc [ ("type", `String "string") ]);
                        ("prefix", `Assoc [ ("type", `String "string") ]);
                        ("suffix", `Assoc [ ("type", `String "string") ]);
                      ] );
                  ("required", `List [ `String "exact" ]);
                  ("additionalProperties", `Bool false);
                ];
          }
           : formats_item);
         ({
            name = "count";
            about =
              "The count a linking job asks of a piece beside its extraction: \
               how many mentions of the type it holds (K4). It states no \
               `minimum` and no `maximum`, which not every provider takes in a \
               schema: the Worker reads a whole number of 0 or more, and \
               anything else as no count (K6).";
            element =
              `Assoc
                [
                  ("type", `String "object");
                  ( "properties",
                    `Assoc [ ("count", `Assoc [ ("type", `String "integer") ]) ]
                  );
                  ("required", `List [ `String "count" ]);
                  ("additionalProperties", `Bool false);
                ];
          }
           : formats_item);
       ];
   }
    : t)
