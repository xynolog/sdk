(* Every case of Protocol's bus/answer-cases.json, its rows as
   Protocol_data.bus_answer_cases reads them: what Bus.answer sends for one
   request of an operation, the frame its transport carried read by Bus.heard
   as the operation's request channel's. *)

open Eio.Std
open Xynolog
module Cases = Xynolog.Protocol_data.Bus_answer_cases

let bus_answer_cases = Xynolog.Protocol_data.bus_answer_cases Protocol_root.root

module J = Yojson.Safe.Util

(* An error of OCaml's own, which Printexc says as its message. *)
exception Raised of string

let () =
  Printexc.register_printer (function
    | Raised message -> Some message
    | _ -> None)

let json = Yojson.Safe.to_string

(* An object's members in order of their names. *)
let rec normalize = function
  | `Assoc fields ->
      `Assoc
        (List.sort compare
           (List.map (fun (key, value) -> (key, normalize value)) fields))
  | `List values -> `List (List.map normalize values)
  | value -> value

(* What [frame] is as its transport carried it to a reader. *)
let carried frame =
  Wire_stream.normalized
    (Wire_stream.read
       (Eio.Buf_read.of_string
          ("event: bus-event\ndata: "
          ^ json (Cases.bus_frame_json frame)
          ^ "\n\n"))
    |> Option.get)

(* A frame sent, as the case and the check say it: its channel, its
   correlation id and its payload. *)
let said channel correlation_id payload =
  (channel, correlation_id, json (normalize payload))

let answered (row : Cases.cases_item) =
  Switch.run @@ fun sw ->
  let clock =
    Clock.make ~wall:(Eio_mock.Clock.make ())
      ~monotonic:(Eio_mock.Clock.Mono.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "test-token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let subscribed = Served_body.create () in
  let sent = ref [] in
  let call ~sw:_ ~meth:_ ~path ~query:_ ~headers:_ ~body =
    match path with
    | "/bus/subscribe" -> (200, [], Served_body.source subscribed)
    | "/bus/emit" ->
        let envelope = Yojson.Safe.from_string (Served_body.text body) in
        sent :=
          said
            (J.to_string (J.member "channel" envelope))
            (J.to_string_option (J.member "correlationId" envelope))
            (J.member "payload" envelope)
          :: !sent;
        ( 202,
          [ ("content-type", "text/plain") ],
          Eio.Flow.string_source {|{"subscribers":1}|} )
    | _ -> failwith ("answer asked the gateway for " ^ path)
  in
  let serial = ref 0 in
  let key () =
    incr serial;
    Printf.sprintf "answer-%d" !serial
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"answer" ~key ~gateway:Unread_gateway.address ~call ~global:[]
      ~on_event:ignore ()
  in
  let (Bus_registry.Operation operation) =
    List.find
      (fun (Bus_registry.Operation operation) ->
        Bus_registry.name (Bus_registry.request operation)
        = Cases.operation_name_value row.operation)
      Bus_registry.operations
  in
  let handled =
    Option.map
      (function
        | (Cases.Answers { answers } : Cases.handled) -> (
            match
              Bus_registry.decode (Bus_registry.result operation) (json answers)
            with
            | Ok result -> fun () -> Ok result
            | Error _ -> Alcotest.fail "the case answers with no result")
        | Fails { fails } -> (
            match Models.decode Models.command_error (json fails) with
            | Ok error ->
                let error = Records.Command_error.of_model error in
                fun () -> Error error
            | Error _ -> Alcotest.fail "the case fails with no CommandError")
        | Raises { raises } -> fun () -> raise (Raised raises))
      row.handled
  in
  let handed = ref false in
  let handle _ =
    handed := true;
    match handled with
    | Some handled -> handled ()
    | None ->
        Error
          {
            Records.Command_error.code = None;
            message = "a request the case never hands the handler";
            details = None;
          }
  in
  Bus.answer (Client.wire client) operation
    (Bus.heard (Bus_registry.request operation) (carried row.frame))
    handle;
  Alcotest.(check bool)
    "handed to the handler"
    (Option.is_some row.handled)
    !handed;
  Alcotest.(check (list (triple string (option string) string)))
    "sent"
    (List.map
       (fun (frame : Cases.bus_frame) ->
         said frame.channel frame.correlation_id frame.payload)
       (Option.to_list row.sends))
    (List.rev !sent);
  Client.close client;
  Session.close session

let () =
  Alcotest.run "OCaml bus answer"
    [
      ( "answer",
        List.map
          (fun (row : Cases.cases_item) ->
            Alcotest.test_case row.why `Quick (fun () ->
                Eio_mock.Backend.run (fun () -> answered row)))
          bus_answer_cases.cases );
    ]
