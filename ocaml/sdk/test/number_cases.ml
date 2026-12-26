(* Each case of Protocol's number cases, its text read as a number member of
   an AnchorRect and written back: by the model the JSON decodes to, and by
   the record read from that model; and its text read as a float and written
   by Json.write, the SDK's writer of JSON text. Each is read again in a
   yield:create payload, as a setting of its instrument and as a member the
   payload, an open one, carries without naming it, and written back in the
   emit request that sends it; and in a Yojson value, as the SDK reads a
   payload it carries, and written back by Json.write. A NaN or an infinity,
   which no JSON number is (RFC 8785, 3.2.2.3), is refused wherever the SDK
   writes one, and by a cache that keeps what it holds, in the call that puts
   it in. So is a number past every finite float, as 1e400, whose nearest
   float is infinite (protocol#155); a frame on the stream that holds one is
   refused, as bus/frame-cases.json states. *)
module T = Xynolog.Protocol_data.Json_number_cases

let json_number_cases =
  Xynolog.Protocol_data.json_number_cases Protocol_root.root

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

(* A yield:create payload that carries [number] twice: as a setting of its
   instrument, and as a member its type does not name. *)
let carrying number =
  Printf.sprintf
    {|{"name":"Notes","storageUri":"file://notes.md","contentChecksum":"sha256-0","byteSize":1,"format":"text/markdown","instrument":[{"name":"gemma3:27b","settings":{"temperature":%s}}],"carried":%s}|}
    number number

let carried (row : T.cases_item) () =
  (match
     Xynolog.Wire_stream.encode_emit Xynolog.Bus_registry.Channels.yield_create
       (carrying row.read)
   with
  | Error _ -> Alcotest.failf "%s was refused" row.read
  | Ok body ->
      Alcotest.(check string)
        "the emit request"
        (Printf.sprintf {|{"channel":"yield:create","payload":%s}|}
           (carrying row.written))
        body);
  let held = Printf.sprintf {|{"carried":%s}|} in
  match Xynolog.Json.read (held row.read) with
  | Error _ -> Alcotest.failf "%s was refused" row.read
  | Ok value ->
      Alcotest.(check string)
        "the open payload" (held row.written) (Xynolog.Json.write value)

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

(* A setting of an instrument, as an upload states it. *)
let setting value =
  Xynolog.Records.Instrument.to_model
    {
      name = "gemma3:27b";
      provider = None;
      version = None;
      settings = Some [ ("temperature", Number value) ];
    }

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

(* A signal returns nothing, so a click whose anchor holds a NaN or an
   infinity is refused in the caller's own call and publishes nothing: the
   first click heard is the finite one after it. *)
let signal () =
  Eio_mock.Backend.run @@ fun () ->
  Eio.Switch.run @@ fun sw ->
  let clock =
    Xynolog.Clock.make
      ~monotonic:(Eio_mock.Clock.Mono.make ())
      ~wall:(Eio_mock.Clock.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let transport =
    Xynolog.Testing.transport ~sw ~clock ~schedule:[]
      ~respond:(fun ~channel:_ _ -> None)
  in
  let session =
    Xynolog.Session.start ~timing:Xynolog.Client_timing.transport_defaults ~sw
      ~clock ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Xynolog.Session.Refused)
      ()
  in
  let client =
    Xynolog.Client.connect ~client_timing:Xynolog.Client_timing.client_defaults
      ~transport_timing:Xynolog.Client_timing.transport_defaults ~sw ~clock
      ~session ~client_id:"number-cases"
      ~key:(fun () -> "key")
      ~gateway:Unread_gateway.address
      ~call:(Xynolog.Testing.call transport)
      ~global:[] ~on_event:ignore ()
  in
  let heard = ref [] in
  let (_ : Xynolog.Client.unsubscribe) =
    Xynolog.Client.on_channel client Xynolog.Bus_registry.Channels.browse_click
      (fun click ->
        let anchor =
          Yojson.Safe.Util.member "anchorRect"
            (Yojson.Safe.from_string (Xynolog.Bus_registry.encode click))
        in
        heard :=
          !heard
          @ [ Yojson.Safe.to_string (Yojson.Safe.Util.member "x" anchor) ])
  in
  let annotation =
    Result.get_ok (Xynolog.Identifiers.Annotation_id.of_string "ann-1")
  in
  let click x =
    Xynolog.Client.Browse.click client
      ~anchor_rect:
        Anchor_rect.
          {
            x;
            y = 0.;
            width = 0.;
            height = 0.;
            top = 0.;
            right = 0.;
            bottom = 0.;
            left = 0.;
          }
      annotation
  in
  refused click ();
  click 2.5;
  Alcotest.(check (list string)) "the clicks heard" [ "2.5" ] !heard;
  Xynolog.Client.close client;
  Xynolog.Client.await_closed client;
  Xynolog.Session.close session

(* 1e400, in the text of an emit's payload, is no JSON, and refused in the
   call; written by Json.write as an integer's digits, it is refused too. *)
let past_every_float () =
  (match
     Xynolog.Wire_stream.encode_emit Xynolog.Bus_registry.Channels.yield_create
       (carrying "1e400")
   with
  | Error
      (Xynolog.Wire_stream.Invalid_payload (Xynolog.Bus_registry.Invalid_json _))
    ->
      ()
  | _ -> Alcotest.fail "an emit carrying 1e400 was not refused as no JSON");
  match Xynolog.Json.write (`Intlit ("1" ^ String.make 400 '0')) with
  | _ -> Alcotest.fail "Json.write of 10^400 was not refused"
  | exception Invalid_argument _ -> ()

(* A bare NaN, Infinity or -Infinity, and a number whose text rounds past the
   greatest finite double, are no JSON, wherever a received, stored or claims
   text holds one: Json.read, the one reader of such text, refuses it. The
   greatest finite double is a number, and one that rounds below the least
   positive double is 0. *)
let no_number () =
  List.iter
    (fun word ->
      List.iter
        (fun text ->
          Alcotest.(check bool)
            ("refuse " ^ text) true
            (Result.is_error (Xynolog.Json.read text)))
        [ word; "{\"exp\":" ^ word ^ "}"; "[1," ^ word ^ "]" ])
    [
      "NaN";
      "Infinity";
      "-Infinity";
      "1e400";
      "-1e400";
      "1" ^ String.make 399 '0';
      "1e9223372036854775808";
    ];
  Alcotest.(check (result string string))
    "the greatest finite double" (Ok "[1.7976931348623157e+308,0]")
    (Result.map Xynolog.Json.write
       (Xynolog.Json.read "[1.7976931348623157e308,1e-9223372036854775809]"))

let () =
  if json_number_cases.cases = [] then
    failwith "number-cases.json states no case";
  Alcotest.run "number cases"
    [
      ( "numbers",
        List.map
          (fun row -> Alcotest.test_case row.T.why `Quick (case row))
          json_number_cases.cases );
      ( "carried numbers",
        List.map
          (fun row -> Alcotest.test_case row.T.why `Quick (carried row))
          json_number_cases.cases );
      ( "non-finite",
        [
          Alcotest.test_case "a named member" `Quick (refused progress);
          Alcotest.test_case "a setting of an instrument" `Quick
            (refused setting);
          Alcotest.test_case "an open payload" `Quick (refused open_payload);
          Alcotest.test_case "a bus log line" `Quick (refused bus_log_line);
          Alcotest.test_case "a cache's put" `Quick cache_put;
          Alcotest.test_case "a signal" `Quick signal;
        ] );
      ( "past every finite float",
        [ Alcotest.test_case "written" `Quick past_every_float ] );
      ( "no JSON",
        [
          Alcotest.test_case "a bare word or a number no double holds, read"
            `Quick no_number;
        ] );
    ]
