open Eio.Std
module B = Bus_registry
module R = Records

(* A worker's claims at one client (protocol/contract/WORKER-CONTRACT.md). What
   happens to them is handled in order, one at a time, by one fiber: all that
   is mutable here is that fiber's. Nothing it handles waits: each request, and
   each wait, is a fiber of its own, whose outcome is one more thing that
   happened. *)

(* A request in flight. What it comes to is not handled once it was given
   up. *)
type under_way = { given_up : unit Promise.t * unit Promise.u }

(* A frame of job:announce, or none for one that was refused, which may have
   been of any job. *)
type said = R.Job_announcement.t option

(* The last list of a worker that stops: the attempt that was in hand as it was
   asked for, which may have been ended since, and is let go of then; and the
   job that nobody had taken. *)
type last_list = {
  in_hand : Holding.t option;
  untaken : Worker_record.held option;
}

(* What the claims are among, once they have begun. *)
type begun = { given : Worker_record.given; member : Roster.member }

type t = {
  client : Client_core.t;
  worker : Worker_record.t;
  claim_timeout_ms : int;
  stall_ms : int;
  stall_check_ms : int;
  commit_timeout_ms : int;
  commit_again_ms : int;
  happenings : (unit -> unit) Eio.Stream.t;
  refusals : R.Claim_refusal.t Kept_for_first_reader.t;
  stalls : R.Held_job_stall.t Kept_for_first_reader.t;
  handed : Eio.Condition.t;  (** Told of a job handed out, and of the end. *)
  mutable untaken : Worker_record.held option;
      (** The job that nobody took yet. *)
  mutable begun : begun option;
  over : unit Promise.t * unit Promise.u;
  commits_over : unit Promise.t * unit Promise.u;
  stopping : unit Promise.t * unit Promise.u;
      (** Resolved once the worker was told to stop: an end is said once more,
          and no longer. *)
  ended : unit Promise.t * unit Promise.u;
      (** Resolved with the end of the claims' own requests. *)
  mutable known : bool;
      (** Whether the client's list was ever answered, and [listed] whether it
          is still: a drop takes it back. *)
  mutable listed : bool;
  mutable wants : bool;
      (** Whether an idle moment asked for a claim. While one is in flight it
          earns one more. *)
  mutable claiming : under_way option;
  claim_again : State_task.t;
  mutable unknown : bool;
      (** Whether the client says its list again because the queue did not know
          the worker, and [first_since] whether the claim in flight is the first
          after that. *)
  mutable first_since : bool;
  mutable arrived : (string * said list) list;
      (** Each job handed over by a reply that was delivered during the claim in
          flight, with what was announced of it since, the latest first. The
          reply is delivered beside what follows it on the stream, so an
          announcement of the job may be handled before the claim's answer is.
      *)
  mutable saying : bool;  (** Whether the end of the attempt is being said. *)
  mutable unanswered : bool;
      (** Whether it went unanswered, and is said here no more: it is the
          worker's to say at its next client. *)
  mutable missed : bool;
      (** Whether the job held may have changed unheard since it was last asked
          for. *)
  mutable inquiry : under_way option;
  ask_again : State_task.t;
  last_list_wait : State_task.t;
  mutable last_list : last_list option;
  mutable giving_back : int;
      (** How many attempts that nobody here has are being given back. *)
  mutable finished : bool;
  mutable displaced : bool;
      (** Whether that is because the worker was given to another client. *)
}

let make (client : Client_core.t) ?(options : R.Claim_options.t option) worker =
  let stated read ~otherwise =
    Option.value (Option.bind options read) ~default:otherwise
  in
  {
    client;
    worker;
    claim_timeout_ms =
      stated
        (fun options -> options.job_claim_timeout_ms)
        ~otherwise:Client_timing.job_claim_timeout_ms;
    stall_ms =
      stated
        (fun options -> options.held_job_stall_ms)
        ~otherwise:Client_timing.held_job_stall_ms;
    stall_check_ms =
      stated
        (fun options -> options.held_job_stall_check_ms)
        ~otherwise:Client_timing.held_job_stall_check_ms;
    commit_timeout_ms =
      stated
        (fun options -> options.mark_commit_timeout_ms)
        ~otherwise:Client_timing.mark_commit_timeout_ms;
    commit_again_ms =
      stated
        (fun options -> options.mark_commit_again_ms)
        ~otherwise:Client_timing.mark_commit_again_ms;
    happenings = Eio.Stream.create max_int;
    refusals = Kept_for_first_reader.make ();
    stalls = Kept_for_first_reader.make ();
    handed = Eio.Condition.create ();
    untaken = None;
    begun = None;
    over = Promise.create ();
    commits_over = Promise.create ();
    stopping = Promise.create ();
    ended = Promise.create ();
    known = false;
    listed = false;
    wants = false;
    claiming = None;
    claim_again = State_task.make ();
    unknown = false;
    first_since = false;
    arrived = [];
    saying = false;
    unanswered = false;
    (* What an earlier client missed of a job in hand is not known. *)
    missed = true;
    inquiry = None;
    ask_again = State_task.make ();
    last_list_wait = State_task.make ();
    last_list = None;
    giving_back = 0;
    finished = false;
    displaced = false;
  }

let links t = t.client.links
let roster t = t.client.roster
let refused t = Kept_for_first_reader.read t.refusals
let stalled t = Kept_for_first_reader.read t.stalls
let vitals t = Worker_record.vitals t.worker
let refuse t refusal = Kept_for_first_reader.say t.refusals refusal

(* Has what happened handled, after all that happened before it. After the end
   of the claims it is nothing. *)
let happened t what = Eio.Stream.add t.happenings what

(* Runs [f] for as long as the claims are not over. *)
let in_background t f =
  Fiber.fork_daemon ~sw:(links t).sw (fun () ->
      Fiber.first f (fun () -> Promise.await (fst t.ended));
      `Stop_daemon)

(* Has [what] handled once [delay_ms] has passed, unless [task] is given
   something else to wait for first. *)
let after t task delay_ms what =
  let { Links.clock; sw; _ } = links t in
  let due = State_task.deadline clock delay_ms in
  State_task.replace task ~sw (fun current ->
      Clock.sleep_until clock due;
      happened t (fun () -> if current () then what ()))

let give_up request = Promise.resolve (snd request.given_up) ()

(* Makes a request, whose outcome [settled] handles. *)
let carry_out t request ask settled =
  let given_up = fst request.given_up in
  in_background t (fun () ->
      Fiber.first
        (fun () ->
          let outcome = ask () in
          happened t (fun () ->
              if not (Promise.is_resolved given_up) then settled outcome))
        (fun () -> Promise.await given_up))

(* ── A claim ───────────────────────────────────────────────────────────── *)

(* A claimed job's params read as its job type's schema, without the members
   every job's have (WORKER-CONTRACT R3), or what its end says of the first
   fault. *)
let described job_type (params : R.Job_params.t) =
  let sent = `Assoc params.extra in
  let read schema of_model =
    Models.read schema sent |> Result.map of_model
    |> Result.map_error (fun fault ->
        "the params of a `"
        ^ Enums.Job_type.to_string job_type
        ^ "` job are not `" ^ Models.name schema ^ "`'s: " ^ Refusals.said fault)
  in
  match job_type with
  | Enums.Job_type.Mark ->
      read Models.mark_job_params (fun model ->
          Worker_record.Mark (R.Mark_job_params.of_model model))
  | Yield ->
      read Models.yield_job_params (fun model ->
          Worker_record.Yield (R.Yield_job_params.of_model model))

(* An id or a payload the claim's answer was read with, which is therefore its
   type's. *)
let read_already = function
  | Ok value -> value
  | Error _ -> invalid_arg "a claimed job was read, and does not read"

(* The attempt a claim was answered with, in the trace its answer arrived in,
   or, when it arrived in none, one of its own, begun here (WORKER-CONTRACT
   T1). What a job that makes a resource is to make it from stands beside the
   job, and is held with the rest of its params (R1). *)
let handed_over ({ job; context } : R.Job_claim_reply.t) arrived_in =
  let { R.Job_running.metadata; params; attempt; cancel_requested; _ } = job in
  let params =
    match context with
    | None -> params
    | Some context ->
        {
          params with
          extra =
            List.remove_assoc "context" params.extra
            @ [ ("context", R.Gathered_context.to_json context) ];
        }
  in
  ( params,
    {
      Holding.record =
        {
          job_id = read_already (Identifiers.Job_id.of_string metadata.id);
          job_type = metadata.type_;
          resource_id =
            read_already (Identifiers.Resource_id.of_string params.resource_id);
          params = read_already (R.Job_params.to_model params);
          attempt;
          (* Both appear on the job once an attempt has checkpointed. Absent,
             each is none. *)
          completed_units = Option.value metadata.completed_units ~default:[];
          unit_cursors =
            Option.value metadata.unit_cursors ~default:[]
            |> List.map (fun (unit, cursor) ->
                (unit, read_already (R.Unit_cursor.to_model cursor)));
          retry_count = metadata.retry_count;
          max_retries = metadata.max_retries;
        };
      trace =
        (match arrived_in with Some trace -> trace | None -> Traced.fresh ());
      cancelled = State_value.make (Option.is_some cancel_requested);
      over = Promise.create ();
      revision = metadata.revision;
      ending = None;
      stall_reported = false;
      held_on = Eio.Switch.null_hook;
    } )

let follow t (holding : Holding.t) (said : said) =
  if not (Holding.settled holding) then
    match said with
    | None -> t.missed <- true
    | Some { job = None; _ } -> Holding.signal holding
    | Some { job = Some job; _ } -> Holding.stands holding job

let claimed t reply arrived_in =
  let params, holding = handed_over reply arrived_in in
  let job_id = reply.job.metadata.id in
  (* What was said of the job while the stream was down is not known. *)
  t.missed <- not t.listed;
  Worker_record.hold t.worker (links t).clock holding;
  List.assoc_opt job_id t.arrived
  |> Option.iter (fun since -> List.iter (follow t holding) (List.rev since));
  t.arrived <- [];
  match described holding.record.job_type params with
  | Ok description ->
      t.untaken <- Some { worker = t.worker; holding; description };
      Eio.Condition.broadcast t.handed
  | Error error ->
      (* Params that are wrong are wrong at every attempt. *)
      let failure =
        {
          R.Job_failure.failure_class = Some Deterministic;
          completed_units = None;
          unit_cursors = None;
        }
      in
      ignore (Holding.fail_for ~failure holding error)

let not_claimed t (failure : Request_failure.t) =
  match failure.code with
  | `Bus_request Error_codes.Bus_request.None_pending -> ()
  | `Bus_request Not_registered when not t.first_since ->
      t.unknown <- true;
      t.listed <- false;
      Roster.ask (roster t)
  | _ ->
      if Roster.follows failure then
        after t t.claim_again (links t).timing.job_ask_again_ms (fun () ->
            t.wants <- true);
      refuse t (Roster.refusal failure)

(* A claim names its worker, never a job, and is made in no trace. A reply that
   does not read as a claimed job is refused and never run (WORKER-CONTRACT
   C9): one that lacks a member its schema requires, a job id, an attempt or
   params among them. *)
let claim t =
  let operation = B.Operations.job_claim in
  let request = { given_up = Promise.create () } in
  t.claiming <- Some request;
  t.wants <- false;
  State_task.cancel t.claim_again;
  t.first_since <- t.unknown;
  t.unknown <- false;
  t.arrived <- [];
  carry_out t request
    (fun () ->
      Result.bind
        (Links.request (links t) ~timeout_ms:t.claim_timeout_ms operation
           (Links.held (B.request operation)
              (R.Job_claim_command.to_json
                 {
                   field_user_id = None;
                   instrument = None;
                   worker = t.worker.id;
                 })))
        (fun (reply, trace) ->
          Links.read Models.job_claimed_result
            (fun model ->
              ((R.Job_claimed_result.of_model model).response, trace))
            reply))
    (fun answer ->
      t.claiming <- None;
      match answer with
      | Ok (reply, trace) -> claimed t reply trace
      | Error failure -> not_claimed t failure)

(* ── The attempt in hand ───────────────────────────────────────────────── *)

let say t (holding : Holding.t) (said : Ending.t) =
  t.saying <- true;
  in_background t (fun () ->
      let answer =
        Ending.say said (links t) ~timeout_ms:t.claim_timeout_ms
          ~stopping:(fst t.stopping)
      in
      happened t (fun () ->
          t.saying <- false;
          match answer with
          | None -> t.unanswered <- true
          | Some answer ->
              let completed =
                said.completes
                &&
                match answer with
                | Ok reply -> reply.accepted
                | Error _ -> false
              in
              Worker_record.finished t.worker (links t).clock ~completed;
              Holding.answered holding answer;
              t.wants <- true))

(* Asks how the job held stands, in its trace, as every message of the job is
   (WORKER-CONTRACT T1). *)
let inquire t (holding : Holding.t) =
  let operation = B.Operations.job_status_requested in
  let { Ending.job_id; _ } = Holding.attempt holding in
  let request = { given_up = Promise.create () } in
  t.inquiry <- Some request;
  t.missed <- false;
  State_task.cancel t.ask_again;
  carry_out t request
    (fun () ->
      Result.bind
        (Links.request (links t) ~trace:(Http_wire.Held holding.trace) operation
           (Links.held (B.request operation)
              (R.Job_status_request.to_json { job_id })))
        (fun (reply, _) ->
          Links.read Models.job_status_result
            (fun model -> (R.Job_status_result.of_model model).response)
            reply))
    (fun answer ->
      t.inquiry <- None;
      match answer with
      | Ok job -> Holding.stands holding job
      | Error { code = `Bus_request Error_codes.Bus_request.Not_found; _ } ->
          Holding.signal holding
      | Error failure ->
          if Roster.follows failure then
            after t t.ask_again (links t).timing.job_ask_again_ms (fun () ->
                t.missed <- true))

(* Asks nothing more of a job that was ended. *)
let ask_no_more t =
  State_task.cancel t.ask_again;
  Option.iter give_up t.inquiry;
  t.inquiry <- None

(* ── What is announced ─────────────────────────────────────────────────── *)

(* A job as a filter states one, of what an announcement says of it. *)
let as_filtered (metadata : R.Job_metadata.t) params =
  `Assoc
    [
      ("jobType", `String (Enums.Job_type.to_string metadata.type_));
      ( "params",
        Yojson.Safe.from_string
          (Yojson.Raw.to_string (R.Job_params.to_json params)) );
    ]

(* An announcement wakes an idle worker when it is of a job that waits and that
   the worker takes, or of one it is said to hold and does not. One that was
   refused was received all the same, and may have been of any job. *)
let announced t (said : said) =
  let is_of job_id =
    match said with None -> true | Some said -> said.job_id = job_id
  in
  (match said with
  | None | Some { job = Some (JobPending _); _ } ->
      Worker_record.queued t.worker (links t).clock
  | Some _ -> ());
  match t.worker.holding with
  | Some holding ->
      if is_of (Holding.attempt holding).job_id then follow t holding said
  | None -> (
      t.arrived <-
        List.map
          (fun (job_id, since) ->
            (job_id, if is_of job_id then said :: since else since))
          t.arrived;
      match said with
      | None -> t.wants <- true
      | Some { job = Some (JobPending { metadata; params; _ }); _ } ->
          if Worker_record.takes t.worker (as_filtered metadata params) then
            t.wants <- true
      | Some { job = Some (JobRunning { worker = Some worker; _ }); _ }
        when worker = t.worker.id ->
          (* The answer to its claim was lost. *)
          t.wants <- true
      | Some _ -> ())

(* A reply that hands a job over. Every worker's reach a stream that names
   their channel, and a job is claimed by one. *)
let arrives t (reply : R.Job_claimed_result.t) =
  if Option.is_some t.claiming then
    t.arrived <- (reply.response.job.metadata.id, []) :: t.arrived

(* Hears what the stream delivers, on the fiber that delivers it, which waits
   for nothing here. *)
let hear t frame =
  let read descriptor of_model payload =
    of_model (read_already (Models.read descriptor (B.json payload)))
  in
  match Wire_stream.normalized frame with
  | Ok (Wire_stream.Frame { route; payload = Ok payload; _ }) ->
      if route.channel = B.name B.Channels.job_announce then
        let said =
          read Models.job_announcement R.Job_announcement.of_model payload
        in
        happened t (fun () -> announced t (Some said))
      else if route.channel = B.name B.Channels.job_claimed then
        let reply =
          read Models.job_claimed_result R.Job_claimed_result.of_model payload
        in
        happened t (fun () -> arrives t reply)
  | Error (Wire_stream.Refused { channel; _ })
    when channel = B.name B.Channels.job_announce ->
      happened t (fun () -> announced t None)
  | _ -> ()

(* ── Its end ───────────────────────────────────────────────────────────── *)

(* Gives back a job that no code ever took. *)
let give_back_untaken =
  Option.iter (fun job -> Worker_record.let_go job Holding.release)

(* Gives back an attempt nobody here has the job of. It is said once. *)
let give_back_shown t shown =
  t.giving_back <- t.giving_back + 1;
  in_background t (fun () ->
      let said =
        Ending.make ~trace:(Traced.fresh ())
          (Ending.released (Ending.shown shown))
      in
      ignore
        (Ending.say said (links t) ~timeout_ms:t.claim_timeout_ms
           ~stopping:(fst t.stopping));
      happened t (fun () -> t.giving_back <- t.giving_back - 1))

(* What the account's workers hold, once this one takes no more, or none where
   nobody said. *)
let last_listed t shown =
  Option.iter
    (fun { in_hand; untaken } ->
      State_task.cancel t.last_list_wait;
      t.last_list <- None;
      if Option.is_some shown then t.known <- true else t.unanswered <- true;
      let mine =
        List.filter
          (fun (held : R.Job_held.t) -> held.worker = t.worker.id)
          (Option.value shown ~default:[])
      in
      List.iter
        (fun held ->
          match in_hand with
          | Some holding when Holding.attempt holding = Ending.shown held ->
              ignore (Holding.release holding)
          | _ -> give_back_shown t held)
        mine;
      (* Not given back, it is the worker's still, and its end is owed. *)
      give_back_untaken untaken)
    t.last_list

(* The worker was told to stop. Its client says so, and what the answer shows
   the worker to hold is let go of. *)
let take_no_more t member =
  if not (Promise.is_resolved (fst t.stopping)) then (
    Promise.resolve (snd t.stopping) ();
    (* What the claim in flight is given, the list's answer shows. *)
    State_task.cancel t.claim_again;
    Option.iter give_up t.claiming;
    t.claiming <- None;
    t.last_list <- Some { in_hand = t.worker.holding; untaken = t.untaken };
    t.untaken <- None;
    after t t.last_list_wait t.claim_timeout_ms (fun () -> last_listed t None);
    Roster.stop (roster t) member)

(* ── The loop ──────────────────────────────────────────────────────────── *)

let takes_no_more t = Promise.is_resolved (fst t.stopping)

(* Begins what the state asks for: the end of the attempt in hand said, the
   job's status asked for, or a claim made; and ends the claims once the worker
   takes no more and has nothing left to say here. *)
let turn t =
  if not t.finished then (
    (match t.worker.holding with
    | None ->
        if
          (not (takes_no_more t))
          && t.listed && t.wants && Option.is_none t.claiming
        then claim t
    | Some ({ ending = Some { said; _ }; _ } as holding) ->
        ask_no_more t;
        if t.known && not (t.unanswered || t.saying) then say t holding said
    | Some holding ->
        if t.listed && t.missed && Option.is_none t.inquiry then
          inquire t holding);
    if takes_no_more t && Option.is_none t.last_list && t.giving_back = 0 then
      (* An attempt that could not be ended as it stopped is the worker's
         still. *)
      t.finished <- Option.is_none t.worker.holding || not t.saying)

let told t : Roster.news -> unit = function
  | Dropped ->
      t.listed <- false;
      t.missed <- true
  | Listed ->
      t.known <- true;
      t.listed <- true;
      t.wants <- true
  | Not_listed refusal -> if not (takes_no_more t) then refuse t refusal
  | Last_listed shown -> last_listed t shown
  | Closed -> t.finished <- true

let rec look_for_stalls t =
  let clock = (links t).clock in
  Clock.sleep_until clock (State_task.deadline clock (max 1 t.stall_check_ms));
  happened t (fun () ->
      Option.iter
        (Kept_for_first_reader.say t.stalls)
        (Worker_record.stalled t.worker clock ~threshold_ms:t.stall_ms));
  look_for_stalls t

let close t =
  Kept_for_first_reader.close t.refusals;
  Kept_for_first_reader.close t.stalls;
  Promise.resolve (snd t.over) ();
  Eio.Condition.broadcast t.handed

(* The claims are over: the worker stopped, or was given to another client, or
   its client closed. *)
let end_claims t { given; member } =
  t.finished <- true;
  Promise.resolve (snd t.ended) ();
  List.iter State_task.dispose [ t.claim_again; t.ask_again; t.last_list_wait ];
  if not t.displaced then (
    Promise.resolve (snd t.commits_over) ();
    Worker_record.detach t.worker given);
  Roster.leave (roster t) member ~displaced:t.displaced;
  (* Nobody has a job that was not taken. It is given back, by the next client
     the worker is given to where this one says nothing more. *)
  give_back_untaken t.untaken;
  t.untaken <- None;
  Option.iter
    (fun ({ untaken; _ } : last_list) -> give_back_untaken untaken)
    t.last_list;
  close t

(* What claiming reads and the stream does not name. *)
let unnamed t =
  let named =
    List.map
      (fun (B.Channel channel) -> B.name channel)
      (Subscription.globals (links t).bus)
  in
  Worker_facts.job_claim_channels
  |> List.map (fun (B.Channel channel) -> B.name channel)
  |> List.filter (fun name -> not (List.mem name named))

let run t begun release =
  Fun.protect
    ~finally:(fun () ->
      release ();
      end_claims t begun)
    (fun () ->
      while not t.finished do
        (Eio.Stream.take t.happenings) ();
        turn t
      done)

let start t =
  let links = links t in
  let given =
    {
      Worker_record.links;
      commit_timeout_ms = t.commit_timeout_ms;
      commit_again_ms = t.commit_again_ms;
      over = fst t.commits_over;
      look = (fun () -> happened t ignore);
      displace =
        (fun () ->
          happened t (fun () ->
              t.finished <- true;
              t.displaced <- true));
      list_again = (fun () -> Roster.ask (roster t));
    }
  in
  let member =
    Roster.member t.worker ~answer_ms:t.claim_timeout_ms ~tell:(fun news ->
        happened t (fun () -> told t news))
  in
  let begun = { given; member } in
  t.begun <- Some begun;
  match unnamed t with
  | _ :: _ as unnamed ->
      (* A worker on such a stream would never be answered, woken or told of a
         stop, with nothing to show for it. *)
      refuse t
        {
          code = Some Unsubscribed;
          message =
            "This client's stream does not name " ^ String.concat ", " unnamed
            ^ ": a worker on it would never be answered, woken or told of a \
               stop. Give its transport job_claim_channels.";
        };
      close t
  | [] ->
      Worker_record.attach t.worker given;
      let release = Client_core.on_frame t.client (hear t) in
      (* The claims are in no trace of the code that reads them. *)
      Traced.under None (fun () ->
          Fiber.fork_daemon ~sw:links.sw (fun () ->
              run t begun release;
              `Stop_daemon);
          in_background t (fun () -> look_for_stalls t);
          Roster.join (roster t) member)

let is_over t = Promise.is_resolved (fst t.over)

let rec take t =
  match t.untaken with
  | Some job ->
      t.untaken <- None;
      Some job
  | None when is_over t -> None
  | None ->
      Eio.Condition.await_no_mutex t.handed;
      take t

let next ~sw t =
  if Option.is_none t.begun && not (is_over t) then start t;
  let job = take t in
  Option.iter (Worker_record.hold_on ~sw) job;
  job

let stop t =
  (match t.begun with
  | Some { member; _ } -> happened t (fun () -> take_no_more t member)
  | None -> if not (is_over t) then close t);
  Promise.await (fst t.over)

include Worker_facts
