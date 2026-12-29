open Eio.Std
open Xynolog
module R = Registry
module J = Yojson.Safe.Util

let field name = function
  | `Assoc fields -> Option.value (List.assoc_opt name fields) ~default:`Null
  | _ -> `Null

let string name value = J.to_string (field name value)
let int name value = J.to_int (field name value)
let rows name value = J.to_list (field name value)
let text value = `String value

let decode schema value =
  Result.get_ok (Models.decode schema (Yojson.Safe.to_string value))

(* The target a registered knowledge base is: where it is, and what it is
   called. *)
let kb_target kb : Records.Kb_target.t =
  let registered = Records.Knowledge_base.of_model kb in
  {
    id = registered.id;
    label = registered.label;
    endpoint = registered.endpoint;
  }

module Registry_cases = Protocol_data.Session_registry_cases

let session_registry_cases =
  Protocol_data.session_registry_cases Protocol_root.root

module Gateway_cases = Protocol_data.Session_gateway_url_cases

let session_gateway_url_cases =
  Protocol_data.session_gateway_url_cases Protocol_root.root

module Clock_cases = Protocol_data.Client_clock_cases

let client_clock_cases = Protocol_data.client_clock_cases Protocol_root.root

module Timing = Protocol_data.Client_timing

let client_timing = Protocol_data.client_timing Protocol_root.root
let sdk_suite = Protocol_data.sdk_suite Protocol_root.root

(* The case [name] of the corpus's [suite]. *)
let corpus_case suite name =
  match
    List.find_opt
      (fun (case : Protocol_data.corpus_case) -> case.name = name)
      suite
  with
  | Some case -> case.json
  | None -> Alcotest.failf "the corpus has no case %s" name

(* Shared origin and ordering rows from session/registry-cases.json. *)
let shared () =
  List.iter
    (fun (row : Registry_cases.cases_item) ->
      let read value = decode Models.kb_endpoint value in
      Alcotest.(check bool)
        row.why row.same_place
        (R.same_place (read row.one) (read row.other)))
    session_registry_cases.cases;
  List.iter
    (fun (row : Registry_cases.open_resource_order_item) ->
      let open_resource value =
        Records.Open_resource.of_model (decode Models.open_resource value)
      in
      let shown = R.sort_open_resources (List.map open_resource row.open_) in
      Alcotest.(check (list string))
        row.why row.shown
        (List.map (fun (tab : Records.Open_resource.t) -> tab.id) shown))
    session_registry_cases.open_resource_order

(* Shared endpoint rows from session/gateway-url-cases.json. *)
let gateway_urls () =
  List.iter
    (fun (row : Gateway_cases.cases_item) ->
      Alcotest.(check (option string))
        row.why row.origin
        (Host_name.gateway_url (decode Models.http_endpoint row.endpoint)))
    session_gateway_url_cases.cases

(* A token issued now, by [clock]'s wall clock, that lives [lifetime] seconds,
   told from every other by [n]. Unsigned: nothing here verifies one. *)
let unsigned_token ~clock ~lifetime n =
  let now = int_of_float (Clock.wall_now clock) in
  let claims =
    Yojson.Safe.to_string
      (`Assoc
         [ ("iat", `Int now); ("exp", `Int (now + lifetime)); ("n", `Int n) ])
  in
  "header."
  ^ Base64.encode_exn ~pad:false ~alphabet:Base64.uri_safe_alphabet claims
  ^ ".signature"

(* The issuer of an agent's account: its discovery, which no case counts. *)
let agent_issuer = "https://issuer.example"

let agent_discovery (request : OAuth.request) =
  assert (request.meth = "GET");
  assert (request.url = agent_issuer ^ "/.well-known/openid-configuration");
  ( 200,
    Yojson.Safe.to_string
      (`Assoc
         [
           ("issuer", text agent_issuer);
           ("authorization_endpoint", text (agent_issuer ^ "/auth"));
           ("token_endpoint", text (agent_issuer ^ "/token"));
         ]) )

(* The token of the account "smelter" at [agent_issuer], whose grants [grant]
   answers. *)
let smelter_account ~clock grant =
  Service_token.make ~clock ~timing:Client_timing.transport_defaults
    ~http:(fun (request : OAuth.request) ->
      if request.meth = "GET" then agent_discovery request
      else (
        assert (request.url = agent_issuer ^ "/token");
        grant request))
    ~authority:agent_issuer ~client_id:"smelter"
    ~proof:(Service_token.Secret "a-client-secret")
    ~jti:(fun () -> "agent-key")
    ()

(* The rows of client/clock-cases.json this suite runs. *)
let controlled () =
  (* A timing of client/timing.json, by its name, or by its name and the
     member of its value, as "name.member" names it. *)
  let timing path =
    let value name =
      (List.find
         (fun (entry : Timing.timing_item) -> entry.name = name)
         client_timing.timing)
        .value
    in
    match String.split_on_char '.' path with
    | [ name ] -> (
        match value name with
        | Integer milliseconds -> milliseconds
        | Object _ -> failwith (name ^ " is no duration"))
    | [ name; member ] -> int member (Timing.item_value_json (value name))
    | _ -> failwith ("no timing is " ^ path)
  in
  let elapsed : Clock_cases.pass_pass -> int = function
    | Integer elapsed -> elapsed
    | Object { timing = path; times; plus_ms } ->
        int_of_float
          ((float (timing path) *. Option.value times ~default:1.)
          +. float (Option.value plus_ms ~default:0))
  in
  List.iter
    (fun (row : Clock_cases.cases_item) ->
      let given () = Option.get row.given in
      Eio_mock.Backend.run @@ fun () ->
      Switch.run @@ fun sw ->
      let mono = Eio_mock.Clock.Mono.make () in
      let wall = Eio_mock.Clock.make () in
      let clock =
        Clock.make ~monotonic:mono ~wall ~jitter:(Random.State.make [| 1 |])
      in
      let count = ref 0 in
      let act = ref ignore in
      let cleanup = ref ignore in
      (match row.subject with
      | Clock_cases.Save_debounce ->
          let cache =
            State_units.Cache.make ~timing:Client_timing.client_defaults ~sw
              ~clock
              ~load:(fun _ -> assert false)
              ~save:(fun _ -> incr count)
              ()
          in
          (cleanup := fun () -> State_units.Cache.dispose cache);
          let changed = ref 0 in
          act :=
            fun () ->
              incr changed;
              State_units.Cache.set cache "key" (`Int !changed)
      | Clock_cases.Renewal ->
          let lifetime = Option.get (given ()).lifetime_seconds in
          ignore
            (Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
               ~initial_token:(Some (unsigned_token ~clock ~lifetime 0))
               ~renew:(fun ~holding:_ ->
                 incr count;
                 Session.Renewed (unsigned_token ~clock ~lifetime !count))
               ())
      | ( Clock_cases.Refused_stream | Clock_cases.Unanswered_stream
        | Clock_cases.Degraded_stream | Clock_cases.Scope_taken
        | Clock_cases.Scope_let_go | Clock_cases.Handoff_linger ) as subject
        -> (
          let clock = Clock.with_jitter clock (fun () -> 0.) in
          let session =
            Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
              ~initial_token:(Some "token")
              ~renew:(fun ~holding:_ -> Session.Refused)
              ()
          in
          let never, _ = Promise.create () in
          let source = Served_body.source (Served_body.create ()) in
          let call ~sw ~meth:_ ~path ~query:_ ~headers:_ ~body:_ =
            assert (path = "/bus/subscribe");
            if subject = Clock_cases.Handoff_linger then
              Switch.on_release sw (fun () -> incr count)
            else if subject <> Clock_cases.Degraded_stream then incr count;
            match subject with
            | Clock_cases.Refused_stream | Clock_cases.Degraded_stream ->
                let headers =
                  match
                    Option.bind row.given (fun (given : Clock_cases.given) ->
                        given.retry_after_seconds)
                  with
                  | Some seconds -> [ ("retry-after", string_of_int seconds) ]
                  | None -> []
                in
                (503, headers, Eio.Flow.string_source "{}")
            | Clock_cases.Unanswered_stream ->
                Promise.await never;
                assert false
            | _ -> (200, [], source)
          in
          let client =
            Client.connect ~client_timing:Client_timing.client_defaults
              ~transport_timing:Client_timing.transport_defaults ~sw ~clock
              ~session ~client_id:"clock-test"
              ~key:(fun () -> "clock-key")
              ~gateway:Unread_gateway.address ~call ~global:[] ~on_event:ignore
              ()
          in
          (cleanup := fun () -> Client.close client);
          let bus = Client.subscription client in
          let take () =
            let resource =
              Result.get_ok (Identifiers.Resource_id.of_string "res-1")
            in
            Subscription.hold_scope bus
              {
                resource;
                channels =
                  [ Bus_registry.Channel Bus_registry.Channels.mark_added ];
              }
          in
          match subject with
          | Clock_cases.Scope_taken | Clock_cases.Handoff_linger ->
              let release = ref ignore in
              act := fun () -> release := take ()
          | Clock_cases.Scope_let_go ->
              Fiber.fork_daemon ~sw (fun () ->
                  let rec open_ previous =
                    if previous = Xynolog.Enums.Connection_state.Open then ()
                    else
                      open_ (Subscription.await_state_change bus ~from:previous)
                  in
                  open_ (Subscription.state bus);
                  act := take ();
                  `Stop_daemon)
          | Clock_cases.Degraded_stream ->
              Fiber.fork_daemon ~sw (fun () ->
                  let rec read previous =
                    let next =
                      Subscription.await_state_change bus ~from:previous
                    in
                    if next = Xynolog.Enums.Connection_state.Degraded then
                      incr count;
                    if next <> Xynolog.Enums.Connection_state.Closed then
                      read next
                  in
                  read Xynolog.Enums.Connection_state.Initial;
                  `Stop_daemon)
          | _ -> ())
      | (Clock_cases.Held_job_stall | Clock_cases.Invalidation_window) as
        subject -> (
          let session =
            Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
              ~initial_token:(Some "token")
              ~renew:(fun ~holding:_ -> Session.Refused)
              ()
          in
          let newest = ref None in
          let frame ?correlation_id channel payload =
            let fields =
              [ ("channel", text channel); ("payload", payload) ]
              @ Option.to_list
                  (Option.map (fun id -> ("correlationId", id)) correlation_id)
            in
            Eio.Stream.add (Option.get !newest)
              ("event: bus-event\ndata: "
              ^ Yojson.Safe.to_string (`Assoc fields)
              ^ "\n\n")
          in
          let read = Yojson.Safe.from_string in
          let running_job =
            read
              {|{"response":{"job":{"status":"running","metadata":{"id":"job-1","type":"mark","userId":"did:web:kb.example:users:one","created":"2026-01-01T00:00:00Z","revision":2,"retryCount":0,"maxRetries":3},"params":{"resourceId":"res-1","motivation":"highlighting"},"attempt":1,"holder":"did:web:kb.example:users:two","startedAt":"2026-01-01T00:00:01Z","heardAt":"2026-01-01T00:00:01Z","progress":{}}}}|}
          in
          let call ~sw:_ ~meth:_ ~path ~query:_ ~headers:_ ~body =
            if path = "/bus/subscribe" then (
              let queue = Served_body.create () in
              newest := Some queue;
              (200, [], Served_body.source queue))
            else (
              assert (path = "/bus/emit");
              let envelope = read (Served_body.text body) in
              let correlation_id = field "correlationId" envelope in
              let answer = frame ~correlation_id in
              (match string "channel" envelope with
              | "browse:events-requested" ->
                  incr count;
                  answer "browse:events-result"
                    (read
                       {|{"response":{"events":[],"total":0,"resourceId":"res-1","lastSequence":0}}|})
              | "job:register-workers" ->
                  answer "job:register-workers-ok"
                    (read {|{"response":{"held":[]}}|})
              | "job:claim" -> answer "job:claimed" running_job
              | "job:report-progress" -> ()
              | other -> failwith ("unexpected clock-test request " ^ other));
              (202, [], Eio.Flow.string_source "{}"))
          in
          let serial = ref 0 in
          let client =
            Client.connect ~client_timing:Client_timing.client_defaults
              ~transport_timing:Client_timing.transport_defaults ~sw ~clock
              ~session ~client_id:"clock-test"
              ~key:(fun () ->
                incr serial;
                "clock-" ^ string_of_int !serial)
              ~gateway:Unread_gateway.address ~call
              ~global:Bus_registry.bridged_channels ~on_event:ignore ()
          in
          (cleanup := fun () -> Client.close client);
          let resource =
            Result.get_ok (Identifiers.Resource_id.of_string "res-1")
          in
          match subject with
          | Clock_cases.Invalidation_window ->
              let _release =
                Client.observe
                  (Client.Browse.events client resource)
                  ~on_state:ignore ~on_close:ignore
              in
              act :=
                fun () ->
                  frame "mark:added"
                    (read {|{"type":"mark:added","resourceId":"res-1"}|})
          | _ ->
              let filter =
                Records.Job_filter.of_model
                  (Result.get_ok
                     (Models.decode Models.job_filter
                        {|{"jobType":"mark","params":{"motivation":"highlighting"}}|}))
              in
              let claims = Client.Job.claim client (Worker.make [ filter ]) in
              let _release =
                Claims.stalled claims
                  ~on_value:(fun _ -> incr count)
                  ~on_close:ignore
              in
              Fiber.fork_daemon ~sw (fun () ->
                  let job = Option.get (Claims.next ~sw claims) in
                  (act :=
                     fun () ->
                       Alcotest.(check bool)
                         "it is said" true
                         (Result.is_ok
                            (Worker.progress job
                               (Records.Job_progress.of_model
                                  (Result.get_ok
                                     (Models.decode Models.job_progress
                                        {|{"percentage":10}|}))))));
                  `Stop_daemon))
      | (Clock_cases.Refused_bus_request | Clock_cases.Timed_out_bus_request) as
        subject ->
          let count_attempts = subject = Clock_cases.Refused_bus_request in
          let clock = Clock.with_jitter clock (fun () -> 0.) in
          let session =
            Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
              ~initial_token:(Some "token")
              ~renew:(fun ~holding:_ -> Session.Refused)
              ()
          in
          let transport =
            Testing.transport ~sw ~clock ~schedule:[]
              ~respond:(fun ~channel:_ _ -> None)
          in
          let fallback = Testing.call transport in
          let retry_after = Option.get (given ()).retry_after_seconds in
          let call ~sw ~meth ~path ~query ~headers ~body =
            if path = "/bus/emit" then (
              if count_attempts then incr count;
              ( 503,
                [ ("retry-after", string_of_int retry_after) ],
                Eio.Flow.string_source "{}" ))
            else fallback ~sw ~meth ~path ~query ~headers ~body
          in
          let client =
            Client.connect ~client_timing:Client_timing.client_defaults
              ~transport_timing:Client_timing.transport_defaults ~sw ~clock
              ~session ~client_id:"clock-test"
              ~key:(fun () -> "clock-request")
              ~gateway:Unread_gateway.address ~call
              ~global:Bus_registry.bridged_channels ~on_event:ignore ()
          in
          (cleanup :=
             fun () ->
               Client.close client;
               Session.close session);
          Fiber.fork_daemon ~sw (fun () ->
              (match
                 Client.request client
                   Bus_registry.Operations.browse_events_requested
                   (Result.get_ok
                      (Bus_registry.decode
                         (Bus_registry.request
                            Bus_registry.Operations.browse_events_requested)
                         {|{"resourceId":"res-1"}|}))
               with
              | Error Subscription.Timeout ->
                  if not count_attempts then incr count
              | _ -> Alcotest.fail "request did not time out");
              `Stop_daemon)
      | (Clock_cases.Unanswered_request | Clock_cases.Unanswered_emit) as
        subject ->
          let emit = subject = Clock_cases.Unanswered_emit in
          let clock = Clock.with_jitter clock (fun () -> 0.) in
          let session =
            Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
              ~initial_token:(Some "token")
              ~renew:(fun ~holding:_ -> Session.Refused)
              ()
          in
          let never, _ = Promise.create () in
          let attempts = ref 0 in
          let call ~sw:_ ~meth:_ ~path ~query:_ ~headers:_ ~body:_ =
            assert (path = if emit then "/bus/emit" else "/api/health");
            incr attempts;
            if emit then incr count;
            Promise.await never
          in
          let http =
            Http_wire.make ~timing:Client_timing.transport_defaults ~clock
              ~session
              ~key:(fun () -> "clock-test")
              ~on_error:ignore ~gateway:Unread_gateway.address ~call ()
          in
          Fiber.fork_daemon ~sw (fun () ->
              (try
                 if emit then
                   ignore
                     (Http_wire.emit http ~client_id:"clock-test"
                        Bus_registry.Channels.beckon_sparkle
                        {|{"annotationId":"ann-1"}|})
                 else ignore (Http_wire.health http)
               with Http_wire.Failed failure ->
                 assert (failure.code = Error_codes.Transport.Unavailable);
                 if not emit then (
                   assert (!attempts = 1);
                   incr count));
              `Stop_daemon)
      | Clock_cases.Device_grant ->
          let given = given () in
          let endpoint = "https://issuer.example/token" in
          let issuer =
            Result.get_ok
              (OAuth.discover ~clock ~timing:Client_timing.transport_defaults
                 ~issuer:"https://issuer.example" (fun _ ->
                   ( 200,
                     {|{"issuer":"https://issuer.example","authorization_endpoint":"https://issuer.example/auth","token_endpoint":"https://issuer.example/token","device_authorization_endpoint":"https://issuer.example/device"}|}
                   )))
          in
          let fields =
            [
              ("device_code", text "device");
              ("user_code", text "USER");
              ("verification_uri", text "https://issuer.example/verify");
              ("expires_in", `Int 900);
            ]
          in
          let fields =
            match given.interval_seconds with
            | Some n -> ("interval", `Int n) :: fields
            | None -> fields
          in
          let device =
            Result.get_ok
              (OAuth.begin_device ~clock
                 ~timing:Client_timing.transport_defaults
                 (fun _ -> (200, Yojson.Safe.to_string (`Assoc fields)))
                 issuer)
          in
          let errors = Option.get given.answers in
          Fiber.fork_daemon ~sw (fun () ->
              ignore
                (OAuth.await_device ~clock
                   ~timing:Client_timing.transport_defaults
                   (fun (request : OAuth.request) ->
                     assert (request.url = endpoint);
                     let code =
                       List.nth errors (min !count (List.length errors - 1))
                     in
                     incr count;
                     ( 400,
                       Yojson.Safe.to_string (`Assoc [ ("error", text code) ])
                     ))
                   issuer device);
              `Stop_daemon)
      | ( Clock_cases.Refused_agent_sign_in
        | Clock_cases.Unreachable_agent_sign_in
        | Clock_cases.Refused_agent_grant ) as subject ->
          let grant (_ : OAuth.request) =
            incr count;
            match subject with
            | Clock_cases.Refused_agent_grant ->
                ( Option.get (given ()).status,
                  {|{"error":"temporarily_unavailable"}|} )
            | _ ->
                ( 200,
                  {|{"access_token":"agent-token","token_type":"Bearer","expires_in":3600}|}
                )
          in
          let call ~sw:_ ~meth:_ ~path ~query:_ ~headers:_ ~body:_ =
            assert (path = "/api/users/me");
            incr count;
            match subject with
            | Clock_cases.Unreachable_agent_sign_in -> raise End_of_file
            | _ ->
                (Option.get (given ()).status, [], Eio.Flow.string_source "{}")
          in
          Fiber.fork_daemon ~sw (fun () ->
              (match
                 Agent.sign_in ~timing:Client_timing.transport_defaults ~sw
                   ~clock
                   ~service:(smelter_account ~clock grant)
                   ~key:(fun () -> "agent-key")
                   ~gateway:Unread_gateway.address ~call ()
               with
              | Ok agent ->
                  Agent.close agent;
                  Alcotest.fail "the agent signed in"
              | Error _ -> ());
              `Stop_daemon)
      | (Clock_cases.Shared_account_token | Clock_cases.Refused_account_token)
        as subject -> (
          (* An agent and a second client of its account, made with one
             Service_token (contract/TRANSPORT-HTTP.md § An agent's sign-in),
             at an issuer that grants another token living an hour each time
             it is asked, and a gateway that names the agent. *)
          let service =
            smelter_account ~clock (fun _ ->
                incr count;
                ( 200,
                  Yojson.Safe.to_string
                    (`Assoc
                       [
                         ( "access_token",
                           text (unsigned_token ~clock ~lifetime:3600 !count) );
                         ("token_type", text "Bearer");
                         ("expires_in", `Int 3600);
                       ]) ))
          in
          let call ~sw:_ ~meth:_ ~path ~query:_ ~headers:_ ~body:_ =
            assert (path = "/api/users/me");
            ( 200,
              [],
              Eio.Flow.string_source
                {|{"did":"did:web:example.org:agents:smelter","domain":"example.org","email":null,"name":null,"image":null}|}
            )
          in
          let agent =
            match
              Agent.sign_in ~timing:Client_timing.transport_defaults ~sw ~clock
                ~service
                ~key:(fun () -> "agent-key")
                ~gateway:Unread_gateway.address ~call ()
            with
            | Ok agent -> agent
            | Error _ -> Alcotest.fail "the agent did not sign in"
          in
          (cleanup :=
             fun () ->
               Agent.close agent;
               Service_token.dispose service);
          let given_token = function
            | Ok token -> token
            | Error _ -> Alcotest.fail "the second client was given no token"
          in
          match subject with
          | Clock_cases.Refused_account_token ->
              let holding = ref (given_token (Service_token.token service)) in
              act :=
                fun () ->
                  let refused = !holding in
                  let session = Agent.session agent in
                  let agents =
                    Fiber.fork_promise ~sw (fun () ->
                        Session.refresh_refused session
                          ~refused:(Option.get (Session.credential session)))
                  in
                  let renewed =
                    given_token (Service_token.renew service ~refused)
                  in
                  if Option.is_none (Promise.await_exn agents) then
                    Alcotest.fail "the agent was given no token";
                  ignore (given_token (Service_token.renew service ~refused));
                  holding := renewed
          | _ ->
              act :=
                fun () -> ignore (given_token (Service_token.token service))));
      let settle () =
        for _ = 1 to 20 do
          Fiber.yield ()
        done
      in
      settle ();
      List.iter
        (fun (step : Clock_cases.steps_item) ->
          match step with
          | String Act ->
              !act ();
              settle ()
          | String Settle -> settle ()
          | Counted { counted } -> Alcotest.(check int) row.case counted !count
          | Pass { pass } ->
              let elapsed = elapsed pass in
              Eio_mock.Clock.set_time wall
                (Clock.wall_now clock +. (float elapsed /. 1000.));
              Eio_mock.Clock.Mono.set_time mono
                (Option.get
                   (Mtime.add_span
                      (Clock.monotonic_now clock)
                      Mtime.Span.(elapsed * ms)));
              settle ())
        row.steps;
      !cleanup ();
      settle ())
    client_clock_cases.cases

(* The issuer of a registry that is to ask it nothing. A revocation is made in
   the background and its failure is swallowed, so a sign-in a test forgets
   states no revocation endpoint when this is its registry's issuer. *)
let no_issuer (_ : OAuth.request) = Alcotest.fail "the issuer was asked"

let sign_in () =
  Eio_mock.Backend.run_full @@ fun env ->
  Switch.run @@ fun sw ->
  let clock =
    Clock.make
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~wall:(Eio.Stdenv.clock env)
      ~jitter:(Random.State.make [| 1 |])
  in
  let values = Hashtbl.create 8 in
  let storage = Table_storage.make values in
  let serial = ref 0 in
  let browser =
    R.new_xynolog_browser
      {
        storage;
        clock;
        transport_timing = Client_timing.transport_defaults;
        http = no_issuer;
        sw;
        fresh_id =
          (fun () ->
            incr serial;
            "kb-" ^ string_of_int !serial);
        factory = (fun _ -> assert false);
      }
  in
  let endpoint port =
    decode Models.kb_endpoint
      (`Assoc
         [
           ("kind", text "http");
           ("host", text "localhost");
           ("port", `Int port);
           ("protocol", text "http");
         ])
  in
  let description domain =
    decode Models.kb_description
      (`Assoc [ ("name", text domain); ("domain", text domain) ])
  in
  let record port domain access =
    R.record_sign_in browser
      {
        endpoint = endpoint port;
        description = description domain;
        session =
          {
            access = Records.Access_token.Access_token access;
            refresh = "refresh";
            client_id = "script";
            token_endpoint = "https://issuer.example/token";
            revocation_endpoint = None;
            person_key = None;
          };
        kb_id = Some "kb-1";
        expected_did =
          Some
            (Result.get_ok (Identifiers.Kb_did.of_string "did:web:one.example"));
        expected_name = None;
      }
  in
  let sign port domain access = Result.get_ok (record port domain access) in
  let id (outcome : Records.Sign_in_outcome.t) =
    (Records.Knowledge_base.of_model outcome.kb).id
  in
  assert (id (sign 4010 "one.example" "first") = "kb-1");
  assert (id (sign 4010 "one.example" "new") = "kb-1");
  assert (id (sign 4011 "one.example" "different-address") = "kb-2");
  assert (id (sign 4010 "other.example" "different-identity") = "kb-3");
  assert (
    (Option.get (R.stored_session storage "kb-1")).access
    = Records.Access_token.Access_token "new");
  Result.get_ok (R.sign_out browser "kb-3");
  assert (
    R.active_id browser = Some "kb-3" && R.stored_session storage "kb-3" = None);
  assert (
    record 4012 "" "no-domain"
    = Error (R.Identity Error_codes.Kb_identity.Not_reported))

(* What a person believed is reported back, never acted on: the did the
   knowledge base reports decides the entry, the first at the address with it. *)
let sign_in_belief () =
  Eio_mock.Backend.run_full @@ fun env ->
  Switch.run @@ fun sw ->
  let clock =
    Clock.make
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~wall:(Eio.Stdenv.clock env)
      ~jitter:(Random.State.make [| 1 |])
  in
  let storage = Table_storage.make (Hashtbl.create 8) in
  let browser =
    R.new_xynolog_browser
      {
        storage;
        clock;
        transport_timing = Client_timing.transport_defaults;
        http = no_issuer;
        sw;
        fresh_id = (fun () -> "kb-new");
        factory = (fun _ -> assert false);
      }
  in
  let endpoint host =
    `Assoc
      [
        ("kind", text "http");
        ("host", text host);
        ("port", `Int 4010);
        ("protocol", text "http");
      ]
  in
  let entry key label host did =
    decode Models.knowledge_base
      (`Assoc
         [
           ("id", text key);
           ("label", text label);
           ("did", text did);
           ("endpoint", endpoint host);
         ])
  in
  let record ?kb_id host =
    Result.get_ok
      (R.record_sign_in browser
         {
           endpoint = decode Models.kb_endpoint (endpoint host);
           description =
             decode Models.kb_description
               (`Assoc
                  [ ("name", text "Answered"); ("domain", text "one.example") ]);
           session =
             {
               access = Records.Access_token.Access_token "access";
               refresh = "refresh";
               client_id = "script";
               token_endpoint = "https://issuer.example/token";
               revocation_endpoint = None;
               person_key = None;
             };
           kb_id;
           expected_did = None;
           expected_name = None;
         })
  in
  let landed (outcome : Records.Sign_in_outcome.t) =
    (Records.Knowledge_base.of_model outcome.kb).id
  in
  let expected (outcome : Records.Sign_in_outcome.t) =
    Option.map
      (fun (believed : Records.Expected.t) ->
        (Identifiers.Kb_did.to_string believed.did, believed.name))
      outcome.expected
  in
  R.save_knowledge_bases storage
    [
      entry "first" "First" "localhost" "did:web:one.example";
      entry "second" "Second" "LOCALHOST" "did:web:one.example";
      entry "elsewhere" "Elsewhere" "remote.example" "did:web:two.example";
    ];
  let again = record ~kb_id:"second" "LOCALHOST" in
  assert (landed again = "first");
  assert (expected again = Some ("did:web:one.example", Some "Second"));
  let first = Records.Knowledge_base.of_model again.kb in
  (match first.endpoint with
  | HttpEndpoint at -> assert (at.host = "localhost")
  | LocalEndpoint _ -> assert false);
  assert (first.label = "Answered");
  assert (
    match first.last_read with
    | Some read ->
        String.ends_with ~suffix:"Z" read.at && read.git_branch = None
    | None -> false);
  assert (
    List.exists
      (fun kb -> Records.Knowledge_base.of_model kb = first)
      (R.load_knowledge_bases storage));
  assert (
    expected (record ~kb_id:"elsewhere" "localhost")
    = Some ("did:web:two.example", Some "Elsewhere"));
  assert (expected (record "localhost") = None);
  let only = record "remote.example" in
  assert (landed only = "kb-new");
  assert (expected only = Some ("did:web:two.example", Some "Elsewhere"))

let redirect () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock =
    Clock.make
      ~monotonic:(Eio_mock.Clock.Mono.make ())
      ~wall:(Eio_mock.Clock.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let data = Hashtbl.create 4 in
  let takes = ref 0 in
  let storage =
    Storage.make ~get:(Hashtbl.find_opt data)
      ~update:(fun key change ->
        match change (Hashtbl.find_opt data key) with
        | Some value -> Hashtbl.replace data key value
        | None ->
            if key = R.pending_authorization_key then incr takes;
            Hashtbl.remove data key)
      ()
  in
  let target =
    decode Models.kb_endpoint
      (Yojson.Safe.from_string
         {|{"kind":"http","host":"localhost","port":4010,"protocol":"http"}|})
  in
  let description =
    decode Models.kb_description
      (Yojson.Safe.from_string {|{"name":"Actual","domain":"kb.example"}|})
  in
  let discovery = ref 0 and exchanges = ref 0 and refreshes = ref true in
  let http (request : OAuth.request) =
    match request.meth with
    | "GET" ->
        incr discovery;
        ( 200,
          {|{"issuer":"https://issuer.example","authorization_endpoint":"https://issuer.example/auth","token_endpoint":"https://issuer.example/token","revocation_endpoint":"https://issuer.example/revoke"}|}
        )
    | "POST" ->
        incr exchanges;
        assert (request.url = "https://issuer.example/token");
        assert (List.assoc "code" request.form = "one");
        assert (List.assoc "code_verifier" request.form <> "");
        if !refreshes then
          (200, {|{"access_token":"access","refresh_token":"refresh"}|})
        else (200, {|{"access_token":"access"}|})
    | _ -> assert false
  in
  let config : R.xynolog_browser_config =
    {
      storage;
      clock;
      transport_timing = Client_timing.transport_defaults;
      http;
      sw;
      fresh_id = (fun () -> "kb-redirect");
      factory = (fun _ -> assert false);
    }
  in
  let origin = "http://localhost:4010/callback" in
  let begin_ () =
    let count = ref 0 in
    let random length =
      incr count;
      String.make length (Char.chr !count)
    in
    R.begin_sign_in
      (R.new_xynolog_browser config)
      ~issuer:"https://issuer.example" ~random ~redirect_uri:origin
      ~target:
        (decode Models.http_endpoint
           (Yojson.Safe.from_string (Models.encode target)))
      ~expected_did:
        (Result.get_ok
           (Identifiers.Kb_did.of_string "did:web:expected.example"))
      ()
    |> Result.get_ok |> Uri.of_string
  in
  let described endpoint ~access =
    assert (R.same_place endpoint target && access = "access");
    Ok description
  in
  let complete ?(describe = described) callback =
    R.complete_sign_in (R.new_xynolog_browser config) ~callback ~describe
  in
  let location = begin_ () in
  let state = Option.get (Uri.get_query_param location "state") in
  let callback = origin ^ "?code=one&state=" ^ state in
  assert (
    complete (callback ^ "bad") = Error (R.Sign_in Error_codes.Sign_in.State));
  assert (complete callback = Error (R.Sign_in Error_codes.Sign_in.No_pending));
  assert (!exchanges = 0);
  ignore (begin_ ());
  let outcome = Result.get_ok (complete callback) in
  assert (
    Identifiers.Kb_did.to_string (Option.get outcome.expected).did
    = "did:web:expected.example");
  assert ((Records.Knowledge_base.of_model outcome.kb).id = "kb-redirect");
  let kept = Option.get ((R.kept_in storage "kb-redirect").held ()) in
  assert (
    kept.access = Records.Access_token.Access_token "access"
    && kept.refresh = "refresh");
  assert (kept.revocation_endpoint = Some "https://issuer.example/revoke");
  assert (complete callback = Error (R.Sign_in Error_codes.Sign_in.No_pending));
  assert (!discovery = 2 && !exchanges = 1 && !takes = 4);
  ignore (begin_ ());
  assert (
    complete
      ~describe:(fun _ ~access:_ -> Error Error_codes.Kb_identity.Unreachable)
      callback
    = Error (R.Identity Error_codes.Kb_identity.Unreachable));
  refreshes := false;
  ignore (begin_ ());
  assert (complete callback = Error (R.Sign_in Error_codes.Sign_in.Exchange))

(* A writer held to [schema] both ways: what it wrote, [written], holds
   every member the schema states and no other, and a stored value without
   one of them reads, by [reads], exactly when the schema does not require
   it. A member the schema gains, or one the writer adds, fails here. *)
let census ~what schema written reads =
  let names value = List.sort compare (List.map fst (J.to_assoc value)) in
  let required =
    match field "required" schema with
    | `Null -> []
    | listed -> List.map J.to_string (J.to_list listed)
  in
  let members = names (field "properties" schema) in
  Alcotest.(check (list string))
    (what ^ " is written with the schema's members")
    members
    (names (`Assoc written));
  Alcotest.(check bool) (what ^ " reads as written") true (reads written);
  List.iter
    (fun member ->
      Alcotest.(check bool)
        (what ^ " without " ^ member ^ " reads only if it is not required")
        (not (List.mem member required))
        (reads (List.remove_assoc member written)))
    members

let hashtable_storage () = Table_storage.make (Hashtbl.create 4)

(* A knowledge base kept with a member its schema does not name is read past
   it, as every kept text is read. *)
let kept_knowledge_base_read_past () =
  let storage = hashtable_storage () in
  let kept =
    `Assoc
      [
        ("id", text "kb-1");
        ("label", text "One");
        ("did", text "did:web:one.example");
        ( "endpoint",
          `Assoc
            [
              ("kind", text "http");
              ("host", text "localhost");
              ("port", `Int 4010);
              ("protocol", text "http");
            ] );
        ("unnamed", text "a member no schema names");
      ]
  in
  Storage.set storage R.knowledge_bases_key
    (Yojson.Safe.to_string (`List [ kept ]));
  match R.load_knowledge_bases storage with
  | [ kb ] ->
      let read = Yojson.Safe.from_string (Models.encode kb) in
      Alcotest.(check string) "its id" "kb-1" (string "id" read);
      Alcotest.(check bool)
        "the member no schema names is read past" true
        (field "unnamed" read = `Null)
  | _ -> Alcotest.fail "the kept knowledge base does not read"

let stored_session_census () =
  let storage = hashtable_storage () in
  R.store_session storage "kb-1"
    {
      access = Records.Access_token.Access_token "access";
      refresh = "refresh";
      client_id = "script";
      token_endpoint = "https://issuer.example/token";
      revocation_endpoint = Some "https://issuer.example/revoke";
      person_key = Some "person";
    };
  let key = R.session_key "kb-1" in
  let written =
    J.to_assoc (Yojson.Safe.from_string (Option.get (Storage.get storage key)))
  in
  census ~what:"a stored session"
    (Protocol_data.schema Protocol_root.root
       "https://xynolog.org/protocol/StoredSession.json") written (fun fields ->
      Storage.set storage key (Yojson.Safe.to_string (`Assoc fields));
      R.stored_session storage "kb-1" <> None)

(* A registry reads what is open as it is made. *)
let open_resource_census () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let storage = hashtable_storage () in
  let over storage =
    R.new_xynolog_browser
      {
        storage;
        clock =
          Clock.make
            ~monotonic:(Eio_mock.Clock.Mono.make ())
            ~wall:(Eio_mock.Clock.make ())
            ~jitter:(Random.State.make [| 1 |]);
        transport_timing = Client_timing.transport_defaults;
        http = no_issuer;
        sw;
        fresh_id = (fun () -> "kb-1");
        factory = (fun _ -> assert false);
      }
  in
  R.set_open_resources (over storage) ~kb_id:"kb-1"
    [
      {
        id = "res-1";
        name = "A resource";
        opened_at = 1;
        order = 0;
        media_type = Some "text/plain";
        storage_uri = Some "file://store/res-1";
      };
    ];
  let key = R.open_resources_by_kb_key in
  let written =
    match
      field "kb-1"
        (Yojson.Safe.from_string (Option.get (Storage.get storage key)))
    with
    | `List [ `Assoc fields ] -> fields
    | _ -> Alcotest.fail "the open resource is not written as one object"
  in
  census ~what:"an open resource"
    (Protocol_data.schema Protocol_root.root
       "https://xynolog.org/protocol/OpenResource.json") written (fun fields ->
      Storage.set storage key
        (Yojson.Safe.to_string (`Assoc [ ("kb-1", `List [ `Assoc fields ]) ]));
      R.open_resources (over storage) ~kb_id:"kb-1" <> [])

(* A storage that refuses a write leaves the registry usable: the refusal
   reaches the caller, and the next call that writes is made. *)
let refused_write () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let table = hashtable_storage () in
  let refused = ref 0 in
  let storage =
    Storage.make ~get:(Storage.get table)
      ~update:(fun key change ->
        if key = R.open_resources_by_kb_key && !refused = 0 then (
          incr refused;
          failwith "full")
        else Storage.update table key change)
      ()
  in
  let browser =
    R.new_xynolog_browser
      {
        storage;
        clock =
          Clock.make
            ~monotonic:(Eio_mock.Clock.Mono.make ())
            ~wall:(Eio_mock.Clock.make ())
            ~jitter:(Random.State.make [| 1 |]);
        transport_timing = Client_timing.transport_defaults;
        http = no_issuer;
        sw;
        fresh_id = (fun () -> "kb-1");
        factory = (fun _ -> assert false);
      }
  in
  let opened : Records.Open_resource.t =
    {
      id = "res-1";
      name = "A resource";
      opened_at = 1;
      order = 0;
      media_type = None;
      storage_uri = None;
    }
  in
  Alcotest.check_raises "the refusal reaches the caller" (Failure "full")
    (fun () -> R.set_open_resources browser ~kb_id:"kb-1" [ opened ]);
  R.set_open_resources browser ~kb_id:"kb-1" [ opened ];
  Alcotest.(check (list string))
    "the next write is made" [ "res-1" ]
    (List.map
       (fun (resource : Records.Open_resource.t) -> resource.id)
       (R.open_resources browser ~kb_id:"kb-1"));
  R.set_last_viewed browser ~kb_id:"kb-1" (Some "res-1");
  Alcotest.(check (option string))
    "and the one after" (Some "res-1")
    (R.last_viewed browser ~kb_id:"kb-1")

let session_unit startup () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let clock =
    Clock.make
      ~monotonic:(Eio_mock.Clock.Mono.make ())
      ~wall:(Eio_mock.Clock.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let data = Hashtbl.create 4 in
  let storage = Table_storage.make data in
  let browser =
    R.new_xynolog_browser
      {
        storage;
        clock;
        transport_timing = Client_timing.transport_defaults;
        http = no_issuer;
        sw;
        fresh_id = (fun () -> "kb");
        factory = (fun _ -> assert false);
      }
  in
  let target =
    decode Models.kb_endpoint
      (Yojson.Safe.from_string
         {|{"kind":"http","host":"localhost","port":4010,"protocol":"http"}|})
  in
  let description =
    decode Models.kb_description
      (Yojson.Safe.from_string {|{"name":"Actual","domain":"kb.example"}|})
  in
  let stored : Records.Stored_session.t =
    {
      access = Records.Access_token.Access_token "original";
      refresh = "initial-refresh";
      client_id = "browser";
      token_endpoint = "https://issuer.example/token";
      revocation_endpoint = None;
      person_key = None;
    }
  in
  let registered =
    Result.get_ok
      (R.record_sign_in browser
         {
           endpoint = target;
           description;
           session = stored;
           kb_id = None;
           expected_did = None;
           expected_name = None;
         })
  in
  let kept = R.kept_in storage "kb" in
  let renewals = ref 0 in
  let issuer (request : OAuth.request) =
    incr renewals;
    assert (request.url = stored.token_endpoint);
    assert (List.assoc "client_id" request.form = "browser");
    if !renewals = 1 then (
      assert (List.assoc "refresh_token" request.form = "initial-refresh");
      (200, {|{"access_token":"next","refresh_token":"rotated"}|}))
    else (
      assert (List.assoc "refresh_token" request.form = "rotated");
      (400, {|{"error":"invalid_grant"}|}))
  in
  let credentials =
    R.start_kept_session kept ~sw ~clock
      ~timing:Client_timing.transport_defaults ~http:issuer
  in
  let asks = ref 0 in
  let call ~sw:_ ~meth:_ ~path ~query:_ ~headers ~body:_ =
    match path with
    | "/bus/subscribe" ->
        (* The stream opener waits here while the test drives credential changes. *)
        Eio.Fiber.await_cancel ()
    | "/api/users/me" ->
        incr asks;
        let bearer = List.assoc "authorization" headers in
        if startup = `Reject || (startup = `Renew && bearer = "Bearer original")
        then (401, [], Eio.Flow.string_source "{}")
        else (
          assert (List.mem bearer [ "Bearer original"; "Bearer next" ]);
          ( 200,
            [],
            Eio.Flow.string_source
              {|{"did":"did:web:kb.example:users:alice","email":null,"name":"Alice","image":null,"domain":"kb.example"}|}
          ))
    | _ -> assert false
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock
      ~session:credentials ~client_id:"test"
      ~key:(fun () -> "test")
      ~gateway:Unread_gateway.address ~call
      ~global:Bus_registry.bridged_channels ~on_event:ignore ()
  in
  let module S = State_units.Session in
  let unit =
    S.make ~validate:(startup <> `Unasked) ~id:"kb"
      ~kb:(kb_target registered.kb) client
  in
  S.ready unit;
  (match startup with
  | `Reject ->
      assert (!asks = 2 && !renewals = 1 && kept.held () = None);
      assert (
        State_value.get (S.token unit) = None
        && State_value.get (S.user unit) = None)
  | `Renew ->
      assert (!asks = 2 && !renewals = 1);
      assert (State_value.get (S.token unit) = Some "next");
      assert (Option.is_some (State_value.get (S.user unit)))
  | `Unasked ->
      assert (!asks = 0 && !renewals = 0);
      assert (
        State_value.get (S.token unit) = Some "original"
        && State_value.get (S.user unit) = None)
  | `Accept ->
      assert (State_value.get (S.token unit) = Some "original");
      assert (Option.is_some (State_value.get (S.user unit)));
      assert (S.refresh unit ~refused:"original" () = Some "next");
      assert ((Option.get (kept.held ())).refresh = "rotated");
      assert (
        S.refresh unit ~refused:"original" () = Some "next" && !renewals = 1);
      assert (S.refresh unit ~refused:"next" () = None);
      assert (kept.held () = None && !renewals = 2));
  S.dispose unit;
  assert (
    State_value.get (S.token unit) = None
    && State_value.get (S.user unit) = None);
  assert (
    Subscription.state (Client.subscription client)
    <> Xynolog.Enums.Connection_state.Closed);
  Client.close client;
  Client.await_closed client

let mock_clock () =
  let mono = Eio_mock.Clock.Mono.make () in
  ( mono,
    Clock.make ~monotonic:mono ~wall:(Eio_mock.Clock.make ())
      ~jitter:(Random.State.make [| 1 |]) )

let move mono clock elapsed_ms =
  let now = Clock.monotonic_now clock in
  Eio_mock.Clock.Mono.set_time mono
    (Option.get (Mtime.add_span now Mtime.Span.(elapsed_ms * ms)))

let pass mono clock elapsed_ms =
  move mono clock elapsed_ms;
  for _ = 1 to 20 do
    Fiber.yield ()
  done

(* client/timing.json, errorsKeptForFirstReaderCount: how many of what a stream
   said before its first reader came that reader is given, the oldest dropped. *)
let kept =
  match
    (List.find
       (fun (entry : Timing.timing_item) ->
         entry.name = "errorsKeptForFirstReaderCount")
       client_timing.timing)
      .value
  with
  | Integer count -> count
  | Object _ -> failwith "errorsKeptForFirstReaderCount is no count"

(* A query the bus refuses is refused with the bus's code. *)
let query_refused () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono, clock = mock_clock () in
  let testing =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel _ ->
        assert (channel = Bus_registry.(name Channels.browse_resource_requested));
        Some
          ( Bus_registry.(name Channels.browse_resource_failed),
            `Assoc [ ("message", text "absent"); ("code", text "not-found") ] ))
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"query"
      ~key:(fun () -> "query-1")
      ~gateway:Unread_gateway.address ~call:(Testing.call testing)
      ~global:
        Bus_registry.
          [
            Channel Channels.browse_resource_result;
            Channel Channels.browse_resource_failed;
          ]
      ~on_event:ignore ()
  in
  pass mono clock 0;
  let resource = Result.get_ok (Identifiers.Resource_id.of_string "res-1") in
  (match Client.fresh (Client.Browse.resource client resource) with
  | Error { code = `Bus_request Error_codes.Bus_request.Not_found; _ } -> ()
  | Error failure -> Alcotest.fail failure.message
  | Ok _ -> Alcotest.fail "a resource not found was fresh");
  Client.close client

module Otel = Opentelemetry
open Recorded_tracer

(* A recorded span's name, whether it is a consumer span, and whether it has a
   parent. *)
let root span =
  ( Otel.Proto.Trace.(span.name),
    Otel.Span.kind span = Some Otel.Span_kind.Span_kind_consumer,
    Otel.Proto.Trace.span_has_parent_span_id span )

(* A number is written back as every Xynolog SDK writes it (number_cases.ml
   runs Protocol's table of them): a whole float a record holds is written with
   no point. *)
let numbers_written_back () =
  let written_back descriptor of_model to_json text =
    match Models.decode descriptor text with
    | Ok model -> Yojson.Raw.to_string (to_json (of_model model))
    | Error _ -> Alcotest.failf "%s was refused" text
  in
  (* The text of [json] with each number as it was written, and an object's
     members in order of their names, which a record writes in its own. *)
  let by_name json =
    let rec sorted : Yojson.Raw.t -> Yojson.Raw.t = function
      | `Assoc members ->
          `Assoc
            (List.sort
               (fun (left, _) (right, _) -> String.compare left right)
               (List.map (fun (name, value) -> (name, sorted value)) members))
      | `List values -> `List (List.map sorted values)
      | value -> value
    in
    Yojson.Raw.to_string (sorted (Yojson.Raw.from_string json))
  in
  let anchored =
    let cases = Protocol_data.text_unpack_cases Protocol_root.root in
    List.find_map
      (function
        | Protocol_data.Text_unpack_cases.Unpacked { unpacked; _ }
          when J.member "ocrConfidence" unpacked <> `Null ->
            Some (Yojson.Safe.to_string unpacked)
        | Unpacked _ | Refused _ -> None)
      cases.cases
    |> Option.get
  in
  Alcotest.(check string)
    "an unpacked text, its ocrConfidence among whole numbers" (by_name anchored)
    (by_name
       (written_back Models.extracted_text Records.Extracted_text.of_model
          Records.Extracted_text.to_json anchored));
  Alcotest.(check string)
    "a whole number read with a point"
    {|{"motivation":"highlighting","density":3}|}
    (written_back Models.highlighting_job_params
       Records.Highlighting_job_params.of_model
       Records.Highlighting_job_params.to_json
       {|{"motivation":"highlighting","density":3.0}|});
  List.iter
    (fun (density, text) ->
      Alcotest.(check string)
        text
        (Printf.sprintf {|{"motivation":"highlighting","density":%s}|} text)
        (Yojson.Raw.to_string
           (Records.Highlighting_job_params.to_json
              Records.Highlighting_job_params.
                {
                  motivation = Motivation.Highlighting;
                  instructions = None;
                  density = Some density;
                  source_language = None;
                })))
    [ (3., "3"); (0., "0"); (-0., "0"); (0.5, "0.5"); (-4., "-4") ];
  (* A model read and written back whole, each number as its float: one no
     float holds exactly is written as the float nearest it. *)
  List.iter
    (fun (read, written) ->
      let density =
        Printf.sprintf {|{"motivation":"highlighting","density":%s}|}
      in
      match Models.decode Models.highlighting_job_params (density read) with
      | Ok model ->
          Alcotest.(check string) read (density written) (Models.encode model)
      | Error _ -> Alcotest.failf "%s was refused" read)
    [
      ("3.0", "3");
      ("-0.0", "0");
      ("91.50", "91.5");
      ("1E2", "100");
      ("0.123456789012345678901", "0.12345678901234568");
    ]

(* What [ask] is given by a client whose requests of [operation] are answered
   with [reply], on its channel. *)
let asking operation ~reply ask =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let testing =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel _ ->
        if channel = Bus_registry.(name (request operation)) then Some reply
        else None)
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"asking"
      ~key:(fun () -> "asking-1")
      ~gateway:Unread_gateway.address ~call:(Testing.call testing)
      ~global:(Bus.reply_channels_for operation)
      ~on_event:ignore ()
  in
  let given = ask client in
  Client.close client;
  given

(* contract/JOBS.md § job:cancel-requested: a cancel the store fails is
   job:cancel-failed, a CommandError with the store's words and no code. Its
   caller is told bus.rejected, in those words. *)
let job_cancel_failed () =
  match
    asking Bus_registry.Operations.job_cancel_requested
      ~reply:
        ( "job:cancel-failed",
          `Assoc [ ("message", text "the store is read-only") ] )
      (fun client ->
        Client.Job.cancel client
          (Result.get_ok (Identifiers.Job_id.of_string "job-1")))
  with
  | Error { Request_failure.code; message; _ } ->
      Alcotest.(check string)
        "its code" "bus.rejected"
        (Error_codes.Request_failure_code.code code);
      Alcotest.(check string) "its words" "the store is read-only" message
  | Ok _ -> Alcotest.fail "the cancel did not fail"

(* A page of the queue's jobs is given as the queue answered it, each job in the
   state it is in, those that have ended among them, with the place where the
   next page begins. *)
let jobs_listed () =
  let place id =
    `Assoc [ ("created", text "2026-01-01T00:00:00Z"); ("id", text id) ]
  in
  (* Job [id], of [job_type] and about res-1, in the state [status] names, which
     somebody took. *)
  let held id job_type status stated =
    `Assoc
      ([
         ("status", text status);
         ( "metadata",
           `Assoc
             [
               ("id", text id);
               ("type", text job_type);
               ("userId", text "did:web:kb.example:users:one");
               ("created", text "2026-01-01T00:00:00Z");
               ("revision", `Int 2);
               ("retryCount", `Int 0);
               ("maxRetries", `Int 3);
             ] );
         ("params", `Assoc [ ("resourceId", text "res-1") ]);
         ("attempt", `Int 1);
         ("holder", text "did:web:kb.example:users:two");
         ("startedAt", text "2026-01-01T00:00:01Z");
         ("progress", `Assoc []);
       ]
      @ stated)
  in
  let page =
    `Assoc
      [
        ( "jobs",
          `List
            [
              held "job-1" "mark" "running"
                [ ("heardAt", text "2026-01-01T00:00:02Z") ];
              held "job-2" "yield" "complete"
                [ ("completedAt", text "2026-01-01T00:00:05Z") ];
            ] );
        ("total", `Int 7);
        ("limit", `Int 2);
        ("next", place "job-2");
      ]
  in
  match
    asking Bus_registry.Operations.job_list_requested
      ~reply:("job:list-result", `Assoc [ ("response", page) ])
      (fun client ->
        Client.Job.list client
          {
            resource_id = None;
            after = Some { created = "2026-01-01T00:00:00Z"; id = "job-0" };
            limit = 2;
          })
  with
  | Ok
      ({ jobs = [ JobRunning first; JobComplete second ]; total; limit; next } :
        Records.Job_list_response.t) ->
      Alcotest.(check (list string))
        "its jobs" [ "job-1"; "job-2" ]
        [ first.metadata.id; second.metadata.id ];
      Alcotest.(check (list int)) "how many" [ 7; 2 ] [ total; limit ];
      Alcotest.(check (option string))
        "where the next begins" (Some "job-2")
        (Option.map (fun (next : Records.Job_position.t) -> next.id) next)
  | Ok _ -> Alcotest.fail "the page holds other jobs"
  | Error failure -> Alcotest.fail failure.message

(* A value as a wire case states it. A value the suite binds ($var) is its
   name. *)
let case_value value =
  let rec bound : Yojson.Safe.t -> Yojson.Safe.t = function
    | `Assoc [ ("$var", `String name) ] -> `String name
    | `Assoc members ->
        `Assoc (List.map (fun (name, value) -> (name, bound value)) members)
    | `List items -> `List (List.map bound items)
    | value -> value
  in
  bound (Yojson.Safe.from_string (Yojson.Raw.to_string value))

(* The member [name] of a step of the wire case [file]. *)
let step_member file name members =
  match List.assoc_opt name members with
  | Some value -> case_value value
  | None -> Alcotest.failf "%s: a step has no %s" file name

let wire_case name =
  Records.Conformance_case.of_model
    (decode Models.conformance_case (corpus_case sdk_suite name))

(* A wire case's requests, read from the case as the corpus states it: each
   request's operation and payload, the reply the backend emits to it, and
   what it settles with, a value returned or the code it fails with. *)
let case_requests file =
  let member = step_member file in
  let requests, _, _ =
    List.fold_left
      (fun (requests, asked, reply) (step : Records.Conformance_step.t) ->
        match step with
        | Driver { driver = "request"; with_ = Some with_; _ } ->
            ( requests,
              Some (member "operation" with_, member "payload" with_),
              None )
        | Backend { backend = Emit; with_ = Some with_; _ } ->
            ( requests,
              asked,
              Some (member "channel" with_, member "payload" with_) )
        | Settles { returns; fails; _ } -> (
            let settled =
              match (returns, fails) with
              | Types.Present value, _ -> `Returns (case_value value)
              | _, Types.Present failure -> (
                  match J.member "code" (case_value failure) with
                  | `String code -> `Fails code
                  | _ -> Alcotest.failf "%s: a failure names no code" file)
              | _ -> Alcotest.failf "%s: a request settles with nothing" file
            in
            match (asked, reply) with
            | Some (`String operation, payload), Some (`String channel, sent) ->
                ( (operation, payload, (channel, sent), settled) :: requests,
                  None,
                  None )
            | _ ->
                Alcotest.failf "%s: a request settles unasked or unanswered"
                  file)
        | _ -> (requests, asked, reply))
      ([], None, None) (wire_case file).steps
  in
  List.rev requests

(* conformance/sdk/wire/failure-codes.json and job-cancel-outcomes.json,
   through the client's own request: a failure's code becomes the client's,
   a failure with no code or one the client does not know is bus.rejected, a
   failure its channel refuses (one with no words) is a transport error,
   `error`, and a cancellation the dispatcher did not act on resolves with
   `cancelled: false`. *)
let wire_request_case file () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let requests = case_requests file in
  let replies =
    Queue.of_seq
      (List.to_seq (List.map (fun (_, _, reply, _) -> reply) requests))
  in
  let testing =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel:_ _ ->
        Queue.take_opt replies)
  in
  let operation name =
    match
      List.find_opt
        (fun (Bus_registry.Operation operation) ->
          Bus_registry.name (Bus_registry.request operation) = name)
        Bus_registry.operations
    with
    | Some operation -> operation
    | None -> Alcotest.failf "%s: no operation %s" file name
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
      ~client_id:"cases"
      ~key:(fun () ->
        incr serial;
        "cases-" ^ string_of_int !serial)
      ~gateway:Unread_gateway.address ~call:(Testing.call testing)
      ~global:
        (List.concat_map
           (fun (name, _, _, _) ->
             let (Bus_registry.Operation operation) = operation name in
             Bus.reply_channels_for operation)
           requests)
      ~on_event:ignore ()
  in
  List.iteri
    (fun index (name, payload, _, settled) ->
      let (Bus_registry.Operation operation) = operation name in
      let correlation_id = "request-" ^ string_of_int index in
      let send () =
        ignore
          (Http_wire.emit (Client.http client) ~client_id:"cases"
             ~correlation_id
             (Bus_registry.request operation)
             (Yojson.Safe.to_string payload))
      in
      let outcome =
        match
          Subscription.request
            (Client.subscription client)
            ~timeout_ms:10_000 ~correlation_id operation ~send
          |> Request_outcome.of_reply
        with
        | Ok value -> (
            match Yojson.Safe.from_string (Bus_registry.encode value) with
            | `Assoc members ->
                `Returns
                  (`Assoc
                     (List.filter (fun (name, _) -> name = "response") members))
            | other -> `Returns other)
        | Error (failure : Request_failure.t) ->
            `Fails (Error_codes.Request_failure_code.code failure.code)
      in
      let said = function
        | `Returns value -> "returns " ^ Yojson.Safe.to_string value
        | `Fails code -> "fails " ^ code
      in
      Alcotest.(check string)
        (Printf.sprintf "%s: request %d settles" file (index + 1))
        (said settled) (said outcome))
    requests;
  Client.close client

(* EVENT-BUS § Trace context on a relayed frame: a frame that carried no
   trace is received in a bus.recv span of its own with no parent, begun
   through the installed OpenTelemetry tracer. The frame is the one the
   backend emits in conformance/sdk/wire/telemetry.json, on a channel other
   than job:claimed, received through the transport. Gives its traceparent
   and tracestate as it is delivered, and as each bus.recv span the client's
   Telemetry.t is handed for it carries them. *)
let received_traceless () =
  let member = step_member "telemetry" in
  let channel, payload =
    match
      List.find_map
        (fun (step : Records.Conformance_step.t) ->
          match step with
          | Backend { backend = Emit; with_ = Some with_; _ } ->
              Some (member "channel" with_, member "payload" with_)
          | _ -> None)
        (wire_case "telemetry").steps
    with
    | Some (`String channel, payload) -> (channel, payload)
    | _ -> Alcotest.fail "telemetry.json: the backend emits no frame"
  in
  let carried =
    Option.map (fun ({ traceparent; tracestate } : Records.Trace_carrier.t) ->
        (traceparent, tracestate))
  in
  let handed = ref [] in
  let telemetry =
    {
      Telemetry.span =
        (fun (span : Telemetry.span) ->
          if span.name = "bus.recv:" ^ channel then
            handed := carried span.trace :: !handed);
      increment = ignore;
    }
  in
  let delivered =
    Eio_mock.Backend.run @@ fun () ->
    Switch.run @@ fun sw ->
    let _, clock = mock_clock () in
    let testing =
      Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel:_ _ ->
          None)
    in
    let session =
      Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
        ~initial_token:(Some "token")
        ~renew:(fun ~holding:_ -> Session.Refused)
        ()
    in
    let delivered = Eio.Stream.create 1 in
    let client =
      Client.connect ~client_timing:Client_timing.client_defaults
        ~transport_timing:Client_timing.transport_defaults ~telemetry ~sw ~clock
        ~session ~client_id:"received"
        ~key:(fun () -> "received-1")
        ~gateway:Unread_gateway.address ~call:(Testing.call testing)
        ~global:Bus_registry.bridged_channels
        ~on_event:(function
          | Ok (Wire_stream.Frame { route; trace; _ })
            when route.channel = channel ->
              Eio.Stream.add delivered (carried trace)
          | _ -> ())
        ()
    in
    let bus = Client.subscription client in
    let rec await_open () =
      match Subscription.state bus with
      | Enums.Connection_state.Open -> ()
      | Closed -> Alcotest.fail "the stream closed"
      | from ->
          ignore (Subscription.await_state_change bus ~from);
          await_open ()
    in
    await_open ();
    Testing.deliver testing channel payload;
    let trace = Eio.Stream.take delivered in
    Client.close client;
    Client.await_closed client;
    trace
  in
  (delivered, !handed)

let carrier = Alcotest.(option (pair string (option string)))

(* (a) With no tracer installed, the frame is delivered in no trace. *)
let received_untraced () =
  let delivered, handed = received_traceless () in
  Alcotest.check carrier "delivered in no trace" None delivered;
  Alcotest.(check (list carrier))
    "its bus.recv span handed to Telemetry.t is in none" [ None ] handed

(* (b) A tracer that records the frame's bus.recv span delivers the frame in
   that span's trace, sampled. *)
let received_recorded () =
  with_tracer Otel.Trace_sampler.always_on (fun recorded ->
      let delivered, handed = received_traceless () in
      Alcotest.(check (list (triple string bool bool)))
        "one root bus.recv consumer span"
        [ ("bus.recv:beckon:focus", true, false) ]
        (List.map root (recorded ()));
      (match delivered with
      | None -> Alcotest.fail "delivered in no trace"
      | Some (traceparent, _) ->
          Alcotest.(check string)
            "delivered in the recorded span's trace"
            (trace_of (List.hd (recorded ())))
            (String.sub traceparent 0 52);
          Alcotest.(check bool)
            "sampled" true
            (int_of_string ("0x" ^ String.sub traceparent 53 2) land 1 = 1));
      Alcotest.(check (list carrier))
        "its bus.recv span handed to Telemetry.t is in that trace" [ delivered ]
        handed)

(* (c) A tracer whose sampler drops the frame's bus.recv span delivers the
   frame in no trace, never the dropped span's ids. *)
let received_dropped () =
  with_tracer Otel.Trace_sampler.always_off (fun recorded ->
      let delivered, handed = received_traceless () in
      Alcotest.(check int) "nothing is recorded" 0 (List.length (recorded ()));
      Alcotest.check carrier "delivered in no trace" None delivered;
      Alcotest.(check (list carrier))
        "its bus.recv span handed to Telemetry.t is in none" [ None ] handed)

(* protocol/specs/src/session/registry-errors-cases.json: a registry reads the
   errors of each session it activates, from the first thing the session said,
   over a factory that builds a scripted session and reads none of them. *)
module Errors_cases = Protocol_data.Session_registry_errors_cases

let session_registry_errors_cases =
  Protocol_data.session_registry_errors_cases Protocol_root.root

let errors_kb =
  decode Models.knowledge_base
    (`Assoc
       [
         ("id", text "kb-a");
         ("label", text "KB A");
         ("did", text "did:web:kb.example.org:kb-a");
         ( "endpoint",
           `Assoc
             [
               ("kind", text "http");
               ("host", text "kb.example.org");
               ("port", `Int 443);
               ("protocol", text "https");
             ] );
       ])

let errors_identity : Records.Connection_identity.t =
  {
    did =
      Result.get_ok (Identifiers.Kb_did.of_string "did:web:kb.example.org:kb-a");
    description =
      decode Models.kb_description
        (`Assoc [ ("name", text "KB A"); ("domain", text "kb.example.org") ]);
  }

let errors_browser ~sw ~clock factory =
  let values = Hashtbl.create 4 in
  let storage = Table_storage.make values in
  R.save_knowledge_bases storage [ errors_kb ];
  R.new_xynolog_browser
    {
      storage;
      clock;
      transport_timing = Client_timing.transport_defaults;
      http = no_issuer;
      sw;
      fresh_id = (fun () -> "kb-fresh");
      factory;
    }

(* The knowledge base's session over the testing transport: the gateway names
   one person, and each renewal records the token it is handed. Its client
   keeps in [persistence] when given one. *)
let scripted_session ~sw ~clock ~handed ?persistence
    (options : R.session_factory_options) =
  let transport =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel:_ _ ->
        None)
  in
  let credentials =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding ->
        handed := !handed @ [ holding ];
        Session.Refused)
      ()
  in
  let content ~meth:_ ~path ~query:_ ~headers:_ ~body:_ =
    match path with
    | "/api/users/me" ->
        ( 200,
          [],
          Eio.Flow.string_source
            {|{"did":"did:web:kb.example.org:users:jo","email":null,"name":"Jo","image":null,"domain":"kb.example.org"}|}
        )
    | "/resources/res-1/annotations" ->
        (200, [], Eio.Flow.string_source {|{"annotations":[],"total":0}|})
    | _ -> Alcotest.fail ("fetches an unexpected path " ^ path)
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock
      ~session:credentials ~client_id:"kb-a"
      ~key:(fun () -> "key")
      ~gateway:Unread_gateway.address
      ~call:(Testing.call ~content transport)
      ?persistence ~global:Bus_registry.bridged_channels ~on_event:ignore ()
  in
  State_units.Session.make ~id:"session-a" ~kb:(kb_target options.kb) client

let saying : Errors_cases.said_item -> Client.said = function
  | Own { own = code } ->
      Own
        {
          code = Option.get (Error_codes.Session.of_code code);
          message = "the session says " ^ code;
        }
  | Transport { transport = code; message } ->
      Transport_failure
        {
          code = Option.get (Error_codes.Transport.of_code code);
          status = None;
          message;
          cause = None;
        }

let registry_errors_case (row : Errors_cases.cases_item) () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let why = row.why in
  let said = List.map saying row.said in
  let opening = match row.while_ with Opening -> true | Active -> false in
  let handed = ref [] in
  let built = ref None in
  let script = Testing.scripted_sessions () in
  Testing.queue_session script "kb-a" (fun options ->
      let session = scripted_session ~sw ~clock ~handed options in
      built := Some (session, options.signals);
      if opening then List.iter (Testing.say_on session) said;
      Ok (session, errors_identity));
  let browser = errors_browser ~sw ~clock (Testing.factory script) in
  let registry_said = ref [] in
  let _release =
    R.errors browser
      ~on_value:(fun (error : Client.session_error) ->
        registry_said :=
          !registry_said @ [ Error_codes.Session.code error.code ])
      ~on_close:ignore
  in
  (match R.activate browser "kb-a" with
  | Ok _ -> ()
  | Error _ -> Alcotest.fail (why ^ ": the registry activated no session"));
  let session, signals = Option.get !built in
  State_units.Session.ready session;
  if not opening then List.iter (Testing.say_on session) said;
  Alcotest.(check (list string))
    (why ^ ": said on the registry's errors")
    row.registry_errors !registry_said;
  Alcotest.(check (list (option string)))
    (why ^ ": tokens a renewal was handed")
    [] !handed;
  Alcotest.(check (option (option string)))
    (why ^ ": said through the signals as a refusal for lack of permission")
    (Option.map Option.some row.permission_denied)
    (Option.map
       (fun (denied : Records.Permission_denied.t) -> denied.detail)
       (State_value.get (State_units.Session_signals.permission_denied signals)));
  R.close browser;
  Client.await_closed (State_units.Session.client session)

(* The closing rows: the session's client keeps in a storage that refuses every
   write. The monotonic clock never moves, so the save a read leaves owed is
   still waiting out its debounce as the close begins. *)
let registry_closing (row : Errors_cases.closing_item) () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let why = row.why in
  let refusing =
    Storage.make
      ~get:(fun _ -> None)
      ~update:(fun _ _ -> failwith "the storage refuses every write")
      ()
  in
  let persistence =
    { Storage_persister.storage = refusing; kb_id = "kb-a"; person_key = "jo" }
  in
  let handed = ref [] in
  let built = ref None in
  let script = Testing.scripted_sessions () in
  Testing.queue_session script "kb-a" (fun options ->
      let session = scripted_session ~sw ~clock ~handed ~persistence options in
      built := Some session;
      Ok (session, errors_identity));
  let browser = errors_browser ~sw ~clock (Testing.factory script) in
  let registry_said = ref [] in
  let ended = ref false in
  let _release =
    R.errors browser
      ~on_value:(fun (error : Client.session_error) ->
        registry_said :=
          !registry_said @ [ Error_codes.Session.code error.code ])
      ~on_close:(fun () -> ended := true)
  in
  (match R.activate browser "kb-a" with
  | Ok _ -> ()
  | Error _ -> Alcotest.fail (why ^ ": the registry activated no session"));
  let session = Option.get !built in
  State_units.Session.ready session;
  let client = State_units.Session.client session in
  (if row.owed then
     let resource = Result.get_ok (Identifiers.Resource_id.of_string "res-1") in
     match Client.fresh (Client.Browse.annotations client resource) with
     | Ok _ -> ()
     | Error _ -> Alcotest.fail (why ^ ": the read the save is owed for failed"));
  let before = List.length !registry_said in
  R.close browser;
  Alcotest.(check bool) (why ^ ": the registry's errors end") true !ended;
  Alcotest.(check (list string))
    (why ^ ": said on the registry's errors as it closed")
    row.registry_errors
    (List.filteri (fun index _ -> index >= before) !registry_said);
  Client.await_closed client

(* A factory that cannot build the knowledge base's session: the registry says
   so on its errors, and the activation is unavailable for the factory's
   reason. *)
let registry_construct_failed () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let script = Testing.scripted_sessions () in
  let unavailable =
    {
      Client.code = Error_codes.Session.Construct_failed;
      message = "The knowledge base is unavailable";
    }
  in
  Testing.queue_session script "kb-a" (fun _ -> Error unavailable);
  let browser = errors_browser ~sw ~clock (Testing.factory script) in
  let registry_said = ref [] in
  let _release =
    R.errors browser
      ~on_value:(fun (error : Client.session_error) ->
        registry_said :=
          !registry_said @ [ Error_codes.Session.code error.code ])
      ~on_close:ignore
  in
  (match R.activate browser "kb-a" with
  | Error (R.Unavailable refused) when refused = unavailable -> ()
  | _ ->
      Alcotest.fail
        "an activation whose factory failed was not unavailable for its reason");
  Alcotest.(check (list string))
    "said on the registry's errors"
    [ Error_codes.Session.(code Construct_failed) ]
    !registry_said;
  R.close browser

(* A registry that has closed builds no session. *)
let registry_closed_activation () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let built = ref false in
  let browser =
    errors_browser ~sw ~clock (fun _ ->
        built := true;
        Error
          {
            Client.code = Error_codes.Session.Construct_failed;
            message = "A session built after the close";
          })
  in
  R.close browser;
  (match R.activate browser "kb-a" with
  | Error R.Superseded -> ()
  | _ -> Alcotest.fail "an activation after the registry closed was not over");
  Alcotest.(check bool) "a session built after the close" false !built

(* An entry of registry-cases.json's, each id at one address with a did of its
   own. *)
let case_did id = "did:web:kb.example.org:" ^ id

let case_kb id =
  decode Models.knowledge_base
    (`Assoc
       [
         ("id", text id);
         ("label", text id);
         ("did", text (case_did id));
         ( "endpoint",
           `Assoc
             [
               ("kind", text "http");
               ("host", text "kb.example.org");
               ("port", `Int 443);
               ("protocol", text "https");
             ] );
       ])

(* A session of a case's entry, which reports the entry's did; each built is
   kept in [built]. *)
let case_factory ~sw ~clock built (options : R.session_factory_options) =
  let id = (Records.Knowledge_base.of_model options.kb).id in
  let session = scripted_session ~sw ~clock ~handed:(ref []) options in
  built := session :: !built;
  Ok
    ( session,
      {
        errors_identity with
        did = Result.get_ok (Identifiers.Kb_did.of_string (case_did id));
      } )

let case_registry ~sw ~clock ~http storage factory =
  R.new_xynolog_browser
    {
      storage;
      clock;
      transport_timing = Client_timing.transport_defaults;
      http;
      sw;
      fresh_id = (fun () -> "kb-fresh");
      factory;
    }

(* A sign-in stored for a case's entry, its access token [access]. *)
let case_revocation_endpoint = "https://issuer.example/revoke"

(* A sign-in stored for a case's entry, its access token [access] and its
   refresh token the entry's own, revocable at [case_revocation_endpoint]. *)
let case_sign_in ~access storage id =
  R.store_session storage id
    {
      access = Records.Access_token.Access_token (access ^ "-" ^ id);
      refresh = "refresh-" ^ id;
      client_id = "script";
      token_endpoint = "https://issuer.example/token";
      revocation_endpoint = Some case_revocation_endpoint;
      person_key = None;
    }

let ended built =
  List.iter
    (fun session -> Client.await_closed (State_units.Session.client session))
    !built

(* session/registry-cases.json's activations: an id the registry holds an
   entry of is activated and kept as the active one; any other is refused,
   naming it, and nothing the registry holds or keeps changes. *)
let registry_activation (row : Registry_cases.activations_item) () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let why = row.why in
  let values = Hashtbl.create 4 in
  let storage = Table_storage.make values in
  R.save_knowledge_bases storage (List.map case_kb row.registered);
  Option.iter (Storage.set storage R.active_key) row.active;
  let kept = List.sort compare (List.of_seq (Hashtbl.to_seq values)) in
  let built = ref [] in
  let browser =
    case_registry ~sw ~clock ~http:no_issuer storage
      (case_factory ~sw ~clock built)
  in
  (match (R.activate browser row.activates, row.refused) with
  | Ok _, false -> ()
  | Error (R.Unknown_kb { kb_id }), true ->
      Alcotest.(check string) (why ^ ": the id refused") row.activates kb_id
  | Ok _, true -> Alcotest.fail (why ^ ": the id was activated")
  | Error _, _ -> Alcotest.fail (why ^ ": the activation failed otherwise"));
  Alcotest.(check (option string))
    (why ^ ": the active id after")
    row.active_after (R.active_id browser);
  Alcotest.(check (list string))
    (why ^ ": the knowledge bases held")
    row.registered
    (List.map
       (fun held -> (Records.Knowledge_base.of_model held).id)
       (R.knowledge_bases browser));
  if row.refused then (
    Alcotest.(check (list string))
      (why ^ ": the factory built nothing")
      []
      (List.map (fun _ -> "a session") !built);
    Alcotest.(check bool)
      (why ^ ": what the registry keeps is as it was")
      true
      (List.sort compare (List.of_seq (Hashtbl.to_seq values)) = kept));
  R.close browser;
  ended built

(* session/registry-cases.json's forgets: a sign-out or a removal forgets an
   id the registry holds an entry of or a sign-in is stored for, a sign-out
   leaving the entry and a removal taking it; any other is refused, naming it,
   and nothing the registry holds or keeps changes. Each sign-in it forgets,
   an id of [stored] not of [storedAfter], is revoked at its issuer, as the
   client it was issued to, and no other is. *)
let registry_forget (row : Registry_cases.forgets_item) () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let revoked = ref [] in
  let issuer (request : OAuth.request) =
    Alcotest.(check (pair string string))
      (row.why ^ ": a revocation, at the stored sign-in's endpoint")
      ("POST", case_revocation_endpoint)
      (request.meth, request.url);
    Alcotest.(check (option string))
      (row.why ^ ": the client the sign-in was issued to")
      (Some "script")
      (List.assoc_opt "client_id" request.form);
    revoked := List.assoc "token" request.form :: !revoked;
    (200, "")
  in
  let why = row.why in
  let values = Hashtbl.create 4 in
  let storage = Table_storage.make values in
  R.save_knowledge_bases storage (List.map case_kb row.registered);
  List.iter (case_sign_in ~access:"access" storage) row.stored;
  Option.iter (Storage.set storage R.active_key) row.active;
  let kept () = List.sort compare (List.of_seq (Hashtbl.to_seq values)) in
  let before = kept () in
  let browser =
    case_registry ~sw ~clock ~http:issuer storage (fun _ ->
        Alcotest.fail (why ^ ": a session was built"))
  in
  let forget =
    match row.by with Sign_out -> R.sign_out | Removal -> R.remove
  in
  (match (forget browser row.forgets, row.refused) with
  | Ok (), false -> ()
  | Error (R.Unknown_kb { kb_id }), true ->
      Alcotest.(check string) (why ^ ": the id refused") row.forgets kb_id
  | Ok (), true -> Alcotest.fail (why ^ ": the id was forgotten")
  | Error _, false -> Alcotest.fail (why ^ ": the id was refused"));
  Alcotest.(check (list string))
    (why ^ ": the knowledge bases held")
    row.registered_after
    (List.map
       (fun held -> (Records.Knowledge_base.of_model held).id)
       (R.knowledge_bases browser));
  Alcotest.(check (list string))
    (why ^ ": the sign-ins stored")
    (List.sort compare row.stored_after)
    (List.sort compare
       (List.filter_map
          (fun (key, _) -> R.kb_of_session_key key)
          (List.of_seq (Hashtbl.to_seq values))));
  Alcotest.(check (option string))
    (why ^ ": the active id after")
    row.active_after (R.active_id browser);
  if row.refused then
    Alcotest.(check bool)
      (why ^ ": what the registry keeps is as it was")
      true
      (kept () = before);
  Alcotest.(check (list string))
    (why ^ ": the sign-ins revoked")
    (List.map
       (fun id -> "refresh-" ^ id)
       (List.sort compare
          (List.filter
             (fun id -> not (List.mem id row.stored_after))
             row.stored)))
    (List.sort compare !revoked);
  R.close browser

(* A registry's revocation is a best effort in the background
   (specs/src/client/surface.json's registry module): a sign-in that states no
   revocation endpoint is revoked nowhere; a sign-out returns while its issuer
   has not answered, and a removal while its issuer refuses, each with what it
   holds and keeps then what it would be had the issuer revoked; and what the
   issuer answers after, or its silence, changes none of it. *)
let registry_revocation_best_effort () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono, clock = mock_clock () in
  let values = Hashtbl.create 4 in
  let storage = Table_storage.make values in
  R.save_knowledge_bases storage (List.map case_kb [ "kb-a"; "kb-b" ]);
  case_sign_in ~access:"access" storage "kb-a";
  R.store_session storage "kb-b"
    {
      access = Records.Access_token.Access_token "access-kb-b";
      refresh = "refresh-kb-b";
      client_id = "script";
      token_endpoint = "https://issuer.example/token";
      revocation_endpoint = None;
      person_key = None;
    };
  let asked = ref 0 and answer = ref `Silent in
  let issuer (_ : OAuth.request) =
    incr asked;
    match !answer with
    | `Silent -> Fiber.await_cancel ()
    | `Refuses -> (503, {|{"error":"temporarily_unavailable"}|})
  in
  let browser =
    case_registry ~sw ~clock ~http:issuer storage (fun _ ->
        Alcotest.fail "a session was built")
  in
  let kept () = List.sort compare (List.of_seq (Hashtbl.to_seq values)) in
  let stored () =
    List.sort compare
      (List.filter_map
         (fun (key, _) -> R.kb_of_session_key key)
         (List.of_seq (Hashtbl.to_seq values)))
  in
  Alcotest.(check bool)
    "kb-b is signed out of" true
    (R.sign_out browser "kb-b" = Ok ());
  Alcotest.(check int) "a sign-in with no endpoint is revoked nowhere" 0 !asked;
  (* The sign-out returns while its issuer sits silent on the revocation it
     was asked for. *)
  Alcotest.(check bool)
    "kb-a is signed out of" true
    (R.sign_out browser "kb-a" = Ok ());
  Alcotest.(check int) "its issuer is asked to revoke it" 1 !asked;
  Alcotest.(check (list string)) "no sign-in stays stored" [] (stored ());
  let signed_out = kept () in
  pass mono clock (Client_timing.transport_defaults.http_request_timeout_ms + 1);
  Alcotest.(check bool)
    "the silent issuer's revocation, given up, changes nothing kept" true
    (kept () = signed_out);
  case_sign_in ~access:"again" storage "kb-a";
  answer := `Refuses;
  Alcotest.(check bool) "kb-a is removed" true (R.remove browser "kb-a" = Ok ());
  Alcotest.(check int) "its issuer is asked to revoke it" 2 !asked;
  let removed = kept () in
  Alcotest.(check (list string))
    "the entry is gone, the other kept" [ "kb-b" ]
    (List.map
       (fun held -> (Records.Knowledge_base.of_model held).id)
       (R.knowledge_bases browser));
  Alcotest.(check (list string)) "no sign-in stays stored" [] (stored ());
  pass mono clock (Client_timing.transport_defaults.http_request_timeout_ms + 1);
  Alcotest.(check bool)
    "the refusing issuer changes nothing kept" true
    (kept () = removed);
  R.close browser

let ids_of kbs =
  List.map (fun held -> (Records.Knowledge_base.of_model held).id) kbs

let holds_session browser = Option.is_some (R.active_client browser)

(* session/registry-cases.json's writtenElsewhere: another context's writes of
   the storage the registry is made over. The shared storage tells a context
   what another writes in the writer's fiber, and the registry answers there,
   an activation to its end: once the other context's writes are made, it has
   answered all of them. *)
let registry_written_elsewhere (row : Registry_cases.written_elsewhere_item) ()
    =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let why = row.why in
  let shared = Testing.shared_storage () in
  let here = Testing.storage_context shared in
  let there = Testing.storage_context shared in
  R.save_knowledge_bases here (List.map case_kb row.registered);
  List.iter (case_sign_in ~access:"access" here) row.stored;
  Option.iter (Storage.set here R.active_key) row.active;
  let built = ref [] and revoked = ref 0 in
  let issuer (_ : OAuth.request) =
    incr revoked;
    (200, "")
  in
  let browser =
    case_registry ~sw ~clock ~http:issuer here (case_factory ~sw ~clock built)
  in
  (* Its session of [active] is open when a sign-in is stored for it: a
     registry opens none until it is asked to. *)
  Option.iter
    (fun active ->
      if List.mem active row.stored then
        match R.activate browser active with
        | Ok _ -> ()
        | Error _ -> Alcotest.fail (why ^ ": the active one was not activated"))
    row.active;
  Alcotest.(check (option string))
    (why ^ ": the active id before")
    row.active (R.active_id browser);
  Alcotest.(check bool)
    (why ^ ": a session held before")
    (Option.fold ~none:false
       ~some:(fun id -> List.mem id row.stored)
       row.active)
    (holds_session browser);
  List.iter
    (fun id ->
      if not (List.mem id row.stored_then) then
        Storage.delete there (R.session_key id))
    row.stored;
  List.iter
    (fun id ->
      if not (List.mem id row.stored) then
        case_sign_in ~access:"elsewhere" there id)
    row.stored_then;
  if row.registered_then <> row.registered then
    R.save_knowledge_bases there (List.map case_kb row.registered_then);
  (if row.active_then <> row.active then
     match row.active_then with
     | Some id -> Storage.set there R.active_key id
     | None -> Storage.delete there R.active_key);
  List.iter (case_sign_in ~access:"rewritten" there) row.rewritten;
  Alcotest.(check (list string))
    (why ^ ": the knowledge bases held")
    row.registered_after
    (ids_of (R.knowledge_bases browser));
  Alcotest.(check (option string))
    (why ^ ": the active id after")
    row.active_after (R.active_id browser);
  Alcotest.(check bool)
    (why ^ ": a session held after")
    row.session_after (holds_session browser);
  (* It keeps under [active_key] only an activation of its own: another
     context's write of it stays. *)
  Alcotest.(check (option string))
    (why ^ ": the active id kept")
    (if row.active_after <> row.active then row.active_after
     else row.active_then)
    (Storage.get here R.active_key);
  (* A sign-in another context forgets is that context's to revoke. *)
  Alcotest.(check int) (why ^ ": the sign-ins revoked") 0 !revoked;
  R.close browser;
  ended built

(* Storage holding kb-a registered, signed in to and active, and [key] holding
   [kept] for it; the registry made over it, with kb-a's session open; and
   another context of the storage. *)
let signed_in_to ~sw ~clock built key kept =
  let shared = Testing.shared_storage () in
  let here = Testing.storage_context shared in
  R.save_knowledge_bases here [ case_kb "kb-a" ];
  case_sign_in ~access:"access" here "kb-a";
  Storage.set here R.active_key "kb-a";
  Storage.set here key (Yojson.Safe.to_string (`Assoc kept));
  let browser =
    case_registry ~sw ~clock ~http:no_issuer here
      (case_factory ~sw ~clock built)
  in
  (match R.activate browser "kb-a" with
  | Ok _ -> ()
  | Error _ -> Alcotest.fail "kb-a was not activated");
  (browser, Testing.storage_context shared)

(* Another context writing [written] under [key], or deleting it for none. *)
let write_elsewhere there key = function
  | Some written -> Storage.set there key written
  | None -> Storage.delete there key

let resource_ids = List.map (fun (tab : Records.Open_resource.t) -> tab.id)

(* session/registry-cases.json's openWrittenElsewhere. *)
let registry_open_written_elsewhere
    (row : Registry_cases.open_written_elsewhere_item) () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let built = ref [] in
  let browser, there =
    signed_in_to ~sw ~clock built R.open_resources_by_kb_key
      [ ("kb-a", `List row.open_) ]
  in
  Alcotest.(check (list string))
    (row.why ^ ": shown before")
    (List.map (string "id") row.open_)
    (resource_ids (R.open_resources browser ~kb_id:"kb-a"));
  write_elsewhere there R.open_resources_by_kb_key row.written;
  Alcotest.(check (list string))
    (row.why ^ ": shown after")
    row.shown
    (resource_ids (R.open_resources browser ~kb_id:"kb-a"));
  R.close browser;
  ended built

(* session/registry-cases.json's viewedWrittenElsewhere. *)
let registry_viewed_written_elsewhere
    (row : Registry_cases.viewed_written_elsewhere_item) () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let built = ref [] in
  let browser, there =
    signed_in_to ~sw ~clock built R.last_viewed_resource_by_kb_key
      (Option.to_list
         (Option.map (fun viewed -> ("kb-a", text viewed)) row.viewed))
  in
  Alcotest.(check (option string))
    (row.why ^ ": last viewed before")
    row.viewed
    (R.last_viewed browser ~kb_id:"kb-a");
  write_elsewhere there R.last_viewed_resource_by_kb_key row.written;
  Alcotest.(check (option string))
    (row.why ^ ": last viewed after")
    row.viewed_after
    (R.last_viewed browser ~kb_id:"kb-a");
  R.close browser;
  ended built

let refusal index = "refusal " ^ string_of_int index

(* A client's errors keep the latest failures of its transport for their first
   reader: here each a refusal of the gateway's health. *)
let client_errors_kept () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let transport =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel:_ _ ->
        None)
  in
  let refused = ref 0 in
  let content ~meth:_ ~path ~query:_ ~headers:_ ~body:_ =
    match path with
    | "/api/health" ->
        incr refused;
        ( 403,
          [],
          Eio.Flow.string_source
            (Yojson.Safe.to_string
               (`Assoc [ ("error", text (refusal !refused)) ])) )
    | _ -> Alcotest.fail ("fetches an unexpected path " ^ path)
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"client-a"
      ~key:(fun () -> "key")
      ~gateway:Unread_gateway.address
      ~call:(Testing.call ~content transport)
      ~global:Bus_registry.bridged_channels ~on_event:ignore ()
  in
  let refuse () =
    match Http_wire.health (Client.http client) with
    | _ -> Alcotest.fail "a refusal of the gateway's health was taken as health"
    | exception Http_wire.Failed _ -> ()
  in
  for _ = 1 to kept + 3 do
    refuse ()
  done;
  let heard said =
    match (said : Client.said) with
    | Transport_failure
        {
          code = Error_codes.Transport.Forbidden;
          status = Some 403;
          message;
          _;
        } ->
        message
    | Transport_failure _ ->
        Alcotest.fail "a refusal was said as other than a lack of permission"
    | Own _ -> Alcotest.fail "the client said an error of its own"
  in
  let first = ref [] and later = ref [] and ended = ref [] in
  let _release =
    Client.errors client
      ~on_value:(fun said -> first := !first @ [ heard said ])
      ~on_close:(fun () -> ended := "first" :: !ended)
  in
  let _release =
    Client.errors client
      ~on_value:(fun said -> later := !later @ [ heard said ])
      ~on_close:(fun () -> ended := "later" :: !ended)
  in
  let latest = List.init kept (fun index -> refusal (index + 4)) in
  Alcotest.(check (list string))
    "the first reader hears the latest kept in order, the oldest dropped" latest
    !first;
  Alcotest.(check (list string))
    "a later reader hears nothing said before it" [] !later;
  refuse ();
  let after = refusal (kept + 4) in
  Alcotest.(check (list string))
    "a later reader hears what is said after" [ after ] !later;
  Alcotest.(check (list string))
    "the first reader hears what is said after" (latest @ [ after ]) !first;
  Client.close client;
  Alcotest.(check (list string))
    "each reader hears the end" [ "first"; "later" ] (List.sort compare !ended);
  let told_end = ref false in
  let _release =
    Client.errors client
      ~on_value:(fun _ -> Alcotest.fail "a reader after the end heard an error")
      ~on_close:(fun () -> told_end := true)
  in
  Alcotest.(check bool)
    "a reader after the end hears only the end" true !told_end;
  Client.await_closed client

(* A registry's errors keep the latest of its sessions' own errors for their
   first reader. *)
let registry_errors_kept () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let handed = ref [] in
  let built = ref None in
  let script = Testing.scripted_sessions () in
  Testing.queue_session script "kb-a" (fun options ->
      let session = scripted_session ~sw ~clock ~handed options in
      built := Some session;
      Ok (session, errors_identity));
  let browser = errors_browser ~sw ~clock (Testing.factory script) in
  (match R.activate browser "kb-a" with
  | Ok _ -> ()
  | Error _ -> Alcotest.fail "the registry activated no session");
  let session = Option.get !built in
  State_units.Session.ready session;
  let said = ref 0 in
  let say () =
    incr said;
    Testing.say_on session
      (Own { code = Error_codes.Session.Save_refused; message = refusal !said })
  in
  for _ = 1 to kept + 3 do
    say ()
  done;
  let first = ref [] and later = ref [] and ended = ref [] in
  let _release =
    R.errors browser
      ~on_value:(fun (error : Client.session_error) ->
        first := !first @ [ error.message ])
      ~on_close:(fun () -> ended := "first" :: !ended)
  in
  let _release =
    R.errors browser
      ~on_value:(fun (error : Client.session_error) ->
        later := !later @ [ error.message ])
      ~on_close:(fun () -> ended := "later" :: !ended)
  in
  let latest = List.init kept (fun index -> refusal (index + 4)) in
  Alcotest.(check (list string))
    "the first reader hears the latest kept in order, the oldest dropped" latest
    !first;
  Alcotest.(check (list string))
    "a later reader hears nothing said before it" [] !later;
  say ();
  let after = refusal (kept + 4) in
  Alcotest.(check (list string))
    "a later reader hears what is said after" [ after ] !later;
  Alcotest.(check (list string))
    "the first reader hears what is said after" (latest @ [ after ]) !first;
  R.close browser;
  Alcotest.(check (list string))
    "each reader hears the end" [ "first"; "later" ] (List.sort compare !ended);
  let told_end = ref false in
  let _release =
    R.errors browser
      ~on_value:(fun _ -> Alcotest.fail "a reader after the end heard an error")
      ~on_close:(fun () -> told_end := true)
  in
  Alcotest.(check bool)
    "a reader after the end hears only the end" true !told_end;
  Client.await_closed (State_units.Session.client session)

(* What the knowledge base answers browse:kb-requested with: a failure that is
   a refusal ([bus.rejected], a code the wire does not list among them) is
   [Not_reported], and any other failure is [Unreachable], as is a result whose
   response is no KbDescription. *)
let describe_refused () =
  let described reply =
    Eio_mock.Backend.run @@ fun () ->
    Switch.run @@ fun sw ->
    let _, clock = mock_clock () in
    let transport =
      Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel:_ _ ->
          Some reply)
    in
    let session =
      Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
        ~initial_token:(Some "token")
        ~renew:(fun ~holding:_ -> Session.Refused)
        ()
    in
    let client =
      Client.connect ~client_timing:Client_timing.client_defaults
        ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
        ~client_id:"kb-a"
        ~key:(fun () -> "key")
        ~gateway:Unread_gateway.address ~call:(Testing.call transport)
        ~global:Bus_registry.bridged_channels ~on_event:ignore ()
    in
    Fun.protect
      ~finally:(fun () ->
        Client.close client;
        Client.await_closed client;
        Session.close session)
      (fun () -> R.describe_connection client)
  in
  let unverifiable =
    Alcotest.testable
      (fun f code ->
        Format.pp_print_string f (Error_codes.Kb_identity.code code))
      ( = )
  in
  let check why expected failure =
    Alcotest.(check (result reject unverifiable))
      why (Error expected)
      (described ("browse:kb-failed", failure))
  in
  Alcotest.(check (result reject unverifiable))
    "a result whose response is no KbDescription"
    (Error Error_codes.Kb_identity.Unreachable)
    (described
       ("browse:kb-result", `Assoc [ ("response", `Assoc [ ("name", `Int 1) ]) ]));
  check "a failure with no code" Error_codes.Kb_identity.Not_reported
    (`Assoc [ ("message", `String "no identity") ]);
  check "a failure with a code the wire does not list"
    Error_codes.Kb_identity.Not_reported
    (`Assoc
       [ ("code", `String "a-later-code"); ("message", `String "no identity") ]);
  check "a failure with a code of its own" Error_codes.Kb_identity.Unreachable
    (`Assoc
       [ ("code", `String "peer-unavailable"); ("message", `String "starting") ])

let () =
  Alcotest.run "OCaml registry"
    [
      ( "registry",
        [
          Alcotest.test_case "shared cases" `Quick shared;
          Alcotest.test_case "shared gateway origins" `Quick gateway_urls;
          Alcotest.test_case "verified sign-in" `Quick sign_in;
          Alcotest.test_case "what a sign-in's person believed" `Quick
            sign_in_belief;
          Alcotest.test_case "an identity the knowledge base refuses" `Quick
            describe_refused;
          Alcotest.test_case "durable redirect and replay" `Quick redirect;
          Alcotest.test_case "a stored session is the table's" `Quick
            stored_session_census;
          Alcotest.test_case
            "a kept knowledge base read past what it does not name" `Quick
            kept_knowledge_base_read_past;
          Alcotest.test_case "an open resource is the table's" `Quick
            open_resource_census;
          Alcotest.test_case "a refused write leaves the registry usable" `Quick
            refused_write;
          Alcotest.test_case "session unit and durable renewal" `Quick
            (session_unit `Accept);
          Alcotest.test_case "startup refuses once then confirms" `Quick
            (session_unit `Renew);
          Alcotest.test_case "startup rejects a renewed credential" `Quick
            (session_unit `Reject);
          Alcotest.test_case "a session told not to validate asks nobody" `Quick
            (session_unit `Unasked);
        ] );
      ("clock", [ Alcotest.test_case "shared cases" `Quick controlled ]);
      ( "queries",
        [ Alcotest.test_case "refused by the bus" `Quick query_refused ] );
      ( "a frame received in no trace",
        [
          Alcotest.test_case "with no tracer installed, none" `Quick
            received_untraced;
          Alcotest.test_case "recorded, its bus.recv span's" `Quick
            received_recorded;
          Alcotest.test_case "dropped by the sampler, none" `Quick
            received_dropped;
        ] );
      ( "numbers",
        [
          Alcotest.test_case "a number is written back as every SDK writes it"
            `Quick numbers_written_back;
        ] );
      ( "asking the queue",
        [
          Alcotest.test_case "a cancel the store fails keeps its words" `Quick
            job_cancel_failed;
          Alcotest.test_case "a page of the queue's jobs" `Quick jobs_listed;
          Alcotest.test_case "the wire case failure-codes" `Quick
            (wire_request_case "failure-codes");
          Alcotest.test_case "the wire case job-cancel-outcomes" `Quick
            (wire_request_case "job-cancel-outcomes");
        ] );
      ( "registry errors",
        List.map
          (fun (row : Errors_cases.cases_item) ->
            Alcotest.test_case
              (Errors_cases.while__value row.while_ ^ ": " ^ row.why)
              `Quick (registry_errors_case row))
          session_registry_errors_cases.cases
        @ List.map
            (fun (row : Errors_cases.closing_item) ->
              Alcotest.test_case ("closing: " ^ row.why) `Quick
                (registry_closing row))
            session_registry_errors_cases.closing
        @ [
            Alcotest.test_case "a client's errors kept for the first reader"
              `Quick client_errors_kept;
            Alcotest.test_case "a registry's errors kept for the first reader"
              `Quick registry_errors_kept;
            Alcotest.test_case "a session its factory could not build" `Quick
              registry_construct_failed;
            Alcotest.test_case "an activation after the registry closed" `Quick
              registry_closed_activation;
          ] );
      ( "registry activations",
        List.map
          (fun (row : Registry_cases.activations_item) ->
            Alcotest.test_case row.why `Quick (registry_activation row))
          session_registry_cases.activations );
      ( "registry forgets",
        List.map
          (fun (row : Registry_cases.forgets_item) ->
            Alcotest.test_case
              (Registry_cases.by_value row.by ^ ": " ^ row.why)
              `Quick (registry_forget row))
          session_registry_cases.forgets
        @ [
            Alcotest.test_case "revocation is a best effort in the background"
              `Quick registry_revocation_best_effort;
          ] );
      ( "registry written elsewhere",
        List.map
          (fun (row : Registry_cases.written_elsewhere_item) ->
            Alcotest.test_case row.why `Quick (registry_written_elsewhere row))
          session_registry_cases.written_elsewhere
        @ List.map
            (fun (row : Registry_cases.open_written_elsewhere_item) ->
              Alcotest.test_case ("open: " ^ row.why) `Quick
                (registry_open_written_elsewhere row))
            session_registry_cases.open_written_elsewhere
        @ List.map
            (fun (row : Registry_cases.viewed_written_elsewhere_item) ->
              Alcotest.test_case ("viewed: " ^ row.why) `Quick
                (registry_viewed_written_elsewhere row))
            session_registry_cases.viewed_written_elsewhere );
    ]
