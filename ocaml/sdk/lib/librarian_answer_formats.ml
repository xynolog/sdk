(* Generated from protocol/specs/src/librarian/answer-formats.json; do not edit.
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
       "What the Librarian asks a model to answer in (LIBRARIAN.md \194\167 \
        The prompts): the JSON Schema of one element of the array a prompt \
        asks for. `formats` has one row for each prompt \
        definitions/tables/librarian/prompt_cases.ml's `elements` names, named \
        by it. Each `element` is the schema `elements` names for its prompt \
        (librarian/elements/) without its `$schema` and `$id`: a provider is \
        handed the schema's body, and nothing that names it, written as it is \
        here, member for member, but for OpenAI, whose form of it is \
        definitions/tables/inference/driver_cases.ml's.";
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
