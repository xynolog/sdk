include Namespace_methods.Mark

let delegate follower ~resource ~params ~on_report ~on_failure ~on_close () =
  Delegation.start follower
    ~command:
      (MarkJobCreateCommand
         {
           field_user_id = None;
           field_roles = None;
           job_type = Mark;
           resource_id = Identifiers.Resource_id.to_string resource;
           params = Records.Mark_job_params.of_model params;
         })
    ~resource ~completion:Models.mark_job_complete_command ~on_report
    ~on_failure ~on_close ()
