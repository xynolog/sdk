(* cli_groups.exe ROOT: cli's groups write their files from the Protocol sdk
   pins. ROOT is the sdk checkout; cli's own drift gate holds the files to
   what cli commits. *)

open Xynolog_codegen

let fail fmt =
  Printf.ksprintf
    (fun m ->
      prerr_endline m;
      exit 1)
    fmt

let () =
  let root =
    match Sys.argv with
    | [| _; root |] ->
        if Filename.is_relative root then Filename.concat (Sys.getcwd ()) root
        else root
    | _ -> fail "usage: cli_groups.exe ROOT"
  in
  let spec =
    match Spec_shapes.load (Filename.concat root "protocol/specs/src") with
    | Ok spec -> spec
    | Error errors ->
        fail "%s" (String.concat "\n" (List.map Decode.error_to_string errors))
  in
  List.iter
    (fun (g : Groups.group) ->
      match g.files ~root spec with
      | Ok [] -> fail "cli's %s group writes no file" g.name
      | Ok _ -> ()
      | Error errors ->
          fail "cli's %s group refused sdk's Protocol:\n%s" g.name
            (String.concat "\n" (List.map Decode.error_to_string errors)))
    (Groups.of_target Cli)
