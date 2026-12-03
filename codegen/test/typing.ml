(* What [Typing] proves of a union's members, and of the patterns that tell
   texts apart: two members no value of which is the other's are a union,
   and two that may be one value are refused. *)

open Xynolog_codegen
open Fixture

let union members =
  Printf.sprintf {|{"oneOf": [%s]}|} (String.concat ", " members)

let typed schemas =
  let typing =
    Typing.make (definitions schemas) ~roots:[ "U" ] ~identifiers:[]
      ~value_docs:[]
  in
  ignore (typing.find "U");
  ""

let pattern p = Printf.sprintf {|{"type": "string", "pattern": %S}|} p

let object_ required properties =
  Printf.sprintf {|{"type": "object", "required": [%s], "properties": {%s}%s}|}
    (String.concat ", " (List.map (Printf.sprintf "%S") required))
    (String.concat ", "
       (List.map (fun (k, v) -> Printf.sprintf "%S: %s" k v) properties))

let closed = {|, "additionalProperties": false|}
let check what expected actual = Alcotest.(check bool) what expected actual

let apart_by_pattern_only schemas =
  let typing =
    Typing.make (definitions schemas) ~roots:[ "U" ] ~identifiers:[]
      ~value_docs:[]
  in
  match (typing.find "U").form with
  | Typing.Union u -> Typing.apart_by_pattern_only u
  | _ -> Alcotest.fail "U is no union"

(* [name]'s declaration among [schemas], rooted on it. *)
let declared name schemas =
  (Typing.make (definitions schemas) ~roots:[ name ] ~identifiers:[]
     ~value_docs:[])
    .find
    name

let parameters (ps : Typing.parameter list) =
  List.map (fun (p : Typing.parameter) -> (p.name, p.bound)) ps

let stated_parameters = Alcotest.(list (pair string (option string)))

(* A record generic over [R], its results each an R. *)
let search_state =
  {|{"type": "object", "x-xynolog-typeParameters": ["R"],
     "properties": {"results": {"type": "array",
                                "items": {"x-xynolog-typeParameter": "R"}},
                    "isSearching": {"type": "boolean"}},
     "required": ["results", "isSearching"], "additionalProperties": false}|}

(* A union generic over [C], a [Bound], whose last branch holds one. *)
let job_event =
  {|{"x-xynolog-typeParameters": ["C"], "discriminator": {"propertyName": "kind"},
     "oneOf": [
       {"type": "object", "properties": {"kind": {"type": "string", "enum": ["progress"]},
                                         "data": {"type": "integer"}},
        "required": ["kind", "data"], "additionalProperties": false},
       {"type": "object", "properties": {"kind": {"type": "string", "enum": ["complete"]},
                                         "data": {"$ref": "Bound.json",
                                                  "x-xynolog-typeParameter": "C"}},
        "required": ["kind", "data"], "additionalProperties": false}]}|}

let bound = {|{"type": "object", "properties": {"id": {"type": "string"}}}|}

let generics =
  [
    case "a record's members hold its type parameter" (fun () ->
        let d = declared "S" [ ("S", search_state) ] in
        Alcotest.check stated_parameters "S's"
          [ ("R", None) ]
          (parameters d.parameters);
        match d.form with
        | Record { members = [ results; _ ]; _ } -> (
            match results.ty with
            | List (Parameter { name = "R"; bound = None }) -> ()
            | _ -> Alcotest.fail "results holds no list of R")
        | _ -> Alcotest.fail "S is no record of two members");
    case "a parameter stated beside a $ref is bound by it, in place too"
      (fun () ->
        let d = declared "J" [ ("J", job_event); ("Bound", bound) ] in
        Alcotest.check stated_parameters "J's"
          [ ("C", Some "Bound") ]
          (parameters d.parameters);
        match d.form with
        | Union { branches = [ progress; complete ]; _ } -> (
            match (progress.ty, complete.ty) with
            | Inline p, Inline c ->
                Alcotest.check stated_parameters "progress holds none" []
                  (parameters p.parameters);
                Alcotest.check stated_parameters "complete holds C"
                  [ ("C", Some "Bound") ]
                  (parameters c.parameters)
            | _ -> Alcotest.fail "the branches are not in place")
        | _ -> Alcotest.fail "J is no union of two branches");
    case "a member that is the SDK's own error, and a stream of bytes"
      (fun () ->
        (match
           (declared "F"
              [
                ( "F",
                  {|{"type": "object", "properties": {"error": {"x-xynolog-sdkError": true}},
                     "required": ["error"], "additionalProperties": false}|}
                );
              ])
             .form
         with
        | Record { members = [ { ty = Sdk_error; _ } ]; _ } -> ()
        | _ -> Alcotest.fail "F's error is not the SDK's own");
        match
          (declared "B"
             [
               ( "B",
                 {|{"type": "string", "format": "binary", "x-xynolog-stream": true}|}
               );
             ])
            .form
        with
        | Alias Stream -> ()
        | _ -> Alcotest.fail "B is no stream");
    case "a type parameter its schema does not state is refused"
      (refused "S holds the type parameter R, which it does not state"
         (fun () ->
           ignore
             (declared "S"
                [
                  ( "S",
                    {|{"type": "object", "properties": {"r": {"x-xynolog-typeParameter": "R"}}}|}
                  );
                ]);
           ""));
    case "a type parameter nothing holds is refused"
      (refused "S states the type parameter T, which nothing it holds is"
         (fun () ->
           ignore
             (declared "S"
                [
                  ( "S",
                    {|{"type": "object", "x-xynolog-typeParameters": ["T"],
                       "properties": {"r": {"type": "string"}}}|}
                  );
                ]);
           ""));
  ]

let cases =
  [
    case "members only a pattern tells apart are named" (fun () ->
        Alcotest.(check (option (pair string string)))
          "the members"
          (Some ("A", "B"))
          (apart_by_pattern_only
             [
               ("U", union [ {|{"$ref": "A.json"}|}; {|{"$ref": "B.json"}|} ]);
               ("A", pattern "^a-[0-9]+$");
               ("B", pattern "^b-[0-9]+$");
             ]));
    case "members a value they state tells apart need no pattern" (fun () ->
        Alcotest.(check (option (pair string string)))
          "the members" None
          (apart_by_pattern_only
             [
               ("U", union [ {|{"$ref": "A.json"}|}; {|{"$ref": "B.json"}|} ]);
               ("A", object_ [ "kind" ] [ ("kind", {|{"enum": ["a"]}|}) ] "");
               ("B", object_ [ "kind" ] [ ("kind", {|{"enum": ["b"]}|}) ] "");
             ]));
    case "members of no kind in common are a union" (fun () ->
        ignore
          (typed
             [
               ("U", union [ {|{"type": "integer"}|}; {|{"type": "boolean"}|} ]);
             ]));
    case "texts whose patterns share no text are a union" (fun () ->
        ignore
          (typed
             [
               ("U", union [ {|{"$ref": "A.json"}|}; {|{"$ref": "B.json"}|} ]);
               ("A", pattern "^a-[0-9]+$");
               ("B", pattern "^b-[0-9]+$");
             ]));
    case "objects that state apart values of a member they require are a union"
      (fun () ->
        ignore
          (typed
             [
               ("U", union [ {|{"$ref": "A.json"}|}; {|{"$ref": "B.json"}|} ]);
               ("A", object_ [ "kind" ] [ ("kind", {|{"enum": ["a"]}|}) ] "");
               ("B", object_ [ "kind" ] [ ("kind", {|{"enum": ["b"]}|}) ] "");
             ]));
    case "an object that requires what a closed one admits not is apart"
      (fun () ->
        ignore
          (typed
             [
               ("U", union [ {|{"$ref": "A.json"}|}; {|{"$ref": "B.json"}|} ]);
               ("A", object_ [ "a" ] [ ("a", {|{"type": "string"}|}) ] closed);
               ("B", object_ [ "b" ] [ ("b", {|{"type": "string"}|}) ] closed);
             ]));
    case "two members that may be one value are refused"
      (refused "U: its members A and B may be one value" (fun () ->
           typed
             [
               ("U", union [ {|{"$ref": "A.json"}|}; {|{"$ref": "B.json"}|} ]);
               ("A", object_ [ "a" ] [ ("a", {|{"type": "string"}|}) ] "");
               ("B", object_ [ "b" ] [ ("b", {|{"type": "string"}|}) ] "");
             ]));
    case "texts whose patterns share a text are refused"
      (refused "U: its members A and B may be one value" (fun () ->
           typed
             [
               ("U", union [ {|{"$ref": "A.json"}|}; {|{"$ref": "B.json"}|} ]);
               ("A", pattern "^a");
               ("B", pattern "b$");
             ]));
    case "a list that states no items is refused"
      (refused "U: a list that states no items" (fun () ->
           typed [ ("U", {|{"type": "array"}|}) ]));
    case "a list in place that states no items is refused"
      (refused "U.list: a list that states no items" (fun () ->
           typed [ ("U", object_ [] [ ("list", {|{"type": "array"}|}) ] "") ]));
    case "typings joined declare each schema as the typing that declares it"
      (fun () ->
        let typing schemas =
          Typing.make (definitions schemas) ~roots:(List.map fst schemas)
            ~identifiers:[] ~value_docs:[]
        in
        let text = {|{"type": "string"}|} in
        let joined =
          Typing.joined
            [
              typing [ ("Text", text) ];
              typing
                [
                  ("Text", text);
                  ( "Texts",
                    {|{"type": "array", "items": {"$ref": "Text.json"}}|} );
                ];
            ]
        in
        Alcotest.(check (list string)) "names" [ "Text"; "Texts" ] joined.names;
        Alcotest.(check (list string))
          "holders" [ "Text"; "Texts" ]
          (List.filter (Typing.holds_another joined) joined.names));
    case "two typings that declare a schema otherwise are refused"
      (refused "two typings declare the schema Text otherwise" (fun () ->
           let typing schema =
             Typing.make
               (definitions [ ("Text", schema) ])
               ~roots:[ "Text" ] ~identifiers:[] ~value_docs:[]
           in
           ignore
             (Typing.joined
                [
                  typing {|{"type": "string"}|}; typing {|{"type": "integer"}|};
                ]);
           ""));
    case "patterns anchored at both ends are read to their end" (fun () ->
        check "disjoint" true (Text_patterns.disjoint "^[a-z]+$" "^[0-9]+$");
        check "a text both admit" false (Text_patterns.disjoint "^[a-z]+$" "^x");
        check "unanchored, any text holds both" false
          (Text_patterns.disjoint "a" "b"));
    case "a value a pattern refuses is apart from it" (fun () ->
        check "refused" true (Text_patterns.refuses "^t-[0-9]+$" "t-x");
        check "admitted" false (Text_patterns.refuses "^t-[0-9]+$" "t-12");
        check "past ASCII" true (Text_patterns.refuses "^[a-z]+$" "é"));
    case "a pattern admits a shortest text of ASCII" (fun () ->
        Alcotest.(check (option string))
          "letters, then digits" (Some "p-a-0")
          (Text_patterns.admitted "^p-.+-[0-9]+$");
        Alcotest.(check (option string))
          "none past ASCII alone" None
          (Text_patterns.admitted "^[^\x00-\x7f]$"));
    case "a pattern of a form it does not read proves nothing" (fun () ->
        check "lookahead" false (Text_patterns.disjoint "^(?=a)" "^b$"));
    case "a text of one value is a value of its own in a union, named for it"
      (fun () ->
        match
          (declared "U"
             [
               ( "U",
                 union
                   [
                     {|{"type": "string", "const": "refused"}|};
                     object_ [ "readWithout" ]
                       [
                         ( "readWithout",
                           {|{"type": "array", "items": {"type": "string"}}|} );
                       ]
                       closed;
                   ] );
             ])
            .form
        with
        | Typing.Union { branches = [ refused; _ ]; _ } -> (
            Alcotest.(check string) "variant" "Refused" refused.variant;
            check "admits that value alone" false
              (Typing.admits_only_text refused);
            match refused.ty with
            | Typing.Inline { form = Typing.Enum { values; _ }; _ } ->
                check "its one value" true
                  (values = [ Schema.String_literal "refused" ])
            | _ -> Alcotest.fail "the refused branch is no enumeration")
        | _ -> Alcotest.fail "U is no union of two branches");
    case "a schema of a text or an integer bounds the integer alone" (fun () ->
        match
          (declared "U"
             [
               ( "U",
                 {|{"type": ["string", "integer"], "maximum": 9007199254740991}|}
               );
             ])
            .form
        with
        | Typing.Union { branches; _ } ->
            Alcotest.(check (list string))
              "variants" [ "Text"; "Integer" ]
              (List.map (fun (b : Typing.branch) -> b.variant) branches)
        | _ -> Alcotest.fail "U is no union");
    case
      "a schema holds a value of another where it is a scalar, a list or a \
       map, of one vocabulary, and JSON" (fun () ->
        let schemas =
          [
            ("Text", {|{"type": "string"}|});
            ("Numbers", {|{"type": "array", "items": {"type": "integer"}}|});
            ( "Names",
              {|{"type": "object", "additionalProperties": {"type": "string"}}|}
            );
            ( "Bytes",
              {|{"type": "string", "format": "binary", "x-xynolog-stream": true}|}
            );
            ("Reads", {|{"type": "array", "items": {"$ref": "Bytes.json"}}|});
            ( "Codes",
              {|{"type": "string", "x-xynolog-codes": ["busRequest", "transport"]}|}
            );
            ("Kind", {|{"type": "string", "enum": ["a", "b"]}|});
            ("Same", {|{"$ref": "Text.json"}|});
            ( "Pair",
              object_ [ "text" ] [ ("text", {|{"$ref": "Text.json"}|}) ] closed
            );
          ]
        in
        let typing =
          Typing.make (definitions schemas) ~roots:(List.map fst schemas)
            ~identifiers:[] ~value_docs:[]
        in
        Alcotest.(check (list string))
          "holders"
          [ "Names"; "Numbers"; "Text" ]
          (List.filter
             (Typing.holds_another typing)
             (List.sort String.compare typing.names)));
  ]

let () = Alcotest.run "typing" [ ("typing", cases); ("generics", generics) ]
