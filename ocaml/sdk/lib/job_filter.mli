val job_matches_filter : filter:Yojson.Safe.t -> job:Yojson.Safe.t -> bool
(** Whether the job [job] matches [filter], each as the wire carries it: a
    filter as a worker states it, and a job by its [jobType] and its [params]. A
    filter is a partial job description: a job matches when every field the
    filter states equals the job's at the same path, and what the filter leaves
    out is not compared. *)
