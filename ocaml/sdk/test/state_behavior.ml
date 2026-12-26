open Eio.Std
open Xynolog
module U = State_units
module V = State_value
module B = Bus_registry
module J = Yojson.Safe.Util

let field = J.member
let string key row = J.to_string (field key row)
let text value = `String value
let option read = function `Null -> None | value -> Some (read value)
let nullable write = function None -> `Null | Some value -> write value

let id value =
  Result.get_ok (Identifiers.Annotation_id.of_string (J.to_string value))

let annotation value =
  nullable (fun id -> text (Identifiers.Annotation_id.to_string id)) value

let json = Yojson.Safe.to_string
let raw value = Yojson.Safe.from_string (Yojson.Raw.to_string value)
let assoc fields = `Assoc fields

(* An object's members in order of their names. *)
let rec normalize = function
  | `Assoc fields ->
      assoc
        (List.sort compare (List.map (fun (k, v) -> (k, normalize v)) fields))
  | `List values -> `List (List.map normalize values)
  | value -> value

let check expected actual =
  Alcotest.(check string)
    "state behavior"
    (json (normalize expected))
    (json (normalize actual))

(* An error a state holds, told from an object so that [matches] knows it. *)
let error code message =
  assoc
    [
      ( "$error",
        assoc
          (("code", text code)
          :: Option.to_list
               (Option.map (fun message -> ("message", text message)) message))
      );
    ]

let delegation_failure (failure : Delegation.failure) =
  error (Error_codes.Delegation_failure_code.code failure.code) failure.message

let request_failure (failure : Request_failure.t) =
  error
    (Error_codes.Request_failure_code.code failure.code)
    (Some failure.message)

(* Whether [actual] is what a case states: exactly, but where $has asks only
   for some members, and of an error, wherever it is, only what is stated. *)
let rec matches expected actual =
  let holds fields (name, value) =
    Option.fold ~none:false ~some:(matches value) (List.assoc_opt name fields)
  in
  match (expected, actual) with
  | `Assoc stated, `Assoc [ ("$error", `Assoc fields) ]
  | `Assoc [ ("$has", `Assoc stated) ], `Assoc fields ->
      List.for_all (holds fields) stated
  | `Assoc stated, `Assoc fields ->
      List.length stated = List.length fields
      && List.for_all (holds fields) stated
  | `List a, `List b ->
      List.length a = List.length b && List.for_all2 matches a b
  | _ -> expected = actual

let rec substitute fixture = function
  | `Assoc [ ("$fixture", `String name) ] ->
      substitute fixture (field name fixture)
  | `Assoc fields ->
      assoc
        (List.map (fun (key, value) -> (key, substitute fixture value)) fields)
  | `List values -> `List (List.map (substitute fixture) values)
  | value -> value

module Units = Xynolog.Protocol_data.Client_state_units

let client_state_units =
  Xynolog.Protocol_data.client_state_units Protocol_root.root

module Timing = Xynolog.Protocol_data.Client_timing

let client_timing = Xynolog.Protocol_data.client_timing Protocol_root.root

(* A timing of client/timing.json that is a duration, in milliseconds. *)
let duration name =
  match
    (List.find
       (fun (entry : Timing.timing_item) -> entry.name = name)
       client_timing.timing)
      .value
  with
  | Integer milliseconds -> milliseconds
  | Object _ -> failwith (name ^ " is no duration")

(* A time a case passes: milliseconds, or a timing scaled and extended. *)
let elapsed : Units.pass -> int = function
  | Integer milliseconds -> milliseconds
  | Object { timing; times; plus_ms } ->
      int_of_float
        ((float (duration timing) *. Option.value times ~default:1.)
        +. float (Option.value plus_ms ~default:0))

(* A time an invocation's arguments pass, which the model leaves as JSON. *)
let elapsed_json = function
  | `Int milliseconds -> milliseconds
  | value ->
      int_of_float
        (float (duration (string "timing" value))
         *. Option.value (J.to_number_option (field "times" value)) ~default:1.
        +. Option.value (J.to_number_option (field "plusMs" value)) ~default:0.
        )

let mock_clock () =
  let mono = Eio_mock.Clock.Mono.make () in
  ( mono,
    Clock.make ~monotonic:mono ~wall:(Eio_mock.Clock.make ())
      ~jitter:(Random.State.make [| 1 |]) )

let settle () =
  for _ = 1 to 40 do
    Fiber.yield ()
  done

let pass (mono, clock) milliseconds =
  settle ();
  Eio_mock.Clock.Mono.set_time mono
    (Option.get
       (Mtime.add_span
          (Clock.monotonic_now clock)
          Mtime.Span.(milliseconds * ms)));
  settle ()

(* A stream that drops is asked for again at once, so that its opening again
   takes none of the time a test passes. *)
let transport_timing =
  { Client_timing.transport_defaults with Client_timing.reconnect_ms = 0 }

(* Public units driven by the shared client/state-units.json cases. *)
let run_case ~fixture (row : Units.cases_item) =
  let sub = substitute fixture in
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let ((_, clock) as time) = mock_clock () in
  let listen = Option.value row.listen ~default:[] in
  let heard = ref [] in
  let on_event = function
    | Ok (Wire_stream.Frame { route; payload = Ok payload; _ })
      when List.mem route.channel listen ->
        heard :=
          ( route.channel,
            route.correlation_id,
            Yojson.Safe.from_string (B.encode payload) )
          :: !heard
    | _ -> ()
  in
  (* The stream's body, or, between streams, the next one's. *)
  let bus = ref (Served_body.create ()) in
  let reopen () =
    let dropped = !bus in
    bus := Served_body.create ();
    Served_body.finish dropped;
    settle ()
  in
  let sent = ref [] in
  let send_frame ?correlation_id channel payload =
    let fields =
      [ ("channel", text channel); ("payload", payload) ]
      @ Option.to_list
          (Option.map (fun id -> ("correlationId", text id)) correlation_id)
    in
    Eio.Stream.add !bus
      ("event: bus-event\ndata: " ^ json (assoc fields) ^ "\n\n")
  in
  let transport = row.transport in
  let replies = Hashtbl.create 4 in
  List.iter
    (fun (name, values) -> Hashtbl.replace replies name (List.map sub values))
    (Option.value transport.replies ~default:[]);
  let automatic request =
    let name = string "channel" request in
    let explicit =
      match Hashtbl.find_opt replies name with
      | Some (response :: rest) ->
          Hashtbl.replace replies name rest;
          Some response
      | _ -> None
    in
    let response =
      match (explicit, transport.answers, name) with
      | Some response, _, _ -> Some response
      | None, Jobs, "job:create" -> Some (assoc [ ("jobId", text "job-1") ])
      | None, Jobs, "job:status-requested" ->
          Some
            (assoc
               [
                 ("status", text "running");
                 ( "metadata",
                   assoc
                     [
                       ("id", text "job-1");
                       ("type", text row.unit);
                       ("userId", text "did:web:example.org:users:alice");
                       ("created", text "2026-10-01T00:00:00.000Z");
                       ("revision", `Int 2);
                       ("retryCount", `Int 0);
                       ("maxRetries", `Int 1);
                     ] );
                 ("params", assoc [ ("resourceId", text "res-1") ]);
                 ("startedAt", text "2026-10-01T00:00:01.000Z");
                 ("progress", assoc []);
               ])
      | _ -> None
    in
    let operation =
      List.find_opt
        (fun (B.Operation operation) -> B.name (B.request operation) = name)
        B.operations
    in
    match (operation, response) with
    | Some (B.Operation operation), Some response -> (
        let correlation_id = string "correlationId" request in
        let reply = B.name (B.result operation) in
        let deliver () =
          send_frame ~correlation_id reply (assoc [ ("response", response) ])
        in
        match transport.delay_ms with
        | Some delay ->
            let deadline =
              Option.get
                (Mtime.add_span
                   (Clock.monotonic_now clock)
                   Mtime.Span.(delay * ms))
            in
            Fiber.fork_daemon ~sw (fun () ->
                Clock.sleep_until clock deadline;
                deliver ();
                `Stop_daemon)
        | None -> deliver ())
    | Some (B.Operation operation), None
      when transport.answers = Refuses
           || (name = "mark:create-request" && transport.answers = Jobs) ->
        send_frame
          ~correlation_id:(string "correlationId" request)
          (B.name (B.failure operation))
          (assoc [ ("message", text "refused") ])
    | _ -> ()
  in
  let call ~sw:_ ~meth:_ ~path ~query:_ ~headers:_ ~body =
    match path with
    | "/bus/subscribe" -> (200, [], Served_body.source !bus)
    | "/bus/emit" ->
        let request = Yojson.Safe.from_string (Served_body.text body) in
        sent := !sent @ [ request ];
        automatic request;
        (202, [], Eio.Flow.string_source "{}")
    | _ -> failwith "unexpected HTTP request in state unit case"
  in
  let on_channel name =
    List.filter (fun row -> string "channel" row = name) !sent
  in
  let correlation channel nth =
    string "correlationId" (List.nth (on_channel channel) nth)
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "state-token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let serial = ref 0 in
  let client =
    Client.connect ~client_timing:Client_timing.client_defaults
      ~transport_timing ~sw ~clock ~session ~client_id:"state-test"
      ~key:(fun () ->
        incr serial;
        "state-" ^ string_of_int !serial)
      ~gateway:Unread_gateway.address ~call
      ~global:Bus_registry.bridged_channels ~on_event ()
  in
  let local ?correlation_id channel payload =
    let (B.Channel channel) =
      List.find (fun (B.Channel value) -> B.name value = channel) B.channels
    in
    Client.publish client ?correlation_id channel
      (Result.get_ok (B.decode channel (json payload)))
  in
  let searched = ref [] and answers = ref [] in
  let lookup query receive =
    let active = ref true in
    searched := !searched @ [ query ];
    answers := !answers @ [ (fun value -> if !active then receive value) ];
    fun () -> active := false
  in
  let ended = Hashtbl.create 8 in
  let watch unit_name name state encode =
    let _release =
      V.observe state ~on_value:ignore ~on_close:(fun () ->
          Hashtbl.replace ended (unit_name, name) ())
    in
    (name, fun () -> encode (V.get state))
  in
  let make unit_name (made : Units.made_value) =
    let watch name state encode = watch unit_name name state encode in
    let resource =
      Option.map
        (fun id -> Result.get_ok (Identifiers.Resource_id.of_string id))
        made.resource_id
    in
    let resource_id () = Option.get resource in
    match row.unit with
    | "mark" ->
        let module M = U.Mark in
        let unit = M.make client ~resource:(resource_id ()) in
        let invoke name args =
          match name with
          | "cancelPending" -> M.cancel_pending unit
          | "dismissProgress" -> M.dismiss_progress unit
          | "requestDelegate" ->
              M.request_delegate unit
                (Result.get_ok
                   (Models.decode Models.mark_job_params
                      (json (field "params" args))))
          | _ -> assert false
        in
        ( (fun () -> M.dispose unit),
          invoke,
          [
            watch "pendingAnnotation"
              (M.pending_annotation unit)
              (nullable (fun (pending : Records.Pending_annotation.t) ->
                   let json value =
                     Yojson.Safe.from_string (Models.encode value)
                   in
                   assoc
                     [
                       ("selector", json pending.selector);
                       ( "motivation",
                         `String (Enums.Motivation.to_string pending.motivation)
                       );
                     ]));
            watch "delegatingMotivation"
              (M.delegating_motivation unit)
              (nullable text);
            watch "progressMotivation"
              (M.progress_motivation unit)
              (nullable text);
            watch "progress" (M.progress unit)
              (nullable (fun progress ->
                   raw (Records.Job_progress.to_json progress)));
            watch "failure" (M.failure unit) (nullable delegation_failure);
            watch "jobId" (M.job_id unit) (nullable text);
          ] )
    | "yield" ->
        let module Y = U.Yield in
        let unit = Y.make client ~locale:(Option.get made.locale) in
        let invoke name args =
          match name with
          | "dismissProgress" -> Y.dismiss_progress unit
          | "generate" ->
              Y.generate unit
                ?stall_ms:(option elapsed_json (field "stallDeadlineMs" args))
                (Result.get_ok
                   (Models.decode Models.generation_job_params
                      (json (field "params" args))))
          | _ -> assert false
        in
        ( (fun () -> Y.dispose unit),
          invoke,
          [
            watch "isGenerating" (Y.is_generating unit) (fun value ->
                `Bool value);
            watch "progress" (Y.progress unit)
              (nullable (fun progress ->
                   raw (Records.Job_progress.to_json progress)));
            watch "outcome" (Y.outcome unit)
              (nullable (fun done_ ->
                   raw (Records.Yield_job_done.to_json done_)));
            watch "failure" (Y.failure unit) (nullable delegation_failure);
            watch "jobId" (Y.job_id unit) (nullable text);
          ] )
    | "jobs" ->
        let unit = U.Jobs.make client ?resource () in
        ( (fun () -> U.Jobs.dispose unit),
          (fun _ _ -> assert false),
          [
            watch "state" (U.Jobs.state unit)
              (fun (state : Records.Jobs_state.t) ->
                assoc
                  ([
                     ( "jobs",
                       `List
                         (List.map
                            (fun job -> raw (Models.json job))
                            state.jobs) );
                     ("isListed", `Bool state.is_listed);
                   ]
                  @ Option.to_list
                      (Option.map
                         (fun failure -> ("failure", request_failure failure))
                         state.failure)));
          ] )
    | "match" ->
        let unit = U.Match.make client in
        ((fun () -> U.Match.dispose unit), (fun _ _ -> assert false), [])
    | "gather" ->
        let module G = U.Gather in
        let resource name value =
          Result.get_ok (Identifiers.Resource_id.of_string (string name value))
        in
        let unit = G.make client ~resource:(resource_id ()) in
        let invoke name args =
          match name with
          | "gatherAnnotation" ->
              let options =
                option
                  (fun stated ->
                    Records.Gather_annotation_options.of_model
                      (Result.get_ok
                         (Models.decode Models.gather_annotation_options
                            (json stated))))
                  (field "options" args)
              in
              G.gather_annotation unit
                ?context_window:
                  (Option.bind options (fun stated ->
                       stated.Records.Gather_annotation_options.context_window))
                ?include_source_context:
                  (Option.bind options (fun stated ->
                       stated
                         .Records.Gather_annotation_options
                          .include_source_context))
                ?include_target_context:
                  (Option.bind options (fun stated ->
                       stated
                         .Records.Gather_annotation_options
                          .include_target_context))
                (id (field "annotationId" args))
          | "gatherResource" ->
              G.gather_resource unit (resource "resourceId" args)
          | _ -> assert false
        in
        let context context = raw (Records.Gathered_context.to_json context)
        and bool value = `Bool value in
        ( (fun () -> G.dispose unit),
          invoke,
          [
            watch "context" (G.context unit) (nullable context);
            watch "loading" (G.loading unit) bool;
            watch "error" (G.error unit) (nullable request_failure);
            watch "annotationId" (G.annotation_id unit) annotation;
            watch "resourceContext" (G.resource_context unit) (nullable context);
            watch "resourceLoading" (G.resource_loading unit) bool;
            watch "resourceError" (G.resource_error unit)
              (nullable request_failure);
          ] )
    | "hoverDwell" ->
        let unit =
          U.Hover_dwell.make
            ~delay_ms:(elapsed (Option.get made.delay_ms))
            client
        in
        ( (fun () -> U.Hover_dwell.dispose unit),
          (fun name args ->
            match name with
            | "enter" ->
                U.Hover_dwell.enter unit (id (field "annotationId" args))
            | "leave" -> U.Hover_dwell.leave unit
            | _ -> assert false),
          [] )
    | "beckon" ->
        let unit = U.Beckon.make client ~resource:(resource_id ()) in
        ( (fun () -> U.Beckon.dispose unit),
          (fun name args ->
            assert (name = "focus");
            U.Beckon.focus unit (id (field "annotationId" args))),
          [
            watch "hoveredAnnotationId"
              (U.Beckon.hovered_annotation_id unit)
              annotation;
          ] )
    | "search" ->
        let unit =
          U.Search.make ?debounce_ms:made.debounce_ms
            ?initial_query:made.initial_query ~sw ~clock ~search:lookup ()
        in
        ( (fun () -> U.Search.dispose unit),
          (fun name args ->
            assert (name = "setQuery");
            U.Search.set_query unit (string "value" args)),
          [
            watch "query" (U.Search.query unit) text;
            watch "state" (U.Search.state unit) (fun state ->
                assoc
                  [
                    ("results", `List state.Records.Search_state.results);
                    ("isSearching", `Bool state.is_searching);
                  ]);
          ] )
    | "sessionSignals" ->
        let module N = U.Session_signals in
        let unit = N.make () in
        ( (fun () -> N.dispose unit),
          (fun name args ->
            match name with
            | "notifySessionEnded" ->
                N.notify_session_ended unit
                  ~reason:
                    (Option.get
                       (Enums.Session_end_reason.of_string
                          (string "reason" args)))
            | "notifyPermissionDenied" ->
                N.notify_permission_denied unit
                  ~detail:(option J.to_string (field "detail" args))
            | "notifyKbIdentityConflict" ->
                let row = field "conflict" args in
                N.notify_kb_identity_conflict unit
                  (Result.get_ok (Records.Kb_identity_conflict.of_json row))
            | "acknowledgeSessionEnded" -> N.acknowledge_session_ended unit
            | "acknowledgePermissionDenied" ->
                N.acknowledge_permission_denied unit
            | "acknowledgeKbIdentityConflict" ->
                N.acknowledge_kb_identity_conflict unit
            | _ -> assert false),
          [
            watch "sessionEnded" (N.session_ended unit)
              (nullable (fun (value : Records.Session_ended.t) ->
                   assoc
                     [
                       ( "reason",
                         text (Enums.Session_end_reason.to_string value.reason)
                       );
                     ]));
            watch "permissionDenied" (N.permission_denied unit)
              (nullable (fun (value : Records.Permission_denied.t) ->
                   assoc [ ("detail", nullable text value.detail) ]));
            watch "kbIdentityConflict"
              (N.kb_identity_conflict unit)
              (nullable (fun (value : Records.Kb_identity_conflict.t) ->
                   assoc
                     [
                       ( "expectedDid",
                         text (Identifiers.Kb_did.to_string value.expected_did)
                       );
                       ( "observedDid",
                         text (Identifiers.Kb_did.to_string value.observed_did)
                       );
                     ]));
          ] )
    | _ -> assert false
  in
  let units = List.map (fun (name, made) -> (name, make name made)) row.made in
  List.iter
    (fun (step : Units.steps_item) ->
      match step with
      | String -> settle ()
      | Invoke { invoke; of_; args } ->
          let _, run, _ = List.assoc of_ units in
          run invoke
            (`Assoc (List.map (fun (name, value) -> (name, sub value)) args))
      | Dispose { dispose } ->
          let dispose, _, _ = List.assoc dispose units in
          dispose ()
      | Pass { pass = milliseconds } -> pass time (elapsed milliseconds)
      | Reopen _ -> reopen ()
      | Say { say; payload; _ } when String.starts_with ~prefix:"job:" say ->
          send_frame say (sub payload)
      | Say { say; correlation_id; payload } ->
          local ?correlation_id say (sub payload)
      | Deliver { deliver; payload; _ } ->
          settle ();
          send_frame deliver (sub payload);
          settle ()
      | Nothing_sent _ ->
          settle ();
          check (`List []) (`List !sent)
      | Sent_count { sent = channel; count } ->
          settle ();
          Alcotest.(check int)
            "sent count" count
            (List.length (on_channel channel))
      | Sent_payloads { sent = channel; payloads } ->
          settle ();
          let expected = `List (List.map sub payloads) in
          let actual =
            `List (List.map (field "payload") (on_channel channel))
          in
          if not (matches expected actual) then check expected actual
      | Answer { answer; nth; reply; payload } ->
          settle ();
          send_frame ~correlation_id:(correlation answer nth) reply
            (sub payload);
          settle ()
      | Expect { expect } ->
          List.iter
            (fun (unit_name, expected) ->
              let _, _, values = List.assoc unit_name units in
              List.iter
                (fun (name, value) ->
                  let value = sub value
                  and actual = (List.assoc name values) () in
                  if not (matches value actual) then check value actual)
                expected)
            expect
      | Heard { heard = expected } ->
          settle ();
          let actual = List.rev !heard in
          Alcotest.(check int)
            "heard" (List.length expected) (List.length actual);
          List.iter2
            (fun (expected : Units.heard_item)
                 (channel, correlation_id, payload) ->
              Alcotest.(check string) "heard channel" expected.channel channel;
              Alcotest.(check (option string))
                "heard correlation"
                (Option.map
                   (fun (id : Units.correlation_id) ->
                     match id with
                     | String id -> id
                     | Object { sent; nth } -> correlation sent nth)
                   expected.correlation_id)
                correlation_id;
              let expected = sub expected.payload in
              if not (matches expected payload) then check expected payload)
            expected actual;
          heard := []
      | Searched { searched = expected } ->
          settle ();
          Alcotest.(check (list string)) "searched" expected !searched
      | Answer_search { answer_search; results } ->
          (List.nth !answers answer_search) (Option.map (List.map text) results);
          settle ()
      | Ended { ended = expected } ->
          List.iter
            (fun (unit_name, names) ->
              List.iter
                (fun name -> assert (Hashtbl.mem ended (unit_name, name)))
                names)
            expected
      | Bus_destroyed { bus_destroyed } ->
          assert (
            Subscription.state (Client.subscription client)
            = Xynolog.Enums.Connection_state.Closed = bus_destroyed))
    row.steps;
  List.iter (fun (_, (dispose, _, _)) -> dispose ()) units;
  Client.close client;
  Session.close session

let no_jobs =
  ( "job:list-result",
    assoc
      [
        ( "response",
          assoc [ ("jobs", `List []); ("total", `Int 0); ("limit", `Int 200) ]
        );
      ] )

(* A failure that may pass: the follow rule asks again after it. *)
let nobody_there =
  ( "job:list-failed",
    assoc
      [ ("code", text "peer-unavailable"); ("message", text "nobody is there") ]
  )

(* A client whose requests [answer] answers, as a test drives it. *)
type gateway = {
  client : Client.t;
  time : Eio_mock.Clock.Mono.t * Clock.t;
  transport : Testing.transport;
  answer : (string * Yojson.Safe.t) option ref;
}

let with_gateway ?(client_timing = Client_timing.client_defaults)
    ?(transport_timing = transport_timing) ?(on_subscribe = ignore) answer test
    =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let ((_, clock) as time) = mock_clock () in
  let answer = ref answer in
  let transport =
    Testing.transport ~sw ~clock ~schedule:[] ~respond:(fun ~channel:_ _ ->
        !answer)
  in
  let call ~sw ~meth ~path ~query ~headers ~body =
    if path = "/bus/subscribe" then on_subscribe ();
    Testing.call transport ~sw ~meth ~path ~query ~headers ~body
  in
  let session =
    Session.start ~timing:transport_timing ~sw ~clock
      ~initial_token:(Some "jobs-token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let serial = ref 0 in
  let client =
    Client.connect ~client_timing ~transport_timing ~sw ~clock ~session
      ~client_id:"jobs-test"
      ~key:(fun () ->
        incr serial;
        "jobs-" ^ string_of_int !serial)
      ~gateway:Unread_gateway.address ~call
      ~global:Bus_registry.bridged_channels ~on_event:ignore ()
  in
  settle ();
  test { client; time; transport; answer };
  Client.close client;
  Session.close session

let sent_on channel gateway =
  List.filter
    (fun (sent : Testing.request_log_entry) -> sent.channel = channel)
    (Testing.request_log gateway.transport)

let check_sent channel gateway reason expected =
  settle ();
  Alcotest.(check int) reason expected (List.length (sent_on channel gateway))

let check_listings = check_sent "job:list-requested"

let check_state unit reason expected =
  let state = V.get (U.Jobs.state unit) in
  Alcotest.(check (triple int bool (option string)))
    reason expected
    ( List.length state.jobs,
      state.is_listed,
      Option.map
        (fun (failure : Request_failure.t) -> failure.message)
        state.failure )

let made_while_down () =
  let transport_timing = Client_timing.transport_defaults in
  with_gateway ~transport_timing (Some no_jobs) (fun gateway ->
      Testing.disconnect gateway.transport;
      settle ();
      let unit = U.Jobs.make gateway.client () in
      check_listings gateway "nothing is asked while the stream is down" 0;
      check_state unit "nothing is known" (0, false, None);
      pass gateway.time transport_timing.reconnect_ms;
      check_listings gateway "it lists once the stream opens" 1;
      check_state unit "the jobs are listed" (0, true, None);
      U.Jobs.dispose unit)

let clients_own_wait () =
  let client_timing =
    { Client_timing.client_defaults with job_ask_again_ms = 17_000 }
  in
  with_gateway ~client_timing (Some nobody_there) (fun gateway ->
      let unit = U.Jobs.make gateway.client () in
      check_listings gateway "it lists as it is made" 1;
      pass gateway.time 16_999;
      check_listings gateway "it waits as long as its client says" 1;
      pass gateway.time 1;
      check_listings gateway "it lists again when the wait is over" 2;
      U.Jobs.dispose unit)

let opening_ends_wait () =
  with_gateway (Some nobody_there) (fun gateway ->
      let unit = U.Jobs.make gateway.client () in
      pass gateway.time 1000;
      check_listings gateway "it waits to list again" 1;
      check_state unit "it says why" (0, false, Some "nobody is there");
      gateway.answer := Some no_jobs;
      Testing.disconnect gateway.transport;
      check_listings gateway "it lists as the stream opens again" 2;
      check_state unit "the failure is over" (0, true, None);
      pass gateway.time 60_000;
      check_listings gateway "the wait that was over lists nothing" 2;
      U.Jobs.dispose unit)

(* Has the client take up a resource's scope, which replaces its stream. *)
let take_scope gateway =
  let _release =
    Subscription.hold_scope
      (Client.subscription gateway.client)
      {
        resource = Result.get_ok (Identifiers.Resource_id.of_string "res-1");
        channels = [ B.Channel B.Channels.mark_added ];
      }
  in
  pass gateway.time Client_timing.reconnect_debounce_ms

(* A stream that drops while its replacement is opening opens again as soon as
   the replacement does, whether at once or some turns later. [test] is given
   what drops it so, and how many turns the drop lasts. *)
let with_drops_soon_over answer test =
  for turns = 0 to 5 do
    let subscribes = ref 0 in
    let replaced, replace = Promise.create () in
    let on_subscribe () =
      incr subscribes;
      if !subscribes = 2 then Promise.await replaced
    in
    with_gateway ~on_subscribe answer (fun gateway ->
        test gateway ~turns ~drop:(fun () ->
            take_scope gateway;
            Alcotest.(check int) "a replacement is opening" 2 !subscribes;
            Testing.disconnect gateway.transport;
            for _ = 1 to turns do
              Fiber.yield ()
            done;
            Promise.resolve replace ()))
  done

let drop_soon_over () =
  with_drops_soon_over (Some no_jobs) (fun gateway ~turns ~drop ->
      let unit = U.Jobs.make gateway.client () in
      check_listings gateway "it lists as it is made" 1;
      drop ();
      check_listings gateway
        (Printf.sprintf "it lists again, the drop over in %d turns" turns)
        2;
      U.Jobs.dispose unit)

(* What every state unit keeps to, held of a unit whose listing is under way:
   a reader is given the state at once and hears its end once, disposing twice
   is disposing once, nothing is said or asked after it, and neither the client
   nor another unit of it ends with the unit. *)
let disposed () =
  with_gateway None (fun gateway ->
      let unit = U.Jobs.make gateway.client ()
      and other = U.Jobs.make gateway.client () in
      let given = ref 0 and ends = ref 0 in
      let read () =
        V.observe (U.Jobs.state unit)
          ~on_value:(fun _ -> incr given)
          ~on_close:(fun () -> incr ends)
      in
      let check_read reason expected =
        Alcotest.(check (pair int int)) reason expected (!given, !ends)
      in
      let _release = read () in
      check_listings gateway "each unit lists" 2;
      check_read "a reader is given the state at once" (1, 0);
      U.Jobs.dispose unit;
      check_read "its reader hears the end" (1, 1);
      U.Jobs.dispose unit;
      let _release = read () in
      check_read "one that comes after it hears only the end" (1, 2);
      Testing.deliver gateway.transport "job:announce"
        (assoc
           [
             ("jobId", text "job-1");
             ( "job",
               assoc
                 [
                   ("status", text "pending");
                   ( "metadata",
                     assoc
                       [
                         ("id", text "job-1");
                         ("type", text "mark");
                         ("userId", text "did:web:example.org:users:alice");
                         ("created", text "2026-10-01T00:00:00.000Z");
                         ("revision", `Int 1);
                         ("retryCount", `Int 0);
                         ("maxRetries", `Int 1);
                       ] );
                   ("params", assoc [ ("resourceId", text "res-1") ]);
                 ] );
           ]);
      settle ();
      check_read "nothing is said after it" (1, 2);
      check_state unit "it holds what it held" (0, false, None);
      check_state other "another unit goes on" (1, false, None);
      Testing.disconnect gateway.transport;
      check_listings gateway "only the other lists again" 3;
      U.Jobs.dispose other)

let created =
  ("job:created", assoc [ ("response", assoc [ ("jobId", text "job-1") ]) ])

(* Has the client ask for a job, and follow it until the function returned is
   called. *)
let follow gateway =
  Client.Mark.delegate gateway.client
    (Result.get_ok (Identifiers.Resource_id.of_string "res-1"))
    (Records.Mark_job_params.of_model
       (Result.get_ok
          (Models.decode Models.mark_job_params
             {|{"motivation":"highlighting"}|})))
    ~on_report:ignore ~on_failure:ignore ~on_close:ignore ()

let check_statuses = check_sent "job:status-requested"

let follower_drop_soon_over () =
  with_drops_soon_over (Some created) (fun gateway ~turns ~drop ->
      let release = follow gateway in
      check_statuses gateway "it asks for nothing as it begins" 0;
      gateway.answer := None;
      drop ();
      check_statuses gateway
        (Printf.sprintf "it asks once, the drop over in %d turns" turns)
        1;
      release ())

(* A stream handed over to another without ever closing has missed nothing. *)
let follower_handed_over () =
  let subscribes = ref 0 in
  let on_subscribe () = incr subscribes in
  with_gateway ~on_subscribe (Some created) (fun gateway ->
      let release = follow gateway in
      take_scope gateway;
      pass gateway.time transport_timing.linger_ms;
      Alcotest.(check int) "its stream was replaced" 2 !subscribes;
      check_statuses gateway "it asks for nothing" 0;
      release ())

(* job:create waits for the stream's first opening, so nothing was said of the
   job before it. *)
let follower_begun_while_down () =
  let transport_timing = Client_timing.transport_defaults in
  with_gateway ~transport_timing (Some created) (fun gateway ->
      Testing.disconnect gateway.transport;
      settle ();
      let release = follow gateway in
      pass gateway.time transport_timing.reconnect_ms;
      check_sent "job:create" gateway "its job is asked for" 1;
      check_statuses gateway "the first opening has it ask for nothing" 0;
      gateway.answer := None;
      Testing.disconnect gateway.transport;
      pass gateway.time transport_timing.reconnect_ms;
      check_statuses gateway "the next has it ask" 1;
      release ())

let follower_dropped_before_id () =
  with_gateway None (fun gateway ->
      let release = follow gateway in
      Testing.disconnect gateway.transport;
      check_statuses gateway "it cannot ask before its job has an id" 0;
      let asked = List.hd (sent_on "job:create" gateway) in
      let channel, payload = created in
      Testing.deliver gateway.transport ?correlation_id:asked.correlation_id
        channel payload;
      check_statuses gateway "it asks once it has" 1;
      release ())

(* A follower let go while its ask is unanswered, or while it waits to ask
   again, asks nothing more and leaves no wait behind. *)
let follower_let_go () =
  let nobody_there =
    ( "job:status-failed",
      assoc
        [
          ("code", text "peer-unavailable"); ("message", text "nobody is there");
        ] )
  in
  List.iter
    (fun answer ->
      with_gateway (Some created) (fun gateway ->
          let release = follow gateway in
          settle ();
          gateway.answer := answer;
          Testing.disconnect gateway.transport;
          check_statuses gateway "it asks as its stream opens again" 1;
          release ();
          settle ();
          Alcotest.check_raises "no wait is left"
            (Invalid_argument "No further events scheduled on mock clock")
            (fun () -> Eio_mock.Clock.Mono.advance (fst gateway.time));
          Testing.disconnect gateway.transport;
          check_statuses gateway "it asks nothing more" 1))
    [ None; Some nobody_there ]

let () =
  let fixture = Units.fixtures_json client_state_units.fixtures in
  Alcotest.run "OCaml state units"
    [
      ( "shared",
        List.map
          (fun (row : Units.cases_item) ->
            Alcotest.test_case row.case `Quick (fun () -> run_case ~fixture row))
          client_state_units.cases );
      ( "jobs",
        [
          Alcotest.test_case "made while the stream is down" `Quick
            made_while_down;
          Alcotest.test_case "the wait is the client's own" `Quick
            clients_own_wait;
          Alcotest.test_case "a stream that opens again ends the wait" `Quick
            opening_ends_wait;
          Alcotest.test_case "a drop that is soon over" `Quick drop_soon_over;
          Alcotest.test_case "disposed" `Quick disposed;
        ] );
      ( "following a job",
        [
          Alcotest.test_case "a drop that is soon over" `Quick
            follower_drop_soon_over;
          Alcotest.test_case "a stream handed over" `Quick follower_handed_over;
          Alcotest.test_case "begun while the stream is down" `Quick
            follower_begun_while_down;
          Alcotest.test_case "a drop before the job has an id" `Quick
            follower_dropped_before_id;
          Alcotest.test_case "let go while it asks" `Quick follower_let_go;
        ] );
    ]
