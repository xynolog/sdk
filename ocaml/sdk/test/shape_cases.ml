(* Shared cases from client/shape-cases.json: each case's value held to the
   schema it names, found by that name (Models.of_name), from the value
   itself, its first fault the one the case states, or none. *)
module T = Protocol_cases.Client_shape_cases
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

let () =
  if T.table.cases = [] then failwith "shape-cases.json states no case";
  Alcotest.run "shape cases"
    [
      ( "shapes",
        List.map
          (fun row -> Alcotest.test_case (why row) `Quick (case row))
          T.table.cases );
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
    ]
