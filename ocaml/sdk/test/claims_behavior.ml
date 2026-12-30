(* A worker's claims, and the jobs it comes to hold.

   The rules are protocol/contract/WORKER-CONTRACT.md's, and the worker
   conformance suite holds them on the wire. These are the same rules where a
   moment between two frames can be chosen, and those the suite leaves to an
   SDK's own tests: a client of several workers, an error cut to its longest,
   and a commit under way when its attempt ends. *)

open Eio.Std
open Xynolog
open Queue_world
module R = Records
module Otel = Opentelemetry

let decoded descriptor of_model value =
  match Models.decode descriptor (Yojson.Safe.to_string value) with
  | Ok model -> of_model model
  | Error _ ->
      Alcotest.failf "%s is no %s"
        (Yojson.Safe.to_string value)
        (Models.name descriptor)

let as_json write value = json (Yojson.Raw.to_string (write value))
let strings = Alcotest.(check (list string))
let string_ = Alcotest.(check string)
let int_ = Alcotest.(check int)
let bool_ = Alcotest.(check bool)
let traces = Alcotest.(check (list (option string)))

(* ── What a worker takes, and is given ─────────────────────────────────── *)

let highlighting = json {|{"motivation":"highlighting"}|}

let tagging =
  json
    {|{"motivation":"tagging","schemaId":"legal-irac","categories":["Issue"]}|}

(* A job somebody holds, in its first attempt, as the queue has it, with [more]
   of its metadata. *)
let running ?(more = `Assoc []) ?(verb = "mark") ?(params = highlighting) id =
  json
    {|{"status":"running","params":{"resourceId":"res-1"},"attempt":1,
       "holder":"did:web:kb.example:users:w","progress":{},
       "startedAt":"2026-01-01T00:00:01.000Z",
       "heardAt":"2026-01-01T00:00:01.000Z",
       "metadata":{"userId":"did:web:kb.example:users:u",
         "created":"2026-01-01T00:00:00.000Z","revision":2,
         "retryCount":0,"maxRetries":1}}|}
  |> fun job ->
  with_
    (`Assoc
       [
         ( "metadata",
           J.member "metadata" job
           |> with_ (`Assoc [ ("id", text id); ("type", text verb) ])
           |> with_ more );
         ("params", with_ params (J.member "params" job));
       ])
    job

(* A [mark] job that waits for somebody, of [motivation]. It states less than a
   tagging job does, on purpose: an announcement is compared with what a worker
   takes as it came. *)
let waiting motivation =
  json
    {|{"status":"pending",
       "metadata":{"id":"job-announced","type":"mark",
         "userId":"did:web:kb.example:users:u",
         "created":"2026-01-01T00:00:00.000Z","revision":1,
         "retryCount":0,"maxRetries":1}}|}
  |> with_
       (`Assoc
          [
            ( "params",
              `Assoc
                [
                  ("resourceId", text "res-9"); ("motivation", text motivation);
                ] );
          ])

let filter value = decoded Models.job_filter R.Job_filter.of_model value

let marking motivation =
  `Assoc
    [
      ("jobType", text "mark");
      ("params", `Assoc [ ("motivation", text motivation) ]);
    ]

let mark motivation = filter (marking motivation)

let everything =
  List.map mark
    [ "highlighting"; "commenting"; "assessing"; "linking"; "tagging" ]
  @ [ filter (json {|{"jobType":"yield","params":{"yields":"resource"}}|}) ]

(* The next claim is given [job], with what stands beside it. *)
let offer ?(beside = []) w job =
  Queue.add (`Assoc (("job", job) :: beside)) w.offered

let claim ?options w worker = Client.Job.claim w.client ?options worker

let claims ?options ?(accepts = everything) w =
  claim ?options w (Worker.make accepts)

(* The job the claims hand out next, held for as long as [sw] lasts, or the
   world does. *)
let held ?sw w claims =
  match Claims.next ~sw:(Option.value sw ~default:w.sw) claims with
  | Some job -> job
  | None -> Alcotest.fail "the claims have ended"

(* The claims read on a fiber of its own: the job they hand out, once they
   do. *)
let reading w claims =
  Fiber.fork_promise ~sw:w.sw (fun () -> Claims.next ~sw:w.sw claims)

let read promise =
  match Promise.await_exn promise with
  | Some job -> job
  | None -> Alcotest.fail "the claims have ended"

(* The claims read for as long as the world lasts, by whom no job comes. *)
let read_on w claims =
  Fiber.fork_daemon ~sw:w.sw (fun () ->
      ignore (Claims.next ~sw:w.sw claims);
      `Stop_daemon)

let code (refusal : R.Claim_refusal.t) =
  Option.fold ~none:"none" ~some:Error_codes.Bus_request.code refusal.code

(* What the claims are refused, as it is said, from now on. *)
let refusals claims =
  let said = ref [] in
  let _release : unit -> unit =
    Claims.refused claims
      ~on_value:(fun refusal -> said := !said @ [ refusal ])
      ~on_close:ignore
  in
  fun () -> !said

let answered = function
  | Ok (reply : R.Job_reply.t) -> reply
  | Error (failure : Request_failure.t) ->
      Alcotest.failf "it was not answered: %s" failure.message

let sent_ok = function
  | Ok () -> ()
  | Error (failure : Request_failure.t) ->
      Alcotest.failf "it was not sent: %s" failure.message

(* The code [outcome] failed under. *)
let fails = function
  | Ok _ -> "it did not fail"
  | Error (failure : Request_failure.t) ->
      Error_codes.Request_failure_code.code failure.code

let mark_done found : R.Mark_job_result.t =
  MarkJobDone
    {
      found;
      errors = None;
      by_category = None;
      under_reported_pieces = None;
      unchecked_pieces = None;
    }

(* Completes a held [mark] job that found nothing. *)
let finish job = answered (Worker.Mark.complete job (mark_done 0))
let id_of job = Identifiers.Job_id.to_string (Worker.job_id job)

let resource id =
  match Identifiers.Resource_id.of_string id with
  | Ok id -> id
  | Error _ -> Alcotest.failf "%s is no resource id" id

let progress percentage =
  decoded Models.job_progress R.Job_progress.of_model
    (`Assoc [ ("percentage", percentage) ])

let checkpoint value =
  match R.Job_checkpoint.of_json value with
  | Ok reached -> reached
  | Error fault -> Alcotest.failf "a checkpoint's %s" fault.member

let person = checkpoint (json {|{"completedUnits":["Person"]}|})

(* An annotation as the wire carries one: already made, with its id. *)
let annotated id =
  json
    {|{"@context":"http://www.w3.org/ns/anno.jsonld","type":"Annotation",
       "motivation":"highlighting","created":"2026-01-01T00:00:00.000Z",
       "target":{"source":"res-1",
         "selector":{"type":"TextQuoteSelector","exact":"some words"}}}|}
  |> with_ (`Assoc [ ("id", text id) ])

let annotation id =
  decoded Models.annotation R.Annotation.of_model (annotated id)

let used name =
  [
    decoded Models.instrument R.Instrument.of_model
      (`Assoc [ ("name", text name) ]);
  ]

let commit ?instrument ?(on = "res-1") job ids =
  Worker.commit job ?instrument (resource on) (List.map annotation ids)

let described id =
  json
    {|{"@context":"https://schema.org","name":"A resource",
       "representations":[{"mediaType":"text/plain","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08","rel":"display"}]}|}
  |> with_ (`Assoc [ ("@id", text id) ])

(* A context gathered for [focus]. *)
let gathered focus =
  `Assoc
    [
      ("focus", focus);
      ("graph", json {|{"nodes":[],"edges":[]}|});
      ("metadata", `Assoc []);
    ]

let on_resource =
  gathered
    (`Assoc [ ("kind", text "resource"); ("resource", described "res-1") ])

(* The params of a [yield] job that makes a resource, without the context it is
   made from, which stands beside the job. *)
let generation =
  json
    {|{"yields":"resource","title":"A summary",
       "storageUri":"file://summary.md"}|}

(* The end of a job that was given back. *)
let given_back id =
  `Assoc
    [ ("jobId", text id); ("attempt", `Int 1); ("outcome", text "released") ]

let now revision more =
  running ~more:(`Assoc [ ("revision", `Int revision) ]) "job-1" |> with_ more

let stop_asked =
  json
    {|{"cancelRequested":{"by":"did:web:kb.example:users:u",
       "at":"2026-01-01T00:00:05.000Z"}}|}

let ask_again_ms = Client_timing.client_defaults.job_ask_again_ms

(* How often the client's workers were listed, and how often one claimed. *)
let asked w = (count w "job:register-workers", count w "job:claim")
let counts = Alcotest.(check (pair int int))

(* ── A client says which workers it runs, and each claims when idle ────── *)

let says_nothing_unread w =
  let _claims = claims w in
  turn w;
  strings "nothing is sent" [] (channels w)

let listed_as_it_is w =
  let cursor =
    json {|{"next":1200,"size":800,"found":4,"emitted":3,"errors":0}|}
  in
  offer w
    (running "job-1"
       ~more:
         (`Assoc
            [
              ("retryCount", `Int 1);
              ("maxRetries", `Int 3);
              ("completedUnits", `List [ text "Person" ]);
              ("unitCursors", `Assoc [ ("Place", cursor) ]);
            ])
       ~params:(json {|{"motivation":"highlighting","density":3}|})
    |> with_ (`Assoc [ ("attempt", `Int 4) ]));
  let engine = json {|{"provider":"anthropic","model":"a-model"}|} in
  let limits = json {|{"contextTokens":200000,"maxOutputTokens":8000}|} in
  let worker =
    Worker.make
      ~engine:(decoded Models.engine R.Engine.of_model engine)
      ~limits:
        (decoded Models.inference_limits R.Inference_limits.of_model limits)
      [ mark "highlighting" ]
  in
  let job = held w (claim w worker) in
  let (R.Job_worker_id.Job_worker_id id) = Worker.id worker in
  let client =
    J.to_string (J.member "client" (List.hd (sent w "job:register-workers")))
  in
  bool_ "its list has an id" true (client <> "");
  check_sent w "the list" "job:register-workers"
    [
      `Assoc
        [
          ("client", text client);
          ("number", `Int 1);
          ( "workers",
            `List
              [
                `Assoc
                  [
                    ("id", text id);
                    ("accepts", `List [ marking "highlighting" ]);
                    ("engine", engine);
                    ("limits", limits);
                  ];
              ] );
        ];
    ];
  check_sent w "it claims by its id" "job:claim"
    [ `Assoc [ ("worker", text id) ] ];
  string_ "its job" "job-1" (id_of job);
  bool_ "its verb" true (Worker.job_type job = Mark);
  string_ "its resource" "res-1"
    (Identifiers.Resource_id.to_string (Worker.resource_id job));
  string_ "its params"
    (written
       (json {|{"resourceId":"res-1","motivation":"highlighting","density":3}|}))
    (written (json (Models.encode (Worker.params job))));
  let (R.Job_attempt.Job_attempt attempt) = Worker.attempt job in
  Alcotest.(check (list int))
    "its retries and its attempt" [ 1; 3; 4 ]
    [ Worker.retry_count job; Worker.max_retries job; attempt ];
  strings "what an earlier attempt finished" [ "Person" ]
    (Worker.completed_units job);
  strings "how far it got in the rest"
    [ "Place " ^ written cursor ]
    (List.map
       (fun (unit, cursor) ->
         unit ^ " " ^ written (json (Models.encode cursor)))
       (Worker.unit_cursors job));
  bool_ "nobody asked for a stop" false (State_value.get (Worker.cancelled job));
  ignore (finish job)

(* WORKER-CONTRACT G1, G2: a client has one list, of every worker it was given,
   and all of them wait for its answer. *)
let one_list w =
  fate w "job:register-workers" [ Lost; Lost ];
  let workers = [ Worker.make everything; Worker.make [ mark "tagging" ] ] in
  let given = List.map (claim w) workers in
  let refused = List.map refusals given in
  List.iter (read_on w) given;
  turn w;
  (* The list that was said as the first was read is unanswered, and the second
     worker is on the one after it. *)
  counts "one list, and no claim" (1, 0) (asked w);
  wait w (2 * Client_timing.job_claim_timeout_ms);
  counts "neither claims" (2, 0) (asked w);
  let listed = sent w "job:register-workers" in
  Alcotest.(check (list int))
    "each has its number" [ 1; 2 ]
    (List.map (fun list -> J.to_int (J.member "number" list)) listed);
  strings "both are the client's"
    [ written (J.member "client" (List.hd listed)) ]
    (List.sort_uniq compare
       (List.map (fun list -> written (J.member "client" list)) listed));
  let ids =
    List.map
      (fun worker ->
        let (R.Job_worker_id.Job_worker_id id) = Worker.id worker in
        id)
      workers
  in
  strings "the last list is the whole of them" ids
    (List.map
       (fun worker -> J.to_string (J.member "id" worker))
       (J.to_list (J.member "workers" (List.nth listed 1))));
  (* The third is answered, and each claims for itself. *)
  wait w (Client_timing.job_claim_timeout_ms + ask_again_ms);
  strings "each claims for itself" (List.sort compare ids)
    (List.sort compare
       (List.map
          (fun claim -> J.to_string (J.member "worker" claim))
          (sent w "job:claim")));
  List.iter
    (fun refused ->
      bool_ "each is told that a list was not answered" true
        (List.length (refused ()) >= 1
        && List.for_all
             (fun refusal -> code refusal = "bus.timeout")
             (refused ())))
    refused

let limits_said w =
  let worker = Worker.make everything in
  let claims = claim w worker in
  read_on w claims;
  turn w;
  let limits tokens : R.Inference_limits.t =
    {
      context_tokens = tokens;
      max_output_tokens = 8000;
      accepts_temperature = None;
    }
  in
  List.iter
    (fun tokens ->
      Worker.set_limits worker (limits tokens);
      turn w)
    [ 200_000; 200_000; 100_000 ];
  strings "a list for each change"
    [ "null"; "200000"; "100000" ]
    (List.map
       (fun list ->
         J.index 0 (J.member "workers" list)
         |> J.member "limits"
         |> ( function
         | `Null -> `Null
         | limits -> J.member "contextTokens" limits )
         |> Yojson.Safe.to_string)
       (sent w "job:register-workers"));
  bool_ "the worker has them" true (Worker.limits worker = Some (limits 100_000))

let left_behind w =
  w.held <-
    [ running "job-1" |> with_ (json {|{"worker":"of-an-earlier-run"}|}) ];
  offer w (running "job-2");
  let job = held w (claims w) in
  strings "it is ended before anybody claims"
    [ "job:register-workers"; "job:settle"; "job:claim" ]
    (channels w);
  check_sent w "as one whose program ended" "job:settle"
    [
      json
        {|{"jobId":"job-1","attempt":1,"outcome":"failed",
           "failureClass":"transient",
           "error":"The program that was doing this job ended without saying how it went."}|};
    ];
  ignore (finish job)

let waits_for_the_stream w =
  offer w (running "job-1");
  let job = reading w (claims w) in
  turn w;
  strings "nothing is sent before it is open" [] (channels w);
  reopen w;
  let job = read job in
  counts "then the list and a claim" (1, 1) (asked w);
  ignore (finish job)

let claims_again w =
  List.iter (fun id -> offer w (running id)) [ "job-1"; "job-2"; "job-3" ];
  let claims = claims w in
  let completed = finish (held w claims) in
  bool_ "it was accepted" true completed.accepted;
  (match completed.job with
  | JobComplete _ -> ()
  | _ -> Alcotest.fail "it is complete");
  let second = held w claims in
  string_ "the next" "job-2" (id_of second);
  (match (answered (Worker.fail second ~error:"kaboom")).job with
  | JobFailed { error = Job_error "kaboom"; _ } -> ()
  | _ -> Alcotest.fail "it failed, of what was said");
  let third = held w claims in
  int_ "after a failure too" 3 (count w "job:claim");
  (match (answered (Worker.release third)).job with
  | JobPending { last_attempt = Some _; _ } -> ()
  | _ -> Alcotest.fail "it waits for somebody again");
  turn w;
  int_ "and after a release" 4 (count w "job:claim")

(* An end that comes too late is answered all the same, and the worker goes
   on: it is no failure. *)
let too_late w =
  offer w (running "job-1");
  let claims = claims w in
  let job = held w claims in
  answer w "job:settle"
    [
      `Assoc
        [
          ("accepted", `Bool false);
          ("job", now 5 (`Assoc [ ("attempt", `Int 2) ]));
        ];
    ];
  let reply = finish job in
  bool_ "it was not accepted" false reply.accepted;
  (match reply.job with
  | JobRunning { attempt = Job_attempt 2; _ } -> ()
  | _ -> Alcotest.fail "the job is as the queue has it");
  turn w;
  int_ "no completion is counted" 0 (Claims.vitals claims).jobs_completed;
  int_ "and it claims again" 2 (count w "job:claim")

let woken_by_its_own w =
  let worker = Worker.make [ mark "tagging" ] in
  let job = reading w (claim w worker) in
  turn w;
  int_ "the first claim, answered with nothing pending" 1 (count w "job:claim");
  let somebodys = running ~params:tagging "job-5" in
  announce w (waiting "highlighting");
  announce w somebodys;
  announce w (with_ (json {|{"worker":"somebody-elses"}|}) somebodys);
  relay w (json {|{"jobId":"job-5"}|});
  turn w;
  int_ "none for a job it does not take, or that is somebody's" 1
    (count w "job:claim");
  announce w (waiting "tagging");
  turn w;
  int_ "one for a job it takes" 2 (count w "job:claim");
  (* It is said to hold a job it never heard of: the claim's answer was
     lost. *)
  offer w (running ~params:tagging "job-1");
  let (R.Job_worker_id.Job_worker_id id) = Worker.id worker in
  announce w
    (running ~params:tagging "job-1" |> with_ (`Assoc [ ("worker", text id) ]));
  let job = read job in
  int_ "one for a job it is said to hold" 3 (count w "job:claim");
  ignore (finish job)

let quiet_while_held w =
  offer w (running "job-1");
  let claims = claims w in
  let job = held w claims in
  announce w (waiting "highlighting");
  turn w;
  int_ "no claim while it holds a job" 1 (count w "job:claim");
  ignore (finish job);
  turn w;
  int_ "the end asks" 2 (count w "job:claim")

(* Whatever comes while a claim is in flight earns one more: a bit, and not a
   counter. *)
let one_more say w =
  fate w "job:claim" [ Late 50 ];
  read_on w (claims w);
  turn w;
  int_ "one is in flight" 1 (count w "job:claim");
  say w;
  say w;
  turn w;
  int_ "none beside it" 1 (count w "job:claim");
  wait w 60;
  int_ "exactly one more" 2 (count w "job:claim");
  wait w 200;
  int_ "then none until the next idle moment" 2 (count w "job:claim")

let refused_announcement_wakes w =
  let claims = claims ~accepts:[ mark "tagging" ] w in
  let job = reading w claims in
  turn w;
  int_ "the first claim" 1 (count w "job:claim");
  let heard () = Option.is_some (Claims.vitals claims).last_queued_event_at in
  bool_ "nothing was heard of" false (heard ());
  (* No filter can be compared with what cannot be read. *)
  offer w (running ~params:tagging "job-1");
  refused_announcement w;
  let job = read job in
  int_ "it claims" 2 (count w "job:claim");
  bool_ "it is stamped as heard" true (heard ());
  (* It may have been of the job held, which is asked for. *)
  refused_announcement w;
  turn w;
  int_ "no claim while it holds a job" 2 (count w "job:claim");
  check_sent w "how the job stands is asked" "job:status-requested"
    [ json {|{"jobId":"job-1"}|} ];
  ignore (finish job)

let listed_again w =
  read_on w (claims w);
  turn w;
  counts "listed, and one claim" (1, 1) (asked w);
  drop w;
  turn w;
  counts "nothing while it is down" (1, 1) (asked w);
  reopen w;
  turn w;
  counts "listed again, and then a claim" (2, 2) (asked w)

let refused_with_its_code w =
  let claims = claims w in
  let refused = refusals claims in
  refuse w "job:claim" [ json {|{"message":"the queue could not be read"}|} ];
  let job = reading w claims in
  turn w;
  strings "one that states no code is a rejection"
    [ "bus.rejected: the queue could not be read" ]
    (List.map
       (fun (refusal : R.Claim_refusal.t) ->
         code refusal ^ ": " ^ refusal.message)
       (refused ()));
  int_ "it does not ask again by itself" 1 (count w "job:claim");
  announce w (waiting "highlighting");
  turn w;
  offer w (running "job-1");
  announce w (waiting "highlighting");
  ignore (finish (read job));
  int_ "an empty queue is told to nobody" 1 (List.length (refused ()))

(* WORKER-CONTRACT C7: a queue that does not know the worker is told of it
   again. One that does not know it straight after that says why. *)
let not_registered w =
  let unknown = json {|{"message":"no such worker","code":"not-registered"}|} in
  refuse w "job:claim" [ unknown ];
  offer w (running "job-1");
  let claims = claims w in
  let refused = refusals claims in
  let job = held w claims in
  counts "it is listed again, and claims" (2, 2) (asked w);
  int_ "which is said to nobody" 0 (List.length (refused ()));
  refuse w "job:claim" [ unknown; unknown ];
  ignore (finish job);
  turn w;
  strings "the second time is a refusal" [ "bus.not-registered" ]
    (List.map code (refused ()));
  counts "after one more of each" (3, 4) (asked w)

(* WORKER-CONTRACT C9: a worker runs nothing it cannot read, and does not stop
   claiming because of it. *)
let unreadable_replies () =
  let whole = running "job-1" in
  let metadata change =
    with_ (`Assoc [ ("metadata", change (J.member "metadata" whole)) ]) whole
  in
  List.iter
    (fun job ->
      run @@ fun w ->
      offer w job;
      let claims = claims w in
      let refused = refusals claims in
      let next = reading w claims in
      turn w;
      strings
        ("a failure of this worker's own, under no code: "
       ^ Yojson.Safe.to_string job)
        [ "none" ]
        (List.map code (refused ()));
      w.held <- [];
      offer w whole;
      announce w (waiting "highlighting");
      let job = read next in
      int_ "it is not left with a claim in flight" 2 (count w "job:claim");
      ignore (finish job))
    [
      json {|{"status":"running"}|};
      metadata (without [ "id" ]) |> with_ (json {|{"attempt":9}|});
      metadata (with_ (json {|{"type":"weave"}|}));
      without [ "params" ] whole;
      without [ "attempt" ] whole;
    ]

let quick_claims : R.Claim_options.t =
  {
    job_claim_timeout_ms = Some 20;
    held_job_stall_ms = None;
    held_job_stall_check_ms = None;
    mark_commit_timeout_ms = None;
    mark_commit_again_ms = None;
  }

(* WORKER-CONTRACT C10. *)
let given_up w =
  fate w "job:claim" [ Lost ];
  let claims = claims ~options:quick_claims w in
  let refused = refusals claims in
  let next = reading w claims in
  wait w 25;
  strings "it is reported" [ "bus.timeout" ] (List.map code (refused ()));
  offer w (running "job-1");
  let waited, job = timed w (fun () -> read next) in
  bool_ "and made again after the client's wait" true
    (waited > ask_again_ms - 25 && waited <= ask_again_ms);
  int_ "once" 2 (count w "job:claim");
  ignore (finish job)

let unnamed_channels () =
  let names =
    List.map (fun (Bus_registry.Channel channel) -> Bus_registry.name channel)
  in
  let replies operation = names (Bus.reply_channels_for operation) in
  strings "what claiming reads"
    (List.sort compare
       ("job:announce"
       :: Bus_registry.Operations.(
            replies job_register_workers
            @ replies job_claim @ replies job_settle
            @ replies job_status_requested)))
    (List.sort compare (names Claims.job_claim_channels));
  List.iter
    (fun (Bus_registry.Channel left_out as unnamed) ->
      let left_out = Bus_registry.name left_out in
      run
        ~channels:
          (List.filter (fun channel -> channel != unnamed) a_workers_channels)
      @@ fun w ->
      let claims = claims w in
      let refused = refusals claims in
      bool_ "the claims are over" true (Claims.next ~sw:w.sw claims = None);
      (match refused () with
      | [ ({ message; _ } as refusal) ] ->
          string_ "its code" "bus.unsubscribed" (code refusal);
          bool_
            (left_out ^ " is named in " ^ message)
            true
            (List.mem left_out
               (String.split_on_char ' '
                  (String.map
                     (function (',' | ':') as c when c = ',' -> ' ' | c -> c)
                     message))
            || List.exists
                 (fun word -> word = left_out ^ ":")
                 (String.split_on_char ' ' message))
      | _ -> Alcotest.fail "it is refused once");
      strings "nothing is sent" [] (channels w))
    Claims.job_claim_channels

(* ── The held job ──────────────────────────────────────────────────────── *)

let by_job_and_attempt w =
  offer w (running "job-1" |> with_ (json {|{"attempt":2}|}));
  let job = held w (claims w) in
  let reached =
    {|"completedUnits":["Person"],"unitCursors":{"Place":{"next":1200,"size":800,"found":4,"emitted":3,"errors":0}}|}
  in
  sent_ok (Worker.progress job (progress (`Int 40)));
  sent_ok (Worker.checkpoint job (checkpoint (json ("{" ^ reached ^ "}"))));
  sent_ok (commit job [ "ann-1" ]);
  ignore (answered (Worker.Mark.complete job (mark_done 9)));
  check_sent w "how far it is" "job:report-progress"
    [ json {|{"jobId":"job-1","attempt":2,"progress":{"percentage":40}}|} ];
  check_sent w "what it reached" "job:checkpoint"
    [ json ({|{"jobId":"job-1","attempt":2,|} ^ reached ^ "}") ];
  check_sent w "what it made" "mark:commit"
    [
      `Assoc
        [
          ("jobId", text "job-1");
          ("attempt", `Int 2);
          ("resourceId", text "res-1");
          ("annotations", `List [ annotated "ann-1" ]);
        ];
    ];
  check_sent w "its end" "job:settle"
    [
      json
        {|{"jobId":"job-1","attempt":2,"outcome":"completed","result":{"found":9}}|};
    ]

(* WORKER-CONTRACT R1: what a [yield] job makes its resource from stands beside
   the job in the claim's answer, and is held with its params. *)
let context_beside w =
  let context =
    gathered
      (`Assoc
         [
           ("kind", text "annotation");
           ("annotation", annotated "ann-7");
           ("sourceResource", described "res-1");
         ])
  in
  offer w
    (running ~verb:"yield" ~params:generation "job-1")
    ~beside:[ ("context", context) ];
  let job = held w (claims w) in
  string_ "it is held with the job's params" (written context)
    (written (J.member "context" (json (Models.encode (Worker.params job)))));
  (match Worker.description job with
  | Yield (GenerationJobParams makes) ->
      string_ "and is what it is made from" (written context)
        (written (as_json R.Gathered_context.to_json makes.context))
  | Yield _ | Mark _ -> Alcotest.fail "it makes a resource");
  Alcotest.check_raises "it completes as its verb's"
    (Invalid_argument "a yield job completes with its own result") (fun () ->
      ignore (Worker.Mark.complete job (mark_done 0)));
  let made = json {|{"truncated":false,"citations":2,"citationsDropped":1}|} in
  ignore
    (answered
       (Worker.Yield.complete job
          (decoded Models.yield_job_result R.Yield_job_result.of_model made)));
  string_ "what it made" (written made)
    (written (J.member "result" (List.hd (sent w "job:settle"))))

(* WORKER-CONTRACT R3. *)
let wrong_params w =
  offer w
    (running ~verb:"yield" ~params:(without [ "title" ] generation) "job-1")
    ~beside:[ ("context", on_resource) ];
  offer w
    (running
       ~params:(json {|{"motivation":"highlighting","density":"many"}|})
       "job-2");
  (* The queue gives what it is made from, or it cannot be made. *)
  offer w (running ~verb:"yield" ~params:generation "job-3");
  offer w (running "job-4");
  let job = held w (claims w) in
  string_ "none of them is handed out" "job-4" (id_of job);
  int_ "it goes on claiming after each" 4 (count w "job:claim");
  let failed id verb of_ fault =
    `Assoc
      [
        ("jobId", text id);
        ("attempt", `Int 1);
        ("outcome", text "failed");
        ("failureClass", text "deterministic");
        ( "error",
          text
            (Printf.sprintf "the params of a `%s` job are not `%s`'s: %s" verb
               of_ fault) );
      ]
  in
  check_sent w "each is failed at once" "job:settle"
    [
      failed "job-1" "yield" "YieldJobParams" "it has no `title`";
      failed "job-2" "mark" "MarkJobParams" "its `density` is malformed";
      failed "job-3" "yield" "YieldJobParams" "it has no `context`";
    ];
  ignore (finish job)

(* WORKER-CONTRACT L8. *)
let instruments w =
  List.iter
    (fun id -> offer w (running id))
    [ "job-1"; "job-2"; "job-3"; "job-4" ];
  let claims = claims w in
  let job = held w claims in
  sent_ok (Worker.progress job (progress (`Int 40)));
  sent_ok (Worker.checkpoint job person);
  sent_ok (commit job ~instrument:(used "a") [ "ann-1" ]);
  sent_ok (commit job [ "ann-2" ]);
  ignore (finish job);
  ignore
    (answered
       (Worker.Mark.complete (held w claims) ~instrument:(used "b")
          (mark_done 0)));
  ignore
    (answered (Worker.fail (held w claims) ~instrument:(used "c") ~error:"no"));
  ignore (answered (Worker.release (held w claims) ~instrument:(used "d")));
  turn w;
  let model name = Printf.sprintf {|[{"name":"%s"}]|} name in
  strings "each says its own, and the job keeps none"
    [
      "job:report-progress null";
      "job:checkpoint null";
      "mark:commit " ^ model "a";
      "mark:commit null";
      "job:settle null";
      "job:settle " ^ model "b";
      "job:settle " ^ model "c";
      "job:settle " ^ model "d";
    ]
    (List.filter_map
       (fun (sent : sent) ->
         if List.mem sent.channel [ "job:register-workers"; "job:claim" ] then
           None
         else
           Some
             (sent.channel ^ " " ^ written (J.member "instrument" sent.payload)))
       (log w))

let what_was_reached w =
  List.iter (fun id -> offer w (running id)) [ "job-1"; "job-2" ];
  let claims = claims w in
  let units = Some [ "Person" ] in
  ignore
    (answered
       (Worker.fail (held w claims) ~error:"the answer was withheld"
          ~failure:
            {
              completed_units = units;
              unit_cursors = None;
              failure_class = Some Withheld;
            }));
  ignore
    (answered
       (Worker.release (held w claims)
          ~reached:{ completed_units = units; unit_cursors = None }));
  check_sent w "each says it" "job:settle"
    [
      json
        {|{"jobId":"job-1","attempt":1,"outcome":"failed",
           "error":"the answer was withheld","completedUnits":["Person"],
           "failureClass":"withheld"}|};
      json
        {|{"jobId":"job-2","attempt":1,"outcome":"released",
           "completedUnits":["Person"]}|};
    ]

(* WORKER-CONTRACT L4: an error is cut to the longest its schema allows, by
   whole characters. *)
let longest_error w =
  offer w (running "job-1");
  let long count = String.concat "" (List.init count (fun _ -> "\u{e9}")) in
  ignore (answered (Worker.fail (held w (claims w)) ~error:(long 2001)));
  string_ "it is cut to it" (long 2000)
    (J.to_string (J.member "error" (List.hd (sent w "job:settle"))))

(* WORKER-CONTRACT L5: work that is done is not lost because nobody could write
   that it is. *)
let said_until_answered w =
  offer w (running "job-1");
  let claims = claims w in
  let job = held w claims in
  refuse w "job:settle"
    [ nobody_connected "job:settle"; nobody_connected "job:settle" ];
  fate w "job:settle" [ Lost ];
  let ending =
    Fiber.fork_promise ~sw:w.sw (fun () -> timed w (fun () -> finish job))
  in
  turn w;
  announce w (waiting "highlighting");
  wait w Client_timing.job_claim_timeout_ms;
  int_ "it holds the job still" 1 (count w "job:claim");
  bool_ "and says so" true (Option.is_some (Claims.vitals claims).active_job);
  let waited, reply = Promise.await_exn ending in
  bool_ "it is answered" true reply.accepted;
  bool_
    (Printf.sprintf "after the waits between: %d" waited)
    true
    (waited >= Client_timing.job_claim_timeout_ms + (2 * ask_again_ms));
  (match sent w "job:settle" with
  | [ first; second; third ] ->
      strings "the same is said each time"
        [ written first; written first ]
        [ written second; written third ]
  | ends -> Alcotest.failf "it was said %d times" (List.length ends));
  turn w;
  int_ "then it claims" 2 (count w "job:claim")

(* WORKER-CONTRACT L6: an end the queue refuses is said once more, as a failure
   with an error alone, and its call is told of the refusal. *)
let refused_end () =
  List.iter
    (fun (refusals, error, code) ->
      run @@ fun w ->
      offer w (running "job-1");
      let job = held w (claims w) in
      refuse w "job:settle" (List.map json refusals);
      let outcome =
        Worker.Mark.complete job ~instrument:(used "a") (mark_done 9)
      in
      string_ "its call is told of the first" code (fails outcome);
      (match (error, sent w "job:settle") with
      | None, [ _ ] -> ()
      | Some error, [ _; again ] ->
          string_ "it is said once more"
            (written
               (`Assoc
                  [
                    ("jobId", text "job-1");
                    ("attempt", `Int 1);
                    ("outcome", text "failed");
                    ("error", text error);
                  ]))
            (written again)
      | _, ends -> Alcotest.failf "it was said %d times" (List.length ends));
      turn w;
      int_ "the attempt is over" 2 (count w "job:claim"))
    [
      ( [ {|{"message":"no such category"}|} ],
        Some "no such category",
        "bus.rejected" );
      ( [ {|{"message":"no such category"}|}; {|{"message":"nor that"}|} ],
        Some "no such category",
        "bus.rejected" );
      ( [ {|{"message":"no such job","code":"not-found"}|} ],
        None,
        "bus.not-found" );
    ]

(* WORKER-CONTRACT X2, X3, X4. *)
let signalled () =
  let over =
    ended
      (now 4 (`Assoc []))
      (json {|{"outcome":"failed","error":"it took too long"}|})
  in
  let said job = `Assoc [ ("jobId", text "job-1"); ("job", job) ] in
  List.iter
    (fun announcement ->
      run @@ fun w ->
      offer w (running "job-1");
      let job = held w (claims w) in
      let told = ref 0 in
      let _release : unit -> unit =
        State_value.observe (Worker.cancelled job)
          ~on_value:(fun cancelled -> if cancelled then incr told)
          ~on_close:ignore
      in
      (* Another job's stop, a report of its own, and a copy no later than one
         that was heard already. *)
      announce w
        (running "job-7" ~more:(json {|{"revision":4}|}) |> with_ stop_asked);
      announce w (now 3 (json {|{"progress":{"percentage":5}}|}));
      announce w (now 3 stop_asked);
      turn w;
      int_ "none of these is a signal" 0 !told;
      relay w announcement;
      relay w announcement;
      turn w;
      int_ ("one is: " ^ Yojson.Safe.to_string announcement) 1 !told;
      ignore (answered (Worker.release job)))
    [
      said (now 4 stop_asked);
      said (now 4 (json {|{"attempt":2}|}));
      said over;
      json {|{"jobId":"job-1"}|};
    ]

let signalled_from_its_claim w =
  offer w (now 2 stop_asked);
  let job = held w (claims w) in
  bool_ "it was asked for before the claim" true
    (State_value.get (Worker.cancelled job));
  ignore (answered (Worker.release job))

(* WORKER-CONTRACT X1: a worker that may have missed an announcement asks how
   its job stands. *)
let asks_after_a_drop w =
  offer w (running "job-1");
  let job = held w (claims w) in
  drop w;
  turn w;
  w.held <- List.map (with_ (now 4 stop_asked |> without [ "worker" ])) w.held;
  reopen w;
  turn w;
  check_sent w "it is asked" "job:status-requested"
    [ json {|{"jobId":"job-1"}|} ];
  bool_ "and the stop is heard of" true (State_value.get (Worker.cancelled job));
  ignore (answered (Worker.release job))

let gone_from_the_queue w =
  offer w (running "job-1");
  let job = held w (claims w) in
  refuse w "job:status-requested"
    [
      nobody_connected "job:status-requested";
      json {|{"message":"no such job","code":"not-found"}|};
    ];
  drop_and_reopen w;
  turn w;
  bool_ "an ask that failed says nothing of it" false
    (State_value.get (Worker.cancelled job));
  wait w ask_again_ms;
  int_ "it is made again after the client's wait" 2
    (count w "job:status-requested");
  bool_ "a job the queue has no more is nobody's to work on" true
    (State_value.get (Worker.cancelled job))

(* A job whose switch ends is one nobody will end. It is failed, of no class,
   and its budget says whether it is tried again. *)
let let_go_of w =
  offer w (running "job-1");
  let claims = claims w in
  Switch.run (fun sw -> ignore (held ~sw w claims));
  turn w;
  check_sent w "it is failed" "job:settle"
    [
      json
        {|{"jobId":"job-1","attempt":1,"outcome":"failed",
           "error":"The worker let go of the job without settling it"}|};
    ];
  int_ "and the worker claims again" 2 (count w "job:claim")

let ended_and_let_go_of w =
  offer w (running "job-1");
  let claims = claims w in
  let job =
    Switch.run (fun sw ->
        let job = held ~sw w claims in
        ignore (finish job);
        job)
  in
  turn w;
  int_ "one end, and none after it" 1 (count w "job:settle");
  bool_ "it is settled" true (Worker.settled job);
  strings "and it says nothing more"
    [ "error"; "error"; "error"; "error"; "error"; "error"; "error" ]
    [
      fails (Worker.progress job (progress (`Int 1)));
      fails (Worker.checkpoint job person);
      fails (commit job [ "ann-1" ]);
      fails (commit job []);
      fails (Worker.Mark.complete job (mark_done 0));
      fails (Worker.fail job ~error:"no");
      fails (Worker.release job);
    ];
  int_ "nothing of it is sent" 1
    (count w "job:settle" + count w "mark:commit" + count w "job:checkpoint")

(* A caller that waits no longer for the answer has ended its job all the
   same: the worker says it. *)
let caller_gone w =
  offer w (running "job-1");
  let job = held w (claims w) in
  refuse w "job:settle" [ nobody_connected "job:settle" ];
  Fiber.first (fun () -> ignore (finish job)) (fun () -> wait w 5);
  int_ "it was said once" 1 (count w "job:settle");
  wait w (2 * ask_again_ms);
  strings "it is said on"
    [ {|"completed"|}; {|"completed"|} ]
    (List.map
       (fun ending -> written (J.member "outcome" ending))
       (sent w "job:settle"));
  int_ "and then the worker claims" 2 (count w "job:claim")

(* ── A worker that stops ───────────────────────────────────────────────── *)

(* WORKER-CONTRACT Q1. *)
let stops_while_it_holds w =
  List.iter (fun id -> offer w (running id)) [ "job-1"; "job-2" ];
  let claims = claims ~accepts:[ mark "highlighting" ] w in
  let job = held w claims in
  Claims.stop claims;
  let listed = List.nth (sent w "job:register-workers") 1 in
  string_ "it is listed without the id it claims by"
    (written
       (`List [ `Assoc [ ("accepts", `List [ marking "highlighting" ]) ] ]))
    (written (J.member "workers" listed));
  check_sent w "and gives the job back" "job:settle" [ given_back "job-1" ];
  bool_ "the claims have ended" true (Claims.next ~sw:w.sw claims = None);
  (* The work went on, and learns the job is not its to end. *)
  string_ "an end is refused" "error"
    (fails (Worker.fail job ~error:"too late"));
  Claims.stop claims;
  turn w;
  Alcotest.(check (pair int int))
    "nothing more is said" (1, 1)
    (count w "job:settle", count w "job:claim")

let stops_while_idle w =
  let claims = claims w in
  read_on w claims;
  turn w;
  Claims.stop claims;
  counts "it says that it takes none" (2, 1) (asked w);
  announce w (waiting "highlighting");
  wait w 100;
  counts "and claims nothing more" (2, 1) (asked w);
  int_ "it had nothing to give back" 0 (count w "job:settle")

let stops_unread w =
  let claims = claims w in
  Claims.stop claims;
  bool_ "the claims are over" true (Claims.next ~sw:w.sw claims = None);
  strings "and nothing was said" [] (channels w)

let stops_while_it_claims w =
  fate w "job:claim" [ Late 50 ];
  offer w (running "job-1");
  let claims = claims w in
  let next = reading w claims in
  wait w 10;
  Claims.stop claims;
  bool_ "nothing was handed out" true (Promise.await_exn next = None);
  wait w 100;
  check_sent w "what it was given is given back" "job:settle"
    [ given_back "job-1" ]

let stops_as_its_job_ends w =
  fate w "job:register-workers" [ Arrives; Late 50 ];
  offer w (running "job-1");
  let claims = claims w in
  let job = held w claims in
  (* The list shows the job as held, and is answered once it is over. *)
  Fiber.both
    (fun () -> Claims.stop claims)
    (fun () ->
      wait w 10;
      bool_ "its end is answered" true (answered (Worker.release job)).accepted);
  wait w 100;
  check_sent w "it is not given back after it" "job:settle"
    [ given_back "job-1" ]

(* WORKER-CONTRACT Q3: a stop waits no longer than a claim does, and what could
   not be said is the worker's still. *)
let stops_unanswered w =
  fate w "job:register-workers" [ Arrives; Lost ];
  offer w (running "job-1");
  let claims = claims ~options:quick_claims w in
  let job = held w claims in
  let waited, () = timed w (fun () -> Claims.stop claims) in
  bool_
    (Printf.sprintf "it waits as long as a claim: %d" waited)
    true
    (waited >= 20 && waited < 30);
  int_ "nothing is given back" 0 (count w "job:settle");
  bool_ "and the attempt is not over" false (Worker.settled job)

(* WORKER-CONTRACT L7: the job in hand is its worker's, and not its client's. *)
let said_by_the_next_client () =
  on_a_clock @@ fun ~sw ~clock ->
  let worker = Worker.make everything in
  over ~sw ~clock (fun first ->
      offer first (running "job-1");
      let claims = claim first worker in
      let job = held first claims in
      refuse first "job:settle" [ nobody_connected "job:settle" ];
      let ending =
        Fiber.fork_promise ~sw (fun () ->
            Worker.Mark.complete job (mark_done 9))
      in
      turn first;
      Client.close first.client;
      string_ "its call fails as closed" "bus.closed"
        (fails (Promise.await_exn ending));
      bool_ "the claims are over" true (Claims.next ~sw:first.sw claims = None));
  over ~sw ~clock (fun second ->
      let (R.Job_worker_id.Job_worker_id id) = Worker.id worker in
      second.held <-
        [ running "job-1" |> with_ (`Assoc [ ("worker", text id) ]) ];
      offer second (running "job-2");
      let job = held second (claim second worker) in
      string_ "it goes on to the next" "job-2" (id_of job);
      strings "once the end is said"
        [ "job:register-workers"; "job:settle"; "job:claim" ]
        (channels second);
      string_ "as it was called" {|{"found":9}|}
        (written (J.member "result" (List.hd (sent second "job:settle"))));
      ignore (finish job))

(* A job held as its client closes is its code's to work on, and to end by the
   next client its worker is given to. *)
let held_across_clients () =
  on_a_clock @@ fun ~sw ~clock ->
  let worker = Worker.make everything in
  let job =
    over ~sw ~clock (fun first ->
        offer first (running "job-1");
        let job = held first (claim first worker) in
        Client.close first.client;
        turn first;
        string_ "no client has its worker" "bus.closed"
          (fails (Worker.progress job (progress (`Int 1))));
        job)
  in
  over ~sw ~clock (fun second ->
      let (R.Job_worker_id.Job_worker_id id) = Worker.id worker in
      second.held <-
        [ running "job-1" |> with_ (`Assoc [ ("worker", text id) ]) ];
      read_on second (claim second worker);
      turn second;
      int_ "how it stands is asked" 1 (count second "job:status-requested");
      sent_ok (Worker.progress job (progress (`Int 2)));
      bool_ "it is ended by this one" true (finish job).accepted;
      turn second;
      int_ "which then claims" 1 (count second "job:claim"))

(* A worker given to a second client is the second's. *)
let given_to_another () =
  on_a_clock @@ fun ~sw ~clock ->
  let worker = Worker.make everything in
  over ~sw ~clock @@ fun first ->
  let claims = claim first worker in
  let next = reading first claims in
  turn first;
  over ~sw ~clock @@ fun second ->
  read_on second (claim second worker);
  turn second;
  bool_ "the claims it had have ended" true (Promise.await_exn next = None);
  counts "and said nothing of it" (1, 1) (asked first);
  counts "it is the second's" (1, 1) (asked second);
  announce first (waiting "highlighting");
  announce second (waiting "highlighting");
  turn second;
  counts "which alone claims for it" (1, 1) (asked first);
  counts "as it is woken" (1, 2) (asked second)

(* ── A held job commits for itself ─────────────────────────────────────── *)

(* WORKER-CONTRACT § Committing annotations (A1, A4, A5), and L9. A sending
   waits 60 ms, so a commit has 120 in all, and one that failed is sent again
   25 later. *)
let quick_commits : R.Claim_options.t =
  {
    quick_claims with
    job_claim_timeout_ms = None;
    mark_commit_timeout_ms = Some 60;
    mark_commit_again_ms = Some 25;
  }

let holding w =
  offer w (running "job-1");
  let claims = claims ~options:quick_commits w in
  (claims, held w claims)

let commit_channels () =
  strings "the replies of a commit"
    [ "mark:commit-ok"; "mark:commit-failed" ]
    (List.map
       (fun (Bus_registry.Channel channel) -> Bus_registry.name channel)
       Claims.job_commit_channels)

let established_by_the_record w =
  let _, job = holding w in
  fate w "mark:commit" [ Late 50 ];
  (* A job commits on more than one resource: here, on one that is not its
     own. *)
  let committed =
    Fiber.fork_promise ~sw:w.sw (fun () ->
        commit job ~on:"res-new" [ "ann-1"; "ann-2" ])
  in
  wait w 30;
  bool_ "it is not established before the answer" false
    (Promise.is_resolved committed);
  check_sent w "it cites the job" "mark:commit"
    [
      `Assoc
        [
          ("jobId", text "job-1");
          ("attempt", `Int 1);
          ("resourceId", text "res-new");
          ("annotations", `List [ annotated "ann-1"; annotated "ann-2" ]);
        ];
    ];
  bool_ "it is a request" true
    (Option.is_some (List.hd (requested w "mark:commit")).correlation_id);
  sent_ok (Promise.await_exn committed);
  ignore (finish job);
  int_ "it is sent once" 1 (count w "mark:commit")

let commit_of_none w =
  let _, job = holding w in
  sent_ok (commit job []);
  int_ "nothing is sent" 0 (count w "mark:commit")

let commit_refused w =
  let _, job = holding w in
  refuse w "mark:commit" [ json {|{"message":"the record could not append"}|} ];
  (match commit job [ "ann-1" ] with
  | Error { message; code; _ } ->
      string_ "in the record's words"
        "bus.rejected: the record could not append"
        (Error_codes.Request_failure_code.code code ^ ": " ^ message)
  | Ok () -> Alcotest.fail "it was refused");
  wait w 200;
  int_ "it is not sent again" 1 (count w "mark:commit")

let correlations w =
  List.map
    (fun (sent : sent) -> sent.correlation_id)
    (requested w "mark:commit")

let commit_unanswered w =
  let _, job = holding w in
  fate w "mark:commit" [ Lost ];
  let waited, committed =
    timed w (fun () -> commit job ~instrument:(used "a") [ "ann-1"; "ann-2" ])
  in
  sent_ok committed;
  bool_
    (Printf.sprintf "sent again at once: %d" waited)
    true
    (waited >= 60 && waited < 85);
  (match sent w "mark:commit" with
  | [ first; second ] ->
      string_ "the same batch" (written first) (written second)
  | sent -> Alcotest.failf "it was sent %d times" (List.length sent));
  int_ "each a request of its own" 2
    (List.length (List.sort_uniq compare (correlations w)))

let commit_never_answered w =
  let _, job = holding w in
  fate w "mark:commit" [ Lost; Lost ];
  let waited, committed = timed w (fun () -> commit job [ "ann-1" ]) in
  string_ "as its second sending did" "bus.timeout" (fails committed);
  bool_ (Printf.sprintf "after both: %d" waited) true (waited >= 118);
  int_ "it is sent twice" 2 (count w "mark:commit")

(* An answer that cannot be read is no yes, and no refusal either. *)
let commit_unread () =
  List.iter
    (fun (unread, outcome) ->
      run @@ fun w ->
      let _, job = holding w in
      answer w "mark:commit" (List.init unread (fun _ -> `Assoc []));
      let waited, committed = timed w (fun () -> commit job [ "ann-1" ]) in
      bool_ "after the wait between two" true (waited >= 25);
      int_ "it is sent again once" 2 (count w "mark:commit");
      match outcome with
      | None -> sent_ok committed
      | Some code -> string_ "it fails" code (fails committed))
    [ (1, None); (2, Some "error") ]

let commit_followed () =
  let module Code = R.Errors_codes_bus_request_codes_item in
  let codes =
    List.filter_map
      (fun ({ code; wire; _ } : Code.t) ->
        Option.map (fun wire -> (Code.Wire.to_string wire, code)) wire)
      (Protocol_data.errors_codes Protocol_root.root).bus_request.codes
  in
  bool_ "the table has codes" true (codes <> []);
  List.iter
    (fun (stated, code) ->
      run @@ fun w ->
      let _, job = holding w in
      refuse w "mark:commit"
        [ `Assoc [ ("message", text "refused"); ("code", text stated) ] ];
      let committed = commit job [ "ann-1" ] in
      let again =
        match Error_codes.Request_failure_code.of_code code with
        | Some code -> Retry.retryable Follow ~code ()
        | None -> Alcotest.failf "%s is no request's code" code
      in
      if again then sent_ok committed else string_ stated code (fails committed);
      int_ stated (if again then 2 else 1) (count w "mark:commit"))
    codes

let commit_time_over w =
  let _, job = holding w in
  refuse w "mark:commit"
    (List.init 10 (fun _ -> nobody_connected "mark:commit"));
  let waited, committed = timed w (fun () -> commit job [ "ann-1" ]) in
  (* Sent at 0, 25, 50, 75 and 100 of its 120 ms, and over at once then. *)
  string_ "as its last sending did" "bus.peer-unavailable" (fails committed);
  int_ "five times" 5 (count w "mark:commit");
  bool_ (Printf.sprintf "before its time: %d" waited) true (waited < 120)

let commit_waits_what_is_left w =
  let _, job = holding w in
  refuse w "mark:commit" (List.init 3 (fun _ -> nobody_connected "mark:commit"));
  fate w "mark:commit" [ Arrives; Arrives; Arrives; Lost ];
  let waited, committed = timed w (fun () -> commit job [ "ann-1" ]) in
  (* The fourth is sent at 75 of its 120 ms, and is given what is left. *)
  string_ "it is not answered" "bus.timeout" (fails committed);
  int_ "four times" 4 (count w "mark:commit");
  bool_
    (Printf.sprintf "within its time: %d" waited)
    true
    (waited >= 118 && waited < 145)

(* A wait can end late, as on a machine that slept: past the next sending, and
   past the commit's own end. *)
let commit_overslept () =
  Eio_mock.Backend.run @@ fun () ->
  Switch.run @@ fun sw ->
  let mono = Eio_mock.Clock.Mono.make () in
  let clock =
    Clock.make ~monotonic:mono ~wall:(Eio_mock.Clock.make ())
      ~jitter:(Random.State.make [| 1 |])
  in
  let pass milliseconds =
    Eio_mock.Clock.Mono.set_time mono
      (Option.get
         (Mtime.add_span
            (Clock.monotonic_now clock)
            Mtime.Span.(milliseconds * ms)));
    for _ = 1 to 100 do
      Fiber.yield ()
    done
  in
  Fiber.both
    (fun () ->
      over ~sw ~clock @@ fun w ->
      let _, job = holding w in
      refuse w "mark:commit"
        (List.init 2 (fun _ -> nobody_connected "mark:commit"));
      string_ "as its last sending did" "bus.peer-unavailable"
        (fails (commit job [ "ann-1" ]));
      int_ "it is not sent again" 1 (count w "mark:commit"))
    (fun () ->
      (* The world is let run once, and then the wait is overslept. *)
      pass 1;
      pass 180)

(* L9: what ends the attempt does not wait for its commit, which has failed by
   then, and is not sent again. *)
let commit_ended () =
  let waits =
    [
      ("for an answer", fun w -> fate w "mark:commit" [ Lost ]);
      ( "between two sendings",
        fun w -> refuse w "mark:commit" [ nobody_connected "mark:commit" ] );
    ]
  and ends =
    [
      ("its completion", fun _ job -> ignore (finish job));
      ( "its failure",
        fun _ job -> ignore (answered (Worker.fail job ~error:"no")) );
      ("its release", fun _ job -> ignore (answered (Worker.release job)));
      ("a stop", fun claims _ -> Claims.stop claims);
    ]
  in
  List.iter
    (fun (where, meet) ->
      List.iter
        (fun (what, end_) ->
          run @@ fun w ->
          let claims, job = holding w in
          meet w;
          let committed =
            Fiber.fork_promise ~sw:w.sw (fun () ->
                timed w (fun () -> commit job [ "ann-1" ]))
          in
          wait w 10;
          end_ claims job;
          let waited, committed = Promise.await_exn committed in
          let which = Printf.sprintf "ended by %s, waiting %s" what where in
          string_ which "bus.closed" (fails committed);
          bool_ (which ^ ": at once") true (waited < 20);
          wait w 200;
          int_ (which ^ ": not sent again") 1 (count w "mark:commit");
          int_ (which ^ ": one end") 1 (count w "job:settle"))
        ends)
    waits

let commit_abandoned () =
  List.iter
    (fun meet ->
      run @@ fun w ->
      let _, job = holding w in
      meet w;
      Fiber.first
        (fun () -> ignore (commit job [ "ann-1" ]))
        (fun () -> wait w 10);
      wait w 200;
      int_ "it is not sent again" 1 (count w "mark:commit");
      int_ "the job is still held" 0 (count w "job:settle");
      bool_ "and can be ended" true (finish job).accepted)
    [
      (fun w -> fate w "mark:commit" [ Lost ]);
      (fun w -> refuse w "mark:commit" [ nobody_connected "mark:commit" ]);
    ]

(* A worker that never commits names nothing more, and claims as any other. *)
let commit_unnamed w =
  let _, job = holding w in
  string_ "no reply could arrive" "bus.unsubscribed"
    (fails (commit job [ "ann-1" ]));
  int_ "nothing is sent" 0 (count w "mark:commit")

(* ── Vitals and the stall rule ─────────────────────────────────────────── *)

let vitals w =
  offer w (running "job-1");
  let claims = claims w in
  let vitals () = Claims.vitals claims in
  bool_ "nothing has happened" true
    (vitals ()
    = {
        last_queued_event_at = None;
        last_claim_at = None;
        last_finished_at = None;
        last_activity_at = None;
        active_job = None;
        jobs_completed = 0;
      });
  let job = held w claims in
  let holding = vitals () in
  (match Option.map R.Worker_active_job.of_model holding.active_job with
  | Some { job_id = "job-1"; type_ = Mark; since } ->
      Alcotest.(check (option string))
        "it is held since its claim" (Some since) holding.last_claim_at;
      bool_ "a date-time to the millisecond" true
        (String.length since = String.length "2026-01-01T00:00:00.000Z"
        && since.[String.length since - 1] = 'Z')
  | _ -> Alcotest.fail "the job is held");
  Alcotest.(check (option string))
    "the claim was activity" holding.last_claim_at holding.last_activity_at;
  bool_ "nothing more yet" true
    (holding.last_queued_event_at = None && holding.last_finished_at = None);
  (* Every announcement of a job that waits is stamped, and no other is. *)
  announce w (now 3 (`Assoc []));
  turn w;
  bool_ "no job that runs" true ((vitals ()).last_queued_event_at = None);
  announce w (waiting "highlighting");
  turn w;
  bool_ "one that waits" true ((vitals ()).last_queued_event_at <> None);
  ignore (finish job);
  let over = vitals () in
  bool_ "it is over, and counted" true
    (over.active_job = None && over.jobs_completed = 1
    && over.last_finished_at <> None);
  turn w;
  offer w (running "job-2");
  announce w (waiting "highlighting");
  ignore (answered (Worker.fail (held w claims) ~error:"kaboom"));
  int_ "a failure is no completion" 1 (vitals ()).jobs_completed

let quick_stalls : R.Claim_options.t =
  {
    quick_claims with
    job_claim_timeout_ms = None;
    held_job_stall_ms = Some 400;
    held_job_stall_check_ms = Some 100;
  }

(* Each stall said from now on, and whether they have ended. *)
let stalls claims =
  let said = ref [] and closed = ref false in
  let _release : unit -> unit =
    Claims.stalled claims
      ~on_value:(fun stall -> said := !said @ [ stall ])
      ~on_close:(fun () -> closed := true)
  in
  fun () ->
    bool_ "they end with the claims" true !closed;
    !said

let stalled_jobs =
  List.map (fun (stall : R.Held_job_stall.t) ->
      Identifiers.Job_id.to_string stall.job_id)

let hold_silent w claims =
  let job = held w claims in
  wait w 600;
  ignore (finish job)

let stalled w =
  List.iter (fun id -> offer w (running id)) [ "job-1"; "job-2"; "job-3" ];
  let claims = claims ~options:quick_stalls w in
  let said = stalls claims in
  (* Each shows for a second that it is worked on, well past the threshold. *)
  List.iter
    (fun work ->
      let job = held w claims in
      for step = 1 to 10 do
        wait w 100;
        sent_ok (work job step)
      done;
      ignore (finish job))
    [
      (fun job step -> Worker.progress job (progress (`Int step)));
      (fun job step -> commit job [ "ann-" ^ string_of_int step ]);
    ];
  hold_silent w claims;
  Claims.stop claims;
  match said () with
  | [ stall ] ->
      strings "the one that said nothing" [ "job-3" ] (stalled_jobs [ stall ]);
      bool_ "is a mark job" true (stall.job_type = Mark);
      bool_ "silent for longer" true (stall.silent_for_ms > 400);
      int_ "than the threshold" 400 stall.threshold_ms
  | stalls -> strings "one is stalled, once" [ "job-3" ] (stalled_jobs stalls)

let never_stalled w =
  let claims = claims ~options:quick_stalls w in
  let said = stalls claims in
  let next = reading w claims in
  (* Idle, and then with an end that waits for its answer. *)
  wait w 5000;
  offer w (running "job-1");
  announce w (waiting "highlighting");
  let job = read next in
  fate w "job:settle" [ Lost ];
  ignore (finish job);
  Claims.stop claims;
  strings "neither is a stall" [] (stalled_jobs (said ()))

let kept_for_the_first w =
  let kept = Client_timing.errors_kept_for_first_reader_count in
  let beyond = 5 in
  let ids = List.init (kept + beyond + 1) (fun n -> "job-" ^ string_of_int n) in
  List.iter (fun id -> offer w (running id)) ids;
  let claims = claims ~options:quick_stalls w in
  (* Each is stalled while nobody reads the stalls. *)
  for _ = 1 to kept + beyond do
    hold_silent w claims
  done;
  let first = stalls claims in
  let later = stalls claims in
  hold_silent w claims;
  Claims.stop claims;
  strings "the first hears the latest before it"
    (List.filteri (fun at _ -> at >= beyond) ids)
    (stalled_jobs (first ()));
  strings "a later one what follows"
    [ List.nth ids (kept + beyond) ]
    (stalled_jobs (later ()));
  strings "one after the end nothing" [] (stalled_jobs (stalls claims ()))

let refusals_kept_for_the_first w =
  let kept = Client_timing.errors_kept_for_first_reader_count in
  let beyond = 5 in
  let claims = claims w in
  let refusal n = `Assoc [ ("message", text ("refusal " ^ string_of_int n)) ] in
  refuse w "job:claim" (List.init (kept + beyond) refusal);
  read_on w claims;
  turn w;
  for _ = 2 to kept + beyond do
    announce w (waiting "highlighting");
    turn w
  done;
  let messages said =
    List.map (fun (refusal : R.Claim_refusal.t) -> refusal.message) (said ())
  in
  let first = refusals claims in
  let later = refusals claims in
  refuse w "job:claim" [ refusal (kept + beyond) ];
  announce w (waiting "highlighting");
  turn w;
  strings "the first hears the latest before it"
    (List.init (kept + 1) (fun n -> "refusal " ^ string_of_int (n + beyond)))
    (messages first);
  strings "a later one what follows"
    [ "refusal " ^ string_of_int (kept + beyond) ]
    (messages later)

(* ── Each job has a trace of its own (WORKER-CONTRACT T1) ──────────────── *)

let reply_trace = "0af7651916cd43dd8448eb211c80319c"

let arrived_in =
  ( Bus_registry.trace_field,
    `Assoc
      [
        ("traceparent", text ("00-" ^ reply_trace ^ "-b7ad6b7169203331-01"));
        ("tracestate", text "vendor=value");
      ] )

(* Answers the last claim by hand with [job], in the trace above: the queue's
   own answer was lost. *)
let answer_the_claim w job =
  let claim = List.hd (List.rev (requested w "job:claim")) in
  let job =
    with_ (`Assoc [ ("worker", J.member "worker" claim.payload) ]) job
  in
  w.held <- [ job ];
  Testing.deliver w.gateway ?correlation_id:claim.correlation_id "job:claimed"
    (`Assoc [ arrived_in; ("response", `Assoc [ ("job", job) ]) ])

(* The job of a reply that arrived in the trace above. *)
let held_in_a_trace ?sw w claims job =
  fate w "job:claim" [ Lost ];
  let next =
    Fiber.fork_promise ~sw:w.sw (fun () ->
        Claims.next ~sw:(Option.value sw ~default:w.sw) claims)
  in
  turn w;
  answer_the_claim w job;
  read next

let trace_of job = trace_id (Worker.trace job)

(* With no tracer installed nothing the client sends has a trace, but what is
   of a job, whatever trace its reply arrived in. *)
let traces_untraced w =
  let claims = claims w in
  let first = held_in_a_trace w claims (running "job-1") in
  string_ "the trace its reply arrived in" reply_trace (trace_of first);
  Alcotest.(check (option string))
    "with its state" (Some "vendor=value") (Worker.trace first).tracestate;
  List.iter (fun id -> offer w (running id)) [ "job-2"; "job-3" ];
  ignore (finish first);
  let second = held w claims in
  let traceparent = (Worker.trace second).traceparent in
  (match String.split_on_char '-' traceparent with
  | [ "00"; trace; span; "00" ] ->
      Alcotest.(check (list int))
        "a trace and a span of it, unsampled" [ 32; 16 ]
        [ String.length trace; String.length span ]
  | _ -> Alcotest.failf "%s is no unsampled traceparent" traceparent);
  ignore (finish second);
  let third = held w claims in
  ignore (finish third);
  let own = List.map trace_of [ first; second; third ] in
  int_ "each job's own" 3 (List.length (List.sort_uniq compare own));
  traces "each is ended in its own" (List.map Option.some own)
    (made_in w "job:settle");
  traces "no claim is in any" [ None; None; None ]
    (List.filteri (fun at _ -> at < 3) (made_in w "job:claim"));
  traces "nor a list" [ None ] (made_in w "job:register-workers")

(* What the SDK says of a job by itself is said in the job's trace. *)
let said_by_itself () =
  let settled_in w =
    turn w;
    made_in w "job:settle"
  in
  ( run @@ fun w ->
    fate w "job:claim" [ Lost ];
    let claims = claims w in
    let next = reading w claims in
    turn w;
    offer w (running "job-2");
    answer_the_claim w
      (running "job-1"
         ~params:(json {|{"motivation":"highlighting","density":"many"}|}));
    let job = read next in
    traces "a job of the wrong params is failed in it" [ Some reply_trace ]
      (settled_in w);
    ignore (finish job) );
  ( run @@ fun w ->
    let claims = claims w in
    let _job = held_in_a_trace w claims (running "job-1") in
    Claims.stop claims;
    traces "a job is given back in it at a stop" [ Some reply_trace ]
      (settled_in w) );
  ( run @@ fun w ->
    Switch.run (fun sw ->
        ignore (held_in_a_trace ~sw w (claims w) (running "job-1")));
    traces "a job let go of is failed in it" [ Some reply_trace ] (settled_in w)
  );
  run @@ fun w ->
  let job = held_in_a_trace w (claims w) (running "job-1") in
  refused_announcement w;
  turn w;
  traces "how it stands is asked in it" [ Some reply_trace ]
    (made_in w "job:status-requested");
  ignore (finish job)

let of_the_job =
  [ "job:report-progress"; "job:checkpoint"; "mark:commit"; "job:settle" ]

(* A job says all it can, from code that [around] runs. *)
let says_everything w around =
  let _, job = holding w in
  around job (fun () ->
      sent_ok (Worker.progress job (progress (`Int 50)));
      sent_ok (Worker.checkpoint job person);
      sent_ok (commit job [ "ann-1" ]);
      ignore (finish job));
  turn w;
  job

let sent_under w =
  List.map
    (fun channel ->
      match requested w channel with
      | [ { trace = Some trace; _ } ] -> trace.traceparent
      | _ -> Alcotest.failf "%s was not sent once, in a trace" channel)
    of_the_job

(* Code in a span of the job's trace, as a worker's code for the job is. *)
let in_a_span_of job f =
  Otel.Trace_provider.with_
    ~parent_ctx:
      (Otel.Span_ctx.of_w3c_trace_context_exn
         (Bytes.of_string (Worker.trace job).traceparent))
    "job:mark" f

let sent_as_stated w job =
  strings "each is sent in the job's trace, as it states it"
    (List.map (fun _ -> (Worker.trace job).traceparent) of_the_job)
    (sent_under w)

let sent_from_no_trace w =
  sent_as_stated w (says_everything w (fun _ work -> work ()))

let sent_from_elsewhere () =
  Recorded_tracer.with_tracer Otel.Trace_sampler.always_on @@ fun _ ->
  run @@ fun w ->
  sent_as_stated w
    (says_everything w (fun _ work ->
         Otel.Trace_provider.with_ "elsewhere" (fun _ -> work ())))

(* A span of the job's own trace is kept: each message is sent in a span of its
   own, recorded, whose parent is that span. *)
let sent_from_its_own_span () =
  Recorded_tracer.with_tracer Otel.Trace_sampler.always_on @@ fun recorded ->
  run @@ fun w ->
  let worker = ref "" in
  let job =
    says_everything w (fun job work ->
        in_a_span_of job (fun span ->
            worker := Otel.Span_id.to_hex (Otel.Span.id span);
            work ()))
  in
  let parent_of traceparent =
    List.find_map
      (fun span ->
        if
          String.starts_with ~prefix:(Recorded_tracer.trace_of span) traceparent
          && Otel.Proto.Trace.span_has_parent_span_id span
        then
          Some
            Otel.(
              Span_id.to_hex
                (Span_id.of_bytes Proto.Trace.(span.parent_span_id)))
        else None)
      (recorded ())
  in
  traces "each is in a child of the worker's span"
    (List.map (fun _ -> Some !worker) of_the_job)
    (List.map parent_of (sent_under w));
  traces "and in the job's trace"
    (List.map (fun _ -> Some (trace_of job)) of_the_job)
    (List.concat_map (made_in w) of_the_job)

(* A span of the job's trace that the sampler dropped is still the span its
   messages are sent in, unsampled. One begun with no tracer installed gives
   way to the trace as the job states it. *)
let sent_unrecorded () =
  ( Recorded_tracer.with_tracer Otel.Trace_sampler.always_off @@ fun _ ->
    run @@ fun w ->
    let job =
      says_everything w (fun job work -> in_a_span_of job (fun _ -> work ()))
    in
    List.iter
      (fun traceparent ->
        match String.split_on_char '-' traceparent with
        | [ _; trace; _; flags ] ->
            strings "in the job's trace, unsampled"
              [ trace_of job; "00" ]
              [ trace; flags ]
        | _ -> Alcotest.failf "%s is no traceparent" traceparent)
      (sent_under w) );
  run @@ fun w ->
  sent_as_stated w
    (says_everything w (fun job work -> in_a_span_of job (fun _ -> work ())))

(* With a tracer installed, a job whose reply arrived in no trace is of that of
   the span its reply was read in, the root of a trace of its own, and
   unsampled where the sampler dropped it. *)
let traces_of_a_tracer () =
  let first_and_second w =
    List.iter (fun id -> offer w (running id)) [ "job-1"; "job-2" ];
    let claims = claims w in
    let first = held w claims in
    ignore (finish first);
    let second = held w claims in
    ignore (finish second);
    turn w;
    [ first; second ]
  in
  let is_sampled job =
    int_of_string ("0x" ^ String.sub (Worker.trace job).traceparent 53 2) land 1
    = 1
  in
  ( Recorded_tracer.with_tracer Otel.Trace_sampler.always_on @@ fun recorded ->
    Otel.Trace_provider.with_ "the worker's own" @@ fun open_ ->
    run @@ fun w ->
    let jobs = first_and_second w in
    let arrivals =
      List.filter
        (fun span -> Otel.Proto.Trace.(span.name) = "bus.recv:job:claimed")
        (recorded ())
    in
    strings "each is that of its reply's span"
      (List.map Recorded_tracer.trace_of arrivals)
      (List.map
         (fun job -> String.sub (Worker.trace job).traceparent 0 52)
         jobs);
    bool_ "and is sampled as it is" true (List.for_all is_sampled jobs);
    bool_ "which has no parent" false
      (List.exists Otel.Proto.Trace.span_has_parent_span_id arrivals);
    let id span = Otel.Trace_id.to_hex (Otel.Span.trace_id span) in
    let asked =
      List.map Option.get
        (made_in w "job:claim" @ made_in w "job:register-workers")
    in
    let every = (id open_ :: List.map trace_of jobs) @ asked in
    int_ "each claim and each list is in one of its own, and in no other"
      (List.length every)
      (List.length (List.sort_uniq compare every)) );
  Recorded_tracer.with_tracer Otel.Trace_sampler.always_off @@ fun recorded ->
  run @@ fun w ->
  List.iter
    (fun job ->
      bool_ "one the sampler dropped is unsampled" false (is_sampled job))
    (first_and_second w);
  int_ "and nothing of it is recorded" 0 (List.length (recorded ()))

(* ── The worker suite's own jobs ───────────────────────────────────────── *)

(* The jobs of the cases whose worker does one of each kind to its end, run as
   a worker's driver runs them: a held job is described by its params as its
   verb's schema reads them, without the resource the queue adds
   (WORKER-CONTRACT R3), and says on the wire what the case states. *)
let as_its_case_states name w =
  let names =
    [
      ("r1", "res-1");
      ("client", "did:web:kb.example:users:u");
      ("worker", "a-worker");
    ]
  in
  let rec resolved : Yojson.Safe.t -> Yojson.Safe.t = function
    | `Assoc [ ("$var", `String name) ] -> (
        match List.assoc_opt name names with
        | Some value -> text value
        | None -> Alcotest.failf "$%s is bound by nothing" name)
    | `Assoc members ->
        `Assoc (List.map (fun (key, value) -> (key, resolved value)) members)
    | `List items -> `List (List.map resolved items)
    | value -> value
  in
  let case =
    List.find
      (fun (case : Protocol_data.corpus_case) -> case.name = name)
      (Protocol_data.worker_suite Protocol_root.root)
  in
  let steps = J.to_list (J.member "steps" case.json) in
  let hands_over step =
    J.member "backend" step = text "emit"
    && J.member "channel" (J.member "with" step) = text "job:claimed"
  in
  List.iter
    (fun step ->
      if hands_over step then
        Queue.add
          (J.member "with" step |> J.member "payload" |> J.member "response"
         |> resolved)
          w.offered)
    steps;
  let claims_ref = ref None and job = ref None and expected = ref [] in
  let its_job () =
    match !job with
    | Some job -> job
    | None -> Alcotest.failf "%s holds no job" name
  in
  let instrument with_ =
    match J.member "instrument" with_ with
    | `Null -> None
    | used ->
        Some
          (List.map
             (decoded Models.instrument R.Instrument.of_model)
             (J.to_list used))
  in
  List.iter
    (fun step ->
      let given = J.member "with" step in
      (match (J.member "driver" step, J.member "backend" step) with
      | `String "claim", _ ->
          let accepts =
            List.map filter (J.to_list (resolved (J.member "accepts" given)))
          in
          claims_ref := Some (claims ~accepts w)
      | _ when hands_over step -> job := Some (held w (Option.get !claims_ref))
      | `String "progress", _ ->
          sent_ok
            (Worker.progress (its_job ())
               (decoded Models.job_progress R.Job_progress.of_model
                  (resolved given)))
      | `String "checkpoint", _ ->
          sent_ok (Worker.checkpoint (its_job ()) (checkpoint (resolved given)))
      | `String "complete", _ ->
          let result = J.member "result" given in
          let instrument = instrument given in
          let reply =
            match Worker.job_type (its_job ()) with
            | Mark ->
                Worker.Mark.complete (its_job ()) ?instrument
                  (decoded Models.mark_job_result R.Mark_job_result.of_model
                     result)
            | Yield ->
                Worker.Yield.complete (its_job ()) ?instrument
                  (decoded Models.yield_job_result R.Yield_job_result.of_model
                     result)
          in
          bool_ "it is accepted" true (answered reply).accepted
      | `String "fail", _ ->
          let failure =
            match R.Job_failure.of_json (without [ "error" ] given) with
            | Ok failure -> failure
            | Error fault -> Alcotest.failf "a failure's %s" fault.member
          in
          let reply =
            Worker.fail (its_job ()) ~failure ?instrument:(instrument given)
              ~error:(J.to_string (J.member "error" given))
          in
          bool_ "it is accepted" true (answered reply).accepted
      | _ -> ());
      (match J.member "claimed" step with
      | `Null -> ()
      | claimed ->
          let description =
            match Worker.description (its_job ()) with
            | Mark params -> as_json R.Mark_job_params.to_json params
            | Yield params -> as_json R.Yield_job_params.to_json params
          in
          string_
            (name ^ ": its description")
            (written (resolved (J.member "description" claimed)))
            (written description));
      match J.member "body" step with
      | `Assoc _ as body
        when List.mem (J.member "channel" body)
               (List.map text
                  [ "job:report-progress"; "job:checkpoint"; "job:settle" ]) ->
          expected :=
            !expected
            @ [
                J.to_string (J.member "channel" body)
                ^ " "
                ^ written (resolved (J.member "payload" body));
              ]
      | _ -> ())
    steps;
  bool_ (name ^ " says how its job goes and ends") true (!expected <> []);
  strings (name ^ ": what it says") !expected
    (List.filter_map
       (fun (sent : sent) ->
         if
           List.mem sent.channel
             [ "job:report-progress"; "job:checkpoint"; "job:settle" ]
         then Some (sent.channel ^ " " ^ written sent.payload)
         else None)
       (log w));
  Claims.stop (Option.get !claims_ref)

let () =
  let case name check = Alcotest.test_case name `Quick check in
  let in_a_world name check = case name (fun () -> run check) in
  Alcotest.run "A worker's claims"
    [
      ( "who works here, and claiming",
        [
          in_a_world "says nothing until its claims are read"
            says_nothing_unread;
          in_a_world "a worker is listed as it is, and claims by its id"
            listed_as_it_is;
          in_a_world "a client's workers are one list" one_list;
          in_a_world "an engine's limits are said when known and when changed"
            limits_said;
          in_a_world "what an earlier run left is ended first" left_behind;
          case "waits for the stream to open" (fun () ->
              run ~accepting:false waits_for_the_stream);
          in_a_world "claims again after each end, however it ended"
            claims_again;
          in_a_world "an end not accepted is an answer, and no completion"
            too_late;
          in_a_world "a job it takes wakes it, and no other does"
            woken_by_its_own;
          in_a_world "an announcement while it holds a job wakes nothing"
            quiet_while_held;
          in_a_world "announcements while it claims earn one more claim"
            (one_more (fun w -> announce w (waiting "highlighting")));
          in_a_world "refused announcements while it claims earn one more claim"
            (one_more refused_announcement);
          in_a_world "a refused announcement is heard, and wakes it"
            refused_announcement_wakes;
          in_a_world "the list is said again when the stream opens again"
            listed_again;
          in_a_world "a refusal has its code, and nothing pending is none"
            refused_with_its_code;
          in_a_world "a queue that does not know it is told again, once"
            not_registered;
          case "a reply that names no job is refused and never held"
            unreadable_replies;
          in_a_world "a claim nobody answers is reported and made again"
            given_up;
          case "a stream that does not name what claiming reads"
            unnamed_channels;
          in_a_world "refusals are kept for their first reader"
            refusals_kept_for_the_first;
        ] );
      ( "the held job",
        [
          in_a_world "says what it does by its job and its attempt"
            by_job_and_attempt;
          in_a_world "is held with the context that came beside it"
            context_beside;
          in_a_world "of the wrong params is failed, and never handed out"
            wrong_params;
          in_a_world "says the instrument each call is given, and keeps none"
            instruments;
          in_a_world "says what it reached as it fails or is released"
            what_was_reached;
          in_a_world "cuts an error to the longest its schema allows"
            longest_error;
          in_a_world "says its end until it is answered" said_until_answered;
          case "says an end that was refused once more" refused_end;
          case "is told of a stop, and of its attempt's end" signalled;
          in_a_world "is told of a stop asked for before its claim"
            signalled_from_its_claim;
          in_a_world "is asked for when the stream opens again"
            asks_after_a_drop;
          in_a_world "that the queue has no more is told of it"
            gone_from_the_queue;
          in_a_world "is failed when its switch ends first" let_go_of;
          in_a_world "says nothing more once it was ended" ended_and_let_go_of;
          in_a_world "is ended though its caller waits no longer" caller_gone;
        ] );
      ( "stopping",
        [
          in_a_world "while it holds a job" stops_while_it_holds;
          in_a_world "while it is idle" stops_while_idle;
          in_a_world "before it was read" stops_unread;
          in_a_world "while it claims" stops_while_it_claims;
          in_a_world "as its job ends" stops_as_its_job_ends;
          in_a_world "and nobody answers" stops_unanswered;
        ] );
      ( "from client to client",
        [
          case "an end a closed client could not say" said_by_the_next_client;
          case "a job held as its client closes" held_across_clients;
          case "a worker given to a second client" given_to_another;
        ] );
      ( "committing",
        [
          case "the channels it is answered on" commit_channels;
          in_a_world "is established by the record's answer"
            established_by_the_record;
          in_a_world "a batch of none" commit_of_none;
          in_a_world "that the record refuses" commit_refused;
          in_a_world "that nobody answers is sent again at once"
            commit_unanswered;
          in_a_world "that nobody ever answers" commit_never_answered;
          case "answered with what cannot be read" commit_unread;
          case "is sent again after the codes a follower asks again after"
            commit_followed;
          in_a_world "whose next sending would begin after its time"
            commit_time_over;
          in_a_world "whose last sending is given what is left"
            commit_waits_what_is_left;
          case "whose wait ends after its time" commit_overslept;
          case "ended by what ends the attempt" commit_ended;
          case "abandoned by its caller" commit_abandoned;
          case "on a stream that does not name its channels" (fun () ->
              run ~channels:Claims.job_claim_channels commit_unnamed);
        ] );
      ( "vitals and stalls",
        [
          in_a_world "what it heard, holds and has done" vitals;
          in_a_world "a job that shows no activity is stalled" stalled;
          in_a_world "neither an idle worker nor an end is stalled"
            never_stalled;
          in_a_world "stalls are kept for their first reader" kept_for_the_first;
        ] );
      ( "traces",
        [
          in_a_world "a job has the trace of its reply, or its own"
            traces_untraced;
          case "what is said of a job by itself" said_by_itself;
          in_a_world "sent from code in no trace" sent_from_no_trace;
          case "sent from code in another" sent_from_elsewhere;
          case "sent from a span of its own" sent_from_its_own_span;
          case "sent from a span nothing records" sent_unrecorded;
          case "with a tracer installed" traces_of_a_tracer;
        ] );
      ( "the worker suite's jobs",
        List.map
          (fun name -> in_a_world name (as_its_case_states name))
          [ "lifecycle"; "resource-job"; "text-job"; "fail" ] );
    ]
