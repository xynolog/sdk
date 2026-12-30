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
  let call ~sw:_ ~meth:_ ~path ~query:_ ~headers:_ ~body:_ =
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
      ~gateway:Unread_gateway.address ~call ~global:[] ~on_event:ignore ()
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
  let reply =
    `Assoc [ ("response", `Assoc [ ("annotationId", `String "ann-1") ]) ]
  in
  let correlation_id = "linger-0123456789" in
  let lines =
    captured (fun () ->
        Eio.Stream.add retired
          ("event: bus-event\ndata: "
          ^ Yojson.Safe.to_string
              (`Assoc
                 [
                   ("channel", `String "mark:create-ok");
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
      Bus_log.line Lines.Recv ~channel:"mark:create-ok" ~correlation_id reply;
      head Lines.Linger "mark:create-ok" ^ " " ^ bus.linger_note;
    ]
    lines

(* The bus log lines a client writes as its stream carries it [frame]. *)
let received frame =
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
  let call ~sw:_ ~meth:_ ~path ~query:_ ~headers:_ ~body:_ =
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
      ~gateway:Unread_gateway.address ~call ~global:[] ~on_event:ignore ()
  in
  settle ();
  let stream =
    match !streams with
    | [ stream ] -> stream
    | _ -> Alcotest.fail "the client opened no single stream"
  in
  let lines =
    captured (fun () ->
        Eio.Stream.add stream
          ("event: bus-event\ndata: "
          ^ Yojson.Safe.to_string (`Assoc frame)
          ^ "\n\n");
        settle ())
  in
  Client.close client;
  Session.close session;
  settle ();
  lines

(* A frame that carried no trace, received while a tracer records the root
   bus.recv span it begins, is written in that span's trace. *)
let received_traced () =
  Recorded_tracer.with_tracer Opentelemetry.Trace_sampler.always_on
  @@ fun recorded ->
  let reply =
    `Assoc [ ("response", `Assoc [ ("annotationId", `String "ann-1") ]) ]
  in
  let correlation_id = "received-0123456789" in
  let lines =
    received
      [
        ("channel", `String "mark:create-ok");
        ("payload", reply);
        ("correlationId", `String correlation_id);
      ]
  in
  match
    List.filter
      (fun span ->
        Opentelemetry.Proto.Trace.(span.name) = "bus.recv:mark:create-ok")
      (recorded ())
  with
  | [ span ] ->
      Alcotest.(check (list string))
        "RECV, in the trace of the bus.recv span recorded for the frame"
        [
          Bus_log.line Lines.Recv ~channel:"mark:create-ok" ~correlation_id
            ~trace:
              (Opentelemetry.Trace_id.to_hex (Opentelemetry.Span.trace_id span))
            reply;
        ]
        lines
  | spans ->
      Alcotest.failf "%d bus.recv:mark:create-ok spans were recorded"
        (List.length spans)

(* A frame's line shows the payload the frame carried, with the stamps its
   channel does not declare, which a reader is not given, and without its trace,
   which the line's own part shows. *)
let received_stamped () =
  let trace = "4bf92f3577b34da6a3ce929d0e0e4736" in
  let carried =
    [
      ("annotationId", `String "ann-1");
      ("resourceId", `String "res-1");
      ("_userId", `String "did:web:example.org:users:alice");
      ("_roles", `List [ `String "xynolog-user" ]);
    ]
  in
  let sent_under =
    `Assoc [ ("traceparent", `String ("00-" ^ trace ^ "-00f067aa0ba902b7-01")) ]
  in
  Alcotest.(check (list string))
    "RECV, with the gateway's stamps"
    [ Bus_log.line Lines.Recv ~channel:"beckon:focus" ~trace (`Assoc carried) ]
    (received
       [
         ("channel", `String "beckon:focus");
         ( "payload",
           `Assoc (carried @ [ (Bus_registry.trace_field, sent_under) ]) );
       ])

let conversation = Result.get_ok (Identifiers.Conversation_id.of_string "c-1")
let run = Result.get_ok (Identifiers.Run_id.of_string "run-1")

(* An emit given no trace, uploads, then a read of a resource's content whole,
   as a stream, and as its anchored text, its graph and its annotations. *)
let spanned http =
  let request : Records.Put_binary_request.t =
    {
      name = "A name";
      file = Byte_source.byte_source_of "sixteen bytes!!!";
      format = "text/plain";
      storage_uri = "file://uploads/a-name.txt";
      language = None;
      representations = None;
      entity_types = None;
      source_annotation_id = None;
      source_resource_id = None;
      generation_prompt = None;
      originated_from = None;
      instrument = None;
      job_id = None;
      attempt = None;
      is_draft = None;
      clone_token = Some "credential-not-for-bus-log";
      archive_original = None;
    }
  in
  let resource = Result.get_ok (Identifiers.Resource_id.of_string "res-1") in
  ignore
    (Http_wire.emit http ~client_id:"requests-test"
       Bus_registry.Channels.beckon_sparkle {|{"annotationId":"ann-1"}|});
  let outline file : Records.Put_representation_request.t =
    {
      file;
      format = "text/plain";
      rel = Source;
      storage_uri = "file://uploads/a-name.md";
      language = None;
      instrument = None;
    }
  in
  let its_text file : Records.Put_anchored_text_request.t =
    {
      file;
      content_checksum = "9f86d081";
      replaces = None;
      job_id = None;
      attempt = None;
      language = Some "es";
      instrument = None;
    }
  in
  let message file : Records.Put_message_request.t =
    {
      name = "In the hills";
      file;
      format = "text/markdown";
      prior_turn_id = None;
      run_id = Some run;
      instrument = None;
    }
  in
  let turn = Result.get_ok (Identifiers.Turn_id.of_string "t-2") in
  let sized = Byte_source.byte_source_of "its outline" in
  let unsized =
    Records.Byte_source.Produced
      {
        open_ = (fun () -> Eio.Flow.string_source "its outline");
        length = None;
      }
  in
  List.iter
    (fun source ->
      ignore
        (Http_wire.put http
           { request with representations = Some [ outline source ] }
           ~on_progress:ignore);
      ignore
        (Http_wire.put_representation http resource (outline source)
           ~on_progress:ignore);
      ignore
        (Http_wire.put_anchored_text http resource (its_text source)
           ~on_progress:ignore);
      ignore
        (Http_wire.put_message http conversation turn (message source)
           ~on_progress:ignore);
      ignore
        (Http_wire.put_given_text http
           { made_as = Tool_definitions; file = source }
           ~on_progress:ignore))
    [ sized; unsized ];
  List.iter
    (fun checksum ->
      Http_wire.with_content http ~streaming:false ?checksum resource
        (fun ~content_type:_ _ -> ());
      Http_wire.with_content http ~streaming:true ?checksum resource
        (fun ~content_type:_ _ -> ()))
    [ None; Some "9f86d081" ];
  (match Http_wire.anchored_text http resource with
  | _ | (exception Http_wire.Failed _) -> ());
  ignore (Http_wire.graph http resource);
  ignore (Http_wire.annotations http resource)

(* The requests [made] makes of a gateway that answers each, where [around]
   runs them: the traceparent each was sent with, in turn, and the bus log
   lines written. *)
let requests ?(around = fun made -> made ()) made =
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
  let call ~sw:_ ~meth ~path:_ ~query:_ ~headers ~body =
    sent_with := !sent_with @ [ List.assoc_opt "traceparent" headers ];
    ignore (Served_body.text body);
    if meth = "GET" then
      ( 200,
        [ ("content-type", "application/json") ],
        Eio.Flow.string_source "{}" )
    else
      ( 202,
        [],
        Eio.Flow.string_source
          {|{"resourceId":"uploaded","representation":{"mediaType":"text/plain","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08"}}|}
      )
  in
  let http =
    Http_wire.make ~timing:Client_timing.transport_defaults ~clock ~session
      ~key:(fun () -> "upload-key")
      ~on_error:ignore ~gateway:Unread_gateway.address ~call ()
  in
  let lines = captured (fun () -> around (fun () -> made http)) in
  Session.close session;
  (!sent_with, lines)

(* What each line of [spanned] says, on its channel: an emit's payload; an
   upload's name, or, for a file added to a resource, the resource and the
   file's rel, and, for its anchored text, what that was read from in place of
   where it is stored, or, for a message, its conversation and turn, or, for a text a
   model is given, which one it is, then its format, where it is stored and the
   size of its files together, when the source of each states its own; and a
   read's resource, which read it is, and the checksum it names. *)
let said =
  let read asked =
    (Lines.Get, "content", `Assoc (("resourceId", `String "res-1") :: asked))
  in
  let kind asked = read [ (asked, `Bool true) ] in
  let checksum = ("checksum", `String "9f86d081") in
  let put size =
    ( Lines.Put,
      "content",
      `Assoc
        ([
           ("name", `String "A name");
           ("format", `String "text/plain");
           ("storageUri", `String "file://uploads/a-name.txt");
         ]
        @ size) )
  in
  let added size =
    ( Lines.Put,
      "content",
      `Assoc
        ([
           ("resourceId", `String "res-1");
           ("format", `String "text/plain");
           ("rel", `String "source");
           ("storageUri", `String "file://uploads/a-name.md");
         ]
        @ size) )
  in
  let its_text size =
    ( Lines.Put,
      "content",
      `Assoc
        ([
           ("resourceId", `String "res-1");
           ("format", `String "application/vnd.xynolog.anchored-text+json");
           ("rel", `String "anchored-text");
           ("contentChecksum", `String "9f86d081");
         ]
        @ size) )
  in
  let message size =
    ( Lines.Put,
      "content",
      `Assoc
        ([
           ("conversationId", `String "c-1");
           ("turnId", `String "t-2");
           ("name", `String "In the hills");
           ("format", `String "text/markdown");
         ]
        @ size) )
  in
  let given size =
    ( Lines.Put,
      "content",
      `Assoc
        ([
           ("madeAs", `String "tool-definitions");
           ("format", `String "application/json");
         ]
        @ size) )
  in
  let outline = [ ("sizeBytes", `Int 11) ] in
  [
    (Lines.Emit, "beckon:sparkle", `Assoc [ ("annotationId", `String "ann-1") ]);
    put [ ("sizeBytes", `Int 27) ];
    added outline;
    its_text outline;
    message outline;
    given outline;
    put [];
    added [];
    its_text [];
    message [];
    given [];
    read [];
    kind "stream";
    read [ checksum ];
    read [ ("stream", `Bool true); checksum ];
    read [ ("accept", `String "application/vnd.xynolog.anchored-text+json") ];
    kind "graph";
    kind "annotations";
  ]

(* Each request is written once, on its channel, in the trace it is sent with,
   and says what it emits, reads or uploads. *)
let written_in said sent lines =
  Alcotest.(check (list string))
    "each request's line, in the trace it is sent with"
    (List.map2
       (fun (op, channel, payload) sent ->
         Bus_log.line op ~channel
           ?trace:(Option.bind sent Bus_log.trace_id)
           payload)
       said sent)
    lines

(* An emit on a channel nobody may emit fails with what is wrong, sends nothing
   and writes no line. *)
let refused () =
  let said = ref [] in
  let sent, lines =
    requests (fun http ->
        match
          Http_wire.emit http ~client_id:"requests-test"
            Bus_registry.Channels.panel_toggle {|{"panel":"history"}|}
        with
        | exception Http_wire.Failed { code; message; _ } ->
            said := [ (Error_codes.Transport.code code, message) ]
        | _ -> ())
  in
  Alcotest.(check (list (pair string string)))
    "the emit's failure"
    [ ("bad-request", "Nobody may emit panel:toggle") ]
    !said;
  Alcotest.(check int) "requests" 0 (List.length sent);
  Alcotest.(check (list string)) "lines" [] lines

(* With no OpenTelemetry tracer installed, an emit given no trace and a content
   request are sent in no trace, and their lines show none. *)
let untraced () =
  let sent, lines = requests spanned in
  Alcotest.(check (list (option string)))
    "each request is sent once, with no traceparent"
    (List.map (fun _ -> None) said)
    sent;
  written_in said sent lines

(* With a tracer installed that records them, an emit given no trace and each
   content request are sent in the trace of the span the tracer recorded for
   it, and its line is written in that trace. *)
let traced () =
  Recorded_tracer.with_tracer Opentelemetry.Trace_sampler.always_on
    (fun recorded ->
      let sent, lines = requests spanned in
      Alcotest.(check (list string))
        "each request is sent in its recorded span's context"
        (List.map Recorded_tracer.trace_of (recorded ()))
        (List.map (fun sent -> String.sub (Option.get sent) 0 52) sent);
      written_in said sent lines)

(* With a tracer installed whose sampler drops every span, an emit given no
   trace and each content request, made in a span the sampler dropped or in
   that span's child, are sent in the span's trace, unsampled (EVENT-BUS §
   Trace context on a relayed frame), and its line is written in that trace. *)
let dropped () =
  let module Otel = Opentelemetry in
  let caller = "0af7651916cd43dd8448eb211c80319c" in
  let in_caller made =
    Otel.Trace_provider.with_
      ~parent_ctx:
        (Otel.Span_ctx.of_w3c_trace_context_exn
           (Bytes.of_string ("00-" ^ caller ^ "-b7ad6b7169203331-01")))
      "caller"
      (fun _ -> made ())
  in
  let in_callee made =
    in_caller (fun () -> Otel.Trace_provider.with_ "callee" (fun _ -> made ()))
  in
  Recorded_tracer.with_tracer Otel.Trace_sampler.always_off (fun _ ->
      List.iter
        (fun (where, around) ->
          let sent, lines = requests ~around spanned in
          Alcotest.(check (list (option (pair string string))))
            ("each request made in the " ^ where
           ^ " is sent in its trace, unsampled")
            (List.map (fun _ -> Some (caller, "00")) said)
            (List.map
               (Option.map (fun sent ->
                    match String.split_on_char '-' sent with
                    | [ _; trace; _; flags ] -> (trace, flags)
                    | _ -> (sent, "")))
               sent);
          written_in said sent lines)
        [ ("dropped span", in_caller); ("dropped span's child", in_callee) ])

(* The reads of a conversation and of a run over one, which have no span of
   their own. *)
let conversation_reads http =
  ignore (Http_wire.conversation http conversation);
  ignore (Http_wire.conversation_run http conversation run)

let conversation_said =
  [
    (Lines.Get, "content", `Assoc [ ("conversationId", `String "c-1") ]);
    ( Lines.Get,
      "content",
      `Assoc [ ("conversationId", `String "c-1"); ("runId", `String "run-1") ]
    );
  ]

let conversation_untraced () =
  let sent, lines = requests conversation_reads in
  Alcotest.(check (list (option string)))
    "each read is sent once, with no traceparent" [ None; None ] sent;
  written_in conversation_said sent lines

(* Each read made in a caller's span is sent, and its line written, in that
   span, the one span there is. *)
let conversation_traced () =
  Recorded_tracer.with_tracer Opentelemetry.Trace_sampler.always_on
    (fun recorded ->
      let around made =
        Opentelemetry.Trace_provider.with_ "caller" (fun _ -> made ())
      in
      let sent, lines = requests ~around conversation_reads in
      let caller =
        match recorded () with
        | [ caller ] -> Recorded_tracer.trace_of caller
        | spans ->
            Alcotest.failf "%d spans were recorded, not the caller's alone"
              (List.length spans)
      in
      Alcotest.(check (list string))
        "each read is sent in the caller's span" [ caller; caller ]
        (List.map (fun sent -> String.sub (Option.get sent) 0 52) sent);
      written_in conversation_said sent lines)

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
          Alcotest.test_case "with the gateway's stamps" `Quick received_stamped;
        ] );
      ( "requests",
        [
          Alcotest.test_case "refused" `Quick refused;
          Alcotest.test_case "untraced" `Quick untraced;
          Alcotest.test_case "traced" `Quick traced;
          Alcotest.test_case "dropped" `Quick dropped;
        ] );
      ( "reads of a conversation",
        [
          Alcotest.test_case "untraced" `Quick conversation_untraced;
          Alcotest.test_case "in the caller's span" `Quick conversation_traced;
        ] );
    ]
