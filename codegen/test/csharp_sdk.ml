(* What the C# SDK's models are made of a schema, and each schema they
   refuse: what the SDK's own generator refused as it compiled, now refused
   as the files are written. *)

open Xynolog_codegen
module M = Csharp_sdk.Models

let case name test = Alcotest.test_case name `Quick test
let file name = "components/schemas/" ^ name ^ ".json"

let validated name schema =
  Normalize.several_types_throughout (Fixture.written (file name) schema)

(* The references here name schemas by path, so they need no index of [$id]s. *)
let ids = Result.get_ok (Decode.ids [])

(* The models of [roots], each a name, the place it is read from and its
   schema, and [payloads] beside them, typed as one. *)
let made_at ?(identifiers = []) ?(payloads = []) roots =
  match
    Typing.make
      (Fixture.definitions_at
         (roots
         @ List.map (fun (name, schema) -> (name, file name, schema)) payloads))
      ~roots:(List.map (fun (name, _, _) -> name) roots @ List.map fst payloads)
      ~identifiers ~value_docs:[]
  with
  | typing ->
      M.make ~ids ~typings:[ typing ]
        ~roots:
          (List.map
             (fun (name, place, schema) -> (name, place, validated name schema))
             roots)
        ~made:
          (List.map
             (fun (name, schema) -> (name, validated name schema))
             payloads)
  | exception Definitions.Refused message -> Error message

let made ?identifiers ?payloads schemas =
  made_at ?identifiers ?payloads
    (List.map (fun (name, schema) -> (name, file name, schema)) schemas)

let refuses ?payloads schemas expected () =
  match made ?payloads schemas with
  | Ok _ -> Alcotest.failf "expected the refusal\n  %s\nand none came" expected
  | Error message -> Alcotest.(check string) "refusal" expected message

let models schemas =
  match made schemas with
  | Ok t -> t
  | Error message -> Alcotest.failf "refused: %s" message

let names schemas () = List.map fst (models schemas).models

let refusals =
  [
    case "a reference to no schema is refused"
      (refuses
         [ ("X", Author.schema ~ref_:(Fixture.r "./Absent.json") ()) ]
         "$ref ./Absent.json names no schema");
    case "a schema that holds a value of another type and keys a map is refused"
      (refuses
         [
           ("Key", Author.schema ~type_:[ String ] ~min_length:1 ());
           ( "Where",
             Author.schema ~type_:[ Object ]
               ~additional_properties:(Author.schema ~type_:[ Integer ] ())
               ~property_names:(Author.schema ~ref_:(Fixture.r "./Key.json") ())
               () );
         ]
         "Key holds a value of another type, and keys a map");
    case "a member of no type it can be is refused"
      (refuses
         [
           ( "X",
             Author.schema ~type_:[ Object ]
               ~properties:[ ("a", Author.schema ~type_:[ Null ] ()) ]
               () );
         ]
         "X.A has an unsupported type shape.");
    case "a union member that takes the name of its signatures is refused"
      (refuses
         [
           ( "X",
             Author.schema
               ~one_of:
                 [
                   Author.schema ~title:"Signatures" ~type_:[ Object ]
                     ~properties:[ ("a", Author.schema ~type_:[ String ] ()) ]
                     ~required:[ "a" ]
                     ~additional_properties:(Boolean_schema false) ();
                   Author.schema ~title:"Other" ~type_:[ Object ]
                     ~properties:[ ("b", Author.schema ~type_:[ String ] ()) ]
                     ~required:[ "b" ]
                     ~additional_properties:(Boolean_schema false) ();
                 ]
               () );
         ]
         "X: its member Signatures takes the name of its signatures");
    case "an enumeration of other than strings is refused"
      (refuses
         [
           ( "X",
             Author.schema ~type_:[ Integer ]
               ~enum:[ Int_literal 1; Int_literal 2 ]
               () );
         ]
         "X: an enumeration contains a non-string.");
    case "an enumeration whose members are one C# name is refused"
      (refuses
         [
           ( "X",
             Author.schema ~type_:[ String ]
               ~enum:[ String_literal "a-b"; String_literal "a_b" ]
               () );
         ]
         "X has colliding C# enumeration names.");
    case "a model that is no object, enumeration or union is refused"
      (refuses
         [ ("X", Author.schema ~description:"Something." ()) ]
         "X is not an object schema.");
    case "an object whose members are one C# name is refused"
      (refuses
         [
           ( "X",
             Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ("a-b", Author.schema ~type_:[ String ] ());
                   ("a_b", Author.schema ~type_:[ String ] ());
                 ]
               () );
         ]
         "X has colliding C# property names.");
    case "an open object with a member named as what it keeps is refused"
      (refuses
         [
           ( "X",
             Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ("additionalProperties", Author.schema ~type_:[ String ] ());
                 ]
               ~additional_properties:(Boolean_schema true) () );
         ]
         "X has colliding C# property names.");
    case
      "an object whose other members are of a schema keeps them, so a member \
       named as what it keeps is refused"
      (refuses
         [
           ( "X",
             Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ("additionalProperties", Author.schema ~type_:[ String ] ());
                 ]
               ~additional_properties:(Author.schema ~type_:[ String ] ())
               () );
         ]
         "X has colliding C# property names.");
    case "a code of several vocabularies in place is refused"
      (refuses
         [
           ( "X",
             Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ( "c",
                     Author.schema ~type_:[ String ]
                       ~codes:[ "busRequest"; "transport" ]
                       () );
                 ]
               () );
         ]
         "X.C: a code of several vocabularies (busRequest, transport) in \
          place, which no schema names");
    case "a source of bytes in place is refused"
      (refuses
         [
           ( "X",
             Author.schema ~type_:[ Object ]
               ~properties:
                 [
                   ( "f",
                     Author.schema ~type_:[ String ] ~format:Binary ~source:()
                       () );
                 ]
               () );
         ]
         "X.F: a source of bytes in place, which no schema names");
    case "a payload named as a component is refused"
      (refuses
         ~payloads:
           [ ("X", Author.schema ~type_:[ Object ] ~max_properties:0 ()) ]
         [
           ( "X",
             Author.schema ~type_:[ Object ]
               ~properties:[ ("a", Author.schema ~type_:[ String ] ()) ]
               () );
         ]
         "X is named twice among the schemas the models are made from");
    case "a reference into a file names the root read from there" (fun () ->
        match
          made_at
            [
              ( "X",
                file "X",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "a",
                        Author.schema
                          ~ref_:(Fixture.r "../../client/t.json#/types/Y")
                          () );
                    ]
                  () );
              ( "Y",
                "client/t.json#/types/Y",
                Author.schema ~type_:[ Object ]
                  ~properties:[ ("b", Author.schema ~type_:[ String ] ()) ]
                  () );
            ]
        with
        | Ok t ->
            Alcotest.(check (list string))
              "models" [ "X"; "Y" ] (List.map fst t.models)
        | Error message -> Alcotest.failf "refused: %s" message);
  ]

(* The type of [owner]'s property [name], as its model declares it. *)
let property_type (t : M.t) owner name =
  let rec typed = function
    | Csharp_syntax.Property { name = n; type_; _ } when n = name -> Some type_
    | Documented (_, member) -> typed member
    | _ -> None
  in
  match
    List.find_map
      (function
        | Csharp_syntax.Type { name = n; body = Some (_, members); _ }
          when n = owner ->
            List.find_map typed members
        | _ -> None)
      (List.assoc owner t.models)
  with
  | Some type_ -> type_
  | None -> Alcotest.failf "%s models no %s" owner name

(* Error codes of a bus vocabulary and a transport one, which name a code
   alike but for its dots, and a control one. *)
let vocabulary member go_name codes : Error_codes.Table.vocabulary =
  {
    member;
    name = go_name;
    go_name;
    docs = "Docs.";
    codes =
      List.map
        (fun code -> { Error_codes.Table.code; docs = "Docs."; go = "" })
        codes;
  }

let error_codes : Error_codes.Table.t =
  let bus =
    vocabulary "busRequest" "BusRequestErrorCode"
      [ "bus.timeout"; "bus.unauthorized" ]
  and transport =
    vocabulary "transport" "TransportErrorCode" [ "unauthorized"; "error" ]
  in
  {
    bus;
    wire = [];
    unrecognized = List.hd bus.codes;
    transport;
    exact = [];
    from = None;
    unclassified = List.nth transport.codes 1;
    limit_refusals = [];
    others = [];
    control = vocabulary "control" "ControlErrorCode" [ "control.failed" ];
    rpc_codes = [];
    answered = [];
  }

let several_code code =
  match Csharp_sdk.several_code error_codes code with
  | Ok decls ->
      Csharp_syntax.text
        { header = []; nullable = true; usings = []; namespace = "X"; decls }
  | Error errors ->
      Alcotest.failf "refused: %s"
        (String.concat "; " (List.map Decode.error_to_string errors))

let writings =
  [
    case
      "a schema that holds a value of another type is a record that holds it, \
       read as its value" (fun () ->
        let t =
          models
            [
              ( "Holder",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "token",
                        Author.schema ~ref_:(Fixture.r "./Token.json") () );
                    ]
                  ~required:[ "token" ] () );
              ("Token", Author.schema ~type_:[ String ] ~min_length:1 ());
            ]
        in
        Alcotest.(check string)
          "member" "global::Xynolog.Types.Token"
          (Csharp_syntax.type_text (property_type t "Holder" "Token"));
        Fixture.has
          (Csharp_syntax.text
             {
               header = [];
               nullable = true;
               usings = [];
               namespace = "X";
               decls = List.assoc "Token" t.models;
             })
          "[global::Xynolog.Serialization.WireValue]\n\
           public sealed record Token(string Value);");
    case
      "a code of several vocabularies is made from a code of each, and reads \
       any of theirs" (fun () ->
        let text = several_code ("Failed", [ "busRequest"; "transport" ]) in
        Fixture.has text "public readonly record struct Failed";
        Fixture.has text
          "public static Failed OfBusRequest(string code) => code switch";
        Fixture.has text "BusRequestErrorCode.Unauthorized => new(code),";
        Fixture.has text
          "_ => throw new \
           global::System.ArgumentOutOfRangeException(nameof(code), code, \"No \
           code of BusRequestErrorCode.\"),";
        Fixture.has text
          "public static Failed OfTransport(string code) => code switch";
        Fixture.has text "if (text is not null && Holds(text))";
        Fixture.has text "BusRequestErrorCode.Timeout => true,";
        Fixture.has text "TransportErrorCode.Error => true,";
        Fixture.lacks text "ControlErrorCode";
        Fixture.has text "internal sealed class FailedJsonConverter");
    case "a code of a vocabulary errors/codes.json has none of is refused"
      (fun () ->
        match
          Csharp_sdk.several_code error_codes ("Failed", [ "busRequest"; "job" ])
        with
        | Ok _ -> Alcotest.fail "made a code of no vocabulary"
        | Error errors ->
            Alcotest.(check (list string))
              "refusals"
              [
                "components/schemas: /: Failed names job, which is no \
                 vocabulary";
              ]
              (List.map Decode.error_to_string errors));
  ]

(* A source of bytes, held by the host as well where [held], and a record
   that holds one. *)
let source_and_holder ?(held = false) () =
  models
    [
      ( "Source",
        Author.schema ~type_:[ String ] ~format:Binary ~source:()
          ?held:(if held then Some () else None)
          () );
      ( "X",
        Author.schema ~type_:[ Object ]
          ~properties:
            [ ("f", Author.schema ~ref_:(Fixture.r "./Source.json") ()) ]
          () );
    ]

let model_text (t : M.t) name =
  Csharp_syntax.text
    {
      header = [];
      nullable = true;
      usings = [];
      namespace = "X";
      decls = List.assoc name t.models;
    }

let readings =
  [
    case
      "a source of bytes is a partial record of the function that opens them \
       and their length" (fun () ->
        let t = source_and_holder () in
        Alcotest.(check (list string))
          "models" [ "Source"; "X" ] (List.map fst t.models);
        Fixture.has (model_text t "Source")
          "public sealed partial record \
           Source(global::System.Func<global::System.IO.Stream> Open, long? \
           Length);";
        Alcotest.(check string)
          "type" "global::Xynolog.Types.Source"
          (match property_type t "X" "F" with
          | Csharp_syntax.Nullable (T name) -> name
          | _ -> "another type"));
    case
      "a source of bytes the host may hold is a closed partial record of a \
       held file and produced bytes" (fun () ->
        let text = model_text (source_and_holder ~held:true ()) "Source" in
        List.iter (Fixture.has text)
          [
            "public closed partial record Source";
            "public sealed record Held(global::System.IO.FileInfo File) : \
             Source;";
            "public sealed record \
             Produced(global::System.Func<global::System.IO.Stream> Open, \
             long? Length) : Source;";
            "/// <summary>Bytes the host holds, a file,";
            "/// <summary>Bytes the SDK opens and reads,";
          ];
        Fixture.lacks text "Serialization.");
    case "a record that holds a source of bytes has no wire form: no converter"
      (fun () ->
        List.iter
          (fun held ->
            Fixture.lacks
              (model_text (source_and_holder ~held ()) "X")
              "Serialization.")
          [ false; true ]);
    case
      "a code of several vocabularies is the error codes' type, no model of \
       its own" (fun () ->
        let t =
          models
            [
              ( "Failed",
                Author.schema ~type_:[ String ]
                  ~codes:[ "busRequest"; "transport" ]
                  () );
              ( "X",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("c", Author.schema ~ref_:(Fixture.r "./Failed.json") ());
                    ]
                  () );
            ]
        in
        Alcotest.(check (list string)) "models" [ "X" ] (List.map fst t.models);
        Alcotest.(check (list (pair string (list string))))
          "several codes"
          [ ("Failed", [ "busRequest"; "transport" ]) ]
          t.several_codes;
        Alcotest.(check string)
          "type" "global::Xynolog.Errors.Failed"
          (match property_type t "X" "C" with
          | Csharp_syntax.Nullable (T name) -> name
          | _ -> "another type"));
    case "a plain text is a record of its own, an identifier no model"
      (fun () ->
        Alcotest.(check (list string))
          "models" [ "Text"; "X" ]
          (List.map fst
             (match
                made ~identifiers:[ "XId" ]
                  [
                    ("Text", Author.schema ~type_:[ String ] ());
                    ("XId", Author.schema ~type_:[ String ] ~pattern:"^x$" ());
                    ( "X",
                      Author.schema ~type_:[ Object ]
                        ~properties:
                          [
                            ( "id",
                              Author.schema ~ref_:(Fixture.r "./XId.json") () );
                            ( "t",
                              Author.schema ~ref_:(Fixture.r "./Text.json") ()
                            );
                          ]
                        () );
                  ]
              with
             | Ok t -> t.models
             | Error message -> Alcotest.failf "refused: %s" message)));
    case "what a member states in place is named for its owner and place"
      (fun () ->
        Alcotest.(check (list string))
          "models"
          [ "X"; "XKind"; "XRowsItem"; "XRowsItemState" ]
          (names
             [
               ( "X",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "kind",
                         Author.schema ~type_:[ String ]
                           ~enum:[ String_literal "a"; String_literal "b" ]
                           () );
                       ( "rows",
                         Author.schema ~type_:[ Array ]
                           ~items:
                             (Author.schema ~type_:[ Object ]
                                ~properties:
                                  [
                                    ( "state",
                                      Author.schema ~type_:[ String ]
                                        ~enum:[ String_literal "on" ] () );
                                  ]
                                ())
                           () );
                     ]
                   () );
             ]
             ()));
    case "a model of its own takes Value until its name is no other's"
      (fun () ->
        Alcotest.(check (list string))
          "models"
          [ "X"; "XKind"; "XKindValue" ]
          (names
             [
               ( "XKind",
                 Author.schema ~type_:[ String ] ~enum:[ String_literal "k" ] ()
               );
               ( "X",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "kind",
                         Author.schema ~type_:[ String ]
                           ~enum:[ String_literal "a"; String_literal "b" ]
                           () );
                     ]
                   () );
             ]
             ()));
    case "a member's model of its own is found by the member" (fun () ->
        let t =
          models
            [
              ( "CommandError",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ( "code",
                        Author.schema ~type_:[ String ]
                          ~enum:[ String_literal "a" ] () );
                    ]
                  () );
            ]
        in
        Alcotest.(check (option string))
          "code" (Some "CommandErrorCode")
          (t.member_type "CommandError" "code"));
    case "a member that refers to a model is made as no model of its own"
      (fun () ->
        let t =
          models
            [
              ( "Code",
                Author.schema ~type_:[ String ] ~enum:[ String_literal "a" ] ()
              );
              ( "CommandError",
                Author.schema ~type_:[ Object ]
                  ~properties:
                    [
                      ("code", Author.schema ~ref_:(Fixture.r "./Code.json") ());
                    ]
                  () );
            ]
        in
        Alcotest.(check (option string))
          "code" None
          (t.member_type "CommandError" "code"));
    case "a schema that is true is any JSON, no model of its own" (fun () ->
        Alcotest.(check (list string))
          "models" [ "X" ]
          (names
             [
               ( "X",
                 Author.schema ~type_:[ Object ]
                   ~properties:[ ("a", Boolean_schema true) ]
                   () );
             ]
             ()));
    case "a reference into a member of a file is that member's schema"
      (fun () ->
        Alcotest.(check (list string))
          "models" [ "X"; "Y" ]
          (names
             [
               ( "X",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "a",
                         Author.schema
                           ~ref_:(Fixture.r "./Y.json#/properties/b")
                           () );
                     ]
                   () );
               ( "Y",
                 Author.schema ~type_:[ Object ]
                   ~properties:[ ("b", Author.schema ~type_:[ String ] ()) ]
                   () );
             ]
             ()));
    case "a named list is a record of its own" (fun () ->
        Alcotest.(check (list string))
          "models" [ "Thing"; "Things"; "X" ]
          (names
             [
               ( "Thing",
                 Author.schema ~type_:[ Object ]
                   ~properties:[ ("a", Author.schema ~type_:[ String ] ()) ]
                   () );
               ( "Things",
                 Author.schema ~type_:[ Array ]
                   ~items:(Author.schema ~ref_:(Fixture.r "./Thing.json") ())
                   () );
               ( "X",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [
                       ( "things",
                         Author.schema ~ref_:(Fixture.r "./Things.json") () );
                     ]
                   () );
             ]
             ()));
    case "a list of two types is a union of each" (fun () ->
        Alcotest.(check (list string))
          "models" [ "X"; "XA" ]
          (names
             [
               ( "X",
                 Author.schema ~type_:[ Object ]
                   ~properties:
                     [ ("a", Author.schema ~type_:[ String; Integer ] ()) ]
                   () );
             ]
             ()));
  ]

let () =
  Alcotest.run "csharp_sdk"
    [ ("refusals", refusals); ("readings", readings); ("writings", writings) ]
