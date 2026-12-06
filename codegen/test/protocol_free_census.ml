(* protocol_free_census.exe ROOT: every group of every target writes the same
   files on ROOT, the sdk's checkout, as on a checkout without Protocol's but
   for the one file of it a group reads (Sign_in.Contract.file). A group that
   reads Protocol's checkout but through the model refuses there, or writes
   otherwise, by whatever name it reads. protocol_reads_census.exe names the
   readers no source may call. *)

open Xynolog_codegen

let absolute path =
  if Filename.is_relative path then Filename.concat (Sys.getcwd ()) path
  else path

let rec directory path =
  if not (Sys.file_exists path) then (
    directory (Filename.dirname path);
    Sys.mkdir path 0o755)

let rec remove path =
  match (Unix.lstat path).st_kind with
  | S_DIR ->
      Array.iter
        (fun name -> remove (Filename.concat path name))
        (Sys.readdir path);
      Sys.rmdir path
  | _ -> Unix.unlink path

(* A checkout of [root]'s entries but protocol/, each a link to [root]'s,
   whose protocol/ holds only [Sign_in.Contract.file]. *)
let without_protocol root =
  let bare = Filename.temp_dir "protocol-free" "" in
  Array.iter
    (fun name ->
      if name <> "protocol" then
        Unix.symlink (Filename.concat root name) (Filename.concat bare name))
    (Sys.readdir root);
  let readme = Filename.concat "protocol" Sign_in.Contract.file in
  directory (Filename.dirname (Filename.concat bare readme));
  Unix.symlink (Filename.concat root readme) (Filename.concat bare readme);
  bare

(* The files [group] writes on [root], or why it wrote none. *)
let written root protocol (group : Groups.group) =
  match group.files ~root protocol with
  | Ok files -> Ok files
  | Error errors -> Error (List.map Decode.error_to_string errors)
  | exception failure -> Error [ Printexc.to_string failure ]

let () =
  let root =
    match Sys.argv with
    | [| _; root |] -> absolute root
    | _ ->
        prerr_endline "usage: protocol_free_census.exe ROOT";
        exit 2
  in
  let protocol =
    match Pinned.protocol with
    | Ok protocol -> protocol
    | Error errors ->
        List.iter (fun e -> prerr_endline (Decode.error_to_string e)) errors;
        exit 1
  in
  let bare = without_protocol root in
  let groups =
    List.concat_map
      (fun (name, target) ->
        List.map (fun group -> (name, group)) (Groups.of_target target))
      Groups.targets
  in
  let breaks =
    List.filter_map
      (fun (target, (group : Groups.group)) ->
        let named = target ^ "/" ^ group.name in
        match (written root protocol group, written bare protocol group) with
        | Error why, _ ->
            Some (named ^ " refuses on " ^ root ^ ": " ^ String.concat "; " why)
        | Ok _, Error why ->
            Some
              (named ^ " refuses without Protocol's checkout: "
             ^ String.concat "; " why)
        | Ok files, Ok bare_files when files = bare_files -> None
        | Ok _, Ok _ ->
            Some (named ^ " writes otherwise without Protocol's checkout"))
      groups
  in
  remove bare;
  match breaks with
  | [] ->
      Printf.printf
        "Each of %d groups writes the same files without Protocol's checkout \
         but %s\n"
        (List.length groups) Sign_in.Contract.file
  | breaks ->
      List.iter prerr_endline breaks;
      Printf.eprintf
        "%d groups read Protocol's checkout; read the model instead\n"
        (List.length breaks);
      exit 1
