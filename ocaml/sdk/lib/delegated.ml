(* The job a unit delegated last, as state: whether it is under way, the job as
   it stands and then as it ended, and why it ended without completing. The job
   is held from the queue's answer to its creation, and stays once it has
   ended, until it is dismissed or the next is asked for. A job asked for
   before the last goes on, and is shown no more. *)

type 'a held = 'a State_value.t * 'a State_value.writer

type 'under_way t = {
  idle : 'under_way;
  under_way : 'under_way held;
  job : Records.Job.t option held;
  failure : Delegation.failure option held;
  mutable asked : int;  (** How many were asked for: the last is shown. *)
  mutable releases : (int * Delegation.release) list;
      (** What stops following each job that goes on. *)
}

let make idle =
  {
    idle;
    under_way = State_value.make idle;
    job = State_value.make None;
    failure = State_value.make None;
    asked = 0;
    releases = [];
  }

let under_way t = fst t.under_way
let job t = fst t.job
let failure t = fst t.failure
let set held value = State_value.set (snd held) value

let dismiss t =
  set t.job None;
  set t.failure None

(* Shows from now on the job [follow] asks for, as [under_way] until it is
   followed no more. *)
let show t under_way follow =
  t.asked <- t.asked + 1;
  let turn = t.asked in
  let while_last change = if t.asked = turn then change () in
  let ended = ref false in
  dismiss t;
  set t.under_way under_way;
  let release =
    follow
      ~on_report:(fun job -> while_last (fun () -> set t.job (Some job)))
      ~on_failure:(fun failure ->
        while_last (fun () -> set t.failure (Some failure)))
      ~on_close:(fun () ->
        ended := true;
        t.releases <- List.remove_assoc turn t.releases;
        while_last (fun () -> set t.under_way t.idle))
      ()
  in
  if not !ended then t.releases <- (turn, release) :: t.releases

(* Nothing is followed any more. The job is left as it was seen last. *)
let dispose t =
  List.iter (fun (_, release) -> release ()) t.releases;
  State_value.close (snd t.under_way);
  State_value.close (snd t.job);
  State_value.close (snd t.failure)
