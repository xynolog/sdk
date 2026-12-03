(* Each case of Protocol's number cases, its text read as a number member of
   an AnchorRect and written back: by the model the JSON decodes to, and by
   the record read from that model; and its text read as a float and written
   by Json.write, the SDK's writer of JSON text. A NaN or an infinity, which
   no JSON number is (RFC 8785, 3.2.2.3), is refused wherever the SDK writes
   one, and by a cache that keeps what it holds, in the call that puts it
   in. *)
module T = Protocol_cases.Json_number_cases
module Models = Xynolog.Models
module Anchor_rect = Xynolog.Records.Anchor_rect
module Lines = Xynolog.Service_tables.Service_telemetry_log_lines
module Progress_command = Xynolog.Records.Job_report_progress_command
module Cache = Xynolog.State_units.Cache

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
           (Anchor_rect.to_json (Anchor_rect.of_model model)));
      Alcotest.(check string)
        "the JSON text" row.written
        (Xynolog.Json.write (`Float (float_of_string row.read)))

let non_finite =
  [
    ("NaN", Float.nan);
    ("Infinity", Float.infinity);
    ("-Infinity", Float.neg_infinity);
  ]

let refused write () =
  List.iter
    (fun (name, value) ->
      match write value with
      | _ -> Alcotest.failf "%s was not refused" name
      | exception Invalid_argument _ -> ())
    non_finite

(* A named number member of a generated type, as Worker.progress emits it. *)
let progress percentage =
  Yojson.Raw.to_string
    (Progress_command.to_json
       Progress_command.
         {
           field_user_id = None;
           resource_id = "res-1";
           job_id = "job-1";
           job_type = Xynolog.Enums.Job_type.Mark;
           attempt = None;
           annotation_id = None;
           percentage;
           progress = None;
         })

(* A float in an open payload, as Worker.commit writes its annotations. *)
let open_payload score =
  Xynolog.Json.write (`Assoc [ ("scores", `List [ `Float score ]) ])

let bus_log_line score =
  Xynolog.Bus_log.line Lines.Emit ~channel:"mark:added"
    (`Assoc [ ("score", `Float score) ])

let score value = `Assoc [ ("score", value) ]

(* A cache that keeps what it holds refuses the value in the call that puts it
   in: each key holds what it held, and only that is saved. *)
let cache_put () =
  Eio_mock.Backend.run @@ fun () ->
  Eio.Switch.run @@ fun sw ->
  let clock =
    Xynolog.Clock.make
      ~monotonic:(Eio_mock.Clock.Mono.make ())
      ~wall:(Eio_mock.Clock.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let saved = ref [] in
  let cache =
    Cache.make ~timing:Xynolog.Client_timing.client_defaults ~sw ~clock
      ~load:(fun _ -> Alcotest.fail "nothing is fetched")
      ~save:(fun changes -> saved := !saved @ changes)
      ()
  in
  Cache.set cache "held" (score (`Int 1));
  refused (fun value -> Cache.set cache "new" (score (`Float value))) ();
  refused (fun value -> Cache.set cache "held" (score (`Float value))) ();
  refused
    (fun value -> Cache.patch cache "held" (fun _ -> score (`Float value)))
    ();
  Alcotest.(check bool) "the refused key" false (Cache.known cache "new");
  Alcotest.(check (option string))
    "the held key" (Some {|{"score":1}|})
    (Option.map Xynolog.Json.write (Cache.get cache "held"));
  Cache.dispose cache;
  Alcotest.(check (list (pair string (option string))))
    "what was saved"
    [ ("held", Some {|{"score":1}|}) ]
    (List.map
       (fun (key, value) -> (key, Option.map Xynolog.Json.write value))
       !saved)

let () =
  if T.table.cases = [] then failwith "number-cases.json states no case";
  Alcotest.run "number cases"
    [
      ( "numbers",
        List.map
          (fun row -> Alcotest.test_case row.T.why `Quick (case row))
          T.table.cases );
      ( "non-finite",
        [
          Alcotest.test_case "a named member" `Quick (refused progress);
          Alcotest.test_case "an open payload" `Quick (refused open_payload);
          Alcotest.test_case "a bus log line" `Quick (refused bus_log_line);
          Alcotest.test_case "a cache's put" `Quick cache_put;
        ] );
    ]
