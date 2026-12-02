(* Each case of Protocol's number cases, its text read as a number member of
   an AnchorRect and written back: by the model the JSON decodes to, and by
   the record read from that model. *)
module T = Protocol_cases.Json_number_cases
module Models = Xynolog.Models
module Anchor_rect = Xynolog.Records.Anchor_rect

let rect x =
  Printf.sprintf
    {|{"x":%s,"y":0,"width":0,"height":0,"top":0,"right":0,"bottom":0,"left":0}|}
    x

let case (row : T.cases_item) () =
  match Models.decode Models.anchor_rect (rect row.read) with
  | Error _ -> Alcotest.failf "%s was refused" row.read
  | Ok model ->
      Alcotest.(check string)
        "the model" (rect row.written) (Models.encode model);
      Alcotest.(check string)
        "the record" (rect row.written)
        (Yojson.Raw.to_string
           (Anchor_rect.to_json (Anchor_rect.of_model model)))

let () =
  if T.table.cases = [] then failwith "number-cases.json states no case";
  Alcotest.run "number cases"
    [
      ( "numbers",
        List.map
          (fun row -> Alcotest.test_case row.T.why `Quick (case row))
          T.table.cases );
    ]
