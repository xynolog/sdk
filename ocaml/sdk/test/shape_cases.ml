(* Shared cases from client/shape-cases.json: each case's value held to the
   schema it names, found by that name (Models.of_name), from the value
   itself, its first fault the one the case states, or none. *)
module T = Xynolog.Protocol_data.Client_shape_cases

let client_shape_cases =
  Xynolog.Protocol_data.client_shape_cases Protocol_root.root

module M = Xynolog.Models

let held schema value =
  match M.of_name schema with
  | None -> Alcotest.fail ("the table has no schema " ^ schema)
  | Some (Descriptor descriptor) ->
      Result.map M.json (M.decode descriptor (Yojson.Safe.to_string value))

let case (row : T.cases_item) () =
  match row with
  | Shape_accepted { schema; value; _ } -> (
      match held schema value with
      | Ok _ -> ()
      | Error (M.Invalid_payload fault) ->
          Alcotest.fail
            (Printf.sprintf "refused at %S, %s" fault.member
               (Xynolog.Enums.Frame_refusal_reason.to_string fault.reason))
      | Error (M.Invalid_json message) -> Alcotest.fail message)
  | Shape_refused { schema; value; member; reason = stated; _ } -> (
      match held schema value with
      | Error (M.Invalid_payload fault) ->
          Alcotest.(check string) "member" member fault.member;
          Alcotest.(check string)
            "reason"
            (T.frame_refusal_reason_value stated)
            (Xynolog.Enums.Frame_refusal_reason.to_string fault.reason)
      | Ok _ -> Alcotest.fail "the value was read"
      | Error (M.Invalid_json message) -> Alcotest.fail message)

(* A map of a GatheredContext, of as many members as its schema states at
   most, and of one more. *)
let most_members () =
  let context types =
    `Assoc
      [
        ( "focus",
          `Assoc
            [
              ("kind", `String "resource");
              ( "resource",
                `Assoc
                  [
                    ("@context", `String "c");
                    ("@id", `String "res-1");
                    ("name", `String "n");
                    ("representations", `List []);
                  ] );
            ] );
        ("graph", `Assoc [ ("nodes", `List []); ("edges", `List []) ]);
        ( "metadata",
          `Assoc
            [
              ( "entityTypeFrequencies",
                `Assoc
                  (List.init types (fun n -> (Printf.sprintf "T%d" n, `Int 1)))
              );
            ] );
      ]
  in
  let fault types =
    match held "GatheredContext" (context types) with
    | Ok _ -> None
    | Error (M.Invalid_payload fault) -> Some fault.member
    | Error (M.Invalid_json message) -> Alcotest.fail message
  in
  Alcotest.(check (option string)) "100 members" None (fault 100);
  Alcotest.(check (option string))
    "101 members" (Some "metadata.entityTypeFrequencies") (fault 101)

(* [text] as [schema]'s typed read reads it. *)
let read schema text =
  match M.of_name schema with
  | None -> Alcotest.fail ("the table has no schema " ^ schema)
  | Some (Descriptor descriptor) -> (
      match M.read descriptor (Yojson.Raw.from_string text) with
      | Ok read -> Yojson.Safe.from_string (M.encode read)
      | Error fault -> Alcotest.fail ("refused at " ^ fault.member))

let read_as schema text expected () =
  Alcotest.(check string)
    schema
    (Yojson.Safe.to_string (Yojson.Safe.from_string expected))
    (Yojson.Safe.to_string (read schema text))

let why : T.cases_item -> string = function
  | Shape_accepted { why; _ } | Shape_refused { why; _ } -> why

(* Each schema of these cases that states a text is a code
   (x-xynolog-codes), by its name, as Protocol states it. *)
let coded =
  [
    ( "RequestFailureCode",
      Xynolog.Protocol_data.schema Protocol_root.root
        "https://xynolog.org/protocol/RequestFailureCode.json" );
    ( "ErrorData",
      Xynolog.Protocol_data.schema Protocol_root.root
        "https://xynolog.org/protocol/ErrorData.json" );
  ]

(* What [schema] states is a code: each vocabulary it names, by its member,
   empty for the value itself. *)
let coded_members schema =
  let names = function
    | `Assoc fields -> (
        match List.assoc_opt "x-xynolog-codes" fields with
        | Some (`List names) -> Some (List.map Yojson.Safe.Util.to_string names)
        | _ -> None)
    | _ -> None
  in
  let properties =
    match schema with
    | `Assoc fields -> (
        match List.assoc_opt "properties" fields with
        | Some (`Assoc properties) -> properties
        | _ -> [])
    | _ -> []
  in
  List.filter_map
    (fun (member, held) -> Option.map (fun n -> (member, n)) (names held))
    (("", schema) :: properties)

(* Each case's text that its schema states is a code is one of the codes
   Error_codes.code_vocabularies gives the vocabularies the keyword names,
   unless the case refuses it there. *)
let codes () =
  let held =
    List.fold_left
      (fun held row ->
        let schema, value, refused_at =
          match row with
          | T.Shape_accepted { schema; value; _ } -> (schema, value, None)
          | Shape_refused { schema; value; member; _ } ->
              (schema, value, Some member)
        in
        match List.assoc_opt schema coded with
        | None -> held
        | Some stated ->
            List.fold_left
              (fun held (member, names) ->
                let at =
                  if member = "" then Some value
                  else
                    match value with
                    | `Assoc fields -> List.assoc_opt member fields
                    | _ -> None
                in
                match at with
                | Some (`String code) ->
                    let is_code =
                      List.exists
                        (fun name ->
                          match
                            List.assoc_opt name
                              Xynolog.Error_codes.code_vocabularies
                          with
                          | Some codes -> List.mem code codes
                          | None ->
                              Alcotest.fail
                                ("code_vocabularies has no vocabulary " ^ name))
                        names
                    in
                    Alcotest.(check bool)
                      (why row ^ ": " ^ code)
                      (refused_at <> Some member)
                      is_code;
                    held + 1
                | _ -> held)
              held (coded_members stated))
      0 client_shape_cases.cases
  in
  if held = 0 then Alcotest.fail "no case's schema states x-xynolog-codes"

let () =
  if client_shape_cases.cases = [] then
    failwith "shape-cases.json states no case";
  Alcotest.run "shape cases"
    [
      ( "shapes",
        List.map
          (fun row -> Alcotest.test_case (why row) `Quick (case row))
          client_shape_cases.cases );
      ( "sizes",
        [
          Alcotest.test_case "a map holds no more members than it says" `Quick
            most_members;
        ] );
      ( "read past",
        [
          Alcotest.test_case
            "a member no part of an object's schema names is read past, at any \
             depth"
            `Quick
            (read_as "GatherFailed"
               {|{"message":"m","annotationId":"a-1","unnamed":{"kept":true}}|}
               {|{"message":"m","annotationId":"a-1"}|});
          Alcotest.test_case
            "every member of an object a part allows any member of is kept"
            `Quick
            (read_as "ScoredResource"
               {|{"@context":"c","@id":"res-1","name":"n","representations":[],"score":1,"unnamed":true}|}
               {|{"@context":"c","@id":"res-1","name":"n","representations":[],"score":1,"unnamed":true}|});
        ] );
      ("codes", [ Alcotest.test_case "x-xynolog-codes" `Quick codes ]);
    ]
