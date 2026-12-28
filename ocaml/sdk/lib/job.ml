module B = Bus_registry
module R = Records

(* A job as the queue has it after a change, or, with no job, the queue's
   letting go of one. The channel has read it as its schema, so it reads. *)
let announce client receive =
  Client_core.on_channel client B.Channels.job_announce (fun payload ->
      match
        Links.read Models.job_announcement R.Job_announcement.of_model payload
      with
      | Ok announcement -> receive announcement
      | Error failure -> invalid_arg failure.message)

let status client job =
  Client_core.answer client B.Operations.job_status_requested
    (R.Job_status_request.to_json { job_id = Identifiers.Job_id.to_string job })
    (Client_core.read Models.job_status_result (fun model ->
         (R.Job_status_result.of_model model).response))

(* One page of the jobs the queue has, or of one resource's, oldest first: the
   open ones, and each that ended, for as long as the queue keeps it. A page
   begins [after] the [next] of the one before; an answer with no [next] is the
   last page, however many jobs it has. *)
let list client page =
  Client_core.answer client B.Operations.job_list_requested
    (R.Job_list_request.to_json page)
    (Client_core.read Models.job_list_result (fun model ->
         (R.Job_list_result.of_model model).response))

let create client ?asked_of job =
  Client_core.answer client B.Operations.job_create
    (Queued_job.asking ?asked_of job)
    (Client_core.read Models.job_created_result (fun model ->
         (R.Job_created_result.of_model model).response))

(* Takes [job], as the caller saw it. They hold it from then on, where the
   answer is that it was accepted, with the context a resource is made from and
   what an earlier attempt made. Whoever holds a job already takes it again, and
   is answered the same. *)
let take client ?instrument (job : R.Job.t) =
  let last_attempt =
    match job with
    | JobPending { last_attempt = Some { attempt = Job_attempt number; _ }; _ }
    | JobRunning { last_attempt = Some { attempt = Job_attempt number; _ }; _ }
      ->
        number
    | JobPending { last_attempt = None; _ }
    | JobRunning { last_attempt = None; _ }
    | JobComplete _ | JobFailed _ | JobCancelled _ ->
        0
  in
  Client_core.answer client B.Operations.job_take
    (R.Job_take_command.to_json
       {
         field_user_id = None;
         instrument;
         job_id = (Queued_job.metadata job).id;
         last_attempt;
       })
    (Client_core.read Models.job_take_result (fun model ->
         (R.Job_take_result.of_model model).response))

let settle client command =
  Client_core.answer client B.Operations.job_settle
    (R.Job_settle_command.to_json command)
    (Client_core.read Models.job_settle_result (fun model ->
         (R.Job_settle_result.of_model model).response))

let attempt_of (job : R.Job_running.t) =
  { Ending.job_id = job.metadata.id; number = job.attempt }

let complete client ?result ?instrument job =
  settle client (Ending.completed ?instrument (attempt_of job) result)

(* Gives a job back for somebody else to take, saying how far its holder came.
   It counts as no failure. *)
let release client ?reached ?instrument job =
  settle client (Ending.released ?instrument ?reached (attempt_of job))

(* Asks for a job to be stopped. One nobody holds is cancelled at once; of one
   that runs its holder is told, who ends it. *)
let cancel client ?instrument job =
  Client_core.answer client B.Operations.job_cancel_requested
    (R.Job_cancel_request.to_json
       {
         field_user_id = None;
         instrument;
         job_id = Identifiers.Job_id.to_string job;
       })
    (Client_core.read Models.job_cancel_result (fun model ->
         (R.Job_cancel_result.of_model model).response))

(* Who takes jobs here, by account: the workers each said last that it runs. It
   does not say that they are there now. *)
let workers client =
  Client_core.answer client B.Operations.job_workers_requested (`Assoc [])
    (Client_core.read Models.job_workers_result (fun model ->
         (R.Job_workers_result.of_model model).response.accounts))

let claim = Claims.make
