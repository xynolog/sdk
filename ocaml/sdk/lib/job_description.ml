module R = Records

type request = Mark of R.Mark_job_params.t | Yield of R.Yield_job_request.t

let job_description job =
  let asked = `Assoc (Queued_job.params job).extra in
  match (Queued_job.metadata job).type_ with
  | Mark ->
      Models.read Models.mark_job_params asked
      |> Result.map (fun model -> Mark (R.Mark_job_params.of_model model))
  | Yield ->
      Models.read Models.yield_job_request asked
      |> Result.map (fun model -> Yield (R.Yield_job_request.of_model model))
