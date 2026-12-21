(* The Kotlin types know the shapes the spec's schemas use and refuse any
   other: a schema that grows a new shape stops the run, rather than
   generating something wrong. *)

open Xynolog_codegen
module T = Kotlin_sdk.Types
module K = Kotlin_syntax

let case name test = Alcotest.test_case name `Quick test

(* Component schemas, each the JSON of its file, as [Typing] reads them,
   rooted on every one. *)
let spec ?(identifiers = []) schemas =
  Typing.make
    (Fixture.definitions schemas)
    ~roots:(List.map fst schemas) ~identifiers ~value_docs:[]

let generated ?identifiers schemas =
  let g = T.generate (spec ?identifiers schemas) in
  String.concat "\n"
    (List.map (K.decl ~depth:0)
       (g.identifier_decls @ List.concat_map snd g.types))

let refused ?identifiers schemas =
  match generated ?identifiers schemas with
  | code -> Alcotest.failf "wrote %s" code
  | exception Kotlin_sdk.Names.Refused message -> message
  | exception Definitions.Refused message -> message

let contains haystack needle =
  let n = String.length needle in
  let rec from i =
    i + n <= String.length haystack
    && (String.sub haystack i n = needle || from (i + 1))
  in
  from 0

let says ~what expected said =
  if not (contains said expected) then
    Alcotest.failf "%s: %S does not say %S" what said expected

let cases =
  [
    case "a named list is a value class that holds its list" (fun () ->
        says ~what:"value class"
          "@Serializable\n\
           @JvmExposeBoxed\n\
           @JvmInline\n\
           public value class Things(\n\
          \    public val value: kotlin.collections.List<Thing>,\n\
           )"
          (generated
             [
               ( "Things",
                 Author.schema ~type_:[ Array ]
                   ~items:(Author.schema ~ref_:(Fixture.r "Thing.json") ())
                   () );
               ("Thing", Author.schema ~type_:[ String ] ());
             ]));
    case
      "each type that holds a value of another is named, for the Required \
       table to hold" (fun () ->
        Alcotest.(check (list string))
          "holders" [ "Blob"; "Token" ]
          (T.generate
             (spec
                [
                  ( "Holder",
                    Author.schema ~type_:[ Object ]
                      ~properties:
                        [
                          ( "token",
                            Author.schema ~ref_:(Fixture.r "Token.json") () );
                        ]
                      ~required:[ "token" ] () );
                  ("Token", Author.schema ~type_:[ String ] ~min_length:1 ());
                  ("Blob", Author.schema ~type_:[ String ] ~format:Binary ());
                ]))
            .holders);
    case "a schema that holds a value of another type and keys a map is refused"
      (fun () ->
        Alcotest.(check string)
          "refusal" "Key holds a value of another type, and keys a map"
          (refused
             [
               ("Key", Author.schema ~type_:[ String ] ~min_length:1 ());
               ( "Where",
                 Author.schema ~type_:[ Object ]
                   ~additional_properties:(Author.schema ~type_:[ Integer ] ())
                   ~property_names:
                     (Author.schema ~ref_:(Fixture.r "Key.json") ())
                   () );
             ]));
    case "a member of a value class Java reads boxed" (fun () ->
        says ~what:"getter" "@get:JvmExposeBoxed\n    public val token: Token,"
          (generated
             [
               ( "Holder",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ("token", Author.schema ~ref_:(Fixture.r "Token.json") ());
                     ]
                   ~required:[ "token" ] () );
               ("Token", Author.schema ~type_:[ String ] ~min_length:1 ());
             ]));
    case "named bytes are a class that compares them by what they hold"
      (fun () ->
        let code =
          generated
            [ ("Blob", Author.schema ~type_:[ String ] ~format:Binary ()) ]
        in
        says ~what:"class"
          "@Serializable(with = Blob.Serializer::class)\n\
           public class Blob(\n\
          \    public val value: ByteArray,\n\
           )"
          code;
        says ~what:"equals"
          "override fun equals(other: Any?): Boolean = other is Blob && \
           value.contentEquals(other.value)"
          code);
    case "bytes are a ByteArray, which a record compares by what it holds"
      (fun () ->
        let code =
          generated
            [
              ( "Upload",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("file", Author.schema ~type_:[ String ] ~format:Binary ());
                      ("name", Author.schema ~type_:[ String ] ());
                    ]
                  ~required:[ "file"; "name" ] () );
            ]
        in
        says ~what:"member" "public val file: ByteArray," code;
        says ~what:"equals"
          "override fun equals(other: Any?): Boolean = other is Upload && \
           file.contentEquals(other.file) && name == other.name"
          code;
        says ~what:"hashCode"
          "override fun hashCode(): Int = listOf(file.contentHashCode(), \
           name).hashCode()"
          code);
    case "a record of no bytes compares as a data class does" (fun () ->
        let code =
          generated
            [
              ( "Note",
                Author.schema ~type_:[ Object ]
                  ~properties:[ ("text", Author.schema ~type_:[ String ] ()) ]
                  ~required:[ "text" ] () );
            ]
        in
        if contains code "equals" then Alcotest.failf "wrote %s" code);
    case "a list of bytes is refused" (fun () ->
        says ~what:"refusal" "Uploads.files"
          (refused
             [
               ( "Uploads",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "files",
                         Author.schema ~type_:[ Array ]
                           ~items:
                             (Author.schema ~type_:[ String ] ~format:Binary ())
                           () );
                     ]
                   () );
             ]));
    case "a schema of a shape it does not know is refused, naming the property"
      (fun () ->
        says ~what:"refusal" "Thing.either"
          (refused
             [
               ( "Thing",
                 Author.schema ~type_:[ Object ]
                   ~properties:[ ("either", Author.schema ~type_:[ Array ] ()) ]
                   () );
             ]));
    case "a const is the enumeration of its one value" (fun () ->
        says ~what:"type" {|"x"|}
          (generated
             [
               ( "Thing",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "kind",
                         Author.schema ~type_:[ String ]
                           ~const:(String_literal "x") () );
                     ]
                   () );
             ]));
    case "a kind of id with no pattern is refused" (fun () ->
        says ~what:"refusal" "ThingId: a kind of id states no pattern"
          (refused ~identifiers:[ "ThingId" ]
             [ ("ThingId", Author.schema ~type_:[ String ] ()) ]));
    case "a union member that takes the name of its serializer is refused"
      (fun () ->
        says ~what:"refusal"
          "Shape: its member ShapeSerializer takes the name of its serializer"
          (refused
             [
               ( "Shape",
                 Author.schema
                   ~one_of:
                     [
                       Author.schema ~ref_:(Fixture.r "ShapeSerializer.json") ();
                       Author.schema ~ref_:(Fixture.r "Square.json") ();
                     ]
                   () );
               ( "ShapeSerializer",
                 Author.schema ~type_:[ Object ]
                   ~properties:[ ("r", Author.schema ~type_:[ Number ] ()) ]
                   ~required:[ "r" ]
                   ~additional_properties:(Boolean_schema false) () );
               ( "Square",
                 Author.schema ~type_:[ Object ]
                   ~properties:[ ("side", Author.schema ~type_:[ Number ] ()) ]
                   ~required:[ "side" ]
                   ~additional_properties:(Boolean_schema false) () );
             ]));
    case "two properties of one Kotlin name are refused" (fun () ->
        says ~what:"refusal" "userId"
          (refused
             [
               ( "Thing",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ("_userId", Author.schema ~type_:[ String ] ());
                       ("userId", Author.schema ~type_:[ String ] ());
                     ]
                   () );
             ]));
    case
      "a number is a WireNumber: alone, left out, in a list and as a union's \
       member; a builder takes it as a Double" (fun () ->
        let code =
          generated
            [
              ( "Measured",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("mean", Author.schema ~type_:[ Number ] ());
                      ("low", Author.schema ~type_:[ Number ] ());
                      ( "words",
                        Author.schema ~type_:[ Array ]
                          ~items:
                            (Author.schema ~type_:[ Array ]
                               ~items:(Author.schema ~type_:[ Number ] ())
                               ())
                          () );
                    ]
                  ~required:[ "mean"; "words" ] () );
              ( "Amount",
                Author.schema
                  ~one_of:
                    [
                      Author.schema ~type_:[ String ] ();
                      Author.schema ~type_:[ Number ] ();
                    ]
                  () );
            ]
        in
        says ~what:"member" "public val mean: WireNumber," code;
        says ~what:"optional member" "public val low: WireNumber? = null," code;
        says ~what:"list"
          "public val words: \
           kotlin.collections.List<kotlin.collections.List<WireNumber>>,"
          code;
        says ~what:"union member"
          "WrapperSerializer<Number, WireNumber>(Number::class, \
           WireNumberSerializer, { Number(it) }, Number::value)"
          code;
        says ~what:"builder"
          "public fun builder(mean: Double, words: \
           kotlin.collections.List<kotlin.collections.List<Double>>): Builder"
          code;
        says ~what:"setter" "public fun low(low: Double?): Builder" code;
        let outside_builder =
          List.filter
            (fun line ->
              contains line "Double"
              && not
                   (contains line "private val "
                   || contains line "private var "
                   || contains line "): Builder"))
            (String.split_on_char '\n' code)
        in
        if outside_builder <> [] then
          Alcotest.failf "wrote %s" (String.concat "\n" outside_builder));
    case "a union member that holds numbers within a list is refused" (fun () ->
        says ~what:"refusal"
          "Amounts.List: a union member that holds numbers within another value"
          (refused
             [
               ( "Amounts",
                 Author.schema
                   ~one_of:
                     [
                       Author.schema ~type_:[ String ] ();
                       Author.schema ~type_:[ Array ]
                         ~items:(Author.schema ~type_:[ Number ] ())
                         ();
                     ]
                   () );
             ]));
    case "a schema named as the SDK's own declaration is refused" (fun () ->
        says ~what:"refusal" "InvalidIdentifier"
          (refused
             [ ("InvalidIdentifier", Author.schema ~type_:[ String ] ()) ]));
    case "a kind of id is a value class made only through its check" (fun () ->
        let code =
          generated ~identifiers:[ "ThingId" ]
            [
              ( "ThingId",
                Author.schema ~description:"A thing's id." ~type_:[ String ]
                  ~pattern:"^[A-Za-z0-9_-]{1,128}$" () );
            ]
        in
        says ~what:"code" "public value class ThingId(" code;
        says ~what:"code"
          "if (!admits(value)) throw InvalidIdentifier(\"ThingId\", PATTERN, \
           value)"
          code;
        says ~what:"code"
          "private fun admits(value: String): Boolean = isId(\"ThingId\", \
           value)"
          code;
        if contains code "typealias ThingId" then
          Alcotest.failf "an alias: %s" code);
    case "a description beside a $ref is what is said of the member" (fun () ->
        let code =
          generated
            [
              ( "A",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "b",
                        Author.schema ~ref_:(Fixture.r "./B.json")
                          ~description:"Said beside." () );
                    ]
                  () );
              ("B", Author.schema ~type_:[ String ] ());
            ]
        in
        says ~what:"code" "public val b: B? = null" code;
        says ~what:"code" "Said beside." code);
    case "a constraint beside a $ref is refused: it is an allOf" (fun () ->
        says ~what:"refusal" "has minLength beside it"
          (refused
             [
               ( "A",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "b",
                         Author.schema ~ref_:(Fixture.r "./B.json")
                           ~min_length:1 () );
                     ]
                   () );
               ("B", Author.schema ~type_:[ String ] ());
             ]));
    case
      "a code of several vocabularies is the error codes' type, which the \
       types do not declare" (fun () ->
        let schemas =
          [
            ( "Rule",
              Author.schema ~type_:[ Object ]
                ~properties:
                  [
                    ( "codes",
                      Author.schema ~type_:[ Array ]
                        ~items:
                          (Author.schema ~ref_:(Fixture.r "./Several.json") ())
                        () );
                  ]
                ~required:[ "codes" ] () );
            ( "Several",
              Author.schema ~description:"Why it failed." ~type_:[ String ]
                ~codes:[ "busRequest"; "transport" ]
                () );
          ]
        in
        let code = generated schemas in
        says ~what:"member"
          "public val codes: kotlin.collections.List<xynolog.errors.Several>,"
          code;
        if contains code "Several(" || contains code "typealias Several" then
          Alcotest.failf "declared: %s" code;
        match T.several_vocabularies (spec schemas) with
        | [
         {
           code = "Several";
           vocabularies = [ "busRequest"; "transport" ];
           about = Some (K.Doc "Why it failed.");
         };
        ] ->
            ()
        | _ ->
            Alcotest.fail
              "the code of several vocabularies is not listed as it is");
    case "a code of one vocabulary is a value class that holds its code"
      (fun () ->
        says ~what:"value class"
          "public value class Code(\n\
          \    public val value: xynolog.errors.TransportErrorCode,\n\
           )"
          (generated
             [
               ( "Code",
                 Author.schema ~type_:[ String ] ~codes:[ "transport" ] () );
             ]));
    case "a code of several vocabularies in place is refused" (fun () ->
        says ~what:"refusal" "in place, which no schema names a type of"
          (refused
             [
               ( "Rule",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "code",
                         Author.schema ~type_:[ String ]
                           ~codes:[ "busRequest"; "transport" ]
                           () );
                     ]
                   ~required:[ "code" ] () );
             ]));
    case
      "a source of bytes is a class of its open function and its length, with \
       a companion to attach to" (fun () ->
        let code =
          generated
            [
              ( "Holder",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "file",
                        Author.schema ~ref_:(Fixture.r "./Source.json") () );
                    ]
                  ~required:[ "file" ] () );
              ( "Source",
                Author.schema ~description:"Bytes opened afresh."
                  ~type_:[ String ] ~format:Binary ~source:() () );
            ]
        in
        List.iter
          (fun line -> says ~what:"declaration" line code)
          [
            "public class Source(";
            "public val open: () -> java.io.InputStream,";
            "public val length: Long?,";
            "public companion object";
            "public val file: Source,";
          ];
        if
          contains code "contentEquals"
          || contains code "typealias Source"
          || contains code "Held"
        then Alcotest.failf "held as bytes, or held by the host: %s" code);
    case
      "a source the host may hold is a sealed interface of a held file and \
       produced bytes, with a companion to attach to" (fun () ->
        let code =
          generated
            [
              ( "Holder",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "file",
                        Author.schema ~ref_:(Fixture.r "./Source.json") () );
                    ]
                  ~required:[ "file" ] () );
              ( "Source",
                Author.schema ~description:"Bytes sent." ~type_:[ String ]
                  ~format:Binary ~source:() ~held:() () );
            ]
        in
        List.iter
          (fun line -> says ~what:"declaration" line code)
          [
            "public sealed interface Source {";
            "public data class Held(";
            "public val path: java.nio.file.Path,";
            ") : Source";
            "public class Produced(";
            "public val open: () -> java.io.InputStream,";
            "public val length: Long?,";
            "public companion object";
            "public val file: Source,";
          ];
        if contains code "public class Source(" then
          Alcotest.failf "produced only: %s" code);
    case "a source of bytes in place is refused" (fun () ->
        says ~what:"refusal" "a source of bytes in place"
          (refused
             [
               ( "Holder",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "file",
                         Author.schema ~type_:[ String ] ~format:Binary
                           ~source:() () );
                     ]
                   ~required:[ "file" ] () );
             ]));
  ]

let () = Alcotest.run "kotlin_sdk" [ ("the types", cases) ]
