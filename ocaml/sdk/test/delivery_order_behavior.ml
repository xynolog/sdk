(* The order in which a client's listeners are told: what a gateway's reply or
   a program's signal led to is told after it. *)

open Eio.Std
open Xynolog
module B = Bus_registry

let yields count =
  for _ = 1 to count do
    Fiber.yield ()
  done

(* What a listener does that waits: whoever asked goes on meanwhile. *)
let wait () = yields 16

(* Time enough for every other fiber to go as far as it can. *)
let settle () = yields 80
let adding = B.Operations.frame_add_entity_type
let reply = B.name (B.result adding)
let clicked = B.name B.Channels.browse_click
let hovered = B.name B.Channels.beckon_hover
let sparkled = B.name B.Channels.beckon_sparkle
let annotation = Result.get_ok (Identifiers.Annotation_id.of_string "ann-1")

type world = {
  sw : Switch.t;
  client : Client.t;
  answers : unit -> unit;  (** Queues the next answer to [adding]. *)
  streams : id:string -> unit;
      (** Has the stream carry an event of [adding]'s that answers nobody. *)
}

let with_client act =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock =
    Clock.make ~wall:(Eio_mock.Clock.make ())
      ~monotonic:(Eio_mock.Clock.Mono.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let transport =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel _ ->
        Alcotest.failf "%s is asked more often than it is answered" channel)
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let keys = ref 0 in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"order"
      ~key:(fun () ->
        incr keys;
        string_of_int !keys)
      ~gateway:Unread_gateway.address ~call:(Testing.call transport)
      ~global:B.bridged_channels ~on_event:ignore ()
  in
  let added = `Assoc [ ("response", `Assoc [ ("changed", `Bool true) ]) ] in
  settle ();
  act
    {
      sw;
      client;
      answers = (fun () -> Testing.queue_reply transport (Some (reply, added)));
      streams = (fun ~id -> Testing.deliver transport ~id reply added);
    };
  Client.close client;
  Session.close session;
  settle ()

let add client =
  match Client.Frame.add_entity_type client "Person" with
  | Ok changed -> changed
  | Error _ -> Alcotest.fail "the request failed"

(* The channels of what [client]'s listeners from here on are told, in order. *)
let heard client =
  let told = ref [] in
  let (_ : Client.unsubscribe) =
    Client.on_frame client (function
      | Ok (Wire_stream.Frame { route; _ }) -> told := route.channel :: !told
      | Error _ -> ())
  in
  fun () -> List.rev !told

let on client channel act =
  let (_ : Client.unsubscribe) =
    Client.on_channel client channel (fun _ -> act ())
  in
  ()

let told = Alcotest.(check (list string))
let click client = Client.Browse.click client annotation
let hover client = Client.Beckon.hover client (Some annotation)

let beckoning client act =
  let unit =
    State_units.Beckon.make client
      ~resource:(Result.get_ok (Identifiers.Resource_id.of_string "res-1"))
  in
  act ();
  State_units.Beckon.dispose unit

let a_reply_before_what_its_answer_led_to () =
  with_client @@ fun { client; answers; _ } ->
  answers ();
  let heard = heard client in
  ignore (add client);
  click client;
  settle ();
  told "a listener" [ reply; clicked ] (heard ())

(* The first listener is still at the reply when the request it answers goes
   on, and says something. *)
let a_reply_whose_listener_waits () =
  with_client @@ fun { client; answers; _ } ->
  answers ();
  on client (B.result adding) wait;
  let heard = heard client in
  Alcotest.(check bool) "it is answered" true (add client);
  click client;
  settle ();
  told "a later listener" [ reply; clicked ] (heard ())

(* A listener of the hover says the sparkle, and waits for nothing. *)
let a_signal_before_what_its_listener_said () =
  with_client @@ fun { client; _ } ->
  beckoning client @@ fun () ->
  let heard = heard client in
  hover client;
  told "a later listener, once it is published" [ hovered; sparkled ] (heard ())

(* The stream's fiber has the next event at hand when the first has been told. *)
let what_is_held_before_the_next_event () =
  with_client @@ fun { client; streams; _ } ->
  let said = ref false in
  on client (B.result adding) (fun () ->
      if not !said then (
        said := true;
        click client));
  let heard = heard client in
  streams ~id:"e-1";
  streams ~id:"e-2";
  settle ();
  told "a later listener" [ reply; clicked; reply ] (heard ())

(* What waits for a held signal says something the moment it is told. *)
let what_a_held_signal_led_to () =
  with_client @@ fun { sw; client; answers; _ } ->
  answers ();
  on client (B.result adding) wait;
  let was_clicked, note = Promise.create () in
  on client B.Channels.browse_click (Promise.resolve note);
  let heard = heard client in
  Fiber.fork ~sw (fun () ->
      Promise.await was_clicked;
      hover client);
  ignore (add client);
  click client;
  settle ();
  told "a later listener" [ reply; clicked; hovered ] (heard ())

(* The reply's listener waits for what the asker does after its answer. *)
let an_answer_waits_for_no_listener () =
  with_client @@ fun { client; answers; _ } ->
  answers ();
  let went_on, go_on = Promise.create () in
  on client (B.result adding) (fun () -> Promise.await went_on);
  let heard = heard client in
  ignore (add client);
  click client;
  told "a later listener, as it waits" [] (heard ());
  Promise.resolve go_on ();
  settle ();
  told "a later listener" [ reply; clicked ] (heard ())

(* The click's listener waits for the hover's publisher, which waits for
   nobody; and the click's publisher waits for its own listeners alone. *)
let publishing_waits_for_no_turn () =
  with_client @@ fun { sw; client; _ } ->
  let went_on, go_on = Promise.create () in
  let published, note = Promise.create () in
  on client B.Channels.browse_click (fun () -> Promise.await went_on);
  on client B.Channels.beckon_hover (fun () -> Promise.await published);
  let heard = heard client in
  Fiber.fork ~sw (fun () ->
      click client;
      Promise.resolve note ());
  hover client;
  told "a later listener, as the first waits" [] (heard ());
  Promise.resolve go_on ();
  settle ();
  Alcotest.(check bool)
    "the click is published" true
    (Promise.is_resolved published);
  told "a later listener" [ clicked; hovered ] (heard ())

let a_held_signals_listener_is_answered () =
  with_client @@ fun { client; answers; _ } ->
  answers ();
  on client (B.result adding) wait;
  let answered = ref None in
  on client B.Channels.browse_click (fun () ->
      answers ();
      answered := Some (add client));
  ignore (add client);
  click client;
  settle ();
  Alcotest.(check (option bool)) "the answer" (Some true) !answered

exception Not_taken

let a_listeners_failure_is_its_publishers () =
  with_client @@ fun { client; _ } ->
  beckoning client @@ fun () ->
  on client B.Channels.beckon_sparkle (fun () -> raise Not_taken);
  Alcotest.check_raises "the hover" Not_taken (fun () -> hover client);
  let heard = heard client in
  click client;
  Alcotest.(check bool) "the next is told" true (List.mem clicked (heard ()))

(* Its publisher has gone on by the time it is told. *)
let a_held_signals_listener_failure_is_the_switchs () =
  let published = ref false in
  Alcotest.check_raises "the client's switch" Not_taken (fun () ->
      with_client @@ fun { client; answers; _ } ->
      answers ();
      on client (B.result adding) wait;
      on client B.Channels.browse_click (fun () -> raise Not_taken);
      ignore (add client);
      click client;
      published := true;
      settle ());
  Alcotest.(check bool) "the click is published" true !published

(* Both are held behind the reply, and one fiber tells them. *)
let each_in_the_span_it_was_published_in () =
  Recorded_tracer.with_tracer Opentelemetry.Trace_sampler.always_on @@ fun _ ->
  with_client @@ fun { client; answers; _ } ->
  answers ();
  on client (B.result adding) wait;
  let ambient () =
    Option.map Recorded_tracer.trace_of (Opentelemetry.Ambient_span.get ())
  in
  let spans = ref [] in
  let note () = spans := ambient () :: !spans in
  on client B.Channels.browse_click note;
  on client B.Channels.beckon_hover note;
  ignore (add client);
  let first = ambient () in
  click client;
  let publisher =
    Opentelemetry.Trace_provider.with_ "publisher" (fun span ->
        hover client;
        Recorded_tracer.trace_of span)
  in
  settle ();
  Alcotest.(check (list (option string)))
    "the listeners' spans" [ first; Some publisher ] (List.rev !spans)

let closing_ends_what_is_held () =
  with_client @@ fun { client; answers; _ } ->
  answers ();
  on client (B.result adding) wait;
  let never, _ = Promise.create () in
  let waiting = ref "not begun" in
  on client B.Channels.browse_click (fun () ->
      waiting := "begun";
      try Promise.await never
      with Eio.Cancel.Cancelled _ as cancelled ->
        waiting := "cancelled";
        raise cancelled);
  let heard = heard client in
  ignore (add client);
  click client;
  hover client;
  settle ();
  Alcotest.(check string) "the wait" "begun" !waiting;
  Client.close client;
  Client.await_closed client;
  Alcotest.(check string) "the wait, once closed" "cancelled" !waiting;
  told "a later listener" [ reply ] (heard ())

let () =
  let case name run = Alcotest.test_case name `Quick run in
  Alcotest.run "OCaml delivery order"
    [
      ( "told first",
        [
          case "a reply" a_reply_before_what_its_answer_led_to;
          case "a reply whose listener waits" a_reply_whose_listener_waits;
          case "a signal" a_signal_before_what_its_listener_said;
          case "what is held" what_is_held_before_the_next_event;
          case "a held signal" what_a_held_signal_led_to;
        ] );
      ( "nobody waits for a turn",
        [
          case "who asked" an_answer_waits_for_no_listener;
          case "who publishes" publishing_waits_for_no_turn;
          case "a held signal's listener" a_held_signals_listener_is_answered;
        ] );
      ( "a held signal",
        [
          case "a listener's failure" a_listeners_failure_is_its_publishers;
          case "a listener's failure, once its publisher has gone on"
            a_held_signals_listener_failure_is_the_switchs;
          case "its span" each_in_the_span_it_was_published_in;
          case "closing" closing_ends_what_is_held;
        ] );
    ]
