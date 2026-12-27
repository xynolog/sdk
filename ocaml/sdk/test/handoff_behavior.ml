(* What a client's listeners are told while its stream is handed over to another:
   both streams are open, then the old one is closed, and a listener may still
   be waiting when it is. *)

open Eio.Std
open Xynolog
module B = Bus_registry

let settle () =
  for _ = 1 to 40 do
    Fiber.yield ()
  done

let said = function
  | Ok (Wire_stream.Frame { route; payload; _ }) ->
      Option.get route.correlation_id
      ^ if Result.is_ok payload then "" else ", refused"
  | Error (Wire_stream.Invalid_frame { route = Some route; _ })
  | Error (Wire_stream.Unknown_channel { route; _ }) ->
      Option.get route.correlation_id ^ ", refused"
  | Error (Wire_stream.Invalid_frame { route = None; _ }) -> "unnamed, refused"

let write stream ~id fields =
  Eio.Stream.add stream
    ("event: bus-event\nid: " ^ id ^ "\ndata: "
    ^ Yojson.Safe.to_string (`Assoc fields)
    ^ "\n\n");
  settle ()

let named channel name rest =
  ("channel", `String channel) :: ("correlationId", `String name) :: rest

let created = B.name B.Channels.mark_create_ok

let event stream name =
  write stream ~id:("e-" ^ name)
    (named created name
       [
         ( "payload",
           `Assoc
             [ ("response", `Assoc [ ("annotationId", `String "ann-1") ]) ] );
       ])

type handoff = {
  client : Client.t;
  retired : string Eio.Stream.t;
  successor : string Eio.Stream.t;
  close_retired : unit -> unit;
  own : unit -> string list;  (** what the client's [on_event] was told *)
}

(* Runs [act] once a client that [prepare] was given has opened its stream's
   successor. The gateway takes what it is sent once [take] returns. *)
let handing_over ?(take = fun () -> Alcotest.fail "nothing is sent") prepare act
    =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let monotonic = Eio_mock.Clock.Mono.make () in
  let clock =
    Clock.with_jitter
      (Clock.make ~monotonic ~wall:(Eio_mock.Clock.make ())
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
    if path = "/bus/subscribe" then (
      let stream = Served_body.create () in
      streams := stream :: !streams;
      (200, [], Served_body.source stream))
    else (
      take ();
      ( 202,
        [ ("content-type", "application/json") ],
        Eio.Flow.string_source {|{"subscribers":1}|} ))
  in
  let told = ref [] in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"handoff"
      ~key:(fun () -> "key")
      ~gateway:Unread_gateway.address ~call ~global:[]
      ~on_event:(fun event -> told := said event :: !told)
      ()
  in
  prepare client;
  settle ();
  let _release =
    Subscription.hold_scope
      (Client.subscription client)
      {
        resource = Result.get_ok (Identifiers.Resource_id.of_string "res-1");
        channels = [ B.Channel B.Channels.mark_added ];
      }
  in
  let pass milliseconds =
    Eio_mock.Clock.Mono.set_time monotonic
      (Option.get
         (Mtime.add_span
            (Clock.monotonic_now clock)
            Mtime.Span.(milliseconds * ms)));
    settle ()
  in
  pass Client_timing.reconnect_debounce_ms;
  let retired, successor =
    match !streams with
    | [ successor; retired ] -> (retired, successor)
    | _ -> Alcotest.fail "the handoff opened no successor"
  in
  act
    {
      client;
      retired;
      successor;
      close_retired =
        (fun () -> pass Client_timing.transport_defaults.linger_ms);
      own = (fun () -> List.rev !told);
    };
  Client.close client;
  Session.close session;
  settle ()

let listen client receive =
  let told = ref [] in
  let _release =
    Client.on_frame client (fun event ->
        told := said event :: !told;
        receive (said event))
  in
  fun () -> List.rev !told

(* Three listeners, the second of which waits for [released] when it is told of
   "first", and how that wait ended. *)
let three_listeners released =
  let wait = ref "not begun" in
  let told = ref [] in
  let prepare client =
    let before = listen client ignore in
    let waiting =
      listen client (fun name ->
          if name = "first" then (
            wait := "begun";
            match Promise.await released with
            | () -> wait := "finished"
            | exception (Eio.Cancel.Cancelled _ as cancelled) ->
                wait := "cancelled";
                raise cancelled))
    in
    let after = listen client ignore in
    told :=
      [
        ("the listener before", before);
        ("the one that waits", waiting);
        ("the listener after", after);
      ]
  in
  (prepare, told, wait)

let each_told_once ~act expected () =
  let released, release = Promise.create () in
  let prepare, told, wait = three_listeners released in
  handing_over prepare @@ fun handoff ->
  act handoff;
  Alcotest.(check string) "the listener waits" "begun" !wait;
  handoff.close_retired ();
  Promise.resolve release ();
  settle ();
  event handoff.successor "last";
  List.iter
    (fun (listener, told) ->
      Alcotest.(check (list string)) listener expected (told ()))
    (!told @ [ ("on_event", handoff.own) ]);
  Alcotest.(check string) "its wait" "finished" !wait

let both_carried =
  each_told_once [ "first"; "last" ] ~act:(fun { retired; successor; _ } ->
      event retired "first";
      event successor "first")

let only_the_old_one_carried =
  each_told_once [ "first"; "last" ] ~act:(fun { retired; _ } ->
      event retired "first")

(* The second event reaches the client while the listener waits. *)
let another_behind_it =
  each_told_once [ "first"; "second"; "last" ] ~act:(fun { retired; _ } ->
      event retired "first";
      event retired "second")

(* What came first on the old stream is told before what only the new one
   carried. *)
let in_the_order_they_came =
  each_told_once [ "first"; "second"; "last" ]
    ~act:(fun { retired; successor; _ } ->
      event retired "first";
      event successor "first";
      event successor "second")

let an_answer_is_sent_whole () =
  let released, release = Promise.create () in
  let begun = ref 0 and taken = ref 0 in
  let take () =
    incr begun;
    Promise.await released;
    incr taken
  in
  let operation = B.Operations.gather_limits_requested in
  let request = B.request operation in
  let nothing_limited =
    Result.get_ok (B.decode (B.result operation) {|{"response":{"limits":[]}}|})
  in
  let prepare client =
    let wire = Client.wire client in
    let _release =
      Bus.frames wire (fun frame ->
          Bus.answer wire operation (Bus.heard request frame) (fun _ ->
              Ok nothing_limited))
    in
    ()
  in
  handing_over ~take prepare @@ fun handoff ->
  let ask stream =
    write stream ~id:"e-asked"
      (named (B.name request) "asked" [ ("payload", `Assoc []) ])
  in
  ask handoff.retired;
  ask handoff.successor;
  handoff.close_retired ();
  Promise.resolve release ();
  settle ();
  ask handoff.successor;
  Alcotest.(check (pair int int))
    "answers begun, and taken by the gateway" (1, 1) (!begun, !taken)

let a_refusal_is_told_once () =
  let told = ref (fun () -> []) in
  let reported = ref 0 in
  let prepare client =
    told := listen client ignore;
    let _release =
      Client.errors client ~on_value:(fun _ -> incr reported) ~on_close:ignore
    in
    ()
  in
  handing_over prepare @@ fun handoff ->
  List.iter
    (fun (id, fields) ->
      write handoff.retired ~id fields;
      write handoff.successor ~id fields)
    [
      ("e-1", named created "wrong payload" [ ("payload", `Assoc []) ]);
      ("e-2", named created "no payload" []);
      ("e-3", named "no:channel" "unknown channel" [ ("payload", `Assoc []) ]);
      ("e-4", [ ("payload", `Assoc []) ]);
    ];
  let once =
    List.map
      (fun name -> name ^ ", refused")
      [ "wrong payload"; "no payload"; "unknown channel"; "unnamed" ]
  in
  Alcotest.(check (list string)) "a listener" once (!told ());
  Alcotest.(check (list string)) "on_event" once (handoff.own ());
  Alcotest.(check int) "errors, of what names no channel" 1 !reported

(* Nobody remains to be told, so what a listener waits for is given up. *)
let closing_ends_a_wait () =
  let never, _ = Promise.create () in
  let prepare, _, wait = three_listeners never in
  handing_over prepare @@ fun handoff ->
  event handoff.retired "first";
  Client.close handoff.client;
  Client.await_closed handoff.client;
  Alcotest.(check string) "the wait" "cancelled" !wait

let nothing_is_told_after_closing () =
  let told = ref (fun () -> []) in
  let prepare client =
    told :=
      listen client (fun _ -> Subscription.close (Client.subscription client))
  in
  handing_over prepare @@ fun { retired; _ } ->
  let both = Eio.Stream.create max_int in
  event both "first";
  event both "second";
  let first = Eio.Stream.take both in
  Eio.Stream.add retired (first ^ Eio.Stream.take both);
  settle ();
  Alcotest.(check (list string)) "the listener" [ "first" ] (!told ())

let () =
  let case name run = Alcotest.test_case name `Quick run in
  Alcotest.run "OCaml handoff"
    [
      ( "every listener is told once, though one waits past the old stream",
        [
          case "of what both streams carried" both_carried;
          case "of what only the old one carried" only_the_old_one_carried;
          case "of what came behind it" another_behind_it;
          case "in the order it came" in_the_order_they_came;
        ] );
      ( "what both streams carried",
        [
          case "is answered, and the answer is sent whole"
            an_answer_is_sent_whole;
          case "is refused once" a_refusal_is_told_once;
        ] );
      ( "closing the stream",
        [
          case "ends a wait" closing_ends_a_wait;
          case "from a listener, leaves the rest untold"
            nothing_is_told_after_closing;
        ] );
    ]
