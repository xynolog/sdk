include Namespace_methods.Mark

let delegate follower ~resource ~params ~on_report ~on_failure ~on_close () =
  let command =
    `Assoc
      [
        ("jobType", `String (Enums.Job_type.to_string Mark));
        ("resourceId", `String (Identifiers.Resource_id.to_string resource));
        ("params", Yojson.Safe.from_string (Models.encode params));
      ]
  in
  Delegation.start follower
    ~command:
      (Models.decode Models.job_create_command (Yojson.Safe.to_string command)
      |> Result.get_ok)
    ~resource ~completion:Models.mark_job_complete_command ~on_report
    ~on_failure ~on_close ()
