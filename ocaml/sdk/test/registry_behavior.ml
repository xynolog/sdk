open Eio.Std
open Xynolog
module R = Registry
module D = Discovery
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

module Registry_cases = Xynolog.Protocol_data.Session_registry_cases

let session_registry_cases =
  Xynolog.Protocol_data.session_registry_cases Protocol_root.root

module Gateway_cases = Xynolog.Protocol_data.Session_gateway_url_cases

let session_gateway_url_cases =
  Xynolog.Protocol_data.session_gateway_url_cases Protocol_root.root

module Clock_cases = Xynolog.Protocol_data.Client_clock_cases

let client_clock_cases =
  Xynolog.Protocol_data.client_clock_cases Protocol_root.root

module Timing = Xynolog.Protocol_data.Client_timing

let client_timing = Xynolog.Protocol_data.client_timing Protocol_root.root
let sdk_suite = Protocol_data.sdk_suite Protocol_root.root
let worker_suite = Protocol_data.worker_suite Protocol_root.root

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

let discovery () =
  let parse = D.parse_discovery_document in
  let absent reason =
    Records.Discovery_state.Absent
      { Records.Discovery_absent.reason; diagnostic = None }
  in
  assert (
    parse {|{"version":1,"kbs":[]}|}
    = Records.Discovery_state.Managed { kbs = [] });
  assert (
    parse {|{"version":2,"kbs":[]}|}
    = absent Enums.Discovery_absent_reason.Unsupported_version);
  assert (parse "html" = absent Enums.Discovery_absent_reason.Not_json);
  assert (
    parse {|{"version":1,"kbs":[{}]}|}
    = absent Enums.Discovery_absent_reason.Invalid);
  let entry port name =
    Printf.sprintf
      {|{"host":"localhost","port":%d,"did":"did:web:kb.example","managedBy":"xynolog-launcher","placement":"local","siteName":"%s"}|}
      port name
  in
  let document entries =
    parse ("{\"version\":1,\"kbs\":[" ^ String.concat "," entries ^ "]}")
  in
  let a = entry 4010 "Local" and b = entry 4011 "Forward" in
  assert (D.discovery_diff (Some (document [ a; b ])) (document [ b; a ]) = None);
  let changed =
    Option.get
      (D.discovery_diff
         (Some (document [ a; b ]))
         (document [ entry 4010 "New"; a ]))
  in
  assert (List.length changed.updated = 2);
  assert (List.length changed.removed = 1);
  assert (changed.duplicated = [ "localhost:4010" ]);
  assert (
    D.text_discovery (fun () -> None) ()
    = Records.Discovery_read.Absent
        { reason = Enums.Discovery_absent_reason.Not_found; diagnostic = None })

(* A launcher's document the fetch does not serve within the caller's request
   timeout is unreadable, and the read after it asks with no tag. *)
let unanswered_discovery () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono = Eio_mock.Clock.Mono.make () in
  let clock =
    Clock.make ~monotonic:mono ~wall:(Eio_mock.Clock.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let timing =
    {
      Client_timing.transport_defaults with
      Client_timing.http_request_timeout_ms = 1234;
    }
  in
  let tags = ref [] in
  let read =
    D.http_discovery ~clock ~timing (fun ~etag ->
        tags := etag :: !tags;
        match etag with
        | None -> (200, Some "first", {|{"version":1,"kbs":[]}|})
        | Some _ -> Fiber.await_cancel ())
  in
  ignore (read ());
  let at milliseconds =
    Mtime.of_uint64_ns (Int64.of_int (milliseconds * 1_000_000))
  in
  let unread = Fiber.fork_promise ~sw read in
  Eio_mock.Clock.Mono.set_time mono (at 1233);
  Fiber.yield ();
  Alcotest.(check bool)
    "unread before the caller's timeout" false
    (Promise.is_resolved unread);
  Eio_mock.Clock.Mono.set_time mono (at 1234);
  assert (
    Promise.await_exn unread
    = Records.Discovery_read.Absent
        { reason = Enums.Discovery_absent_reason.Unreadable; diagnostic = None });
  ignore (read ());
  Alcotest.(check (list (option string)))
    "tags asked with"
    [ None; Some "first"; None ]
    (List.rev !tags)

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

(* Discovery and deviceGrant rows from client/clock-cases.json. *)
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
      | Clock_cases.Discovery ->
          let _release =
            D.subscribe_discovery ~sw ~clock
              (fun () ->
                incr count;
                if !count = 1 then Records.Discovery_read.Managed { kbs = [] }
                else Unchanged)
              ~on_change:ignore
          in
          ()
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
      | ( Clock_cases.Held_job_stall | Clock_cases.Invalidation_window
        | Clock_cases.Job_follower | Clock_cases.Job_poll
        | Clock_cases.Job_poll_timeout ) as subject -> (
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
              {|{"response":{"status":"running","metadata":{"id":"job-1","type":"mark","userId":"did:web:kb.example:users:one","created":"2026-01-01T00:00:00Z","revision":2,"retryCount":0,"maxRetries":3},"params":{"resourceId":"res-1","motivation":"highlighting"},"startedAt":"2026-01-01T00:00:01Z","progress":{}}}|}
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
              | "job:create" ->
                  answer "job:created" (read {|{"response":{"jobId":"job-1"}}|})
              | "job:status-requested" ->
                  if subject <> Clock_cases.Job_poll_timeout then incr count;
                  answer "job:status-result" running_job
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
          | Clock_cases.Job_follower ->
              let params =
                Records.Mark_job_params.of_model
                  (Result.get_ok
                     (Models.decode Models.mark_job_params
                        {|{"motivation":"highlighting"}|}))
              in
              let _release =
                Client.Mark.delegate client resource params ~on_report:ignore
                  ~on_failure:(fun failure ->
                    failwith
                      (Error_codes.Delegation_failure_code.code
                         failure.Delegation.code))
                  ~on_close:ignore ()
              in
              act :=
                fun () ->
                  frame "job:report-progress"
                    (read
                       {|{"resourceId":"res-1","jobId":"job-1","jobType":"mark","percentage":10,"progress":{"percentage":10}}|})
          | Clock_cases.Job_poll | Clock_cases.Job_poll_timeout ->
              let job = Result.get_ok (Identifiers.Job_id.of_string "job-1") in
              Fiber.fork_daemon ~sw (fun () ->
                  (match
                     ( subject,
                       Client.Job.poll_until_complete client ~on_status:ignore
                         job )
                   with
                  | ( Clock_cases.Job_poll_timeout,
                      Error
                        {
                          Request_failure.code =
                            `Bus_request Error_codes.Bus_request.Timeout;
                          _;
                        } ) ->
                      incr count
                  | Clock_cases.Job_poll_timeout, _ ->
                      Alcotest.fail "the poll did not time out"
                  | _ -> ());
                  `Stop_daemon)
          | _ ->
              let filter =
                Result.get_ok
                  (Models.decode Models.job_filter
                     {|{"jobType":"mark","params":{"motivation":"highlighting"}}|})
              in
              let claims = Claims.make client [ filter ] in
              let _release =
                Claims.stalled claims
                  ~on_value:(fun _ -> incr count)
                  ~on_close:ignore
              in
              Fiber.fork_daemon ~sw (fun () ->
                  let job = Option.get (Claims.next claims) in
                  (act :=
                     fun () ->
                       Worker.progress job
                         (Records.Job_progress.of_model
                            (Result.get_ok
                               (Models.decode Models.job_progress
                                  {|{"percentage":10}|}))));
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

(* A worker's claims over the testing transport, its stream hearing the
   replies a commit awaits. [answer] answers each request
   the claims make, handed the transport so it can announce the queue,
   [heard] hears each frame emitted with the traceparent it carries, and a
   frame on a channel [refuses] names is refused. *)
let claims_over ~sw ~clock ?timeout_ms ?commit_timeout_ms ?commit_again_ms
    ?stall_ms ?stall_check_ms ?trace
    ?(heard = fun ~channel:_ ~traceparent:_ -> ()) ?(refuses = fun _ -> false)
    answer =
  let transport = ref None in
  let testing =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel payload ->
        answer (Option.get !transport) ~channel payload)
  in
  transport := Some testing;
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
      ~client_id:"claims"
      ~key:(fun () ->
        incr serial;
        "claims-" ^ string_of_int !serial)
      ~gateway:Unread_gateway.address
      ~call:(fun ~sw ~meth ~path ~query ~headers ~body ->
        let body = Eio.Buf_read.(take_all (of_flow ~max_size:max_int body)) in
        let channel =
          match Yojson.Safe.from_string body with
          | `Assoc members -> (
              match List.assoc_opt "channel" members with
              | Some (`String channel) -> Some channel
              | _ -> None)
          | _ | (exception Yojson.Json_error _) -> None
        in
        Option.iter
          (fun channel ->
            heard ~channel ~traceparent:(List.assoc_opt "traceparent" headers))
          channel;
        if Option.fold ~none:false ~some:refuses channel then
          (400, [], Eio.Flow.string_source "{}")
        else
          Testing.call testing ~sw ~meth ~path ~query ~headers
            ~body:(Eio.Flow.string_source body))
      ~global:(Claims.job_claim_channels @ Claims.job_commit_channels)
      ~on_event:ignore ()
  in
  let filter =
    decode Models.job_filter
      (`Assoc
         [
           ("jobType", text "mark");
           ("params", `Assoc [ ("motivation", text "highlighting") ]);
         ])
  in
  ( client,
    Claims.make client ?timeout_ms ?commit_timeout_ms ?commit_again_ms ?stall_ms
      ?stall_check_ms ?trace [ filter ] )

let queued =
  `Assoc
    [
      ("jobId", text "job-queued");
      ("jobType", text "mark");
      ("resourceId", text "res-1");
      ("userId", text "did:web:kb.example:users:one");
      ("params", `Assoc [ ("motivation", text "highlighting") ]);
    ]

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

(* Job [id], of [job_type] and about res-1 with the caller's [params], as the
   queue holds it in the state [status] names, whose own members are
   [stated]. *)
let job_held ?(id = "job-1") ?(job_type = "mark") ?(retry_count = 0)
    ?(params = []) status stated =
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
             ("retryCount", `Int retry_count);
             ("maxRetries", `Int 3);
           ] );
       ("params", `Assoc (("resourceId", text "res-1") :: params));
     ]
    @ stated)

let started_at = ("startedAt", text "2026-01-01T00:00:01Z")
let completed_at = ("completedAt", text "2026-01-01T00:00:05Z")

(* A followed job, as a test drives it and reads it. *)
type follower = {
  say : string -> Yojson.Safe.t -> unit;  (** A frame, on a channel. *)
  wait : int -> unit;  (** Milliseconds. *)
  asks : int ref;  (** How many times the job's status was asked for. *)
  cancels : int ref;
  reports : unit -> Yojson.Safe.t list;
  failure : Delegation.failure option ref;
}

let as_json write value =
  Yojson.Safe.from_string (Yojson.Raw.to_string (write value))

let mark_delegated client ~report =
  Client.Mark.delegate client
    (Result.get_ok (Identifiers.Resource_id.of_string "res-1"))
    (Records.Mark_job_params.of_model
       (Result.get_ok
          (Models.decode Models.mark_job_params
             {|{"motivation":"highlighting"}|})))
    ~on_report:(fun event ->
      report
        (Records.Job_event.to_json
           (as_json Records.Mark_job_complete_command.to_json)
           event))

(* A job followed on a mocked clock: [delegate] asks for it, the queue answers
   that it is job-1 once it has sent the frames of [early], and each ask for its
   status is answered with [status], a reply on its channel. *)
let followed ?(delegate = mark_delegated) ?(early = []) ~status check =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono, clock = mock_clock () in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let stream = ref None in
  let frame ?correlation_id channel payload =
    Eio.Stream.add (Option.get !stream)
      ("event: bus-event\ndata: "
      ^ Yojson.Safe.to_string
          (`Assoc
             ([ ("channel", text channel); ("payload", payload) ]
             @ Option.to_list
                 (Option.map (fun id -> ("correlationId", id)) correlation_id)))
      ^ "\n\n")
  in
  let asks = ref 0 and cancels = ref 0 in
  let call ~sw:_ ~meth:_ ~path ~query:_ ~headers:_ ~body =
    if path = "/bus/subscribe" then (
      let queue = Served_body.create () in
      stream := Some queue;
      (200, [], Served_body.source queue))
    else (
      assert (path = "/bus/emit");
      let envelope = Yojson.Safe.from_string (Served_body.text body) in
      let correlation_id = field "correlationId" envelope in
      (match string "channel" envelope with
      | "job:create" ->
          List.iter (fun (channel, payload) -> frame channel payload) early;
          frame ~correlation_id "job:created"
            (`Assoc [ ("response", `Assoc [ ("jobId", text "job-1") ]) ])
      | "job:status-requested" ->
          incr asks;
          let channel, payload = status in
          frame ~correlation_id channel payload
      | "job:cancel-requested" -> incr cancels
      | other -> Alcotest.fail ("unexpected follower request " ^ other));
      (202, [], Eio.Flow.string_source "{}"))
  in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing:Client_timing.transport_defaults ~sw ~clock ~session
      ~client_id:"follow-test"
      ~key:(fun () -> "follow-key")
      ~gateway:Unread_gateway.address ~call
      ~global:Bus_registry.bridged_channels ~on_event:ignore ()
  in
  let failure = ref None and reports = ref [] in
  let _release =
    delegate client
      ~report:(fun event -> reports := event :: !reports)
      ~on_failure:(fun said -> failure := Some said)
      ~on_close:ignore ()
  in
  let wait = pass mono clock in
  wait 0;
  check
    {
      say =
        (fun channel payload ->
          frame channel payload;
          wait 0);
      wait;
      asks;
      cancels;
      reports = (fun () -> List.rev !reports);
      failure;
    };
  Client.close client;
  Session.close session

let timing = Client_timing.client_defaults

(* [followed] until the job has been silent for the job's silence, and its
   status was asked for. *)
let silent ~status check =
  followed ~status (fun follower ->
      follower.wait timing.job_silence_ms;
      Alcotest.(check int) "asked after the job's silence" 1 !(follower.asks);
      check follower)

let ended_code = Option.map Error_codes.Delegation_failure_code.code

let ended_with follower =
  ended_code (Option.map (fun said -> said.Delegation.code) !(follower.failure))

let kinds follower = List.map (string "kind") (follower.reports ())

(* JSON as text, an object's members in the order of their names. *)
let written value = Yojson.Safe.(to_string (sort value))

(* A follower whose ask for its job's status is refused with [failure]: it
   asks again at its next poll when the follow rule names the code, and
   otherwise ends with the code, [ends]; either way its job is not cancelled
   (contract/JOBS.md, Following a job). *)
let follower_refused ~failure ~ends () =
  silent ~status:("job:status-failed", failure) (fun follower ->
      follower.wait timing.job_status_poll_ms;
      Alcotest.(check (option string))
        "how the follower ended" (ended_code ends) (ended_with follower);
      Alcotest.(check int)
        "asked again at the next poll only when the rule names the code"
        (if ends = None then 2 else 1)
        !(follower.asks);
      Alcotest.(check int) "the job was not cancelled" 0 !(follower.cancels))

(* A status of the followed job's that says it is complete stands for its
   completion: the job it names, about the resource its params name, with the
   result its worker reported, or none when the stored result is empty
   (contract/JOBS.md, Following a job). [result] is the status's, and
   [reported] the completion's, absent as [`Null]. *)
let follower_polled ?id ?job_type ?result ~ends ~reported () =
  let stated =
    [ started_at; completed_at ]
    @ Option.to_list (Option.map (fun result -> ("result", result)) result)
  in
  let job = job_held ?id ?job_type "complete" stated in
  silent
    ~status:("job:status-result", `Assoc [ ("response", job) ])
    (fun follower ->
      Alcotest.(check (option string))
        "how the follower ended" (ended_code ends) (ended_with follower);
      let completed =
        List.find_opt
          (fun report -> string "kind" report = "complete")
          (follower.reports ())
        |> Option.map (field "data")
      in
      Alcotest.(check (option string))
        "the completion reported"
        (Option.map Yojson.Safe.to_string reported)
        (Option.map
           (fun completion ->
             Alcotest.(check string)
               "its job" "job-1"
               (string "jobId" completion);
             Alcotest.(check string)
               "its resource" "res-1"
               (string "resourceId" completion);
             Yojson.Safe.to_string (field "result" completion))
           completed))

(* How the follower failed: its code, what went wrong, and its class. *)
let failed_with follower =
  Option.map
    (fun (said : Delegation.failure) ->
      ( Error_codes.Delegation_failure_code.code said.code,
        said.message,
        Option.map Enums.Failure_class.to_string said.failure_class ))
    !(follower.failure)

let check_failed =
  Alcotest.(
    check
      (option (triple string (option string) (option string)))
      "how the follower failed")

(* A status that is an end and no completion ends the follower with it
   (contract/JOBS.md, Following a job). *)
let follower_ended ~job ~ends () =
  silent
    ~status:("job:status-result", `Assoc [ ("response", job) ])
    (fun follower -> check_failed (Some ends) (failed_with follower))

(* What every frame of job [id], a mark job of res-1's, says, and [more]. *)
let of_job ?(id = "job-1") ?(job_type = "mark") more =
  `Assoc
    ([
       ("resourceId", text "res-1");
       ("jobId", text id);
       ("jobType", text job_type);
     ]
    @ more)

(* The dispatcher's job:conclude of job [id]: its [outcome], and [more]. *)
let concluded ?id ?job_type outcome more =
  ( "job:conclude",
    of_job ?id ?job_type
      ([
         ("outcome", text outcome);
         ("requester", text "did:web:kb.example:users:one");
       ]
      @ more) )

let cancelled_by_one ?id () =
  concluded ?id "cancelled"
    [ ("cancelledBy", text "did:web:kb.example:users:one") ]

(* The conclusion of a job whose worker went silent. *)
let swept ?job_type ~attempt ~will_retry () =
  concluded ?job_type "failed"
    [
      ("_userId", text "did:web:kb.example:services:dispatcher");
      ("attempt", `Int attempt);
      ("error", text "worker presumed dead");
      ("failureClass", text "transient");
      ("willRetry", `Bool will_retry);
    ]

let still_running =
  ( "job:status-result",
    `Assoc
      [
        ("response", job_held "running" [ started_at; ("progress", `Assoc []) ]);
      ] )

let hear follower (channel, payload) = follower.say channel payload
let was_cancelled = Some ("job.cancelled", None, None)

(* A cancellation the dispatcher announces ends the follower of its job, and
   no other's (contract/JOBS.md, Following a job). *)
let follower_cancelled () =
  followed ~status:still_running (fun follower ->
      hear follower (cancelled_by_one ~id:"job-2" ());
      hear follower
        ( "job:report-progress",
          of_job
            [
              ("percentage", `Int 10);
              ("progress", `Assoc [ ("percentage", `Int 10) ]);
            ] );
      check_failed None (failed_with follower);
      hear follower (cancelled_by_one ());
      Alcotest.(check (list string))
        "what was reported" [ "created"; "progress" ] (kinds follower);
      check_failed was_cancelled (failed_with follower);
      Alcotest.(check int) "its status is not asked for" 0 !(follower.asks))

(* A conclusion that reached the client ahead of the reply that names the job
   is held until the job is known. *)
let follower_cancelled_early () =
  followed
    ~early:[ cancelled_by_one ~id:"job-2" (); cancelled_by_one () ]
    ~status:still_running
    (fun follower ->
      Alcotest.(check (list string))
        "what was reported" [ "created" ] (kinds follower);
      check_failed was_cancelled (failed_with follower))

(* A conclusion the follower's reading refuses names no job: it is reported,
   and followed past. *)
let follower_conclusion_refused () =
  followed ~status:still_running (fun follower ->
      follower.say "job:conclude" (of_job [ ("outcome", text "cancelled") ]);
      Alcotest.(check (list string))
        "what was reported"
        [
          {|{"kind":"refused","data":{"channel":"job:conclude","member":"payload.requester","reason":"lacks"}}|};
        ]
        (List.map Yojson.Safe.to_string (List.tl (follower.reports ())));
      check_failed None (failed_with follower))

(* The conclusion of a job whose worker went silent is read as the job:fail it
   stands for: a setback says what a job:fail names and nothing else, and one
   that is final ends the follower with its class. The attempt that died is not
   asked about, however long the next takes. *)
let follower_swept () =
  followed ~status:still_running (fun follower ->
      hear follower (swept ~attempt:1 ~will_retry:true ());
      for _ = 1 to 5 do
        follower.wait timing.job_silence_ms
      done;
      Alcotest.(check int)
        "the attempt that died is not asked about" 0 !(follower.asks);
      Alcotest.(check (list string))
        "the setback is a job:fail, whole"
        [
          written
            (`Assoc
               [
                 ("kind", text "failed");
                 ( "data",
                   of_job
                     [
                       ("_userId", text "did:web:kb.example:services:dispatcher");
                       ("attempt", `Int 1);
                       ("error", text "worker presumed dead");
                       ("failureClass", text "transient");
                       ("willRetry", `Bool true);
                     ] );
               ]);
        ]
        (List.map written (List.tl (follower.reports ())));
      hear follower (swept ~attempt:2 ~will_retry:false ());
      check_failed
        (Some ("job.failed", Some "worker presumed dead", Some "transient"))
        (failed_with follower);
      Alcotest.(check int) "nor is its end" 0 !(follower.asks))

(* A job:fail the queue will retry stops the asking too, until the next
   attempt says something and is silent in its turn. *)
let follower_retried () =
  followed ~status:still_running (fun follower ->
      let progressed =
        ("job:report-progress", of_job [ ("percentage", `Int 10) ])
      in
      hear follower
        ( "job:fail",
          of_job [ ("error", text "overloaded"); ("willRetry", `Bool true) ] );
      follower.wait (3 * timing.job_silence_ms);
      Alcotest.(check int)
        "the attempt that died is not asked about" 0 !(follower.asks);
      hear follower progressed;
      follower.wait (timing.job_silence_ms - 1);
      Alcotest.(check int) "the next has its silence" 0 !(follower.asks);
      follower.wait 1;
      Alcotest.(check int) "and is asked about after it" 1 !(follower.asks))

(* How long a followed generation may say nothing grows with the tokens it
   was asked for, from the generationStall timings' floor (contract/JOBS.md,
   Following a job). *)
let generation_stall () =
  let floor = Client_timing.generation_stall_floor_ms in
  List.iter
    (fun (why, max_tokens, expected) ->
      Alcotest.(check int) why expected (Yield.stall_deadline_ms max_tokens))
    [
      ("nothing stated", None, floor);
      ("a short length", Some 100, floor);
      ("a long length", Some 4000, 300_000);
      ("a length below nothing", Some (-5), floor);
    ]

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

(* A claim's answer: job [id], of [job_type], running on res-1 with the
   caller's [params]. *)
let running ?(retry_count = 0) ?arrived id job_type params =
  `Assoc
    (Option.fold ~none:[]
       ~some:(fun traceparent ->
         [
           ( Bus_registry.trace_field,
             `Assoc [ ("traceparent", text traceparent) ] );
         ])
       arrived
    @ [
        ( "response",
          job_held ~id ~job_type ~retry_count ~params "running"
            [ started_at; ("progress", `Assoc []) ] );
      ])

let highlighting = [ ("motivation", text "highlighting") ]

let claims_refused () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono, clock = mock_clock () in
  let code index =
    if index = 0 then Some "not-found"
    else if index = 1 then Some "peer-unavailable"
    else if index = kept then Some "unauthorized"
    else None
  in
  let said index =
    Some (Option.fold ~none:"bus.rejected" ~some:(( ^ ) "bus.") (code index))
  in
  let claim_timeout_ms = 10 in
  let all_said, said_all = Promise.create () in
  let answered = ref 0 in
  let client, claims =
    claims_over ~sw ~clock ~timeout_ms:claim_timeout_ms
      (fun transport ~channel _ ->
        assert (channel = "job:claim");
        let index = !answered in
        incr answered;
        if index > kept then (
          Promise.resolve said_all ();
          None)
        else (
          Testing.deliver transport "job:queued" queued;
          Some
            ( "job:claim-failed",
              `Assoc
                (("message", text "refused")
                :: Option.to_list
                     (Option.map (fun code -> ("code", text code)) (code index))
                ) )))
  in
  Fiber.fork ~sw (fun () -> assert (Option.is_none (Claims.next claims)));
  Promise.await all_said;
  let first = ref [] and later = Eio.Stream.create max_int and ended = ref [] in
  let code (refusal : Records.Claim_refusal.t) =
    Option.map Error_codes.Bus_request.code refusal.code
  in
  let _release =
    Claims.refused claims
      ~on_value:(fun refusal -> first := code refusal :: !first)
      ~on_close:(fun () -> ended := "first" :: !ended)
  in
  let _release =
    Claims.refused claims
      ~on_value:(fun refusal -> Eio.Stream.add later (code refusal))
      ~on_close:(fun () -> ended := "later" :: !ended)
  in
  let let_go =
    Claims.refused claims
      ~on_value:(fun _ -> Alcotest.fail "a reader that let go heard a refusal")
      ~on_close:(fun () -> Alcotest.fail "a reader that let go heard the end")
  in
  let_go ();
  let refused = Alcotest.(list (option string)) in
  Alcotest.check refused
    "the first reader hears the latest kept in order, the oldest dropped"
    (List.init kept (fun index -> said (index + 1)))
    (List.rev !first);
  Alcotest.(check bool)
    "a later reader hears nothing said before it" true
    (Eio.Stream.is_empty later);
  pass mono clock (2 * claim_timeout_ms);
  let timed_out = Some "bus.timeout" in
  Alcotest.(check (option string))
    "a later reader hears what is said after" timed_out (Eio.Stream.take later);
  Alcotest.check refused "the first reader hears what is said after"
    (List.init kept (fun index -> said (index + 1)) @ [ timed_out ])
    (List.rev !first);
  Claims.stop claims;
  Alcotest.(check (list string))
    "each reader hears the end" [ "first"; "later" ] (List.sort compare !ended);
  let told_end = ref false in
  let _release =
    Claims.refused claims
      ~on_value:(fun _ ->
        Alcotest.fail "a reader after the end heard a refusal")
      ~on_close:(fun () -> told_end := true)
  in
  Alcotest.(check bool)
    "a reader after the end hears only the end" true !told_end;
  Client.close client

let claims_stalled () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono, clock = mock_clock () in
  let stall_ms = 10 in
  let claimed = ref 0 in
  let client, claims =
    claims_over ~sw ~clock ~stall_ms ~stall_check_ms:1 (fun _ ~channel _ ->
        match channel with
        | "job:claim" ->
            incr claimed;
            Some
              ( "job:claimed",
                running ("job-" ^ string_of_int !claimed) "mark" highlighting )
        | _ -> None)
  in
  let held = Eio.Stream.create max_int in
  Fiber.fork ~sw (fun () ->
      let rec consume () =
        match Claims.next claims with
        | Some job ->
            Eio.Stream.add held job;
            consume ()
        | None -> ()
      in
      consume ());
  let stall () =
    let job = Eio.Stream.take held in
    pass mono clock (2 * stall_ms);
    job
  in
  let settle job = Worker.fail job ~error:"stalled" in
  settle (stall ());
  let second = stall () in
  let first = ref [] and later = Eio.Stream.create max_int and ended = ref [] in
  let id (stall : Records.Held_job_stall.t) =
    Identifiers.Job_id.to_string stall.job_id
  in
  let _release =
    Claims.stalled claims
      ~on_value:(fun stall -> first := id stall :: !first)
      ~on_close:(fun () -> ended := "first" :: !ended)
  in
  let _release =
    Claims.stalled claims
      ~on_value:(fun stall -> Eio.Stream.add later (id stall))
      ~on_close:(fun () -> ended := "later" :: !ended)
  in
  let jobs = Alcotest.(list string) in
  Alcotest.check jobs "a first reader taken late hears each stall, in order"
    [ "job-1"; "job-2" ] (List.rev !first);
  Alcotest.(check bool)
    "a later reader hears no stall said before it" true
    (Eio.Stream.is_empty later);
  settle second;
  ignore (stall ());
  Alcotest.(check string)
    "a later reader hears the stall said after" "job-3" (Eio.Stream.take later);
  Alcotest.check jobs "the first reader hears the stall said after"
    [ "job-1"; "job-2"; "job-3" ]
    (List.rev !first);
  Claims.stop claims;
  Alcotest.(check (list string))
    "each reader hears the end" [ "first"; "later" ] (List.sort compare !ended);
  let told_end = ref false in
  let _release =
    Claims.stalled claims
      ~on_value:(fun _ -> Alcotest.fail "a reader after the end heard a stall")
      ~on_close:(fun () -> told_end := true)
  in
  Alcotest.(check bool)
    "a reader after the end hears only the end" true !told_end;
  Client.close client

let annotated id =
  `Assoc
    [
      ("@context", text "http://www.w3.org/ns/anno.jsonld");
      ("type", text "Annotation");
      ("id", text id);
      ("motivation", text "highlighting");
      ( "target",
        `Assoc
          [
            ("source", text "res-1");
            ( "selector",
              `Assoc
                [
                  ("type", text "TextQuoteSelector");
                  ("exact", text ("the words of " ^ id));
                ] );
          ] );
      ("created", text "2026-01-01T00:00:00.000Z");
    ]

let described id =
  `Assoc
    [
      ("@context", text "https://schema.org");
      ("@id", text id);
      ("name", text "A resource");
      ("representations", `List [ `Assoc [ ("mediaType", text "text/plain") ] ]);
    ]

(* A context gathered for [focus], as a yield job's params carry one. *)
let gathered ?(more = []) focus =
  `Assoc
    ([
       ("focus", focus);
       ("graph", `Assoc [ ("nodes", `List []); ("edges", `List []) ]);
       ("metadata", `Assoc []);
     ]
    @ more)

let on_resource =
  `Assoc [ ("kind", text "resource"); ("resource", described "res-1") ]

let on_annotation id =
  `Assoc
    [
      ("kind", text "annotation");
      ("annotation", annotated id);
      ("sourceResource", described "res-1");
    ]

(* A yield job's params: what it makes, and from [context]. *)
let generation context =
  [
    ("title", text "A summary");
    ("storageUri", text "file://summary.md");
    ("context", context);
  ]

let yield_delegated ?stall_deadline_ms params client ~report =
  Client.Yield.delegate client ?stall_deadline_ms params
    ~on_report:(fun event ->
      report
        (Records.Job_event.to_json
           (as_json Records.Yield_job_complete_command.to_json)
           event))

let generation_of focus =
  Records.Generation_job_params.of_model
    (decode Models.generation_job_params (`Assoc (generation (gathered focus))))

(* A setback starts the stall deadline again: the job is given up on once
   nothing was heard of it for that long after (contract/JOBS.md, Following a
   job). *)
let follower_stalled () =
  followed
    ~delegate:
      (yield_delegated ~stall_deadline_ms:3000 (generation_of on_resource))
    ~status:still_running
    (fun follower ->
      follower.wait 2000;
      hear follower (swept ~job_type:"yield" ~attempt:1 ~will_retry:true ());
      follower.wait 2999;
      check_failed None (failed_with follower);
      Alcotest.(check int) "it is not cancelled yet" 0 !(follower.cancels);
      follower.wait 1;
      check_failed (Some ("job.stalled", None, None)) (failed_with follower);
      Alcotest.(check int) "its cancellation is asked for" 1 !(follower.cancels))

(* Only a frame of the job starts the stall deadline again: not an ask for its
   status, whatever it is told, and one still unanswered does not put the end
   off (contract/JOBS.md, Following a job). *)
let follower_stalled_while_asking () =
  let step = 1000 in
  let stall = timing.job_silence_ms + (2 * timing.job_status_poll_ms) + step in
  let gives_up ~asks status =
    followed
      ~delegate:
        (yield_delegated ~stall_deadline_ms:stall (generation_of on_resource))
      ~status
      (fun follower ->
        for _ = 2 to stall / step do
          follower.wait step
        done;
        follower.wait (step - 1);
        Alcotest.(check int) "its status is asked for" asks !(follower.asks);
        check_failed None (failed_with follower);
        follower.wait 1;
        check_failed (Some ("job.stalled", None, None)) (failed_with follower);
        Alcotest.(check int)
          "its cancellation is asked for" 1 !(follower.cancels))
  in
  gives_up ~asks:3 still_running;
  let no_answer = cancelled_by_one ~id:"job-2" () in
  gives_up ~asks:1 no_answer

(* A generation from a context whose focus names no resource is refused, and
   no job is asked for. *)
let generation_unfocused focus () =
  let unnamed (resource : Records.Resource_descriptor.t) =
    { resource with field_id = "" }
  in
  let params = generation_of focus in
  let focus : Records.Gathered_context_focus.t =
    match params.context.focus with
    | Resource focus ->
        Resource { focus with resource = unnamed focus.resource }
    | Annotation focus ->
        Annotation
          { focus with source_resource = unnamed focus.source_resource }
  in
  let params = { params with context = { params.context with focus } } in
  let delegate client ~report ~on_failure ~on_close () =
    Alcotest.check_raises "it is refused"
      (Invalid_argument "a job's create command out of its range") (fun () ->
        let _release =
          yield_delegated params client ~report ~on_failure ~on_close ()
        in
        ());
    ignore
  in
  followed ~delegate ~status:still_running (fun follower ->
      Alcotest.(check (list string)) "nothing is reported" [] (kinds follower))

(* Each command a held job settles or checkpoints with carries every member
   of the record it is given, as the record writes it; and each lifecycle
   message of a yield job whose context focuses on an annotation names it
   (WORKER-CONTRACT L1, L2). *)
let held_job_commands () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let claimed = ref 0 and sent = ref [] in
  let client, claims =
    claims_over ~sw ~clock (fun _ ~channel payload ->
        match channel with
        | "job:claim" ->
            incr claimed;
            Some
              ( "job:claimed",
                running
                  ("job-" ^ string_of_int !claimed)
                  "yield"
                  (generation (gathered (on_annotation "ann-1"))) )
        | channel ->
            sent := (channel, payload) :: !sent;
            None)
  in
  let held = Eio.Stream.create max_int in
  Fiber.fork ~sw (fun () ->
      let rec consume () =
        match Claims.next claims with
        | Some job ->
            Eio.Stream.add held job;
            consume ()
        | None -> ()
      in
      consume ());
  let cursor =
    decode Models.unit_cursor
      (`Assoc
         [
           ("next", `Int 4);
           ("size", `Int 2);
           ("found", `Int 1);
           ("emitted", `Int 1);
           ("errors", `Int 0);
         ])
  in
  let carries channel record =
    match (List.assoc_opt channel !sent, record) with
    | Some (`Assoc payload), `Assoc members ->
        List.iter
          (fun (name, value) ->
            Alcotest.(check (option string))
              (channel ^ " carries " ^ name)
              (Some (Yojson.Safe.to_string value))
              (Option.map Yojson.Safe.to_string (List.assoc_opt name payload)))
          members
    | _ -> Alcotest.fail (channel ^ " was not sent as an object")
  in
  let anchored = `Assoc [ ("annotationId", text "ann-1") ] in
  let first = Eio.Stream.take held in
  Worker.start first ();
  carries "job:start" anchored;
  Worker.progress first
    (Records.Job_progress.of_model
       (decode Models.job_progress (`Assoc [ ("percentage", `Int 40) ])));
  carries "job:report-progress" anchored;
  (match List.assoc_opt "job:report-progress" !sent with
  | Some (`Assoc payload) -> (
      match List.assoc_opt "progress" payload with
      | Some (`Assoc progress) ->
          Alcotest.(check (option string))
            "its progress names the annotation" (Some {|"ann-1"|})
            (Option.map Yojson.Safe.to_string
               (List.assoc_opt "annotationId" progress))
      | _ -> Alcotest.fail "job:report-progress carries no progress")
  | _ -> Alcotest.fail "job:report-progress was not sent as an object");
  let checkpoint : Records.Job_checkpoint.t =
    {
      completed_units = [ "highlighting" ];
      unit_cursors = Some [ ("u", cursor) ];
    }
  in
  Worker.checkpoint first checkpoint;
  carries "job:checkpoint" (Records.Job_checkpoint.to_json checkpoint);
  let failure : Records.Job_failure.t =
    {
      completed_units = Some [ "highlighting" ];
      unit_cursors = Some [ ("u", cursor) ];
      failure_class = Some Enums.Failure_class.Deterministic;
    }
  in
  Worker.fail first ~failure ~error:"failed";
  carries "job:fail" (Records.Job_failure.to_json failure);
  carries "job:fail" anchored;
  let reached : Records.Job_reached.t =
    {
      completed_units = Some [ "highlighting" ];
      unit_cursors = Some [ ("u", cursor) ];
    }
  in
  Worker.cancel (Eio.Stream.take held) ~reached;
  carries "job:cancel" (Records.Job_reached.to_json reached);
  carries "job:cancel" anchored;
  Claims.stop claims;
  Client.close client

(* Claims that answer each claim with the next of [answers], and keep every
   other frame sent, in order, and the traceparent of every frame emitted. *)
let claims_answering ~sw ~clock ?trace ?refuses answers =
  let answers = ref answers and claimed = ref 0 and sent = ref [] in
  let traced = ref [] in
  let heard ~channel ~traceparent =
    traced := (channel, traceparent) :: !traced
  in
  let client, claims =
    claims_over ~sw ~clock ?trace ~heard ?refuses (fun _ ~channel payload ->
        match (channel, !answers) with
        | "job:claim", answer :: rest ->
            incr claimed;
            answers := rest;
            Some ("job:claimed", answer)
        | "job:claim", [] ->
            incr claimed;
            None
        | channel, _ ->
            sent := (channel, payload) :: !sent;
            None)
  in
  ( client,
    claims,
    claimed,
    (fun () -> List.rev !sent),
    fun () -> List.rev !traced )

(* A yield job is anchored to the annotation its context is focused on, and
   says so in each message it sends; one focused on a resource is anchored to
   none and says none. *)
let claims_anchor () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let client, claims, _, sent, _ =
    claims_answering ~sw ~clock
      [
        running "job-1" "yield" (generation (gathered (on_annotation "ann-7")));
        running "job-2" "yield" (generation (gathered on_resource));
      ]
  in
  let anchor job =
    Option.map Identifiers.Annotation_id.to_string (Worker.annotation_id job)
  in
  let lifecycle job =
    Worker.start job ();
    Worker.progress job
      (Records.Job_progress.of_model
         (decode Models.job_progress (`Assoc [ ("percentage", `Int 10) ])));
    Worker.Yield.complete job
      (decode Models.yield_job_result
         (`Assoc
            [
              ("resourceId", text "res-2");
              ("resourceName", text "A summary");
              ("truncated", `Bool false);
              ("citations", `Int 0);
              ("citationsDropped", `Int 0);
            ]))
  in
  let first = Option.get (Claims.next claims) in
  Alcotest.(check (option string))
    "anchored to its focus" (Some "ann-7") (anchor first);
  lifecycle first;
  let second = Option.get (Claims.next claims) in
  Alcotest.(check (option string)) "anchored to none" None (anchor second);
  lifecycle second;
  let named value =
    match J.member "annotationId" value with
    | `String anchor -> Some anchor
    | _ -> None
  in
  let ann = Some "ann-7" in
  Alcotest.(check (list (triple string (option string) (option string))))
    "each message names the annotation, and its progress does too"
    [
      ("job:start", ann, None);
      ("job:report-progress", ann, ann);
      ("job:complete", ann, None);
      ("job:start", None, None);
      ("job:report-progress", None, None);
      ("job:complete", None, None);
    ]
    (List.map
       (fun (channel, payload) ->
         ( channel,
           named payload,
           match J.member "progress" payload with
           | `Null -> None
           | progress -> named progress ))
       (sent ()));
  Claims.stop claims;
  Client.close client

(* WORKER-CONTRACT T1: a job whose job:claimed carried no trace has one of its
   own all the same, begun where its reply is read. Every message it sends is
   in it, the job:fail the SDK sends for params not its job type's among them;
   it is no claim's, and no other job's. It is [sampled] as the installed
   tracer's sampler decides, and unsampled with none installed. Gives each
   job's trace, the first's then the second's. *)
let traceless ~sampled () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let traceparent = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01" in
  let untitled =
    [
      ("storageUri", text "file://generated/one.md");
      ("context", gathered on_resource);
    ]
  in
  let client, claims, _, _, traced =
    claims_answering ~sw ~clock
      ~trace:(fun () -> Some { traceparent; tracestate = None })
      [ running "job-1" "yield" untitled; running "job-2" "mark" highlighting ]
  in
  let job = Option.get (Claims.next claims) in
  Alcotest.(check string) "the second is handed out" "job-2" (Worker.id job);
  Worker.start job ();
  Worker.Mark.complete job
    (decode Models.mark_job_result
       (`Assoc [ ("found", `Int 9); ("persisted", `Int 7) ]));
  let held = (Worker.trace job).traceparent in
  let trace_id sent = List.nth (String.split_on_char '-' sent) 1 in
  let sent channel =
    List.filter_map
      (fun (heard, traceparent) ->
        if heard = channel then traceparent else None)
      (traced ())
  in
  let failed =
    match sent "job:fail" with
    | [ failed ] -> failed
    | _ ->
        Alcotest.fail "the first job's job:fail was not sent once, in a trace"
  in
  List.iter
    (fun sent ->
      Alcotest.(check int) "a W3C traceparent" 55 (String.length sent);
      Alcotest.(check bool)
        "a trace of version 00" true
        (String.starts_with ~prefix:"00-" sent);
      Alcotest.(check bool)
        "sampled as the installed tracer decides" sampled
        (int_of_string ("0x" ^ String.sub sent 53 2) land 1 = 1))
    [ failed; held ];
  Alcotest.(check (list string))
    "the second job's messages are sent in the trace it states" [ held; held ]
    (sent "job:start" @ sent "job:complete");
  Alcotest.(check bool)
    "each job's trace is its own: no claim's, and not the other's" true
    (trace_id failed <> trace_id traceparent
    && trace_id held <> trace_id traceparent
    && trace_id failed <> trace_id held);
  Claims.stop claims;
  Client.close client;
  [ failed; held ]

(* With no OpenTelemetry tracer installed, nothing records a fresh trace: it
   is unsampled. *)
let claims_traceless () = ignore (traceless ~sampled:false ())

module Otel = Opentelemetry
open Recorded_tracer

(* A recorded span's name, whether it is a consumer span, and whether it has a
   parent. *)
let root span =
  ( Otel.Proto.Trace.(span.name),
    Otel.Span.kind span = Some Otel.Span_kind.Span_kind_consumer,
    Otel.Proto.Trace.span_has_parent_span_id span )

(* With an OpenTelemetry tracer installed, a fresh trace's root is the
   transport's bus.recv:job:claimed span, the one span recorded for each
   traceless claim, begun through the tracer with no parent, not even the span
   the worker's code has open; its sampler decides it. A sampled one is
   recorded and gives the job its context; an unsampled one is not recorded,
   and the job's trace is unsampled. *)
let claims_traceless_traced () =
  with_tracer Otel.Trace_sampler.always_on (fun recorded ->
      Otel.Trace_provider.with_ "the worker's own" (fun open_ ->
          let traces = traceless ~sampled:true () in
          Alcotest.(check (list string))
            "each trace is the context of the span recorded for it"
            (List.map (fun trace -> String.sub trace 0 52) traces)
            (List.map trace_of (recorded ()));
          Alcotest.(check (list (triple string bool bool)))
            "one root bus.recv:job:claimed consumer span for each claim"
            [
              ("bus.recv:job:claimed", true, false);
              ("bus.recv:job:claimed", true, false);
            ]
            (List.map root (recorded ()));
          Alcotest.(check bool)
            "neither is in the trace of the span the worker's code has open"
            false
            (List.exists
               (fun span ->
                 Otel.Trace_id.compare (Otel.Span.trace_id span)
                   (Otel.Span.trace_id open_)
                 = 0)
               (recorded ()))));
  with_tracer Otel.Trace_sampler.always_off (fun recorded ->
      ignore (traceless ~sampled:false ());
      Alcotest.(check int)
        "an unsampled root is not recorded" 0
        (List.length (recorded ())))

(* [job] commits an annotation, and nobody answers either sending of it. *)
let commit_unacknowledged ?instrument ~mono ~clock client job =
  let asked = ref 0 in
  let correlation_id () =
    incr asked;
    "asked-" ^ string_of_int !asked
  in
  let timeout_ms = 1000 in
  Fiber.both
    (fun () ->
      ignore
        (Worker.commit job
           (Client.subscription client)
           ~correlation_id ~timeout_ms ?instrument
           ~resource:(Result.get_ok (Identifiers.Resource_id.of_string "res-1"))
           ~annotations:[ annotated "ann-1" ]
           ()))
    (fun () ->
      pass mono clock (timeout_ms + 1);
      pass mono clock (timeout_ms + 1))

(* WORKER-CONTRACT L9: a held job's start, commit, completion and failure each
   say the instrument they are given, and none when they are given none: the
   job keeps none from one for the next. An empty list is not taken for none: it
   is refused before anything is sent. A commit sent again says its own again.
   The failure of a job its worker stops holding says none. *)
let held_job_instruments () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono, clock = mock_clock () in
  let client, claims, _, sent, _ =
    claims_answering ~sw ~clock
      [
        running "job-1" "mark" highlighting;
        running "job-2" "yield" (generation (gathered on_resource));
        running "job-3" "mark" highlighting;
        running "job-4" "mark" highlighting;
        running "job-5" "mark" highlighting;
      ]
  in
  let model : Records.Instrument.t list =
    [
      {
        name = "gemma3:27b";
        provider = Some "ollama";
        version = None;
        settings = Some [ ("temperature", Number 0.2) ];
      };
    ]
  and extractor : Records.Instrument.t list =
    [
      {
        name = "pdf.js";
        provider = None;
        version = Some "5.4";
        settings = None;
      };
    ]
  in
  let next () = Option.get (Claims.next claims) in
  let marking = next () in
  (match Worker.start marking ~instrument:[] () with
  | () -> Alcotest.fail "an empty instrument was taken for none"
  | exception Http_wire.Failed _ -> ());
  Worker.start marking ~instrument:model ();
  commit_unacknowledged ~mono ~clock client marking;
  let one_mark =
    decode Models.mark_job_result
      (`Assoc [ ("found", `Int 1); ("persisted", `Int 1) ])
  in
  Worker.Mark.complete marking ~instrument:extractor one_mark;
  let yielding = next () in
  Worker.start yielding ();
  Worker.Yield.complete yielding ~instrument:model
    (decode Models.yield_job_result
       (`Assoc
          [
            ("resourceId", text "res-2");
            ("resourceName", text "A summary");
            ("truncated", `Bool false);
            ("citations", `Int 0);
            ("citationsDropped", `Int 0);
          ]));
  Worker.fail (next ()) ~instrument:extractor ~error:"the model timed out";
  let unsaid = next () in
  Worker.start unsaid ~instrument:model ();
  Worker.Mark.complete unsaid one_mark;
  let stopped = next () in
  Worker.start stopped ~instrument:model ();
  commit_unacknowledged ~instrument:extractor ~mono ~clock client stopped;
  Claims.stop claims;
  let model =
    Some
      {|[{"name":"gemma3:27b","provider":"ollama","settings":{"temperature":0.2}}]|}
  and extractor = Some {|[{"name":"pdf.js","version":"5.4"}]|} in
  Alcotest.(check (list (pair string (option string))))
    "each message says what its own call was given"
    [
      ("job:start", model);
      ("mark:commit", None);
      ("mark:commit", None);
      ("job:complete", extractor);
      ("job:start", None);
      ("job:complete", model);
      ("job:fail", extractor);
      ("job:start", model);
      ("job:complete", None);
      ("job:start", model);
      ("mark:commit", extractor);
      ("mark:commit", extractor);
      ("job:fail", None);
    ]
    (List.map
       (fun (channel, payload) ->
         ( channel,
           Option.map Yojson.Safe.to_string
             (List.assoc_opt "instrument" (J.to_assoc payload)) ))
       (sent ()));
  Client.close client

(* The channels a worker's stream names for its commits are the replies of
   mark:commit, and no other operation's. *)
let commit_channels () =
  Alcotest.(check (list string))
    "each reply of mark:commit"
    [ "mark:commit-ok"; "mark:commit-failed" ]
    (List.map
       (fun (Bus_registry.Channel channel) -> Bus_registry.name channel)
       Claims.job_commit_channels)

(* What the record answers a sending of a commit with: that it has the batch. *)
let has_it =
  Some
    ( "mark:commit-ok",
      `Assoc
        [
          ( "response",
            `Assoc
              [
                ("persisted", `Int 1); ("annotationIds", `List [ text "ann-1" ]);
              ] );
        ] )

(* The same without the count it must state, which does not read. *)
let has_it_unread =
  Some
    ( "mark:commit-ok",
      `Assoc
        [ ("response", `Assoc [ ("annotationIds", `List [ text "ann-1" ]) ]) ]
    )

(* A failure, under [code] when there is one. *)
let refuses_it code =
  Some
    ( "mark:commit-failed",
      `Assoc
        (("message", text "the record says no")
        :: List.map (fun code -> ("code", text code)) (Option.to_list code)) )

(* The gateway's word that no service is connected to answer. *)
let nobody_connected = refuses_it (Some "peer-unavailable")

(* A held job whose one commit has been sent once. *)
type committing = {
  job : Worker.held;
  claims : Claims.t;
  outcome : unit -> ((unit, Request_failure.t) result, exn) result option;
      (* None while the commit waits. *)
  abandon : unit -> unit; (* Cancels the fiber the commit runs in. *)
  move : int -> unit; (* Moves the clock, and lets nothing run. *)
  wait : int -> unit; (* Lets that many milliseconds pass, one by one. *)
  log : unit -> Testing.request_log_entry list;
      (* What the job has sent, in order. *)
}

(* Runs [check] on a job whose commit gives each sending 60 ms, so has 120 in
   all, and is sent again [again_ms] after any failure but a timeout. The record
   answers each sending, counted from 0, as [answer] says. *)
let committing ?(annotations = [ annotated "ann-1" ]) ?(again_ms = 25) answer
    check =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono, clock = mock_clock () in
  let transport = ref None and sent = ref 0 in
  let client, claims =
    claims_over ~sw ~clock ~commit_timeout_ms:60 ~commit_again_ms:again_ms
      (fun testing ~channel _ ->
        transport := Some testing;
        match channel with
        | "job:claim" ->
            Some ("job:claimed", running "job-1" "mark" highlighting)
        | "mark:commit" ->
            incr sent;
            answer (!sent - 1)
        | _ -> None)
  in
  let job = Option.get (Claims.next claims) in
  let asked = ref 0 and abandoned = ref None in
  let correlation_id () =
    incr asked;
    "asked-" ^ string_of_int !asked
  in
  let resource = Result.get_ok (Identifiers.Resource_id.of_string "res-1") in
  let commit =
    Fiber.fork_promise ~sw (fun () ->
        Eio.Cancel.sub (fun context ->
            abandoned := Some context;
            Worker.commit job
              (Client.subscription client)
              ~correlation_id ~resource ~annotations ()))
  in
  let move = move mono clock in
  let rest () =
    for _ = 1 to 100 do
      Fiber.yield ()
    done
  in
  rest ();
  check
    {
      job;
      claims;
      outcome = (fun () -> Promise.peek commit);
      abandon = (fun () -> Eio.Cancel.cancel (Option.get !abandoned) Exit);
      move;
      wait =
        (fun elapsed_ms ->
          for _ = 1 to elapsed_ms do
            move 1;
            rest ()
          done;
          rest ());
      log =
        (fun () ->
          List.filter
            (fun ({ channel; _ } : Testing.request_log_entry) ->
              channel <> "job:claim")
            (Testing.request_log (Option.get !transport)));
    };
  Claims.stop claims;
  Client.close client

(* How the commit stands: the code it failed with, when it failed. *)
let stands held =
  match held.outcome () with
  | None -> "waiting"
  | Some (Ok (Ok ())) -> "established"
  | Some (Ok (Error { Request_failure.code; _ })) ->
      Error_codes.Request_failure_code.code code
  | Some (Error (Eio.Cancel.Cancelled Exit)) -> "abandoned"
  | Some (Error raised) -> raise raised

let channels_sent held =
  List.map
    (fun ({ channel; _ } : Testing.request_log_entry) -> channel)
    (held.log ())

(* WORKER-CONTRACT A5, by what the record answers each sending: how the commit
   stands, and how often it was sent, so many milliseconds after its call. *)
let commits_sent_again =
  [
    ( "the record has it",
      25,
      (fun _ -> has_it),
      [ (0, "established", 1); (200, "established", 1) ] );
    ( "a refusal fails it at once",
      25,
      (fun _ -> refuses_it None),
      [ (0, "bus.rejected", 1); (200, "bus.rejected", 1) ] );
    ( "no answer, then one",
      25,
      (function 0 -> None | _ -> has_it),
      [ (59, "waiting", 1); (60, "established", 2); (200, "established", 2) ] );
    ( "no answer to either sending",
      25,
      (fun _ -> None),
      [ (60, "waiting", 2); (119, "waiting", 2); (120, "bus.timeout", 2) ] );
    ( "an answer that does not read, then one that does",
      25,
      (function 0 -> has_it_unread | _ -> has_it),
      [ (24, "waiting", 1); (25, "established", 2) ] );
    ( "two answers that do not read",
      25,
      (fun _ -> has_it_unread),
      [ (24, "waiting", 1); (25, "error", 2); (200, "error", 2) ] );
    ( "no answer, then one that does not read, then one that does",
      25,
      (function 0 -> None | 1 -> has_it_unread | _ -> has_it),
      [ (60, "waiting", 2); (84, "waiting", 2); (85, "established", 3) ] );
    ( "nobody connected for the whole of its time",
      25,
      (fun _ -> nobody_connected),
      [
        (0, "waiting", 1);
        (25, "waiting", 2);
        (50, "waiting", 3);
        (75, "waiting", 4);
        (99, "waiting", 4);
        (100, "bus.peer-unavailable", 5);
        (200, "bus.peer-unavailable", 5);
      ] );
    ( "the next sending would begin as its time is over",
      30,
      (fun _ -> nobody_connected),
      [ (89, "waiting", 3); (90, "bus.peer-unavailable", 4) ] );
    ( "a sending is given only what is left",
      25,
      (fun sending -> if sending < 3 then nobody_connected else None),
      [ (75, "waiting", 4); (119, "waiting", 4); (120, "bus.timeout", 4) ] );
  ]

let commit_sent_again (_, again_ms, answer, expected) () =
  committing ~again_ms answer @@ fun held ->
  ignore
    (List.fold_left
       (fun now (at, standing, sendings) ->
         held.wait (at - now);
         Alcotest.(check (pair string int))
           (Printf.sprintf "how it stands and its sendings at %d ms" at)
           (standing, sendings)
           (stands held, List.length (channels_sent held));
         at)
       0 expected);
  let log = held.log () in
  let first = List.hd log in
  List.iteri
    (fun sending (entry : Testing.request_log_entry) ->
      Alcotest.(check string) "a commit" "mark:commit" entry.channel;
      Alcotest.(check string)
        "each sending is of the same batch"
        (Yojson.Safe.to_string first.payload)
        (Yojson.Safe.to_string entry.payload);
      Alcotest.(check (option string))
        "each sending is a request of its own"
        (Some ("asked-" ^ string_of_int (sending + 1)))
        entry.correlation_id)
    log

(* A wait can end late, as on a machine that slept. A commit whose wait between
   two sendings ends after its time is not sent again. *)
let commit_overslept () =
  committing (fun _ -> nobody_connected) @@ fun held ->
  held.move 120;
  held.wait 0;
  Alcotest.(check (pair string int))
    "it fails as its last sending did"
    ("bus.peer-unavailable", 1)
    (stands held, List.length (channels_sent held))

(* A refusal is the commit's failure in the record's own words. *)
let commit_refused () =
  committing (fun _ -> refuses_it None) @@ fun held ->
  match held.outcome () with
  | Some (Ok (Error { Request_failure.message; _ })) ->
      Alcotest.(check string) "the record's words" "the record says no" message
  | _ -> Alcotest.fail "a refused commit did not fail"

(* The codes a mark:commit-failed can state, each with the code its commit
   fails with. *)
let commit_refusals =
  let module Code = Records.Errors_codes_bus_request_codes_item in
  List.filter_map
    (fun ({ code; wire; _ } : Code.t) ->
      Option.map (fun wire -> (Code.Wire.to_string wire, code)) wire)
    (Protocol_data.errors_codes Protocol_root.root).bus_request.codes

(* A failed commit is sent again exactly when a follower would ask again after
   the same code. *)
let commit_refused_under (stated, code) () =
  let again =
    Retry.retryable Follow
      ~code:(Option.get (Error_codes.Request_failure_code.of_code code))
      ()
  in
  committing (function 0 -> refuses_it (Some stated) | _ -> has_it)
  @@ fun held ->
  Alcotest.(check string)
    "after its first sending"
    (if again then "waiting" else code)
    (stands held);
  held.wait 200;
  Alcotest.(check (pair string int))
    "in the end"
    (if again then ("established", 2) else (code, 1))
    (stands held, List.length (channels_sent held))

let commit_of_none () =
  committing ~annotations:[] (fun _ -> None) @@ fun held ->
  held.wait 200;
  Alcotest.(check string) "it is established" "established" (stands held);
  Alcotest.(check (list string)) "nothing is sent" [] (channels_sent held)

(* A settled job commits nothing, not even a batch of none. *)
let commit_of_settled () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let client, claims, _, sent, _ =
    claims_answering ~sw ~clock [ running "job-1" "mark" highlighting ]
  in
  let job = Option.get (Claims.next claims) in
  Worker.cancel job;
  List.iter
    (fun annotations ->
      match
        Worker.commit job
          (Client.subscription client)
          ~correlation_id:(fun () -> "asked-1")
          ~resource:(Result.get_ok (Identifiers.Resource_id.of_string "res-1"))
          ~annotations ()
      with
      | Ok () | Error _ -> Alcotest.fail "a settled job committed"
      | exception Invalid_argument _ -> ())
    [ [ annotated "ann-1" ]; [] ];
  Alcotest.(check (list string))
    "only its cancel is sent" [ "job:cancel" ]
    (List.map fst (sent ()));
  Claims.stop claims;
  Client.close client

(* What lets a job go, and what it says of the job. *)
let letting_go =
  [
    ( "its completion",
      (fun held ->
        Worker.Mark.complete held.job
          (decode Models.mark_job_result
             (`Assoc [ ("found", `Int 1); ("persisted", `Int 1) ]))),
      [ "job:complete" ] );
    ( "its failure",
      (fun held -> Worker.fail held.job ~error:"the model timed out"),
      [ "job:fail" ] );
    ("its cancel", (fun held -> Worker.cancel held.job), [ "job:cancel" ]);
    ("a stop", (fun held -> Claims.stop held.claims), [ "job:fail" ]);
    ( "a stop that settles nothing",
      (fun held -> Claims.stop ~settle:false held.claims),
      [] );
  ]

(* Where a commit waits when its job is let go or its caller abandons it, by
   what the record answers its first sending, and what has passed since: 10 ms
   of the 60 it waits for an answer or of the 25 between two sendings, or those
   25, over in the same turn. *)
let waits =
  [
    ("waiting for an answer", (fun _ -> None), fun held -> held.wait 10);
    ( "between two sendings",
      (fun _ -> nobody_connected),
      fun held -> held.wait 10 );
    ( "as the wait between two is over",
      (fun _ -> nobody_connected),
      fun held ->
        held.wait 24;
        held.move 1 );
  ]

(* WORKER-CONTRACT L10: what lets a job go does not wait for its commit. It
   says what it says at once, and the commit has failed, with no time passing,
   and is not sent again. *)
let commit_let_go answer reach let_go says () =
  committing answer @@ fun held ->
  reach held;
  Alcotest.(check (pair string int))
    "the commit waits, sent once" ("waiting", 1)
    (stands held, List.length (channels_sent held));
  let_go held;
  held.wait 0;
  Alcotest.(check string) "the commit has ended" "bus.closed" (stands held);
  held.wait 200;
  Alcotest.(check (list string))
    "nothing more of it is sent" ("mark:commit" :: says) (channels_sent held)

(* A caller that cancels the fiber of its commit is given its cancellation as
   itself. Nothing more is sent, and the job is still held. *)
let commit_abandoned answer reach () =
  committing answer @@ fun held ->
  reach held;
  held.abandon ();
  held.wait 0;
  Alcotest.(check string) "the cancellation is raised" "abandoned" (stands held);
  held.wait 200;
  Alcotest.(check (list string))
    "nothing more is sent" [ "mark:commit" ] (channels_sent held);
  Worker.cancel held.job;
  Alcotest.(check (list string))
    "the job can still be settled"
    [ "mark:commit"; "job:cancel" ]
    (channels_sent held)

(* The messages of a held job whose work [around] runs, handed the job:
   job:start, a mark:commit nobody answers, sent twice, and job:complete. Gives
   each, in order, with the traceparent it was sent in, and the job's trace. *)
let held_job_sent around =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono, clock = mock_clock () in
  let claimed = ref false and heard = ref [] in
  let client, claims =
    claims_over ~sw ~clock
      ~heard:(fun ~channel ~traceparent ->
        if channel <> "job:claim" then heard := (channel, traceparent) :: !heard)
      (fun _ ~channel _ ->
        if channel = "job:claim" && not !claimed then (
          claimed := true;
          Some ("job:claimed", running "job-1" "mark" highlighting))
        else None)
  in
  let job = Option.get (Claims.next claims) in
  around job (fun () ->
      Worker.start job ();
      commit_unacknowledged ~mono ~clock client job;
      Worker.Mark.complete job
        (decode Models.mark_job_result
           (`Assoc [ ("found", `Int 1); ("persisted", `Int 1) ])));
  let trace = (Worker.trace job).traceparent in
  Claims.stop claims;
  Client.close client;
  (List.rev !heard, trace)

let job_messages = [ "job:start"; "mark:commit"; "mark:commit"; "job:complete" ]

(* A span begun in a held job's trace, as a worker's span for the job is,
   running [f] in it. *)
let in_job_span job f =
  Otel.Trace_provider.with_
    ~parent_ctx:
      (Otel.Span_ctx.of_w3c_trace_context_exn
         (Bytes.of_string (Worker.trace job).traceparent))
    "job:mark" f

(* Each message, sent from where nothing records a span of its own, is sent in
   the job's trace as the job states it. *)
let sent_as_stated (heard, trace) =
  Alcotest.(check (list (pair string (option string))))
    "each message is sent in the job's trace as it states it"
    (List.map (fun channel -> (channel, Some trace)) job_messages)
    heard

(* WORKER-CONTRACT T1: code in a span of the held job's own trace, as a
   worker's span for the job is, keeps it. Each message the job sends there,
   its lifecycle and each sending of a commit, is sent in a span of its own,
   recorded, whose parent is that span. *)
let held_job_in_its_own_span () =
  with_tracer Otel.Trace_sampler.always_on (fun recorded ->
      let worker = ref None in
      let heard, trace =
        held_job_sent (fun job work ->
            in_job_span job (fun span ->
                worker := Some span;
                work ()))
      in
      let worker = Option.get !worker in
      let trace_id sent = List.nth (String.split_on_char '-' sent) 1 in
      let span_id sent = List.nth (String.split_on_char '-' sent) 2 in
      let parent_of sent =
        List.find_map
          (fun span ->
            if
              Otel.Span_id.to_hex (Otel.Span.id span) = span_id sent
              && Otel.Proto.Trace.span_has_parent_span_id span
            then
              Some
                Otel.(
                  Span_id.to_hex
                    (Span_id.of_bytes Proto.Trace.(span.parent_span_id)))
            else None)
          (recorded ())
      in
      let worker = Some (Otel.Span_id.to_hex (Otel.Span.id worker)) in
      Alcotest.(check (list (triple string string (option string))))
        "each is sent in the job's trace, in a child of the worker's span"
        (List.map
           (fun channel -> (channel, trace_id trace, worker))
           job_messages)
        (List.map
           (fun (channel, sent) ->
             match sent with
             | Some sent -> (channel, trace_id sent, parent_of sent)
             | None -> (channel, "none", None))
           heard))

(* Code in a span of another trace, as a worker's code serving something else
   is, gives way: each message is sent in the job's trace. *)
let held_job_elsewhere () =
  with_tracer Otel.Trace_sampler.always_on (fun _ ->
      sent_as_stated
        (held_job_sent (fun _ work ->
             Otel.Trace_provider.with_ "elsewhere" (fun _ -> work ()))))

(* A span of the job's trace that the sampler dropped is still the span the
   messages are sent in: each is sent in the job's trace, unsampled (EVENT-BUS
   § Trace context on a relayed frame). One begun with no tracer installed
   gives way: each is sent in the job's trace as the job states it. Either
   way, no message is sent in no trace. *)
let held_job_unrecorded () =
  with_tracer Otel.Trace_sampler.always_off (fun _ ->
      let heard, trace =
        held_job_sent (fun job work -> in_job_span job (fun _ -> work ()))
      in
      let in_trace sent =
        match String.split_on_char '-' sent with
        | [ _; trace; _; flags ] -> (trace, flags)
        | _ -> (sent, "")
      in
      Alcotest.(check (list (pair string (option (pair string string)))))
        "each message is sent in the job's trace, unsampled"
        (List.map
           (fun channel -> (channel, Some (fst (in_trace trace), "00")))
           job_messages)
        (List.map
           (fun (channel, sent) -> (channel, Option.map in_trace sent))
           heard));
  sent_as_stated
    (held_job_sent (fun job work -> in_job_span job (fun _ -> work ())))

(* Every job:claimed reply the worker cases send, as the case states it, with
   the record the case says the worker holds from it: a reply the backend
   emits, or a frame it carries as written (one that carries no trace among
   them). Each value the suite binds before a case begins is its name, and
   each a `let` step binds its value. *)
let worker_claims () =
  let suite =
    List.map (fun name -> (name, text name)) [ "r1"; "r2"; "r3"; "a1"; "a2" ]
    @ List.map
        (fun name -> (name, text ("did:web:example.org:users:" ^ name)))
        [ "client"; "participant" ]
  in
  let rec resolved names : Yojson.Safe.t -> Yojson.Safe.t = function
    | `Assoc [ ("$var", `String name) ] -> (
        match List.assoc_opt name names with
        | Some value -> value
        | None -> text name)
    | `Assoc members ->
        `Assoc
          (List.map (fun (name, value) -> (name, resolved names value)) members)
    | `List items -> `List (List.map (resolved names) items)
    | value -> value
  in
  let safe raw = Yojson.Safe.from_string (Yojson.Raw.to_string raw) in
  List.concat_map
    (fun ({ name = file; json = case } : Protocol_data.corpus_case) ->
      let steps =
        (Records.Conformance_case.of_model
           (decode Models.conformance_case case))
          .steps
      in
      let _, _, claims =
        List.fold_left
          (fun (names, reply, claims) (step : Records.Conformance_step.t) ->
            match step with
            | Let { let_ } ->
                ( List.map
                    (fun (name, value) -> (name, resolved names (safe value)))
                    let_
                  @ names,
                  reply,
                  claims )
            | Backend { backend = Emit; with_ = Some with_; _ }
              when Option.map safe (List.assoc_opt "channel" with_)
                   = Some (text "job:claimed") ->
                ( names,
                  Option.map
                    (fun payload -> resolved names (safe payload))
                    (List.assoc_opt "payload" with_),
                  claims )
            | Backend { backend = Carry; with_ = Some with_; _ }
              when Option.map
                     (fun frame -> J.member "channel" (safe frame))
                     (List.assoc_opt "frame" with_)
                   = Some (text "job:claimed") ->
                ( names,
                  Option.map
                    (fun frame ->
                      resolved names (J.member "payload" (safe frame)))
                    (List.assoc_opt "frame" with_),
                  claims )
            | Claimed { claimed } -> (
                match reply with
                | Some payload ->
                    ( names,
                      None,
                      (file, payload, resolved names (safe claimed)) :: claims
                    )
                | None ->
                    Alcotest.failf "%s: a job is held from no job:claimed" file)
            | _ -> (names, reply, claims))
          (suite, None, []) steps
      in
      List.rev claims)
    worker_suite

(* WORKER-CONTRACT R3, surface.json's held job description: a held job gives
   its params as the worker read them, typed by its jobType, each member as
   the job:claimed reply carried it. Read from every job:claimed reply the
   worker cases send and the record each says the worker holds, each received
   through the transport as a worker receives it. *)
let claims_description () =
  let claims = worker_claims () in
  let verbs =
    List.sort_uniq compare
      (List.map (fun (_, _, held) -> J.member "jobType" held) claims)
  in
  Alcotest.(check (list string))
    "the cases hold jobs of both verbs" [ "mark"; "yield" ]
    (List.map J.to_string verbs);
  List.iter
    (fun (file, payload, held) ->
      Eio_mock.Backend.run @@ fun () ->
      Switch.run @@ fun sw ->
      let _, clock = mock_clock () in
      let client, claims, _, _, _ = claims_answering ~sw ~clock [ payload ] in
      let job = Option.get (Claims.next claims) in
      let verb, written =
        match Worker.description job with
        | Worker.Mark params -> ("mark", Records.Mark_job_params.to_json params)
        | Yield params -> ("yield", Records.Generation_job_params.to_json params)
      in
      Alcotest.(check string)
        (file ^ ": typed by its jobType")
        (J.to_string (J.member "jobType" held))
        verb;
      (* The params as the reply carried them: the record the case says the
         worker holds may state them as `_`, which matches anything. *)
      let params = J.member "params" (J.member "response" payload) in
      (match Yojson.Safe.from_string (Yojson.Raw.to_string written) with
      | `Assoc members ->
          List.iter
            (fun (name, value) ->
              let carried = J.member name params in
              if carried <> value then
                Alcotest.failf "%s: its %s, carried as %s, was given as %s" file
                  name
                  (Yojson.Safe.to_string carried)
                  (Yojson.Safe.to_string value))
            members
      | _ -> Alcotest.failf "%s: its description is no object" file);
      Claims.stop claims;
      Client.close client)
    claims

(* A number is written back as every Xynolog SDK writes it (number_cases.ml
   runs Protocol's table of them). A corpus value, decoded into its record and
   written back, is the same bytes; and a whole float a record holds is
   written with no point. *)
let numbers_written_back () =
  let stated suite file name =
    let rec bound = function
      | `Assoc [ ("$var", _) ] -> `String "r1"
      | `Assoc members ->
          `Assoc (List.map (fun (key, value) -> (key, bound value)) members)
      | `List values -> `List (List.map bound values)
      | value -> value
    in
    let steps = J.to_list (J.member "steps" (corpus_case suite file)) in
    match
      List.find_map
        (fun step ->
          match J.member "let" step with
          | `Assoc lets -> List.assoc_opt name lets
          | _ -> None)
        steps
    with
    | Some value -> Yojson.Safe.to_string (bound value)
    | None -> Alcotest.failf "%s lets no %s" file name
  in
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
  let anchored = stated sdk_suite "content-read" "anchored" in
  Alcotest.(check string)
    "content-read's anchored text, ocrConfidence 91.5 among whole numbers"
    (by_name anchored)
    (by_name
       (written_back Models.extracted_text Records.Extracted_text.of_model
          Records.Extracted_text.to_json anchored));
  (* The job's params less JobParams' resourceId, which the verb's params
     do not hold. *)
  let params =
    match
      J.member "params"
        (Yojson.Safe.from_string (stated worker_suite "claim-on-start" "job"))
    with
    | `Assoc members ->
        Yojson.Safe.to_string (`Assoc (List.remove_assoc "resourceId" members))
    | _ -> Alcotest.fail "claim-on-start's params are no object"
  in
  Alcotest.(check string)
    "claim-on-start's params, density 3" params
    (written_back Models.highlighting_job_params
       Records.Highlighting_job_params.of_model
       Records.Highlighting_job_params.to_json params);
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

(* WORKER-CONTRACT R3: a claimed job whose params are not its job type's is
   failed at once, never handed out and never started, and the worker claims
   again. *)
let claims_malformed_params () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let untitled =
    [
      ("storageUri", text "file://generated/one.md");
      ("context", gathered on_resource);
    ]
  in
  let traceparent = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01" in
  let arrived job =
    "00-0af7651916cd43dd8448eb211c80319c-00000000000000" ^ job ^ "-01"
  in
  let client, claims, claimed, sent, traced =
    claims_answering ~sw ~clock
      ~trace:(fun () -> Some { traceparent; tracestate = None })
      [
        running ~arrived:(arrived "01") "job-1" "yield" untitled;
        running ~retry_count:1 ~arrived:(arrived "02") "job-2" "mark"
          (highlighting @ [ ("density", text "many") ]);
        running ~arrived:(arrived "03") "job-3" "yield"
          (generation
             (gathered
                ~more:[ ("semanticContext", `Null) ]
                (on_annotation "ann-7")));
        running ~arrived:(arrived "04") "job-4" "mark" highlighting;
      ]
  in
  let job = Option.get (Claims.next claims) in
  Alcotest.(check string) "the fourth is handed out" "job-4" (Worker.id job);
  Alcotest.(check int) "it goes on claiming after each" 4 !claimed;
  let failed id job_type attempt error =
    ( "job:fail",
      `Assoc
        (List.sort compare
           [
             ("resourceId", text "res-1");
             ("jobId", text id);
             ("jobType", text job_type);
             ("attempt", `Int attempt);
             ("error", text error);
             ("failureClass", text "deterministic");
             ("willRetry", `Bool false);
           ]) )
  in
  let sorted = function
    | channel, `Assoc members -> (channel, `Assoc (List.sort compare members))
    | frame -> frame
  in
  Alcotest.(check (list (pair string string)))
    "a job:fail for each, and no job:start"
    (List.map
       (fun (channel, payload) -> (channel, Yojson.Safe.to_string payload))
       [
         failed "job-1" "yield" 1
           "the params of a `yield` job are not `GenerationJobParams`'s: it \
            has no `title`";
         failed "job-2" "mark" 2
           "the params of a `mark` job are not `MarkJobParams`'s: its \
            `density` is malformed";
         failed "job-3" "yield" 1
           "the params of a `yield` job are not `GenerationJobParams`'s: its \
            `context.semanticContext` is malformed";
       ])
    (List.map
       (fun frame ->
         let channel, payload = sorted frame in
         (channel, Yojson.Safe.to_string payload))
       (sent ()));
  Alcotest.(check (list (pair string (option string))))
    "each claim in the trace it is made in, and each job:fail in the trace its \
     job:claimed arrived in, as a held job's"
    [
      ("job:claim", Some traceparent);
      ("job:fail", Some (arrived "01"));
      ("job:claim", Some traceparent);
      ("job:fail", Some (arrived "02"));
      ("job:claim", Some traceparent);
      ("job:fail", Some (arrived "03"));
      ("job:claim", Some traceparent);
    ]
    (traced ());
  Alcotest.(check string)
    "the job handed out states the trace its job:claimed arrived in"
    (arrived "04") (Worker.trace job).traceparent;
  let _release =
    Claims.refused claims
      ~on_value:(fun _ -> Alcotest.fail "a failed job was said as a refusal")
      ~on_close:ignore
  in
  Claims.stop claims;
  Client.close client

(* A job:fail for params not the job type's that cannot be sent is the
   dispatcher's sweep's to conclude: the worker claims again all the same, and
   says no refusal. *)
let claims_unsent_failure () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let client, claims, claimed, _, traced =
    claims_answering ~sw ~clock
      ~refuses:(fun channel -> channel = "job:fail")
      [
        running "job-1" "mark" [ ("motivation", text "tagging") ];
        running "job-2" "mark" highlighting;
      ]
  in
  let job = Option.get (Claims.next claims) in
  Alcotest.(check string) "the next is handed out" "job-2" (Worker.id job);
  Alcotest.(check int) "it claims again" 2 !claimed;
  Alcotest.(check (list string))
    "the failure was sent, and refused"
    [ "job:claim"; "job:fail"; "job:claim" ]
    (List.map fst (traced ()));
  let _release =
    Claims.refused claims
      ~on_value:(fun _ ->
        Alcotest.fail "an unsent failure was said as a refusal")
      ~on_close:ignore
  in
  Worker.cancel job;
  Claims.stop claims;
  Client.close client

(* A message a held job cannot send leaves the job usable: what sending
   raised reaches the worker, and the job is settled after. *)
let held_job_raise () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let _, clock = mock_clock () in
  let client, claims, _, sent, _ =
    claims_answering ~sw ~clock
      ~refuses:(fun channel -> channel = "job:report-progress")
      [ running "job-1" "mark" highlighting ]
  in
  let job = Option.get (Claims.next claims) in
  Worker.start job ();
  (match
     Worker.progress job
       (Records.Job_progress.of_model
          (decode Models.job_progress (`Assoc [ ("percentage", `Int 10) ])))
   with
  | () -> Alcotest.fail "a refused progress was sent"
  | exception Http_wire.Failed _ -> ());
  Worker.cancel job;
  Alcotest.(check bool) "the job is settled" true (Worker.settled job);
  Alcotest.(check bool)
    "its cancel was sent" true
    (List.mem_assoc "job:cancel" (sent ()));
  Claims.stop claims;
  Client.close client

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
  let page =
    `Assoc
      [
        ( "jobs",
          `List
            [
              job_held ~id:"job-1" "running"
                [ started_at; ("progress", `Assoc []) ];
              job_held ~id:"job-2" ~job_type:"yield" "complete"
                [ started_at; completed_at; ("result", `Assoc []) ];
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
module Errors_cases = Xynolog.Protocol_data.Session_registry_errors_cases

let session_registry_errors_cases =
  Xynolog.Protocol_data.session_registry_errors_cases Protocol_root.root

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
  Alcotest.run "OCaml registry and discovery"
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
      ( "discovery",
        [
          Alcotest.test_case "document and diff" `Quick discovery;
          Alcotest.test_case "a fetch unanswered within the request timeout"
            `Quick unanswered_discovery;
          Alcotest.test_case "shared clock" `Quick controlled;
        ] );
      ( "following a job",
        [
          Alcotest.test_case "an ask the bus found no peer for is asked again"
            `Quick
            (follower_refused
               ~failure:
                 (`Assoc
                    [
                      ("code", text "peer-unavailable");
                      ("message", text "no peer");
                    ])
               ~ends:None);
          Alcotest.test_case "an ask the bus refused ends the follower" `Quick
            (follower_refused
               ~failure:(`Assoc [ ("message", text "refused") ])
               ~ends:(Some (`Bus_request Error_codes.Bus_request.Rejected)));
          Alcotest.test_case "a generation's stall deadline" `Quick
            generation_stall;
          Alcotest.test_case "a complete status carries its result" `Quick
            (follower_polled
               ~result:(`Assoc [ ("found", `Int 3); ("persisted", `Int 2) ])
               ~ends:None
               ~reported:
                 (Some (`Assoc [ ("found", `Int 3); ("persisted", `Int 2) ])));
          Alcotest.test_case "a complete status's empty result is none" `Quick
            (follower_polled ~result:(`Assoc []) ~ends:None
               ~reported:(Some `Null));
          Alcotest.test_case "a complete status without its result is refused"
            `Quick
            (follower_polled
               ~ends:(Some (`Transport Error_codes.Transport.Error))
               ~reported:None);
          Alcotest.test_case "a status of another job is refused" `Quick
            (follower_polled ~id:"job-2" ~result:(`Assoc [])
               ~ends:(Some (`Transport Error_codes.Transport.Error))
               ~reported:None);
          Alcotest.test_case "a status of another verb's job is refused" `Quick
            (follower_polled ~job_type:"yield" ~result:(`Assoc [])
               ~ends:(Some (`Transport Error_codes.Transport.Error))
               ~reported:None);
          Alcotest.test_case "a result of another verb's is refused" `Quick
            (follower_polled
               ~result:
                 (`Assoc
                    [
                      ("resourceId", text "res-2");
                      ("resourceName", text "made");
                      ("truncated", `Bool false);
                      ("citations", `Int 0);
                      ("citationsDropped", `Int 0);
                    ])
               ~ends:(Some (`Transport Error_codes.Transport.Error))
               ~reported:None);
          Alcotest.test_case "a failed status ends the follower" `Quick
            (follower_ended
               ~job:
                 (job_held "failed"
                    [
                      started_at;
                      completed_at;
                      ("error", text "the worker gave up");
                      ("failureClass", text "deterministic");
                    ])
               ~ends:
                 ("job.failed", Some "the worker gave up", Some "deterministic"));
          Alcotest.test_case "a cancelled status ends the follower" `Quick
            (follower_ended
               ~job:
                 (job_held "cancelled"
                    [
                      completed_at;
                      ("cancelledBy", text "did:web:kb.example:users:one");
                    ])
               ~ends:("job.cancelled", None, None));
          Alcotest.test_case "a cancellation announced ends its job's follower"
            `Quick follower_cancelled;
          Alcotest.test_case "a cancellation ahead of the job's id is held"
            `Quick follower_cancelled_early;
          Alcotest.test_case "a conclusion refused is reported" `Quick
            follower_conclusion_refused;
          Alcotest.test_case "a silent worker's job fails as a job:fail says"
            `Quick follower_swept;
          Alcotest.test_case "a setback stops the asking for the job's status"
            `Quick follower_retried;
          Alcotest.test_case "a setback starts the stall deadline again" `Quick
            follower_stalled;
          Alcotest.test_case
            "asking for the job's status puts no stall deadline off" `Quick
            follower_stalled_while_asking;
          Alcotest.test_case "a generation about no resource is refused" `Quick
            (generation_unfocused on_resource);
          Alcotest.test_case
            "a generation about an annotation of no resource is refused" `Quick
            (generation_unfocused (on_annotation "ann-7"));
        ] );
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
      ( "claims",
        [
          Alcotest.test_case "refusals kept for the first reader" `Quick
            claims_refused;
          Alcotest.test_case "stalls kept for the first reader" `Quick
            claims_stalled;
          Alcotest.test_case "a yield job is anchored to its focus" `Quick
            claims_anchor;
          Alcotest.test_case "a job whose params are not its job type's" `Quick
            claims_malformed_params;
          Alcotest.test_case "a job handed over in no trace has one of its own"
            `Quick claims_traceless;
          Alcotest.test_case
            "an installed tracer's sampler flags a job's fresh trace" `Quick
            claims_traceless_traced;
          Alcotest.test_case
            "a held job's message keeps a span of its trace as its parent"
            `Quick held_job_in_its_own_span;
          Alcotest.test_case
            "a held job's message in another trace is sent in the job's" `Quick
            held_job_elsewhere;
          Alcotest.test_case
            "a held job's message where nothing records it is sent in the \
             job's trace"
            `Quick held_job_unrecorded;
          Alcotest.test_case "a held job gives its params typed by its verb"
            `Quick claims_description;
          Alcotest.test_case "a number is written back as every SDK writes it"
            `Quick numbers_written_back;
          Alcotest.test_case "a failure that cannot be sent" `Quick
            claims_unsent_failure;
          Alcotest.test_case "a message a job cannot send leaves it usable"
            `Quick held_job_raise;
          Alcotest.test_case "commands carry every member of their record"
            `Quick held_job_commands;
          Alcotest.test_case "each message says the instrument it is given"
            `Quick held_job_instruments;
          Alcotest.test_case "a cancel the store fails keeps its words" `Quick
            job_cancel_failed;
          Alcotest.test_case "a page of the queue's jobs" `Quick jobs_listed;
          Alcotest.test_case "the channels a commit is answered on" `Quick
            commit_channels;
          Alcotest.test_case "a commit of no annotations" `Quick commit_of_none;
          Alcotest.test_case "a commit of a settled job" `Quick
            commit_of_settled;
          Alcotest.test_case "a commit the record refuses" `Quick commit_refused;
          Alcotest.test_case "a commit whose wait ends after its time" `Quick
            commit_overslept;
          Alcotest.test_case "the wire case failure-codes" `Quick
            (wire_request_case "failure-codes");
          Alcotest.test_case "the wire case job-cancel-outcomes" `Quick
            (wire_request_case "job-cancel-outcomes");
        ]
        @ List.map
            (fun ((why, _, _, _) as row) ->
              Alcotest.test_case ("a commit: " ^ why) `Quick
                (commit_sent_again row))
            commits_sent_again
        @ List.map
            (fun ((stated, _) as row) ->
              Alcotest.test_case
                ("a commit refused under " ^ stated)
                `Quick (commit_refused_under row))
            commit_refusals
        @ List.concat_map
            (fun (where, answer, reach) ->
              Alcotest.test_case
                ("a commit abandoned " ^ where)
                `Quick
                (commit_abandoned answer reach)
              :: List.map
                   (fun (what, let_go, says) ->
                     Alcotest.test_case
                       ("a commit ended by " ^ what ^ ", " ^ where)
                       `Quick
                       (commit_let_go answer reach let_go says))
                   letting_go)
            waits );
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
