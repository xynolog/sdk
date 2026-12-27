open Xynolog

let refused_wherever_the_rectangle_is () =
  let outside =
    {
      Records.Pdf_text_item.start = 0;
      end_ = 6;
      page = 1;
      x = 72.;
      y = 700.;
      width = 30.;
      height = 12.;
    }
  in
  let elsewhere =
    {
      Records.Pdf_coordinate.page = 2;
      x = 0.;
      y = 0.;
      width = 10.;
      height = 10.;
    }
  in
  Alcotest.check_raises "refused"
    (Annotations.Span_refused
       { code = Error_codes.Span_refusal.Item_out_of_range })
    (fun () ->
      Annotations.text_under { text = "Hello"; items = [ outside ] } elsewhere
      |> ignore)

let () =
  Alcotest.run "text under a rectangle"
    [
      ( "an anchored text with an item outside it",
        [
          Alcotest.test_case "is refused" `Quick
            refused_wherever_the_rectangle_is;
        ] );
    ]
