open Eio.Std
open Xynolog
module J = Yojson.Safe.Util

let check condition reason = Alcotest.(check bool) reason true condition

(* Every rule and the header table in retry/cases.json. *)
let retry_rules () =
  let module T = Protocol_data.Retry_cases in
  let retry_cases = Protocol_data.retry_cases Protocol_root.root in
  List.iter
    (fun (row : T.rules_item) ->
      let why, rule, status, meth, keyed, code, retries =
        match row with
        | Boot { why; status; retries; _ } ->
            (why, Retry.Boot, Some status, None, None, None, retries)
        | Job { why; status; retries; _ } ->
            (why, Retry.Job, Some status, None, None, None, retries)
        | Transport { why; status; method_; keyed; retries; _ } ->
            (why, Retry.Transport, status, method_, keyed, None, retries)
        | Refresh { why; status; retries; _ } ->
            (why, Retry.Refresh, status, None, None, None, retries)
        | Follow { why; code; retries; _ } -> (
            match Error_codes.Request_failure_code.of_code code with
            | Some code ->
                (why, Retry.Follow, None, None, None, Some code, retries)
            | None -> Alcotest.failf "%s: %s is no RequestFailureCode" why code)
      in
      Alcotest.(check bool)
        why retries
        (Retry.retryable rule ?status ?meth ?keyed ?code ()))
    retry_cases.rules;
  List.iter
    (fun (row : T.retry_after_item) ->
      Alcotest.(check (option int))
        row.why row.ms
        (Option.bind row.header Retry.retry_after_ms))
    retry_cases.retry_after

let mock_clock () =
  let mono = Eio_mock.Clock.Mono.make () in
  let wall = Eio_mock.Clock.make () in
  let clock =
    Clock.make ~monotonic:mono ~wall ~jitter:(Random.State.make [| 12 |])
    |> fun clock -> Clock.with_jitter clock (fun () -> 0.)
  in
  (clock, mono, wall)

let advance mono milliseconds =
  Eio_mock.Clock.Mono.set_time mono
    (Mtime.add_span (Eio.Time.Mono.now mono) Mtime.Span.(milliseconds * ms)
    |> Option.get)

let settle () =
  for _ = 1 to 16 do
    Fiber.yield ()
  done

let retry_timing () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock, mono, _ = mock_clock () in
  let calls = ref 0 in
  let result =
    Fiber.fork_promise ~sw (fun () ->
        Retry.retry_with_backoff ~clock
          ~budget:
            Records.Retry_budget.
              { attempts = 3; initial_delay_ms = 100; max_delay_ms = 200 }
          ~accepts:(fun _ -> true)
          ~retry_after:(fun _ -> Some 80)
          (fun () ->
            incr calls;
            if !calls < 3 then Error "try again" else Ok "settled"))
  in
  settle ();
  check (!calls = 1) "first attempt runs immediately";
  advance mono 79;
  settle ();
  check (!calls = 1) "Retry-After floors equal jitter";
  advance mono 1;
  settle ();
  check (!calls = 2) "second attempt at the floor";
  advance mono 99;
  settle ();
  check (!calls = 2) "second jittered delay has not elapsed";
  advance mono 1;
  settle ();
  check (Promise.await_exn result = Ok "settled") "third attempt succeeds"

let resource_descriptor id name =
  Printf.sprintf
    {|{"@context":"https://schema.org/","@id":"%s","name":"%s","representations":[]}|}
    id name

(* A kept query's document, its values held to the Required table. *)
let persistence () =
  Eio_mock.Backend.run @@ fun () ->
  let clock, _, wall = mock_clock () in
  let storage = Testing.shared_storage () |> Testing.storage_context in
  let resources =
    Storage_persister.make ~storage ~key:"resource" ~clock Resource_id
      (Storage_persister.model Models.resource_descriptor)
  in
  let lists =
    Storage_persister.make ~storage ~key:"lists" ~clock Resource_id
      Storage_persister.(list string)
  in
  let kept persister =
    List.map
      (fun (id, _) -> Identifiers.Resource_id.to_string id)
      (Storage_persister.load persister)
  in
  let one = resource_descriptor "res-1" "One" in
  let stored key entries version =
    Storage.set storage key
      (Printf.sprintf {|{"version":%s,"entries":[%s]}|} version
         (String.concat "," entries))
  in
  stored "resource"
    [
      Printf.sprintf {|["res-1",%s,1000]|} one;
      {|["res-2",{"@context":"https://schema.org/","@id":"res-2","name":"Two"},2000]|};
    ]
    "1";
  check
    (kept resources = [ "res-1" ])
    "a value the JSON reads but the walk faults is skipped, its neighbour kept";
  stored "lists" [ {|["res-1",["a"],1]|}; {|["res-2",["a",3],1]|} ] "1";
  check
    (Storage_persister.load lists
    = [ (Result.get_ok (Identifiers.Resource_id.of_string "res-1"), [ "a" ]) ])
    "a list with one faulty item is skipped, its neighbour kept";
  stored "resource"
    [
      Printf.sprintf {|["not an id!",%s,1]|} one;
      Printf.sprintf {|["res-1",%s,1]|} one;
    ]
    "1";
  check (kept resources = [ "res-1" ]) "a key that does not read is skipped";
  stored "resource" [ Printf.sprintf {|["res-1",%s,1e3]|} one ] "1.0";
  check
    (kept resources = [ "res-1" ])
    "a number is its value, however it is written";
  List.iter
    (fun (entries, version, why) ->
      stored "resource" entries version;
      check (kept resources = []) why)
    [
      ([ Printf.sprintf {|["res-1",%s,1]|} one ], "2", "another version");
      ([ Printf.sprintf {|["res-1",%s,-1]|} one ], "1", "a stamp below 0");
      ([ Printf.sprintf {|["res-1",%s]|} one ], "1", "an entry of two items");
    ];
  Storage.set storage "resource" "{";
  check (kept resources = []) "text that is no JSON keeps nothing";
  let id text = Result.get_ok (Identifiers.Resource_id.of_string text) in
  let model text =
    Result.get_ok (Models.decode Models.resource_descriptor text)
  in
  let stamps () =
    match
      Yojson.Safe.from_string (Option.get (Storage.get storage "resource"))
    with
    | `Assoc [ _; ("entries", `List entries) ] ->
        List.map
          (function
            | `List [ `String key; _; `Int stamp ] -> (key, stamp)
            | _ -> Alcotest.fail "an entry is not a key, a value and a stamp")
          entries
    | _ -> Alcotest.fail "the document is not a version and its entries"
  in
  Eio_mock.Clock.set_time wall 1.;
  Storage_persister.save resources [ (id "res-1", model one) ];
  Eio_mock.Clock.set_time wall 2.;
  Storage_persister.save resources
    [
      (id "res-1", model one);
      (id "res-2", model (resource_descriptor "res-2" "Two"));
    ];
  check
    (stamps () = [ ("res-1", 1000); ("res-2", 2000) ])
    "an unchanged value keeps its stamp";
  let half id =
    model
      (resource_descriptor id
         (String.make (Client_timing.max_stored_bytes_count / 2) 'x'))
  in
  Eio_mock.Clock.set_time wall 3.;
  Storage_persister.save resources [ (id "res-1", half "res-1") ];
  Eio_mock.Clock.set_time wall 4.;
  Storage_persister.save resources
    [ (id "res-1", half "res-1"); (id "res-2", half "res-2") ];
  check
    (stamps () = [ ("res-2", 4000) ]
    && String.length (Option.get (Storage.get storage "resource"))
       <= Client_timing.max_stored_bytes_count)
    "a document too large loses the entries longest without a new value"

(* A schema whose value is a text or a number is held to what it states, not
   only to its kind. *)
let held_to_its_own_schema () =
  Eio_mock.Backend.run @@ fun () ->
  let clock, _, _ = mock_clock () in
  let storage = Testing.shared_storage () |> Testing.storage_context in
  let kept persister =
    List.map
      (fun (id, _) -> Identifiers.Resource_id.to_string id)
      (Storage_persister.load persister)
  in
  let made key value =
    Storage_persister.make ~storage ~key ~clock Resource_id value
  in
  Storage.set storage "held-token"
    {|{"version":1,"entries":[["res-good","token",5],["res-empty","",5]]}|};
  Storage.set storage "held-status"
    {|{"version":1,"entries":[["res-good",404,5],["res-low",99,5]]}|};
  check
    (kept (made "held-token" Storage_persister.string)
     = [ "res-good"; "res-empty" ]
    && kept (made "held-status" Storage_persister.int)
       = [ "res-good"; "res-low" ])
    "a text or an integer alone takes an empty token and a status below 100";
  check
    (kept (made "held-token" (Storage_persister.model Models.access_token))
    = [ "res-good" ])
    "an access token is at least one character";
  check
    (kept (made "held-status" (Storage_persister.model Models.http_status))
    = [ "res-good" ])
    "an HTTP status is at least 100"

let issuer_response =
  {|{"issuer":"https://issuer.example","authorization_endpoint":"https://issuer.example/auth","token_endpoint":"https://issuer.example/token"}|}

let service () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock, mono, _ = mock_clock () in
  let discoveries = ref 0 and grants = ref 0 in
  let refuse = ref false and lifetime = ref true in
  let http (request : OAuth.request) =
    match request.meth with
    | "GET" ->
        incr discoveries;
        (200, issuer_response)
    | "POST" ->
        incr grants;
        check
          (request.url = "https://issuer.example/token")
          "grant stays at the issuer";
        check
          (List.assoc "client_secret" request.form = "secret")
          "secret grant carries proof";
        Fiber.yield ();
        if !refuse then (400, {|{"error":"invalid_client"}|})
        else
          ( 200,
            Printf.sprintf {|{"access_token":"token-%d"%s}|} !grants
              (if !lifetime then {|,"expires_in":3600|} else "") )
    | _ -> assert false
  in
  let service =
    Service_token.make ~timing:Client_timing.transport_defaults ~clock ~http
      ~authority:"https://issuer.example" ~client_id:"service"
      ~proof:(Service_token.Secret "secret")
      ~jti:(fun () -> "id")
      ()
  in
  check (!discoveries = 0) "discovery is lazy";
  let requests =
    List.init 8 (fun _ ->
        Fiber.fork_promise ~sw (fun () -> Service_token.token service))
  in
  List.iter
    (fun request ->
      check
        (Promise.await_exn request = Ok "token-1")
        "concurrent callers share one grant")
    requests;
  check (!discoveries = 1 && !grants = 1) "one discovery and one grant";
  check
    (Service_token.authorization service = Ok "Bearer token-1")
    "authorization value";
  advance mono 3299000;
  check
    (Service_token.token service = Ok "token-1")
    "still cached before deadline";
  advance mono 1000;
  check
    (Service_token.token service = Ok "token-2")
    "refresh at monotonic deadline";
  refuse := true;
  check
    (Result.is_error (Service_token.renew service ~refused:"token-2"))
    "issuer refusal returned";
  refuse := false;
  check
    (Service_token.token service = Ok "token-4" && !discoveries = 1)
    "failed renewal evicts token and keeps discovery";
  lifetime := false;
  check
    (Service_token.renew service ~refused:"token-4" = Ok "token-5")
    "forced renewal";
  check
    (Service_token.token service = Ok "token-6")
    "grant without lifetime is not cached";
  Service_token.dispose service;
  check
    (Result.is_error (Service_token.token service))
    "disposed token cannot acquire"

(* An exchange that raises leaves the token usable: what it raised reaches
   the caller, and the next call is made. *)
let service_raise () =
  Eio_mock.Backend.run @@ fun () ->
  let clock, _, _ = mock_clock () in
  let grants = ref 0 in
  let http (request : OAuth.request) =
    match request.meth with
    | "GET" -> (200, issuer_response)
    | "POST" ->
        incr grants;
        if !grants = 1 then failwith "the connection dropped"
        else (200, {|{"access_token":"token-2","expires_in":3600}|})
    | _ -> assert false
  in
  let service =
    Service_token.make ~timing:Client_timing.transport_defaults ~clock ~http
      ~authority:"https://issuer.example" ~client_id:"service"
      ~proof:(Service_token.Secret "secret")
      ~jti:(fun () -> "id")
      ()
  in
  Alcotest.check_raises "the raise reaches the caller"
    (Failure "the connection dropped") (fun () ->
      ignore (Service_token.token service));
  check (Service_token.token service = Ok "token-2") "the next call is made";
  Service_token.dispose service

(* A change that raises as a shared storage updates leaves the storage
   usable: what it raised reaches the caller, the value is as it was, and the
   next update is made, in every context of it. *)
let shared_storage_raise () =
  Eio_mock.Backend.run @@ fun () ->
  let shared = Testing.shared_storage () in
  let a = Testing.storage_context shared
  and b = Testing.storage_context shared in
  Storage.set a "key" "kept";
  Alcotest.check_raises "the raise reaches the caller" (Failure "refused")
    (fun () -> Storage.update a "key" (fun _ -> failwith "refused"));
  check (Storage.get b "key" = Some "kept") "the value is as it was";
  Storage.set b "key" "next";
  check (Storage.get a "key" = Some "next") "the next update is made"

let redirect () =
  Eio_mock.Backend.run @@ fun () ->
  let clock, _, _ = mock_clock () in
  let module R = Redirect_sign_in in
  check
    (R.code_challenge "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"
    = "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM")
    "RFC 7636 S256 vector";
  let exchanges = ref 0 in
  let http (request : OAuth.request) =
    if request.meth = "GET" then (200, issuer_response)
    else (
      incr exchanges;
      check
        (List.assoc "code_verifier" request.form <> "")
        "restored verifier exchanged";
      (200, {|{"access_token":"access","refresh_token":"refresh"}|}))
  in
  let issuer =
    OAuth.discover ~clock ~timing:Client_timing.transport_defaults http
      ~issuer:"https://issuer.example"
    |> Result.get_ok
  in
  let did = Result.get_ok (Identifiers.Kb_did.of_string "did:web:kb.example") in
  let pending =
    R.begin_authorization ~issuer
      ~random:(fun length -> String.make length 'A')
      {
        redirect_uri = "http://localhost/callback";
        target =
          Models.decode Models.http_endpoint
            {|{"kind":"http","host":"localhost","port":4010,"protocol":"http"}|}
          |> Result.get_ok;
        kb_id = Some "kb";
        expected_did = Some did;
        expected_name = None;
      }
  in
  let state =
    Uri.get_query_param (Uri.of_string (R.url pending)) "state" |> Option.get
  in
  let shared = Testing.shared_storage () in
  let a = Testing.storage_context shared
  and b = Testing.storage_context shared in
  R.keep a pending;
  let restored = R.take b |> Option.get in
  check
    (restored.kb_id = Some "kb"
    && Option.equal Identifiers.Kb_did.equal restored.expected_did (Some did))
    "shared pending fields round trip";
  check (R.take a = None) "pending record taken once across contexts";
  check
    (Result.is_error
       (R.complete_authorization ~clock ~timing:Client_timing.transport_defaults
          http restored
          ~callback:
            ("http://localhost/callback?state=" ^ state ^ "&state=" ^ state
           ^ "&code=one")))
    "ambiguous state refused before exchange";
  check (!exchanges = 0) "rejected callback did not spend its code";
  let callback = "http://localhost/callback?state=" ^ state ^ "&code=one" in
  check
    (Result.is_ok
       (R.complete_authorization ~clock ~timing:Client_timing.transport_defaults
          http restored ~callback))
    "restored callback completes";
  check (!exchanges = 1) "issuer rediscovery not required"

let testing () =
  Eio_mock.Backend.run_full @@ fun env ->
  let clock =
    Clock.make
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~wall:(Eio.Stdenv.clock env)
      ~jitter:(Random.State.make [| 2 |])
  in
  let setup schedule run =
    Switch.run @@ fun sw ->
    let transport =
      Testing.transport ~sw ~clock ~schedule ~respond:(fun ~channel:_ _ ->
          Some
            ( "browse:entity-types-result",
              `Assoc [ ("response", `Assoc [ ("entityTypes", `List []) ]) ] ))
    in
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
        ~client_id:"testing"
        ~key:(fun () ->
          incr serial;
          string_of_int !serial)
        ~gateway:Unread_gateway.address ~call:(Testing.call transport)
        ~global:Bus_registry.bridged_channels ~on_event:ignore ()
    in
    let outcome, resolve = Promise.create () in
    let request () =
      let result =
        try
          Client.request client ~timeout_ms:20
            Bus_registry.Operations.browse_entity_types_requested
            (Result.get_ok
               (Bus_registry.decode
                  (Bus_registry.request
                     Bus_registry.Operations.browse_entity_types_requested)
                  "{}"))
        with Http_wire.Failed _ -> Error Subscription.Timeout
      in
      Promise.resolve resolve result
    in
    let output () =
      match Promise.await outcome with
      | Ok (Subscription.Result _) | Error Subscription.Timeout -> ()
      | _ -> failwith "unexpected scripted response"
    in
    Fun.protect
      ~finally:(fun () ->
        Client.close client;
        Client.await_closed client;
        Session.close session)
      (fun () ->
        run
          {
            Testing.outputs = [ output ];
            settlements = [ request ];
            requests = (fun () -> Testing.request_log transport);
          })
  in
  Testing.assert_liveness_axioms
    {
      clock;
      timeout_ms = 30;
      retry_budget = 2;
      schedules =
        [
          [ Deliver ];
          [ Drop_reply ];
          [ Delay 2 ];
          [ Duplicate_reply ];
          [ Reject_emit ];
        ];
      setup;
    };
  let broken =
    try
      Testing.assert_liveness_axioms
        {
          clock;
          timeout_ms = 1;
          retry_budget = 0;
          schedules = [ [ Drop_reply ] ];
          setup =
            (fun _ run ->
              run
                {
                  outputs = [ Fiber.await_cancel ];
                  settlements = [];
                  requests = (fun () -> []);
                });
        };
      false
    with Failure _ -> true
  in
  check broken "silent output violates L1";
  let random = Random.State.make [| 9 |] in
  let drawn = ref [] in
  for _ = 1 to 20 do
    let operations = Testing.delivery_ops random ~max_length:8 in
    drawn := operations @ !drawn;
    check
      (List.length operations <= 8 && List.mem Testing.Write operations)
      "generated delivery schedule";
    let schedule = Testing.fault_schedules random in
    check
      (schedule <> [] && List.length schedule <= 8)
      "generated fault schedule"
  done;
  let steps = List.sort_uniq compare !drawn in
  check
    (List.mem Testing.Transition steps
    && List.length
         (List.sort_uniq compare (List.map Testing.delivery_op_name steps))
       = List.length steps)
    "every step drawn, each by its own word";
  let setup ~duplicate run =
    let events = ref [] in
    run
      {
        Testing.write =
          (fun id ->
            events := !events @ if duplicate then [ id; id ] else [ id ]);
        transition = ignore;
        delivered = (fun () -> !events);
      }
  in
  Testing.assert_exactly_once_delivery
    [ Write; Transition; Write ]
    (setup ~duplicate:false);
  let duplicate =
    try
      Testing.assert_exactly_once_delivery
        [ Write; Transition; Write ]
        (setup ~duplicate:true);
      false
    with Failure _ -> true
  in
  check duplicate "duplicate output violates L3"

let real_delivery () =
  Eio_mock.Backend.run_full @@ fun env ->
  Switch.run @@ fun sw ->
  let clock =
    Clock.make
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~wall:(Eio.Stdenv.clock env)
      ~jitter:(Random.State.make [| 2 |])
  in
  let transport =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel:_ _ ->
        None)
  in
  let shared = Testing.shared_storage () in
  let storage = Testing.storage_context shared in
  let persistence =
    { Storage_persister.storage; kb_id = "kb"; person_key = "person" }
  in
  let query_key = ("entityTypes", None, None) in
  Storage_persister.save
    (Storage_persister.make ~storage
       ~key:(Storage_persister.cache_key persistence "entityTypes")
       ~clock Whole
       Storage_persister.(list string))
    [ ((), [ "Person" ]) ];
  let scripted = Testing.scripted_sessions () in
  Testing.queue_renewal scripted (Session.Renewed "second");
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "initial") ~renew:(Testing.renew scripted) ()
  in
  let seen = ref [] in
  let events = Eio.Stream.create 32 in
  let serial = ref 0 in
  let on_event = function
    | Ok (Wire_stream.Frame { id = Some id; route; _ })
      when route.channel = "beckon:focus" ->
        seen := !seen @ [ id ];
        Eio.Stream.add events id
    | _ -> ()
  in
  let content ~meth:_ ~path ~query:_ ~headers:_ ~body:_ =
    if path <> "/api/users/me" then (404, [], Eio.Flow.string_source "{}")
    else
      ( 200,
        [],
        Eio.Flow.string_source
          {|{"did":"did:web:kb.example:users:tester","email":null,"name":"Tester","image":null,"domain":"kb.example"}|}
      )
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults ~sw ~clock
      ~session ~client_id:"test" ~persistence
      ~transport_timing:
        { Client_timing.transport_defaults with reconnect_ms = 1 }
      ~key:(fun () ->
        incr serial;
        string_of_int !serial)
      ~gateway:Unread_gateway.address
      ~call:(Testing.call ~content transport)
      ~global:Bus_registry.bridged_channels ~on_event ()
  in
  let kb =
    Models.decode Models.knowledge_base
      {|{"id":"kb","label":"Test","did":"did:web:kb.example","endpoint":{"kind":"http","host":"localhost","port":4010,"protocol":"http"}}|}
    |> Result.get_ok
  in
  let test = Testing.create_test_session { client; id = "kb" } in
  Testing.queue_session scripted "kb" (fun _ ->
      let description =
        Models.decode Models.kb_description
          {|{"name":"Test","domain":"kb.example"}|}
        |> Result.get_ok
      in
      Ok
        ( test.session,
          {
            Records.Connection_identity.did =
              Result.get_ok (Identifiers.Kb_did.of_string "did:web:kb.example");
            description;
          } ));
  let factory = Testing.factory scripted in
  let signals = State_units.Session_signals.make () in
  check
    (Result.is_ok (factory { kb; storage; signals }))
    "scripted factory builds a session";
  check
    (Result.is_error (factory { kb; storage; signals }))
    "unscripted factory input fails";
  let bus = Client.subscription client in
  let rec await_open () =
    match Subscription.state bus with
    | Xynolog.Enums.Connection_state.Open -> ()
    | Xynolog.Enums.Connection_state.Closed -> failwith "test bus closed"
    | from ->
        ignore (Subscription.await_state_change bus ~from);
        await_open ()
  in
  let checked_run () =
    State_units.Session.ready test.session;
    check
      (Option.is_some (State_value.get (State_units.Session.user test.session)))
      "test session confirms identity";
    check
      (State_units.Session.refresh test.session ~refused:"initial" ()
      = Some "second")
      "scripted renewal";
    let restored = ref None in
    let release =
      Client.observe
        (Client.query client query_key Result.ok)
        ~on_state:(fun state -> if !restored = None then restored := Some state)
        ~on_close:ignore
    in
    check
      (!restored
      = Some (Records.Cache_state.Ready { value = `List [ `String "Person" ] })
      )
      "public query starts with persisted value";
    release ();
    List.iter
      (fun key ->
        check
          (match Client.query client key Result.ok with
          | exception Invalid_argument _ -> true
          | _ -> false)
          "a key no live query asks is refused where the query is made")
      [ ("noSuchQuery", None, None); ("annotations", Some "not an id", None) ];
    await_open ();
    let send id =
      Testing.deliver transport ~id "beckon:focus"
        (`Assoc
           [
             ("resourceId", `String "res-1"); ("annotationId", `String "ann-1");
           ])
    in
    Testing.assert_exactly_once_delivery [ Write; Transition; Write ]
      (fun run ->
        run
          {
            write =
              (fun id ->
                send id;
                check (Eio.Stream.take events = id) "received expected frame");
            transition =
              (fun () ->
                Testing.disconnect transport;
                ignore (Subscription.await_state_change bus ~from:Open);
                await_open ();
                List.iter send !seen);
            delivered = (fun () -> !seen);
          })
  in
  Fun.protect
    ~finally:(fun () ->
      State_units.Session_signals.dispose signals;
      Client.close client;
      test.close ();
      Client.await_closed client)
    checked_run

let test_annotation =
  Yojson.Safe.from_string
    {|{"@context":"http://www.w3.org/ns/anno.jsonld","type":"Annotation","id":"ann-1","motivation":"highlighting","target":"res-1","created":"2026-01-01T00:00:00Z"}|}

(* The annotation a live query gives for [value]. *)
let read_annotation value =
  Records.Annotation.of_model
    (Result.get_ok
       (Models.decode Models.annotation (Yojson.Safe.to_string value)))

(* A positioned event on res-1 that carries [annotation], checked against its
   channel's schema. *)
let annotation_event channel ~sequence ~payload annotation =
  let event =
    `Assoc
      [
        ("id", `String ("event-" ^ string_of_int sequence));
        ("type", `String (Bus_registry.name channel));
        ("timestamp", `String "2026-01-01T00:00:00Z");
        ("userId", `String "did:web:kb.example:users:tester");
        ("resourceId", `String "res-1");
        ("version", `Int 1);
        ("metadata", `Assoc [ ("sequenceNumber", `Int sequence) ]);
        ( "agent",
          `Assoc
            [
              ("@type", `String "Person");
              ("@id", `String "did:web:kb.example:users:tester");
            ] );
        ("payload", payload);
        ("annotation", annotation);
      ]
  in
  check
    (Result.is_ok
       (Bus_registry.decode_received channel (Yojson.Safe.to_string event)))
    "positioned test event is valid";
  event

let annotations_body listed =
  Eio.Flow.string_source
    (Yojson.Safe.to_string
       (`Assoc
          [
            ("annotations", `List listed); ("total", `Int (List.length listed));
          ]))

let kept_persistence storage =
  { Storage_persister.storage; kb_id = "kb"; person_key = "person" }

(* The annotations kept of a resource, as the document under the query's key
   keeps them. *)
let kept_annotations ~clock (persistence : Storage_persister.persistence) id =
  Storage_persister.load
    (Storage_persister.make ~storage:persistence.storage
       ~key:(Storage_persister.cache_key persistence "annotations")
       ~clock Resource_id
       (Storage_persister.model Models.get_annotations_response))
  |> List.assoc_opt (Result.get_ok (Identifiers.Resource_id.of_string id))
  |> Option.map (fun response ->
      J.member "annotations" (Yojson.Safe.from_string (Models.encode response)))

(* Where the stream was, as kept under the knowledge base's key. *)
let kept_places (persistence : Storage_persister.persistence) =
  match
    Storage.get persistence.storage
      (Storage_persister.last_event_id_key persistence)
  with
  | None -> []
  | Some text ->
      List.map
        (fun (scope, id) -> (scope, J.to_string id))
        (J.to_assoc (Yojson.Safe.from_string text))

let kept_client ~sw ~clock ~persistence ~content ~global =
  let transport =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel:_ _ ->
        None)
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "test")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"test"
      ~key:(fun () -> "key")
      ~gateway:Unread_gateway.address
      ~call:(Testing.call ~content transport)
      ~persistence
      ~global:(Bus_registry.bridged_channels @ global)
      ~on_event:ignore ()
  in
  (transport, session, client)

let replay_persistence () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock, mono, _ = mock_clock () in
  let storage = Testing.shared_storage () |> Testing.storage_context in
  let persistence = kept_persistence storage in
  let annotations = ref [] in
  let asks = ref 0 in
  let answered, answer = Promise.create () in
  let content ~meth:_ ~path ~query:_ ~headers:_ ~body:_ =
    match path with
    | "/resources/res-1/annotations" ->
        incr asks;
        (* The first ask is answered at once; the event's refetch waits for
           the test. *)
        if !asks > 1 then Promise.await answered;
        (200, [], annotations_body !annotations)
    | "/resources/res-2/annotations" -> (200, [], annotations_body [])
    | _ -> Alcotest.fail ("fetches an unexpected path " ^ path)
  in
  let transport, session, client =
    kept_client ~sw ~clock ~persistence ~content
      ~global:[ Bus_registry.Channel Bus_registry.Channels.mark_added ]
  in
  let id = Identifiers.Resource_id.of_string "res-1" |> Result.get_ok in
  let other = Identifiers.Resource_id.of_string "res-2" |> Result.get_ok in
  let query = Client.Browse.annotations client id in
  let release = Client.observe query ~on_state:ignore ~on_close:ignore in
  Fun.protect
    ~finally:(fun () ->
      release ();
      Client.close client;
      Client.await_closed client;
      Session.close session)
    (fun () ->
      settle ();
      advance mono 50;
      settle ();
      check
        (kept_annotations ~clock persistence "res-1" = Some (`List []))
        "initial cache saved";
      let annotation = test_annotation in
      let payload =
        annotation_event Bus_registry.Channels.mark_added ~sequence:1
          ~payload:(`Assoc [ ("annotation", annotation) ])
          annotation
      in
      annotations := [ annotation ];
      Testing.deliver transport ~id:"p-res-1-1" ~scope:"res-1" "mark:added"
        payload;
      settle ();
      check
        (Client.fresh (Client.Browse.annotations client other) = Ok [])
        "another kept query is read while the refetch is in flight";
      advance mono 50;
      settle ();
      check
        (kept_annotations ~clock persistence "res-2" = Some (`List []))
        "a kept query saved while the refetch was in flight";
      check
        (kept_places persistence = [])
        "a save during the event's refetch wrote its place";
      let refetched = Fiber.fork_promise ~sw (fun () -> Client.fresh query) in
      Promise.resolve answer ();
      check
        (Promise.await_exn refetched = Ok [ read_annotation annotation ])
        "the refetch's value is seen through fresh";
      advance mono 50;
      settle ();
      check
        (kept_annotations ~clock persistence "res-1"
        = Some (`List [ annotation ]))
        "event value persisted";
      check
        (kept_places persistence = [ ("res-1", "p-res-1-1") ])
        "position and value committed together")

(* A place is noted only once its event's handlers have taken it: a handler
   that yields lets the debounced save run between them. *)
let place_after_handlers () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock, mono, _ = mock_clock () in
  let storage = Testing.shared_storage () |> Testing.storage_context in
  let persistence = kept_persistence storage in
  let annotation = test_annotation in
  let updated =
    `Assoc
      (J.to_assoc annotation @ [ ("modified", `String "2026-01-02T00:00:00Z") ])
  in
  let content ~meth:_ ~path ~query:_ ~headers:_ ~body:_ =
    check (path = "/resources/res-1/annotations") "fetches annotation list";
    (200, [], annotations_body [ annotation ])
  in
  let transport, session, client =
    kept_client ~sw ~clock ~persistence ~content
      ~global:[ Bus_registry.Channel Bus_registry.Channels.mark_body_updated ]
  in
  let suspended, suspend = Promise.create () in
  let resumed, resume = Promise.create () in
  let id = Identifiers.Resource_id.of_string "res-1" |> Result.get_ok in
  let release =
    Client.observe
      (Client.Browse.annotations client id)
      ~on_state:(function
        | Records.Cache_state.Ready { value = [ value ] }
          when value = read_annotation updated ->
            Promise.resolve suspend ();
            Promise.await resumed
        | _ -> ())
      ~on_close:ignore
  in
  Fun.protect
    ~finally:(fun () ->
      release ();
      Client.close client;
      Client.await_closed client;
      Session.close session)
    (fun () ->
      settle ();
      let payload =
        annotation_event Bus_registry.Channels.mark_body_updated ~sequence:2
          ~payload:
            (`Assoc
               [ ("annotationId", `String "ann-1"); ("operations", `List []) ])
          updated
      in
      Testing.deliver transport ~id:"p-res-1-2" ~scope:"res-1"
        "mark:body-updated" payload;
      Promise.await suspended;
      advance mono 50;
      settle ();
      check
        (kept_annotations ~clock persistence "res-1" = Some (`List [ updated ]))
        "the event's write was saved while its handler waited";
      check
        (kept_places persistence = [])
        "a save while the event's handlers ran wrote its place";
      Promise.resolve resume ();
      settle ();
      check
        (Subscription.positions (Client.subscription client)
        = [ ("res-1", "p-res-1-2") ])
        "the place was not noted once the handlers had run")

(* CACHE-SEMANTICS B20: a key that holds a value is refreshed whether or not
   anyone observes it. *)
let unobserved_refresh () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock, _, _ = mock_clock () in
  let loads = ref 0 in
  let query =
    Live_query.make
      ~window_ms:Client_timing.client_defaults.invalidation_window_ms ~sw ~clock
      ~load:(fun _ ->
        incr loads;
        Ok (`Int !loads))
      ~hold:(fun _ () -> ())
      ()
  in
  let key = ("annotations", Some "res-1", None) in
  Fun.protect
    ~finally:(fun () -> Live_query.close query)
    (fun () ->
      check (Live_query.fresh query key = Ok (`Int 1)) "the key is read once";
      Live_query.refetch query ~on:"mark:added"
        ~payload:(Some (`Assoc [ ("resourceId", `String "res-1") ]));
      settle ();
      check
        (Live_query.get query key = Some (`Int 2))
        "an event left stale a value no one observes")

(* An event about a resource reaches each page held of what refers to it, and
   no other resource's. *)
let pages_refresh () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock, _, _ = mock_clock () in
  let asked = ref [] in
  let query =
    Live_query.make
      ~window_ms:Client_timing.client_defaults.invalidation_window_ms ~sw ~clock
      ~load:(fun key ->
        asked := key :: !asked;
        Ok (`Int (List.length !asked)))
      ~hold:(fun _ () -> ())
      ()
  in
  let page resource filters = ("referencedBy", Some resource, Some filters) in
  let first = page "res-1" "{}" in
  let further = page "res-1" {|{"offset":50}|} in
  Fun.protect
    ~finally:(fun () -> Live_query.close query)
    (fun () ->
      List.iter
        (fun key -> ignore (Live_query.fresh query key))
        [ first; further; page "res-2" "{}" ];
      asked := [];
      Live_query.refetch query ~on:"bus:resume-gap"
        ~payload:(Some (`Assoc [ ("scope", `String "res-1") ]));
      settle ();
      check
        (List.sort compare !asked = List.sort compare [ first; further ])
        "a gap did not ask again for each page of its resource alone")

(* session/stored.json, lastEventIdKeyPrefix: a place waits while any kept
   key has a fetch in flight, not only the keys of its own scope; a fetch of a
   query no one keeps holds nothing back. *)
let replay_waits_for_every_key () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock, _, _ = mock_clock () in
  let answered, answer = Promise.create () in
  let listed : Yojson.Safe.t = `List [] in
  let query =
    Live_query.make
      ~window_ms:Client_timing.client_defaults.invalidation_window_ms ~sw ~clock
      ~load:(fun (_, resource, _) ->
        if resource = Some "res-2" then Promise.await answered;
        Ok listed)
      ~hold:(fun _ () -> ())
      ()
  in
  let own = ("annotations", Some "res-1", None) in
  let other = ("annotations", Some "res-2", None) in
  let kept name = name = "annotations" in
  Fun.protect
    ~finally:(fun () -> Live_query.close query)
    (fun () ->
      check (Live_query.fresh query own = Ok listed) "the scope's key is read";
      let read =
        Fiber.fork_promise ~sw (fun () -> Live_query.fresh query other)
      in
      settle ();
      check
        (not (Live_query.quiet query ~kept))
        "a place was ready while another scope's key was fetching";
      check
        (Live_query.quiet query ~kept:(fun _ -> false))
        "a fetch of a query no one keeps held a place back";
      Promise.resolve answer ();
      check (Promise.await_exn read = Ok listed) "the other key is read";
      check
        (Live_query.quiet query ~kept)
        "a place stayed held back once every key had settled")

(* A query on one key whose every ask waits for the test to answer it, with
   the states one observer saw and the saves the query made. *)
type asked = {
  query : (unit, int) Live_query.t;
  asks : (int, Request_failure.t) result Promise.u Queue.t;
  states : int Records.Cache_state.t list ref;
  saves : int option list ref;
}

let asked_query ~restored ~sw ~clock =
  let asks = Queue.create () in
  let saves = ref [] in
  let query =
    Live_query.make
      ~window_ms:Client_timing.client_defaults.invalidation_window_ms ~sw ~clock
      ~load:(fun () ->
        let reply, answer = Promise.create () in
        Queue.add answer asks;
        Promise.await reply)
      ~restore:(fun () -> restored)
      ~save:(fun () value -> saves := value :: !saves)
      ~hold:(fun () () -> ())
      ()
  in
  { query; asks; states = ref []; saves }

let watched asked =
  Live_query.observe asked.query ()
    ~on_state:(fun state -> asked.states := state :: !(asked.states))
    ~on_close:ignore

(* An ask that had no answer within its timeout. *)
let timed_out = Request_outcome.of_error Subscription.Timeout

let answer asked reply =
  Promise.resolve (Queue.take asked.asks) reply;
  settle ()

(* What a step changed: the states the observer saw and the saves made. *)
let quiet asked step =
  let states = List.length !(asked.states) in
  let saves = List.length !(asked.saves) in
  step ();
  List.length !(asked.states) = states && List.length !(asked.saves) = saves

let with_asked ?restored body =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock, _, _ = mock_clock () in
  let asked = asked_query ~restored ~sw ~clock in
  Fun.protect
    ~finally:(fun () -> Live_query.close asked.query)
    (fun () -> body sw asked)

(* F0 asked by a read and joined by an observer, then F1 asked by an
   invalidation in its place (B9). The body is given the read. *)
let with_replaced body =
  with_asked (fun sw asked ->
      let older =
        Fiber.fork_promise ~sw (fun () -> Live_query.fresh asked.query ())
      in
      let release = watched asked in
      Live_query.invalidate asked.query ();
      settle ();
      check (Queue.length asked.asks = 2) "an invalidation did not ask again";
      Fun.protect ~finally:release (fun () -> body asked older))

(* CACHE-SEMANTICS B9: only a key's current fetch writes. *)
let replaced_newer_first () =
  with_replaced (fun asked older ->
      let f0 = Queue.take asked.asks in
      answer asked (Ok 1);
      check
        (Live_query.get asked.query () = Some 1)
        "the current fetch's reply was not stored";
      check
        (quiet asked (fun () ->
             Promise.resolve f0 (Ok 0);
             settle ()))
        "a replaced fetch's later reply emitted or saved";
      check
        (Promise.await_exn older = Ok 0)
        "a replaced fetch did not answer its own read";
      check
        (Live_query.get asked.query () = Some 1)
        "a replaced fetch's later reply was stored")

let replaced_older_first () =
  with_replaced (fun asked older ->
      check
        (quiet asked (fun () -> answer asked (Ok 0)))
        "a replaced fetch's earlier reply emitted or saved";
      check
        (Promise.await_exn older = Ok 0)
        "a replaced fetch did not answer its own read";
      check
        (Live_query.get asked.query () = None)
        "a replaced fetch's earlier reply was stored";
      answer asked (Ok 1);
      check
        (Live_query.get asked.query () = Some 1)
        "the current fetch's reply was not stored")

(* CACHE-SEMANTICS B17: a key is in flight while its current fetch is. *)
let replaced_in_flight () =
  with_replaced (fun asked _ ->
      let f0 = Queue.take asked.asks in
      check
        (Live_query.in_flight asked.query)
        "a key read at rest while its current fetch was unanswered";
      answer asked (Ok 1);
      check
        (not (Live_query.in_flight asked.query))
        "a replaced fetch still counted as in flight";
      Promise.resolve f0 (Ok 0);
      settle ())

(* CACHE-SEMANTICS B13a: a removal lets go of the fetch in flight. *)
let removal_lets_go () =
  with_asked (fun sw asked ->
      let older =
        Fiber.fork_promise ~sw (fun () -> Live_query.fresh asked.query ())
      in
      let release = watched asked in
      Fun.protect ~finally:release (fun () ->
          let gone : Request_failure.t =
            {
              code = `Bus_request Error_codes.Bus_request.Not_found;
              message = "The entity is gone.";
              status = None;
              cause = None;
            }
          in
          Live_query.remove asked.query () gone;
          check
            (quiet asked (fun () -> answer asked (Ok 0)))
            "a let-go fetch's reply emitted or saved";
          check
            (Promise.await_exn older = Ok 0)
            "a fetch a removal let go of did not answer its own read";
          check
            (match List.hd !(asked.states) with
            | Records.Cache_state.Failed { error } -> error == gone
            | Pending | Ready _ -> false)
            "a let-go fetch's reply undid the removal";
          check
            (Live_query.get asked.query () = None)
            "a let-go fetch's reply was stored"))

(* CACHE-SEMANTICS B13b: a set lets go of the fetch in flight and starts none. *)
let set_lets_go () =
  with_asked (fun sw asked ->
      let older =
        Fiber.fork_promise ~sw (fun () -> Live_query.fresh asked.query ())
      in
      let release = watched asked in
      Fun.protect ~finally:release (fun () ->
          Live_query.set asked.query () 5;
          check
            (List.hd !(asked.states) = Records.Cache_state.Ready { value = 5 })
            "a set was not shown";
          check
            (not (Live_query.in_flight asked.query))
            "a set left its key in flight";
          check
            (quiet asked (fun () -> answer asked (Ok 0)))
            "a let-go fetch's reply emitted or saved";
          check
            (Promise.await_exn older = Ok 0)
            "a fetch a set let go of did not answer its own read";
          check
            (Live_query.get asked.query () = Some 5)
            "a let-go fetch's reply overwrote a set";
          check (Queue.is_empty asked.asks) "a set asked again"))

(* CACHE-SEMANTICS B13b: a patch to a key whose first fetch is in flight rides
   on that fetch. *)
let patch_rides_first_fetch () =
  with_asked (fun sw asked ->
      let first =
        Fiber.fork_promise ~sw (fun () -> Live_query.fresh asked.query ())
      in
      let release = watched asked in
      Fun.protect ~finally:release (fun () ->
          check
            (quiet asked (fun () ->
                 Live_query.patch asked.query () (fun value -> value * 10)))
            "a patch to a key with no value emitted or saved";
          answer asked (Ok 3);
          check
            (Promise.await_exn first = Ok 30)
            "a first fetch's read did not get the patch kept with it";
          check
            (Live_query.get asked.query () = Some 30)
            "a first fetch stored its reply without its patch"))

(* CACHE-SEMANTICS B13b: patches apply at once and ride in the order made. *)
let patches_in_order () =
  with_asked (fun _ asked ->
      Live_query.set asked.query () 1;
      let release = watched asked in
      Fun.protect ~finally:release (fun () ->
          Live_query.invalidate asked.query ();
          settle ();
          Live_query.patch asked.query () (fun value -> value + 10);
          Live_query.patch asked.query () (fun value -> value * 2);
          check
            (Live_query.get asked.query () = Some 22)
            "patches were not applied at once, in order";
          answer asked (Ok 5);
          check
            (Live_query.get asked.query () = Some 30)
            "the reply did not carry the patches in order";
          check (Queue.is_empty asked.asks) "a patch asked again"))

(* CACHE-SEMANTICS B13b: the patches kept with a replaced fetch go with it. *)
let replaced_patches_go () =
  with_asked (fun _ asked ->
      Live_query.set asked.query () 1;
      let release = watched asked in
      Fun.protect ~finally:release (fun () ->
          Live_query.invalidate asked.query ();
          settle ();
          let f0 = Queue.take asked.asks in
          Live_query.patch asked.query () (fun value -> value + 10);
          Live_query.invalidate asked.query ();
          settle ();
          answer asked (Ok 5);
          check
            (Live_query.get asked.query () = Some 5)
            "a replaced fetch's patch reached its successor";
          check
            (quiet asked (fun () ->
                 Promise.resolve f0 (Ok 7);
                 settle ()))
            "a replaced fetch's reply emitted or saved";
          check
            (Live_query.get asked.query () = Some 5)
            "a replaced fetch's reply was stored"))

(* CACHE-SEMANTICS B13b, B20: a patch to a key holding neither a value nor a
   fetch does nothing. *)
let patch_unheld () =
  with_asked (fun _ asked ->
      check
        (quiet asked (fun () ->
             Live_query.patch asked.query () (fun value -> value + 1)))
        "a patch to an unheld key emitted or saved";
      check
        (not (Live_query.known asked.query ()))
        "a patch made an unheld key known";
      check (Queue.is_empty asked.asks) "a patch asked for an unheld key")

(* CACHE-SEMANTICS B14: a fetch that was let go of is not asked again when it
   fails, and its failure fails nothing. *)
let let_go_failure () =
  with_asked (fun _ asked ->
      let release = watched asked in
      Fun.protect ~finally:release (fun () ->
          settle ();
          Live_query.set asked.query () 5;
          check
            (quiet asked (fun () -> answer asked (Error timed_out)))
            "a let-go fetch's failure emitted or saved";
          check
            (Queue.is_empty asked.asks)
            "a let-go fetch's failure was asked again";
          check
            (Live_query.get asked.query () = Some 5)
            "a let-go fetch's failure moved its key"))

(* CACHE-SEMANTICS B13b: the patches kept with an ask that fails go with it; the
   retry is asked after their events. *)
let failed_ask_patches_go () =
  with_asked (fun _ asked ->
      Live_query.set asked.query () 1;
      let release = watched asked in
      Fun.protect ~finally:release (fun () ->
          Live_query.invalidate asked.query ();
          settle ();
          Live_query.patch asked.query () (fun value -> value + 10);
          answer asked (Error timed_out);
          check
            (Queue.length asked.asks = 1)
            "a failed ask was not asked once more";
          answer asked (Ok 5);
          check
            (Live_query.get asked.query () = Some 5)
            "a failed ask's patch reached its retry"))

(* CACHE-SEMANTICS B18: a patch leaves a restored value's mark, so its first
   observation still revalidates it. The patch is made while the observer is
   first shown the restored value, before that observation asks. *)
let patch_keeps_restored_mark () =
  with_asked ~restored:1 (fun _ asked ->
      let patched = ref false in
      let release =
        Live_query.observe asked.query ()
          ~on_state:(fun state ->
            asked.states := state :: !(asked.states);
            if not !patched then (
              patched := true;
              Live_query.patch asked.query () (fun value -> value + 10)))
          ~on_close:ignore
      in
      Fun.protect ~finally:release (fun () ->
          settle ();
          check
            (Live_query.get asked.query () = Some 11)
            "a patch was not applied to a restored value";
          check
            (List.mem (Some 11) !(asked.saves))
            "a patch to a restored value owed no save";
          check
            (Queue.length asked.asks = 1)
            "a patched restored value was not revalidated";
          answer asked (Ok 2);
          check
            (Live_query.get asked.query () = Some 2)
            "the revalidation's reply was not stored"))

(* CACHE-SEMANTICS B13b: an annotation an event carries is written into its
   resource's list in place of the one with its id, or at the end, and rides on
   the list's fetch in flight. *)
let list_write_rides () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock, _, _ = mock_clock () in
  let asks = Queue.create () in
  let query =
    Live_query.make
      ~window_ms:Client_timing.client_defaults.invalidation_window_ms ~sw ~clock
      ~load:(fun _ ->
        let reply, answer = Promise.create () in
        Queue.add answer asks;
        Promise.await reply)
      ~hold:(fun _ () -> ())
      ()
  in
  let named id resource : Yojson.Safe.t =
    `Assoc [ ("id", `String id); ("target", `String resource) ]
  in
  let written resource annotation =
    Live_query.refetch query ~on:"mark:body-updated"
      ~payload:
        (Some
           (`Assoc
              [ ("resourceId", `String resource); ("annotation", annotation) ]))
  in
  let listing annotations : Yojson.Safe.t =
    `Assoc
      [
        ("annotations", `List annotations);
        ("total", `Int (List.length annotations));
      ]
  in
  let held = ("annotations", Some "res-1", None) in
  let fetching = ("annotations", Some "res-2", None) in
  Fun.protect
    ~finally:(fun () -> Live_query.close query)
    (fun () ->
      Live_query.set query held (listing [ named "ann-1" "res-1" ]);
      written "res-1" (named "ann-2" "res-1");
      let appended =
        `Assoc
          [
            ( "annotations",
              `List [ named "ann-1" "res-1"; named "ann-2" "res-1" ] );
            ("total", `Int 2);
          ]
      in
      check
        (Live_query.get query held = Some appended)
        "an annotation its list lacked was not written at the end, its total \
         one more";
      let replacing =
        `Assoc
          [
            ("id", `String "ann-1");
            ("target", `String "res-1");
            ("motivation", `String "commenting");
          ]
      in
      written "res-1" replacing;
      check
        (Live_query.get query held
        = Some
            (`Assoc
               [
                 ("annotations", `List [ replacing; named "ann-2" "res-1" ]);
                 ("total", `Int 2);
               ]))
        "an annotation its list held was not replaced where it is, its total \
         kept";
      let first =
        Fiber.fork_promise ~sw (fun () -> Live_query.fresh query fetching)
      in
      written "res-2" (named "ann-3" "res-2");
      Promise.resolve (Queue.take asks) (Ok (listing [ named "ann-4" "res-2" ]));
      settle ();
      let listed =
        `Assoc
          [
            ( "annotations",
              `List [ named "ann-4" "res-2"; named "ann-3" "res-2" ] );
            ("total", `Int 2);
          ]
      in
      check
        (Promise.await_exn first = Ok listed)
        "a list's first fetch did not carry the annotation written meanwhile";
      check
        (Live_query.get query fetching = Some listed)
        "a list stored its first fetch without the annotation written meanwhile";
      check (Queue.is_empty asks) "writing into a list asked again")

let observe_during_invalidation () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock, _, _ = mock_clock () in
  let reply, send_reply = Promise.create () in
  let ready, mark_ready = Promise.create () in
  let requests = ref 0 in
  let query =
    Live_query.make
      ~window_ms:Client_timing.client_defaults.invalidation_window_ms ~sw ~clock
      ~load:(fun () ->
        incr requests;
        Ok (Promise.await reply))
      ~hold:(fun () () -> ())
      ()
  in
  Live_query.invalidate query ();
  let release =
    Live_query.observe query ()
      ~on_state:(function
        | Pending ->
            Promise.resolve send_reply "value";
            Promise.await ready
        | Ready _ -> Promise.resolve mark_ready ()
        | Failed { error } -> Alcotest.fail error.message)
      ~on_close:ignore
  in
  let duplicate = !requests > 1 || Live_query.in_flight query in
  release ();
  Live_query.close query;
  Alcotest.(check bool) "observer started another fetch" false duplicate

(* A frame emitted through the testing kit's gateway is relayed as the gateway
   relays it: to the stream that hears its channel, in the trace its request
   was sent in. *)
let relayed_emit () =
  Eio_mock.Backend.run_full @@ fun env ->
  Switch.run @@ fun sw ->
  let clock =
    Clock.make
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~wall:(Eio.Stdenv.clock env)
      ~jitter:(Random.State.make [| 2 |])
  in
  let transport =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel:_ _ ->
        None)
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let relayed = Eio.Stream.create 1 in
  let on_event = function
    | Ok (Wire_stream.Frame { route; trace; _ })
      when route.channel = "beckon:focus" ->
        Eio.Stream.add relayed trace
    | _ -> ()
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"test"
      ~key:(fun () -> "key")
      ~gateway:Unread_gateway.address ~call:(Testing.call transport)
      ~global:[ Bus_registry.Channel Bus_registry.Channels.beckon_focus ]
      ~on_event ()
  in
  Fun.protect
    ~finally:(fun () ->
      Client.close client;
      Client.await_closed client;
      Session.close session)
    (fun () ->
      let bus = Client.subscription client in
      let rec await_open () =
        match Subscription.state bus with
        | Xynolog.Enums.Connection_state.Open -> ()
        | Xynolog.Enums.Connection_state.Closed -> failwith "test bus closed"
        | from ->
            ignore (Subscription.await_state_change bus ~from);
            await_open ()
      in
      await_open ();
      let sent_in =
        {
          Records.Trace_carrier.traceparent =
            "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01";
          tracestate = Some "congo=t61rcWkgMzE";
        }
      in
      ignore
        (Http_wire.emit (Client.http client) ~client_id:"test"
           ~trace:(Http_wire.Continuing sent_in)
           Bus_registry.Channels.beckon_focus
           {|{"resourceId":"res-1","annotationId":"ann-1"}|});
      check
        (Eio.Stream.take relayed = Some sent_in)
        "an emit is relayed in the trace it was sent in")

let () =
  Alcotest.run "OCaml completion"
    [
      ( "shared retry",
        [
          Alcotest.test_case "retry rules and headers" `Quick retry_rules;
          Alcotest.test_case "equal jitter and retry-after" `Quick retry_timing;
        ] );
      ( "persistence",
        [
          Alcotest.test_case "observe during invalidation" `Quick
            observe_during_invalidation;
          Alcotest.test_case "a kept query's document" `Quick persistence;
          Alcotest.test_case "a kept value is held to its own schema" `Quick
            held_to_its_own_schema;
          Alcotest.test_case "cache and replay position are co-written" `Quick
            replay_persistence;
          Alcotest.test_case "a place is noted once its handlers ran" `Quick
            place_after_handlers;
          Alcotest.test_case "an event refreshes an unobserved value" `Quick
            unobserved_refresh;
          Alcotest.test_case
            "an event refreshes each page of what refers to its resource" `Quick
            pages_refresh;
          Alcotest.test_case "a place waits for every kept key" `Quick
            replay_waits_for_every_key;
          Alcotest.test_case "B9 a replaced fetch's later reply is not stored"
            `Quick replaced_newer_first;
          Alcotest.test_case "B9 a replaced fetch's earlier reply is not stored"
            `Quick replaced_older_first;
          Alcotest.test_case "B17 only the current fetch is in flight" `Quick
            replaced_in_flight;
          Alcotest.test_case "B13a a removal lets go of the fetch in flight"
            `Quick removal_lets_go;
          Alcotest.test_case "B13b a set lets go of the fetch in flight" `Quick
            set_lets_go;
          Alcotest.test_case "B13b a patch rides on a first fetch" `Quick
            patch_rides_first_fetch;
          Alcotest.test_case "B13b patches ride in the order made" `Quick
            patches_in_order;
          Alcotest.test_case "B13b a replaced fetch's patches go with it" `Quick
            replaced_patches_go;
          Alcotest.test_case "B13b a patch to an unheld key does nothing" `Quick
            patch_unheld;
          Alcotest.test_case "B14 a let-go fetch's failure is not asked again"
            `Quick let_go_failure;
          Alcotest.test_case "B13b a failed ask's patches go with it" `Quick
            failed_ask_patches_go;
          Alcotest.test_case "B18 a patch keeps a restored value's mark" `Quick
            patch_keeps_restored_mark;
          Alcotest.test_case
            "B13b an event writes into a list and rides its fetch" `Quick
            list_write_rides;
        ] );
      ( "authorization",
        [
          Alcotest.test_case "service grants and expiry" `Quick service;
          Alcotest.test_case "a raising exchange leaves the token usable" `Quick
            service_raise;
          Alcotest.test_case "a raising change leaves a shared storage usable"
            `Quick shared_storage_raise;
          Alcotest.test_case "durable redirect" `Quick redirect;
        ] );
      ( "consumer testing",
        [
          Alcotest.test_case "liveness and negative controls" `Quick testing;
          Alcotest.test_case "real client reconnect and persisted query" `Quick
            real_delivery;
          Alcotest.test_case "an emit is relayed in the trace it was sent in"
            `Quick relayed_emit;
        ] );
    ]
