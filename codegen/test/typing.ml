(* What [Typing] proves of a union's members, and of the patterns that tell
   texts apart: two members no value of which is the other's are a union,
   and two that may be one value are refused. *)

open Xynolog_codegen
open Fixture

let union members = Author.schema ~one_of:members ()

let typed schemas =
  let typing =
    Typing.make (definitions schemas) ~roots:[ "U" ] ~identifiers:[]
  in
  ignore (typing.find "U");
  ""

let pattern p = Author.schema ~type_:[ String ] ~pattern:p ()

(* An object of [properties] that requires [required], and admits others as
   [additional_properties] says. *)
let object_ required properties additional_properties =
  Author.schema ~type_:[ Object ] ~required ~properties ?additional_properties
    ()

let open_ = None
let closed = Some (Schema.Boolean_schema false)
let check what expected actual = Alcotest.(check bool) what expected actual

let apart_by_pattern_only schemas =
  let typing =
    Typing.make (definitions schemas) ~roots:[ "U" ] ~identifiers:[]
  in
  match (typing.find "U").form with
  | Typing.Union u -> Typing.apart_by_pattern_only u
  | _ -> Alcotest.fail "U is no union"

(* [name]'s declaration among [schemas], rooted on it. *)
let declared name schemas =
  (Typing.make (definitions schemas) ~roots:[ name ] ~identifiers:[]).find name

let parameters (ps : Typing.parameter list) =
  List.map (fun (p : Typing.parameter) -> (p.name, p.bound)) ps

let stated_parameters = Alcotest.(list (pair string (option string)))

(* A record generic over [R], its results each an R. *)
let search_state =
  Author.schema ~type_:[ Object ]
    ~properties:
      [
        ( "results",
          Author.schema ~type_:[ Array ]
            ~items:(Author.schema ~type_parameter:"R" ())
            () );
        ("isSearching", Author.schema ~type_:[ Boolean ] ());
      ]
    ~required:[ "results"; "isSearching" ]
    ~additional_properties:(Boolean_schema false) ~type_parameters:[ "R" ] ()

(* A union generic over [C], a [Bound], whose last branch holds one. *)
let job_event =
  Author.schema
    ~one_of:
      [
        Author.schema ~type_:[ Object ]
          ~properties:
            [
              ( "kind",
                Author.schema ~type_:[ String ]
                  ~enum:[ String_literal "progress" ]
                  () );
              ("data", Author.schema ~type_:[ Integer ] ());
            ]
          ~required:[ "kind"; "data" ]
          ~additional_properties:(Boolean_schema false) ();
        Author.schema ~type_:[ Object ]
          ~properties:
            [
              ( "kind",
                Author.schema ~type_:[ String ]
                  ~enum:[ String_literal "complete" ]
                  () );
              ( "data",
                Author.schema ~ref_:(Fixture.r "Bound.json") ~type_parameter:"C"
                  () );
            ]
          ~required:[ "kind"; "data" ]
          ~additional_properties:(Boolean_schema false) ();
      ]
    ~discriminator:{ Schema.property_name = "kind"; mapping = None }
    ~type_parameters:[ "C" ] ()

let bound =
  Author.schema ~type_:[ Object ]
    ~properties:[ ("id", Author.schema ~type_:[ String ] ()) ]
    ()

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
                  Author.schema ~type_:[ Object ]
                    ~properties:[ ("error", Author.schema ~sdk_error:() ()) ]
                    ~required:[ "error" ]
                    ~additional_properties:(Boolean_schema false) () );
              ])
             .form
         with
        | Record { members = [ { ty = Sdk_error; _ } ]; _ } -> ()
        | _ -> Alcotest.fail "F's error is not the SDK's own");
        match
          (declared "B"
             [
               ( "B",
                 Author.schema ~type_:[ String ] ~format:Binary ~stream:() () );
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
                    Author.schema ~type_:[ Object ]
                      ~properties:
                        [ ("r", Author.schema ~type_parameter:"R" ()) ]
                      () );
                ]);
           ""));
    case "a type parameter nothing holds is refused"
      (refused "S states the type parameter T, which nothing it holds is"
         (fun () ->
           ignore
             (declared "S"
                [
                  ( "S",
                    Author.schema ~type_:[ Object ]
                      ~properties:[ ("r", Author.schema ~type_:[ String ] ()) ]
                      ~type_parameters:[ "T" ] () );
                ]);
           ""));
  ]

(* A union told by [kind], whose first member's is one of the texts another
   schema lists. *)
let told =
  let member properties =
    Author.schema ~type_:[ Object ] ~properties ~required:[ "kind" ] ()
  in
  [
    ( "U",
      Author.schema
        ~one_of:
          [
            Author.schema ~ref_:(Fixture.r "File.json") ();
            Author.schema ~ref_:(Fixture.r "Text.json") ();
          ]
        ~discriminator:{ Schema.property_name = "kind"; mapping = None }
        () );
    ( "File",
      member [ ("kind", Author.schema ~ref_:(Fixture.r "FileKind.json") ()) ] );
    ( "FileKind",
      Author.schema ~type_:[ String ]
        ~enum:[ String_literal "source"; String_literal "copy" ]
        () );
    ( "Text",
      member
        [
          ( "kind",
            Author.schema ~type_:[ String ] ~enum:[ String_literal "text" ] ()
          );
        ] );
  ]

let unions =
  [
    case "a tag's values are read where another schema lists them" (fun () ->
        match (declared "U" told).form with
        | Union { tag = Some { property; values }; _ } ->
            Alcotest.(check string) "property" "kind" property;
            Alcotest.(check (list (list string)))
              "values"
              [ [ "source"; "copy" ]; [ "text" ] ]
              values
        | _ -> Alcotest.fail "U is no union told by a tag");
    case "a union beside members of its own is refused"
      (refused
         "Both: a union beside members of its own, which no type of it would \
          have" (fun () ->
           ignore
             (declared "Both"
                (( "Both",
                   Author.schema
                     ~all_of:
                       [
                         Author.schema ~ref_:(Fixture.r "U.json") ();
                         Author.schema ~type_:[ Object ]
                           ~properties:
                             [ ("file", Author.schema ~type_:[ String ] ()) ]
                           ();
                       ]
                     () )
                :: told));
           ""));
  ]

(* The names of the types [name] is composed of, where it is composed. *)
let composed_of name schemas =
  Option.map
    (fun (c : Typing.composition) ->
      List.map
        (function Typing.Named part -> part | _ -> "another type")
        c.parts)
    (declared name schemas).composition

let refusing_a_name =
  Author.schema ~not_:(Author.schema ~required:[ "name" ] ()) ()

let of_text =
  Author.schema ~type_:[ Object ]
    ~additional_properties:(Author.schema ~type_:[ String ] ())

let compositions =
  let check = Alcotest.(check (option (list string))) in
  [
    case "a map whose allOf only refuses is the map, composed of nothing"
      (fun () ->
        List.iter
          (fun all_of ->
            let schemas = [ ("M", of_text ~all_of ()) ] in
            check "M's parts" None (composed_of "M" schemas);
            match (declared "M" schemas).form with
            | Map { key = None; value = Scalar (Text _) } -> ()
            | _ -> Alcotest.fail "M is no map of texts")
          [ [ refusing_a_name ]; [ refusing_a_name; refusing_a_name ] ]);
    case "an allOf that names a type is composed of all its parts" (fun () ->
        check "C's parts"
          (Some [ "Bound"; "another type" ])
          (composed_of "C"
             [
               ( "C",
                 Author.schema
                   ~all_of:
                     [
                       Author.schema ~ref_:(Fixture.r "Bound.json") ();
                       refusing_a_name;
                     ]
                   () );
               ("Bound", bound);
             ]));
  ]

let cases =
  [
    case "members only a pattern tells apart are named" (fun () ->
        Alcotest.(check (option (pair string string)))
          "the members"
          (Some ("A", "B"))
          (apart_by_pattern_only
             [
               ( "U",
                 union
                   [
                     Author.schema ~ref_:(Fixture.r "A.json") ();
                     Author.schema ~ref_:(Fixture.r "B.json") ();
                   ] );
               ("A", pattern "^a-[0-9]+$");
               ("B", pattern "^b-[0-9]+$");
             ]));
    case "members a value they state tells apart need no pattern" (fun () ->
        Alcotest.(check (option (pair string string)))
          "the members" None
          (apart_by_pattern_only
             [
               ( "U",
                 union
                   [
                     Author.schema ~ref_:(Fixture.r "A.json") ();
                     Author.schema ~ref_:(Fixture.r "B.json") ();
                   ] );
               ( "A",
                 object_ [ "kind" ]
                   [ ("kind", Author.schema ~enum:[ String_literal "a" ] ()) ]
                   open_ );
               ( "B",
                 object_ [ "kind" ]
                   [ ("kind", Author.schema ~enum:[ String_literal "b" ] ()) ]
                   open_ );
             ]));
    case "members of no kind in common are a union" (fun () ->
        ignore
          (typed
             [
               ( "U",
                 union
                   [
                     Author.schema ~type_:[ Integer ] ();
                     Author.schema ~type_:[ Boolean ] ();
                   ] );
             ]));
    case "texts whose patterns share no text are a union" (fun () ->
        ignore
          (typed
             [
               ( "U",
                 union
                   [
                     Author.schema ~ref_:(Fixture.r "A.json") ();
                     Author.schema ~ref_:(Fixture.r "B.json") ();
                   ] );
               ("A", pattern "^a-[0-9]+$");
               ("B", pattern "^b-[0-9]+$");
             ]));
    case "objects that state apart values of a member they require are a union"
      (fun () ->
        ignore
          (typed
             [
               ( "U",
                 union
                   [
                     Author.schema ~ref_:(Fixture.r "A.json") ();
                     Author.schema ~ref_:(Fixture.r "B.json") ();
                   ] );
               ( "A",
                 object_ [ "kind" ]
                   [ ("kind", Author.schema ~enum:[ String_literal "a" ] ()) ]
                   open_ );
               ( "B",
                 object_ [ "kind" ]
                   [ ("kind", Author.schema ~enum:[ String_literal "b" ] ()) ]
                   open_ );
             ]));
    case "an object that requires what a closed one admits not is apart"
      (fun () ->
        ignore
          (typed
             [
               ( "U",
                 union
                   [
                     Author.schema ~ref_:(Fixture.r "A.json") ();
                     Author.schema ~ref_:(Fixture.r "B.json") ();
                   ] );
               ( "A",
                 object_ [ "a" ]
                   [ ("a", Author.schema ~type_:[ String ] ()) ]
                   closed );
               ( "B",
                 object_ [ "b" ]
                   [ ("b", Author.schema ~type_:[ String ] ()) ]
                   closed );
             ]));
    case "two members that may be one value are refused"
      (refused "U: its members A and B may be one value" (fun () ->
           typed
             [
               ( "U",
                 union
                   [
                     Author.schema ~ref_:(Fixture.r "A.json") ();
                     Author.schema ~ref_:(Fixture.r "B.json") ();
                   ] );
               ( "A",
                 object_ [ "a" ]
                   [ ("a", Author.schema ~type_:[ String ] ()) ]
                   open_ );
               ( "B",
                 object_ [ "b" ]
                   [ ("b", Author.schema ~type_:[ String ] ()) ]
                   open_ );
             ]));
    case "texts whose patterns share a text are refused"
      (refused "U: its members A and B may be one value" (fun () ->
           typed
             [
               ( "U",
                 union
                   [
                     Author.schema ~ref_:(Fixture.r "A.json") ();
                     Author.schema ~ref_:(Fixture.r "B.json") ();
                   ] );
               ("A", pattern "^a");
               ("B", pattern "b$");
             ]));
    case "a list that states no items is refused"
      (refused "U: a list that states no items" (fun () ->
           typed [ ("U", Author.schema ~type_:[ Array ] ()) ]));
    case "a list in place that states no items is refused"
      (refused "U.list: a list that states no items" (fun () ->
           typed
             [
               ( "U",
                 object_ []
                   [ ("list", Author.schema ~type_:[ Array ] ()) ]
                   open_ );
             ]));
    case "any value, held to what its schema says of an item and a member"
      (fun () ->
        let itself = Author.schema ~ref_:(r "./U.json") () in
        let typing =
          Typing.make
            (definitions
               [
                 ( "U",
                   Author.schema
                     ~type_:[ Object; Array; String; Number; Boolean; Null ]
                     ~items:itself ~additional_properties:itself () );
               ])
            ~roots:[ "U" ] ~identifiers:[]
        in
        check "is a type of its own" true
          ((typing.find "U").form = Typing.Alias Any);
        check "holds a value of another" true (Typing.holds_another typing "U"));
    case "a value of some types and not every one is refused"
      (refused "a schema of several types the generator does not know"
         (fun () ->
           typed
             [
               ( "U",
                 Author.schema
                   ~type_:[ String; Number; Boolean ]
                   ~items:(Author.schema ~type_:[ String ] ())
                   () );
             ]));
    case "typings joined declare each schema as the typing that declares it"
      (fun () ->
        let typing schemas =
          Typing.make (definitions schemas) ~roots:(List.map fst schemas)
            ~identifiers:[]
        in
        let text = Author.schema ~type_:[ String ] () in
        let joined =
          Typing.joined
            [
              typing [ ("Text", text) ];
              typing
                [
                  ("Text", text);
                  ( "Texts",
                    Author.schema ~type_:[ Array ]
                      ~items:(Author.schema ~ref_:(Fixture.r "Text.json") ())
                      () );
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
               ~roots:[ "Text" ] ~identifiers:[]
           in
           ignore
             (Typing.joined
                [
                  typing (Author.schema ~type_:[ String ] ());
                  typing (Author.schema ~type_:[ Integer ] ());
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
                     Author.schema ~type_:[ String ]
                       ~const:(String_literal "refused") ();
                     object_ [ "readWithout" ]
                       [
                         ( "readWithout",
                           Author.schema ~type_:[ Array ]
                             ~items:(Author.schema ~type_:[ String ] ())
                             () );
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
                 Author.schema ~type_:[ String; Integer ]
                   ~maximum:9007199254740991. () );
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
            ("Text", Author.schema ~type_:[ String ] ());
            ( "Numbers",
              Author.schema ~type_:[ Array ]
                ~items:(Author.schema ~type_:[ Integer ] ())
                () );
            ( "Names",
              Author.schema ~type_:[ Object ]
                ~additional_properties:(Author.schema ~type_:[ String ] ())
                () );
            ( "Bytes",
              Author.schema ~type_:[ String ] ~format:Binary ~stream:() () );
            ( "Reads",
              Author.schema ~type_:[ Array ]
                ~items:(Author.schema ~ref_:(Fixture.r "Bytes.json") ())
                () );
            ( "Codes",
              Author.schema ~type_:[ String ]
                ~codes:[ "busRequest"; "transport" ]
                () );
            ( "Kind",
              Author.schema ~type_:[ String ]
                ~enum:[ String_literal "a"; String_literal "b" ]
                () );
            ("Same", Author.schema ~ref_:(Fixture.r "Text.json") ());
            ( "Pair",
              object_ [ "text" ]
                [ ("text", Author.schema ~ref_:(Fixture.r "Text.json") ()) ]
                closed );
          ]
        in
        let typing =
          Typing.make (definitions schemas) ~roots:(List.map fst schemas)
            ~identifiers:[]
        in
        Alcotest.(check (list string))
          "holders"
          [ "Names"; "Numbers"; "Text" ]
          (List.filter
             (Typing.holds_another typing)
             (List.sort String.compare typing.names)));
  ]

let () =
  Alcotest.run "typing"
    [
      ("typing", cases);
      ("generics", generics);
      ("unions", unions);
      ("compositions", compositions);
    ]
