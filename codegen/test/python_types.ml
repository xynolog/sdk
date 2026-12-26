(* What the Python types writer writes for the shapes of component schemas,
   the order it writes them in, and the names it refuses. *)

open Xynolog_codegen
open Fixture

(* The module for [schemas] beside a kind of id, K. *)
let written schemas =
  let schemas = ("K", Author.schema ~type_:[ String ] ()) :: schemas in
  Python_types.module_
    (Typing.make (definitions schemas) ~roots:(List.map fst schemas)
       ~identifiers:[ "K" ] ~value_docs:[])

let one json = written [ ("S", json) ]

let before code first second =
  let at sub =
    let n = String.length sub in
    let rec go i =
      if i + n > String.length code then Alcotest.failf "no %S in:\n%s" sub code
      else if String.sub code i n = sub then i
      else go (i + 1)
    in
    go 0
  in
  if at first > at second then
    Alcotest.failf "%S after %S in:\n%s" first second code

let cases =
  [
    case "a map named by its keys' schema is keyed by that type" (fun () ->
        let code =
          written
            [
              ( "Where",
                Author.schema ~type_:[ Object ]
                  ~additional_properties:(Author.schema ~type_:[ Integer ] ())
                  ~property_names:
                    (Author.schema ~ref_:(Fixture.r "./K.json") ())
                  () );
            ]
        in
        has code {|Where = NewType("Where", dict[K, int])|});
    case "an object is a frozen model, its optional members None unless given"
      (fun () ->
        let code =
          one
            (Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ("a", Author.schema ~type_:[ String ] ());
                   ("b", Author.schema ~type_:[ Integer ] ());
                 ]
               ~required:[ "a" ] ())
        in
        has code
          "class S(WireModel, frozen=True):\n\
          \    a: str\n\
          \    b: int | None = None\n");
    case "a description beside a reference is what is said of the member"
      (fun () ->
        let code =
          written
            [
              ("T", Author.schema ~type_:[ Object ] ~properties:[] ());
              ( "S",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "t",
                        Author.schema ~ref_:(Fixture.r "./T.json")
                          ~description:"The t." () );
                    ]
                  ~required:[ "t" ] () );
            ]
        in
        has code {|t: Annotated[T, Field(description="The t.")]|});
    case "a constraint beside a reference is refused: it is an allOf"
      (refused "has enum beside it" (fun () ->
           written
             [
               ("T", Author.schema ~type_:[ String ] ());
               ( "S",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "t",
                         Author.schema ~ref_:(Fixture.r "./T.json")
                           ~enum:[ String_literal "x" ] () );
                     ]
                   () );
             ]));
    case "a member no Python name spells is held under its alias" (fun () ->
        let code =
          one
            (Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ("entityTypes", Author.schema ~type_:[ String ] ());
                   ("yield", Author.schema ~type_:[ String ] ());
                   ("schema", Author.schema ~type_:[ String ] ());
                 ]
               ~required:[ "entityTypes"; "yield"; "schema" ]
               ())
        in
        has code {|entity_types: Annotated[str, Field(alias="entityTypes")]|};
        has code {|yield_: Annotated[str, Field(alias="yield")]|};
        has code {|schema_: Annotated[str, Field(alias="schema")]|});
    case "a closed object forbids other members, an open one allows them"
      (fun () ->
        has
          (one
             (Author.schema ~type_:[ Object ]
                ~properties:[ ("a", Author.schema ~type_:[ String ] ()) ]
                ~additional_properties:(Boolean_schema false) ()))
          {|class S(WireModel, frozen=True, extra="forbid"):|};
        has
          (one
             (Author.schema ~type_:[ Object ]
                ~properties:[ ("a", Author.schema ~type_:[ String ] ()) ]
                ~additional_properties:(Boolean_schema true) ()))
          {|class S(WireModel, frozen=True, extra="allow"):|});
    case "an object that holds nothing is a model of no members" (fun () ->
        has
          (one (Author.schema ~type_:[ Object ] ~max_properties:0 ()))
          "class S(WireModel, frozen=True, extra=\"forbid\"):\n    pass\n");
    case "an object of a schema's members is a dict of it" (fun () ->
        has
          (one
             (Author.schema ~type_:[ Object ]
                ~additional_properties:(Author.schema ~type_:[ Integer ] ())
                ()))
          {|S = NewType("S", dict[str, int])|});
    case "a named value of any JSON is an alias: a union is no NewType"
      (fun () ->
        let any = Author.schema ~ref_:(Fixture.r "Any.json") () in
        let code =
          written
            [
              ("Any", Author.schema ~description:"Any JSON." ~items:any ());
              ( "S",
                Author.schema ~type_:[ Object ] ~additional_properties:any () );
            ]
        in
        has code
          {|type Any = Annotated[JsonValue, Field(description="Any JSON.")]|};
        has code {|S = NewType("S", dict[str, Any])|});
    case "a nullable member admits None, and is not optional for it" (fun () ->
        has
          (one
             (Author.schema ~type_:[ Object ]
                ~properties:[ ("a", Author.schema ~type_:[ String; Null ] ()) ]
                ~required:[ "a" ] ()))
          "    a: str | None\n");
    case "a string enum is the union of its literals" (fun () ->
        has
          (one
             (Author.schema ~type_:[ String ]
                ~enum:[ String_literal "x"; String_literal "y" ]
                ()))
          {|type S = Literal["x", "y"]|});
    case "a discriminated union names its discriminator" (fun () ->
        let code =
          written
            [
              ( "U",
                Author.schema
                  ~one_of:
                    [
                      Author.schema ~ref_:(Fixture.r "A.json") ();
                      Author.schema ~ref_:(Fixture.r "B.json") ();
                    ]
                  ~discriminator:
                    { Schema.property_name = "kind"; mapping = None }
                  () );
              ( "A",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "kind",
                        Author.schema ~type_:[ String ]
                          ~enum:[ String_literal "a" ] () );
                    ]
                  ~required:[ "kind" ] () );
              ( "B",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "kind",
                        Author.schema ~type_:[ String ]
                          ~enum:[ String_literal "b" ] () );
                    ]
                  ~required:[ "kind" ] () );
            ]
        in
        has code {|type U = Annotated[A | B, Field(discriminator="kind")]|};
        has code {|    kind: Literal["a"]|});
    case "a member of an enum it names, narrowed beside it, is the narrowed one"
      (fun () ->
        let code =
          written
            [
              ( "U",
                Author.schema
                  ~one_of:
                    [
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [
                            ( "kind",
                              Author.schema ~enum:[ String_literal "a" ]
                                ~all_of:
                                  [
                                    Author.schema ~ref_:(Fixture.r "K2.json") ();
                                  ]
                                () );
                          ]
                        ~required:[ "kind" ] ();
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [
                            ( "kind",
                              Author.schema ~enum:[ String_literal "b" ]
                                ~all_of:
                                  [
                                    Author.schema ~ref_:(Fixture.r "K2.json") ();
                                  ]
                                () );
                          ]
                        ~required:[ "kind" ] ();
                    ]
                  ~discriminator:
                    { Schema.property_name = "kind"; mapping = None }
                  () );
              ( "K2",
                Author.schema ~type_:[ String ]
                  ~enum:[ String_literal "a"; String_literal "b" ]
                  () );
            ]
        in
        has code {|    kind: Literal["a"]|};
        has code {|    kind: Literal["b"]|};
        lacks code "    kind: K2");
    case "an allOf of a model and members of its own extends the model"
      (fun () ->
        let code =
          written
            [
              ( "S",
                Author.schema
                  ~all_of:
                    [
                      Author.schema ~ref_:(Fixture.r "A.json") ();
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [ ("b", Author.schema ~type_:[ String ] ()) ]
                        ();
                    ]
                  () );
              ( "A",
                Author.schema ~type_:[ Object ]
                  ~properties:[ ("a", Author.schema ~type_:[ String ] ()) ]
                  () );
            ]
        in
        has code "class S(A, frozen=True):\n    b: str | None = None\n");
    case "a member that restates its base's as an enum is the enum's literals"
      (fun () ->
        let code =
          written
            [
              ( "S",
                Author.schema
                  ~all_of:
                    [
                      Author.schema ~ref_:(Fixture.r "A.json") ();
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [
                            ( "code",
                              Author.schema ~type_:[ String ]
                                ~enum:[ String_literal "x"; String_literal "y" ]
                                () );
                          ]
                        ~required:[ "code" ] ();
                    ]
                  () );
              ( "A",
                Author.schema ~type_:[ Object ]
                  ~properties:[ ("code", Author.schema ~type_:[ String ] ()) ]
                  () );
            ]
        in
        has code {|    code: SCode|};
        has code {|Literal["x", "y"]|};
        lacks code "class SCode(");
    case "a member is described by what it states, not by what it names"
      (fun () ->
        let code =
          written
            [
              ( "S",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "a",
                        Author.schema
                          ~any_of:
                            [
                              Author.schema ~ref_:(Fixture.r "A.json") ();
                              Author.schema ~type_:[ Null ] ();
                            ]
                          () );
                    ]
                  ~required:[ "a" ] () );
              ( "A",
                Author.schema ~description:"What an A is." ~type_:[ String ] ()
              );
            ]
        in
        has code "    a: A | None\n";
        has code {|A = NewType("A", str)
"""
What an A is.
"""|};
        Alcotest.(check int)
          "A's description, once" 1
          (count code "What an A is."));
    case "a declaration follows every one it names" (fun () ->
        let code =
          written
            [
              ( "S",
                Author.schema
                  ~all_of:
                    [
                      Author.schema ~ref_:(Fixture.r "A.json") ();
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [ ("b", Author.schema ~ref_:(Fixture.r "B.json") ()) ]
                        ();
                    ]
                  () );
              ( "A",
                Author.schema ~type_:[ Object ]
                  ~properties:[ ("a", Author.schema ~type_:[ String ] ()) ]
                  () );
              ( "B",
                Author.schema ~type_:[ String ]
                  ~enum:[ String_literal "x"; String_literal "y" ]
                  () );
            ]
        in
        before code "class A(" "class S(";
        before code "type B =" "class S(");
    case "a kind of id is xynolog.identifiers', not declared here" (fun () ->
        let code =
          one
            (Author.schema ~type_:[ Object ]
               ~properties:
                 [ ("k", Author.schema ~ref_:(Fixture.r "K.json") ()) ]
               ~required:[ "k" ] ())
        in
        has code "from xynolog.identifiers import K\n";
        has code "    k: K\n";
        lacks code "class K(";
        lacks code "type K =");
    case "a kind of id no type names is not imported" (fun () ->
        let code = one (Author.schema ~type_:[ String ] ()) in
        lacks code "xynolog.identifiers");
    case
      "a source of bytes is a frozen dataclass of what opens it and its \
       length, and a model that holds one is a dataclass too" (fun () ->
        let code =
          written
            [
              ( "Bytes",
                Author.schema ~type_:[ String ] ~format:Binary ~source:() () );
              ( "S",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [ ("b", Author.schema ~ref_:(Fixture.r "./Bytes.json") ()) ]
                  ~required:[ "b" ] () );
            ]
        in
        has code "from collections.abc import AsyncGenerator, Callable\n";
        has code "class Bytes:\n    open: Callable[[], AsyncGenerator[bytes]]\n";
        has code "    length: int | None\n";
        has code "class S:\n    b: Bytes\n";
        lacks code "class S(WireModel";
        lacks code "type Bytes =");
    case
      "a source of bytes the host may hold is a path or the dataclass of its \
       produced kind, each kind said under the alias" (fun () ->
        let code =
          written
            [
              ( "Bytes",
                Author.schema ~description:"Some bytes." ~type_:[ String ]
                  ~format:Binary ~source:() ~held:() () );
              ( "S",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [ ("b", Author.schema ~ref_:(Fixture.r "./Bytes.json") ()) ]
                  ~required:[ "b" ] () );
            ]
        in
        has code "from os import PathLike\n";
        has code
          "class ProducedBytes:\n    \"\"\"\n    Bytes the SDK opens and reads";
        has code "    open: Callable[[], AsyncGenerator[bytes]]\n";
        has code "type Bytes = PathLike[str] | ProducedBytes\n";
        has code "Some bytes.\n\n`PathLike[str]`: A file the host holds";
        has code "class S:\n    b: Bytes\n";
        before code "class ProducedBytes:" "type Bytes =";
        lacks code "class Bytes:");
    case "a schema named as a held source's produced kind is refused"
      (refused "the name of its produced kind" (fun () ->
           written
             [
               ( "Bytes",
                 Author.schema ~type_:[ String ] ~format:Binary ~source:()
                   ~held:() () );
               ("ProducedBytes", Author.schema ~type_:[ String ] ());
             ]));
    case "a source of bytes written in place is refused" (fun () ->
        refused "a source of bytes in place"
          (fun () ->
            one
              (Author.schema ~type_:[ Object ]
                 ~properties:
                   [
                     ( "b",
                       Author.schema ~type_:[ String ] ~format:Binary ~source:()
                         () );
                   ]
                 ()))
          ());
    case "two members of one Python name are refused" (fun () ->
        refused "would both be the Python field a_b"
          (fun () ->
            one
              (Author.schema ~type_:[ Object ]
                 ~properties:
                   [
                     ("aB", Author.schema ~type_:[ String ] ());
                     ("a_b", Author.schema ~type_:[ String ] ());
                   ]
                 ()))
          ());
  ]

let () = Alcotest.run "python_types" [ ("python_types", cases) ]
