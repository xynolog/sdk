(* What the Haskell models writer states bytes as: a named schema of them is
   a newtype of a ByteString, read and written as their base64, since aeson
   has no JSON of bytes; bytes stated in place have no such name, and are
   refused. A type of a schema the Required table holds a value to is Held as
   that schema, and a value of it is held to the table as it is read; one of a
   type stated in place, which the table does not hold, is only decoded. And a code of several vocabularies: a named one is a sum of each
   vocabulary's code, read and written as the code's text; one in place has
   no name to be written by, and is refused. A named source of bytes is a
   record of its length, when it is known, and what opens it afresh; one in
   place has no name to be declared by, and is refused. Two types never share
   a constructor: a union's, its name and its member's variant, that spells
   another type's is refused. *)

open Xynolog_codegen
module M = Haskell_sdk.Models

let case name test = Alcotest.test_case name `Quick test
let ids = Result.get_ok (Decode.ids [])

let generated definitions =
  M.generate ~banner:[] ~ids ~sources:[]
    ~referred:(fun _ -> false)
    ~identifiers:[] ~value_docs:[] ~held:(List.map fst definitions)
    (List.map
       (fun (name, schema) -> (name, Fixture.written "Fixture" schema))
       definitions)

let written definitions =
  match generated definitions with
  | Ok models ->
      String.concat "\n" (List.map Haskell_syntax.text models.M.modules)
  | Error message -> Alcotest.fail message

let contains text part =
  let n = String.length part in
  let rec at i =
    i + n <= String.length text && (String.sub text i n = part || at (i + 1))
  in
  at 0

let holds what definitions parts =
  case what (fun () ->
      let haskell = written definitions in
      List.iter
        (fun part ->
          if not (contains haskell part) then
            Alcotest.failf "no %S in:\n%s" part haskell)
        parts)

let refused what definitions expected =
  case what (fun () ->
      match generated definitions with
      | Ok _ -> Alcotest.fail "was generated"
      | Error message ->
          if not (contains message expected) then
            Alcotest.failf "refused with %S" message)

let bytes = Author.schema ~type_:[ String ] ~format:Binary ()
let source = Author.schema ~type_:[ String ] ~format:Binary ~source:() ()
let held = Author.schema ~type_:[ String ] ~format:Binary ~source:() ~held:() ()

let several =
  Author.schema ~type_:[ String ] ~codes:[ "busRequest"; "transport" ] ()

let text_or_integer =
  Author.schema
    ~one_of:
      [
        Author.schema ~type_:[ String ] (); Author.schema ~type_:[ Integer ] ();
      ]
    ()

let () =
  Alcotest.run "haskell models"
    [
      ( "bytes",
        [
          holds "a named schema of bytes is a ByteString, as base64"
            [ ("Bytes", bytes) ]
            [
              "newtype Bytes = Bytes {bytesValue :: ByteString}";
              "Bytes <$> base64Bytes value";
              "toJSON (Bytes value) = base64Value value";
              "import Data.ByteString (ByteString)";
            ];
          holds "a record holds bytes by their schema's name"
            [
              ("Bytes", bytes);
              ( "Upload",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("file", Author.schema ~ref_:(Fixture.r "Bytes.json") ());
                    ]
                  ~required:[ "file" ] () );
            ]
            [ "uploadFile :: Bytes" ];
          refused "bytes stated in place"
            [
              ( "Upload",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("file", Author.schema ~type_:[ String ] ~format:Binary ());
                    ]
                  ~required:[ "file" ] () );
            ]
            "bytes stated in place";
        ] );
      ( "numbers",
        [
          case "a whole number is shown as Scientific shows it" (fun () ->
              Alcotest.(check (list string))
                "shown"
                [ "12.0"; "-3.0"; "1.0e7"; "1.2e8"; "9.007199254740991e15" ]
                (List.map M.scientific
                   [ 12.; -3.; 1e7; 1.2e8; 9007199254740991. ]));
          case "a number past 2^53 is refused" (fun () ->
              match M.scientific 1e17 with
              | shown -> Alcotest.failf "showed %S" shown
              | exception Invalid_argument _ -> ());
        ] );
      ( "codes",
        [
          holds "a named code of several vocabularies is a sum of their codes"
            [ ("RequestFailureCode", several) ]
            [
              "data RequestFailureCode = RequestFailureCodeBusRequest \
               BusRequestCode | RequestFailureCodeTransport TransportCode \
               deriving (Eq, Ord, Show)";
              "requestFailureCode (RequestFailureCodeBusRequest code) = \
               busRequestCode code";
              "parseRequestFailureCode value = asum \
               [RequestFailureCodeBusRequest <$> parseBusRequestCode value, \
               RequestFailureCodeTransport <$> parseTransportCode value]";
              "toJSON value = String (requestFailureCode value)";
              "import Data.Foldable (asum)";
              "import Xynolog.ErrorCodes (BusRequestCode (..), TransportCode \
               (..), busRequestCode, parseBusRequestCode, parseTransportCode, \
               transportCode)";
            ];
          case "a code of several vocabularies in place is refused" (fun () ->
              match
                generated
                  [
                    ( "Failure",
                      Author.schema ~type_:[ Object ] ~required:[ "code" ]
                        ~properties:[ ("code", several) ]
                        () );
                  ]
              with
              | Ok _ -> Alcotest.fail "was generated"
              | Error message -> Alcotest.failf "refused with %S" message
              | exception Invalid_argument message ->
                  if not (contains message "in place, which no schema names")
                  then Alcotest.failf "refused with %S" message);
        ] );
      ( "source",
        [
          holds "a named source of bytes is its length and what opens it"
            [ ("ByteSource", source) ]
            [
              "data ByteSource = ByteSource\n\
              \  { byteSourceLength :: Maybe Int64,\n\
              \    byteSourceOpen :: GivesPopper ()\n\
              \  }";
              "import Data.Int (Int64)";
              "import Network.HTTP.Client (GivesPopper)";
            ];
          holds
            "a named source the host may hold is a file's path, or its length \
             and what opens it"
            [ ("ByteSource", held) ]
            [
              "data ByteSource\n\
              \  = -- | Bytes the host holds, as a file: the SDK opens and \
               reads it, from the first byte, each time it is sent. Their \
               length is the file's size as the upload begins.\n\
              \    Held FilePath\n\
              \  | -- | Bytes the SDK opens and reads, from the first byte, \
               each time they are sent.\n\
              \    Produced\n\
              \      { byteSourceLength :: Maybe Int64,\n\
              \        byteSourceOpen :: GivesPopper ()\n\
              \      }";
              "import Data.Int (Int64)";
              "import Network.HTTP.Client (GivesPopper)";
            ];
          refused "a source of bytes stated in place"
            [
              ( "Upload",
                Author.schema ~type_:[ Object ] ~required:[ "file" ]
                  ~properties:[ ("file", source) ]
                  () );
            ]
            "a source of bytes stated in place";
        ] );
      ( "held",
        [
          holds "a type of a schema the table holds a value to is Held"
            [ ("Bytes", bytes) ]
            [
              "instance Held Bytes where heldAs _ = Component \"Bytes\"";
              "import Xynolog.Internal.Held (Held (..), HeldAs (..))";
            ];
          case "a type of its own that holds a value of another is a holder"
            (fun () ->
              match
                generated
                  [
                    ("Token", Author.schema ~type_:[ String ] ~min_length:1 ());
                    ( "Grant",
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [
                            ( "token",
                              Author.schema ~ref_:(Fixture.r "Token.json") () );
                          ]
                        ~required:[ "token" ] () );
                  ]
              with
              | Ok models ->
                  Alcotest.(check (list string))
                    "holders" [ "Token" ] models.M.holders
              | Error message -> Alcotest.fail message);
          case
            "a value of a schema the table holds is held to it as it is read, \
             and one of a type stated in place only decoded" (fun () ->
              let haskell =
                written
                  [
                    ( "Grant",
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [
                            ( "kind",
                              Author.schema ~type_:[ String ]
                                ~enum:[ String_literal "a"; String_literal "b" ]
                                () );
                          ]
                        ~required:[ "kind" ] () );
                  ]
              in
              if not (contains haskell "parseJSON = checked \"Grant\" $") then
                Alcotest.failf "Grant is not held in:\n%s" haskell;
              if not (contains haskell "instance FromJSON GrantKind") then
                Alcotest.failf "no GrantKind in:\n%s" haskell;
              if contains haskell "checked \"GrantKind\"" then
                Alcotest.failf "GrantKind is held in:\n%s" haskell);
        ] );
      ( "unwired",
        [
          holds "a type of no wire form whose members can be shown is Show"
            [
              ( "State",
                Author.schema
                  ~one_of:
                    [
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [
                            ( "status",
                              Author.schema ~type_:[ String ]
                                ~enum:[ String_literal "ready" ] () );
                            ("value", Author.schema ~type_parameter:"V" ());
                          ]
                        ~required:[ "status"; "value" ]
                        ~additional_properties:(Boolean_schema false) ();
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [
                            ( "status",
                              Author.schema ~type_:[ String ]
                                ~enum:[ String_literal "failed" ]
                                () );
                            ("error", Author.schema ~sdk_error:() ());
                          ]
                        ~required:[ "status"; "error" ]
                        ~additional_properties:(Boolean_schema false) ();
                    ]
                  ~discriminator:
                    { Schema.property_name = "status"; mapping = None }
                  ~type_parameters:[ "V" ] () );
            ]
            [
              "data State v = StateReady v | StateFailed SomeException \
               deriving (Show, Functor)";
            ];
          case "a record that holds the SDK's own error is Show and has no JSON"
            (fun () ->
              let haskell =
                written
                  [
                    ( "Row",
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [ ("id", Author.schema ~type_:[ String ] ()) ]
                        ~required:[ "id" ] () );
                    ( "Table",
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [
                            ( "rows",
                              Author.schema ~type_:[ Array ]
                                ~items:
                                  (Author.schema ~ref_:(Fixture.r "Row.json") ())
                                () );
                            ("isRead", Author.schema ~type_:[ Boolean ] ());
                            ("failure", Author.schema ~sdk_error:() ());
                          ]
                        ~required:[ "rows"; "isRead" ]
                        ~additional_properties:(Boolean_schema false) () );
                  ]
              in
              List.iter
                (fun part ->
                  if not (contains haskell part) then
                    Alcotest.failf "no %S in:\n%s" part haskell)
                [ "tableRows :: [Row]"; "tableFailure :: Maybe SomeException" ];
              List.iter
                (fun part ->
                  if contains haskell part then
                    Alcotest.failf "%S in:\n%s" part haskell)
                [ "FromJSON Table"; "ToJSON Table"; "checked \"Table\"" ]);
          case "a type of no wire form that holds bytes to read is not Show"
            (fun () ->
              let haskell =
                written
                  [
                    ( "Bytes",
                      Author.schema ~type_:[ String ] ~format:Binary ~stream:()
                        () );
                    ( "Read",
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [
                            ( "bytes",
                              Author.schema ~ref_:(Fixture.r "Bytes.json") () );
                          ]
                        ~required:[ "bytes" ] () );
                  ]
              in
              if contains haskell "Show" then
                Alcotest.failf "a Show in:\n%s" haskell);
        ] );
      ( "rules",
        [
          holds "a map whose allOf is one rule is read as the map"
            [
              ( "Labels",
                Author.schema ~type_:[ Object ]
                  ~additional_properties:(Author.schema ~type_:[ String ] ())
                  ~all_of:
                    [
                      Author.schema
                        ~not_:(Author.schema ~required:[ "name" ] ())
                        ();
                    ]
                  () );
            ]
            [ "KM.KeyMap Text" ];
        ] );
      ( "constructors",
        [
          refused "a union's constructor that a component's spells"
            [
              ("Foo", text_or_integer);
              ( "FooText",
                Author.schema ~type_:[ Object ]
                  ~properties:[ ("name", Author.schema ~type_:[ String ] ()) ]
                  () );
            ]
            "FooText: the constructor of both";
          refused "a union's constructor that a record in place spells"
            [
              ( "Foo",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("bar", text_or_integer);
                      ( "barText",
                        Author.schema ~type_:[ Object ]
                          ~properties:
                            [ ("name", Author.schema ~type_:[ String ] ()) ]
                          () );
                    ]
                  () );
            ]
            "FooBarText: the constructor of both";
        ] );
    ]
