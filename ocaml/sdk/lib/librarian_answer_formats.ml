(* Generated from protocol/specs/src/librarian/answer-formats.json; do not edit.
   Regenerate: make generate (codegen/lib/case_data/ocaml.ml) *)

type formats_item = { name : string; about : string; element : Yojson.Safe.t }

let formats_item_json (r : formats_item) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("name", (fun s -> `String s) r.name);
         Option.Some ("about", (fun s -> `String s) r.about);
         Option.Some ("element", Fun.id r.element);
       ])

type t = { comment : string; formats : formats_item list }

let t_json (r : t) =
  `Assoc
    (List.filter_map Fun.id
       [
         Option.Some ("$comment", (fun s -> `String s) r.comment);
         Option.Some
           ("formats", (fun l -> `List (List.map formats_item_json l)) r.formats);
       ])

let table : t =
  ({
     comment =
       "What the Librarian asks a model to answer in (LIBRARIAN.md \194\167 \
        The prompts): the JSON Schema of one element of the array a prompt \
        asks for. `formats` has one row for each prompt \
        definitions/tables/librarian/prompt_cases.ml's `elements` names, named \
        by it. Each `element` is the schema `elements` names for its prompt \
        (librarian/elements/) without its `$schema` and `$id`: a provider is \
        handed the schema's body, and nothing that names it, written as it is \
        here, member for member.";
     formats =
       [
         ({
            name = "score";
            about =
              "A score: a candidate's number as `candidate`, and how well it \
               answers the reference as `score`.";
            element =
              `Assoc
                [
                  ("type", `String "object");
                  ( "properties",
                    `Assoc
                      [
                        ("candidate", `Assoc [ ("type", `String "number") ]);
                        ("score", `Assoc [ ("type", `String "number") ]);
                      ] );
                  ("required", `List [ `String "candidate"; `String "score" ]);
                  ("additionalProperties", `Bool false);
                ];
          }
           : formats_item);
         ({
            name = "reference-suggestions";
            about =
              "A suggestion of what to look at next for a reference, as \
               `suggestion`.";
            element =
              `Assoc
                [
                  ("type", `String "object");
                  ( "properties",
                    `Assoc
                      [ ("suggestion", `Assoc [ ("type", `String "string") ]) ]
                  );
                  ("required", `List [ `String "suggestion" ]);
                  ("additionalProperties", `Bool false);
                ];
          }
           : formats_item);
       ];
   }
    : t)
