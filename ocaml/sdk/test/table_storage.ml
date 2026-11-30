(* A storage over a table the test reads, each update made at once. *)
let make values =
  Xynolog.Storage.make ~get:(Hashtbl.find_opt values)
    ~update:(fun key change ->
      match change (Hashtbl.find_opt values key) with
      | Some value -> Hashtbl.replace values key value
      | None -> Hashtbl.remove values key)
    ()
