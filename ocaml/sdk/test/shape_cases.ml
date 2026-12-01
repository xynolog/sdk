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
    ]
