(* Runs [f] holding [lock]. What [f] raises is raised once [lock] is
   released, since Eio disables for good a mutex whose holder raises: a
   caller may try again. *)
let exclusively ~protect lock f =
  match
    Eio.Mutex.use_rw ~protect lock (fun () ->
        match f () with
        | made -> Ok made
        | exception failure -> Error (failure, Printexc.get_raw_backtrace ()))
  with
  | Ok made -> made
  | Error (failure, trace) -> Printexc.raise_with_backtrace failure trace
