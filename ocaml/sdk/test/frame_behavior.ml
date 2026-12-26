(* Adding to the vocabulary, against a gateway that says what each request
   changed. What each method sends is held by surface_behavior. *)

open Eio.Std
open Xynolog
module B = Bus_registry
module J = Yojson.Safe.Util

(* What a gateway says of one request: whether it changed the vocabulary, or
   why it was refused. *)
type said = Changed of bool | Refused of string

(* Runs [act] with a client whose gateway says [said] of as many requests of
   [operation], and what gives the member [asked] of each. *)
let saying operation said act =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock =
    Clock.make ~wall:(Eio_mock.Clock.make ())
      ~monotonic:(Eio_mock.Clock.Mono.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let transport =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel _ ->
        Alcotest.failf "%s is asked more than it is answered" channel)
  in
  List.iter
    (fun said ->
      Testing.queue_reply transport
        (Some
           (match said with
           | Changed changed ->
               ( B.name (B.result operation),
                 `Assoc [ ("response", `Assoc [ ("changed", `Bool changed) ]) ]
               )
           | Refused message ->
               ( B.name (B.failure operation),
                 `Assoc [ ("message", `String message) ] ))))
    said;
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let serial = ref 0 in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"frame"
      ~key:(fun () ->
        incr serial;
        string_of_int !serial)
      ~gateway:Unread_gateway.address ~call:(Testing.call transport)
      ~global:B.bridged_channels ~on_event:ignore ()
  in
  act client (fun member ->
      List.map
        (fun (entry : Testing.request_log_entry) ->
          J.to_string (J.member member entry.payload))
        (Testing.request_log transport));
  Client.close client;
  Session.close session

let answered = function
  | Ok value -> value
  | Error _ -> Alcotest.fail "the request failed"

let whether_each_changed add client _ =
  let first = answered (add client) in
  let again = answered (add client) in
  Alcotest.(check (list bool))
    "whether the vocabulary changed" [ true; false ] [ first; again ]

let schema : Records.Tag_schema.t =
  {
    id = "toulmin";
    name = "Toulmin";
    description = "The parts of an argument";
    domain = "general";
    tags = [];
  }

let an_entity_type () =
  saying B.Operations.frame_add_entity_type
    [ Changed true; Changed false ]
    (whether_each_changed (fun client ->
         Client.Frame.add_entity_type client "Person"))

let a_tag_schema () =
  saying B.Operations.frame_add_tag_schema
    [ Changed true; Changed false ]
    (whether_each_changed (fun client ->
         Client.Frame.add_tag_schema client schema))

let several () =
  saying B.Operations.frame_add_entity_type
    [ Changed true; Changed false; Changed true; Changed false ]
  @@ fun client asked ->
  let given = [ "Place"; "Person"; "Event"; "Place" ] in
  Alcotest.(check (list string))
    "those that were new, in the order given" [ "Place"; "Event" ]
    (answered (Client.Frame.add_entity_types client given));
  Alcotest.(check (list string)) "each is asked for" given (asked "tag")

let several_until_one_fails () =
  saying B.Operations.frame_add_entity_type
    [ Changed true; Refused "the vocabulary is closed"; Changed true ]
  @@ fun client asked ->
  Alcotest.(check bool)
    "the refusal is the call's" true
    (Result.is_error
       (Client.Frame.add_entity_types client [ "Place"; "Person"; "Event" ]));
  Alcotest.(check (list string))
    "none is asked for after it" [ "Place"; "Person" ] (asked "tag")

let () =
  Alcotest.run "OCaml frame"
    [
      ( "what adding gives",
        [
          Alcotest.test_case "an entity type" `Quick an_entity_type;
          Alcotest.test_case "a tag schema" `Quick a_tag_schema;
          Alcotest.test_case "several entity types" `Quick several;
          Alcotest.test_case "several, until one fails" `Quick
            several_until_one_fails;
        ] );
    ]
