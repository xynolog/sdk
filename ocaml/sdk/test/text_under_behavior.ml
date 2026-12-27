(* The text under a rectangle on a page, held to every case of Protocol's
   annotations/text-under-cases.json. *)

open Xynolog
module Cases = Protocol_data.Annotations_text_under_cases

let annotations_text_under_cases =
  Protocol_data.annotations_text_under_cases Protocol_root.root

let text_under anchored (rect : Cases.pdf_coordinate) =
  let anchored =
    match
      Models.decode Models.anchored_text (Yojson.Safe.to_string anchored)
    with
    | Ok anchored -> Records.Anchored_text.of_model anchored
    | Error _ -> Alcotest.fail "the case's text is no AnchoredText"
  in
  let { Cases.page; x; y; width; height } = rect in
  match Annotations.text_under anchored { page; x; y; width; height } with
  | under -> Ok under
  | exception Annotations.Span_refused { code } ->
      Error (Error_codes.Span_refusal.code code)

let case : Cases.cases_item -> unit Alcotest.test_case =
  let runs why anchored rect expected =
    Alcotest.test_case why `Quick (fun () ->
        Alcotest.(check (result string string))
          "the text under it, or why it is refused" expected
          (text_under anchored rect))
  in
  function
  | Answered { why; anchored; rect; under } -> runs why anchored rect (Ok under)
  | Refused { why; anchored; rect; refused } ->
      runs why anchored rect (Error refused)

let () =
  Alcotest.run "text under a rectangle"
    [ ("each case", List.map case annotations_text_under_cases.cases) ]
