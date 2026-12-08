(* Shared worker filter cases from jobs/filter-cases.json. *)
module T = Xynolog.Protocol_data.Jobs_filter_cases

let jobs_filter_cases =
  Xynolog.Protocol_data.jobs_filter_cases Protocol_root.root

let () =
  List.iter
    (fun (row : T.cases_item) ->
      Alcotest.(check bool)
        row.why row.matches
        (Xynolog.Worker.accepts ~filters:(`List [ row.filter ])
           ~announcement:(T.job_json row.job)))
    jobs_filter_cases.cases
