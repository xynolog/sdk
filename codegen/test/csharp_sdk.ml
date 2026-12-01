(* What the C# SDK's models are made of a schema, and each schema they
   refuse: what the SDK's own generator refused as it compiled, now refused
   as the files are written. A keyword, type or format no schema of
   Protocol's may state is refused before, as the model reads the schema
   (Schema.decode). *)

open Xynolog_codegen
module M = Csharp_sdk.Models

let case name test = Alcotest.test_case name `Quick test
let file name = "components/schemas/" ^ name ^ ".json"

let validated name text =
  let json = Yojson.Safe.from_string text in
  match Decode.run ~file:(file name) json Schema.decode with
  | Ok (schema, _) -> Normalize.several_types_throughout schema
  | Error error -> failwith (Decode.error_to_string error)

(* The references here name schemas by path, so they need no index of [$id]s. *)
let ids = Result.get_ok (Decode.ids [])

(* The models of [roots], each a name, the place it is read from and its
   JSON, and [payloads] beside them, typed as one. *)
let made_at ?(identifiers = []) ?(payloads = []) roots =
  match
    Typing.make
      (Fixture.definitions_at
         (roots
         @ List.map (fun (name, text) -> (name, file name, text)) payloads))
      ~roots:(List.map (fun (name, _, _) -> name) roots @ List.map fst payloads)
      ~identifiers ~value_docs:[]
  with
  | typing ->
      M.make ~ids ~typings:[ typing ]
        ~roots:
          (List.map
             (fun (name, place, text) -> (name, place, validated name text))
             roots)
        ~made:
          (List.map (fun (name, text) -> (name, validated name text)) payloads)
  | exception Definitions.Refused message -> Error message

let made ?identifiers ?payloads schemas =
  made_at ?identifiers ?payloads
    (List.map (fun (name, text) -> (name, file name, text)) schemas)

let refuses ?payloads schemas expected () =
  match made ?payloads schemas with
  | Ok _ -> Alcotest.failf "expected the refusal\n  %s\nand none came" expected
  | Error message -> Alcotest.(check string) "refusal" expected message

let models schemas =
  match made schemas with
  | Ok t -> t
  | Error message -> Alcotest.failf "refused: %s" message

let names schemas () = List.map fst (models schemas).models

(* What Schema.decode refuses of a component. *)
let unread text () =
  match
    Decode.run ~file:(file "X") (Yojson.Safe.from_string text) Schema.decode
  with
  | Ok _ -> Alcotest.failf "read %s" text
  | Error _ -> ()

let object_ properties =
  Printf.sprintf {|{"type":"object","properties":{%s}}|} properties

let refusals =
  [
    case "a reference to no schema is refused"
      (refuses
         [ ("X", {|{"$ref":"./Absent.json"}|}) ]
         "$ref ./Absent.json names no schema");
    case "a schema that holds a value of another type and keys a map is refused"
      (refuses
         [
           ("Key", {|{"type":"string","minLength":1}|});
           ( "Where",
             {|{"type":"object","propertyNames":{"$ref":"./Key.json"},"additionalProperties":{"type":"integer"}}|}
           );
         ]
         "Key holds a value of another type, and keys a map");
    case "a member of no type it can be is refused"
      (refuses
         [ ("X", object_ {|"a":{"type":"array"}|}) ]
         "X.A has an unsupported type shape.");
    case "an enumeration of other than strings is refused"
      (refuses
         [ ("X", {|{"type":"integer","enum":[1,2]}|}) ]
         "X: an enumeration contains a non-string.");
    case "an enumeration whose members are one C# name is refused"
      (refuses
         [ ("X", {|{"type":"string","enum":["a-b","a_b"]}|}) ]
         "X has colliding C# enumeration names.");
    case "a model that is no object, enumeration or union is refused"
      (refuses
         [ ("X", {|{"description":"Something."}|}) ]
         "X is not an object schema.");
    case "an object whose members are one C# name is refused"
      (refuses
         [ ("X", object_ {|"a-b":{"type":"string"},"a_b":{"type":"string"}|}) ]
         "X has colliding C# property names.");
    case "an open object with a member named as what it keeps is refused"
      (refuses
         [
           ( "X",
             {|{"type":"object","properties":{"additionalProperties":{"type":"string"}},"additionalProperties":true}|}
           );
         ]
         "X has colliding C# property names.");
    case
      "an object whose other members are of a schema keeps them, so a member \
       named as what it keeps is refused"
      (refuses
         [
           ( "X",
             {|{"type":"object","properties":{"additionalProperties":{"type":"string"}},"additionalProperties":{"type":"string"}}|}
           );
         ]
         "X has colliding C# property names.");
    case "a code of several vocabularies in place is refused"
      (refuses
         [
           ( "X",
             object_
               {|"c":{"type":"string","x-xynolog-codes":["busRequest","transport"]}|}
           );
         ]
         "X.C: a code of several vocabularies (busRequest, transport) in \
          place, which no schema names");
    case "a source of bytes in place is refused"
      (refuses
         [
           ( "X",
             object_
               {|"f":{"type":"string","format":"binary","x-xynolog-source":true}|}
           );
         ]
         "X.F: a source of bytes in place, which no schema names");
    case "a payload named as a component is refused"
      (refuses
         ~payloads:[ ("X", {|{"type":"object","maxProperties":0}|}) ]
         [ ("X", object_ {|"a":{"type":"string"}|}) ]
         "X is named twice among the schemas the models are made from");
    case "a reference into a file names the root read from there" (fun () ->
        match
          made_at
            [
              ( "X",
                file "X",
                object_ {|"a":{"$ref":"../../client/t.json#/types/Y"}|} );
              ("Y", "client/t.json#/types/Y", object_ {|"b":{"type":"string"}|});
            ]
        with
        | Ok t ->
            Alcotest.(check (list string))
              "models" [ "X"; "Y" ] (List.map fst t.models)
        | Error message -> Alcotest.failf "refused: %s" message);
    case "patternProperties is unread"
      (unread {|{"type":"object","patternProperties":{"x":{"type":"string"}}}|});
    case "a format other than the spec's is unread"
      (unread {|{"type":"string","format":"uuid"}|});
    case "OpenAPI 3.0's nullable is unread"
      (unread {|{"type":"string","nullable":true}|});
    case "additionalProperties of a number is unread"
      (unread {|{"type":"object","additionalProperties":3}|});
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
                {|{"type":"object","properties":{"token":{"$ref":"./Token.json"}},"required":["token"]}|}
              );
              ("Token", {|{"type":"string","minLength":1}|});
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
        Printf.sprintf
          {|{"type":"string","format":"binary","x-xynolog-source":true%s}|}
          (if held then {|,"x-xynolog-held":true|} else "") );
      ("X", object_ {|"f":{"$ref":"./Source.json"}|});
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
    case
      "a record that holds a source of bytes has no wire form: no converter, \
       and no schema the SDK validates against" (fun () ->
        List.iter
          (fun held ->
            let t = source_and_holder ~held () in
            Fixture.lacks (model_text t "X") "Serialization.";
            Alcotest.(check (list string)) "schemas" [] (List.map fst t.schemas))
          [ false; true ]);
    case
      "a code of several vocabularies is the error codes' type, no model of \
       its own" (fun () ->
        let t =
          models
            [
              ( "Failed",
                {|{"type":"string","x-xynolog-codes":["busRequest","transport"]}|}
              );
              ("X", object_ {|"c":{"$ref":"./Failed.json"}|});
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
                    ("Text", {|{"type":"string"}|});
                    ("XId", {|{"type":"string","pattern":"^x$"}|});
                    ( "X",
                      object_
                        {|"id":{"$ref":"./XId.json"},"t":{"$ref":"./Text.json"}|}
                    );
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
                 object_
                   {|"kind":{"type":"string","enum":["a","b"]},"rows":{"type":"array","items":{"type":"object","properties":{"state":{"type":"string","enum":["on"]}}}}|}
               );
             ]
             ()));
    case "a model of its own takes Value until its name is no other's"
      (fun () ->
        Alcotest.(check (list string))
          "models"
          [ "X"; "XKind"; "XKindValue" ]
          (names
             [
               ("XKind", {|{"type":"string","enum":["k"]}|});
               ("X", object_ {|"kind":{"type":"string","enum":["a","b"]}|});
             ]
             ()));
    case "a member's model of its own is found by the member" (fun () ->
        let t =
          models
            [
              ("CommandError", object_ {|"code":{"type":"string","enum":["a"]}|});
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
              ("Code", {|{"type":"string","enum":["a"]}|});
              ("CommandError", object_ {|"code":{"$ref":"./Code.json"}|});
            ]
        in
        Alcotest.(check (option string))
          "code" None
          (t.member_type "CommandError" "code"));
    case "what the type writers do not read of a schema is validated" (fun () ->
        let stated =
          {|{"type":"object","properties":{"a":{"type":"string","const":"c"},"b":{"type":"object","additionalProperties":{"type":"string"},"propertyNames":{"type":"string","maxLength":3},"minProperties":1,"not":{"required":["x"]}}}}|}
        in
        Alcotest.(check string)
          "validated" stated
          (Yojson.Safe.to_string
             (Schema.runtime
                (List.assoc "X" (models [ ("X", stated) ]).schemas))));
    case "a schema that is true is any JSON, no model of its own" (fun () ->
        Alcotest.(check (list string))
          "models" [ "X" ]
          (names [ ("X", object_ {|"a":true|}) ] ()));
    case "a reference into a member of a file is that member's schema"
      (fun () ->
        Alcotest.(check (list string))
          "models" [ "X"; "Y" ]
          (names
             [
               ("X", object_ {|"a":{"$ref":"./Y.json#/properties/b"}|});
               ("Y", object_ {|"b":{"type":"string"}|});
             ]
             ()));
    case "a named list is a record of its own" (fun () ->
        Alcotest.(check (list string))
          "models" [ "Thing"; "Things"; "X" ]
          (names
             [
               ("Thing", object_ {|"a":{"type":"string"}|});
               ("Things", {|{"type":"array","items":{"$ref":"./Thing.json"}}|});
               ("X", object_ {|"things":{"$ref":"./Things.json"}|});
             ]
             ()));
    case "a list of two types is a union of each" (fun () ->
        Alcotest.(check (list string))
          "models" [ "X"; "XA" ]
          (names [ ("X", object_ {|"a":{"type":["string","integer"]}|}) ] ()));
    case "the schemas are those given, then each made in place, in order"
      (fun () ->
        Alcotest.(check (list string))
          "schemas" [ "B"; "A"; "AKind" ]
          (List.map fst
             (models
                [
                  ("B", {|{"type":"string","enum":["b"]}|});
                  ("A", object_ {|"kind":{"type":"string","enum":["a"]}|});
                ])
               .schemas));
  ]

(* A directory of generated files refuses one no run writes. *)
let stale =
  [
    case "a file no run writes is refused" (fun () ->
        let root = Filename.temp_dir "csharp" "" in
        let directory = "Generated" in
        Sys.mkdir (Filename.concat root directory) 0o755;
        List.iter
          (fun name ->
            Out_channel.with_open_bin
              (Filename.concat root (directory ^ "/" ^ name))
              (fun oc -> output_string oc "x"))
          [ "Kept.g.cs"; "Gone.g.cs" ];
        Alcotest.(check (list string))
          "refusals"
          [
            "Generated/Gone.g.cs: /: is a generated file no run writes: delete \
             it";
          ]
          (List.map Decode.error_to_string
             (Output.stale ~root ~directory
                [ { Output.path = "Generated/Kept.g.cs"; text = "x" } ])));
  ]

let () =
  Alcotest.run "csharp_sdk"
    [
      ("refusals", refusals);
      ("readings", readings);
      ("writings", writings);
      ("stale", stale);
    ]
