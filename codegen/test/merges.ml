(* The generator's allOf merge on the cases each keyword's rule decides. *)

open Xynolog_codegen

let reference name =
  { Decode.target = "./" ^ name ^ ".json"; file = ""; pointer = "" }

(* The references here name schemas by path, so they need no index of [$id]s. *)
let ids = Result.get_ok (Decode.ids [])
let layer fields = Schema.Schema fields
let text_layer = { Schema.empty with type_ = Some [ String ] }
let text = layer text_layer
let named name = layer { Schema.empty with ref_ = Some (reference name) }
let all_of parts = layer { Schema.empty with all_of = Some parts }

let named_by (r : Decode.reference) =
  Filename.remove_extension (Filename.basename r.target)

let find definitions name =
  match List.assoc_opt name definitions with
  | Some s -> Ok s
  | None -> Error ("unknown schema reference: " ^ name)

let find_referenced definitions r = find definitions (named_by r)

let merge ?(definitions = [ ("Text", text) ]) left right =
  Normalize.normalize ids
    ~find:(find_referenced definitions)
    (all_of [ left; right ])

let outcome =
  Alcotest.result
    (Alcotest.testable
       (fun f s ->
         Format.pp_print_string f
           (Yojson.Safe.to_string (Schema.runtime (Schema s))))
       ( = ))
    Alcotest.string

let merged label left right expected =
  Alcotest.check outcome label (Ok expected) (merge (layer left) (layer right))

let refused label left right =
  Alcotest.(check bool)
    label true
    (Result.is_error (merge (layer left) (layer right)))

let keywords () =
  Alcotest.check outcome "a reference merged with what it names is that"
    (Ok text_layer)
    (merge (named "Text") text);
  let bounds =
    [
      ("minimum", (fun n -> { Schema.empty with minimum = Some n }), 2.);
      ("maximum", (fun n -> { Schema.empty with maximum = Some n }), 1.);
    ]
  in
  List.iter
    (fun (label, bound, expected) ->
      merged label (bound 1.) (bound 2.) (bound expected))
    bounds;
  let counts =
    [
      ("minLength", (fun n -> { Schema.empty with min_length = Some n }), 2);
      ("maxLength", (fun n -> { Schema.empty with max_length = Some n }), 1);
      ("minItems", (fun n -> { Schema.empty with min_items = Some n }), 2);
      ("maxItems", (fun n -> { Schema.empty with max_items = Some n }), 1);
      ( "maxProperties",
        (fun n -> { Schema.empty with max_properties = Some n }),
        1 );
    ]
  in
  List.iter
    (fun (label, bound, expected) ->
      merged label (bound 1) (bound 2) (bound expected))
    counts;
  let enum values =
    {
      Schema.empty with
      enum = Some (List.map (fun v -> Schema.String_literal v) values);
    }
  in
  merged "an enum is what both admit"
    (enum [ "a"; "b" ])
    (enum [ "b"; "c" ])
    (enum [ "b" ]);
  refused "an enum both admit nothing of" (enum [ "a" ]) (enum [ "b" ]);
  let closed b =
    { Schema.empty with additional_properties = Some (Schema.Boolean_schema b) }
  in
  merged "a closed object stays closed" (closed false) (closed true)
    (closed false);
  let unique b = { Schema.empty with unique_items = Some b } in
  merged "unique items stay unique" (unique true) (unique false) (unique true);
  let required names = { Schema.empty with required = Some names } in
  merged "required is each part's, once" (required [ "a" ])
    (required [ "b"; "a" ])
    (required [ "a"; "b" ]);
  let stating properties = { Schema.empty with properties = Some properties } in
  let long = layer { Schema.empty with min_length = Some 2 } in
  merged
    "properties keep the order the parts state them in, one two parts state \
     differently the allOf of both in the first's place"
    (stating [ ("b", text); ("a", text) ])
    (stating [ ("c", text); ("b", long) ])
    (stating [ ("b", all_of [ text; long ]); ("a", text); ("c", text) ]);
  let written_in file target =
    layer
      {
        Schema.empty with
        ref_ = Some { Decode.target; file; pointer = "/properties/a" };
      }
  in
  merged "a property two files refer to one schema for is the first's reference"
    (stating [ ("a", written_in "one/Left.json" "../Text.json") ])
    (stating [ ("a", written_in "Right.json" "./Text.json") ])
    (stating [ ("a", written_in "one/Left.json" "../Text.json") ]);
  refused "types that differ" text_layer
    { Schema.empty with type_ = Some [ Boolean ] };
  let agreeing =
    [
      ("pattern", fun v -> { Schema.empty with pattern = Some v });
      ("oneOf", fun v -> { Schema.empty with one_of = Some [ named v ] });
      ("anyOf", fun v -> { Schema.empty with any_of = Some [ named v ] });
      ("items", fun v -> { Schema.empty with items = Some (named v) });
    ]
  in
  List.iter
    (fun (label, stated) ->
      merged (label ^ " stated alike") (stated "a") (stated "a") (stated "a");
      refused (label ^ " stated otherwise") (stated "a") (stated "b"))
    agreeing;
  Alcotest.(check bool)
    "a schema that is a part of itself" true
    (Result.is_error
       (Normalize.normalize ids
          ~find:(find_referenced [ ("Cycle", all_of [ named "Cycle" ]) ])
          (all_of [ named "Cycle" ])))

let object_ properties =
  layer
    { Schema.empty with type_ = Some [ Object ]; properties = Some properties }

let schema =
  Alcotest.testable
    (fun f s ->
      Format.pp_print_string f (Yojson.Safe.to_string (Schema.runtime s)))
    ( = )

let written = Alcotest.result schema Alcotest.string

(* A schema that closes what its [$ref] and its [allOf] compose, as
   [Normalize.closed] reads it. *)
let closed_cases () =
  let members = object_ [ ("a", text) ] in
  let closing parts =
    {
      Schema.empty with
      ref_ = Some (reference "Members");
      all_of = Some parts;
      unevaluated_properties = Some (Schema.Boolean_schema false);
      defs = Some [ ("Members", members) ];
    }
  in
  let closed s =
    Normalize.closed ids ~find:(find_referenced [ ("Members", members) ]) s
  in
  Alcotest.check outcome
    "what it composes, closed by additionalProperties, without its $defs"
    (Ok
       {
         Schema.empty with
         type_ = Some [ Object ];
         properties = Some [ ("a", text); ("b", text) ];
         additional_properties = Some (Schema.Boolean_schema false);
       })
    (closed (closing [ object_ [ ("b", text) ] ]));
  Alcotest.(check bool)
    "a composition that is no one object is refused" true
    (Result.is_error
       (closed (closing [ layer { Schema.empty with one_of = Some [ text ] } ])));
  Alcotest.(check bool)
    "a schema closed twice is refused" true
    (Result.is_error
       (closed
          {
            (closing []) with
            additional_properties = Some (Schema.Boolean_schema false);
          }));
  Alcotest.check written
    "each branch of a union that closes what it composes, as its one object"
    (Ok
       (layer
          {
            Schema.empty with
            one_of =
              Some
                [
                  layer
                    {
                      Schema.empty with
                      type_ = Some [ Object ];
                      properties = Some [ ("a", text); ("b", text) ];
                      additional_properties = Some (Schema.Boolean_schema false);
                    };
                  text;
                ];
          }))
    (Normalize.closed_within ids
       ~find:(find_referenced [ ("Members", members) ])
       (layer
          {
            Schema.empty with
            one_of = Some [ layer (closing [ object_ [ ("b", text) ] ]); text ];
          }))

(* [Normalize.shape_only] keeps a map's keys where a schema of their own
   names them, which is their type, and drops a bound on them, which no type
   holds. *)
let shape_cases () =
  let map_keyed keys =
    layer
      {
        Schema.empty with
        type_ = Some [ Object ];
        property_names = Some keys;
        additional_properties = Some text;
      }
  in
  let by_name = map_keyed (named "Key") in
  let bounded =
    map_keyed (layer { text_layer with pattern = Some "^[a-z]+$" })
  in
  let shape =
    Alcotest.testable
      (fun f s ->
        Format.pp_print_string f (Yojson.Safe.to_string (Schema.runtime s)))
      ( = )
  in
  Alcotest.check shape "keys named by a schema of their own are kept" by_name
    (Normalize.shape_only by_name);
  Alcotest.check shape "keys a bound states are dropped"
    (layer
       {
         Schema.empty with
         type_ = Some [ Object ];
         additional_properties = Some text;
       })
    (Normalize.shape_only bounded)

(* [Normalize.shape_only] drops a choice each of whose members only holds the
   object to its own members, by what a member of one of them holds too, and
   keeps a choice that says more. *)
let choice_cases () =
  let holding value =
    layer { Schema.empty with enum = Some [ Schema.String_literal value ] }
  in
  let params value =
    [ ("params", layer { Schema.empty with properties = Some value }) ]
  in
  let command one_of =
    layer
      {
        Schema.empty with
        type_ = Some [ Object ];
        properties = Some [ ("params", named "Params"); ("id", text) ];
        one_of;
      }
  in
  let without_id =
    {
      Schema.empty with
      properties = Some (params [ ("yields", holding "one") ]);
      not_ = Some (layer { Schema.empty with required = Some [ "id" ] });
    }
  and with_id =
    {
      Schema.empty with
      properties = Some (params [ ("yields", holding "another") ]);
      required = Some [ "id" ];
    }
  in
  let kept one_of =
    match Normalize.shape_only (command (Some one_of)) with
    | Schema { one_of; _ } -> Option.is_some one_of
    | Boolean_schema _ -> false
  in
  Alcotest.(check bool)
    "one that holds a member of a member" false
    (kept [ layer without_id; layer with_id ]);
  Alcotest.(check bool)
    "one that gives a member of a member a type" true
    (kept
       [
         layer without_id;
         layer { with_id with properties = Some (params [ ("yields", text) ]) };
       ])

let () =
  Alcotest.run "merges"
    [
      ( "each keyword",
        [ Alcotest.test_case "merged by its rule" `Quick keywords ] );
      ( "closed",
        [
          Alcotest.test_case "unevaluatedProperties closes one object" `Quick
            closed_cases;
        ] );
      ( "shape only",
        [
          Alcotest.test_case "a map's keys are kept where they are a type"
            `Quick shape_cases;
          Alcotest.test_case
            "a choice that only holds an object to its members is dropped"
            `Quick choice_cases;
        ] );
    ]
