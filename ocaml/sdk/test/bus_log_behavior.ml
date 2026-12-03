open Eio.Std
open Xynolog
module Lines = Service_tables.Service_telemetry_log_lines

let bus = Lines.table.bus

let fill text placeholder value =
  Str.global_substitute (Str.regexp_string placeholder) (fun _ -> value) text

let head op channel =
  fill (fill bus.line "{op}" (Lines.ops_item_value op)) "{channel}" channel

let placeholder part = "{" ^ Bus_log.part_text part ^ "}"

let holds text part =
  match Str.search_forward (Str.regexp_string (placeholder part)) text 0 with
  | _ -> true
  | exception Not_found -> false

(* The table's row of each part, in the generated order of parts, which is the
   table's. *)
let rows =
  List.map
    (fun part ->
      ( part,
        List.find
          (fun (row : Lines.parts_item) -> holds row.text part)
          bus.parts ))
    Bus_log.parts

let payload = `Assoc [ ("resourceId", `String "res-1") ]
let channel = "mark:added"

(* What a line holds of a part: the row's text with the value's first
   [characters]. *)
let written part value =
  let row = List.assoc part rows in
  let kept =
    match row.characters with
    | Some characters ->
        String.sub value 0 (min characters (String.length value))
    | None -> value
  in
  fill row.text (placeholder part) kept

let every_part () =
  let value : Bus_log.part -> string = function
    | Bus_log.Scope -> "res-1"
    | Bus_log.Correlation_id -> "0123456789abcdef"
    | Bus_log.Trace_id -> "4bf92f3577b34da6a3ce929d0e0e4736"
  in
  Alcotest.(check (list string))
    "the generated parts are the table's, in its order"
    (List.map (fun (row : Lines.parts_item) -> row.text) bus.parts)
    (List.map (fun (_, (row : Lines.parts_item)) -> row.text) rows);
  Alcotest.(check string)
    "head, every part in the table's order with its characters, payload"
    (String.concat ""
       (head Lines.Recv channel
       :: List.map (fun (part, _) -> written part (value part)) rows)
    ^ " "
    ^ Yojson.Safe.to_string payload)
    (Bus_log.line Lines.Recv ~channel ~scope:(value Bus_log.Scope)
       ~correlation_id:(value Bus_log.Correlation_id)
       ~trace:(value Bus_log.Trace_id) payload)

let parts_left_out () =
  let trace = "4bf92f3577b34da6a3ce929d0e0e4736" in
  Alcotest.(check string)
    "a part with no value, or an empty one, is left out"
    (head Lines.Emit channel
    ^ written Bus_log.Trace_id trace
    ^ " "
    ^ Yojson.Safe.to_string payload)
    (Bus_log.line Lines.Emit ~channel ~scope:"" ~trace payload)

let numbers () =
  Alcotest.(check string)
    "a payload's floats are written as protocol#153 writes a number"
    (head Lines.Emit channel ^ " " ^ {|{"score":0,"low":1e-7,"whole":3}|})
    (Bus_log.line Lines.Emit ~channel
       (`Assoc
          [
            ("score", `Float (-0.)); ("low", `Float 1e-7); ("whole", `Float 3.);
          ]))

(* The lines written to stderr while [f] runs. *)
let captured f =
  let path = Filename.temp_file "bus-log" ".txt" in
  let file = Unix.openfile path [ Unix.O_WRONLY; Unix.O_TRUNC ] 0o600 in
  let saved = Unix.dup Unix.stderr in
  flush stderr;
  Unix.dup2 file Unix.stderr;
  Unix.close file;
  Fun.protect
    ~finally:(fun () ->
      flush stderr;
      Unix.dup2 saved Unix.stderr;
      Unix.close saved)
    f;
  let text = In_channel.with_open_text path In_channel.input_all in
  Sys.remove path;
  List.filter (fun line -> line <> "") (String.split_on_char '\n' text)

let settle () =
  for _ = 1 to 20 do
    Fiber.yield ()
  done

(* A frame the stream a handoff retired delivers while it is read for
   lingerMs is written as RECV, then as LINGER. *)
let linger () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono = Eio_mock.Clock.Mono.make () in
  let clock =
    Clock.with_jitter
      (Clock.make ~monotonic:mono ~wall:(Eio_mock.Clock.make ())
         ~jitter:(Random.State.make [| 1 |]))
      (fun () -> 0.)
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let streams = ref [] in
  let call ~sw:_ ~meth:_ ~path ~headers:_ ~body:_ =
    assert (path = "/bus/subscribe");
    let queue = Served_body.create () in
    streams := queue :: !streams;
    (200, [], Served_body.source queue)
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"linger-test"
      ~key:(fun () -> "linger-key")
      ~call ~global:[] ~on_event:ignore ()
  in
  settle ();
  let _release =
    Subscription.hold_scope
      (Client.subscription client)
      {
        resource = Result.get_ok (Identifiers.Resource_id.of_string "res-1");
        channels = [ Bus_registry.Channel Bus_registry.Channels.mark_added ];
      }
  in
  Eio_mock.Clock.Mono.set_time mono
    (Option.get
       (Mtime.add_span
          (Clock.monotonic_now clock)
          Mtime.Span.(Client_timing.reconnect_debounce_ms * ms)));
  settle ();
  let retired =
    match !streams with
    | [ _successor; retired ] -> retired
    | _ -> Alcotest.fail "the handoff opened no successor"
  in
  let reply = `Assoc [ ("response", `Assoc [ ("jobId", `String "job-1") ]) ] in
  let correlation_id = "linger-0123456789" in
  let lines =
    captured (fun () ->
        Eio.Stream.add retired
          ("event: bus-event\ndata: "
          ^ Yojson.Safe.to_string
              (`Assoc
                 [
                   ("channel", `String "job:created");
                   ("payload", reply);
                   ("correlationId", `String correlation_id);
                 ])
          ^ "\n\n");
        settle ())
  in
  Client.close client;
  Session.close session;
  settle ();
  Alcotest.(check (list string))
    "RECV, then the head with LINGER and the table's lingerNote"
    [
      Bus_log.line Lines.Recv ~channel:"job:created" ~correlation_id reply;
      head Lines.Linger "job:created" ^ " " ^ bus.linger_note;
    ]
    lines

(* A frame that carried no trace, received while a tracer records the root
   bus.recv span it begins, is written in that span's trace. *)
let received_traced () =
  Recorded_tracer.with_tracer Opentelemetry.Trace_sampler.always_on
  @@ fun recorded ->
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock =
    Clock.make
      ~monotonic:(Eio_mock.Clock.Mono.make ())
      ~wall:(Eio_mock.Clock.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let streams = ref [] in
  let call ~sw:_ ~meth:_ ~path ~headers:_ ~body:_ =
    assert (path = "/bus/subscribe");
    let queue = Served_body.create () in
    streams := queue :: !streams;
    (200, [], Served_body.source queue)
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"received-test"
      ~key:(fun () -> "received-key")
      ~call ~global:[] ~on_event:ignore ()
  in
  settle ();
  let stream =
    match !streams with
    | [ stream ] -> stream
    | _ -> Alcotest.fail "the client opened no single stream"
  in
  let reply = `Assoc [ ("response", `Assoc [ ("jobId", `String "job-1") ]) ] in
  let correlation_id = "received-0123456789" in
  let lines =
    captured (fun () ->
        Eio.Stream.add stream
          ("event: bus-event\ndata: "
          ^ Yojson.Safe.to_string
              (`Assoc
                 [
                   ("channel", `String "job:created");
                   ("payload", reply);
                   ("correlationId", `String correlation_id);
                 ])
          ^ "\n\n");
        settle ())
  in
  Client.close client;
  Session.close session;
  settle ();
  match
    List.filter
      (fun span ->
        Opentelemetry.Proto.Trace.(span.name) = "bus.recv:job:created")
      (recorded ())
  with
  | [ span ] ->
      Alcotest.(check (list string))
        "RECV, in the trace of the bus.recv span recorded for the frame"
        [
          Bus_log.line Lines.Recv ~channel:"job:created" ~correlation_id
            ~trace:
              (Opentelemetry.Trace_id.to_hex (Opentelemetry.Span.trace_id span))
            reply;
        ]
        lines
  | spans ->
      Alcotest.failf "%d bus.recv:job:created spans were recorded"
        (List.length spans)

(* A frame whose payload holds a number past every finite float, as 1e400,
   has no RECV line: its refusal is heard as the transport's failure, and it
   and the frame after it are delivered. *)
let refused_payload () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock =
    Clock.make
      ~monotonic:(Eio_mock.Clock.Mono.make ())
      ~wall:(Eio_mock.Clock.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let streams = ref [] in
  let call ~sw:_ ~meth:_ ~path ~headers:_ ~body:_ =
    assert (path = "/bus/subscribe");
    let queue = Served_body.create () in
    streams := queue :: !streams;
    (200, [], Served_body.source queue)
  in
  let delivered = ref [] in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"refused-test"
      ~key:(fun () -> "refused-key")
      ~call ~global:[]
      ~on_event:(function
        | Ok (Wire_stream.Frame { route; _ }) ->
            delivered := !delivered @ [ route.correlation_id ]
        | Error _ -> ())
      ()
  in
  let heard = ref [] in
  let _release =
    Client.errors client
      ~on_value:(function
        | Client.Transport_failure failure ->
            heard := !heard @ [ failure.Http_wire.message ]
        | Client.Own _ -> ())
      ~on_close:ignore
  in
  settle ();
  let stream =
    match !streams with
    | [ stream ] -> stream
    | _ -> Alcotest.fail "the client opened no single stream"
  in
  let channel = "browse:resource-requested" in
  let frame correlation_id extension =
    Printf.sprintf
      "event: bus-event\n\
       data: \
       {\"channel\":\"%s\",\"correlationId\":\"%s\",\"payload\":{\"resourceId\":\"res-1\",\"extension\":%s}}\n\n"
      channel correlation_id extension
  in
  let lines =
    captured (fun () ->
        Eio.Stream.add stream (frame "past-every-float" "1e400");
        Eio.Stream.add stream (frame "finite" "1");
        settle ())
  in
  Client.close client;
  Session.close session;
  settle ();
  Alcotest.(check (list (option string)))
    "both frames are delivered"
    [ Some "past-every-float"; Some "finite" ]
    !delivered;
  Alcotest.(check (list string))
    "the refusal is heard"
    [
      "the stream carried a payload on " ^ channel
      ^ " the bus log refuses: Record_reader.number_text: a JSON number is \
         finite";
    ]
    !heard;
  Alcotest.(check (list string))
    "only the finite frame has a RECV line"
    [
      Bus_log.line Lines.Recv ~channel ~correlation_id:"finite"
        (`Assoc [ ("resourceId", `String "res-1"); ("extension", `Int 1) ]);
    ]
    lines

(* An emit given no trace, an upload, then a read of a resource's content
   whole, as a stream, and as its graph, annotations and anchored text, from a
   gateway that answers each; gives the traceparent each request was sent with,
   in turn, and the bus log lines written. *)
let requests () =
  Eio_mock.Backend.run_full @@ fun env ->
  Switch.run @@ fun sw ->
  let clock =
    Clock.make
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~wall:(Eio.Stdenv.clock env)
      ~jitter:(Random.State.make [| 1 |])
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let sent_with = ref [] in
  let call ~sw:_ ~meth ~path:_ ~headers ~body =
    sent_with := !sent_with @ [ List.assoc_opt "traceparent" headers ];
    ignore (Served_body.text body);
    if meth = "POST" then
      (202, [], Eio.Flow.string_source {|{"resourceId":"uploaded"}|})
    else
      ( 200,
        [ ("content-type", "application/json") ],
        Eio.Flow.string_source "{}" )
  in
  let http =
    Http_wire.make ~timing:Client_timing.transport_defaults ~clock ~session
      ~key:(fun () -> "upload-key")
      ~on_error:ignore ~call ()
  in
  let request : Records.Put_binary_request.t =
    {
      name = "A name";
      file = Byte_source.byte_source_of "sixteen bytes!!!";
      format = "text/plain";
      storage_uri = "file://uploads/a-name.txt";
      language = None;
      entity_types = None;
      source_annotation_id = None;
      source_resource_id = None;
      generation_prompt = None;
      generator = None;
      job_id = None;
      is_draft = None;
      clone_token = Some "credential-not-for-bus-log";
      archive_original = None;
    }
  in
  let resource = Result.get_ok (Identifiers.Resource_id.of_string "res-1") in
  let lines =
    captured (fun () ->
        ignore
          (Http_wire.emit http ~client_id:"requests-test"
             Bus_registry.Channels.beckon_sparkle {|{"annotationId":"ann-1"}|});
        ignore (Http_wire.put http request ~on_progress:ignore);
        Http_wire.with_content http ~streaming:false resource
          (fun ~content_type:_ _ -> ());
        Http_wire.with_content http ~streaming:true resource
          (fun ~content_type:_ _ -> ());
        ignore (Http_wire.graph http resource);
        ignore (Http_wire.annotations http resource);
        ignore (Http_wire.anchored_text http resource))
  in
  Session.close session;
  (!sent_with, lines)

(* What each request's line says, on its channel: an emit's payload, an
   upload's name, where it is stored and the size its source states, and a
   read's resource and which read it is. *)
let said =
  let read asked =
    ( Lines.Get,
      "content",
      `Assoc
        (("resourceId", `String "res-1")
        :: Option.to_list (Option.map (fun asked -> (asked, `Bool true)) asked)
        ) )
  in
  [
    (Lines.Emit, "beckon:sparkle", `Assoc [ ("annotationId", `String "ann-1") ]);
    ( Lines.Put,
      "content",
      `Assoc
        [
          ("name", `String "A name");
          ("format", `String "text/plain");
          ("storageUri", `String "file://uploads/a-name.txt");
          ("sizeBytes", `Int 16);
        ] );
    read None;
    read (Some "stream");
    read (Some "graph");
    read (Some "annotations");
    read (Some "anchoredText");
  ]

(* Each request is written once, on its channel, in the trace it is sent with,
   and says what it emits, reads or uploads. *)
let written_in sent lines =
  Alcotest.(check (list string))
    "each request's line, in the trace it is sent with"
    (List.map2
       (fun (op, channel, payload) sent ->
         Bus_log.line op ~channel
           ?trace:(Option.bind sent Bus_log.trace_id)
           payload)
       said sent)
    lines

(* With no OpenTelemetry tracer installed, an emit given no trace and a content
   request are sent in no trace, and their lines show none. *)
let untraced () =
  let sent, lines = requests () in
  Alcotest.(check (list (option string)))
    "each request is sent once, with no traceparent"
    (List.map (fun _ -> None) said)
    sent;
  written_in sent lines

(* With a tracer installed that records them, an emit given no trace and each
   content request are sent in the trace of the span the tracer recorded for
   it, and its line is written in that trace. *)
let traced () =
  Recorded_tracer.with_tracer Opentelemetry.Trace_sampler.always_on
    (fun recorded ->
      let sent, lines = requests () in
      Alcotest.(check (list string))
        "each request is sent in its recorded span's context"
        (List.map Recorded_tracer.trace_of (recorded ()))
        (List.map (fun sent -> String.sub (Option.get sent) 0 52) sent);
      written_in sent lines)

let () =
  Unix.putenv Service_environment.xynolog_bus_log "1";
  Alcotest.run "OCaml bus log"
    [
      ( "line",
        [
          Alcotest.test_case "every part" `Quick every_part;
          Alcotest.test_case "parts left out" `Quick parts_left_out;
          Alcotest.test_case "numbers" `Quick numbers;
        ] );
      ("handoff", [ Alcotest.test_case "linger" `Quick linger ]);
      ( "received",
        [
          Alcotest.test_case "in its recorded root span" `Quick received_traced;
          Alcotest.test_case "a payload the line refuses" `Quick refused_payload;
        ] );
      ( "requests",
        [
          Alcotest.test_case "untraced" `Quick untraced;
          Alcotest.test_case "traced" `Quick traced;
        ] );
    ]
