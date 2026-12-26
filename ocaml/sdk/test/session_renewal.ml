open Eio.Std
module Session = Xynolog.Session

let token claims =
  "header."
  ^ Base64.encode_exn ~pad:false ~alphabet:Base64.uri_safe_alphabet claims
  ^ ".signature"

let settle () =
  for _ = 1 to 24 do
    Fiber.yield ()
  done

module C = Xynolog.Protocol_data.Session_cases

let session_cases = Xynolog.Protocol_data.session_cases Protocol_root.root

(* Shared cases from session/cases.json. *)
let table () =
  let seconds = Option.map float_of_int in
  List.iter
    (fun (case : C.refresh_schedule_item) ->
      let jwt =
        match (case.token, case.claims) with
        | Some literal, _ -> literal
        | None, Some claims ->
            token (Yojson.Safe.to_string (C.claims_json claims))
        | None, None -> Alcotest.fail "a schedule case states no token"
      in
      Alcotest.(check (option (float 0.)))
        case.why (seconds case.delay)
        (Session.refresh_delay ~now:(float_of_int case.now) jwt))
    session_cases.refresh_schedule;
  List.iter
    (fun (case : C.token_expiry_item) ->
      Alcotest.(check (option (float 0.)))
        case.why (seconds case.exp)
        (Session.token_expiry case.token))
    session_cases.token_expiry

let proactive () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let base = Eio_mock.Clock.Mono.make () in
  let wall = Eio_mock.Clock.make () in
  let armed, arm = Promise.create () in
  let module Timer = struct
    type t = unit
    type time = Mtime.t

    let now () = Eio.Time.Mono.now base

    let sleep_until () due =
      if not (Promise.is_resolved armed) then Promise.resolve arm due;
      Eio.Time.Mono.sleep_until base due
  end in
  let monotonic = Eio.Resource.T ((), Eio.Time.Pi.clock (module Timer)) in
  let clock =
    Xynolog.Clock.make ~monotonic ~wall ~jitter:(Random.State.make [| 1 |])
  in
  let initial = token {|{"iat":0,"exp":15}|} in
  let entered, enter = Promise.create () in
  let release, finish = Promise.create () in
  let calls = ref 0 in
  let session =
    Session.start ~timing:Xynolog.Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some initial)
      ~renew:(fun ~holding ->
        incr calls;
        Alcotest.(check (option string))
          "a scheduled renewal is handed the token it renews" (Some initial)
          holding;
        Promise.resolve enter ();
        Promise.await release;
        Session.Renewed "replacement")
      ()
  in
  let due = Promise.await armed in
  let before = Mtime.of_uint64_ns (Int64.pred (Mtime.to_uint64_ns due)) in
  let barrier =
    Fiber.fork_promise ~sw (fun () -> Eio.Time.Mono.sleep_until base before)
  in
  Eio_mock.Clock.Mono.set_time base before;
  Promise.await_exn barrier;
  Alcotest.(check int) "no renewal before deadline" 0 !calls;
  Eio_mock.Clock.Mono.set_time base due;
  Promise.await entered;
  let refused =
    Fiber.fork_promise ~sw (fun () ->
        Session.refresh_refused session ~refused:initial)
  in
  Promise.resolve finish ();
  Alcotest.(check (option string))
    "refusal joins in-flight renewal" (Some "replacement")
    (Promise.await_exn refused);
  Alcotest.(check int) "one issuer call" 1 !calls;
  Session.close session;
  Session.await_closed session

let backoff () =
  let open Xynolog in
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono = Eio_mock.Clock.Mono.make () in
  let wall = Eio_mock.Clock.make () in
  let clock =
    Clock.make ~monotonic:mono ~wall ~jitter:(Random.State.make [| 1 |])
    |> fun clock -> Clock.with_jitter clock (fun () -> 0.)
  in
  let refused = token {|{"iat":0,"exp":3600}|} in
  let handed = ref [] in
  let answers = ref [ Session.Unavailable; Session.Renewed "replacement" ] in
  let session =
    Session.start ~timing:Xynolog.Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some refused)
      ~renew:(fun ~holding ->
        handed := holding :: !handed;
        match !answers with
        | answer :: rest ->
            answers := rest;
            answer
        | [] -> Alcotest.fail "renewed again after a renewal was made")
      ()
  in
  Session.manage session (fun ~current:_ ~refused:_ outcome -> outcome);
  Alcotest.(check (option string))
    "a renewal that got no answer gives no token" None
    (Session.refresh_refused session ~refused);
  settle ();
  Eio_mock.Clock.Mono.set_time mono
    (Option.get
       (Mtime.add_span (Clock.monotonic_now clock) Mtime.Span.(6000 * ms)));
  settle ();
  Alcotest.(check (list (option string)))
    "the refusal's renewal and the backoff's are each handed the refused token"
    [ Some refused; Some refused ]
    (List.rev !handed);
  Alcotest.(check (option string))
    "the backoff renews it" (Some "replacement")
    (Session.credential session);
  Session.close session;
  Session.await_closed session

(* The wait runs out and the refusal's renewal is let go with no yield between,
   so the session's timer runs before the renewal publishes its token, and the
   schedule only after it. *)
let replaced_before_due () =
  let open Xynolog in
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono = Eio_mock.Clock.Mono.make () in
  let wall = Eio_mock.Clock.make () in
  let clock =
    Clock.make ~monotonic:mono ~wall ~jitter:(Random.State.make [| 1 |])
  in
  let initial = token {|{"iat":0,"exp":3600}|} in
  let release, finish = Promise.create () in
  let handed = ref [] in
  let session =
    Session.start ~timing:Xynolog.Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some initial)
      ~renew:(fun ~holding ->
        handed := holding :: !handed;
        Promise.await release;
        Session.Renewed "replacement")
      ()
  in
  let refused =
    Fiber.fork_promise ~sw (fun () ->
        Session.refresh_refused session ~refused:initial)
  in
  settle ();
  Eio_mock.Clock.Mono.set_time mono
    (Option.get
       (Mtime.add_span (Clock.monotonic_now clock) Mtime.Span.(3600 * s)));
  Promise.resolve finish ();
  Alcotest.(check (option string))
    "the refusal is given the renewed token" (Some "replacement")
    (Promise.await_exn refused);
  settle ();
  Alcotest.(check (list (option string)))
    "the wait for the replaced token renews nothing" [ Some initial ]
    (List.rev !handed);
  Session.close session;
  Session.await_closed session

let replaced_before_backoff () =
  let open Xynolog in
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono = Eio_mock.Clock.Mono.make () in
  let wall = Eio_mock.Clock.make () in
  let clock =
    Clock.make ~monotonic:mono ~wall ~jitter:(Random.State.make [| 1 |])
    |> fun clock -> Clock.with_jitter clock (fun () -> 0.)
  in
  let advance span =
    Eio_mock.Clock.Mono.set_time mono
      (Option.get (Mtime.add_span (Clock.monotonic_now clock) span))
  in
  let initial = token {|{"iat":0,"exp":3600}|} in
  let release, finish = Promise.create () in
  let handed = ref [] in
  let session =
    Session.start ~timing:Xynolog.Client_timing.transport_defaults
      ~keep_on_unavailable:true ~sw ~clock ~initial_token:(Some initial)
      ~renew:(fun ~holding ->
        handed := holding :: !handed;
        match !handed with
        | [ _ ] -> Session.Unavailable
        | _ ->
            Promise.await release;
            Session.Renewed "replacement")
      ()
  in
  advance Mtime.Span.(3600 * s);
  settle ();
  let refused =
    Fiber.fork_promise ~sw (fun () ->
        Session.refresh_refused session ~refused:initial)
  in
  settle ();
  advance Mtime.Span.(6000 * ms);
  Promise.resolve finish ();
  Alcotest.(check (option string))
    "the refusal is given the renewed token" (Some "replacement")
    (Promise.await_exn refused);
  settle ();
  Alcotest.(check (list (option string)))
    "the backoff for the replaced token renews nothing"
    [ Some initial; Some initial ]
    (List.rev !handed);
  Session.close session;
  Session.await_closed session

(* The renewal's answer is let go and the session closed with no yield between,
   so the renewal takes its answer up only once the session is closed. *)
let closed_before_answer_taken () =
  let open Xynolog in
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono = Eio_mock.Clock.Mono.make () in
  let wall = Eio_mock.Clock.make () in
  let clock =
    Clock.make ~monotonic:mono ~wall ~jitter:(Random.State.make [| 1 |])
  in
  let initial = token {|{"iat":0,"exp":3600}|} in
  let release, finish = Promise.create () in
  let asked = ref 0 in
  let judged = ref 0 in
  let session =
    Session.start ~timing:Xynolog.Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some initial)
      ~renew:(fun ~holding:_ ->
        incr asked;
        Promise.await release;
        Session.Renewed "late")
      ()
  in
  Session.manage session (fun ~current:_ ~refused:_ outcome ->
      incr judged;
      outcome);
  let refused =
    Fiber.fork_promise ~sw (fun () ->
        Session.refresh_refused session ~refused:initial)
  in
  settle ();
  Promise.resolve finish ();
  Session.close session;
  Alcotest.(check (option string))
    "the refusal waiting on the renewal the close ended is given no token" None
    (Promise.await_exn refused);
  Session.await_closed session;
  Alcotest.(check int)
    "what the renewal brings back once the session is closed ends nothing" 0
    !judged;
  Alcotest.(check (option string))
    "the token the renewal brings back is not taken" None
    (Session.credential session);
  Alcotest.(check (option string))
    "a refusal once the session is closed is given no token" None
    (Session.refresh_refused session ~refused:initial);
  Alcotest.(check (option string))
    "a refusal of a token already replaced is given no token" None
    (Session.refresh_refused session ~refused:"replaced");
  Alcotest.(check int) "the issuer is asked once" 1 !asked

(* The issuer holds its answer to the kept sign-in's refresh while a refusal
   waits on it, and the session closes. *)
let kept_renewal_runs_to_its_end () =
  let open Xynolog in
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono = Eio_mock.Clock.Mono.make () in
  let wall = Eio_mock.Clock.make () in
  let clock =
    Clock.make ~monotonic:mono ~wall ~jitter:(Random.State.make [| 1 |])
  in
  let known model body = Result.get_ok (Models.decode model body) in
  let endpoint =
    known Models.kb_endpoint
      {|{"kind":"http","host":"localhost","port":4010,"protocol":"http"}|}
  in
  let description =
    known Models.kb_description {|{"name":"KB","domain":"kb.example"}|}
  in
  let storage_data = Hashtbl.create 4 in
  let storage = Table_storage.make storage_data in
  let browser =
    Registry.new_xynolog_browser
      {
        storage;
        clock;
        transport_timing = Xynolog.Client_timing.transport_defaults;
        http = (fun _ -> Alcotest.fail "the issuer was asked");
        sw;
        fresh_id = (fun () -> "kb");
        factory = (fun _ -> assert false);
      }
  in
  let credential : Records.Stored_session.t =
    {
      access = Records.Access_token.Access_token "original";
      refresh = "refresh";
      client_id = "browser";
      token_endpoint = "https://issuer.example/token";
      revocation_endpoint = None;
      person_key = None;
    }
  in
  ignore
    (Result.get_ok
       (Registry.record_sign_in browser
          {
            endpoint;
            description;
            session = credential;
            kb_id = None;
            expected_did = None;
            expected_name = None;
          }));
  let kept = Registry.kept_in storage "kb" in
  let release, finish = Promise.create () in
  let asked = ref 0 in
  let issuer _ =
    incr asked;
    Promise.await release;
    (200, {|{"access_token":"renewed","refresh_token":"rotated"}|})
  in
  let session =
    Session.start ~timing:Xynolog.Client_timing.transport_defaults
      ~keep_on_unavailable:true
      ~on_rejected:(fun token -> kept.forget ~holding:token)
      ~sw ~clock ~initial_token:(Some "original")
      ~renew:
        (Registry.renew_kept kept ~clock
           ~timing:Xynolog.Client_timing.transport_defaults ~http:issuer)
      ()
  in
  let refused =
    Fiber.fork_promise ~sw (fun () ->
        Session.refresh_refused session ~refused:"original")
  in
  settle ();
  Session.close session;
  Alcotest.(check (option string))
    "the refusal waiting on the renewal is given no token at once" None
    (Promise.await_exn refused);
  let closed =
    Fiber.fork_promise ~sw (fun () -> Session.await_closed session)
  in
  settle ();
  Alcotest.(check bool)
    "the close waits for the renewal under way" false
    (Promise.is_resolved closed);
  Promise.resolve finish ();
  Promise.await_exn closed;
  Alcotest.(check (option string))
    "the kept sign-in holds the refresh token the renewal brought"
    (Some "rotated")
    (Option.map
       (fun (held : Records.Stored_session.t) -> held.refresh)
       (kept.held ()));
  Alcotest.(check (option string))
    "the closed session takes no token from it" None
    (Session.credential session);
  Alcotest.(check (option string))
    "a refusal once the session is closed is given no token" None
    (Session.refresh_refused session ~refused:"original");
  Alcotest.(check (option string))
    "a refusal of a token already replaced is given no token" None
    (Session.refresh_refused session ~refused:"renewed");
  Alcotest.(check int) "the issuer is asked once" 1 !asked

(* A lifecycle case of either phase: a refusal's states what the refusal
   names and whether it is given a token; a startup's, what is stored. *)
let lifecycle ~stored ~refusal ~gateway ~issuer ~asks ~renewals ~ends
    ~told:reason ~error ~kept:still_kept ~then_ =
  let open Xynolog in
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono = Eio_mock.Clock.Mono.make () in
  let wall = Eio_mock.Clock.make () in
  let clock =
    Clock.make ~monotonic:mono ~wall ~jitter:(Random.State.make [| 1 |])
    |> fun clock -> Clock.with_jitter clock (fun () -> 0.)
  in
  let known model body = Result.get_ok (Models.decode model body) in
  let endpoint =
    known Models.kb_endpoint
      {|{"kind":"http","host":"localhost","port":4010,"protocol":"http"}|}
  in
  let description =
    known Models.kb_description {|{"name":"KB","domain":"kb.example"}|}
  in
  let storage_data = Hashtbl.create 4 in
  let storage = Table_storage.make storage_data in
  let browser =
    Registry.new_xynolog_browser
      {
        storage;
        clock;
        transport_timing = Xynolog.Client_timing.transport_defaults;
        http = (fun _ -> Alcotest.fail "the issuer was asked");
        sw;
        fresh_id = (fun () -> "kb");
        factory = (fun _ -> assert false);
      }
  in
  let original =
    match (stored : C.stored) with
    | Expired -> token {|{"iat":-100,"exp":-1}|}
    | Unexpired | C.None -> "original"
  in
  let kept = Registry.kept_in storage "kb" in
  let credential : Records.Stored_session.t =
    {
      access = Records.Access_token.Access_token original;
      refresh = "refresh";
      client_id = "browser";
      token_endpoint = "https://issuer.example/token";
      revocation_endpoint = None;
      person_key = None;
    }
  in
  let registered =
    Result.get_ok
      (Registry.record_sign_in browser
         {
           endpoint;
           description;
           session = credential;
           kb_id = None;
           expected_did = None;
           expected_name = None;
         })
  in
  let absent =
    match (stored : C.stored) with
    | C.None -> true
    | Expired | Unexpired -> false
  in
  if absent then kept.forget ~holding:original;
  let asked = ref 0
  and renewed = ref 0
  and started = ref (Option.is_none refusal) in
  (* The answer a script gives its [count]th ask; its last, once it runs out. *)
  let scripted answers count =
    let answer = List.nth answers (min !count (List.length answers - 1)) in
    incr count;
    answer
  in
  let issuer _ =
    match (scripted issuer renewed : C.issuer_item) with
    | Renews -> (200, {|{"access_token":"renewed","refresh_token":"rotated"}|})
    | Refuses -> (400, {|{"error":"invalid_grant"}|})
    | Unreachable -> (503, {|{}|})
  in
  let started_on = if absent then None else Some original in
  let handed = ref [] in
  let credentials =
    Session.start ~timing:Xynolog.Client_timing.transport_defaults
      ~keep_on_unavailable:true
      ~on_rejected:(fun token -> kept.forget ~holding:token)
      ~sw ~clock
      ~initial_token:
        (Option.map
           (fun ({ access = Records.Access_token.Access_token access; _ } :
                  Records.Stored_session.t) -> access)
           (kept.held ()))
      ~renew:(fun ~holding ->
        handed := holding :: !handed;
        Registry.renew_kept kept ~clock
          ~timing:Xynolog.Client_timing.transport_defaults ~http:issuer ~holding)
      ()
  in
  let call ~sw:_ ~meth:_ ~path ~query:_ ~headers:_ ~body:_ =
    match path with
    | "/bus/subscribe" -> Fiber.await_cancel ()
    | "/api/users/me" ->
        let status, body =
          match
            (if !started then scripted gateway asked else Accepts
              : C.gateway_item)
          with
          | Accepts ->
              ( 200,
                {|{"did":"did:web:kb.example:users:alice","email":null,"name":"Alice","image":null,"domain":"kb.example"}|}
              )
          | Refuses -> (401, "{}")
          | Unreachable -> (503, "{}")
        in
        (status, [], Eio.Flow.string_source body)
    | _ -> assert false
  in
  let client =
    Client.connect ~client_timing:Xynolog.Client_timing.client_defaults
      ~transport_timing:Xynolog.Client_timing.transport_defaults ~sw ~clock
      ~session:credentials ~client_id:"test"
      ~key:(fun () -> "test")
      ~gateway:Unread_gateway.address ~call
      ~global:Bus_registry.bridged_channels ~on_event:ignore ()
  in
  let module S = State_units.Session in
  let told = ref None in
  let session =
    let kb = Xynolog.Records.Knowledge_base.of_model registered.kb in
    S.make ~id:"kb"
      ~kb:
        {
          Xynolog.Records.Kb_target.id = kb.id;
          label = kb.label;
          endpoint = kb.endpoint;
        } client ~on_auth_failed:(fun reason ->
        told := Some (Enums.Session_end_reason.to_string reason))
  in
  let reported = ref None in
  let _release =
    S.errors session
      ~on_value:(fun said ->
        reported :=
          Some
            (match said with
            | Client.Own { code; _ } -> Error_codes.Session.code code
            | Client.Transport_failure { code; _ } ->
                Error_codes.Transport.code code))
      ~on_close:ignore
  in
  S.ready session;
  Option.iter
    (fun ((refused : C.refused), given) ->
      started := true;
      let refused =
        match refused with Held -> original | Replaced -> "previous"
      in
      Alcotest.(check bool)
        "given" given
        (Option.is_some (S.refresh session ~refused ())))
    refusal;
  let ended () =
    match
      (State_value.get (S.token session), State_value.get (S.user session))
    with
    | None, None -> "signed-out"
    | Some _, Some _ -> "signed-in"
    | Some _, None -> "unconfirmed"
    | None, Some _ -> "user without token"
  in
  let check_checkpoint (asks, renewals, ends') =
    List.iter
      (Alcotest.(check (option string))
         "each renewal is handed the token it renews" started_on)
      (List.rev !handed);
    Alcotest.(check int) "gateway asks" asks !asked;
    Alcotest.(check int) "issuer renewals" renewals !renewed;
    Alcotest.(check string) "ends" (C.ends_value ends') (ended ())
  in
  check_checkpoint (asks, renewals, ends);
  Alcotest.(check bool) "kept" still_kept (Option.is_some (kept.held ()));
  Alcotest.(check (option string))
    "told"
    (Option.map C.session_end_reason_value reason)
    !told;
  Alcotest.(check (option string)) "error" error !reported;
  (match then_ with
  | None -> ()
  | Some expected ->
      settle ();
      Eio_mock.Clock.Mono.set_time mono
        (Option.get
           (Mtime.add_span (Clock.monotonic_now clock) Mtime.Span.(6000 * ms)));
      settle ();
      check_checkpoint expected);
  S.dispose session;
  Client.close client;
  Client.await_closed client

let lifecycle_case why run = Alcotest.test_case why `Quick run

(* A session's ask of who its token is is a read: one that got no answer, its
   connection closed before any response came, is sent once more, after
   requestRetryPauseMs, and no more; an answer, a 503 among them, is not sent
   again. An agent's naming request is sent once
   (specs/src/session/cases.json, startup; contract/TRANSPORT-CONTRACT.md §
   Failures). [asks] counts the requests the gateway is sent. *)
let who_am_i_sent_once_more () =
  let open Xynolog in
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono = Eio_mock.Clock.Mono.make () in
  let clock =
    Clock.make ~monotonic:mono ~wall:(Eio_mock.Clock.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let timing = Client_timing.transport_defaults in
  let session =
    Session.start ~timing ~sw ~clock ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let named =
    {|{"did":"did:web:kb.example:users:alice","email":null,"name":"Alice","image":null,"domain":"kb.example"}|}
  in
  let asked ~ask answers =
    let asks = ref 0 in
    let http =
      Http_wire.make ~timing ~clock ~session
        ~key:(fun () -> "key")
        ~on_error:ignore ~gateway:Unread_gateway.address
        ~call:(fun ~sw:_ ~meth ~path ~query:_ ~headers:_ ~body:_ ->
          Alcotest.(check (pair string string))
            "who the token is" ("GET", "/api/users/me") (meth, path);
          let answer = List.nth answers (min !asks (List.length answers - 1)) in
          incr asks;
          match answer with
          | `Closed -> raise End_of_file
          | `Status 200 -> (200, [], Eio.Flow.string_source named)
          | `Status status -> (status, [], Eio.Flow.string_source "{}"))
        ()
    in
    let started = Clock.monotonic_now clock in
    let answer = Fiber.fork_promise ~sw (fun () -> ask http "token") in
    settle ();
    Eio_mock.Clock.Mono.set_time mono
      (Option.get
         (Mtime.add_span started
            Mtime.Span.(Client_timing.request_retry_pause_ms * ms)));
    settle ();
    let code =
      match Promise.await_exn answer with
      | Ok _ -> "answered"
      | Error (failure : Http_wire.failure) ->
          Error_codes.Transport.code failure.code
    in
    (code, !asks)
  in
  let session_asks = asked ~ask:Http_wire.check_user in
  Alcotest.(check (pair string int))
    "an ask whose connection closed is sent once more, and answered"
    ("answered", 2)
    (session_asks [ `Closed; `Status 200 ]);
  Alcotest.(check (pair string int))
    "an ask unanswered twice is sent no more" ("unavailable", 2)
    (session_asks [ `Closed ]);
  Alcotest.(check (pair string int))
    "a 503 is an answer, and is not sent again" ("unavailable", 1)
    (session_asks [ `Status 503 ]);
  Alcotest.(check (pair string int))
    "an agent's naming request is sent once" ("unavailable", 1)
    (asked ~ask:Http_wire.check_user_once [ `Closed; `Status 200 ]);
  Session.close session

let startup =
  List.map
    (fun (row : C.startup_item) ->
      lifecycle_case row.why (fun () ->
          lifecycle ~stored:row.stored ~refusal:None ~gateway:row.gateway
            ~issuer:row.issuer ~asks:row.asks ~renewals:row.renewals
            ~ends:row.ends ~told:row.told ~error:row.error ~kept:row.kept
            ~then_:
              (Option.map
                 (fun ({ asks; renewals; ends } : C.then_) ->
                   (asks, renewals, ends))
                 row.then_)))
    session_cases.startup

let refusal =
  List.map
    (fun (row : C.refusal_item) ->
      lifecycle_case row.why (fun () ->
          lifecycle ~stored:Unexpired
            ~refusal:(Some (row.refused, row.given))
            ~gateway:row.gateway ~issuer:row.issuer ~asks:row.asks
            ~renewals:row.renewals ~ends:row.ends ~told:row.told
            ~error:row.error ~kept:row.kept
            ~then_:
              (Option.map
                 (fun ({ asks; renewals; ends } : C.item_then) ->
                   (asks, renewals, ends))
                 row.then_)))
    session_cases.refusal

let () =
  Alcotest.run "session renewal"
    [
      ("startup", startup);
      ("refusal", refusal);
      ( "session",
        [
          Alcotest.test_case "shared expiry and schedule" `Quick table;
          Alcotest.test_case "who the token is is asked once more on no answer"
            `Quick who_am_i_sent_once_more;
          Alcotest.test_case "proactive and reactive share renewal" `Quick
            proactive;
          Alcotest.test_case
            "the backoff after an unanswered renewal is handed the token it \
             renews"
            `Quick backoff;
          Alcotest.test_case
            "a wait that runs out after a refusal's renewal renews nothing"
            `Quick replaced_before_due;
          Alcotest.test_case
            "a backoff that runs out after a refusal's renewal renews nothing"
            `Quick replaced_before_backoff;
          Alcotest.test_case
            "a renewal that comes back once the session is closed gives the \
             refusal no token and ends nothing"
            `Quick closed_before_answer_taken;
          Alcotest.test_case
            "a kept sign-in's renewal under way at close runs to its end and \
             keeps the refresh token it brings"
            `Quick kept_renewal_runs_to_its_end;
        ] );
    ]
