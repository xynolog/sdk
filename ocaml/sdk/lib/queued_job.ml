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
