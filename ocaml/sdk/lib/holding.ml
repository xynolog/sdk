(* The attempt a worker has in hand, as its claims know it: what its messages
   name it by, how the job stands as far as it knows, and its end once it has
   one. *)

module R = Records

type ending = {
  said : Ending.t;
  mutable waits : Ending.answer option Eio.Promise.u option;
      (** Where the call that waits for the answer is given it, or none when
          nobody says the end any more. *)
}

type t = {
  record : R.Held_job_record.t;
  trace : R.Trace_carrier.t;
      (** The one the reply that handed the job over arrived in, or the one
          begun for it when that reply arrived in none. *)
  cancelled : bool State_value.t * bool State_value.writer;
      (** Whether the work has been told to stop. *)
  over : unit Eio.Promise.t * unit Eio.Promise.u;
      (** Resolved as the attempt is given its end: a commit that waits for the
          record ends. *)
  mutable revision : int;  (** That of the last copy taken of the job. *)
  mutable ending : ending option;
  mutable stall_reported : bool;
  mutable held_on : Eio.Switch.hook;
      (** What lets go of the job as the switch its code holds it on ends. *)
}

let settled t = Option.is_some t.ending

(* Gives the attempt its end: what the call that waits for the answer awaits,
   or none where it was ended before. *)
let settle t said =
  if settled t then None
  else
    let answer, waits = Eio.Promise.create () in
    t.ending <- Some { said; waits = Some waits };
    Eio.Switch.remove_hook t.held_on;
    Eio.Promise.resolve (snd t.over) ();
    State_value.close (snd t.cancelled);
    Some answer

let answer_with t answer =
  Option.iter
    (fun ending ->
      Option.iter (fun waits -> Eio.Promise.resolve waits answer) ending.waits;
      ending.waits <- None)
    t.ending

let answered t answer = answer_with t (Some answer)

(* Nobody says its end any more: the call that waits for the answer fails. *)
let let_go t = answer_with t None

(* Ends it where nobody waits for the answer, in the job's own trace. False
   where it was ended before. *)
let settle_unasked t command =
  (not (settled t))
  && Traced.under None (fun () ->
      Option.is_some (settle t (Ending.make ~trace:t.trace command)))

let attempt t : Ending.attempt =
  {
    job_id = Identifiers.Job_id.to_string t.record.job_id;
    number = t.record.attempt;
  }

let release t = settle_unasked t (Ending.released (attempt t))

let fail_for ?failure t error =
  settle_unasked t (Ending.failed ?failure (attempt t) (Ending.error error))

(* Tells the work, once, that it should stop. An attempt that was ended is told
   nothing. *)
let signal t = State_value.set (snd t.cancelled) true

(* The job as the queue has it. The work is told when a stop was asked for, and
   when the job no longer runs in this attempt. A copy no later than the last
   taken says nothing. *)
let stands t (job : R.Job.t) =
  let { R.Job_metadata.revision; _ } = Queued_job.metadata job in
  if revision > t.revision then (
    t.revision <- revision;
    match job with
    | JobRunning { attempt; cancel_requested = None; _ }
      when attempt = t.record.attempt ->
        ()
    | _ -> signal t)
