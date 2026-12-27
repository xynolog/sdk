(* What a job states of itself in each state the queue holds one in. *)

let metadata : Records.Job.t -> Records.Job_metadata.t = function
  | JobPending { metadata; _ }
  | JobRunning { metadata; _ }
  | JobComplete { metadata; _ }
  | JobFailed { metadata; _ }
  | JobCancelled { metadata; _ } ->
      metadata

let params : Records.Job.t -> Records.Job_params.t = function
  | JobPending { params; _ }
  | JobRunning { params; _ }
  | JobComplete { params; _ }
  | JobFailed { params; _ }
  | JobCancelled { params; _ } ->
      params

(* The asking for [job], of [asked_of] where somebody is asked by name. Its key
   is made here, a new one for each: asked twice, two jobs are. *)
let asking ?asked_of job =
  Records.Job_create_command.to_json
    {
      field_user_id = None;
      key = Random_id.fresh ();
      asked_of = Option.map Identifiers.User_id.to_string asked_of;
      job;
    }
