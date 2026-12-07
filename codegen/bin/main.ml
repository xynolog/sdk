open Xynolog_codegen

let usage =
  "usage: xynolog-codegen read\n\
  \       xynolog-codegen print ROOT\n\
  \       xynolog-codegen generate TARGET ROOT [GROUP ...]\n\n\
   The generator writes from the pinned Protocol's model, built into it. read \
   reads the model as every group does and writes nothing; print writes \
   Protocol's tree under ROOT as Protocol's printer writes it of the model, \
   each JSON file of specs/src, each OpenAPI document's bundle and each case \
   of the corpus, and names each file it writes; generate writes each of \
   TARGET's groups' files under ROOT, every group of TARGET when none is \
   named, and names each file it writes. The targets and their groups: "
  ^ String.concat "; "
      (List.map
         (fun (name, target) ->
           name ^ ": "
           ^ String.concat ", "
               (List.map
                  (fun (g : Groups.group) -> g.name)
                  (Groups.of_target target)))
         Groups.targets)

let refused errors =
  List.iter (fun error -> prerr_endline (Decode.error_to_string error)) errors;
  Printf.eprintf "%d refusals\n" (List.length errors);
  exit 1

let bad_usage () =
  prerr_endline usage;
  exit 2

let protocol () =
  match Pinned.protocol with
  | Ok protocol -> protocol
  | Error errors -> refused errors

let groups target names =
  let all =
    match List.assoc_opt target Groups.targets with
    | Some target -> Groups.of_target target
    | None ->
        Printf.eprintf "no target is named %s\n" target;
        bad_usage ()
  in
  match names with
  | [] -> all
  | names ->
      List.map
        (fun name ->
          match List.find_opt (fun (g : Groups.group) -> g.name = name) all with
          | Some group -> group
          | None ->
              Printf.eprintf "%s has no group named %s\n" target name;
              bad_usage ())
        names

let files target root names =
  let groups = groups target names in
  let protocol = protocol () in
  let collected =
    List.fold_right
      (fun (g : Groups.group) collected ->
        match (g.files ~root protocol, collected) with
        | Ok files, Ok rest -> Ok (files @ rest)
        | Ok _, Error errors | Error errors, Ok _ -> Error errors
        | Error errors, Error rest -> Error (errors @ rest))
      groups (Ok [])
  in
  match collected with Ok files -> files | Error errors -> refused errors

let () =
  match Array.to_list Sys.argv with
  | [ _; "read" ] ->
      let { Protocol.spec; cases; _ } = protocol () in
      Printf.printf
        "Protocol read: 2 OpenAPI documents, %d path items, %d responses, %d \
         JSON Schemas, its tables, and %d cases of its corpus\n"
        (List.length spec.path_items)
        (List.length spec.responses)
        (List.length spec.schemas) (List.length cases)
  | [ _; "print"; root ] -> (
      match Pinned.print ~root with
      | Ok written -> List.iter print_endline written
      | Error errors -> refused errors)
  | _ :: "generate" :: target :: root :: names ->
      Output.write ~root (files target root names)
  | _ -> bad_usage ()
