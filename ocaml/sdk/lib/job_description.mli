(** What a job was asked to do, by its type. *)
type request =
  | Mark of Records.Mark_job_params.t
  | Yield of Records.Yield_job_request.t

val job_description : Records.Job.t -> (request, Fault.t) result
(** What [job] was asked to do, whoever asked for it and however it stands: its
    params, read as its type's. It reads the job alone, so of a job that makes a
    resource it gives what was asked for without the [context] it is made from,
    which only its holder is given. [Error] is the first fault of params that
    are another type's: the queue takes no such job. *)
