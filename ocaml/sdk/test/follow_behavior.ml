(* Following a job (protocol/contract/JOBS.md § Following a job), through the
   methods that delegate one: [mark.delegate], [yield.delegate] and
   [yield.delegate_anchored_text]; and what a client asks and says of a job by
   itself, [job.create] to [job.claim]. *)

open Eio.Std
open Xynolog
open Queue_world
module R = Records

let strings = Alcotest.(check (list string))
let string_ = Alcotest.(check string)
let int_ = Alcotest.(check int)

let decoded descriptor of_model value =
  match Models.decode descriptor (Yojson.Safe.to_string value) with
  | Ok model -> of_model model
  | Error _ ->
      Alcotest.failf "%s is no %s"
        (Yojson.Safe.to_string value)
        (Models.name descriptor)

let as_json write value = json (Yojson.Raw.to_string (write value))
let alice = "did:web:kb.example.org:users:alice"

let bob =
  match Identifiers.User_id.of_string "did:web:kb.example.org:users:bob" with
  | Ok bob -> bob
  | Error _ -> failwith "bob is no user"

let resource id =
  match Identifiers.Resource_id.of_string id with
  | Ok id -> id
  | Error _ -> Alcotest.failf "%s is no resource id" id

(* The job [id] of res-1 as the queue has it in the state [of_] at [revision],
   with [more] of its members. *)
let as_queued ?(id = "job-1") ?(more = `Assoc []) of_ revision =
  let begun =
    json
      {|{"attempt":1,"holder":"did:web:kb.example.org:users:bob",
         "startedAt":"2026-10-01T00:00:01.000Z","progress":{}}|}
  and ended = json {|{"completedAt":"2026-10-01T00:00:05.000Z"}|} in
  let stated =
    match of_ with
    | "pending" -> []
    | "running" -> [ begun; json {|{"heardAt":"2026-10-01T00:00:02.000Z"}|} ]
    | "complete" -> [ begun; ended ]
    | "failed" -> [ begun; ended; json {|{"error":"the model refused"}|} ]
    | "cancelled" ->
        [
          ended;
          json
            {|{"cancelRequested":{"by":"did:web:kb.example.org:users:alice",
               "at":"2026-10-01T00:00:04.000Z"}}|};
        ]
    | other -> Alcotest.failf "no job here is %s" other
  in
  List.fold_left
    (fun job more -> with_ more job)
    (`Assoc
       [
         ("status", text of_);
         ( "metadata",
           `Assoc
             [
               ("id", text id);
               ("type", text "mark");
               ("userId", text alice);
               ("created", text "2026-10-01T00:00:00.000Z");
               ("revision", `Int revision);
               ("retryCount", `Int 0);
               ("maxRetries", `Int 1);
             ] );
         ("params", json {|{"resourceId":"res-1","motivation":"highlighting"}|});
       ])
    (stated @ [ more ])

(* A client whose job:create is answered with job-1, and whose
   job:status-requested with each of [statuses]. *)
let following ?client_timing ?accepting ?(statuses = []) check =
  run ~channels:Bus_registry.bridged_channels ?client_timing ?accepting
  @@ fun w ->
  answer w "job:create" [ as_queued "pending" 1 ];
  answer w "job:status-requested" statuses;
  check w

(* What a follower gives, as a test reads it. *)
type follower = {
  release : Delegation.release;
  given : unit -> string list;
      (** Each copy as its state and its revision, and the code it failed with.
      *)
  jobs : unit -> R.Job.t list;
  failure : unit -> Delegation.failure option;
  closes : unit -> int;
}

let followed delegate =
  let given = ref [] and jobs = ref [] in
  let failure = ref None and closes = ref 0 in
  let say said = given := !given @ [ said ] in
  let release =
    delegate
      ~on_report:(fun job ->
        let value = as_json R.Job.to_json job in
        jobs := !jobs @ [ job ];
        say
          (J.to_string (J.member "status" value)
          ^ " "
          ^ Yojson.Safe.to_string
              (J.member "revision" (J.member "metadata" value))))
      ~on_failure:(fun (failed : Delegation.failure) ->
        failure := Some failed;
        say (Error_codes.Delegation_failure_code.code failed.code))
      ~on_close:(fun () -> incr closes)
      ()
  in
  {
    release;
    given = (fun () -> !given);
    jobs = (fun () -> !jobs);
    failure = (fun () -> !failure);
    closes = (fun () -> !closes);
  }

let highlighting : R.Mark_job_params.t =
  HighlightingJobParams
    {
      motivation = Highlighting;
      instructions = None;
      density = None;
      source_language = None;
    }

let mark w =
  followed (Client.Mark.delegate w.client (resource "res-1") highlighting)

(* It has given what is [expected], and is over, once. *)
let ends w follower expected =
  turn w;
  strings "what it gives" expected (follower.given ());
  int_ "it is over, once" 1 (follower.closes ())

let each_change w =
  let follower = mark w in
  turn w;
  let held =
    as_queued "running" 3 ~more:(json {|{"progress":{"percentage":40}}|})
  in
  announce w (as_queued "running" 2);
  announce w held;
  announce w
    (as_queued "complete" 4
       ~more:(json {|{"result":{"found":3},"made":{"annotations":2}}|}));
  (* Once it has ended, nothing more is given. *)
  announce w (as_queued "running" 5);
  ends w follower [ "pending 1"; "running 2"; "running 3"; "complete 4" ];
  string_ "it is given as the queue announced it" (written held)
    (written (as_json R.Job.to_json (List.nth (follower.jobs ()) 2)))

let generation =
  json
    {|{"yields":"resource","title":"A summary","storageUri":"file://a-summary.md",
       "context":{"focus":{"kind":"resource","resource":{
           "@context":"https://schema.org","@id":"res-1","name":"A resource",
           "representations":[{"mediaType":"text/plain","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08","rel":"display"}]}},
         "graph":{"nodes":[],"edges":[]},"metadata":{}}}|}

let a_job_each () =
  run ~channels:Bus_registry.bridged_channels @@ fun w ->
  let linking : R.Mark_job_params.t =
    decoded Models.mark_job_params R.Mark_job_params.of_model
      (json
         {|{"motivation":"linking","entityTypes":["Person"],
            "includeDescriptiveReferences":true}|})
  in
  let follow delegate = ignore (followed delegate) in
  follow (Client.Mark.delegate w.client (resource "res-1") linking);
  follow (Client.Mark.delegate w.client (resource "res-1") linking);
  follow
    (Client.Mark.delegate w.client ~asked_of:bob (resource "res-1") linking);
  follow
    (Client.Yield.delegate_anchored_text w.client ~asked_of:bob
       (resource "res-2")
       { yields = Anchored_text; media_type = Application_pdf; replaces = None });
  follow
    (Client.Yield.delegate w.client
       (decoded Models.generation_job_params R.Generation_job_params.of_model
          generation));
  turn w;
  let created = sent w "job:create" in
  let keys = List.map (fun asked -> written (J.member "key" asked)) created in
  int_ "each names a key of its own" 5
    (List.length (List.sort_uniq compare keys));
  let linking =
    json
      {|{"job":{"jobType":"mark","resourceId":"res-1","params":{
           "motivation":"linking","entityTypes":["Person"],
           "includeDescriptiveReferences":true}}}|}
  and of_bob = json {|{"askedOf":"did:web:kb.example.org:users:bob"}|} in
  strings "each job, and of whom it is asked"
    (List.map written
       [
         linking;
         linking;
         with_ of_bob linking;
         json
           {|{"job":{"jobType":"yield","resourceId":"res-2","params":{
                "yields":"anchored-text","mediaType":"application/pdf"}}}|}
         |> with_ of_bob;
         `Assoc
           [
             ( "job",
               `Assoc [ ("jobType", text "yield"); ("params", generation) ] );
           ];
       ])
    (List.map (fun asked -> written (without [ "key" ] asked)) created)

let announced_early w =
  (* The reply that names the job is a second behind what is said of it. *)
  fate w "job:create" [ Late 1000 ];
  let follower = mark w in
  turn w;
  announce w (as_queued ~id:"job-2" "complete" 9);
  announce w (as_queued "running" 2);
  announce w (as_queued "complete" 3);
  turn w;
  strings "nothing before the reply" [] (follower.given ());
  wait w 1000;
  ends w follower [ "pending 1"; "running 2"; "complete 3" ]

let not_later w =
  let follower = mark w in
  turn w;
  announce w (as_queued "running" 3);
  announce w (as_queued "running" 2);
  announce w (as_queued "cancelled" 3);
  announce w (as_queued ~id:"job-2" "failed" 9);
  announce w (as_queued "complete" 4);
  ends w follower [ "pending 1"; "running 3"; "complete 4" ]

let failed w =
  let follower = mark w in
  turn w;
  announce w
    (as_queued "failed" 3
       ~more:
         (json {|{"error":"the worker gave up","failureClass":"transient"}|}));
  ends w follower [ "pending 1"; "failed 3"; "job.failed" ];
  match follower.failure () with
  | Some
      { message = Some "the worker gave up"; failure_class = Some Transient; _ }
    ->
      ()
  | _ -> Alcotest.fail "it fails with the job's error and its class"

let cancelled w =
  let follower = mark w in
  turn w;
  announce w (as_queued "cancelled" 2);
  ends w follower [ "pending 1"; "cancelled 2"; "job.cancelled" ]

let tried_again w =
  let follower = mark w in
  turn w;
  announce w (as_queued "running" 2);
  announce w
    (as_queued "pending" 3
       ~more:
         (json
            {|{"lastAttempt":{"attempt":1,
                "holder":"did:web:kb.example.org:users:bob",
                "endedAt":"2026-10-01T00:00:20.000Z","error":"busy",
                "failureClass":"transient"}}|}));
  announce w (as_queued "running" 4);
  announce w (as_queued "complete" 5);
  ends w follower
    [ "pending 1"; "running 2"; "pending 3"; "running 4"; "complete 5" ]

(* Whoever has a job may need days for it, and one that waits may wait as long
   for somebody to take it. *)
let as_long_as_it_takes w =
  let follower = mark w in
  let month = 30 * 24 * 3600 * 1000 in
  wait w month;
  announce w (as_queued "running" 2);
  wait w month;
  strings "it asks for nothing" [ "job:create" ] (channels w);
  announce w (as_queued "complete" 3);
  ends w follower [ "pending 1"; "running 2"; "complete 3" ]

let asked w = count w "job:status-requested"

let refused_announcement_asks w =
  (* Each reply takes a second. *)
  fate w "job:create" [ Late 1000 ];
  fate w "job:status-requested" [ Late 1000; Arrives ];
  let follower = mark w in
  turn w;
  refused_announcement w;
  refused_announcement w;
  turn w;
  int_ "it knows of no job to ask of" 0 (asked w);
  wait w 5000;
  int_ "once it does, it asks, once" 1 (asked w);
  refused_announcement w;
  ends w follower [ "pending 1"; "running 2"; "complete 3" ];
  int_ "and at each after that" 2 (asked w)

let no_such_job =
  json {|{"code":"not-found","message":"no such job: its record was deleted"}|}

let asks_again w =
  let follower = mark w in
  turn w;
  refuse w "job:status-requested" [ nobody_connected "job:status-requested" ];
  drop_and_reopen w;
  turn w;
  int_ "it asks as the stream opens again" 1 (asked w);
  wait w (17_000 - 2);
  int_ "it does not ask before the client's wait" 1 (asked w);
  wait w 2;
  int_ "it asks again after it" 2 (asked w);
  ends w follower [ "pending 1"; "complete 3" ]

let ends_with_any_other w =
  let follower = mark w in
  turn w;
  refuse w "job:status-requested" [ no_such_job ];
  drop_and_reopen w;
  turn w;
  ends w follower [ "pending 1"; "bus.not-found" ];
  int_ "it asked once" 1 (asked w);
  int_ "and the job is nobody's to stop" 0 (count w "job:cancel-requested")

let refused_to_make_it w =
  Hashtbl.reset w.answers;
  refuse w "job:create" [ nobody_connected "job:create" ];
  let follower = mark w in
  ends w follower [ "bus.peer-unavailable" ]

let let_go_of w =
  let follower = mark w in
  turn w;
  refuse w "job:status-requested" [ no_such_job ];
  relay w (json {|{"jobId":"job-2"}|});
  turn w;
  int_ "another job's going says nothing of it" 0 (asked w);
  relay w (json {|{"jobId":"job-1"}|});
  turn w;
  ends w follower [ "pending 1"; "bus.not-found" ]

(* What is published while the stream is down never comes. Its first opening
   follows no drop. *)
let over_at_once () =
  List.iter
    (fun accepting ->
      following ~accepting
        ~statuses:[ as_queued "running" 2; as_queued "complete" 3 ]
      @@ fun w ->
      let follower = mark w in
      turn w;
      if not accepting then (
        int_ "nothing is asked before it is open" 0 (count w "job:create");
        reopen w;
        turn w);
      int_ "the job is asked for" 1 (count w "job:create");
      int_ "the first opening asks for nothing" 0 (asked w);
      drop_and_reopen w;
      turn w;
      check_sent w "a drop has its status asked for" "job:status-requested"
        [ json {|{"jobId":"job-1"}|} ];
      drop_and_reopen w;
      turn w;
      ends w follower [ "pending 1"; "running 2"; "complete 3" ])
    [ true; false ]

let released () =
  (* The ask for the job's status is unanswered, or it was refused for now and
     the follower waits to ask again. *)
  List.iter
    (fun fated ->
      following @@ fun w ->
      let follower = mark w in
      turn w;
      refuse w "job:status-requested"
        [ nobody_connected "job:status-requested" ];
      fate w "job:status-requested" [ fated ];
      drop_and_reopen w;
      turn w;
      int_ "it asks" 1 (asked w);
      follower.release ();
      follower.release ();
      int_ "it is over, once" 1 (follower.closes ());
      announce w (as_queued "complete" 3);
      drop_and_reopen w;
      wait w 3_600_000;
      strings "nothing more is given" [ "pending 1" ] (follower.given ());
      int_ "nor asked" 1 (asked w);
      int_ "and the job goes on" 0 (count w "job:cancel-requested"))
    [ Lost; Arrives ]

let client_closed w =
  let follower = mark w in
  turn w;
  Client.close w.client;
  ends w follower [ "pending 1"; "bus.closed" ];
  let refused = mark w in
  ends w refused [ "bus.closed" ]

(* ── What a client asks of the queue ───────────────────────────────────── *)

let answered = function
  | Ok value -> value
  | Error (failure : Request_failure.t) ->
      Alcotest.failf "it was not answered: %s" failure.message

let job value = decoded Models.job R.Job.of_model value

let used name =
  [
    decoded Models.instrument R.Instrument.of_model
      (`Assoc [ ("name", text name) ]);
  ]

let a_users_job () =
  run ~channels:Bus_registry.bridged_channels @@ fun w ->
  let last attempt =
    `Assoc
      [
        ( "lastAttempt",
          json
            {|{"holder":"did:web:kb.example.org:users:bob",
               "endedAt":"2026-10-01T00:00:20.000Z"}|}
          |> with_ (`Assoc [ ("attempt", `Int attempt) ]) );
      ]
  in
  (* It is taken as its caller saw it: after which attempt. *)
  let running = as_queued "running" 5 ~more:(last 3) in
  let taken = `Assoc [ ("accepted", `Bool true); ("job", running) ] in
  answer w "job:take" [ taken; taken; taken; taken ];
  let seen =
    [
      as_queued "pending" 1;
      as_queued "pending" 4 ~more:(last 3);
      running;
      as_queued "complete" 6;
    ]
  in
  let replies =
    List.map
      (fun seen ->
        answered (Client.Job.take w.client ~instrument:(used "a") (job seen)))
      seen
  in
  Alcotest.(check bool)
    "each is told whether it holds it" true
    (List.for_all (fun (reply : R.Job_take_reply.t) -> reply.accepted) replies);
  check_sent w "each says the last attempt it saw" "job:take"
    (List.map
       (fun last ->
         `Assoc
           [
             ("jobId", text "job-1");
             ("lastAttempt", `Int last);
             ("instrument", json {|[{"name":"a"}]|});
           ])
       [ 0; 3; 3; 0 ]);
  let held =
    match job running with
    | JobRunning held -> held
    | _ -> Alcotest.fail "it runs"
  in
  let over of_ =
    `Assoc [ ("accepted", `Bool true); ("job", as_queued of_ 7) ]
  in
  answer w "job:settle" [ over "complete"; over "pending"; over "pending" ];
  let reply =
    answered
      (Client.Job.complete w.client ~instrument:(used "b")
         ~result:
           (decoded Models.job_result R.Job_result.of_model
              (json {|{"found":3}|}))
         held)
  in
  (match reply with
  | { accepted = true; job = JobComplete _ } -> ()
  | _ -> Alcotest.fail "it is complete");
  ignore (answered (Client.Job.release w.client held));
  ignore
    (answered
       (Client.Job.release w.client
          ~reached:{ completed_units = Some [ "Person" ]; unit_cursors = None }
          held));
  check_sent w "an end names the attempt it is of" "job:settle"
    [
      json
        {|{"jobId":"job-1","attempt":1,"outcome":"completed",
           "result":{"found":3},"instrument":[{"name":"b"}]}|};
      json {|{"jobId":"job-1","attempt":1,"outcome":"released"}|};
      json
        {|{"jobId":"job-1","attempt":1,"outcome":"released",
           "completedUnits":["Person"]}|};
    ]

let () =
  let case name check = Alcotest.test_case name `Quick check in
  let followed_ name check = case name (fun () -> following check) in
  Alcotest.run "Following a job"
    [
      ( "following a job",
        [
          followed_ "it is given at each change, and ends it" each_change;
          case "each asks for a job of its own, and of whom it is told"
            a_job_each;
          followed_ "what is announced before its reply is given after it"
            announced_early;
          followed_ "neither an earlier copy nor another job is given" not_later;
          followed_ "one that failed is given, and then its error" failed;
          followed_ "one that was cancelled is given, and then that" cancelled;
          followed_ "an attempt that is tried again is no end" tried_again;
          followed_ "it is waited for as long as it takes" as_long_as_it_takes;
          case "a refused announcement has its status asked for" (fun () ->
              following
                ~statuses:[ as_queued "running" 2; as_queued "complete" 3 ]
                refused_announcement_asks);
          case "an ask that may be mended is made again" (fun () ->
              following
                ~client_timing:
                  {
                    Client_timing.client_defaults with
                    job_ask_again_ms = 17_000;
                  }
                ~statuses:[ as_queued "complete" 3 ]
                asks_again);
          followed_ "any other failure of an ask ends the follower"
            ends_with_any_other;
          followed_ "a job that is not made ends it" refused_to_make_it;
          followed_ "the queue's letting go of it has its status asked for"
            let_go_of;
          case "a drop that is over at once has its status asked for"
            over_at_once;
          case "released, it asks nothing more" released;
          followed_ "a closed client gives nothing more" client_closed;
        ] );
      ( "a job somebody holds",
        [ case "is taken, and ended, by who holds it" a_users_job ] );
    ]
