open Xynolog_codegen

let case name test = Alcotest.test_case name `Quick test

let command_error =
  ( "CommandError",
    Author.schema ~type_:[ Object ]
      ~properties:
        [
          ( "code",
            Author.schema ~type_:[ String ] ~enum:[ String_literal "a-code" ] ()
          );
        ]
      () )

let component (name, schema) =
  let file = "components/schemas/" ^ name ^ ".json" in
  (name, file, Fixture.written file schema)

(* The references here name schemas by path, so they need no index of [$id]s. *)
let ids = Result.get_ok (Decode.ids [])

let derived components =
  Required.Shape.derive ~ids ~unrecognized:"Unrecognized" ~vocabularies:[]
    (List.map component (command_error :: components))

let compact text = Yojson.Safe.to_string (Yojson.Safe.from_string text)

let shape_text ?(pairs = false) shape =
  Yojson.Safe.to_string (Required.Shape.to_json ~pairs shape)

(* The shape the derivation gives [name], among [components], as JSON. *)
let derives ?pairs components name expected () =
  match derived components with
  | Error errors ->
      Alcotest.failf "refused:\n  %s"
        (String.concat "\n  " (List.map Decode.error_to_string errors))
  | Ok derivation ->
      Alcotest.(check string)
        name (compact expected)
        (shape_text ?pairs (List.assoc name derivation.shapes))

let refuses components expected () =
  match derived components with
  | Ok _ -> Alcotest.failf "expected the refusal\n  %s\nand none came" expected
  | Error errors ->
      let found = List.map Decode.error_to_string errors in
      if not (List.mem expected found) then
        Alcotest.failf "expected the refusal\n  %s\nfound\n  %s" expected
          (String.concat "\n  " found)

let s = "components/schemas/S.json"
let string_component = ("Str", Author.schema ~type_:[ String ] ())

let kinds =
  [
    case "a type is a kind"
      (derives
         [ ("S", Author.schema ~type_:[ String ] ()) ]
         "S" {|{"kinds":["string"]}|});
    case "a number allows an integer"
      (derives
         [ ("S", Author.schema ~type_:[ Integer; Number ] ()) ]
         "S" {|{"kinds":["number"]}|});
    case "kinds in the table's order"
      (derives
         [ ("S", Author.schema ~type_:[ Boolean; Array; String ] ()) ]
         "S" {|{"kinds":["array","string","boolean"]}|});
    case "a schema that states nothing allows anything"
      (derives [ ("S", Author.schema ~description:"anything" ()) ] "S" {|{}|});
    case "an enum's values are its kinds"
      (derives
         [
           ( "S",
             Author.schema
               ~enum:[ String_literal "a"; Int_literal 1; Bool_literal true ]
               () );
         ]
         "S" {|{"kinds":["string","integer","boolean"],"enum":["a",1,true]}|});
    case "properties make an object"
      (derives
         [ ("S", Author.schema ~required:[ "a" ] ()) ]
         "S" {|{"kinds":["object"],"required":["a"]}|});
    case "items make an array"
      (derives
         [ ("S", Author.schema ~items:(Author.schema ~type_:[ String ] ()) ()) ]
         "S" {|{"kinds":["array"],"items":{"kinds":["string"]}}|});
    case "allOf allows what each part allows"
      (derives
         [
           ( "S",
             Author.schema
               ~all_of:
                 [
                   Author.schema ~type_:[ String; Integer ] ();
                   Author.schema ~type_:[ Number ] ();
                 ]
               () );
         ]
         "S"
         {|{"kinds":["integer"],"allOf":[{"kinds":["string","integer"]},{"kinds":["number"]}]}|});
    case "oneOf allows what any variant allows"
      (derives
         [
           ( "S",
             Author.schema
               ~one_of:
                 [
                   Author.schema ~type_:[ String ] ();
                   Author.schema ~type_:[ Boolean ] ();
                 ]
               () );
         ]
         "S"
         {|{"kinds":["string","boolean"],"oneOf":[{"kinds":["string"]},{"kinds":["boolean"]}]}|});
  ]

(* The pointers of the members of [text] that the spec's reading refuses as
   optional and nullable. *)
let optional_nullable text expected () =
  let _, file, schema = component ("S", text) in
  Alcotest.(check (list string))
    "refused" expected
    (List.map
       (fun (error : Decode.error) -> error.pointer)
       (Spec_shapes.optional_nullable file schema))

let nullable =
  [
    case "null beside a type allows null"
      (derives
         [ ("S", Author.schema ~type_:[ String; Null ] ()) ]
         "S" {|{"kinds":["string","null"]}|});
    case "an anyOf of a reference and null is a union with null"
      (derives
         [
           string_component;
           ( "S",
             Author.schema
               ~any_of:
                 [
                   Author.schema ~ref_:(Fixture.r "./Str.json") ();
                   Author.schema ~type_:[ Null ] ();
                 ]
               () );
         ]
         "S"
         {|{"kinds":["string","null"],"oneOf":[{"kinds":["null"]},{"ref":"Str"}]}|});
    case "a oneOf whose last member is null is a union with null"
      (derives
         [
           ( "S",
             Author.schema
               ~one_of:
                 [
                   Author.schema ~type_:[ String ] ();
                   Author.schema ~type_:[ Boolean ] ();
                   Author.schema ~type_:[ Null ] ();
                 ]
               () );
         ]
         "S"
         {|{"kinds":["string","boolean","null"],"oneOf":[{"kinds":["null"]},{"kinds":["string","boolean"],"oneOf":[{"kinds":["string"]},{"kinds":["boolean"]}]}]}|});
    case "an anyOf that holds null beside no reference is refused"
      (refuses
         [
           ( "S",
             Author.schema
               ~any_of:
                 [
                   Author.schema ~type_:[ String ] ();
                   Author.schema ~type_:[ Null ] ();
                 ]
               () );
         ]
         (s
        ^ ": /: an anyOf that holds null is of one $ref and { \"type\": \
           \"null\" }"));
    case "an enum beside a type that allows null is refused"
      (refuses
         [
           ( "S",
             Author.schema ~type_:[ String; Null ] ~enum:[ String_literal "a" ]
               () );
         ]
         (s
        ^ ": /: states an enum beside a type that allows null, and an enum \
           states no null"));
    case "a member that is optional and may be null is refused, wherever it is"
      (optional_nullable
         (Author.schema ~type_:[ Object ]
            ~properties:
              [
                ("a", Author.schema ~type_:[ String; Null ] ());
                ( "b",
                  Author.schema ~type_:[ Object ]
                    ~properties:
                      [
                        ( "c",
                          Author.schema
                            ~one_of:
                              [
                                Author.schema ~type_:[ String ] ();
                                Author.schema ~type_:[ Integer ] ();
                                Author.schema ~type_:[ Null ] ();
                              ]
                            () );
                      ]
                    () );
                ( "d",
                  Author.schema ~type_:[ Array ]
                    ~items:
                      (Author.schema ~type_:[ Object ]
                         ~properties:
                           [ ("e", Author.schema ~type_:[ Integer; Null ] ()) ]
                         ())
                    () );
              ]
            ())
         [
           "/properties/a";
           "/properties/b/properties/c";
           "/properties/d/items/properties/e";
         ]);
    case "a member that is required, or that may not be null, is read"
      (optional_nullable
         (Author.schema ~type_:[ Object ]
            ~properties:
              [
                ("a", Author.schema ~type_:[ String; Null ] ());
                ("b", Author.schema ~type_:[ String ] ());
              ]
            ~required:[ "a" ] ())
         []);
  ]

let values =
  [
    case "a pattern's sets, escapes and quantifiers"
      (derives
         [
           ( "S",
             Author.schema ~type_:[ String ]
               ~pattern:"^[c-ea]\\d{2,}[^b]?x*\\.{1,3}y+$" () );
         ]
         "S"
         {|{"kinds":["string"],"pattern":[
             {"of":[[97,97],[99,101]],"min":1,"max":1},
             {"of":[[48,57]],"min":2},
             {"of":[[0,97],[99,1114111]],"min":0,"max":1},
             {"of":[[120,120]],"min":0},
             {"of":[[46,46]],"min":1,"max":3},
             {"of":[[121,121]],"min":1}]}|});
    case "dot and the white space escape"
      (derives
         [ ("S", Author.schema ~type_:[ String ] ~pattern:"^.\\s$" ()) ]
         "S"
         {|{"kinds":["string"],"pattern":[
             {"of":[[0,9],[11,12],[14,8231],[8234,1114111]],"min":1,"max":1},
             {"of":[[9,13],[32,32],[160,160],[5760,5760],[8192,8202],[8232,8233],[8239,8239],[8287,8287],[12288,12288],[65279,65279]],"min":1,"max":1}]}|});
    case "a group's alternatives are a group of series"
      (derives
         [ ("S", Author.schema ~type_:[ String ] ~pattern:"^(a|bc)+$" ()) ]
         "S"
         {|{"kinds":["string"],"pattern":[
             {"either":[
               [{"of":[[97,97]],"min":1,"max":1}],
               [{"of":[[98,98]],"min":1,"max":1},{"of":[[99,99]],"min":1,"max":1}]],
              "min":1}]}|});
    case "an end the pattern does not anchor takes any code points"
      (derives
         [ ("S", Author.schema ~type_:[ String ] ~pattern:"ab" ()) ]
         "S"
         {|{"kinds":["string"],"pattern":[
             {"of":[[0,1114111]],"min":0},
             {"of":[[97,97]],"min":1,"max":1},
             {"of":[[98,98]],"min":1,"max":1},
             {"of":[[0,1114111]],"min":0}]}|});
    case "a backward range is refused"
      (refuses
         [ ("S", Author.schema ~type_:[ String ] ~pattern:"^[z-a]$" ()) ]
         (s
        ^ ": /pattern: is ^[z-a]$, which is not a pattern the table can spell \
           out"));
    case "bounds and counts"
      (derives
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ( "n",
                     Author.schema ~type_:[ Integer ] ~minimum:1. ~maximum:1e+02
                       () );
                   ("f", Author.schema ~type_:[ Number ] ~minimum:0.5 ());
                   ( "t",
                     Author.schema ~type_:[ String ] ~min_length:1 ~max_length:5
                       () );
                   ( "l",
                     Author.schema ~type_:[ Array ] ~min_items:1 ~max_items:3 ()
                   );
                 ]
               () );
         ]
         "S"
         {|{"kinds":["object"],"members":{
             "f":{"kinds":["number"],"minimum":0.5},
             "l":{"kinds":["array"],"minItems":1,"maxItems":3},
             "n":{"kinds":["integer"],"minimum":1,"maximum":100},
             "t":{"kinds":["string"],"minLength":1,"maxLength":5}}}|});
    case "a negative count is refused"
      (refuses
         [ ("S", Author.schema ~type_:[ String ] ~min_length:(-1) ()) ]
         (s ^ ": /minLength: is -1, which is no count"));
  ]

let objects =
  [
    case "members by their code points, and only those that can be wrong"
      (derives
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ("é", Author.schema ~type_:[ String ] ());
                   ("b", Author.schema ~type_:[ String ] ());
                   ("a", Author.schema ~description:"anything" ());
                   ("B", Author.schema ~type_:[ Boolean ] ());
                 ]
               ~required:[ "b"; "a" ] () );
         ]
         "S"
         {|{"kinds":["object"],"required":["b","a"],"members":{
             "B":{"kinds":["boolean"]},"b":{"kinds":["string"]},
             "é":{"kinds":["string"]}}}|});
    case "the sets of members an object does not carry all of"
      (derives
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ("a", Author.schema ());
                   ("b", Author.schema ());
                   ("c", Author.schema ());
                 ]
               ~not_:
                 (Author.schema
                    ~any_of:
                      [
                        Author.schema ~required:[ "a"; "b" ] ();
                        Author.schema ~required:[ "c" ] ();
                      ]
                    ())
               () );
         ]
         "S" {|{"kinds":["object"],"notAll":[["a","b"],["c"]]}|});
    case "a not of other than required members is refused"
      (refuses
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~not_:(Author.schema ~type_:[ String ] ())
               () );
         ]
         (s
        ^ ": /not: is a not of what is no list of required members, which the \
           table does not know how to state"));
    case "the fewest members, and what each member's name is"
      (derives
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~additional_properties:(Author.schema ~type_:[ String ] ())
               ~property_names:
                 (Author.schema ~type_:[ String ] ~pattern:"^[a-z]+$" ())
               ~min_properties:1 () );
         ]
         "S"
         {|{"kinds":["object"],"values":{"kinds":["string"]},"minMembers":1,
            "names":{"kinds":["string"],"pattern":[{"of":[[97,122]],"min":1}]}}|});
    case "a map no member of which goes by some names"
      (derives
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~additional_properties:(Author.schema ~type_:[ String ] ())
               ~property_names:
                 (Author.schema
                    ~not_:
                      (Author.schema
                         ~enum:[ String_literal "b"; String_literal "a" ]
                         ())
                    ())
               () );
         ]
         "S"
         {|{"kinds":["object"],"values":{"kinds":["string"]},
            "notAll":[["b"],["a"]]}|});
    case "any value, with no member at any depth of some name"
      (derives
         [
           ( "S",
             Author.schema
               ~type_:[ Object; Array; String; Number; Boolean; Null ]
               ~items:(Author.schema ~ref_:(Fixture.r "./S.json") ())
               ~additional_properties:
                 (Author.schema ~ref_:(Fixture.r "./S.json") ())
               ~property_names:
                 (Author.schema
                    ~not_:(Author.schema ~enum:[ String_literal "a" ] ())
                    ())
               () );
         ]
         "S" {|{"items":{"ref":"S"},"values":{"ref":"S"},"notAll":[["a"]]}|});
    case "members' names refused by more than a list of them"
      (refuses
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~property_names:
                 (Author.schema ~not_:(Author.schema ~pattern:"^x" ()) ())
               () );
         ]
         (s
        ^ ": /propertyNames/not: is a not of what is no list of required \
           members, which the table does not know how to state"));
    case "the most members of a map"
      (derives
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~additional_properties:(Author.schema ~type_:[ String ] ())
               ~max_properties:2 () );
         ]
         "S"
         {|{"kinds":["object"],"values":{"kinds":["string"]},"maxMembers":2}|});
    case "members as pairs, for a reader whose objects keep no order"
      (derives ~pairs:true
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ("b", Author.schema ~type_:[ String ] ());
                   ("a", Author.schema ~type_:[ String ] ());
                 ]
               () );
         ]
         "S"
         {|{"kinds":["object"],"members":[["a",{"kinds":["string"]}],["b",{"kinds":["string"]}]]}|});
    case "closed to what it names"
      (derives
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~properties:[ ("b", Author.schema ()); ("a", Author.schema ()) ]
               ~additional_properties:(Boolean_schema false) () );
         ]
         "S" {|{"kinds":["object"],"closed":["a","b"]}|});
    case "closed to every member"
      (derives
         [ ("S", Author.schema ~type_:[ Object ] ~max_properties:0 ()) ]
         "S" {|{"kinds":["object"],"closed":[]}|});
    case "a map's values"
      (derives
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~additional_properties:(Author.schema ~type_:[ Integer ] ())
               () );
         ]
         "S" {|{"kinds":["object"],"values":{"kinds":["integer"]}}|});
    case "a closed part of an allOf is refused"
      (refuses
         [
           ( "Closed",
             Author.schema ~type_:[ Object ]
               ~additional_properties:(Boolean_schema false) () );
           ( "S",
             Author.schema
               ~all_of:
                 [
                   Author.schema ~ref_:(Fixture.r "./Closed.json") ();
                   Author.schema ~type_:[ Object ] ~required:[ "a" ] ();
                 ]
               () );
         ]
         (s
        ^ ": /allOf: has a closed part, which would refuse the other parts' \
           members"));
    case "a description beside a reference is that reference"
      (derives
         [
           string_component;
           ( "S",
             Author.schema ~ref_:(Fixture.r "./Str.json") ~description:"d" () );
         ]
         "S" {|{"ref":"Str"}|});
  ]

let unions =
  [
    case "a discriminator's mapping by the variants' places"
      (derives
         [
           ("A", Author.schema ~type_:[ Object ] ~required:[ "kind" ] ());
           ("B", Author.schema ~type_:[ Object ] ~required:[ "kind" ] ());
           ( "S",
             Author.schema
               ~one_of:
                 [
                   Author.schema ~ref_:(Fixture.r "./A.json") ();
                   Author.schema ~ref_:(Fixture.r "./B.json") ();
                 ]
               ~discriminator:
                 {
                   Schema.property_name = "kind";
                   mapping = Some [ ("b", "./B.json"); ("a", "./A.json") ];
                 }
               () );
         ]
         "S"
         {|{"kinds":["object"],"oneOf":[{"ref":"A"},{"ref":"B"}],
            "discriminator":{"property":"kind","mapping":{"b":1,"a":0}}}|});
    case "a mapping to no variant is refused"
      (refuses
         [
           ("A", Author.schema ~type_:[ Object ] ~required:[ "kind" ] ());
           ("B", Author.schema ~type_:[ Object ] ~required:[ "kind" ] ());
           ( "S",
             Author.schema
               ~one_of:[ Author.schema ~ref_:(Fixture.r "./A.json") () ]
               ~discriminator:
                 {
                   Schema.property_name = "kind";
                   mapping = Some [ ("b", "./B.json") ];
                 }
               () );
         ]
         (s
        ^ ": /discriminator/mapping/b: maps \"b\" to ./B.json, which is none \
           of its variants"));
    case "a discriminator with no mapping maps the value each variant fixes"
      (derives
         [
           ( "S",
             Author.schema
               ~one_of:
                 [
                   Author.schema ~type_:[ Object ]
                     ~properties:
                       [
                         ("kind", Author.schema ~enum:[ String_literal "a" ] ());
                       ]
                     ~required:[ "kind" ] ();
                   Author.schema ~type_:[ Object ]
                     ~properties:
                       [
                         ("kind", Author.schema ~const:(String_literal "b") ());
                       ]
                     ~required:[ "kind" ] ();
                 ]
               ~discriminator:{ Schema.property_name = "kind"; mapping = None }
               () );
         ]
         "S"
         {|{"kinds":["object"],"oneOf":[
             {"kinds":["object"],"required":["kind"],"members":{"kind":{"kinds":["string"],"enum":["a"]}}},
             {"kinds":["object"],"required":["kind"],"members":{"kind":{"kinds":["string"],"enum":["b"]}}}],
            "discriminator":{"property":"kind","mapping":{"a":0,"b":1}}}|});
    case
      "a discriminator with no mapping maps the value a variant's allOf fixes"
      (derives
         [
           ( "S",
             Author.schema
               ~one_of:
                 [
                   Author.schema
                     ~all_of:
                       [
                         Author.schema ~type_:[ Object ]
                           ~properties:
                             [
                               ( "kind",
                                 Author.schema ~enum:[ String_literal "a" ] ()
                               );
                             ]
                           ~required:[ "kind" ] ();
                       ]
                     ();
                   Author.schema
                     ~all_of:
                       [
                         Author.schema ~type_:[ Object ]
                           ~properties:
                             [
                               ( "kind",
                                 Author.schema ~enum:[ String_literal "b" ] ()
                               );
                             ]
                           ~required:[ "kind" ] ();
                       ]
                     ();
                 ]
               ~discriminator:{ Schema.property_name = "kind"; mapping = None }
               () );
         ]
         "S"
         {|{"kinds":["object"],"oneOf":[
             {"kinds":["object"],"allOf":[{"kinds":["object"],"required":["kind"],"members":{"kind":{"kinds":["string"],"enum":["a"]}}}]},
             {"kinds":["object"],"allOf":[{"kinds":["object"],"required":["kind"],"members":{"kind":{"kinds":["string"],"enum":["b"]}}}]}],
            "discriminator":{"property":"kind","mapping":{"a":0,"b":1}}}|});
    case "a discriminator with no mapping over a referred variant is refused"
      (refuses
         [
           ("A", Author.schema ~type_:[ Object ] ~required:[ "kind" ] ());
           ( "S",
             Author.schema
               ~one_of:[ Author.schema ~ref_:(Fixture.r "./A.json") () ]
               ~discriminator:{ Schema.property_name = "kind"; mapping = None }
               () );
         ]
         (s
        ^ ": /discriminator: states no mapping, and variant 0 is no object \
           stated in place"));
    case
      "a discriminator with no mapping over a variant that fixes no value is \
       refused"
      (refuses
         [
           ( "S",
             Author.schema
               ~one_of:
                 [
                   Author.schema ~type_:[ Object ]
                     ~properties:
                       [ ("kind", Author.schema ~type_:[ String ] ()) ]
                     ();
                 ]
               ~discriminator:{ Schema.property_name = "kind"; mapping = None }
               () );
         ]
         (s
        ^ ": /discriminator: states no mapping, and variant 0 fixes no one kind"
         ));
    case
      "a discriminator with no mapping over a variant that fixes two values is \
       refused"
      (refuses
         [
           ( "S",
             Author.schema
               ~one_of:
                 [
                   Author.schema ~type_:[ Object ]
                     ~properties:
                       [
                         ("kind", Author.schema ~enum:[ String_literal "a" ] ());
                       ]
                     ~all_of:
                       [
                         Author.schema ~type_:[ Object ]
                           ~properties:
                             [
                               ( "kind",
                                 Author.schema ~enum:[ String_literal "b" ] ()
                               );
                             ]
                           ();
                       ]
                     ();
                 ]
               ~discriminator:{ Schema.property_name = "kind"; mapping = None }
               () );
         ]
         (s
        ^ ": /discriminator: states no mapping, and variant 0 fixes no one kind"
         ));
    case "a discriminator beside no union is refused"
      (refuses
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~discriminator:
                 { Schema.property_name = "kind"; mapping = Some [] }
               () );
         ]
         (s ^ ": /discriminator: is beside no oneOf or anyOf"));
    case "unevaluatedProperties unread as one object is refused"
      (refuses
         [
           ( "S",
             Author.schema ~unevaluated_properties:(Boolean_schema false)
               ~all_of:
                 [
                   Author.schema ~type_:[ Object ]
                     ~properties:[ ("a", Author.schema ~type_:[ String ] ()) ]
                     ();
                 ]
               () );
         ]
         (s
        ^ ": /: states unevaluatedProperties, which the table reads only as \
           the one object it closes (Normalize.closed_within)"));
    case "oneOf beside anyOf is refused"
      (refuses
         [
           ( "S",
             Author.schema
               ~any_of:[ Author.schema ~type_:[ String ] () ]
               ~one_of:[ Author.schema ~type_:[ String ] () ]
               () );
         ]
         (s ^ ": /: states both oneOf and anyOf"));
    case "a component's union none of whose variants can be wrong is left out"
      (derives
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~any_of:[ Author.schema (); Author.schema ~description:"x" () ]
               () );
         ]
         "S" {|{"kinds":["object"]}|});
    case "a member's union none of whose variants can be wrong is left out"
      (derives
         [
           ( "S",
             Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ( "u",
                     Author.schema
                       ~any_of:
                         [ Author.schema (); Author.schema ~description:"x" () ]
                       () );
                 ]
               () );
         ]
         "S" {|{"kinds":["object"]}|});
  ]

let references =
  [
    case "a component that can be wrong is referred to"
      (derives
         [
           string_component;
           ( "S",
             Author.schema ~type_:[ Object ]
               ~properties:
                 [ ("a", Author.schema ~ref_:(Fixture.r "./Str.json") ()) ]
               () );
         ]
         "S" {|{"kinds":["object"],"members":{"a":{"ref":"Str"}}}|});
    case "components that refer only to each other can be wrong in no way"
      (derives
         [
           ( "A",
             Author.schema
               ~all_of:
                 [
                   Author.schema ~ref_:(Fixture.r "./B.json") ();
                   Author.schema ~description:"x" ();
                 ]
               () );
           ( "B",
             Author.schema
               ~any_of:
                 [
                   Author.schema ~ref_:(Fixture.r "./A.json") ();
                   Author.schema ();
                 ]
               () );
           ( "S",
             Author.schema ~type_:[ Object ]
               ~properties:
                 [ ("a", Author.schema ~ref_:(Fixture.r "./A.json") ()) ]
               () );
         ]
         "S" {|{"kinds":["object"]}|});
    case "a reference to no component is refused"
      (refuses
         [ ("S", Author.schema ~ref_:(Fixture.r "./Missing.json") ()) ]
         (s
        ^ ": /$ref: names ./Missing.json, which is no component of openapi.json"
         ));
    case "a reference into a component is the schema there"
      (derives
         [
           ( "O",
             Author.schema ~type_:[ Object ]
               ~properties:
                 [ ("a", Author.schema ~type_:[ String ] ~min_length:1 ()) ]
               () );
           ("S", Author.schema ~ref_:(Fixture.r "./O.json#/properties/a") ());
         ]
         "S" {|{"kinds":["string"],"minLength":1}|});
    case "a schema that allows nothing is refused"
      (refuses
         [
           ("S", Author.schema ~type_:[ Array ] ~items:(Boolean_schema false) ());
         ]
         (s
        ^ ": /items: allows no value, which the table does not know how to \
           state"));
  ]

let command_errors =
  [
    case "CommandError's codes are recognized, and no enum"
      (derives [] "CommandError"
         {|{"kinds":["object"],"members":{"code":{"kinds":["string"],"recognized":["a-code"]}}}|});
    case "a CommandError that requires its code is refused" (fun () ->
        match
          Required.Shape.derive ~ids ~unrecognized:"Unrecognized"
            ~vocabularies:[]
            [
              component
                ( "CommandError",
                  Author.schema ~type_:[ Object ]
                    ~properties:
                      [
                        ( "code",
                          Author.schema ~type_:[ String ]
                            ~enum:[ String_literal "a" ] () );
                      ]
                    ~required:[ "code" ] () );
            ]
        with
        | Ok _ -> Alcotest.fail "accepted"
        | Error errors ->
            Alcotest.(check (list string))
              "refusals"
              [
                "components/schemas/CommandError.json: /required: requires \
                 code, and codes.json reads a code its enum does not name as \
                 Unrecognized, as one that states none";
              ]
              (List.map Decode.error_to_string errors));
    case "a CommandError whose code names no list is refused" (fun () ->
        match
          Required.Shape.derive ~ids ~unrecognized:"Unrecognized"
            ~vocabularies:[]
            [
              component
                ( "CommandError",
                  Author.schema ~type_:[ Object ]
                    ~properties:[ ("code", Author.schema ~type_:[ String ] ()) ]
                    () );
            ]
        with
        | Ok _ -> Alcotest.fail "accepted"
        | Error errors ->
            Alcotest.(check (list string))
              "refusals"
              [
                "components/schemas/CommandError.json: /properties/code: is \
                 one of no enum, and codes.json reads a code the enum does not \
                 name as Unrecognized";
              ]
              (List.map Decode.error_to_string errors));
  ]

let json shape =
  Yojson.Safe.to_string (Required.Shape.to_json ~pairs:false shape)

let string_shape =
  Required.Shape.Shape { Required.Shape.empty with kinds = Some [ String ] }

let go =
  let declared =
    [
      ("A", None);
      ("B", Some "string");
      ("C", Some "map[string]int");
      ("D", Some "[]byte");
      ("L", Some "[]A");
      ("M", Some "[]string");
    ]
  in
  let check shapes =
    List.map Decode.error_to_string
      (Required.Go.check ~declared ~by_name:[ "N" ] shapes)
  in
  [
    case "a schema read by its name needs no type of package api" (fun () ->
        Alcotest.(check (list string))
          "refusals"
          [
            "go/api/types_gen.go: /: declares no type O, and O is a component \
             of openapi.json";
          ]
          (check [ ("N", string_shape); ("O", string_shape) ]));
    case "an alias read as the kind its schema states" (fun () ->
        Alcotest.(check (list string))
          "refusals" []
          (check
             [
               ("A", Required.Shape.Ref "B");
               ( "B",
                 Required.Shape.Shape
                   {
                     Required.Shape.empty with
                     kinds = Some [ String ];
                     enum = Some [ String_literal "x" ];
                   } );
               ( "C",
                 Required.Shape.Shape
                   { Required.Shape.empty with kinds = Some [ Object ] } );
             ]));
    case "an alias of bytes read as the string encoding/json writes" (fun () ->
        Alcotest.(check (list string))
          "refusals" []
          (check [ ("D", string_shape) ]));
    case "an alias whose schema holds more is refused" (fun () ->
        Alcotest.(check (list string))
          "refusals"
          [
            "go/api/types_gen.go: /: writes C as an alias of map[string]int, \
             which is read as {\"kinds\":[\"object\"]}, and its schema \
             requires {\"kinds\":[\"object\"],\"closed\":[]} of it";
          ]
          (check
             [
               ( "C",
                 Required.Shape.Shape
                   {
                     Required.Shape.empty with
                     kinds = Some [ Object ];
                     closed = Some [];
                   } );
             ]));
    case "a list alias is read as a list of what its items are read as"
      (fun () ->
        Alcotest.(check (list string))
          "refusals" []
          (check
             [
               ("A", string_shape);
               ( "L",
                 Required.Shape.Shape
                   {
                     Required.Shape.empty with
                     kinds = Some [ Array ];
                     items = Some (Required.Shape.Ref "A");
                   } );
               ( "M",
                 Required.Shape.Shape
                   {
                     Required.Shape.empty with
                     kinds = Some [ Array ];
                     items = Some string_shape;
                   } );
             ]));
    case "a list alias whose items hold more than it reads is refused"
      (fun () ->
        Alcotest.(check (list string))
          "refusals"
          [
            "go/api/types_gen.go: /: writes M as an alias of []string, which \
             is read as \
             {\"kinds\":[\"array\"],\"items\":{\"kinds\":[\"string\"]}}, and \
             its schema requires \
             {\"kinds\":[\"array\"],\"items\":{\"kinds\":[\"string\"],\"minLength\":1}} \
             of it";
          ]
          (check
             [
               ( "M",
                 Required.Shape.Shape
                   {
                     Required.Shape.empty with
                     kinds = Some [ Array ];
                     items =
                       Some
                         (Required.Shape.Shape
                            {
                              Required.Shape.empty with
                              kinds = Some [ String ];
                              min_length = Some 1;
                            });
                   } );
             ]));
    case "a component with no type is refused" (fun () ->
        Alcotest.(check (list string))
          "refusals"
          [
            "go/api/types_gen.go: /: declares no type E, and E is a component \
             of openapi.json";
          ]
          (check [ ("E", string_shape) ]));
  ]

(* An object [depth] members deep, each member [a], around a string of at
   least one character. *)
let rec nested depth =
  if depth = 0 then
    Required.Shape.Shape
      { Required.Shape.empty with kinds = Some [ String ]; min_length = Some 1 }
  else
    Required.Shape.Shape
      {
        Required.Shape.empty with
        kinds = Some [ Object ];
        members = [ ("a", nested (depth - 1)) ];
      }

let contains text sub =
  let n = String.length sub in
  let rec at i =
    i + n <= String.length text && (String.sub text i n = sub || at (i + 1))
  in
  at 0

let writers =
  [
    case "Rust writes a shape too deep for its line as a constant of its own"
      (fun () ->
        let text = (Required.Rust.file [ ("Deep", nested 12) ]).text in
        Alcotest.(check bool)
          "the deep shape is a constant" true
          (contains text "\nconst DEEP_A");
        Alcotest.(check bool)
          "a shape that fits is not" false
          (contains (Required.Rust.file [ ("Shallow", nested 2) ]).text
             "\nconst "));
    case "the JSON table, a schema to a line" (fun () ->
        Alcotest.(check string)
          "text"
          ("{\n  \"$comment\": "
          ^ Yojson.Safe.to_string (`String Required.Table.comment)
          ^ ",\n\
            \  \"schemas\": {\n\
            \    \"A\": {},\n\
            \    \"B\": {\"kinds\":[\"string\"]}\n\
            \  }\n\
             }\n")
          (Required.Table.text
             [
               ("A", Required.Shape.Shape Required.Shape.empty);
               ("B", string_shape);
             ]));
    case "an envelope holds only its response" (fun () ->
        let docs : Tables.Bus_registry.docs = { lead = []; trailing = "" } in
        let channel shape : Bus.Registry.channel =
          {
            name = "c";
            shape;
            validate = None;
            kind = None;
            audience = None;
            effect_ = None;
            in_process = false;
            may_emit = Nobody;
            instrument = false;
            delivery = None;
            stamps = [];
            docs;
            schema_docs = docs;
          }
        in
        Alcotest.(check (list (result string string)))
          "shapes"
          [
            Ok
              {|{"kinds":["object"],"required":["response"],"members":{"response":{"ref":"A"}},"closed":["response"]}|};
            Ok {|{"kinds":["object"],"closed":[]}|};
            Ok {|{"ref":"StoredEventResponse"}|};
            Error
              {|bus/registry.json: /channels: "c" carries Missing, which is no component|};
          ]
          (List.map
             (fun shape ->
               Result.map_error Decode.error_to_string
                 (Result.map json
                    (Required.Event.channel
                       ~known:(fun name -> name <> "Missing")
                       (channel shape))))
             [
               Bus.Registry.Envelope { component = "A" };
               Void;
               Stored_event
                 {
                   payload = "P";
                   enriched = false;
                   stream = { kind = Resource; named_by = Some "/resourceId" };
                 };
               Schema { component = "Missing" };
             ]));
  ]

let holders =
  [
    case
      "a type that holds a value of another, which the table holds no value \
       to, is refused" (fun () ->
        Alcotest.(check (list string))
          "refusals"
          [
            "go/api/types_gen.go: /: Loose holds a value of another type, and \
             the table holds no value to it";
          ]
          (List.map Decode.error_to_string
             (Required.unheld ~file:"go/api/types_gen.go" [ "Held"; "Loose" ]
                [ ("Held", string_shape) ])));
  ]

let () =
  Alcotest.run "required"
    [
      ("kinds", kinds);
      ("nullable", nullable);
      ("values", values);
      ("objects", objects);
      ("unions", unions);
      ("references", references);
      ("CommandError", command_errors);
      ("Go", go);
      ("holders", holders);
      ("writers", writers);
    ]
