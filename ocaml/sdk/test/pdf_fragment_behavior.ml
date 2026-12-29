(* A rectangle on a page of a PDF as a FragmentSelector and back, held to every
   case of Protocol's annotations/pdf-fragment-cases.json: the table every SDK's
   pair runs. No JSON text is a NaN or an infinity, so what the writer does with
   one is held here, with a negative zero and the round trip. *)

open Xynolog
module Cases = Protocol_data.Annotations_pdf_fragment_cases

let table = Protocol_data.annotations_pdf_fragment_cases Protocol_root.root
let json = Alcotest.testable Yojson.Safe.pp Yojson.Safe.equal

let found =
  let pp formatter rectangle =
    Yojson.Safe.pp formatter (Records.Pdf_coordinate.to_json rectangle)
  in
  Alcotest.option (Alcotest.testable pp ( = ))

let rectangle_of (stated : Cases.pdf_coordinate) =
  let { Cases.page; x; y; width; height } = stated in
  { Records.Pdf_coordinate.page; x; y; width; height }

let selector_of stated =
  match Annotations.fragment_selector stated with
  | Some selector -> selector
  | None -> Alcotest.fail "the case's selector is no FragmentSelector"

let refuses rectangle =
  match Annotations.pdf_fragment rectangle with
  | selector -> Alcotest.failf "it is written as %s" selector.value
  | exception Invalid_argument _ -> ()

let read ({ why; selector; rectangle } : Cases.read_item) =
  Alcotest.test_case why `Quick (fun () ->
      Alcotest.check found "the rectangle it finds"
        (Option.map rectangle_of rectangle)
        (Annotations.pdf_rectangle (selector_of selector)))

let written : Cases.written_item -> unit Alcotest.test_case = function
  | Written { why; rectangle; selector } ->
      Alcotest.test_case why `Quick (fun () ->
          let written = Annotations.pdf_fragment (rectangle_of rectangle) in
          Alcotest.check json "the selector it is written as" selector
            (Selector.to_json (FragmentSelector written)))
  | Refused { why; rectangle; _ } ->
      Alcotest.test_case why `Quick (fun () ->
          match
            ( Records.Pdf_coordinate.of_json rectangle,
              Yojson.Safe.Util.member "page" rectangle )
          with
          | Ok rectangle, _ -> refuses rectangle
          (* No record has a page that is not whole. *)
          | Error _, `Float _ -> ()
          | Error _, _ -> Alcotest.fail "its record is refused, not its writing")

let functions () =
  Alcotest.(check (list string))
    "the table's functions are these two"
    [ "pdfRectangle"; "pdfFragment" ]
    table.functions

let line =
  {
    Records.Pdf_coordinate.page = 1;
    x = 72.;
    y = 700.;
    width = 240.;
    height = 12.;
  }

let not_finite () =
  List.iter
    (fun none ->
      List.iter refuses
        [
          { line with x = none };
          { line with y = none };
          { line with width = none };
          { line with height = none };
        ])
    [ nan; infinity; neg_infinity ]

let negative_zero () =
  Alcotest.(check string)
    "the value it is written as" "page=1&viewrect=0,700,240,12"
    (Annotations.pdf_fragment { line with x = -0. }).value

(* Every power of two there is, where the fewest digits that read back as a
   float are the hardest to find. *)
let round_trip () =
  for exponent = -1074 to 1023 do
    let power = ldexp 1. exponent in
    let rectangle =
      {
        line with
        x = power;
        y = -.power;
        width = power /. 3.;
        height = power *. 1.1;
      }
    in
    Alcotest.check found "the rectangle a selector was written of"
      (Some rectangle)
      (Annotations.pdf_rectangle (Annotations.pdf_fragment rectangle))
  done

let () =
  Alcotest.run "a rectangle on a page of a PDF"
    [
      ("each selector", List.map read table.read);
      ("each rectangle", List.map written table.written);
      ( "beside the table",
        [
          Alcotest.test_case "the table names the pair" `Quick functions;
          Alcotest.test_case "a number that is not finite is refused" `Quick
            not_finite;
          Alcotest.test_case "a negative zero is written as 0" `Quick
            negative_zero;
          Alcotest.test_case "a selector finds what it was written of" `Quick
            round_trip;
        ] );
    ]
