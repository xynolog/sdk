(* What a client is given of a conversation, against a gateway that answers for
   one. What each method sends is held by surface_behavior, and what an event
   has asked again by the sdk conformance suite. *)

open Eio.Std
open Xynolog
module B = Bus_registry

let conversation = Result.get_ok (Identifiers.Conversation_id.of_string "c-1")
let run = Result.get_ok (Identifiers.Run_id.of_string "run-1")
let turn id = Result.get_ok (Identifiers.Turn_id.of_string id)
let resource = Result.get_ok (Identifiers.Resource_id.of_string "res-1")

let run_json =
  {|{"runId":"run-1","answersTurnId":"t-1","given":[],"shownFromTurnId":"t-1","by":{"@type":"Person","@id":"did:web:example.org:users:ada"},"started":"2026-01-01T00:00:00.000Z","state":"open"}|}

let conversation_json =
  {|{"conversationId":"c-1","title":"Where does it begin?","turns":[{"turnId":"t-1","message":{"resourceId":"res-1","contentChecksum":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"},"by":{"@type":"Person","@id":"did:web:example.org:users:ada"},"added":"2026-01-01T00:00:00.000Z"}],"runs":[|}
  ^ run_json ^ "]}"

let arguments =
  {|{"query":"the river","limit":5,"exact":false,"types":["Place"],"within":{"shelf":null}}|}

let run_detail_json =
  {|{"conversationId":"c-1","run":|} ^ run_json
  ^ {|,"steps":[{"calls":[{"callId":"call-1","tool":"match_search","arguments":|}
  ^ arguments
  ^ {|}],"by":{"@type":"Person","@id":"did:web:example.org:users:ada"},"called":"2026-01-01T00:00:00.000Z"}]}|}

(* What the gateway answers: the conversation, its run, a conversation that
   lacks its turns, one that is no JSON, a person that is none either, and
   nothing else. *)
let content ~meth ~path ~query:_ ~headers:_ ~body:_ =
  let answered status text = (status, [], Eio.Flow.string_source text) in
  match (meth, path) with
  | "GET", "/conversations/c-1" -> answered 200 conversation_json
  | "GET", "/conversations/c-1/runs/run-1" -> answered 200 run_detail_json
  | "GET", "/conversations/c-3" ->
      answered 200 {|{"conversationId":"c-3","title":"Where?","runs":[]}|}
  | "GET", ("/conversations/c-4" | "/api/users/me") -> answered 200 "<html>"
  | _ -> answered 404 {|{"error":"There is none"}|}

(* Runs [act] with a client whose gateway answers a bus request as [respond]
   does, what waits for the bus to settle, and what gives the scopes each
   stream asked for. *)
let connected ?(respond = fun ~channel:_ _ -> None) act =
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
  let transport = Testing.transport ~sw ~clock ~schedule:[] ~respond in
  let scopes = ref [] in
  let call ~sw ~meth ~path ~query ~headers ~body =
    let body = Served_body.text body in
    (if path = "/bus/subscribe" then
       let request =
         Records.Bus_subscribe_request.of_model
           (Result.get_ok (Models.decode Models.bus_subscribe_request body))
       in
       scopes :=
         !scopes
         @ [
             List.map
               (fun (entry : Records.Bus_subscribe_request_scoped_item.t) ->
                 entry.scope)
               (Option.value request.scoped ~default:[]);
           ]);
    Testing.call ~content transport ~sw ~meth ~path ~query ~headers
      ~body:(Eio.Flow.string_source body)
  in
  let serial = ref 0 in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"conversation"
      ~key:(fun () ->
        incr serial;
        string_of_int !serial)
      ~gateway:Unread_gateway.address ~call ~global:B.bridged_channels
      ~on_event:ignore ()
  in
  act client
    ~settle:(fun () -> Eio.Time.sleep (Eio.Stdenv.clock env) 5.)
    ~scopes:(fun () -> !scopes);
  Client.close client;
  Session.close session

let answered = function
  | Ok value -> value
  | Error (failure : Request_failure.t) -> Alcotest.fail failure.message

let read () =
  connected @@ fun client ~settle:_ ~scopes:_ ->
  let read =
    answered (Client.fresh (Client.Browse.conversation client conversation))
  in
  Alcotest.(check (pair string (list string)))
    "a conversation's title, and its turns"
    ("Where does it begin?", [ "t-1" ])
    ( read.title,
      List.map
        (fun (turn : Records.Conversation_turn.t) -> turn.turn_id)
        read.turns );
  let read =
    answered
      (Client.fresh (Client.Browse.conversation_run client conversation run))
  in
  Alcotest.(check string)
    "a run, each tool's arguments as they were said" run_detail_json
    (Yojson.Raw.to_string (Records.Conversation_run_detail.to_json read))

(* A conversation the gateway does not have, and a run it does not, each
   fail, and are said on the client's errors. *)
let absent () =
  connected @@ fun client ~settle:_ ~scopes:_ ->
  let said = ref [] in
  let _release =
    Client.errors client
      ~on_value:(fun failure -> said := failure :: !said)
      ~on_close:ignore
  in
  let not_found = function
    | Ok _ -> Alcotest.fail "what the gateway does not have is read"
    | Error (failure : Request_failure.t) ->
        Alcotest.(check (pair string (option int)))
          "it fails as not found, with its status" ("not-found", Some 404)
          (Error_codes.Request_failure_code.code failure.code, failure.status)
  in
  not_found
    (Client.fresh
       (Client.Browse.conversation client
          (Result.get_ok (Identifiers.Conversation_id.of_string "c-2"))));
  not_found
    (Client.fresh
       (Client.Browse.conversation_run client conversation
          (Result.get_ok (Identifiers.Run_id.of_string "run-2"))));
  Alcotest.(check (list (option int)))
    "each is said on the client's errors" [ Some 404; Some 404 ]
    (List.map
       (function
         | Client.Transport_failure failure -> failure.status
         | Own _ -> Alcotest.fail "a session's own error is said")
       !said)

(* A reply that is not its schema's, or no JSON, fails, saying its first
   fault. *)
let faulty () =
  connected @@ fun client ~settle:_ ~scopes:_ ->
  let fails ~said = function
    | Ok _ -> Alcotest.failf "it is read, where %s" said
    | Error (failure : Request_failure.t) ->
        Alcotest.(check string)
          "it says the fault"
          ("The reply does not read as " ^ said ^ ".")
          failure.message
  in
  let conversation id =
    Client.fresh
      (Client.Browse.conversation client
         (Result.get_ok (Identifiers.Conversation_id.of_string id)))
  in
  fails ~said:"Conversation: it has no `turns`" (conversation "c-3");
  fails ~said:"conversation: it is malformed" (conversation "c-4");
  fails ~said:"UserResponse: it is malformed" (Client.Auth.me client)

(* No resource's scope carries the events of a conversation, so watching one
   asks for none, as watching a resource does. *)
let no_scope () =
  connected @@ fun client ~settle ~scopes ->
  let watch query =
    let (_ : unit -> unit) =
      Client.observe query ~on_state:ignore ~on_close:ignore
    in
    ()
  in
  watch (Client.Browse.conversation client conversation);
  watch (Client.Browse.conversation_run client conversation run);
  watch (Client.Browse.conversations client ());
  settle ();
  Alcotest.(check (list (list string)))
    "watching conversations opens no other stream" [ [] ] (scopes ());
  watch (Client.Browse.resource client resource);
  settle ();
  Alcotest.(check (list (list string)))
    "watching a resource opens one with its scope" [ []; [ "res-1" ] ]
    (scopes ())

(* Each request the record confirms, and how a client makes it. *)
let confirmed =
  let request operation act = (B.Operation operation, act) in
  [
    request B.Operations.mark_name_conversation (fun client ->
        Client.Mark.name_conversation client conversation "The river");
    request B.Operations.yield_add_turn (fun client ->
        Client.Yield.turn client conversation (turn "t-2") resource);
    request B.Operations.conversation_start_run (fun client ->
        Client.Conversation.start_run client conversation run
          ~answers_turn_id:(turn "t-1") ~shown_from_turn_id:(turn "t-1") []);
    request B.Operations.conversation_call_tools (fun client ->
        Client.Conversation.call_tools client conversation run
          [
            {
              call_id = "call-1";
              tool = "match_search";
              arguments = Tool_arguments [];
            };
          ]);
    request B.Operations.conversation_return_tool (fun client ->
        Client.Conversation.return_tool client conversation run
          (Result.get_ok (Identifiers.Call_id.of_string "call-1"))
          Enums.Tool_call_outcome.Returned "One resource");
    request B.Operations.conversation_end_run (fun client ->
        Client.Conversation.end_run client conversation run
          Enums.Run_end.Stopped);
  ]

let confirms () =
  List.iter
    (fun (B.Operation operation, act) ->
      let asked = B.name (B.request operation) in
      let respond reply payload ~channel _ =
        if channel = asked then Some (B.name (reply operation), payload)
        else None
      in
      ( connected ~respond:(respond B.result (`Assoc []))
      @@ fun client ~settle:_ ~scopes:_ -> answered (act client) );
      connected
        ~respond:
          (respond B.failure (`Assoc [ ("message", `String "No such run") ]))
      @@ fun client ~settle:_ ~scopes:_ ->
      match act client with
      | Ok () -> Alcotest.failf "%s resolves when it is refused" asked
      | Error failure ->
          Alcotest.(check string)
            (asked ^ " fails as it is refused")
            "No such run" failure.message)
    confirmed

(* What refers to a resource is an annotation or a conversation, by its
   [kind]: one that states none is refused. *)
let references () =
  let page items =
    Models.decode Models.get_referenced_by_response
      ({|{"referencedBy":|} ^ items ^ {|,"total":1,"offset":0,"limit":50}|})
    |> Result.map Records.Get_referenced_by_response.of_model
  in
  let annotation kind =
    "[{" ^ kind
    ^ {|"id":"ann-1","target":{"source":"res-2","selector":{"exact":"the river"}}}]|}
  in
  (match page (annotation {|"kind":"annotation",|}) with
  | Ok { referenced_by = [ AnnotationReference reference ]; _ } ->
      Alcotest.(check string) "an annotation" "res-2" reference.target.source
  | _ -> Alcotest.fail "an annotation that refers to a resource is not read");
  (match
     page {|[{"kind":"conversation","conversationId":"c-1","title":"Where?"}]|}
   with
  | Ok { referenced_by = [ ConversationReference reference ]; _ } ->
      Alcotest.(check (pair string (option string)))
        "a conversation" ("c-1", Some "Where?")
        (reference.conversation_id, reference.title)
  | _ -> Alcotest.fail "a conversation that refers to a resource is not read");
  Alcotest.(check bool)
    "one that states no kind is refused" true
    (Result.is_error (page (annotation "")))

let () =
  Alcotest.run "OCaml conversations"
    [
      ( "reads",
        [
          Alcotest.test_case "a conversation and a run" `Quick read;
          Alcotest.test_case "none there is" `Quick absent;
          Alcotest.test_case "a reply with a fault" `Quick faulty;
          Alcotest.test_case "no resource's scope" `Quick no_scope;
        ] );
      ( "requests",
        [ Alcotest.test_case "each confirmed or refused" `Quick confirms ] );
      ("references", [ Alcotest.test_case "each by its kind" `Quick references ]);
    ]
