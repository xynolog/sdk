(* A client over a gateway whose queue and record a test stands in for.

   What a claim is offered is held by the worker that claimed it until its end
   is said, and each list of a client's workers is answered with what is held.
   The record acknowledges every commit it is given no refusal for. A test says
   what befalls the replies to an operation, in order: each is delivered unless
   it is told otherwise.

   Time is the mock backend's: it passes only when nothing is left to run, so a
   wait takes none of the test's own. *)

open Eio.Std
open Xynolog
module B = Bus_registry
module J = Yojson.Safe.Util

(* What befalls a reply: it is lost, or it is this many milliseconds on its
   way. The queue has acted all the same. *)
type fate = Arrives | Lost | Late of int

(* One emit, as the gateway was sent it. *)
type sent = {
  channel : string;
  payload : Yojson.Safe.t;
  correlation_id : string option;
  trace : Records.Trace_carrier.t option;
}

type t = {
  sw : Switch.t;
  clock : Clock.t;
  client : Client.t;
  gateway : Testing.transport;
  mutable log : sent list;  (** The latest first. *)
  mutable accepting : bool;  (** Whether a stream asked for is opened. *)
  opening : Eio.Condition.t;
  offered : Yojson.Safe.t Queue.t;  (** What the next claims are given. *)
  mutable held : Yojson.Safe.t list;  (** The jobs that run. *)
  over : (string, Yojson.Safe.t) Hashtbl.t;
      (** How each attempt's end was answered, by the job's id. *)
  refusals : (string, Yojson.Safe.t Queue.t) Hashtbl.t;
  answers : (string, Yojson.Safe.t Queue.t) Hashtbl.t;
      (** What an operation is answered with, in place of what the queue or the
          record would say. *)
  fates : (string, fate Queue.t) Hashtbl.t;
}

let json text =
  match Json.read text with
  | Ok value -> value
  | Error why -> Alcotest.failf "%s is no JSON: %s" text why

let text value = `String value

(* [value] with [more] of its members. *)
let with_ more value =
  let more = J.to_assoc more in
  `Assoc
    (List.filter
       (fun (name, _) -> not (List.mem_assoc name more))
       (J.to_assoc value)
    @ more)

let without names value =
  `Assoc
    (List.filter
       (fun (name, _) -> not (List.mem name names))
       (J.to_assoc value))

let next_of table name =
  Option.bind (Hashtbl.find_opt table name) Queue.take_opt

let add_to table name values =
  let queue =
    match Hashtbl.find_opt table name with
    | Some queue -> queue
    | None ->
        let queue = Queue.create () in
        Hashtbl.add table name queue;
        queue
  in
  List.iter (fun value -> Queue.add value queue) values

(* The next requests of [operation] are refused, each with one of
   [failures]. *)
let refuse w operation failures = add_to w.refusals operation failures

(* The next requests of [operation] are answered with each of [responses]. *)
let answer w operation responses = add_to w.answers operation responses
let fate w operation fates = add_to w.fates operation fates

let nobody_connected operation =
  `Assoc
    [
      ("message", text ("nobody answers " ^ operation));
      ("code", text "peer-unavailable");
    ]

let job_id job = J.to_string (J.member "id" (J.member "metadata" job))

(* The job as the queue has it once its attempt has [ending]. *)
let ended job ending =
  let at = text "2026-01-01T00:00:09.000Z" in
  let metadata = J.member "metadata" job in
  let revision = J.to_int (J.member "revision" metadata) in
  let stop = J.member "cancelRequested" job in
  let after =
    job
    |> without [ "heardAt"; "worker"; "cancelRequested" ]
    |> with_
         (`Assoc
            [
              ( "metadata",
                with_ (`Assoc [ ("revision", `Int (revision + 1)) ]) metadata );
            ])
  in
  let over status more =
    after
    |> with_ (`Assoc (("status", text status) :: ("completedAt", at) :: more))
  in
  let stated names =
    List.filter (fun (name, _) -> List.mem name names) (J.to_assoc ending)
  in
  match (J.member "outcome" ending, stop) with
  | `String "completed", _ -> over "complete" (stated [ "result" ])
  | `String "failed", _ -> over "failed" (stated [ "error"; "failureClass" ])
  | _, `Assoc _ -> over "cancelled" [ ("cancelRequested", stop) ]
  | _ ->
      after
      |> without [ "startedAt"; "progress"; "attempt"; "holder" ]
      |> with_
           (`Assoc
              [
                ("status", text "pending");
                ( "lastAttempt",
                  `Assoc
                    [
                      ("attempt", J.member "attempt" job);
                      ("holder", J.member "holder" job);
                      ("endedAt", at);
                    ] );
              ])

let nothing_pending =
  `Assoc
    [
      ("message", text "No pending job matches"); ("code", text "none-pending");
    ]

(* What the queue or the record says to a request, or that nobody answers. *)
let said_to w channel payload =
  let named () =
    let id = J.member "jobId" payload in
    List.find_opt (fun job -> text (job_id job) = id) w.held
  in
  match channel with
  | "job:register-workers" ->
      let shown job =
        `Assoc
          [
            ("jobId", text (job_id job));
            ("worker", J.member "worker" job);
            ("attempt", J.member "attempt" job);
          ]
      in
      Some (`Assoc [ ("held", `List (List.map shown w.held)) ])
  | "job:claim" ->
      Queue.take_opt w.offered
      |> Option.map (fun reply ->
          match J.member "job" reply with
          | `Assoc _ as job ->
              let job =
                with_ (`Assoc [ ("worker", J.member "worker" payload) ]) job
              in
              w.held <- job :: w.held;
              with_ (`Assoc [ ("job", job) ]) reply
          | _ -> reply)
  | "job:settle" ->
      let id = J.to_string (J.member "jobId" payload) in
      Option.iter
        (fun job ->
          w.held <- List.filter (fun held -> held != job) w.held;
          Hashtbl.replace w.over id
            (`Assoc [ ("accepted", `Bool true); ("job", ended job payload) ]))
        (named ());
      (* An end that was answered already is answered alike. *)
      Hashtbl.find_opt w.over id
  | "job:status-requested" -> named ()
  | "mark:commit" ->
      let ids =
        List.map (J.member "id") (J.to_list (J.member "annotations" payload))
      in
      Some
        (`Assoc
           [
             ("persisted", `Int (List.length ids)); ("annotationIds", `List ids);
           ])
  | _ -> None

let reply_to w channel payload =
  match
    List.find_opt
      (fun (B.Operation operation) -> B.name (B.request operation) = channel)
      B.operations
  with
  | None -> None
  | Some (B.Operation operation) -> (
      let failed failure = Some (B.name (B.failure operation), failure) in
      let answered response =
        (B.name (B.result operation), `Assoc [ ("response", response) ])
      in
      match next_of w.refusals channel with
      | Some failure -> failed failure
      | None -> (
          match next_of w.answers channel with
          | Some response -> Some (answered response)
          | None -> (
              match said_to w channel payload with
              | None when channel = "job:claim" -> failed nothing_pending
              | said -> Option.map answered said)))

let wait w milliseconds =
  let until =
    Mtime.add_span (Clock.monotonic_now w.clock) Mtime.Span.(milliseconds * ms)
  in
  Clock.sleep_until w.clock (Option.get until)

(* Lets what is ready to run, run. *)
let turn w = wait w 1

(* How long [f] takes, in milliseconds, and what it gives. *)
let timed w f =
  let began = Clock.monotonic_now w.clock in
  let given = f () in
  let took = Mtime.span began (Clock.monotonic_now w.clock) in
  (int_of_float (Mtime.Span.to_float_ns took /. 1e6), given)

let a_workers_channels = Claims.job_claim_channels @ Claims.job_commit_channels

(* Runs [check] on a client whose stream names [channels]. *)
let over ?(channels = a_workers_channels)
    ?(client_timing = Client_timing.client_defaults) ?(accepting = true) ~sw
    ~clock check =
  let made, make = Promise.create () in
  let respond ~channel payload =
    let w = Promise.await made in
    let reply = reply_to w channel payload in
    match (next_of w.fates channel, reply) with
    | (None | Some Arrives), _ -> reply
    | Some Lost, _ | Some (Late _), None -> None
    | Some (Late milliseconds), Some (channel, payload) ->
        (* The emit being answered is the last that was sent. *)
        let correlation_id = (List.hd w.log).correlation_id in
        Fiber.fork_daemon ~sw (fun () ->
            wait w milliseconds;
            Testing.deliver w.gateway ?correlation_id channel payload;
            `Stop_daemon);
        None
  in
  let gateway = Testing.transport ~sw ~clock ~schedule:[] ~respond in
  let call ~sw ~meth ~path ~query ~headers ~body =
    let w = Promise.await made in
    let body = Eio.Buf_read.(take_all (of_flow ~max_size:max_int body)) in
    if path = "/bus/emit" then
      let emit = json body in
      let trace =
        Option.map
          (fun traceparent : Records.Trace_carrier.t ->
            { traceparent; tracestate = List.assoc_opt "tracestate" headers })
          (List.assoc_opt "traceparent" headers)
      in
      w.log <-
        {
          channel = J.to_string (J.member "channel" emit);
          payload = J.member "payload" emit;
          correlation_id = J.to_string_option (J.member "correlationId" emit);
          trace;
        }
        :: w.log
    else
      while not w.accepting do
        Eio.Condition.await_no_mutex w.opening
      done;
    Testing.call gateway ~sw ~meth ~path ~query ~headers
      ~body:(Eio.Flow.string_source body)
  in
  let session =
    Session.start ~timing:Client_timing.transport_defaults ~sw ~clock
      ~initial_token:(Some "token")
      ~renew:(fun ~holding:_ -> Session.Refused)
      ()
  in
  let serial = ref 0 in
  let client =
    Client.connect ~client_timing
      ~transport_timing:
        { Client_timing.transport_defaults with reconnect_ms = 0 }
      ~sw ~clock ~session ~client_id:"a-client"
      ~key:(fun () ->
        incr serial;
        "asked-" ^ string_of_int !serial)
      ~gateway:Unread_gateway.address ~call ~global:channels ~on_event:ignore ()
  in
  let w =
    {
      sw;
      clock;
      client;
      gateway;
      log = [];
      accepting;
      opening = Eio.Condition.create ();
      offered = Queue.create ();
      held = [];
      over = Hashtbl.create 4;
      refusals = Hashtbl.create 4;
      answers = Hashtbl.create 4;
      fates = Hashtbl.create 4;
    }
  in
  Promise.resolve make w;
  turn w;
  Fun.protect
    ~finally:(fun () ->
      Client.close client;
      Session.close session)
    (fun () -> check w)

(* Runs [check] on a mock's clock. A test that waits for what never comes fails
   once a year of it has passed. *)
let on_a_clock check =
  Eio_mock.Backend.run_full @@ fun env ->
  let clock =
    Clock.make
      ~monotonic:(Eio.Stdenv.mono_clock env)
      ~wall:(Eio.Stdenv.clock env)
      ~jitter:(Random.State.make [| 1 |])
  in
  Fiber.first
    (fun () -> Switch.run @@ fun sw -> check ~sw ~clock)
    (fun () ->
      let year = Mtime.Span.(365 * day) in
      Clock.sleep_until clock
        (Option.get (Mtime.add_span (Clock.monotonic_now clock) year));
      Alcotest.fail "what it waits for never came")

let run ?channels ?client_timing ?accepting check =
  on_a_clock (fun ~sw ~clock ->
      over ?channels ?client_timing ?accepting ~sw ~clock check)

(* ── What was sent ─────────────────────────────────────────────────────── *)

let log w = List.rev w.log

let requested w channel =
  List.filter (fun (sent : sent) -> sent.channel = channel) (log w)

let sent w channel = List.map (fun sent -> sent.payload) (requested w channel)
let count w channel = List.length (requested w channel)
let channels w = List.map (fun (sent : sent) -> sent.channel) (log w)

let trace_id (trace : Records.Trace_carrier.t) =
  List.nth (String.split_on_char '-' trace.traceparent) 1

(* The id of the trace each was sent in on [channel], or none. *)
let made_in w channel =
  List.map (fun sent -> Option.map trace_id sent.trace) (requested w channel)

(* JSON as a test compares it, its members in order of their names. *)
let written value = Yojson.Safe.(to_string (sort value))

let check_sent w what channel expected =
  Alcotest.(check (list string))
    what
    (List.map written expected)
    (List.map written (sent w channel))

(* ── What the gateway says ─────────────────────────────────────────────── *)

let relay w announcement = Testing.deliver w.gateway "job:announce" announcement

(* The queue says how [job] stands, to everyone. *)
let announce w job =
  relay w (`Assoc [ ("jobId", text (job_id job)); ("job", job) ])

(* An announcement that lacks its job's id: the stream refuses it. *)
let refused_announcement w = relay w (`Assoc [])

(* The stream drops, and is not opened again until [reopen]. *)
let drop w =
  w.accepting <- false;
  Testing.disconnect w.gateway

let reopen w =
  w.accepting <- true;
  Eio.Condition.broadcast w.opening

(* A drop that is over at once. *)
let drop_and_reopen w = Testing.disconnect w.gateway
