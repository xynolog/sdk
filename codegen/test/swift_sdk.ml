(* The schemas the Swift models generator refuses, each with why: a shape it
   has no Swift for is refused, never written as something near it; and what
   it holds a shape [Deviations] names as. *)

open Xynolog_codegen
module D = Definitions
module M = Swift_sdk.Models

let case name test = Alcotest.test_case name `Quick test

(* The references here name schemas by path, so they need no index of [$id]s. *)
let ids = Result.get_ok (Decode.ids [])

(* Why the generator refuses [schema], named [name]. *)
let refusal ?(identifiers = []) ?(name = "Fixture") schema =
  match
    let definitions = D.alone ~ids ~name (Fixture.written name schema) in
    let models =
      M.create
        [ Typing.make definitions ~roots:[ name ] ~identifiers ~value_docs:[] ]
        ~schema:definitions.schema ~held:[]
    in
    M.generate models;
    M.declarations models
  with
  | exception D.Refused message -> message
  | _ -> Alcotest.failf "%s was generated" name

(* The Swift [schema], named [Fixture], is written as. *)
let written schema =
  let definitions =
    D.alone ~ids ~name:"Fixture" (Fixture.written "Fixture" schema)
  in
  let models =
    M.create
      [
        Typing.make definitions ~roots:[ "Fixture" ] ~identifiers:[]
          ~value_docs:[];
      ]
      ~schema:definitions.schema ~held:[ "Fixture" ]
  in
  M.generate models;
  Swift_syntax.print
    {
      banner = [];
      imports = [];
      decls =
        List.map (fun d -> (Swift_syntax.Blank, d)) (M.declarations models);
    }

let holds what schema expected =
  case what (fun () ->
      let swift = written schema in
      if List.length (Text.split ~sub:expected swift) < 2 then
        Alcotest.failf "%s holds no %s:\n%s" what expected swift)

let refused ?identifiers ?name what schema expected =
  case what (fun () ->
      Alcotest.(check string) what expected (refusal ?identifiers ?name schema))

let () =
  Alcotest.run "swift_sdk"
    [
      ( "refused",
        [
          refused "a type array"
            (Author.schema ~type_:[ String; Integer ] ())
            "a schema of several types the generator does not know";
          refused "an array without items"
            (Author.schema ~type_:[ Array ] ())
            "Fixture: a list that states no items";
          refused "two members of one Swift name"
            (Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ("a-b", Author.schema ~type_:[ String ] ());
                   ("aB", Author.schema ~type_:[ String ] ());
                 ]
               ())
            "Fixture: duplicate or reserved property aB";
          refused "an identifier pattern with no Swift check"
            ~identifiers:[ "FixtureId" ] ~name:"FixtureId"
            (Author.schema ~type_:[ String ] ~pattern:"^(a|b)+$" ())
            "FixtureId: unsupported identifier pattern";
          refused "a code of several vocabularies in place"
            (Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ( "code",
                     Author.schema ~type_:[ String ]
                       ~codes:[ "busRequest"; "transport" ]
                       () );
                 ]
               ())
            "Fixture.code: a code of several vocabularies (busRequest, \
             transport), which this writer does not write";
          refused "a source of bytes in place"
            (Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ( "file",
                     Author.schema ~type_:[ String ] ~format:Binary ~source:()
                       () );
                 ]
               ())
            "Fixture.file: a source of bytes in place, which only a named \
             schema declares";
          refused "a named text with a constraint the table holds no value to"
            (Author.schema ~type_:[ String ] ~min_length:1 ())
            "Fixture holds a value of another type, and the table holds no \
             value to it";
        ] );
      ( "a source of bytes",
        [
          holds "held, as a file URL, or produced"
            (Author.schema ~type_:[ String ] ~format:Binary ~source:() ~held:()
               ())
            "public enum Fixture: Sendable {\n\
            \  /// Bytes the host holds, as the file at a file URL: the SDK \
             reads them, from the first\n\
            \  /// byte, each time they are sent. Their length is the file's \
             size as the upload begins.\n\
            \  case held(URL)\n\
            \  /// Bytes the SDK opens and reads, from the first byte, each \
             time they are sent: `open`\n\
            \  /// opens them afresh, and whoever calls it releases what it \
             returns; `length` is how many\n\
            \  /// bytes an opening reads, nil where that is not known.\n\
            \  case produced(`open`: @Sendable () -> Events<Data>, length: \
             Int64?)\n\
             }";
          holds "the function that opens them afresh, and their length"
            (Author.schema ~type_:[ String ] ~format:Binary ~source:() ())
            "public struct Fixture: Sendable {\n\
            \  public var `open`: @Sendable () -> Events<Data>\n\
            \  public var length: Int64?\n\
            \  public init(`open`: @escaping @Sendable () -> Events<Data>, \
             length: Int64?) {\n\
            \    self.`open` = `open`\n\
            \    self.length = length\n\
            \  }\n\
             }";
        ] );
      ( "a code of several vocabularies",
        let code =
          Author.schema ~type_:[ String ]
            ~codes:[ "busRequest"; "transport" ]
            ()
        in
        [
          holds "a case per vocabulary, holding its code" code
            "public enum Fixture: Codable, Sendable, Hashable {\n\
            \  case busRequest(BusRequestErrorCode)\n\
            \  case transport(TransportErrorCode)\n";
          holds "made from a code of each" code
            "  public init(_ code: TransportErrorCode) { self = \
             .transport(code) }\n";
          holds "written as the code's text" code
            "  public var code: String {\n\
            \    switch self {\n\
            \    case .busRequest(let code): return code.rawValue\n\
            \    case .transport(let code): return code.rawValue\n\
            \    }\n\
            \  }\n";
          holds "read as a code of the one vocabulary that has it" code
            "    let text = try c.decode(String.self)\n\
            \    if let code = BusRequestErrorCode(rawValue: text) {\n\
            \      self = .busRequest(code)\n\
            \    } else if let code = TransportErrorCode(rawValue: text) {\n\
            \      self = .transport(code)\n\
            \    } else {\n\
            \      throw DecodingError.dataCorruptedError(in: c, \
             debugDescription: \"Fixture\")\n\
            \    }\n";
          holds "written as its text" code "    try c.encode(code)\n";
        ] );
      ( "held",
        [
          holds
            "an object in place that names no member and says nothing of others"
            (Author.schema ~type_:[ Object ]
               ~properties:[ ("x", Author.schema ~type_:[ Object ] ()) ]
               ~required:[ "x" ] ())
            "public var x: [String: JSONValue]";
          holds "an object in place that names no member and admits any"
            (Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ( "x",
                     Author.schema ~type_:[ Object ]
                       ~additional_properties:(Boolean_schema true) () );
                 ]
               ~required:[ "x" ] ())
            "public var x: [String: JSONValue]";
          holds "bytes as Data, and other text as a String"
            (Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ("file", Author.schema ~type_:[ String ] ~format:Binary ());
                   ("name", Author.schema ~type_:[ String ] ());
                 ]
               ~required:[ "file"; "name" ] ())
            "public var file: Data\n  public var name: String";
          holds "a named list as a type of its own that holds its array"
            (Author.schema ~type_:[ Array ]
               ~items:(Author.schema ~type_:[ String ] ())
               ())
            "public struct Fixture: Codable, Sendable, Hashable {\n\
            \  public var value: [String]\n\
            \  public init(_ value: [String]) { self.value = value }";
          holds "a named text with a constraint as a type of its own"
            (Author.schema ~type_:[ String ] ~min_length:1 ())
            "public struct Fixture: Codable, Sendable, Hashable {\n\
            \  public var value: String";
          holds "a type of a schema the table holds a value to as Held"
            (Author.schema ~type_:[ Object ]
               ~properties:[ ("x", Author.schema ~type_:[ String ] ()) ]
               ~required:[ "x" ] ())
            "extension Fixture: Held {\n\
            \  public static var heldShape: Shape { Shape(ref: \"Fixture\") }\n\
             }";
          holds "a named list as Held as its own schema"
            (Author.schema ~type_:[ Array ]
               ~items:(Author.schema ~type_:[ String ] ())
               ())
            "extension Fixture: Held {\n\
            \  public static var heldShape: Shape { Shape(ref: \"Fixture\") }\n\
             }";
        ] );
    ]
