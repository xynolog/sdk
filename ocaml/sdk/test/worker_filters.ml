(* Shared cases of what a filter takes, from jobs/filter-cases.json. *)
module T = Protocol_data.Jobs_filter_cases

let jobs_filter_cases = Protocol_data.jobs_filter_cases Protocol_root.root

let () =
  List.iter
    (fun (row : T.cases_item) ->
      Alcotest.(check bool)
        row.why row.matches
        (Xynolog.Job_filter.job_matches_filter ~filter:row.filter
           ~job:(T.job_json row.job)))
    jobs_filter_cases.cases
