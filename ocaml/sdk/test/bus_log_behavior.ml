open Eio.Std
open Xynolog
module Lines = Service_tables.Service_telemetry_log_lines

let bus = Lines.table.bus

let fill text placeholder value =
  Str.global_substitute (Str.regexp_string placeholder) (fun _ -> value) text

let head op channel =
  fill (fill bus.line "{op}" (Bus_log.op_text op)) "{channel}" channel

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
       (head Bus_log.Recv channel
       :: List.map (fun (part, _) -> written part (value part)) rows)
    ^ " "
    ^ Yojson.Safe.to_string payload)
    (Bus_log.line Bus_log.Recv ~channel ~scope:(value Bus_log.Scope)
       ~correlation_id:(value Bus_log.Correlation_id)
       ~trace:(value Bus_log.Trace_id) payload)

let parts_left_out () =
  let trace = "4bf92f3577b34da6a3ce929d0e0e4736" in
  Alcotest.(check string)
    "a part with no value, or an empty one, is left out"
    (head Bus_log.Emit channel
    ^ written Bus_log.Trace_id trace
    ^ " "
    ^ Yojson.Safe.to_string payload)
    (Bus_log.line Bus_log.Emit ~channel ~scope:"" ~trace payload)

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
      Bus_log.line Bus_log.Recv ~channel:"job:created" ~correlation_id reply;
      head Bus_log.Linger "job:created" ^ " " ^ bus.linger_note;
    ]
    lines

let () =
  Unix.putenv Service_environment.xynolog_bus_log "1";
  Alcotest.run "OCaml bus log"
    [
      ( "line",
        [
          Alcotest.test_case "every part" `Quick every_part;
          Alcotest.test_case "parts left out" `Quick parts_left_out;
        ] );
      ("handoff", [ Alcotest.test_case "linger" `Quick linger ]);
    ]
