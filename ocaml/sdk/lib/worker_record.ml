(* A worker's representation, apart from Worker so that its claims and its
   client's list of workers read it with no public member. *)

module R = Records

(* The claims a worker is given to now: what its held job sends by, and what
   its claims are told. *)
type given = {
  links : Links.t;
  commit_timeout_ms : int;
  commit_again_ms : int;
  over : unit Eio.Promise.t;
      (** Resolved once the worker stopped or its client closed, and not where
          it was given to another: a commit that waits for the record ends. *)
  look : unit -> unit;
      (** The attempt in hand was given its end: the claims say it. *)
  displace : unit -> unit;  (** The worker was given to another client. *)
  list_again : unit -> unit;
      (** What the worker is listed as has changed. *)
}

(* When the worker last showed that it is alive: by the clock a silence is
   measured on, and as it is told. *)
type activity = { at : Mtime.t; told : float }

type t = {
  id : R.Job_worker_id.t;
  accepts : R.Job_filter.t list;
  filters : Yojson.Safe.t list;
      (** Each of [accepts] as the wire carries it, which is what an announced
          job is compared with. *)
  engine : R.Engine.t option;
  mutable limits : R.Inference_limits.t option;
  mutable given : given option;
  mutable holding : Holding.t option;
      (** The attempt in hand: one its code works on, or one whose end is still
          to be said. *)
  mutable held_since : float;  (** Read while an attempt is in hand. *)
  mutable last_activity : activity option;
  mutable last_queued_event_at : float option;
  mutable last_claim_at : float option;
  mutable last_finished_at : float option;
  mutable jobs_completed : int;
}

type description =
  | Mark of R.Mark_job_params.t
  | Yield of R.Yield_job_params.t

type held = { worker : t; holding : Holding.t; description : description }
(** The attempt in hand, as its code holds it. *)

let make ?engine ?limits accepts =
  let written filter =
    match R.Job_filter.to_model filter with
    | Ok model -> Yojson.Safe.from_string (Models.encode model)
    | Error _ -> invalid_arg "a filter of a worker's out of its range"
  in
  {
    id = Job_worker_id (Random_id.fresh ());
    accepts;
    filters = List.map written accepts;
    engine;
    limits;
    given = None;
    holding = None;
    held_since = 0.;
    last_activity = None;
    last_queued_event_at = None;
    last_claim_at = None;
    last_finished_at = None;
    jobs_completed = 0;
  }

let set_limits (t : t) limits =
  if t.limits <> Some limits then (
    t.limits <- Some limits;
    Option.iter (fun given -> given.list_again ()) t.given)

(* The worker as its client lists it: by its id while it takes jobs. *)
let listed (t : t) ~takes : R.Job_worker.t =
  {
    id = (if takes then Some t.id else None);
    accepts = t.accepts;
    engine = t.engine;
    limits = t.limits;
  }

let takes (t : t) job =
  List.exists
    (fun filter -> Job_filter.job_matches_filter ~filter ~job)
    t.filters

(* Gives the worker to [given]'s client, and takes it from where it was. *)
let attach (t : t) given =
  let before = t.given in
  t.given <- Some given;
  Option.iter (fun before -> before.displace ()) before

(* No client has the worker: a call that waits for the answer to an end fails,
   and the end stays the worker's to say. *)
let detach (t : t) given =
  if Option.exists (fun now -> now == given) t.given then (
    t.given <- None;
    Option.iter Holding.let_go t.holding)

(* The attempt [holding] was given its end. With no client, nobody says it: the
   next the worker is given to does. *)
let told_of_an_end (t : t) holding =
  match t.given with
  | Some given -> given.look ()
  | None -> Holding.let_go holding

let active (t : t) clock =
  t.last_activity <-
    Some { at = Clock.monotonic_now clock; told = Clock.wall_now clock }

let hold (t : t) clock holding =
  let now = Clock.wall_now clock in
  t.holding <- Some holding;
  t.held_since <- now;
  t.last_claim_at <- Some now;
  active t clock

let finished (t : t) clock ~completed =
  t.holding <- None;
  t.last_finished_at <- Some (Clock.wall_now clock);
  active t clock;
  if completed then t.jobs_completed <- t.jobs_completed + 1

let queued (t : t) clock = t.last_queued_event_at <- Some (Clock.wall_now clock)

(* A wall time as a date-time, to the millisecond. *)
let stamp time =
  match Ptime.of_float_s time with
  | Some at -> Ptime.to_rfc3339 ~frac_s:3 ~tz_offset_s:0 at
  | None -> invalid_arg "the wall clock's time is no date-time"

(* The attempt in hand, when it has shown no activity for longer than
   [threshold_ms]. One is reported once, and one whose end waits for its answer
   is never stalled. *)
let stalled (t : t) clock ~threshold_ms : R.Held_job_stall.t option =
  match (t.holding, t.last_activity) with
  | Some holding, Some { at; told }
    when not (Holding.settled holding || holding.stall_reported) ->
      let silence = Mtime.span at (Clock.monotonic_now clock) in
      if Mtime.Span.(compare silence (threshold_ms * ms)) <= 0 then None
      else (
        holding.stall_reported <- true;
        Some
          {
            job_id = holding.record.job_id;
            job_type = holding.record.job_type;
            held_since = stamp t.held_since;
            last_activity_at = stamp told;
            silent_for_ms =
              Int64.to_int
                (Int64.div (Mtime.Span.to_uint64_ns silence) 1_000_000L);
            threshold_ms;
          })
  | _ -> None

let vitals (t : t) : R.Worker_vitals.t =
  let active_job (holding : Holding.t) =
    match
      R.Worker_active_job.to_model
        {
          job_id = Identifiers.Job_id.to_string holding.record.job_id;
          type_ = holding.record.job_type;
          since = stamp t.held_since;
        }
    with
    | Ok active -> active
    | Error _ -> invalid_arg "a held job is no WorkerActiveJob"
  in
  {
    last_queued_event_at = Option.map stamp t.last_queued_event_at;
    last_claim_at = Option.map stamp t.last_claim_at;
    last_finished_at = Option.map stamp t.last_finished_at;
    last_activity_at =
      Option.map (fun activity -> stamp activity.told) t.last_activity;
    active_job = Option.map active_job t.holding;
    jobs_completed = t.jobs_completed;
  }

(* Lets go of a job, by [settle]: with one that was ended before, there is
   nothing to say. *)
let let_go (job : held) settle =
  if settle job.holding then told_of_an_end job.worker job.holding

(* Has the job held by its code for as long as [sw] lasts. One not ended by
   then is ended as failed, of no class: code that lets go of its job has not
   done it, and the job's budget says whether it is tried again. *)
let hold_on ~sw (job : held) =
  job.holding.held_on <-
    Eio.Switch.on_release_cancellable sw (fun () ->
        let_go job (fun holding ->
            Holding.fail_for holding
              "The worker let go of the job without settling it"))
