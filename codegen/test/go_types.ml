(* What the Go types generator writes for the shapes of component schemas,
   and the shapes it refuses. *)

open Xynolog_codegen
module G = Go_types.Generate
open Fixture

let generated ?(identifiers = []) schemas root =
  let { G.decls; _ } =
    G.generate
      (Typing.make (definitions schemas) ~roots:[ root ] ~identifiers
         ~value_docs:[])
  in
  String.concat "\n\n" (List.map Go_syntax.decl decls)

let circle =
  Author.schema ~type_:[ Object ]
    ~properties:
      [
        ( "kind",
          Author.schema ~type_:[ String ] ~enum:[ String_literal "circle" ] ()
        );
        ("r", Author.schema ~type_:[ Number ] ());
      ]
    ~required:[ "kind"; "r" ] ()

let square =
  Author.schema ~type_:[ Object ]
    ~properties:
      [
        ( "kind",
          Author.schema ~type_:[ String ]
            ~enum:[ String_literal "square"; String_literal "box" ]
            () );
      ]
    ~required:[ "kind" ] ()

let shapes members =
  [
    ( "Shape",
      Author.schema
        ~one_of:
          (List.map
             (fun m -> Author.schema ~ref_:(Fixture.r (m ^ ".json")) ())
             members)
        ~discriminator:{ Schema.property_name = "kind"; mapping = None }
        () );
    ("Circle", circle);
    ("Square", square);
    ("Disc", circle);
  ]

let holder =
  [
    ( "Holder",
      Author.schema ~type_:[ Object ]
        ~properties:
          [
            ("name", Author.schema ~type_:[ String ] ());
            ("note", Author.schema ~type_:[ String ] ());
            ( "tags",
              Author.schema ~type_:[ Array ]
                ~items:(Author.schema ~type_:[ String ] ())
                () );
            ("id", Author.schema ~ref_:(Fixture.r "ThingId.json") ());
            ("when", Author.schema ~type_:[ String; Null ] ());
          ]
        ~required:[ "name"; "tags"; "id"; "when" ]
        () );
    ("ThingId", Author.schema ~type_:[ String ] ~pattern:"^t-[0-9]+$" ());
  ]

let cases =
  [
    case "the SDK's own error holds nil itself, so a field of it is no pointer"
      (fun () ->
        has
          (generated
             [
               ( "Outcome",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ("isOver", Author.schema ~type_:[ Boolean ] ());
                       ("failure", Author.schema ~sdk_error:() ());
                     ]
                   ~required:[ "isOver" ]
                   ~additional_properties:(Boolean_schema false) () );
             ]
             "Outcome")
          "type Outcome struct {\n\tIsOver  bool\n\tFailure error\n}");
    case "a field is a pointer where its schema leaves it out or admits null"
      (fun () ->
        has
          (generated ~identifiers:[ "ThingId" ] holder "Holder")
          "type Holder struct {\n\
           \tName string   `json:\"name\"`\n\
           \tNote *string  `json:\"note,omitempty\"`\n\
           \tTags []string `json:\"tags\"`\n\
           \tId   ThingId  `json:\"id\"`\n\
           \tWhen *string  `json:\"when\"`\n\
           }");
    case "a named string, number or list is a type of its own" (fun () ->
        let code =
          generated
            [
              ( "Holder",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("token", Author.schema ~ref_:(Fixture.r "Token.json") ());
                      ( "status",
                        Author.schema ~ref_:(Fixture.r "Status.json") () );
                      ("names", Author.schema ~ref_:(Fixture.r "Names.json") ());
                    ]
                  ~required:[ "token"; "status"; "names" ]
                  () );
              ("Token", Author.schema ~type_:[ String ] ~min_length:1 ());
              ("Status", Author.schema ~type_:[ Integer ] ~minimum:1e+02 ());
              ( "Names",
                Author.schema ~type_:[ Array ]
                  ~items:(Author.schema ~type_:[ String ] ())
                  () );
            ]
            "Holder"
        in
        has code "type Token string";
        has code "type Status int";
        has code "type Names []string";
        lacks code "Token = string");
    case "a schema that holds a value of another type and keys a map is refused"
      (refused "Key holds a value of another type, and keys a map" (fun () ->
           generated
             [
               ("Key", Author.schema ~type_:[ String ] ~min_length:1 ());
               ( "Where",
                 Author.schema ~type_:[ Object ]
                   ~additional_properties:(Author.schema ~type_:[ Integer ] ())
                   ~property_names:
                     (Author.schema ~ref_:(Fixture.r "Key.json") ())
                   () );
             ]
             "Where"));
    case
      "each type of its own that holds a value of another is named, for the \
       Required table to hold" (fun () ->
        let { G.holders; _ } =
          G.generate
            (Typing.make
               (definitions
                  [
                    ( "Holder",
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [
                            ( "token",
                              Author.schema ~ref_:(Fixture.r "Token.json") () );
                            ( "ids",
                              Author.schema ~ref_:(Fixture.r "Ids.json") () );
                          ]
                        ~required:[ "token"; "ids" ] () );
                    ("Token", Author.schema ~type_:[ String ] ~min_length:1 ());
                    ( "Ids",
                      Author.schema ~type_:[ Object ]
                        ~additional_properties:
                          (Author.schema ~type_:[ String ] ())
                        () );
                  ])
               ~roots:[ "Holder" ] ~identifiers:[] ~value_docs:[])
        in
        Alcotest.(check (list string)) "holders" [ "Ids"; "Token" ] holders);
    case "a kind of id is named, and not written" (fun () ->
        lacks
          (generated ~identifiers:[ "ThingId" ] holder "Holder")
          "type ThingId");
    case "a required list Go holds as nil is written as []" (fun () ->
        has
          (generated ~identifiers:[ "ThingId" ] holder "Holder")
          "func (v Holder) MarshalJSON() ([]byte, error) {\n\
           \ttype written Holder\n\
           \tv.Tags = listOf(v.Tags)\n\
           \treturn json.Marshal(written(v))\n\
           }");
    case "an enumeration is a named string with a constant per value" (fun () ->
        let code =
          generated
            [
              ( "Color",
                Author.schema ~type_:[ String ]
                  ~enum:[ String_literal "red"; String_literal "light-blue" ]
                  () );
            ]
            "Color"
        in
        has code "type Color string";
        has code "\tColorRed       Color = \"red\"";
        has code "\tColorLightBlue Color = \"light-blue\"";
        has code
          "func (e Color) Valid() bool {\n\
           \tswitch e {\n\
           \tcase ColorRed, ColorLightBlue:");
    case
      "a code of several vocabularies is a named string, made from a code of \
       each" (fun () ->
        let code =
          generated
            [
              ( "Failure",
                Author.schema ~type_:[ String ]
                  ~codes:[ "busRequest"; "transport" ]
                  () );
            ]
            "Failure"
        in
        has code "type Failure string";
        has code
          "func FailureOfBusRequest(code BusRequestErrorCode) Failure {\n\
           \treturn Failure(code)\n\
           }";
        has code
          "func FailureOfTransport(code TransportErrorCode) Failure {\n\
           \treturn Failure(code)\n\
           }");
    case
      "a source of bytes alone is a struct of what opens them afresh and their \
       length" (fun () ->
        let code =
          generated
            [
              ( "Source",
                Author.schema ~type_:[ String ] ~format:Binary ~source:() () );
            ]
            "Source"
        in
        has code "type Source struct {";
        has code "\tOpen func() (io.ReadCloser, error)";
        has code "\tLength *int64";
        lacks code "os.File";
        lacks code "json:");
    case
      "a source of bytes its host may hold is an interface of a held file and \
       produced bytes" (fun () ->
        let code =
          generated
            [
              ( "Source",
                Author.schema ~type_:[ String ] ~format:Binary ~source:()
                  ~held:() () );
            ]
            "Source"
        in
        has code "type Source interface {\n\tmemberOfSource()\n}";
        has code "type HeldBytes struct {\n";
        has code "\tFile *os.File";
        has code "type ProducedBytes struct {";
        has code "\tOpen func() (io.ReadCloser, error)";
        has code "\tLength *int64";
        has code "func (HeldBytes) memberOfSource() {}";
        has code "func (ProducedBytes) memberOfSource() {}";
        lacks code "Discriminator";
        lacks code "json:");
    case "a union embeds union, and each member has its marker" (fun () ->
        let code = generated (shapes [ "Circle"; "Square" ]) "Shape" in
        has code "type Shape struct {\n\tunion[ShapeMember]\n}";
        has code "type ShapeMember interface {\n\tmemberOfShape()\n}";
        has code "func (Circle) memberOfShape()";
        has code "func (Square) memberOfShape() {}");
    case "a member that states one value of its union's property says so"
      (fun () ->
        let code = generated (shapes [ "Circle"; "Square" ]) "Shape" in
        has code
          "func (Circle) told() (string, string) { return \"kind\", \"circle\" \
           }";
        lacks code "func (Square) told()");
    case "a union is read as the member whose schema admits a value" (fun () ->
        let code = generated (shapes [ "Circle"; "Square" ]) "Shape" in
        has code
          "func (u Shape) Discriminator() (string, error) { return \
           u.stated(\"kind\") }";
        has code
          "func (u Shape) Member() (any, error) { return u.member(\"Shape\", \
           shapeMembers) }";
        has code
          "var shapeMembers = []unionMember{\n\t{\"Circle\", readAs[Circle], ";
        has code
          "[]signature{{kind: objectKind, required: []string{\"kind\", \"r\"}, \
           fixed: []fixedValues{{\"kind\", []any{\"circle\"}}}}}},\n";
        has code "[]any{\"square\", \"box\"}");
    case "two members that state the same value are refused"
      (refused "Shape: two members state the `kind` circle" (fun () ->
           generated (shapes [ "Circle"; "Disc" ]) "Shape"));
    case "a member that takes the name of its members' interface is refused"
      (refused
         "Shape: its member ShapeMember takes the name of its members' \
          interface" (fun () ->
           generated
             (("ShapeMember", circle) :: shapes [ "ShapeMember"; "Square" ])
             "Shape"));
    case "an open object keeps the members its schema does not name" (fun () ->
        let code =
          generated
            [
              ( "Bag",
                Author.schema ~type_:[ Object ]
                  ~properties:[ ("a", Author.schema ~type_:[ String ] ()) ]
                  ~additional_properties:(Boolean_schema true) () );
            ]
            "Bag"
        in
        has code "\tAdditionalProperties map[string]any `json:\"-\"`";
        has code "return writeOpen(written(v), v.AdditionalProperties)";
        has code "return readOpen(raw, (*read)(v), &v.AdditionalProperties)");
  ]

let () = Alcotest.run "go_types" [ ("types", cases) ]
