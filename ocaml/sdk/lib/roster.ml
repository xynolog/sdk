(* Which workers a client's program runs, said to the queue (WORKER-CONTRACT §
   Saying who works here).

   A client says one list, of every worker it was given, and its answer says
   what the account's workers hold. The list is the client's to say, and no
   worker says one of its own. One list is unanswered at a time, and whatever
   asks for another meanwhile has one more said, as things are by then. *)

module B = Bus_registry
module R = Records

(* What a worker's claims are told of the lists that name it. *)
type news =
  | Dropped  (** The stream dropped: the list is to be said again. *)
  | Listed
  | Not_listed of R.Claim_refusal.t
  | Last_listed of R.Job_held.t list option
      (** What the account's workers hold, once this one takes no more jobs;
          none when nobody said. *)
  | Closed  (** The client closed. *)

type standing =
  | Takes_jobs
  | Takes_none  (** It was told to stop, and is listed as taking no job. *)
  | Elsewhere  (** It was given to another client, which lists it. *)

type member = {
  worker : Worker_record.t;
  answer_ms : int;  (** How long its claims have an answer waited for. *)
  tell : news -> unit;
  mutable standing : standing;
  mutable claims : bool;  (** Whether its claims here have not ended. *)
  mutable stops : bool;  (** Whether they wait for the next list's answer. *)
}

type t = {
  links : Links.t;
  client : string;
  mutable number : int;  (** How many lists have been said. *)
  mutable members : member list;
  mutable asked : bool;  (** Whether a list is to be said. *)
  mutable saying : bool;  (** Whether one is unanswered. *)
  again : State_task.t;
  mutable is_open : bool;  (** Whether the stream is, while it is watched. *)
  mutable watched : bool;
  watching : State_task.t;
  mutable ending : int;
      (** How many attempts of an earlier run are being ended. *)
  mutable left_behind : R.Job_held.t list;
  mutable answered : bool;
      (** Whether the list those were on is still to be told of. *)
}

let make links =
  {
    links;
    client = Random_id.fresh ();
    number = 0;
    members = [];
    asked = false;
    saying = false;
    again = State_task.make ();
    is_open = false;
    watched = false;
    watching = State_task.make ();
    ending = 0;
    left_behind = [];
    answered = false;
  }

(* What a worker's code is told of a request that failed. A failure that no
   peer stated, of a reply that cannot be read among them, has no code. *)
let refusal (failure : Request_failure.t) : R.Claim_refusal.t =
  {
    code =
      (match failure.code with
      | `Bus_request code -> Some code
      | `Transport _ -> None);
    message = failure.message;
  }

let follows (failure : Request_failure.t) =
  Retry.retryable Follow ~code:failure.code ()

let never, _ = Eio.Promise.create ()

let tell t news =
  List.iter (fun member -> if member.claims then member.tell news) t.members

let is_read t = List.exists (fun member -> member.claims) t.members

(* The words of an attempt that an earlier run of the program left behind. *)
let ended_unsaid =
  "The program that was doing this job ended without saying how it went."

let rec turn t =
  if t.answered && t.ending = 0 then (
    t.answered <- false;
    t.left_behind <- [];
    (* A list that comes after it is as things are by then, and is told of when
       it is answered. *)
    if not t.asked then tell t Listed);
  if not t.saying then say t;
  if t.watched && (not t.saying) && t.ending = 0 && not (is_read t) then (
    t.watched <- false;
    State_task.cancel t.watching)

(* Says the list, if one is asked for. It waits for the stream to be open,
   unless a worker is stopping: that is said at once, or not at all. *)
and say t =
  let stopping = List.filter (fun member -> member.stops) t.members in
  if t.asked && (t.is_open || stopping <> []) then (
    t.asked <- false;
    if is_read t then (
      let listed =
        List.filter (fun member -> member.standing <> Elsewhere) t.members
      in
      let takes = List.exists (fun m -> m.standing = Takes_jobs) listed in
      let timeout_ms =
        List.fold_left
          (fun longest member ->
            if member.claims then max longest member.answer_ms else longest)
          0 t.members
      in
      List.iter (fun member -> member.stops <- false) stopping;
      State_task.cancel t.again;
      t.answered <- false;
      t.number <- t.number + 1;
      t.saying <- true;
      let command =
        R.Job_register_workers_command.to_json
          {
            field_user_id = None;
            client = t.client;
            number = t.number;
            workers =
              List.map
                (fun member ->
                  Worker_record.listed member.worker
                    ~takes:(member.standing = Takes_jobs))
                listed;
          }
      in
      Eio.Fiber.fork_daemon ~sw:t.links.sw (fun () ->
          let answer = say_once t ~timeout_ms command in
          t.saying <- false;
          (match answer with
          | Ok held -> answered_with t stopping ~timeout_ms held
          | Error failure -> refused t stopping ~takes failure);
          turn t;
          `Stop_daemon)))

(* A list is in no trace: it is of no job. *)
and say_once t ~timeout_ms command =
  let operation = B.Operations.job_register_workers in
  Result.bind
    (Traced.under None (fun () ->
         Links.request t.links ~timeout_ms operation
           (Links.held (B.request operation) command)))
    (fun (reply, _) ->
      Links.read Models.job_register_workers_result
        (fun model ->
          (R.Job_register_workers_result.of_model model).response.held)
        reply)

(* Each attempt of a worker the client was never given is one that an earlier
   run of its program left behind, and is ended before any worker is told that
   it is listed. *)
and answered_with t stopping ~timeout_ms held =
  List.iter
    (fun member -> if member.claims then member.tell (Last_listed (Some held)))
    stopping;
  let is_ours (left : R.Job_held.t) =
    List.exists
      (fun member -> member.worker.Worker_record.id = left.worker)
      t.members
  in
  let left =
    List.filter
      (fun held -> not (is_ours held || List.mem held t.left_behind))
      held
  in
  t.left_behind <- left @ t.left_behind;
  t.ending <- t.ending + List.length left;
  t.answered <- t.is_open;
  List.iter (end_left_behind t ~timeout_ms) left

(* How that is answered is nobody's to act on: the attempt is over, or the next
   list shows it again. *)
and end_left_behind t ~timeout_ms left =
  Eio.Fiber.fork_daemon ~sw:t.links.sw (fun () ->
      let failure =
        {
          R.Job_failure.failure_class = Some Transient;
          completed_units = None;
          unit_cursors = None;
        }
      in
      let said =
        Ending.make ~trace:(Traced.fresh ())
          (Ending.failed ~failure (Ending.shown left)
             (Ending.error ended_unsaid))
      in
      ignore (Ending.say said t.links ~timeout_ms ~stopping:never);
      t.ending <- t.ending - 1;
      turn t;
      `Stop_daemon)

(* Each worker's claims report it as a refusal. A list said for a stop alone is
   said once, and nobody is told of its failure. *)
and refused t stopping ~takes failure =
  List.iter
    (fun member -> if member.claims then member.tell (Last_listed None))
    stopping;
  match failure.code with
  (* The client closed, which each worker's claims are told as it does. *)
  | `Bus_request Error_codes.Bus_request.Closed -> ()
  | _ when not takes -> ()
  | _ ->
      (if follows failure then
         let { Links.clock; timing; sw; _ } = t.links in
         let due = State_task.deadline clock timing.job_ask_again_ms in
         State_task.replace t.again ~sw (fun current ->
             Clock.sleep_until clock due;
             if current () then ask t));
      tell t (Not_listed (refusal failure))

(* Has a list said, or one more when one is unanswered. *)
and ask t =
  t.asked <- true;
  turn t

let close t =
  State_task.cancel t.again;
  t.asked <- false;
  t.answered <- false;
  tell t Closed;
  List.iter
    (fun member ->
      member.claims <- false;
      member.stops <- false)
    t.members;
  turn t

(* Reads the stream's state until no worker's claims are left. Each change of
   it takes back what was listed, and has the list said again once the stream
   is open. *)
let watch t =
  let bus = t.links.bus in
  let state = Subscription.state bus in
  t.watched <- true;
  t.is_open <- state = Enums.Connection_state.Open;
  State_task.replace t.watching ~sw:t.links.sw (fun current ->
      let rec follow from =
        match Subscription.await_state_change bus ~from with
        | Enums.Connection_state.Closed -> close t
        | state when current () ->
            t.is_open <- state = Enums.Connection_state.Open;
            t.answered <- false;
            tell t Dropped;
            ask t;
            follow state
        | _ -> ()
      in
      follow state)

let member worker ~answer_ms ~tell =
  {
    worker;
    answer_ms;
    tell;
    standing = Takes_jobs;
    claims = true;
    stops = false;
  }

(* The member's worker takes jobs here: its claims are told what becomes of
   each list from then on. *)
let join t member =
  t.members <-
    List.filter (fun other -> other.worker != member.worker) t.members
    @ [ member ];
  if not t.watched then watch t;
  ask t

(* The member takes no more jobs: a list says so at once, and its claims are
   told what the account's workers hold by its answer. *)
let stop t member =
  member.standing <- Takes_none;
  member.stops <- true;
  ask t

(* The member's claims have ended, and are told nothing more. A worker that
   went to another client is on this one's list no more, of which nothing is
   said. *)
let leave t member ~displaced =
  if displaced then member.standing <- Elsewhere;
  member.claims <- false;
  member.stops <- false;
  turn t
