(* Whether [job] states everything [filter] does, at the same path and with the
   same value. *)
let rec states filter (job : Yojson.Safe.t) =
  match (filter, job) with
  | `Assoc wanted, `Assoc held ->
      List.for_all
        (fun (name, value) ->
          Option.exists (states value) (List.assoc_opt name held))
        wanted
  | _ -> filter = job

let job_matches_filter ~filter ~job = states filter job
